"""第 37 轮。比较 row 的 RTL 与回归用副本。验证粗细移、CARRY4 和散列组合轮。"""
import argparse
import json

from prepare import BUILD, VERIFY
from common import digest, require, vendor, identity
from extract import cut, unisim
from audit import execute, MODELS

BASE = VERIFY / "accel"
VERIFY_NAMES = ("hash","coarse","fine")


def inputs():
    work = BUILD / "regression"
    source = BUILD / "kem/row"
    model = work / "row/snapshot"
    metadata = json.loads((work/"inputs.json").read_text())
    require(metadata["official_rtl"]==identity(source) and metadata["accelerated"]==identity(model), "source/model")
    files = {name:(BASE/name).read_text() for name in
             ["cells.sv", *[p+e for p in VERIFY_NAMES for e in (".sv",".ys")]]}
    files["coarse.sv"] = files["coarse.sv"].replace("34 轮","37 轮").replace("三个","四个").replace("768","1024").replace("767:0","1023:0")
    files["coarse.ys"] = files["coarse.ys"].replace("-seq 4 -prove-skip 3","-seq 5 -prove-skip 4")
    files["fine.sv"] = files["fine.sv"].replace("34 轮","37 轮").replace("1536","2048").replace("767:0","1023:0").replace("741:0","895:0")
    for kind, folder in (("original",source),("vector",model)):
        base = folder/"rtl/shared"
        block = (base/"hash/hqc_keccak_round.v").read_text()
        mux = (base/"multiplier/hqc_six_select.sv").read_text()
        mul = (base/"multiplier/hqc_six_product.sv").read_text()
        coarse = mux[mux.index("module hqc_six_coarse("):]
        if kind=="vector":
            coarse=coarse.replace("module hqc_six_coarse(","module vector_coarse(")
            block=block.replace("module hqc_keccak_round (","module vector_round (")
        files[kind+".v"] = block
        files[kind+"_coarse.sv"] = coarse
        params=cut(mux,"    localparam integer LOW=","    wire [15:0] pos")
        begin="    reg [WINDOW-1:0] merged;" if kind=="original" else "    reg [910:0] merged;"
        body=cut(mux,begin,"    // synthesis translate_off")
        files[kind+"_fine.sv"]=f"""module {kind}_fine(
    input wire clk,input wire [1023:0] x,y,input wire [1:0] ctrl,
    input wire [3:0] first,last,output wire [895:0] aligned);
{params}
    wire [1023:0] shifted[0:1];
    wire [1:0] fix[5:LAST];
    wire [3:0] fine[5:11];
    assign shifted[0]=x;
    assign shifted[1]=y;
    assign fix[LAST]=ctrl;
    assign fine[10]=first;
    assign fine[11]=last;
{body}
endmodule
"""
        require("localparam integer WIDTH=896;" in mul, kind)
        begin="    generate for(genvar g=0;g<WIDTH;g=g+2)begin: combine" if kind=="original" else "    assign sum=acc ^ pair_xor;"
        carry=cut(mul,begin,"    (* max_fanout=48 *) reg clear_acc;")
        files[kind+"_carry.sv"]=f"""module {kind}_carry(
    input wire [895:0] acc,pair_xor,output wire [895:0] sum);
    localparam integer WIDTH=896;
{carry}
endmodule
"""
    files["tb_cells.sv"]=unisim(files).replace("371","448").replace("742","896").replace("741:0","895:0")
    return files


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run",action="store_true")
    parser.add_argument("--tool",default="yowasp-yosys")
    args=parser.parse_args()
    path=BUILD/"regression/equivalence"
    files=inputs()
    if args.run:
        path.mkdir()
        for name, text in files.items():
            (path/name).write_text(text)
        execute(path,args.tool)
    for name, expected in files.items():
        require((path/name).read_text()==expected,name)
    for name, steps in (("coarse",5),("fine",3),("hash",1)):
        log=(path/(name+".log")).read_text()
        require(log.count("SAT proof finished - no model found: SUCCESS!")==1 and
                log.count("Final constraint equation: { } = { }")==steps and
                log.count("Import proof-constraint: \\bad = 1'0")==1 and "End of script." in log, name)
        if steps>1:
            require("No constraints for initial state found." in log,name)
    log=(path/"run.log").read_text()
    require("PASS CARRY4 units=448 patterns=16 LUTs=" in log and "Fatal" not in log, "UNISIM")
    record={"source":{p:digest(path/p) for p in files},
            "models":{p:digest(vendor()/p) for p in MODELS},
            "logs":{name:digest(path/name) for name in ("coarse.log","fine.log","hash.log","run.log","compile.log")}}
    if args.run:
        (path/"evidence.json").write_text(json.dumps(record,indent=2)+"\n")
    require(json.loads((path/"evidence.json").read_text())==record,"evidence")
    print("PASS local equivalence of 1024-bit rotation, 896-bit fine alignment and hash round, plus UNISIM tests")


if __name__=="__main__":
    main()
