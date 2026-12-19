"""独立重算 v5.1 支撑，验证 33、34 两版 RTL 的随机字消耗、写入顺序和周期。"""
from hashlib import sha256, sha3_256, sha3_512, shake_256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import json
import subprocess
import sys

HERE = Path(__file__).resolve().parent
TOP = HERE.parent
BASE = HERE / "baseline.sv"
RTL = TOP / "rtl/shared/sampler/hqc_tri_support.sv"
TB = HERE / "tb_hqc51_sampler.sv"
SEEDS = HERE / "seeds.txt"
RECEIPT = HERE / "results.json"
PARAMS = {1: (17669, 67, 76), 3: (35851, 101, 114), 5: (57637, 132, 150)}


def require(ok, why):
    if not ok:
        raise ValueError(why)


def extract(source):
    """由第 33 轮已校验的 KAT 和输入流提取测试种子。"""
    sys.path.insert(0, str(source / "kat"))
    import reference as ref
    receipt = json.loads(ref.RECEIPT.read_bytes())
    lines = []
    for level in PARAMS:
        _, k = ref.PARAMS[level]
        for i, (case, data) in enumerate(zip(ref.load(level), ref.inputs(level, receipt), strict=True)):
            require(data[:32] == case["sk"] and data[-16:] == case["ct"][-16:], "KAT seed or salt")
            pke = shake_256(case["sk"] + bytes([k])).digest(32)
            secret = sha3_512(pke+b"\x02").digest()[:32]
            h = sha3_256(case["pk"]+b"\x01").digest()
            g = sha3_512(h+data[32:]+b"\0").digest()
            require(g[:32] == case["ss"], "KAT encapsulation")
            lines.append(f"{level} {i} {secret.hex()} {g[32:].hex()}")
    require((source / RTL.relative_to(TOP)).read_bytes() == BASE.read_bytes(), "baseline source")
    return "\n".join(lines)+"\n"


