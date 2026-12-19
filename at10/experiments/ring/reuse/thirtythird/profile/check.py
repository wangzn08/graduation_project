"""从逐沿控制记录重建官方样本 0 的互斥阶段，与未插桩的 KAT 日志对照。"""
from collections import Counter
from hashlib import sha256
from pathlib import Path
import argparse
import json
import re

from run import FLAGS, TOPS, HERE, FOLDER, MONITOR, kat, sources, vectors

RESULT = HERE / "results.json"
JOBS = "kdf split secret public H G ephemeral J".split()
PKE = "keygen encrypt decrypt".split()
ORDER = [
    "kdf split secret public keygen flush",
    "public H G ephemeral encrypt flush",
    "kdf split secret public keygen decrypt H G ephemeral encrypt J flush",
]
require = kat.require


def evidence(folder):
    data, meta = vectors()
    cmd = json.loads((folder / "commands.json").read_bytes())
    original = json.loads((kat.TRIAL / "compile.json").read_bytes())
    require(cmd["sources"] == sources() and original["sources"] == kat.snapshot(), "source binding")
    require(cmd["vectors"] == sha256(data).hexdigest() and cmd["models"] == original["models"],
            "KAT inputs or model digests")
    if not kat.ARCHIVE:
        require((folder / "vectors.txt").read_bytes() == data, "vectors")
        require(kat.digest(folder / "simv") == cmd["executable"], "VCS executable")
    compile_log = (folder / "compile.log").read_text()
    files = re.findall(r"^Parsing design file '(.*)'$", compile_log, re.M)
    suffixes = [str(p.relative_to(kat.SRC)) for p in [*kat.RTL, kat.BENCH, MONITOR]]
    suffixes += ["glbl.v", "unisims/LUT6_2.v"]
    require(all(f.endswith("/"+s) for f, s in zip(files, suffixes, strict=True)), "compiled files")
    require(cmd["cmd"] == FLAGS+files+TOPS and cmd["run"] == ["./simv"], "commands")
    log = (folder / "run.log").read_text()
    require(not re.search(r"^(?:MISMATCH|Error|Fatal|Warning)", compile_log+log, re.M|re.I), "VCS")
    require(log.splitlines().count("TRI KEM PASS commands=9 invalid_commands=2 reset=1") == 1
            and "$finish at simulation time" in log, "run completion")
    base = (kat.TRIAL / "part00/run.log").read_text()
    pattern = r"^(?:TIMING|PASS) .+$"
    lines = re.findall(pattern, log, re.M)
    require(len(lines) == 18 and lines == re.findall(pattern, base, re.M)[:18],
            "profile vs original KAT timing or output counts")
    return meta, lines


