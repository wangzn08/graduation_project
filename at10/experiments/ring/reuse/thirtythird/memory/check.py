"""重跑 RAM 行为对照，核对单次 OOC 综合的工具日志、层次资源和输入摘要。"""
from collections import Counter
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import json
import re
import subprocess

HERE = Path(__file__).resolve().parent
SOURCES = "hqc_memory_probe.sv tb_memory.sv synth.tcl clock.xdc run.sh".split()
REPORTS = "sources.txt simulation.txt synth.txt hierarchy.rpt".split()
RESULT = HERE / "results.json"
TOP = "hqc_memory_probe"
INSTANCES = ("branch_512", "mux_512", "branch_1024", "mux_1024")
FIELDS = "lut logic lutram srl ff ramb36 ramb18 dsp".split()


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(name):
    return sha256((HERE / name).read_bytes()).hexdigest()


def simulation():
    with TemporaryDirectory() as tmp:
        sim = Path(tmp) / "sim"
        subprocess.run(["iverilog", "-g2012", "-s", "tb_memory", "-o", sim, *SOURCES[:2]],
                       cwd=HERE, check=True)
        log = subprocess.check_output(["vvp", sim], cwd=HERE, text=True)
    pattern = r"^MEMORY PASS .+$"
    expected = ("MEMORY PASS instances=4 checked=9216 idle=2048 collisions=4096 "
                "both_same=1024 both_diff=2048")
    for text in (log, (HERE / "simulation.txt").read_text()):
        require(re.findall(pattern, text, re.M) == [expected] and "FATAL" not in text,
                "Icarus sweep or read-first check")
    return expected


def utilization(report):
    for title, value in (("Tool Version", "Vivado v.2019.1 "), ("Design", TOP),
                         ("Device", "7a200tfbg484-3"), ("Design State", "Synthesized")):
        require(re.search(r"^\| " + title + r"\s*:\s*" + re.escape(value), report, re.M), title)
    header = "Instance Module Total LUTs Logic LUTs LUTRAMs SRLs FFs RAMB36 RAMB18 DSP48 Blocks"
    require(header in " ".join(report.replace("|", " ").split()), "unexpected resource columns")
    rows = {}
    for line in report.splitlines():
        fields = [s.strip() for s in line.strip("|").split("|")]
        if fields[0] not in (TOP, *INSTANCES):
            continue
        name, module, *counts = fields
        require(name not in rows, "duplicate hierarchy")
        if name != TOP:
            require(module.startswith("hqc_ram_" + name.split("_")[0]), "module/instance mismatch")
        values = dict(zip(FIELDS, map(int, counts), strict=True))
        require(values["lut"] == values["logic"] + values["lutram"] + values["srl"], "LUT sum")
        rows[name] = values
    require(set(rows) == {TOP, *INSTANCES}, "missing memory instance")
    for field in FIELDS:
        require(rows[TOP][field] == sum(rows[i][field] for i in INSTANCES), "top vs children "+field)
    return rows


def inspect():
    manifest = "".join(f"{digest(p)}  {p}\n" for p in SOURCES)
    require(manifest == (HERE / "sources.txt").read_text(), "stale synthesis sources")
    passed = simulation()
    log = (HERE / "synth.txt").read_text()
    available = re.findall(r"^MEM_AVAILABLE_KIB (\d+)$", log, re.M)
    require(len(available) == 1 and int(available[0]) >= 8388608, "available memory")
    require("Vivado v2019.1 " in log and "SW Build 2552052" in log, "tool version")
    commands = re.findall(r"^Command: synth_design (.+)$", log, re.M)
    require(commands == ["-mode out_of_context -top hqc_memory_probe -part xc7a200tfbg484-3 "
                         "-flatten_hierarchy none"], "single OOC synthesis")
    require(not re.search(r"^(?:ERROR:|CRITICAL WARNING:|Command: (?:place|route)_design)", log, re.M),
            "unexpected diagnostic or implementation")
    for mark in ("synth_design completed successfully", "MEMORY_SYNTH_COMPLETE"):
        require(log.splitlines().count(mark) == 1, "incomplete synthesis")
    warnings = Counter(re.findall(r'^WARNING: \[Synth 8-6849\].*?for RAM "([^"]+)"', log, re.M))
    blocks = re.findall(r"^BLOCK (.+)$", log, re.M)
    rows = utilization((HERE / "hierarchy.rpt").read_text())
    require(len(blocks) == rows[TOP]["ramb36"] + rows[TOP]["ramb18"], "block instance count")
    require(warnings == {"branch_512/mem_reg": 6, "branch_1024/mem_reg": 6},
            "unexpected block inference diagnostics")
    for depth, count in ((512, 2), (1024, 4)):
        branch = rows[f"branch_{depth}"]
        mux = rows[f"mux_{depth}"]
        require(branch["lutram"] and not (branch["ramb36"] or branch["ramb18"]), "branch mapping")
        require(mux["ramb36"] == count and not (mux["lutram"] or mux["ramb18"]), "mux mapping")
        cells = [b for b in blocks if b.startswith(f"mux_{depth}/")]
        require(len(cells) == count and all(" RAMB36E1 READ_FIRST " in b for b in cells),
                "RAMB36E1 write port mode")
    return dict(resources=rows, simulation=passed, warnings_6849=dict(warnings), bram=blocks,
                evidence={name: digest(name) for name in REPORTS})


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--record", action="store_true", help="首次记录经过复核的结果")
    args = cli.parse_args()
    results = inspect()
    if args.record:
        with RESULT.open("x") as out:
            out.write(json.dumps(results, indent=2)+"\n")
    require(results == json.loads(RESULT.read_bytes()), "memory evidence differs from receipt")
    print(results["simulation"])
    for name in INSTANCES:
        row = results["resources"][name]
        print(name, "LUT/LUTRAM/FF/RAMB36/RAMB18", *(row[k] for k in ("lut", "lutram", "ff", "ramb36", "ramb18")))
