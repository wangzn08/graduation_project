"""每版用各自的整机布线及三档各 100 组向量回执复核面积、耗时与 AT。"""
import argparse
from math import ceil
import json
import subprocess
import sys

from compare import HERE, BUILD, PREV, digest, check, match, routed_timing, read, complete


def hierarchy(path):
    text = path.read_text()
    check("Vivado v.2019.1 " in text and "7a200tfbg484-3" in text, path)
    result = {}
    for line in text.splitlines():
        fields = [x.strip() for x in line.strip("|").split("|")]
        if fields[0] in ("hqc_tri_kem","mul"):
            lut, logic, ram, srl, ff, b36, b18, dsp = map(int, fields[2:])
            check(lut==logic+ram+srl and dsp==0 and fields[0] not in result, line)
            bram = b36+b18/2
            eq = max(ceil((lut+848*bram)/4), ceil((ff+548*bram)/8))
            result[fields[0]] = dict(lut=lut, ff=ff, lutram=ram, bram36=bram, dsp=dsp, eslice=eq)
    check(set(result)=={"hqc_tri_kem","mul"}, path)
    return result


def operations(stats, ps, eslice):
    result = {}
    for name, op in stats["operations"].items():
        check(op["count"] == 100, name)
        interval = op["elapsed_without_stalls"]["mean"]*ps/1e6
        result[name] = dict(cycles=op["core"]["mean"], us=round(op["core"]["mean"]*ps/1e6, 6),
                            max_us=round(op["core"]["max"]*ps/1e6, 6), interval_us=round(interval, 6),
                            commands_per_s_per_eSlice=round(1e6/interval/eslice, 6))
    return result


def assemble(tag):
    root = BUILD/"system"/tag
    subprocess.run(["sha256sum","--quiet","-c","sources.sha"],cwd=root,check=True)
    for name,orig in (("build.tcl","physical/build.tcl"),("clock.xdc","physical/clock.xdc"),
                      ("guide","candidates/ahead/guide")):
        check(digest(root/name)==digest(PREV/orig), name)
    smoke = read(BUILD/"kem"/tag)
    for name,h in smoke["inputs"].items():
        if name.startswith("rtl/"):
            check(digest(root/name)==h, name)
    def verify(name,*args):
        subprocess.run([sys.executable,"-B",name,*args],cwd=HERE,check=True)
    if tag == "row":
        verify("regression/review.py")
        verify("regression/compare.py")
        verify("regression/reset/run.py")
        verify("regression/equivalence.py")
        model_root = BUILD/"regression"
    else:
        verify("lean_check/review_lean.py")
        model_root = BUILD/"lean_check"
    gate_path = BUILD/"kem"/("gate-"+tag)
    verify("kem/gate.py","--tag",tag,"--netlist",root/"physical.v","--out",gate_path,"--check")
    gate = read(gate_path)
    check(gate["commands"]==21 and gate["rejects"]==12 and gate["snapshot"], "gate")
    for netlist in ("physical.v","speed.v"):
        verify("kem/ready.py",root/netlist)
    check(complete(root,"synth") and "CMD_READY_DRIVER_PROTECTED" in (root/"route.log").read_text().splitlines(), "synthesis")
    timing = routed_timing(root)
    hierarchy_data = hierarchy(root/"area_hier.rpt")
    report = (root/"top25.rpt").read_text()
    critical = {p:match(r"^  "+p+r":\s+(\S+)",report) for p in ("Source","Destination")}
    baseline = json.loads((PREV/"results.json").read_text())["ahead"]
    model = json.loads((model_root/"review.json").read_text())
    full = model_root/tag/"full/summary.json"
    check(digest(full)==model["model_run"] and model["model_commands"]==2100 and
          model["matching_commands"]==21 and model["original_run"]==digest(BUILD/"kem"/tag/"result.json"),tag)
    tests = json.loads(full.read_text())["levels"]
    size = hierarchy_data["hqc_tri_kem"]["eslice"]
    levels = {}
    for lev,stats in model["model_core"].items():
        ticks = stats["mean"]
        port_ticks = model["model_with_ports"][lev]["mean"]
        before = baseline["levels"][lev]
        us = ticks*timing["ps"]/1e6
        at = us*hierarchy_data["hqc_tri_kem"]["eslice"]/1e3
        check(tests[lev]["matched_decaps"]==100 and tests[lev]["core_total"]==stats,lev)
        levels[lev] = dict(cycles=ticks, core_us=round(us,6), at=round(at,6),
                           ops=operations(tests[lev], timing["ps"], size),
                           port_at=round(port_ticks*timing["ps"]*size/1e9,6),
                           slice_ms=round(us*timing["slice"]/1e3, 6),
                           slice_ms_saved_pct=round(100*(1-us*timing["slice"]/(before["us"]*baseline["routed"]["Slice"])), 4),
                           published_AT_saved_pct=round(100*(1-at/before["published_AT"]),4),
                           port_us=round(port_ticks*timing["ps"]/1e6,6),
                           cycles_saved=round(before["cycles"]-ticks,2),
                           cycles_saved_pct=round(100*(1-ticks/before["cycles"]),4),
                           time_saved_pct=round(100*(1-us/before["us"]),4),
                           at_saved_pct=round(100*(1-at/before["AT"]),4))
    receipts={name:digest(root/name) for name in ("sources.sha","synth_hier.rpt","area_hier.rpt",
              "physical.v","route.rpt","top25.rpt","speed.rpt","speed.v","clocks.rpt")}
    result=dict(synth=hierarchy(root/"synth_hier.rpt"),route=hierarchy_data,timing=timing,
                critical=critical,levels=levels,receipts=receipts,gate=gate["commands"],
                rtl=smoke["logs"],model=model)
    print(tag, timing, hierarchy_data, [l["core_us"] for l in levels.values()])
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--record",action="store_true")
    mode.add_argument("--inspect", choices=("lean", "row"))
    args = parser.parse_args()
    if args.inspect:
        assemble(args.inspect)
        return
    result={tag:assemble(tag) for tag in ("lean", "row")}
    path=HERE/"system.json"
    if args.record and not path.exists():
        with path.open("x") as f:
            json.dump(result,f,indent=2)
            f.write("\n")
    check(result==json.loads(path.read_text()),"system summary")
    print("PASS",path)


if __name__=="__main__":
    main()