def directed(n, w, enc, style):
    """额外输入覆盖阈值、桶边界、最大冲突以及接近满重时的一连串补抽。"""
    out = bytearray()
    for g in range(2 + enc):
        if enc:
            if style == "edges":
                values = ([0, 2**32-1, 2**31, 2**31-1] * w)[g:g+w]
            elif style == "flood":
                values = [2**32-1]*w
            elif style == "late":
                values = [0]*w
            else:
                values = []
                for i in range(w):
                    target = max(i, 127+(i+g)%2)
                    values.append(((target-i)*2**32 + (n-i)-1) // (n-i))
        else:
            t = 2**24//n*n
            if style == "edges":
                values = [t-1, t, t+1, 2**24-1, n-1, n, 0, 2*n, t-2, 127, 128]
                if g:
                    values.reverse()
                # 0、n-1、n-2、127、128 已出现，补足其余位置。
                values += [i for i in range(1, w) if i not in (127, 128)][:w-5]
            elif style == "flood":
                values = [t]*211 + [0]*(2*w+31) + list(range(1, w))
            elif style == "late":
                values = list(range(w-1))+[n]*257+[t+1, n-1]
            else:
                values = [(n-1-i) if g else i for i in range(w)]
        for value in values:
            out.extend(value.to_bytes(4 if enc else 3, "little"))
    return bytes(out)+b"\xa5"*8


def oracle(level, enc, stream, pace):
    n, w, wr = PARAMS[level]
    weight = wr if enc else w
    size = 4 if enc else 3
    threshold = (1 << 24)//n*n
    pos = rejects = retries = patches = 0
    support = []
    for _ in range(2+enc):
        group = []
        while len(group) < weight:
            x = int.from_bytes(stream[pos:pos+size], "little")
            pos += size
            require(pos <= len(stream), "short input")
            if enc:
                i = len(group)
                group.append(i + x*(n-i)//2**32)
            elif x >= threshold:
                rejects += 1
            elif x % n in group:
                retries += 1
            else:
                group.append(x % n)
        if enc:
            for i in reversed(range(weight)):
                if group[i] in group[i+1:]:
                    group[i] = i
                    patches += 1
        require(len(set(group)) == weight and all(0 <= i < n for i in group), "support")
        support.extend(group)
    words = (pos+7)//8
    require(8*words <= len(stream) and words <= 4096, "insufficient stream")
    rest = int.from_bytes(stream[pos:8*words], "little")
    lines = [f"{level//2} {enc} {weight} {words} {n//128} {pace} {words*8-pos} {rest:x}"]
    lines.extend(stream[i:i+8][::-1].hex() for i in range(0, pos, 8))
    lines.extend(map(str, support))
    return lines, [words, len(support), rejects, retries, patches]


def vectors(limit=100):
    seeds = {}
    for line in SEEDS.read_text().splitlines():
        level, case, d, theta = line.split()
        seeds[int(level), int(case)] = bytes.fromhex(d), bytes.fromhex(theta)
    require(len(seeds) == 300, "KAT coverage")
    lines, meta = [], []
    for case in [*range(limit), "edges", "flood", "late", "boundary"]:
        for enc in (0, 1):
            for level, (n, w, wr) in PARAMS.items():
                if isinstance(case, int):
                    data = shake_256(seeds[level, case][enc]).digest(4096)
                    pace = 1
                else:
                    data = directed(n, wr if enc else w, enc, case)
                    pace = 2 if case in ("edges", "late") else 0
                block, expected = oracle(level, enc, data, pace)
                lines.extend(block)
                meta.append((case, enc, level, expected))
    return "\n".join([str(len(meta)), *lines, ""]).encode(), meta


def simulate(folder, source, meta):
    subprocess.run(["iverilog", "-g2012", "-Wall", "-s", "tb_hqc51_sampler", "-o", "sim", source, TB],
                   cwd=folder, check=True)
    proc = subprocess.run(["vvp", "sim"], cwd=folder, text=True, stdout=subprocess.PIPE)
    output = proc.stdout
    require(not proc.returncode and f"SAMPLER PASS trials={len(meta)} resets=2" in output.splitlines(),
            output[-600:])
    rows = [line.split()[1:] for line in output.splitlines() if line.startswith("SAMPLE ")]
    stats = {}
    for i, ((case, enc, level, expected), row) in enumerate(zip(meta, rows, strict=True)):
        idx, *counts, waits, edges = map(int, row)
        require(idx == i and counts == expected and waits >= 0 and edges > waits, (i, counts, expected))
        stats[case, enc, level] = edges, waits
    return stats


def summarize(limit):
    data, meta = vectors(limit)
    with TemporaryDirectory() as work:
        (Path(work) / "samples.txt").write_bytes(data)
        old = simulate(work, BASE, meta)
        new = simulate(work, RTL, meta)
    by_level, extremes = {}, []
    for level in PARAMS:
        rows = {}
        for enc, name in enumerate(("secret", "ephemeral")):
            series = {}
            for revision, stats in (("r33", old), ("r34", new)):
                edges = [stats[i, enc, level][0] for i in range(limit)]
                series[revision] = dict(first=edges[0], min=min(edges), max=max(edges), total=sum(edges))
            rows[name] = series
            require(series["r33"]["first"] == {1: (1024, 2021), 3: (1693, 3268),
                                              5: (2378, 4540)}[level][enc], "KAT 0 vs RTL profile")
        by_level[str(level)] = rows
    for case, enc, level, counts in meta:
        if isinstance(case, int):
            continue
        extremes.append(dict(case=case, enc=enc, level=level, counts=counts,
                             old=list(old[case, enc, level]), new=list(new[case, enc, level])))
    trace = json.dumps([[*old[c, e, l], *new[c, e, l]] for c, e, l, _ in meta]).encode()
    return dict(trials=len(meta), kat_per_level=limit, levels=by_level, extremes=extremes,
                timing_sha256=sha256(trace).hexdigest(), vectors_sha256=sha256(data).hexdigest(),
                sources={str(p.relative_to(TOP)): sha256(p.read_bytes()).hexdigest()
                         for p in (BASE, RTL, TB, SEEDS, Path(__file__).resolve())})


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--source33", type=Path, help="重算并核对种子，指定第 33 轮目录或解包目录")
    cli.add_argument("--record", action="store_true", help="首次生成回执")
    args = cli.parse_args()
    if args.source33:
        expected = extract(args.source33.resolve())
        if args.record and not SEEDS.exists():
            with SEEDS.open("x") as out:
                out.write(expected)
        require(SEEDS.read_text() == expected, "KAT seed material")
    result = summarize(100)
    if args.record:
        with RECEIPT.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    require(result == json.loads(RECEIPT.read_bytes()), "sampler receipt")
    print("PASS sampler", result["trials"], "trials per version, 2 interruptions per version")
    for level, rows in result["levels"].items():
        print(level, *(f'{name} {s["r33"]["total"]/100:.2f} -> {s["r34"]["total"]/100:.2f}'
                       for name, s in rows.items()))
