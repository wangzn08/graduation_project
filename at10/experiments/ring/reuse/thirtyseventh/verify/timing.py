"""第 37 轮。额外九个连续装载向量。独立预测每个输出沿，支持布线后功能网表。"""
import argparse
from pathlib import Path
import json
import os
import random
import subprocess
from run import Case, GEOMETRY, HERE, FIELDS, check, command, digest

ROOT = HERE.parent
BUILD = ROOT.parents[3] / "build/reuse/thirtyseventh"


def schedule(tag, n, w):
    rows, extra, _, _ = GEOMETRY[n]
    words = (n + 127) // 128
    width = 736
    if tag == "row":
        width = 896
        rows = (n + width - 1) // width
        extra = 7
    slots = w if tag in ("single", "lean") else (w+1)//2 + 2
    result = []
    for r in range(rows):
        first = words + extra + (r+1)*slots + 13
        until = words if r == rows-1 else (r+1)*width//128
        result.extend(range(first, first + until - len(result)))
    return result


def vectors(tag, work, gate):
    rng = random.Random(370896)
    expected = []
    with (work / "input.txt").open("x") as f:
        for n in GEOMETRY:
            key, enc = GEOMETRY[n][-2:]
            weights = [key-1] if gate else [key-1, key, enc]
            for w in weights:
                edges = schedule(tag, n, w)
                # 环首、跨页和最后一个可能的物理起点，覆盖两种页宽。
                support = [704, 1472, 1, 0, n-1]
                for size in (768, 1024):
                    for q in (1, 16, 32, n//size):
                        for offset in (-1, 0, 1):
                            pos = (-(size*q+offset)) % n
                            if pos not in support:
                                support.append(pos)
                while len(support) < w:
                    pos = rng.randrange(n)
                    if pos not in support:
                        support.append(pos)
                x = rng.getrandbits(128*len(edges))
                prod = Case(n, support, x).product()
                idx = len(expected)
                print(idx,n,w,0,0,0,0,file=f)
                print(*(f"{p:x}" for p in support), file=f)
                for tick in edges:
                    print(f"{x%(1<<128):032x} {prod%(1<<128):032x} {tick}", file=f)
                    x >>= 128
                    prod >>= 128
                expected.append([idx,n,w,0,0,0,0,edges[0],edges[-1],len(edges),w,len(edges)])
    return expected


def run(tag, gate):
    target = (BUILD.parent / "thirtysixth/physical/solo2") if tag == "first" else BUILD / "physical" / tag
    work = BUILD / ("gate" if gate else "timing") / tag
    work.mkdir(parents=True)
    expected = vectors(tag, work, gate)
    meta = {"tag":tag, "gate":gate, "source":digest(target/"sources.sha")}
    subprocess.run(["sha256sum","--quiet","-c","sources.sha"],cwd=target,check=True)
    if gate:
        vlib = Path(os.environ["VIVADO_HOME"]) / "data/verilog/src"
        net = target / "physical.v"
        check("ROUTE_COMPLETE" in (target/"route.log").read_text(), "no route")
        meta["netlist"] = digest(net)
        command(["vlogan","-full64","+v2k","-timescale=1ns/1ps",vlib/"glbl.v",net,
                 "-y",vlib/"unisims","+libext+.v"],work,"unisim.log")
        command(["vlogan","-full64","-sverilog","-timescale=1ns/1ps",HERE/"tb_product.sv"],work,"bench.log")
        command(["vcs","-full64","-timescale=1ns/1ps","tb_product","glbl","-o","simv"],work,"compile.log")
        sim = work / "simv"
    else:
        base = BUILD / "verify" / tag
        run_data = json.loads((base/"result.json").read_text())
        sim = base / "simv"
        check(digest(sim)==run_data["logs"]["simv"], "RTL executable changed")
        for name,value in run_data["files"].items():
            check(digest(Path(name))==value, name)
    logs = command([sim],work,"sim.log")
    actual = [list(map(int,s.split()[1:])) for s in logs if s.startswith("RING ")]
    check(actual==expected and f"PASS {len(expected)} 0" in logs, "timing or data error")
    meta.update(rows=[dict(zip(FIELDS,t,strict=True)) for t in actual],
                bench=digest(HERE/"tb_product.sv"), simv=digest(sim), log=digest(work/"sim.log"),
                vectors=digest(work/"input.txt"))
    (work/"result.json").write_text(json.dumps(meta,indent=2)+"\n")
    print("PASS", tag, "gate" if gate else "rtl", [row[8] for row in actual])


if __name__=="__main__":
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("tag",choices=["first","lean","dual","tdp","single","wide","row"])
    cli.add_argument("--gate",action="store_true")
    args=cli.parse_args()
    run(args.tag,args.gate)
