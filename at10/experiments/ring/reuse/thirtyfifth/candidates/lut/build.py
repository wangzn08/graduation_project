"""根据未修改的 burst 采样器公式和两个 RS 真值表构造固定 INIT。默认只核对现有 RTL。"""
from pathlib import Path
import argparse
import re

HERE = Path(__file__).resolve().parent
BASE = HERE.parent/'base'
SAMPLER = Path("hqc_tri_support.sv")
GENERATOR = Path("rtl/shared/codec/hqc_tri_generator.sv")
INVERSE = Path("rtl/decaps/decoding/rs/hqc_rs_inverse.sv")


def init(name, masks):
    values = [f"64'h{mask:016x}" for mask in reversed(masks)]
    lines = [", ".join(values[k:k+4]) for k in range(0, len(values), 4)]
    return f"    localparam [{64*len(masks)-1}:0] {name} = {{\n" + ",\n".join(
        "        "+line for line in lines) + "\n    };\n"


def transpose(rows, width):
    return [sum(((x>>bit)&1)<<j for j, x in enumerate(rows)) for bit in range(width)]


def residue(letter, shift):
    values = [((g%32)<<shift) % (17669,35851,57637,57637)[g//32] for g in range(128)]
    low, high = transpose(values[:64], 16), transpose(values[64:96], 16)
    packed = [high[k] | (high[k+8]<<32) for k in range(8)]
    start = 14 if letter == "b" else 19
    result = init("LOW_"+letter.upper(), low)+init("HIGH_"+letter.upper(), packed)
    result += f"""    wire [5:0] addr_{letter} = {{family[0],reservoir[{start+4}:{start}]}};
    wire [15:0] low_{letter}, high_{letter};
    wire [15:0] residue_{letter} = family[1] ? high_{letter} : low_{letter};
    for(genvar i=0; i<16; i=i+1) begin: low_table_{letter}
        LUT6 #(.INIT(LOW_{letter.upper()}[64*i+:64])) cell_low(
            .I0(addr_{letter}[0]),.I1(addr_{letter}[1]),.I2(addr_{letter}[2]),.I3(addr_{letter}[3]),
            .I4(addr_{letter}[4]),.I5(addr_{letter}[5]),.O(low_{letter}[i]));
    end
    for(genvar i=0; i<8; i=i+1) begin: high_table_{letter}
        LUT6_2 #(.INIT(HIGH_{letter.upper()}[64*i+:64])) cell_high(
            .I0(addr_{letter}[0]),.I1(addr_{letter}[1]),.I2(addr_{letter}[2]),.I3(addr_{letter}[3]),
            .I4(addr_{letter}[4]),.I5(1'b1),.O5(high_{letter}[i]),.O6(high_{letter}[i+8]));
    end
"""
    return result


def sampler():
    original = (HERE.parent / "burst" / SAMPLER).read_text()
    prefix = original[:original.index("    wire [15:0] table_b")]
    suffix = original[original.index("    reg [15:0] b0,c0,key_map;"):]
    suffix = suffix.replace("table_b[{family,reservoir[18:14]}]", "residue_b")
    suffix = suffix.replace("table_c[{family,reservoir[23:19]}]", "residue_c")
    return ("// 第三十五轮 LUT 版。保持 burst 字节流和寄存边界，余数表改用组合逻辑。\n"+
            prefix+"    // 高半表的模式 2、3 与原表相同，均用 57637。每个 LUT6_2 产生两位。\n"+
            residue("b",14)+residue("c",19)+suffix)


def rs(path, is_generator):
    original = (BASE / path).read_text()
    header, declaration = original.splitlines()[:2]
    declaration = declaration.replace("output reg", "output wire")
    result = (header+"\n// 第三十五轮 LUT 版。低六位索引 INIT，高两位选页，保持纯组合输出。\n"+
              declaration+"\n")
    if is_generator:
        addr, page, out, count, base = "idx", "mode", "coeff", 3, 10
        entries = re.findall(r"8'd(\d+): coeff = 8'd(\d+);", original)
        assert len(entries)==120
    else:
        addr, page, out, count, base = "value", "value[7:6]", "result", 4, 16
        entries = re.findall(r"8'h([0-9a-f]+): result=8'h([0-9a-f]+);", original)
        assert len(entries)==255
    rows = [0]*256
    for address, byte in entries:
        rows[int(address,base)] = int(byte,base)
    for k in range(count):
        result += init("PAGE_"+str(k), transpose(rows[64*k:64*(k+1)],8))
    result += "    wire [7:0] bank[0:3];\n"
    if is_generator:
        result += "    assign bank[3] = 0;\n"
    result += "    for(genvar i=0; i<8; i=i+1) begin: lane\n"
    for k in range(count):
        result += f"""        LUT6 #(.INIT(PAGE_{k}[64*i+:64])) cell_{k}(
            .I0({addr}[0]),.I1({addr}[1]),.I2({addr}[2]),.I3({addr}[3]),
            .I4({addr}[4]),.I5({addr}[5]),.O(bank[{k}][i]));
"""
    return result+f"    end\n    assign {out} = bank[{page}];\nendmodule\n"


def verify(create=False):
    for path, text in ((SAMPLER, sampler()), (GENERATOR, rs(GENERATOR, True)), (INVERSE, rs(INVERSE, False))):
        if create:
            (HERE/path).parent.mkdir(parents=True,exist_ok=True)
            with (HERE/path).open("x") as source:
                source.write(text)
        if text != (HERE/path).read_text():
            raise ValueError(str(path))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--create", action="store_true", help="在空目录生成 RTL")
    verify(parser.parse_args().create)
    print("PASS LUT source and INIT")
