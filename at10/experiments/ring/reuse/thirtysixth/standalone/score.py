"""第 36 轮。三档独立乘法器从原始物理与仿真证据复算，并逐行对照论文表 III。"""
import argparse
import csv
import json
import os
import re
import tempfile
from hashlib import sha256
from math import ceil
from pathlib import Path

from sim import (HERE, ROOT, R34, RING, SOURCES, actual_sources, bench, default_build,
                 digest, dump, generate, require)

TOP = "hqc_six_product"
SCORE = HERE/"solo.json"
PAPER = R34/"physical/zhang-2026.json"
SUPPLEMENT = HERE/"table_III.csv"
PAPER_PDF = "d370bcbe9863607e8ce65d73dccc8da3c04721bf6e2b749fd86931d6cfbe9abe"
LENGTHS = [17669,35851,57637]


def area(lut,ff,ram=0,dsp=0):
    return max(ceil((lut+848*ram+538*dsp)/4),ceil((ff+548*ram+232*dsp)/8))


def first(pattern, text):
    match = re.search(pattern,text,re.M)
    require(match,pattern)
    return match[1]


def files(build):
    work = build/"physical/solo"
    inputs = actual_sources(build)
    for tag in ("pack","ahead","quarter"):
        folder = build/"physical"/tag
        if (folder/"rtl").is_dir():
            require(all(digest(folder/name)==value for name,value in inputs.items()),tag)
    for name,path in (("rtl/sources.f",HERE/"sources.f"),("build.tcl",HERE/"build.tcl"),
                      ("guide",HERE/"guide"),("clock.xdc",ROOT/"physical/clock.xdc")):
        inputs[name] = digest(path)
    inputs["top"] = sha256(f"{TOP}\n".encode()).hexdigest()
    frozen = [line.split() for line in (work/"sources.sha").read_text().splitlines()]
    require(len(inputs)==len(frozen) and {n:v for v,n in frozen}==inputs,"source manifest")
    for name,value in inputs.items():
        require(digest(work/name)==value, name)
    require((work/"guide").read_text().strip()=="3.500","guide")
    return inputs


def duration(amount, gap, period, skip):
    count = 0
    while amount:
        if not gap or count%period!=skip:
            amount -= 1
        count += 1
    return count


def vectors(gate):
    """按双路装载、行发射及末字长度独立推算开始与结束边沿。"""
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp)/"input.txt"
        generate(path, 1 if gate else 9)
        sha = digest(path)
        lines = iter(path.read_text().splitlines())
        rows = []
        for i,header in enumerate(lines):
            n,w,keep,gap = map(int,header.split())
            level = LENGTHS.index(n)
            words = (n+127)//128
            chunks = [24,49,79][level]
            step = (w+1)//2+2
            sparse = 0 if keep else duration(w,gap,3,0)+9
            dense = duration(words,gap,5,1)+[5,5,6][level]
            first_out = max(sparse,dense)+step+13
            total = first_out+(chunks-1)*step+[6,4,2][level]
            rows.append([i,n,w,keep,gap,first_out,total,words])
            for _ in range(words+1):
                next(lines)
    require(len(rows)==(3 if gate else 36),"trial count")
    return sha,rows


