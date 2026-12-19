"""第 37 轮。用 UNISIM 回放 KEM 功能网表，逐条比对同版未加速 RTL 的可观察事件。"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re

from run import ARCHIVE, ARCHIVE_SHA, BUILD, LEVELS, execute, require, sha, sources
from score import events


def subset(raw, count):
    lines = raw.splitlines(keepends=True)
    require(int(lines[0]) == 7, "command count")
    end = 1
    for _ in range(count):
        _, _, _, n_in, n_out, _ = map(int, lines[end].split())
        end += 1 + n_in + n_out
    require(end <= len(lines), "vectors truncated")
    return f"{count}\n".encode() + b"".join(lines[1:end])


def ports(reference, count):
    require(len(reference) == 23, "expected seven RTL events")
    result = [reference[0]]
    for i in range(count):
        k = 3 * i + 1
        timing, passed = reference[k + 1].split(), reference[k + 2].split()
        # TRI_PORTS 下没有层次计数器，保留首末拍、接口停顿与输出字数。
        timing[5:7] = ["0", "0"]
        passed[5:8] = ["0", "0", "0"]
        result.extend([reference[k], " ".join(timing), " ".join(passed)])
    result.append(f"TRI KEM PASS commands={count} invalid_commands=2 reset=1")
    return result


def reference_events(args, data):
    logs = {}
    if args.tag == "ahead":
        for level in LEVELS:
            logs[level] = data[f"tb/hqc{level}/events.txt"].decode().splitlines()
    else:
        # 依赖同候选的整机 RTL 冒烟记录，只取已通过计分的日志。
        trial = args.rtl_root / args.tag
        receipt = json.loads((trial / "result.json").read_bytes())
        require(receipt["tag"] == args.tag and receipt["archive"] == ARCHIVE_SHA, "RTL reference")
        require(receipt["inputs"] == {p: sha(b) for p, b in data.items()}, "different RTL sources")
        for level in LEVELS:
            name = f"hqc{level}/run.log"
            raw = (trial / name).read_bytes()
            require(sha(raw) == receipt["logs"][name], f"changed {name}")
            logs[level] = events(raw.decode().splitlines())
    return {n: ports(ref, args.count) for n, ref in logs.items()}


def verify_netlist(net, sources_by_name):
    raw = net.read_bytes()
    require(b"module hqc_tri_kem" in raw and b"write_verilog -mode funcsim" in raw,
            "expected Vivado hqc_tri_kem functional netlist")
    parts = sorted(set(re.findall(r"^  ([A-Z][A-Z0-9_]+) ", raw.decode(), re.M)))
    require("FDRE" in parts and not any(p.startswith("DSP") for p in parts), "primitive set")
    # 原构建区如有同目录源码，则核对完整清单。对单独复制的文件只记录散列与端口结果。
    has_snapshot = (net.parent / "rtl/sources.f").is_file()
    if has_snapshot:
        for name, content in sources_by_name.items():
            if name.startswith("rtl/"):
                require((net.parent / name).read_bytes() == content, f"netlist source mismatch {name}")
    return sha(raw), parts, has_snapshot


def simulate(args, reference, data, level):
    work = args.out / f"hqc{level}"
    vector = subset(data[f"tb/hqc{level}/vectors.txt"], args.count)
    if not args.check:
        work.mkdir()
        (work / "vectors.txt").write_bytes(vector)
        execute([args.out / "simv"], work, "run.log")
    log = (work / "run.log").read_bytes()
    text = log.decode(errors="replace")
    require(vector == (work / "vectors.txt").read_bytes(), f"{work} inputs")
    require(text.count("$finish at simulation time") == 1 and
            not re.search(r"^(?:Fatal|Error|MISMATCH)", text, re.M | re.I), work)
    observed = events(text.splitlines())
    for new, old in zip(observed, reference[level], strict=True):
        require(new == old, f"{work} got {new} expected {old}")
    core = [int(s.split()[4]) for s in observed if s.startswith("TIMING ")]
    print("PASS", args.tag, level, core, flush=True)
    return dict(core=core, vectors=sha(vector), log=sha(log), events=sha("\n".join(observed).encode()))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--netlist", type=Path, required=True)
    parser.add_argument("--tag", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--rtl-root", type=Path, default=BUILD)
    parser.add_argument("--archive", type=Path, default=ARCHIVE)
    parser.add_argument("--jobs", type=int, choices=(1, 2, 3), default=3)
    parser.add_argument("--count", type=int, choices=range(1, 8), default=7,
                        help="每档按原顺序回放前 N 条")
    parser.add_argument("--check", action="store_true", help="用已有日志核验，无需 VCS")
    args = parser.parse_args()
    require(re.fullmatch("[a-z0-9_]+", args.tag), args.tag)
    out, net = args.out.resolve(), args.netlist.resolve()
    args.out = out
    data = sources(args.archive, args.tag)
    expected = reference_events(args, data)
    net_sha, parts, snapshot = verify_netlist(net, data)
    bench = out / "tb_tri_kem.sv"
    if not args.check:
        out.mkdir(parents=True)
        bench.write_bytes(data["tb/tb_tri_kem.sv"])
        lib = Path(os.environ["VIVADO_HOME"]).resolve() / "data/verilog/src"
        models = [lib / "glbl.v", *[lib / "unisims" / f"{p}.v" for p in parts]]
        cmds = {
            "unisim": ["vlogan", "-full64", "+v2k", "-timescale=1ns/1ps", *map(str, models), str(net)],
            "bench": ["vlogan", "-full64", "-sverilog", "-timescale=1ns/1ps",
                      "+define+TRI_PORTS", bench.name],
            "compile": ["vcs", "-full64", "-timescale=1ns/1ps", "tb_tri_kem", "glbl", "-o", "simv"],
        }
        for name, cmd in cmds.items():
            execute(cmd, out, name + ".log")
            print("complete", name, flush=True)
        meta = dict(commands=cmds, models={p.name: sha(p.read_bytes()) for p in models},
                    netlist=net_sha, executable=sha((out / "simv").read_bytes()))
        (out / "commands.json").write_text(json.dumps(meta, indent=2) + "\n")
    require(bench.read_bytes() == data["tb/tb_tri_kem.sv"], "wrong testbench")
    with ThreadPoolExecutor(args.jobs) as pool:
        tasks = {n: pool.submit(simulate, args, expected, data, n) for n in reversed(LEVELS)}
        levels = {str(n): tasks[n].result() for n in LEVELS}
    meta = json.loads((out / "commands.json").read_bytes())
    require(net_sha == sha(net.read_bytes()) == meta["netlist"], "netlist changed")
    require(meta["executable"] == sha((out / "simv").read_bytes()), "simulation changed")
    result = dict(tag=args.tag, netlist=net_sha, sdf=False, snapshot=snapshot,
                  count=args.count, commands=args.count * 3, rejects=max(0, args.count - 3) * 3,
                  levels=levels, bench=sha(bench.read_bytes()), archive=ARCHIVE_SHA,
                  logs={name: sha((out / name).read_bytes()) for name in
                        ["commands.json", "unisim.log", "bench.log", "compile.log"]})
    receipt = out / "result.json"
    if not args.check:
        with receipt.open("x") as f:
            f.write(json.dumps(result, indent=2) + "\n")
    require(json.loads(receipt.read_bytes()) == result, "different receipt")
    print("PASS", args.tag, result["commands"], "commands,", result["rejects"],
          "rejects, 6 invalid commands, 3 resets, no SDF", flush=True)


if __name__ == "__main__":
    main()
