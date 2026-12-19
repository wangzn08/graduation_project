"""第 36 轮。使用第 34 轮环乘端口测试，resident 固定为 0。"""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
R34 = ROOT.parent/"thirtyfourth"
RING = R34/"ring"
SOURCES = (HERE/"sources.f").read_text().splitlines()
sys.path.insert(0,str(RING))
from test import generate


def default_build():
    for folder in (ROOT/"evidence", ROOT.parent.parent/"evidence/thirtysixth", ROOT.parent.parent/"evidence"):
        if (folder/"physical/solo").is_dir():
            return folder
    return ROOT.parents[3]/"build/reuse/thirtysixth"


def require(condition,message):
    if not condition:
        raise ValueError(message)


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def dump(obj):
    return json.dumps(obj,ensure_ascii=False,indent=2)+"\n"


def bench():
    text = (RING/"tb_six.sv").read_text()
    marker = "    hqc_six_product dut(.*);"
    require(text.count(marker)==1,marker)
    return text.replace(marker,"    wire resident=1'b0;\n"+marker)


def actual_sources(build):
    paths = [build/"physical/ring",build/"physical/solo",build/"designs/ring",build/"designs/pack"]
    known = {name:digest(paths[0]/name) for name in SOURCES}
    require(len(known)==len(SOURCES)==4, "source count")
    for folder in paths[1:]:
        if (folder/"rtl").is_dir():
            require(all(digest(folder/name)==value for name,value in known.items()),folder)
    for name,value in known.items():
        path = ROOT/"candidates/ring"/name
        if not path.exists():
            path = ROOT.parent/"thirtyfifth"/name
        require(digest(path)==value,name)
    return known


def run(build,kind):
    rtl = kind=="rtl"
    output = build/"standalone"/kind
    work = build/"physical/solo"
    net = work/"physical.v"
    source = actual_sources(build)
    if rtl:
        parts = ["LUT6_2","CARRY4"]
    else:
        require("ROUTE_COMPLETE" in (work/"route.log").read_text().splitlines(),"route incomplete")
        parts = sorted(set(re.findall(r"^  ([A-Z][A-Z0-9_]+) ",net.read_text(),re.M)))
        require("FDRE" in parts and not any(p.startswith(("DSP","RAMB")) for p in parts),parts)
    vlib = Path(os.environ["VIVADO_HOME"])/"data/verilog/src"
    models = [vlib/"glbl.v",*[vlib/f"unisims/{name}.v" for name in parts]]
    metadata = dict(rtl=source,netlist=None if rtl else digest(net),models={p.name:digest(p) for p in models})
    output.mkdir(parents=True)
    (output/"tb_six.sv").write_text(bench())
    generate(output/"input.txt", 9 if rtl else 1)
    if rtl:
        commands = {
            "compile":["vcs","-full64","-timescale=1ns/1ps","-sverilog",
                       *[build/"physical/ring"/p for p in SOURCES],"tb_six.sv",*models,
                       "-top","tb_six","-top","glbl","-o","simv"]
        }
    else:
        commands = {
            "unisim":["vlogan","-full64","+v2k","-timescale=1ns/1ps",*models,net],
            "bench":["vlogan","-full64","-sverilog","-timescale=1ns/1ps","tb_six.sv"],
            "compile":["vcs","-full64","-timescale=1ns/1ps","tb_six","glbl","-o","simv"]
        }
    commands["sim"] = ["./simv"]
    for label,command in commands.items():
        path = output/f"{label}.log"
        with path.open("x") as log:
            result = subprocess.run(command,cwd=output,stdout=log,stderr=subprocess.STDOUT)
        require(result.returncode==0,path.read_text()[-1300:])
        print("complete",kind,label,flush=True)
    require(actual_sources(build)==source and (rtl or metadata["netlist"]==digest(net)),"design changed")
    metadata.update(commands={k:list(map(str,v)) for k,v in commands.items()},
                    simv=digest(output/"simv"),vectors=digest(output/"input.txt"),bench=digest(output/"tb_six.sv"))
    (output/"commands.json").write_text(dump(metadata))


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kind",choices=("rtl","gate"))
    parser.add_argument("--build",type=Path,default=default_build())
    args=parser.parse_args()
    run(args.build.resolve(),args.kind)