def simulation(build,kind,live=False):
    gate = kind=="gate"
    work = build/"standalone"/kind
    net = build/"physical/solo/physical.v"
    meta = json.loads((work/"commands.json").read_text())
    require(meta["rtl"]==actual_sources(build),"simulation source")
    require((work/"tb_six.sv").read_text()==bench() and
            digest(work/"tb_six.sv")==meta["bench"],"resident=0 bench")
    require(meta["netlist"]==(digest(net) if gate else None),"simulated netlist")
    vector,expected = vectors(gate)
    require(meta["vectors"]==vector,"vector digest")
    commands = meta["commands"]
    require(commands["sim"]==["./simv"],"sim command")
    if gate:
        files = commands["unisim"][4:-1]
        primitives = sorted(set(re.findall(r"^  ([A-Z][A-Z0-9_]+) ",net.read_text(),re.M)))
        require("FDRE" in primitives and not any(p.startswith(("DSP","RAMB")) for p in primitives),
                "gate primitives")
        require(commands["unisim"][:4]==["vlogan","-full64","+v2k","-timescale=1ns/1ps"]
                and commands["unisim"][-1].endswith("/physical/solo/physical.v")
                and commands["bench"]==["vlogan","-full64","-sverilog","-timescale=1ns/1ps","tb_six.sv"]
                and commands["compile"]==["vcs","-full64","-timescale=1ns/1ps","tb_six","glbl","-o","simv"],
                "gate commands")
    else:
        cmd = commands["compile"]
        files = cmd[9:-6]
        primitives = ["LUT6_2","CARRY4"]
        require(cmd[:4]==["vcs","-full64","-timescale=1ns/1ps","-sverilog"] and cmd[8]=="tb_six.sv"
                and cmd[-6:]==["-top","tb_six","-top","glbl","-o","simv"]
                and all(p.endswith("/physical/ring/"+s) for p,s in zip(cmd[4:8],SOURCES,strict=True)),
                "RTL command")
    models = ["glbl.v",*[p+".v" for p in primitives]]
    require([Path(p).name for p in files]==models and set(meta["models"])==set(models),"models")
    if live:
        library = Path(os.environ["VIVADO_HOME"])/"data/verilog/src"
        for name in models:
            path = library/name if name=="glbl.v" else library/"unisims"/name
            require(digest(path)==meta["models"][name],name)
        require(digest(work/"simv")==meta["simv"] and digest(work/"input.txt")==vector,"live VCS")
    logs = {"commands.json":digest(work/"commands.json")}
    for phase in commands:
        path = work/f"{phase}.log"
        text = path.read_text()
        require(text.strip() and not re.search(r"^(?:Fatal|Error|MISMATCH)",text,re.M|re.I),path)
        parsed = re.findall(r"^Parsing design file '([^']+)'$",text,re.M)
        if phase=="compile":
            require(re.search(r"Top Level Modules:\s+tb_six\s+glbl",text),"VCS tops")
            require(parsed==([] if gate else cmd[4:-6]),"compiled files")
        if phase=="unisim":
            require(parsed==commands["unisim"][4:],"netlist and primitives")
        if phase=="bench":
            require(parsed==["tb_six.sv"],"gate bench")
        logs[path.name] = digest(path)
    text = (work/"sim.log").read_text()
    rows = [list(map(int,x.split())) for x in re.findall(r"^RING (.*)$",text,re.M)]
    require(rows==expected and text.splitlines().count(f"PASS {len(rows)}")==1
            and text.count("$finish at simulation time")==1,"cycle schedule")
    return dict(sdf=False,commands=len(rows),netlist=meta["netlist"],bench=meta["bench"],
                logs=logs,vectors=[vector]), rows


def timing(path):
    text = path.read_text()
    for term in ("register/latch pins with no clock.","pins that are not constrained for maximum delay.",
                 "register/latch pins with multiple clocks."):
        require("There are 0 "+term in text,term)
    period, = {round(1000*float(v)) for v in re.findall(r"^clk\s+\{[^}]+\}\s+([.\d]+)",text,re.M)}
    row = text.split("WNS(ns)",1)[1].splitlines()[2].split()
    slack = [round(1000*float(row[n])) for n in (0,4,8)]
    delay,logic,route = map(float,re.search(
        r"Data Path Delay: +([.\d]+)ns +\(logic +([.\d]+)ns .*?route +([.\d]+)ns ",text).groups())
    require(abs(delay-logic-route)<0.003, "critical path")
    return dict(period_ps=period,wns_ps=slack[0],whs_ps=slack[1],wpws_ps=slack[2],
                failures=int(row[2]),endpoints=int(row[3]),
                source=first(r"^  Source:\s+(\S+)",text),destination=first(r"^  Destination:\s+(\S+)",text),
                logic_ns=logic,route_ns=route,
                missing_input_delay=int(first(r"There are (\d+) input ports with no input delay specified",text)),
                missing_output_delay=int(first(r"There are (\d+) ports with no output delay specified",text)))


