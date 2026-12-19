"""复核第 37 轮的 RTL 计拍、同器件资源、布线时序及整机回放记录。"""
import argparse
import json
from math import ceil
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE / "verify"))
from run import check, digest, FIELDS
from timing import BUILD, schedule

TAGS = ("first", "single", "lean", "tdp", "dual", "wide", "row")
ROUTES = ("first", "lean", "wide", "row")
PREV = HERE.parent / "thirtysixth"


def physical(tag):
    if tag == "first":
        return BUILD.parent / "thirtysixth/physical/solo2"
    return BUILD / "physical" / tag


def read(folder):
    return json.loads((folder / "result.json").read_text())


def match(pattern, text):
    one = re.search(pattern, text, re.M)
    check(one is not None, pattern)
    return one.group(1)


def area(path):
    text = path.read_text()
    check("Vivado v.2019.1 " in text and "7a200tfbg484-3" in text, path)
    units = {}
    for line in text.splitlines():
        fields = [s.strip() for s in line.strip("|").split("|")]
        if fields[0] in ("hqc_six_product","mem","joint","plan"):
            units[fields[0]] = list(map(int,fields[2:]))
    lut,logic,ram,srl,ff,b36,b18,dsp = units["hqc_six_product"]
    check(lut==logic+ram+srl and dsp==b18==0 and len(units)==4, path)
    eq = max(ceil((lut+848*b36)/4), ceil((ff+548*b36)/8))
    return dict(lut=lut, ff=ff, lutram=ram, srl=srl, logic=logic, bram36=b36, dsp=dsp, eslice=eq,
                dense_ram=units["mem"][2], fetch_lut=units["mem"][0], select_lut=units["joint"][0])


def dense_storage(tag, synth):
    """只数 mem 中的稠密页，排除同类型的位置表与计划表。"""
    log = (physical(tag) / "synth.log").read_text()
    lines = {line for line in log.splitlines() if line.startswith("|mem ")}
    if tag == "tdp":
        check(not lines and synth["bram36"] == 32 and synth["dense_ram"] == 0, tag)
        check(int(match(r"^\|\d+ +\|RAMB36E1 *\| *(\d+)\|", log)) == 32, tag)
        return dict(primitive="RAMB36E1", count=32)
    expected = {
        "first": ("RAM128X1S", 1536, 2),
        "single": ("RAM128X1S", 768, 2), "lean": ("RAM128X1S", 768, 2),
        "dual": ("RAM128X1D", 768, 4),
        "wide": ("RAM64X1D", 1024, 2), "row": ("RAM64X1D", 1024, 2),
    }
    primitive, instances, lut_cost = expected[tag]
    count = 0
    for line in lines:
        kind, sep, n = line.split("|")[5].split()
        check((kind, sep) == (primitive, "x"), line)
        count += int(n)
    check(count == instances and count*lut_cost == synth["dense_ram"], tag)
    return dict(primitive=primitive, count=count)


def check_inputs(tag):
    phys = physical(tag)
    subprocess.run(["sha256sum","--quiet","-c","sources.sha"], cwd=phys, check=True)
    check((phys/"guide").read_text().strip()=="3.350", "guide")
    for path, origin in (("build.tcl","standalone/build.tcl"),("clock.xdc","physical/clock.xdc"),
                         ("rtl/sources.f","standalone/sources.f")):
        check(digest(phys/path)==digest(PREV/origin), path)
    raw = read(BUILD/"verify"/tag)
    files = {Path(p).name:h for p,h in raw["files"].items()}
    for name in (phys/"rtl/sources.f").read_text().splitlines():
        source = HERE/"candidates"/tag/name
        if not source.is_file():
            source = PREV/name
        check(digest(phys/name)==digest(source)==files[source.name], name)
    for name in ("run.py","tb_product.sv"):
        check(files[name]==digest(HERE/"verify"/name), name)
    for name,h in raw["logs"].items():
        check(digest(BUILD/"verify"/tag/name)==h, name)
    check(raw["summary"]==dict(completed=45,resets=3,words=13065,keep=12,resident=3),tag)
    check(not raw["quick"] and raw["flex"]==(tag in ("single","lean","row")), tag)
    observed = []
    for j in (0,12,24,36):
        observed += parse_log(BUILD/"verify"/tag/f"set{j}/sim.log", 9 if j==36 else 12, 3 if j==36 else 0)
    check(observed==raw["rows"], tag)
    check(complete(phys,"synth"), "synth")
    return raw["summary"]


def complete(path, phase):
    text = (path/f"{phase}.log").read_text()
    return ("ZERO_DSP_CONFIRMED" in text.splitlines() and
            re.search("^"+phase.upper()+r"_COMPLETE\b",text,re.M) and
            not re.search(r"^(ERROR|CRITICAL WARNING):",text,re.M))


