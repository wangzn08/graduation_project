"""第 37 轮。用统一的端口测试比较独立环乘 RTL，在新目录保留每一笔读写记录。"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from hashlib import sha256
import json
import os
from pathlib import Path
import random
import runpy
import subprocess


HERE = Path(__file__).resolve().parent
R34 = HERE.parents[1] / "thirtyfourth/ring/test.py"
BASE_DIGEST = "debccad38b3d56a4bd0ad9ca7e1baeab0efbeb79db887bb441dd5be0a86cddfd"
GEOMETRY = {17669: (24, 5, 67, 76), 35851: (49, 5, 101, 114), 57637: (79, 6, 132, 150)}
FIELDS = "id n weight keep resident gap abort first cycles outputs positions dense".split()


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def check(condition, message):
    if not condition:
        raise ValueError(message)


def last_input(count, gap, period, skip):
    tick = 0
    while count:
        if not gap or tick % period != skip:
            count -= 1
        tick += 1
    return tick


@dataclass
class Case:
    n: int
    support: list[int]
    raw: int
    keep: int = 0
    resident: int = 0
    gap: int = 0
    abort: int = 0

    def product(self):
        mask = (1 << self.n) - 1
        x = self.raw & mask
        y = 0
        for p in self.support:
            y ^= ((x << p) | (x >> (self.n - p))) & mask
        return y

    def edges(self):
        rows, extra, _, _ = GEOMETRY[self.n]
        weight = len(self.support)
        words = (self.n + 127) // 128
        steps = (weight + 1) // 2 + 2
        pos = 0 if self.keep else last_input(weight, self.gap, 3, 0) + 9
        load = 0 if self.resident else last_input(words, self.gap, 5, 1) + extra
        edges = []
        for row in range(rows):
            first = max(pos, load) + (row + 1) * steps + 13
            count = words - len(edges) if row == rows - 1 else (5 if row % 4 == 0 else 6)
            edges.extend(range(first, first + count))
        return edges

    def write(self, stream, idx):
        edges = self.edges()
        print(idx, self.n, len(self.support), self.keep, self.resident, self.gap, self.abort, file=stream)
        print(*(f"{v:x}" for v in self.support), file=stream)
        y = self.product()
        for j, edge in enumerate(edges):
            x_word = (self.raw >> (128 * j)) & ((1 << 128) - 1)
            y_word = (y >> (128 * j)) & ((1 << 128) - 1)
            print(f"{x_word:032x} {y_word:032x} {edge}", file=stream)


def baseline(path):
    # 原样生成第 36 轮 36 条输入，核对原摘要和每个参考字。
    runpy.run_path(str(R34))["generate"](path, 9)
    check(digest(path) == BASE_DIGEST, "R36 vectors differ, use the workspace Python 3.11")
    records = []
    with path.open() as f:
        for _ in range(36):
            n, w, keep, gap = map(int, f.readline().split())
            support = [int(s, 16) for s in f.readline().split()]
            x = y = 0
            for j in range((n + 127) // 128):
                a, b = f.readline().split()
                x |= int(a, 16) << (128 * j)
                y |= int(b, 16) << (128 * j)
            c = Case(n, support, x, keep=keep, gap=gap)
            check(len(support) == w and c.product() == y, "R36 vector mismatch")
            records.append(c)
    return records


def directed():
    rng = random.Random(3701)
    records = []
    for phase, n in enumerate((57637, 35851, 17669), 1):
        _, _, key, enc = GEOMETRY[n]

        def support(w):
            # 令第零行恰好读到页边界两侧。1 对应 n−1，触及末页延拓区。
            targets = [0, 1, 2, 15, 16, 23, 24, 735, 736, 767, 768, 769, n - 1]
            for page in (16, 24, 32, 48, 63, 64, 65, 74, 75):
                targets.extend(page * 768 + offset for offset in (-1, 0, 1))
            pos = list(dict.fromkeys([704, 1472] + [(-s) % n for s in targets if s < n]))
            while len(pos) < w:
                p = rng.randrange(n)
                if p not in pos:
                    pos.append(p)
            return pos

        padding = ((1 << (-n % 128)) - 1) << n
        x, z = rng.getrandbits(n) | padding, rng.getrandbits(n) | padding
        y, r2 = support(key), support(enc)
        records.extend([
            Case(n, y, rng.getrandbits(n), abort=phase),
            Case(n, y, x),
            Case(n, r2, x, resident=1, gap=1),
            Case(n, r2, z, keep=1, gap=1),
        ])
    return records


def command(args, cwd, logfile):
    log = cwd / logfile
    with log.open("x") as stream:
        result = subprocess.run(args, cwd=cwd, stdout=stream, stderr=subprocess.STDOUT)
    text = log.read_text(errors="replace")
    check(result.returncode == 0 and "Fatal:" not in text and "Error-" not in text,
          f"{log}\n{text[-1200:]}")
    return text.splitlines()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rtl", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=4, choices=(1, 2, 3, 4))
    parser.add_argument("--quick", action="store_true", help="只跑首三条和全部专项")
    parser.add_argument("--flex", action="store_true", help="允许改变输入等待和输出延迟")
    opts = parser.parse_args()
    out, rtl = opts.out.resolve(), opts.rtl.resolve()
    sources = sorted(rtl.glob("*.sv"))
    check("hqc_six_product.sv" in [s.name for s in sources], f"no product RTL at {rtl}")
    vlib = Path(os.environ["VIVADO_HOME"]) / "data/verilog/src"
    bench = HERE / "tb_product.sv"
    files = [*sources, bench, HERE / "run.py", R34]
    hashes = {str(s): digest(s) for s in files}
    out.mkdir(parents=True)
    cases = baseline(out / "r36.txt") + directed()
    # 每组都从完整输入开始，keep 和 resident 不会被分到不同的进程。
    groups = [range(3)] if opts.quick else [range(i, i + 12) for i in (0, 12, 24)]
    groups.append(range(36, len(cases)))
    build = ["vcs", "-full64", "-timescale=1ns/1ps", "-sverilog", f"+incdir+{rtl}",
             *map(str, sources), str(bench), str(vlib / "glbl.v"), "-y", str(vlib / "unisims"),
             "+libext+.v", "-top", "tb_product", "-top", "glbl", "-o", "simv"]
    launch = [str(out / "simv")] + (["+flex"] if opts.flex else [])
    command(build, out, "compile.log")
    print("compiled", out, flush=True)

    def simulate(indices):
        work = out / f"set{indices.start}"
        work.mkdir()
        with (work / "input.txt").open("x") as stream:
            for i in indices:
                case = cases[i]
                if case.keep or case.resident:
                    prev = cases[i - 1]
                    check(i > indices.start and prev.n == case.n and not prev.abort, "reuse before load")
                    check(not case.keep or prev.support == case.support, "wrong retained positions")
                    check(not case.resident or prev.raw == case.raw, "wrong retained dense operand")
                case.write(stream, i)
        lines = command(launch, work, "sim.log")
        rows = [dict(zip(FIELDS, map(int, s.split()[1:]), strict=True)) for s in lines if s.startswith("RING ")]
        aborted = sum(bool(cases[i].abort) for i in indices)
        check([r["id"] for r in rows] == list(indices) and f"PASS {len(rows)-aborted} {aborted}" in lines,
              f"unexpected result in {work}\n" + "\n".join(lines[-12:]))
        print("passed", work.name, len(rows) - aborted, "completed,", aborted, "resets", flush=True)
        return rows

    with ThreadPoolExecutor(opts.jobs) as pool:
        rows = [row for part in pool.map(simulate, groups) for row in part]
    check(all(digest(f) == hashes[str(f)] for f in files), "source changed during simulation")
    done = [row for row in rows if not row["abort"]]
    summary = dict(completed=len(done), resets=len(rows)-len(done), words=sum(r["outputs"] for r in done),
                   keep=sum(r["keep"] for r in done), resident=sum(r["resident"] for r in done))
    logs = [out / "simv", out / "compile.log", out / "r36.txt", *out.glob("set*/sim.log"),
            *out.glob("set*/input.txt")]
    output = dict(summary=summary, quick=opts.quick, flex=opts.flex, rows=rows, files=hashes, build=build,
                  launch=launch, logs={str(f.relative_to(out)): digest(f) for f in sorted(logs)})
    (out / "result.json").write_text(json.dumps(output, indent=2) + "\n")
    print("PASS", summary)


if __name__ == "__main__":
    main()
