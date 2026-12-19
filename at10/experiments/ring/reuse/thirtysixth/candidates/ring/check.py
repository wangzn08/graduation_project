"""第 36 轮。六库双读页选择、跨行拼字和三档环乘端口的独立复核。"""
import argparse
import hashlib
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
R34 = ROOT / "thirtyfourth"
R35 = ROOT / "thirtyfifth"
MUL = Path("rtl/shared/multiplier")
RETAIN = HERE.parent / "retain" / MUL / "hqc_six_product.sv"
PRODUCT = HERE / MUL / "hqc_six_product.sv"
FETCH = HERE / MUL / "hqc_six_fetch.sv"
ACCEL = R34 / "verification/accel"
RING = R34 / "ring"
OLD = R35 / MUL
CELLS = ACCEL / "cells.sv"
SELECT = OLD / "hqc_six_select.sv"
PLAN = OLD / "hqc_six_plan.sv"
ORIGINAL = OLD / "hqc_six_fetch.sv"
RECORD = HERE / "results.json"
LENGTHS = (17669, 35851, 57637)
ROWS = (24, 49, 79)
LOCAL_YOSYS = (ROOT/"../../../../../tools/proof/bin/yowasp-yosys").resolve()
YOSYS = shutil.which("yosys") or shutil.which("yowasp-yosys") or str(LOCAL_YOSYS)


def require(condition, reason):
    if not condition:
        raise ValueError(reason)


def run(folder, *args):
    process = subprocess.run(args, cwd=folder, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True)
    if process.returncode:
        raise ValueError(f"{args[0]} failed\n{process.stdout[-1600:]}")
    return process.stdout


def sim(folder, top, *sources):
    run(folder, "iverilog", "-g2012", "-s", top, "-o", "sim", *sources)
    return run(folder, "vvp", "sim")


def testbench():
    src = (RING / "tb_six.sv").read_text()
    src = src.replace("    hqc_six_product dut(.*);", """
    reg resident;
    wire b_put,b_in,b_valid,b_busy,b_done;
    wire [8:0] b_addr;
    wire [127:0] b_word;
    hqc_six_product dut(.*);
    baseline old(.put_ready(b_put),.in_ready(b_in),.out_valid(b_valid),
        .busy(b_busy),.done(b_done),.out_addr(b_addr),.out_word(b_word),.*);
    always @(posedge clk)if(rst_n)begin
        if({put_ready,in_ready,out_valid,busy,done}!=={b_put,b_in,b_valid,b_busy,b_done})
            $fatal(1,"handshake diverged");
        if(out_valid && {out_addr,out_word}!=={b_addr,b_word})$fatal(1,"data diverged");
        if(resident && in_ready)$fatal(1,"unexpected dense request");
    end
""")
    return src.replace("keep=again;", "keep=again&1; resident=again>=2;").replace(
        "i=again?w:0; j=0;", "i=keep?w:0; j=resident?words:0;")


