"""Generate a single-clock area20 parallel multiplier trial."""
import argparse
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
cli = argparse.ArgumentParser(description=__doc__)
cli.add_argument("directory", type=Path)
cli.add_argument("--width", type=int, choices=(256, 384, 512), default=384)
cli.add_argument("--cycles", type=int, nargs=3, required=True)
cli.add_argument("--block-tables", action="store_true")
cli.add_argument("--encode-rom", action="store_true")
cli.add_argument("--overlap", action="store_true")
cli.add_argument("--quad", action="store_true", help="Four taps with 512-bit LUTRAM windows")
cli.add_argument("--small-ram", action="store_true", help="Distribute shallow sampler and RM memories")
cli.add_argument("--fold-mask", action="store_true", help="Apply odd-lane mask in the accumulator")
cli.add_argument("--gf-terms", action="store_true", help="Register GF partial products at the falling edge")
args = cli.parse_args()
if args.fold_mask and args.quad:
    cli.error("--fold-mask needs two taps")
if args.quad and args.width != 512:
    cli.error("--quad requires --width 512")
trial = args.directory.resolve()
flags = ("--lane-enables --hard-state --bitmap-scan --index-decoder-bram --window-bram "
         "--sweep-bitmap --compact-low-bitmap --seed-absorb --direct-positions").split()
if args.encode_rom:
    flags.append("--encode-rom")
subprocess.run([sys.executable, str(HERE.parent/"prepare.py"), str(trial), "--width", "384",
                "--cycles", *map(str, args.cycles), *flags], check=True)

def update(path, old, new, note):
    s = path.read_text(encoding="utf8")
    if s.count(old) != 1:
        raise ValueError(f"{path}: expected one {old!r}")
    path.write_text("// 迭代：" + note + "。\n" + s.replace(old, new), encoding="utf8")

rtl = trial/"rtl"
if not args.block_tables:
    for suffix, attr in (("rm/hqc_rm_prefix_rom8.v", "rom"), ("rm/hqc_rm_stream8_table.v", "ram"),
                         ("rs/hqc_wb_basis_scheduled.v", "ram")):
        update(rtl/"decaps/decoding"/suffix, attr+'_style = "block"', attr+'_style = "distributed"',
               "并行乘法版恢复分布式译码表以降低等效面积")
rel = Path("rtl/shared/multiplier/hqc_mul_fir_word.v")
(trial/rel).write_text((HERE/rel).read_text(encoding="utf8"), encoding="utf8")
update(rtl/"kem/hqc_kem_seq_fast.v", "hqc_mul_fir_word #(.W(384),",
       f"hqc_mul_fir_word #(.W({args.width}),", f"并行抽头环乘，每块 {args.width} 位")

if args.overlap:
    # At most 38 cycles per remaining block. Even the last block is ready
    # before word 135, allowing for the final short block and RAM latency.
    update(trial/rel, "state==DRAIN && consumer_ready && (count==0 || available==BLOCKS)",
           """(state==DOT || state==DRAIN) && consumer_ready &&
           (count==0 || available>=BLOCKS-3)""", "末三块计算与结果输出重叠")
    update(trial/rel, "    assign result_preview_valid=streaming;", """    // synthesis translate_off
    always @(posedge clk) if(rst_n && streaming && count!=0 && stream_addr/CHUNKS>=available)
        $fatal(1,"FIR read before commit, word %0d",stream_addr);
    // synthesis translate_on
    assign result_preview_valid=streaming;""", "仿真核验逐字读取严格晚于对应块提交")

if args.small_ram:
    for name in ("shared/sampler/hqc_rand_replay_local.v", "shared/sampler/hqc_sampler_idx_ram.v",
                 "decaps/decoding/rm/hqc_rm_sdf8_registered.v"):
        update(rtl/name, 'ram_style = "block"', 'ram_style = "distributed"', "改用分布式小容量存储")
if args.quad:
    # Substitute the window datapath inside the same module, preserving
    # its streaming, product memory, and standalone oracle interfaces.
    path = trial/rel
    s = path.read_text(encoding="utf8")
    a = s.index("    reg [W-1:0] head;")
    b = s.index("    reg [W-1:0] acc;", a)
    data = (HERE/rel.with_name("quad512.vh")).read_text(encoding="utf8")
    s = s[:a] + data + s[b:]
    for old, new in (("TAPS=2", "TAPS=4"), ("aligned[1] ^", "aligned[1] ^ aligned[2] ^ aligned[3] ^"),
                     ("loaded==WORDS-1+CHUNKS", "loaded==(BLOCKS+1)*CHUNKS-1"),
                     ("available>=BLOCKS-3", "available>=BLOCKS-6")):
        if old.startswith("available") and not args.overlap:
            continue
        if s.count(old) != 1:
            raise ValueError(old)
        s = s.replace(old, new)
    s = s.replace("末三块", "末六块").replace("双抽头共享窗口双口", "四抽头读取分布式窗口")
    path.write_text(s, encoding="utf8")

if args.fold_mask:
    # A DOT token always carries the first position. Only the odd lane can
    # be absent. Its mask and the accumulator clear fit the same LUT6.
    update(trial/rel, "selected<=active[2] ? coarse>>fine : 0;", "selected<=coarse>>fine;",
           "移位网络只负责对齐")
    update(trial/rel, "    wire [W-1:0] sum=aligned[0] ^ aligned[1] ^", """    reg [3:0] odd_valid;
    always @(posedge clk) odd_valid<={odd_valid[2:0],tap+1'b1<count};
    wire [W-1:0] sum=aligned[0] ^ (aligned[1] & {W{odd_valid[3]}}) ^""",
           "奇数权重的尾组屏蔽与累加器清零合并")
    path = trial/rel
    text = path.read_text(encoding="utf8")
    text = text.replace("        reg [2:0] active;\n", "")
    text = text.replace("            active<={active[1:0],tap+i<count};\n", "")
    path.write_text(text, encoding="utf8")
if args.gf_terms:
    path = rtl/"shared/codec/gf256/gf256_mul_rom_pair.v"
    update(path, """    reg [7:0] a_q;
    always @(negedge clk) a_q <= a;""", "", "下降沿锁存部分积，缩短 RS 写回半拍的归约路径")
    update(path, """always @(negedge clk) parity_q <= ^(b & MASK);
                assign terms[i] = a_q[i] & parity_q;""",
           """always @(negedge clk) parity_q <= a[i] & (^(b & MASK));
                assign terms[i] = parity_q;""", "在原时钟前半拍同时完成线性映射和部分积")
