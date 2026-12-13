"""Generate HQC-128 v5.1 RS and RM ROMs and their cycle-matched read ports."""
import re
from pathlib import Path


def field_product(a, b):
    result = 0
    for _ in range(8):
        if b & 1:
            result ^= a
        a = ((a << 1) & 255) ^ (0x1B if a & 128 else 0)
        b >>= 1
    return result


def rm_word(symbol):
    value = 0
    for bit in range(128):
        value |= (((symbol >> 7) ^ ((bit ^ 7) & symbol).bit_count()) & 1) << bit
    return value


def prepare_encoder(trial):
    path = trial / "rtl/encaps/encoding/hqc_codec_encode_only.v"
    source = path.read_text(encoding="utf8")
    generator = bytes.fromhex(re.search(r"GENERATOR_51 = 240'h([0-9a-f]+)", source)[1])
    data = trial / "rtl/data"
    with (data / "rs51_products.mem").open("w", encoding="ascii") as table:
        for value in range(256):
            row = bytes(field_product(c, value) for c in reversed(generator))
            print(row.hex(), file=table)
    with (data / "rm51_code.mem").open("w", encoding="ascii") as table:
        for value in range(256):
            print(f"{rm_word(value):032x}", file=table)

    start = source.index("localparam [239:0] GENERATOR_50")
    end = source.index("assign in_ready", start)
    source = source[:start] + """reg [2:0] state;
    reg [127:0] message_q;
    reg [7:0] parity_q [0:29];
    reg [3:0] byte_q;
    reg [5:0] symbol_q;
    reg [1:0] repeat_q;
    (* rom_style="block" *) reg [239:0] multiples [0:255];
    (* rom_style="block" *) reg [127:0] code [0:255];
    initial begin
        $readmemh("../rtl/data/rs51_products.mem", multiples);
        $readmemh("../rtl/data/rm51_code.mem", code);
    end
    // 第一个地址直接取输入高字节，后续用下一拍的反馈值预取 30 个域乘积。
    reg [239:0] products;
    wire [7:0] product [0:29];
    genvar i;
    generate for(i=0; i<30; i=i+1) begin : g_products
        assign product[i]=products[8*i+:8];
    end endgenerate
    wire [7:0] first_byte=in_keep[15] ? in_word[127:120] : message_q[127:120];
    wire [3:0] next_byte=4'd14-byte_q;
    wire [7:0] feedback=message_q[8*next_byte+:8] ^ parity_q[28] ^ product[29];
    wire [7:0] address=state==1 ? first_byte : feedback;
    // 最后一次 RS 更新与首个 RM 码字同拍。每三次成功传输再预取下一个码字。
    wire [5:0] next_symbol=symbol_q+1'b1;
    wire [7:0] symbol=next_symbol<30 ? parity_q[next_symbol] :
                      next_symbol<46 ? message_q[8*(next_symbol-30)+:8] : 8'd0;
    wire [7:0] rm_address=state==2 ? product[0] : symbol;
    always @(posedge clk) begin
        if((state==1 && in_valid && in_last) || state==2)
            products<=multiples[address];
        if((state==2 && byte_q==15) || (state==3 && out_ready && repeat_q==2))
            out_word<=code[rm_address];
    end
    // synthesis translate_off
    initial if(!HQC51) $fatal(1,"This BRAM encoder uses HQC v5.1 tables");
    // synthesis translate_on
    """ + source[end:]
    source = source.replace("reg _sv2v_0;", "").replace("initial _sv2v_0 = 0;", "")
    path.write_text("// 迭代：HQC v5.1 编码预读 RS 域乘系数与 RM 码字，两级均映射到同步块 ROM。\n" + source,
                    encoding="utf8")

def compare_encoder(trial):
    """Check the pipelined ROM encoder against the original logic under backpressure."""
    import subprocess

    root = Path(__file__).resolve().parents[2]
    build = trial.resolve() / "build"
    build.mkdir(parents=True, exist_ok=True)
    rtl = Path("rtl/encaps/encoding/hqc_codec_encode_only.v")
    reference = (root / rtl).read_text(encoding="utf8")
    reference = reference.replace("module hqc_codec_encode_only (", "module encoder_reference (")
    (build / "encoder_reference.v").write_text(reference, encoding="utf8")
    bench = Path(__file__).resolve().with_name("tb_encode_rom.sv")
    if not (build / "encode_lib").exists():
        subprocess.run(["vlib", "encode_lib"], cwd=build, check=True)
    subprocess.run(["vlog", "-sv", "-work", "encode_lib", "encoder_reference.v",
                    str(trial.resolve() / rtl), str(bench)], cwd=build, check=True)
    subprocess.run(["vsim", "-c", "-quiet", "encode_lib.tb_encode_rom", "-l", "encode.log",
                    "-do", "run -all; quit -f"], cwd=build, check=True)
    transcript = (build / "encode.log").read_text(errors="replace")
    if "# ENCODE ROM PASS cases=384" not in transcript or "# Errors: 0," not in transcript:
        raise SystemExit("Incomplete encoder comparison")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Compare HQC v5.1 encoders cycle by cycle")
    parser.add_argument("trial", type=Path)
    compare_encoder(parser.parse_args().trial)