def utilization(work):
    hier = (work/"area_hier.rpt").read_text()
    require("Vivado v.2019.1" in hier and "7a200tfbg484-3" in hier,"device")
    units = {}
    for name in (TOP,"mem","joint","plan"):
        line, = [line for line in hier.splitlines() if line.startswith("|") and line.split("|")[1].strip()==name]
        lut,logic,ram,srl,ff,b36,b18,dsp = map(int,line.split("|")[3:-1])
        require(lut==logic+ram+srl and b36==b18==dsp==0,line)
        units[name] = dict(LUT=lut,logic=logic,LUTRAM=ram,SRL=srl,FF=ff,BRAM36=0.0,DSP=0,
                           eSlice=area(lut,ff))
    flat = (work/"area.rpt").read_text()

    def used(label):
        value, = set(re.findall(r"^\|\s*"+label+r"\*?\s*\|\s*([.\d]+)\s*\|",flat,re.M))
        return float(value)

    for key,label in (("LUT","Slice LUTs"),("FF","Slice Registers"),("BRAM36","Block RAM Tile"),("DSP","DSPs")):
        require(units[TOP][key]==used(label),label)
    units[TOP]["Slice"] = int(used("Slice"))
    route = (work/"route.rpt").read_text()

    def nets(label):
        return int(first(r"# of "+label+r"\.+\s*:\s*(\d+)",route))

    count = nets("fully routed nets")
    require(count==nets("routable nets")>0 and nets("nets with routing errors")==0,"incomplete routing")
    return units,count


def physical(build):
    work = build/"physical/solo"
    sources = files(build)
    warnings = {}
    for phase in ("synth","route","speed"):
        log = (work/f"{phase}.log").read_text()
        require(len(re.findall("^"+phase.upper()+r"_COMPLETE(?: \d+)?$",log,re.M))==1 and
                log.splitlines().count("ZERO_DSP_CONFIRMED")==1 and not re.search(r"^ERROR:",log,re.M),phase)
        warnings[phase] = [line for line in log.splitlines() if line.startswith("CRITICAL WARNING:")]
    speed = (work/"speed.log").read_text()
    ps = int(first(r"^SPEED_COMPLETE (\d+)$",speed))
    sweep = [[int(p),round(float(w)*1000),round(float(h)*1000)]
             for p,w,h in re.findall(r"^TRIAL (\d+) (\S+) (\S+)$",speed,re.M)]
    require(sweep and sweep[-1][0]==ps and sweep[-1][1]>=15 and
            all(w<15 for _,w,h in sweep[:-1]) and all(h>=0 for _,w,h in sweep) and
            list(range(sweep[0][0],ps+1,25))==[p for p,w,h in sweep],"clock sweep")
    initial = timing(work/"timing.rpt")
    checked = timing(work/"speed.rpt")
    placement = timing(work/"placement_target.rpt")
    require(0<=5000-initial["wns_ps"]-sweep[0][0]<=25,"sweep starting point")
    require(placement["period_ps"]==3500 and initial["period_ps"]==5000 and
            initial["endpoints"]==checked["endpoints"] and checked["period_ps"]==ps and ps%25==0 and
            checked["wns_ps"]==sweep[-1][1] and checked["whs_ps"]==sweep[-1][2] and
            checked["wpws_ps"]>=0 and checked["failures"]==0,"clock closure")
    clocks = (work/"clocks.rpt").read_text()
    require(round(float(first(r"^clk\s+([.\d]+)\s+\{",clocks))*1000)==ps,"clock report")
    netlists = [(work/name).read_bytes().split(b"`timescale",1)[1] for name in ("physical.v","speed.v")]
    require(netlists[0]==netlists[1],"netlist bodies differ")
    units,nets = utilization(work)
    evidence = ["synth.log","route.log","speed.log","sources.sha","physical.v","speed.v",
                "synth_area.rpt","synth_hier.rpt","synth_timing.rpt","area_hier.rpt","area.rpt",
                "clocks.rpt","route.rpt","timing.rpt","placement_target.rpt","speed.rpt","top25.rpt"]
    return dict(tag="solo",top=TOP,MHz=1e6/ps,units=units,initial=initial,checked=checked,
                routed=nets,critical_warnings=warnings,sweep=sweep,sources=sources,
                receipts={name:digest(work/name) for name in evidence})


