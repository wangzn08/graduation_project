"""第37轮。单副本逐列单读的发射拍数界，仅统计发射，不启动综合或仿真。"""

import argparse
from collections import Counter, defaultdict
from functools import lru_cache
from hashlib import sha256
from itertools import combinations
import json
from pathlib import Path


HERE = Path(__file__).resolve().parent
SAMPLES = HERE.parents[4] / "build/reuse/samples.json"
SHA = "b755c1247c2c6975e5e5aafaa780aaa812a21ee22d2185f36e9afe7c5d157191"
LEVELS = {1: (17669, 24, 67, 76), 3: (35851, 49, 101, 114), 5: (57637, 79, 132, 150)}
STEP = 736
# 两个槽可互换方向。局部校正 A∈{0,6}，B∈{0,5}，细移 f 相同。
DELTA = {(b - a) % 16 for a in (0, 6) for b in (0, 5)}
SHARED = DELTA | {(-d) % 16 for d in DELTA}


@lru_cache(maxsize=8192)
def matches(offsets):
    """同一个 24 位起始列中的最大匹配。枚举首点单发或所有可配邻点。"""
    if len(offsets) < 2:
        return 0
    rest = offsets[1:]
    best = matches(rest)
    for j, x in enumerate(rest):
        if (x - offsets[0]) % 16 in SHARED:
            best = max(best, 1 + matches(rest[:j] + rest[j + 1:]))
    return best


def circular_pairs(n, points, gap):
    """环序点集中，循环距离至多 gap 的最大匹配。points 已排序，允许重复。"""
    m = len(points)
    # 在大间隙后切开。没有大间隙时，连续两两配对即可达到理论上限。
    cuts = [j for j in range(1, m) if points[j] - points[j - 1] > gap]
    if points[0] + n - points[-1] > gap:
        cuts.insert(0, 0)
    if not cuts:
        return m // 2
    cuts.append(cuts[0] + m)
    return sum((b - a) // 2 for a, b in zip(cuts, cuts[1:]))


def direct(n, rows, points):
    """逐行任意重排，保留全部 32 列的读地址，计两种精移限制。"""
    pair, free = 0, 0
    across = Counter()
    for r in range(rows):
        groups = defaultdict(list)
        for p in points:
            h, offset = divmod((r * STEP - p) % n, 24)
            groups[h].append(offset)
            across[h] += 1
        for offsets in groups.values():
            if len(offsets) >= 2:
                pair += matches(tuple(sorted(offsets)))
                free += len(offsets) // 2
    jobs = len(points) * rows
    all_rows = jobs - sum(k // 2 for k in across.values())
    assert all_rows <= jobs - free <= jobs - pair <= jobs
    return {"same_row_fine": jobs - pair, "same_row_free": jobs - free,
            "cross_row_free": all_rows}


def ideal(n, rows, points, bits):
    """完全放开选位和移位，每拍至多读取 bits 个不同的稠密系数。"""
    w = len(points)

    def row(width):
        if bits >= 2 * width:
            return (w + 1) // 2
        return w - circular_pairs(n, points, bits - width)

    return (rows - 1) * row(STEP) + row(n - (rows - 1) * STEP)


def witness(n, rows, w):
    """簇间任意两窗在完整行上均无重叠。每个奇数大小的簇至少要单发一项。"""
    k = 10 + w % 2
    last = (k - 1) * STEP
    points = list(range(0, last, STEP)) + list(range(last, last + w - k + 1))
    assert len(points) == w and points[-1] + STEP <= n
    assert circular_pairs(n, points, STEP - 1) == (w - k) // 2
    bound = (rows - 1) * ((w + k) // 2) + (w + 1) // 2
    assert ideal(n, rows, points, 2 * STEP - 1) >= bound > rows * ((w + 1) // 2 + 2)
    return bound


def checks():
    assert DELTA == {0, 5, 10, 15}
    for n, rows, wy, wr in LEVELS.values():
        # RTL 页号向量的元素和必须等于 h。逆变换也唯一。
        for s in range(n):
            q, phase = divmod(s, 768)
            addr = tuple(q + (phase // 8 >= 3 * (c + 1)) for c in range(32))
            assert sum(addr) == s // 24
            assert addr == tuple((s // 24 + 31 - c) // 32 for c in range(32))
        for w in (wy, wr):
            points = [33 * i for i in range(w)]
            assert points[-1] + 33 <= n
            assert direct(n, rows, points)["same_row_fine"] == rows * w
    # 用所有小环的子集和全部距离阈值对照独立递归穷举。
    tests = 0
    for n in range(2, 12):
        for gap in range(n // 2 + 1):
            @lru_cache(None)
            def exact(points):
                if len(points) <= 1:
                    return 0
                best = exact(points[1:])
                for i in range(1, len(points)):
                    d = points[i] - points[0]
                    if min(d, n - d) <= gap:
                        best = max(best, 1 + exact(points[1:i] + points[i + 1:]))
                return best
            for w in range(1, n + 1):
                for points in combinations(range(n), w):
                    assert circular_pairs(n, points, gap) == exact(points)
                    tests += 1
    return tests


def evaluate(path):
    data = path.read_bytes()
    assert sha256(data).hexdigest() == SHA
    report = {"sha256": SHA, "checked_starts": sum(v[0] for v in LEVELS.values()),
              "small_cycle_tests": checks(), "groups": {}}
    results = defaultdict(list)
    for sample in json.loads(data):
        level, operand = sample["level"], sample["operand"]
        n, rows, wy, wr = LEVELS[level]
        points = sorted(sample["positions"])
        w = {"y": wy, "r2": wr}[operand]
        assert n == sample["n"] and w == len(set(points)) == len(points) == sample["w"]
        assert points[0] >= 0 and points[-1] < n
        z = direct(n, rows, points)
        for bits in (768, 1024, 1280):
            z[f"ideal_{bits}"] = ideal(n, rows, points, bits)
        assert z["ideal_1280"] <= z["ideal_1024"] <= z["ideal_768"] <= z["same_row_free"]
        results[level, w].append((sample["case"], z))
    assert len(results) == 6
    for (level, w), group in sorted(results.items()):
        assert sorted(i for i, _ in group) == list(range(100))
        n, rows, _, _ = LEVELS[level]
        stats = {"weight": w, "rows": rows, "samples": len(group),
                 "dual_issue": rows * ((w + 1) // 2 + 2), "worst_full_read": rows * w,
                 "lower_bound_witness_below_1472": witness(n, rows, w)}
        for tag in group[0][1]:
            values = [v[tag] for _, v in group]
            stats[tag] = {"min": min(values), "mean": sum(values) / len(values), "max": max(values)}
        report["groups"][f"{level}-{w}"] = stats
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--samples", type=Path, default=SAMPLES)
    parser.add_argument("--json", action="store_true", help="打印完整结果，不比较存档")
    args = parser.parse_args()
    if not __debug__:
        raise SystemExit("校验须启用 assert，请去掉 -O")
    result = evaluate(args.samples)
    if args.json:
        print(json.dumps(result, indent=2))
    else:
        assert result == json.loads((HERE / "results.json").read_text())
        print("PASS 600 supports, 6 weights,", result["checked_starts"], "window starts,",
              result["small_cycle_tests"], "small matching checks")