def decompose(seq, spec, timing, passed, edges):
    level, _, op, ni, no, _ = spec
    index, load, first, core, saved, checked = map(int, timing.split()[1:])
    index2, elapsed, idle_in, idle_out, _, _, _, got = map(int, passed.split()[1:])
    require(index == index2 == seq and not (idle_in or idle_out) and load == ni and got == no,
            "command order or stalls")
    require(core == first-load-1 and elapsed == first+no, "edge boundaries")
    stages, counts, order = Counter(), Counter(), []
    for i in range(elapsed):
        raw = next(edges, b"")
        require(len(raw) == 11 and raw[-1:] == b"\n", f"trace command {seq}, edge {i}")
        value = int(raw, 16)
        require(value >> 32 == seq*16+(level//2)*4+op, "command tag")
        state, job, pke, sampler, sponge, mul = [(value >> shift) & 15 for shift in (28, 24, 20, 16, 12, 8)]
        issue, save, take, check, inp, out, busy, second = [(value >> b) & 1 for b in reversed(range(8))]
        require(inp == (0 < i <= load) and out == (i >= first), "I/O handshake")
        require(0 <= sampler <= 8 and sponge <= 3 and mul <= 5 and busy == (mul != 0),
                "submodule state")
        if i <= load or i >= first:
            require(state == (0 if i == 0 else 1 if i <= load else 10) and
                    not (busy or issue or save or check), "I/O state")
            continue
        if 2 <= state <= 5:
            require(job < 8 and pke == 3, "sponge tag")
            name = JOBS[job]
        elif 6 <= state <= 8:
            require(job == 8 and pke < 3, "PKE tag")
            name = PKE[pke]
        else:
            require(state == 9 and job == 8 and pke == 3, "flush state")
            name = "flush"
        if not order or order[-1] != name:
            order.append(name)
        stages[name] += 1
        require(not issue or busy, "dot issue outside multiplier")
        require(not busy or state == 7, "multiplier outside PKE RUN")
        require(not (sampler or take or save) or job in (2, 6), "sampler outside sampling")
        require(not check or (op == 2 and pke == 1), "comparison outside re-encryption")
        counts["mul_busy"] += busy
        counts["mul_input"] += mul == 1
        counts["dot_issue"] += issue
        counts["second_issue"] += issue and second
        counts["sampler_clear"] += sampler == 1
        counts["sampler_wait"] += take and not (state == 5 and sponge == 3)
        counts["sampler_save"] += save
        counts["fo_compare"] += check
        counts["prep"] += state == 3
        counts["prep_ready"] += state == 3 and sponge == 1
        counts["hj_prep_ready"] += state == 3 and sponge == 1 and job in (4, 7)
        counts["absorb_accept"] += state == 4 and sponge == 1
    require(order == ORDER[op].split() and stages["flush"] == 1 and sum(stages.values()) == core,
            "stage sequence or sum")
    n, w, wr = {1: (17669, 67, 76), 3: (35851, 101, 114), 5: (57637, 132, 150)}[level]
    rows = (n+895)//896
    kg, enc = rows*((w+1)//2), rows*((wr+1)//2)
    require(counts["dot_issue"] == (kg, 2*enc, 2*kg+2*enc)[op] and
            counts["second_issue"] == (0, enc, enc)[op], "row-pair issue count")
    # Encaps 和重加密的第二乘先等 second_q 有效，IN 状态比稠密输入字数多一拍。
    require(counts["mul_input"] == (n//128+1)*(1, 2, 4)[op] + (op != 0), "multiplier IN edges")
    require(counts["prep"] == counts["absorb_accept"], "absorbed words")
    require(counts["sampler_clear"] == (n//128+1)*(2, 3, 5)[op], "bitmap clear")
    require(counts["sampler_save"] == saved == (2*w, 3*wr, 2*w+3*wr)[op], "sample count")
    require(counts["fo_compare"] == checked == (ni-3 if op == 2 else 0), "FO count")
    return dict(level=level, operation=kat.OPS[op], core=core, elapsed=elapsed,
                stages=dict(stages), counters=dict(counts))


def summarize(folder):
    meta, lines = evidence(folder)
    with (folder / "edges.hex").open("rb") as edges:
        rows = [decompose(i, spec, *lines[2*i:2*i+2], edges) for i, spec in enumerate(meta)]
        require(not edges.read(), "trailing edges")
    totals = {}
    for level in (1, 3, 5):
        group = [row for row in rows if row["level"] == level]
        stages, counters = Counter(), Counter()
        for row in group:
            stages.update(row["stages"])
            counters.update(row["counters"])
        core = sum(row["core"] for row in group)
        sample = stages["secret"] + stages["ephemeral"]
        hashes = sum(stages[k] for k in JOBS) - sample
        pke = sum(stages[k] for k in PKE)
        require(core == sample + hashes + pke + stages["flush"], "aggregate sum")
        totals[str(level)] = dict(core=core, sampling=sample, hashes=hashes, pke=pke,
                                  flush=stages["flush"], counters=dict(counters))
    hashes = {p: kat.digest(folder / p) for p in ("edges.hex", "commands.json", "compile.log", "run.log")}
    return dict(commands=rows, totals=totals, evidence=hashes)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    group = cli.add_mutually_exclusive_group()
    group.add_argument("--record", action="store_true", help="在工作区首次保存结果")
    group.add_argument("--replay", type=Path, help="复核新目录中的 VCS 重跑结果")
    args = cli.parse_args()
    require(not kat.ARCHIVE or not (args.record or args.replay), "archive is read-only")
    result = summarize(args.replay or FOLDER)
    if args.record:
        with RESULT.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    expected = json.loads(RESULT.read_bytes())
    if args.replay:
        for data in (expected, result):
            data["evidence"] = data["evidence"]["edges.hex"]
    require(result == expected, "profile receipt")
    print("PASS 9 commands vs KAT part00, mutually exclusive core counts",
          [r["core"] for r in result["totals"].values()])