def inputs(folder):
    sys.path.insert(0, str(RING))
    from test import generate
    path = folder / "input.txt"
    generate(path, 3)
    blocks = []
    lines = iter(path.read_text().splitlines())
    for index, header in enumerate(lines):
        n, w, again, gap = map(int, header.split())
        support = next(lines)
        data = [next(lines) for _ in range((n+127)//128)]
        blocks.append([header, support, *data])
        if index < 3 or again:
            vec = sum(int(line.split()[0], 16) << (128*i) for i, line in enumerate(data))
            mask = (1<<n)-1
            vec &= mask
            # 新位置表长度 67/101/132。首组增加一项，第二组缩减。
            wanted = (67, 101, 132)[LENGTHS.index(n)]
            pos = [(int(a, 16)+17) % n for a in support.split()[:wanted]]
            if len(pos)<wanted:
                pos.append(next(i for i in range(n) if i not in pos))
            require(len(set(pos))==wanted, "resident support")
            y = 0
            for p in pos:
                y ^= ((vec<<p) | (vec>>(n-p))) & mask
            for flags in (2,3):
                blocks.append([f"{n} {len(pos)} {flags} 1", " ".join(f"{x:x}" for x in pos),
                               *(f"{line.split()[0]} {(y>>(128*i))%(1<<128):032x}"
                                 for i,line in enumerate(data))])
    path.write_text("".join("\n".join(lines)+"\n" for lines in blocks))
    return [list(map(int,b[0].split())) for b in blocks]


def regression(folder):
    sys.path.insert(0, str(ACCEL))
    import vector
    (folder/"dut.sv").write_text(vector.carry(PRODUCT.read_text()))
    (folder/"select.sv").write_text(vector.shift(SELECT.read_text()))
    (folder/"old.sv").write_text(vector.carry(RETAIN.read_text()).replace(
        "module hqc_six_product", "module baseline").replace("hqc_six_fetch mem", "old_fetch mem")
        + ORIGINAL.read_text().replace("module hqc_six_fetch", "module old_fetch"))
    (folder/"tb.sv").write_text(testbench())
    cases = inputs(folder)
    log = sim(folder, "tb_six", "tb.sv", "old.sv", "dut.sv", FETCH, "select.sv", PLAN, CELLS)
    rows = [list(map(int, line.split()[1:])) for line in log.splitlines() if line.startswith("RING ")]
    require(f"PASS {len(cases)}" in log and len(rows)==len(cases), log[-800:])
    return rows


def pages(folder):
    body = FETCH.read_text()
    body = body[body.index("        wire [6:0] lo_page"):body.index("        for(genvar col=0;")]
    (folder/"miter.sv").write_text("""module miter(
    input [6:0] current,next_page,wr_page, input [31:0] pick,
    input wr_valid, output mismatch);
""" + body + """
    wire [31:0] diff;
    for(genvar i=0;i<32;i=i+1)
        assign diff[i]=(address[i]!=(wr_valid ? wr_page : pick[i] ? next_page : current));
    assign mismatch=|diff;
endmodule
""")
    shutil.copy(CELLS, folder/"cells.sv")
    result = run(folder, YOSYS, "-p", "read_verilog -sv cells.sv miter.sv; "
                 "prep -top miter -flatten; sat -verify -prove mismatch 0")
    require("no model found: SUCCESS!" in result, result[-800:])
    return "UNSAT"


def pack(folder):
    source = ""
    for name,path in (("baseline_pack", RETAIN), ("new_pack", PRODUCT)):
        text = path.read_text()
        block = text[text.index("    // 以 32 位为单位跨行拼接"):].split("// synthesis translate_off")[0]
        source += f"""module {name}(
    input clk,rst,accept,finish_row, input [741:0] sum,
    input [1:0] family, input [8:0] tail,
    output reg out_valid,done, output reg [8:0] out_addr, output reg [127:0] out_word);
{block}
endmodule
"""
    (folder/"pack.sv").write_text(source)
    log = sim(folder, "tb_pack", "pack.sv", HERE/"tb_pack.sv")
    entries = [list(map(int, line.split()[1:])) for line in log.splitlines() if line.startswith("PACK ")]
    require(entries==[[n,r,(n+127)//128,18] for n,r in zip(LENGTHS,ROWS)], log[-800:])
    return entries


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def files():
    required = (PRODUCT, FETCH, RETAIN, ORIGINAL, PLAN, SELECT, CELLS, ACCEL/"vector.py",
                ACCEL.parent/"common.py", RING/"test.py", RING/"tb_six.sv",
                HERE/"tb_pack.sv", HERE/"fit.py", HERE/"check.py")
    return {str(path.relative_to(ROOT)): digest(path) for path in required}


def source_checks():
    start = "    // 以 32 位为单位跨行拼接"
    require(PRODUCT.read_text().split("\n",1)[1].split(start)[0]==RETAIN.read_text().split(start)[0],
            "modification before pack")
    new = FETCH.read_text().split("\n",1)[1]
    base = ORIGINAL.read_text()
    left = new[:new.index("        // 写入时")]
    right = new[new.index("            // 每个端口的地址"):]
    column = base[base.index("        for(genvar col="):base.index("            // 每个端口的地址")]
    require(left+column+right==base, "change outside page selection")
    require(new.count("always @(posedge clk)page<=address[col];")==1 and
            column.count("page<=wr_valid ? wr_page : pick[col] ? next_page : current;")==1,
            "page register")
    init = re.findall(r"LUT6_2 #\(\.INIT\(64'h([A-Fa-f0-9]{16})\)\)", new)
    require(len(init)==1, "missing paired LUT6_2")
    lut = int(init[0],16)
    for bits in range(16):
        want = [bits>>((bits>>s)&1)&1 for s in (2,3)]
        got = [(lut>>(bits+offset))&1 for offset in (16,48)]
        require(want==got, ("page LUT", bits))
    return init[0]


def unisim(folder, model):
    init = source_checks()
    (folder/"test_lut.sv").write_text(CELLS.read_text().replace("module LUT6", "module test_LUT6")+f"""
module tb_cells;
    reg [5:0] x;
    integer i;
    wire [1:0] ref_y,y;
    LUT6_2 #(.INIT(64'h{init})) a(ref_y[0],ref_y[1],x[0],x[1],x[2],x[3],x[4],x[5]);
    test_LUT6_2 #(.INIT(64'h{init})) b(x[0],x[1],x[2],x[3],x[4],x[5],y[0],y[1]);
    initial begin
        for(i=0;i<64;i=i+1)begin
            x=i;
            #1;
            if(ref_y!==y || ^y===1'bx)$fatal(1,"LUT row %d",i);
        end
        $display("LUT6_2 PASS 64");
        $finish;
    end
endmodule
""")
    result = sim(folder,"tb_cells","test_lut.sv",model)
    require("LUT6_2 PASS 64" in result,result[-800:])
    return {"rows": 64, "LUT6_2.v": digest(model)}


def duration(amount, gap, period, skip):
    t = 0
    while amount:
        if not gap or t%period!=skip:
            amount -= 1
        t += 1
    return t


def expected(folder):
    # 计划在末位置握手后 9 拍可用，稠密末字后各档还补 5/5/6 字。
    result = []
    for index,(n,w,flags,gap) in enumerate(inputs(folder)):
        level = LENGTHS.index(n)
        words = (n+127)//128
        rows = ROWS[level]
        steps = (w+1)//2+2
        sparse = 0 if flags&1 else duration(w,gap,3,0)+9
        dense = 0 if flags&2 else duration(words,gap,5,1)+(5,5,6)[level]
        first = max(sparse,dense)+steps+13
        last_words = words-sum(5 if i%4==0 else 6 for i in range(rows-1))
        last = first+(rows-1)*steps+last_words-1
        result.append([index,n,w,flags,gap,first,last,words])
    return result


def validate(folder, record):
    require(record["sources"]==files(), "source digest")
    require(record["init"]==source_checks(), "INIT")
    require(record["pages"]=="UNSAT" and record["unisim"]["rows"]==64, "address proof")
    require(record["pack"]==[[n,r,(n+127)//128,18] for n,r in zip(LENGTHS,ROWS)], "packing")
    require(record["ports"]==expected(folder), "ports / cycle counts")
    require(len(record["ports"])==24, "coverage")
    totals = {}
    for tag, design in record["fit"].items():
        require(set(design)=={r"\hqc_six_product",r"\hqc_six_fetch"}, tag)
        for name, row in design.items():
            cells = row["cells"]
            lut = sum(cells.get(f"LUT{i}",0) for i in range(1,7))+cells.get("LUT6_2",0)
            ff = sum(v for k,v in cells.items() if k.startswith("FD"))
            require(lut==row["lut"] and ff==row["ff"],name)
            require(not any(x.startswith(("DSP","RAMB")) for x in cells),name)
        totals[tag] = [sum(row[k] for row in design.values()) for k in ("lut","ff")]
    require(totals=={"retain":[3704,2546],"ring":[3242,2450]},totals)
    print("PASS ring | recorded SAT + 64 LUT rows | 3 x 18 pack planes | 24 port traces |", totals)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--prove", action="store_true", help="重做组合 SAT 和拼字逐位标记测试")
    cli.add_argument("--simulate", action="store_true", help="重做双实例逐拍端口对照")
    cli.add_argument("--fit", action="store_true", help="重做 Yosys xc7 局部估算")
    cli.add_argument("--unisim", action="store_true", help="用本地 LUT6_2.v 核对 64 行")
    args = cli.parse_args()
    record = json.loads(RECORD.read_text())
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        validate(folder,record)
        if args.prove:
            require(pages(folder)==record["pages"],"page miter")
            require(pack(folder)==record["pack"],"pack")
            print("PASS live SAT and packing")
        if args.unisim:
            model = Path(os.environ["VIVADO_HOME"])/"data/verilog/src/unisims/LUT6_2.v"
            require(unisim(folder,model)==record["unisim"],"unisim")
            print("PASS live LUT6_2.v")
        if args.fit:
            from fit import both
            require(both()==record["fit"],"Yosys estimation")
            print("PASS live xc7 cell counts")
        if args.simulate:
            require(regression(folder)==record["ports"],"product")
            print("PASS live dual instances and GF(2) model")


if __name__ == "__main__":
    main()