def compare(rows,ps,size):
    """原列和按统一规则复算的两次严格比较均使用整型 eSlice·ps。"""
    paper = json.loads(PAPER.read_text())
    with SUPPLEMENT.open() as file:
        extra = list(csv.DictReader(file))
    require(len(extra)==19,"table III coverage")
    levels,comparison = {},{}
    for (level,spec),trial in zip(paper["table_III"].items(),rows[:3],strict=True):
        _,length,weight,keep,gap,first_out,cycles,words = trial
        require((length,weight,keep,gap,words)==(spec["n"],spec["weight"],0,0,(length+127)//128),
                "paper load")
        total = cycles*ps*size
        raw = [r for r in extra if r["level"]==level]
        records = []
        for row,fields in zip(raw,spec["rows"],strict=True):
            name,device,lut,ff,bram,mhz,count,at = fields
            require([row["ref"],row["device"],int(row["LUT"]),int(row["FF"]),int(row["BRAM36"]),
                     int(row["MHz"]),int(row["edges"]),float(row["ATP_EqS_ms"])]==fields and
                    int(row["weight"])==weight,("paper row",row))
            units = area(lut,ff,bram)
            eqs = float(row["EqS"])
            require(eqs==max((lut+848*bram)/4,(ff+548*bram)/8) and ceil(eqs)==units,("EqS",name))
            require(abs(count/mhz-float(row["us"]))<=0.005 and
                    abs(eqs*count/(1000*mhz)-at)<=0.005,("reported rounding",name))
            records.append(dict(name=name,device=device,LUT=lut,FF=ff,BRAM36=bram,MHz=mhz,cycles=count,
                                block_size=row["block_size"],parallelism=row["parallelism"],
                                published_ratio=float(row["ratio"]),ATP_unrounded=eqs*count/(1000*mhz),
                                EqS=eqs,published_us=float(row["us"]),published=at,
                                us=count/mhz,eSlice=units,recomputed=units*count/(1000*mhz),
                                below_published=total<round(at*100)*10**7,
                                below_recomputed=total*mhz<units*count*10**6))
        require(len({r["name"] for r in records})==len(records)==(5 if level=="3" else 7),level)
        passes = sum(r["below_published"] and r["below_recomputed"] for r in records)
        best = min(r["published"] for r in records)
        levels[level] = dict(weight=weight,first=first_out,cycles=cycles,us=cycles*ps/1e6,AT=total/1e9,
                             best=best,AT_reduction=round(100*(1-total/1e9/best),5),all_rows=passes==len(records))
        comparison[level] = dict(cost_eSlice_ps=total,rows=records,passes=passes)
    return levels,comparison


def evaluate(build,live):
    evidence = physical(build)
    rtl,trials = simulation(build,"rtl",live)
    gate,three = simulation(build,"gate",live)
    require(three==trials[:3],"gate vs RTL")
    levels,comparison = compare(trials,evidence["checked"]["period_ps"],evidence["units"][TOP]["eSlice"])
    evidence.update(gate=gate,rtl=rtl,levels=levels,comparison=comparison,
                    reference=dict(DOI=json.loads(PAPER.read_text())["DOI"],pdf=PAPER_PDF,
                                   data=digest(PAPER),table=digest(SUPPLEMENT)),
                    testbench=dict(original=digest(RING/"tb_six.sv"),generator=digest(RING/"test.py")))
    return evidence


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build",type=Path,default=default_build())
    parser.add_argument("--record",action="store_true",help="本地复查并创建 solo.json")
    parser.add_argument("--live",action="store_true",help="额外检查 VCS 可执行文件、向量和本地原语")
    args = parser.parse_args()
    data = evaluate(args.build.resolve(),args.live or args.record)
    if args.record and not SCORE.exists():
        with SCORE.open("x") as file:
            file.write(dump(data))
    require(json.loads(SCORE.read_bytes())==data,"solo.json mismatch")
    print("PASS solo | RTL 36 | routed 3 | %.6f MHz"%data["MHz"],data["units"][TOP])
    for level,row in data["levels"].items():
        print(f"HQC-{level}",row,"passes",data["comparison"][level]["passes"])


if __name__=="__main__":
    main()