def parse_log(file, count, resets):
    lines = file.read_text().splitlines()
    check(f"PASS {count} {resets}" in lines and not any(x.startswith("Fatal") for x in lines),file)
    return [dict(zip(FIELDS,map(int,x.split()[1:]),strict=True)) for x in lines if x.startswith("RING ")]


def ticks(tag, gate=False):
    work = BUILD/("gate" if gate else "timing")/tag
    data = read(work)
    check(data["tag"]==tag and data["gate"]==gate and data["source"]==digest(physical(tag)/"sources.sha"), tag)
    for key,name in (("vectors","input.txt"),("log","sim.log")):
        check(data[key]==digest(work/name), name)
    check(data["bench"]==digest(HERE/"verify/tb_product.sv"), tag)
    if gate:
        check(data["netlist"]==digest(physical(tag)/"physical.v"), tag)
    else:
        check(data["simv"]==read(BUILD/"verify"/tag)["logs"]["simv"],tag)
    raw = parse_log(work/"sim.log", 3 if gate else 9, 0)
    check(raw==data["rows"] and len(raw)==(3 if gate else 9), tag)
    for r in raw:
        edges = schedule(tag,r["n"],r["weight"])
        check((r["first"],r["cycles"],r["outputs"])==(edges[0],edges[-1],len(edges)), tag)
    return [r["cycles"] for r in raw]


def routed_timing(d):
    tag = d.name
    check(all(complete(d,phase) for phase in ("route","speed")),tag)
    summary = (d/"route.rpt").read_text()
    nets = [int(match(label+r"\.+\s*:\s*(\d+)",summary)) for label in
            ("routable nets","fully routed nets","nets with routing errors")]
    check(nets[0]==nets[1]>0 and nets[2]==0,nets)
    ps = int(match(r"^SPEED_COMPLETE (\d+)$",(d/"speed.log").read_text()))
    timing = (d/"speed.rpt").read_text().splitlines()
    offset = next(i for i,line in enumerate(timing) if line.strip().startswith("WNS(ns)"))
    values = timing[offset+2].split()
    setup,hold,pulse = (round(1000*float(values[i])) for i in (0,4,8))
    check(setup>=15 and min(hold,pulse)>=0 and all(int(values[i])==0 for i in (2,6,10)),tag)
    check(f"{ps/1000:.3f}" in (d/"clocks.rpt").read_text(),tag)
    def body(name):
        text = (d/name).read_bytes()
        return text[text.index(b"module "):]
    check(body("physical.v")==body("speed.v"), "different netlist")
    slices = int(match(r"^\| Slice +\| +(\d+) ",(d/"area.rpt").read_text()))
    return dict(slice=slices, ps=ps, mhz=round(1e6/ps,4), setup_ps=setup, hold_ps=hold,
                pulse_ps=pulse, nets=nets[0])


def route(tag, cycles):
    d = physical(tag)
    timing = routed_timing(d)
    ps = timing["ps"]
    check(ticks(tag,True)==cycles[::3], "gate mismatch")
    a = area(d/"area_hier.rpt")
    check(a["dense_ram"]==area(d/"synth_hier.rpt")["dense_ram"] and not a["bram36"],tag)
    return dict(**a, **timing, us=[t*ps/1e6 for t in cycles],
                at=[t*ps*a["eslice"]/1e9 for t in cycles])


def collect(tags, routed, kem):
    data = {}
    for tag in tags:
        d = physical(tag)
        unit = dict(checks=check_inputs(tag), cycles=ticks(tag), synth=area(d/"synth_hier.rpt"),
                    sources=digest(d/"sources.sha"), rtl_log=digest(BUILD/"verify"/tag/"result.json"))
        unit["storage"] = dense_storage(tag, unit["synth"])
        if tag in routed:
            unit["route"] = route(tag,unit["cycles"])
        if kem and tag in ("wide","row","lean"):
            subprocess.run([sys.executable,"-B",HERE/"kem/score.py",tag],check=True)
            unit["kem"] = read(BUILD/"kem"/tag)["levels"]
        data[tag] = unit
        print(tag,unit["synth"],unit["cycles"],unit.get("route",{}).get("mhz",""))
    return data


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--inspect",nargs="+",choices=TAGS)
    parser.add_argument("--route",nargs="*",choices=ROUTES,default=[])
    parser.add_argument("--record",action="store_true")
    opts=parser.parse_args()
    if opts.inspect:
        check(not opts.record,"partial")
        collect(opts.inspect,opts.route,False)
    else:
        result=collect(TAGS,ROUTES,True)
        for tag in ("dual","tdp","wide"):
            check(result[tag]["cycles"]==result["first"]["cycles"],tag)
        check(result["single"]["cycles"]==result["lean"]["cycles"],"single")
        path=HERE/"results.json"
        if opts.record and not path.exists():
            with path.open("x") as f:
                json.dump(result,f,indent=2)
                f.write("\n")
        check(result==json.loads(path.read_bytes()),"stored results differ")
        print("PASS",len(TAGS),"designs,",len(ROUTES),"routes, three KEM smoke runs")
