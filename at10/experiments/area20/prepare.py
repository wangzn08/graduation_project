"""Build the low-LUT HQC v5.1 candidate from the verified three-tap reference."""
import argparse
from pathlib import Path
import shutil
import re
import subprocess
import sys

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
cli=argparse.ArgumentParser(description=__doc__)
cli.add_argument("directory",type=Path)
cli.add_argument("--width",type=int,choices=(128,256,384,512,1024),default=256)
cli.add_argument("--cycles",type=int,nargs=3,metavar=("KG","ENC","DEC"),required=True)
cli.add_argument("--lane-enables",action="store_true",help="Decode fixed 64-bit register write lanes")
cli.add_argument("--row-keccak",action="store_true",help="Share five Keccak columns across the five rows")
cli.add_argument("--area-map",action="store_true",help="Use Vivado's AreaOptimized_high synthesis directive")
cli.add_argument("--hard-state",action="store_true",help="Use Artix-7 flip-flop clock enable and synchronous reset for the parallel Keccak state")
cli.add_argument("--bitmap-scan",action="store_true",help="Use a synchronous bitmap in place of the 76-way Support2 comparator")
cli.add_argument("--index-decoder-bram",action="store_true",help="Pack multiplier indices into a narrow BRAM and move synchronous decoder tables into BRAM")
cli.add_argument("--compact-low-bitmap",action="store_true",help="Clear a one-bit LUTRAM in parallel with the high Support2 bitmap")
cli.add_argument("--window-bram",action="store_true",help="Store overlapping operand windows in dual-port BRAM")
cli.add_argument("--sweep-bitmap",action="store_true",help="Clear the 139 dense sampler rows while waiting for random words")
cli.add_argument("--seed-absorb",action="store_true",help="Write both SHAKE seeds through the existing absorption XOR")
cli.add_argument("--encode-rom",action="store_true",help="Prefetch RS products and RM codewords from synchronous block ROM")
cli.add_argument("--direct-positions",action="store_true",help="Write sampler locations straight into the multiplier BRAM")
cli.add_argument("--bit-ports",action="store_true",help="Set one Support2 bit at a time and clear 64 bits per clock using RAMB18E1")
args=cli.parse_args()
if args.bit_ports and (not args.bitmap_scan or args.compact_low_bitmap):
    cli.error("--bit-ports requires --bitmap-scan and replaces --compact-low-bitmap")
if args.direct_positions and not args.index_decoder_bram:
    cli.error("--direct-positions requires --index-decoder-bram")
if args.width==384 and not args.window_bram:
    cli.error("384 bits requires --window-bram")
if args.seed_absorb and not args.hard_state:
    cli.error("--seed-absorb requires --hard-state")
if args.sweep_bitmap and not args.bitmap_scan:
    cli.error("--sweep-bitmap uses the two-cycle Support2 scanner")
if args.window_bram and args.width not in (256,384):
    cli.error("--window-bram requires --width 256 or 384")
if args.compact_low_bitmap and not args.bitmap_scan:
    cli.error("--compact-low-bitmap requires --bitmap-scan")
if args.hard_state and args.row_keccak:
    cli.error("The row engine has its own state memory")
trial=args.directory.resolve()
if min(args.cycles)<1:
    cli.error("Cycle budgets must be positive")
flags=("--specialize-ready --sampler-lutram --refill --gf-linear --wide-fir "
       "--short-calendar --serial-result --tail-at-ram --scan-dense --shared-bitmap "
       "--root-pipeline --local-replay --single-bitmap-port --three-taps --compact-sponge "
       "--clear-inactive-taps --vector-bram").split()
subprocess.run([sys.executable,str(ROOT/"experiments/vector_store/run.py"),"prepare",
                *flags,"--build-dir",str(trial)],check=True)
for path in (HERE/"rtl").rglob("*.v"):
    shutil.copyfile(path,trial/path.relative_to(HERE))
def change(path, old, new):
    s=path.read_text(encoding="utf8")
    if s.count(old)!=1:
        raise ValueError(f"{path}: expected one {old!r}")
    path.write_text(s.replace(old,new),encoding="utf8")

sources=trial/"rtl/sources.f"
change(sources,"hqc_mul_fir_wide.v","hqc_mul_fir_word.v")
change(sources,"hqc51_join_core.v","hqc51_public_first.v")
change(sources,"rtl/shared/multiplier/hqc_fir_result_store.v\n","")
seq=trial/"rtl/kem/hqc_kem_seq_fast.v"
change(seq,"hqc_mul_fir_wide #(.TAPS(3),",f"hqc_mul_fir_word #(.W({args.width}),")
for name,op,old,new,limit in zip(("keygen","encaps","decaps"),("KG","ENC","DEC"),
                                  (1620,3890,6100),args.cycles,(8000,12000,20000)):
    change(seq,f"{op}_RELEASE_CLOCKS = {old}",f"{op}_RELEASE_CLOCKS = {new}")
    bench=trial/f"tb/tb_hqc51_{name}.sv"
    text=bench.read_text(encoding="utf8")
    for before,after in [(limit,2*new),(old,new),(old-1,new-1),(old-2,new-2)]:
        text=re.sub(rf"\b{before}\b",str(after),text)
    text=re.sub(r"#(\d{7,});",lambda m:"#"+str(int(m[1])*20)+";",text)
    text=re.sub(r"minimum\s*=\s*10000", "minimum = 2147483647",text)
    bench.write_text(text,encoding="utf8")
s=seq.read_text(encoding="utf8")
a=s.index("localparam signed [31:0] RELEASE_AGE_W")
b=s.index("wire release_due",a)
width=max(args.cycles).bit_length()
s=s[:a]+s[a:b].replace("= 13;",f"= {width};").replace("[12:0]",f"[{width-1}:0]")+s[b:]
seq.write_text("// 迭代：20k LUT 单抽头同步 RAM 环乘，三个发布期限随候选配置。\n"+s,encoding="utf8")
sp=trial/"rtl/shared/hash/hqc_sponge_fast.v"
s=sp.read_text(encoding="utf8")
a=s.index("hqc51_join_core joiner("); b=s.index("genvar _gv_lane_2;",a)
s=s[:a]+"""wire [4:0] public_read_lane;
    wire [4:0] selected_lane=join_live ? public_read_lane : squeeze_lane_q;
    assign jword=state_lane_q[selected_lane];
    assign jr=1'b0;
    assign parked=1600'b0;
    hqc51_public_first joiner(
        .clk(clk),.rst_n(rst_n && (join_start || join_live)),.start(join_start),
        .secret_seed(secret_seed),.public_seed(public_seed),.take(join_live && sq_ready && !sq_stop),
        .read_lane(public_read_lane),.read_data(jword),
        .join_round(ji),.join_step(js),.join_load(jl),.join_clear(jc),.join_lane(jlane),.join_seed(jseed),
        .valid(jvalid),.h_we(join_h_we),.h_done(),.h_addr(join_h_addr),.h_data(join_h_data)
    );
    """+s[b:]
s=s.replace("(join_live ? jword : state_lane_q[squeeze_lane_q])","jword")
sp.write_text("// 迭代：20k LUT 公有向量和私有随机流分时占用同一个 Keccak 状态。\n"+s,encoding="utf8")

# The sampler issues at most one write and one read per bank.
for name in ("hqc_sampler_fast.v","hqc_sampler_idx_ram.v"):
    path=trial/"rtl/shared/sampler"/name
    change(path,'ram_style = "distributed"', 'ram_style = "block"')
    text=path.read_text(encoding="utf8")
    path.write_text("// 迭代：20k LUT 版的同步采样存储映射到 BRAM。\n"+text, encoding="utf8")
path=trial/"rtl/shared/sampler/hqc_sampler_fast.v"
change(path,"reg [63:0] rdata_q;","reg [63:0] ram_read, forwarded; reg use_forward; wire [63:0] rdata_q = use_forward ? forwarded : ram_read;")
change(path,"rdata_q <= (scan_read && forward) ? scan_word : words[read_row];",
       "begin ram_read <= words[read_row]; use_forward <= scan_read && forward; if(scan_read && forward) forwarded <= scan_word; end")
path=trial/"rtl/shared/sampler/hqc_rand_replay_local.v"
change(path,'ram_style = "distributed"', 'ram_style = "block"')
change(path,"assign replay_data = words[read_addr];", """wire advance = replay_valid && replay_ready && read_addr < RAW_WORDS-1;
    wire [INDEX_BITS-1:0] address = capture_start ? (bypass_prefix ? BYPASS_WORDS : 0)
                                                    : (advance ? read_addr+1'b1 : read_addr);
    reg [63:0] data_q, bypass_data;
    reg bypass_q;
    always @(posedge clk) begin
        data_q <= words[address];
        bypass_q <= capture_valid && capture_ready && address==write_addr;
        if(capture_valid && capture_ready) bypass_data <= capture_data;
    end
    assign replay_data = bypass_q ? bypass_data : data_q;""")
text=path.read_text(encoding="utf8")
path.write_text("// 迭代：20k LUT 版同步预读下一随机字，并旁路同址写入。\n"+text,encoding="utf8")

if args.lane_enables:
    fields={"seed_pke":4,"sigma":2,"seed_dk":4,"seed_ek":4,"k_bar_q":4,"hash_ek_q":4,"k_theta_q":8}
    pattern=re.compile(r"^(\s*)(\w+)\[64 \* (.+?)\+:64\] <= sp_sq_data;",re.M)
    def lane_case(match):
        indent,name,index=match.groups()
        lines=[f"{indent}case ({index})"]
        for i in range(fields[name]):
            lines.append(f"{indent}    {i}: {name}[{64*i}+:64] <= sp_sq_data;")
        lines.extend((f"{indent}    default: ;",f"{indent}endcase"))
        return "\n".join(lines)
    for target,count in ((seq,7),(trial/"rtl/keygen/seed_expansion/hqc51_seed_expand.v",4)):
        s,found=pattern.subn(lane_case,target.read_text(encoding="utf8"))
        assert found==count
        target.write_text("// 迭代：20k LUT 实验按 64 位字显式译码种子与摘要写使能。\n"+s,encoding="utf8")
if args.area_map:
    path=trial/"scripts/implement_ooc.tcl"
    change(path,"-flatten_hierarchy rebuilt","-flatten_hierarchy rebuilt -directive AreaOptimized_high")
if args.row_keccak:
    change(sources,"rtl/shared/hash/hqc_keccak_round.v","rtl/shared/hash/hqc_keccak_row_engine.v")
    path=trial/"rtl/shared/hash/hqc51_public_first.v"
    change(path,"input wire clk,rst_n,start,take,","input wire clk,rst_n,start,take,round_ready,")
    change(path,"PERMUTE: if(join_round==23)","PERMUTE: if(!round_ready) join_round<=join_round; else if(join_round==23)")
    s=sp.read_text(encoding="utf8")
    s=s.replace("assign jword=state_lane_q[selected_lane];","wire round_ready;")
    s=s.replace(".read_lane(public_read_lane),",".round_ready(round_ready),.read_lane(public_read_lane),")
    a=s.index("genvar _gv_lane_2;")
    b=s.index("always @(*) begin",a)
    s=s[:a]+"""wire clear_state=join_live ? jc : sponge_state_q==4'd1;
    hqc_keccak_row_engine engine(
        .clk(clk),.rst_n(rst_n),.permute(join_live ? js : sponge_state_q==4'd5),
        .round_index(join_live ? ji : round_q),.clear(clear_state),.join_init(join_live),
        .write_lane(join_live ? jl : lane_we),.replace_lane(join_live),
        .write_addr(join_live ? {3'b0,jlane} : lane_waddr),.read_addr(selected_lane),
        .write_data(join_live ? jseed : lane_xor_data),.read_data(jword),.round_done(round_ready)
    );
    """+s[b:]
    a=s.index("generate",s.index("assign sq_two"))
    b=s.index("endgenerate",a)+len("endgenerate")
    s=s[:a]+"assign sq_data=jword;\n    assign sq_data_hi=64'b0;"+s[b:]
    s=s.replace("assign sq_two = (((WIDE_SQUEEZE","assign sq_two = (((1'b0")
    s=s.replace("4'd5:\n\t\t\t\t\t\tif (round_q","4'd5: if(round_ready)\n\t\t\t\t\t\tif (round_q")
    assert "4'd5: if(round_ready)" in s
    sp.write_text("// 迭代：五列行引擎在末行完成时推进轮号。\n"+s,encoding="utf8")

if args.hard_state:
    s=sp.read_text(encoding="utf8")
    s=s.replace('reg [63:0] state_lane_q [0:24]','wire [63:0] state_lane_q [0:24]')
    a=s.index("            always @(posedge clk) begin",s.index("localparam [63:0] JOIN_PADDING"))
    b=s.index("\n\t\tend\n\tendgenerate",a)
    s=s[:a]+"""            genvar z;
            for(z=0;z<64;z=z+1) begin : g_bit
                wire d=seed_lane ? jseed[z] : next_lane[z];
                if(JOIN_PADDING[z]) begin : g_pad
                    FDRE state_ff(.C(clk),.CE(advance_lane || clear_lane),.R(clear_lane && !join_live),
                                  .D((clear_lane && join_live) || d),.Q(state_lane_q[lane][z]));
                end else begin : g_regular
                    FDRE state_ff(.C(clk),.CE(advance_lane),.R(clear_lane),.D(d),.Q(state_lane_q[lane][z]));
                end
            end""" +s[b:]
    sp.write_text("// 迭代：完整 Keccak 状态的普通位直接使用器件触发器的同步清零与写使能。\n"+s,encoding="utf8")
    change(trial/"scripts/simulate.py","unisim = ['LUT6',","unisim = ['FDRE', 'LUT6',")
    # UNISIM FDRE obeys the FPGA startup reset until 100 ns; start the test after configuration.
    for name in ("keygen","encaps","decaps"):
        tb=trial/f"tb/tb_hqc51_{name}.sv"
        src=tb.read_text(encoding="utf8")
        marker="repeat(16) @(negedge clk);" if name=="decaps" else "repeat (5) @(negedge clk);"
        assert marker in src
        tb.write_text(src.replace(marker,"wait (glbl.GSR === 1'b0);\n        "+marker,1),encoding="utf8")

if args.bitmap_scan:
    change(sources,"hqc_support2_public_scan.v","hqc_support2_bitmap_scan.v")
    change(seq,"hqc_support2_public_scan #(","hqc_support2_bitmap_scan #(")

if args.compact_low_bitmap:
    path=trial/"rtl/shared/sampler/hqc_support2_bitmap_scan.v"
    change(path,"reg [127:0] low;",'(* ram_style="distributed" *) reg low[0:127];')
    change(path,"wipe<=2;low<=0;cursor", "wipe<=2;cursor")
    change(path,"                if(selected<128) low[selected[6:0]]<=1'b1;\n","")
    change(path,"        if(mapped_valid) raw[stored]<=mapped;", """        // 清高位图时同时清低位 128 个地址，复用同一个 LUTRAM 写口。
        if((clearing && wipe<130) || (state==RETIRE && selected<128))
            low[clearing ? wipe[6:0] : selected[6:0]]<=!clearing;
        if(mapped_valid) raw[stored]<=mapped;""")

if args.index_decoder_bram:
    path=trial/"rtl/shared/multiplier/hqc_mul_fir_word.v"
    s=path.read_text(encoding="utf8")
    a=s.index("    (* ram_style=",s.index("reg [3:0] coeff_issue"))
    b=s.index("    assign idx_group=",a)
    s=s[:a]+"""    // 装载稠密操作数期间，每八拍请求一组索引，将八个位置顺序写入窄 BRAM。
    (* ram_style="block" *) reg [14:0] positions [0:127];
    reg [119:0] incoming_positions;
    reg [2:0] request_phase, remaining;
    reg [6:0] index_write;
    reg [14:0] exponent;
    assign idx_re=state==LOAD && request_phase==0 && {coeff_issue,3'b0}<count;
"""+s[b:]
    s=s.replace("    wire [14:0] exponent=coefficients[tap[6:3]][(7-tap[2:0])*15+:15];","")
    a=s.index("        if(idx_re) begin coeff_return")
    b=s.index("        pos<=",a)
    s=s[:a]+"""        // DOT 中预读下一位置；首拍及每个块的边界均预读位置零。
        exponent<=positions[state==DOT && tap+1'b1<count ? tap+1'b1 : 7'd0];
        if(state==LOAD) request_phase<=request_phase+1'b1;
        if(idx_re) coeff_issue<=coeff_issue+1'b1;
        if(&idx_rvalid) begin
            incoming_positions<=idx_rdata;
            remaining<=7;
        end else if(remaining!=0) begin
            incoming_positions<=incoming_positions<<15;
            remaining<=remaining-1'b1;
        end
        if(remaining!=0 || (&idx_rvalid)) begin
            positions[index_write]<=(&idx_rvalid) ? idx_rdata[119:105] : incoming_positions[104:90];
            index_write<=index_write+1'b1;
        end
"""+s[b:]
    s=s.replace("count<=weight; coeff_issue<=0;", "count<=weight; request_phase<=0; index_write<=0; remaining<=0; coeff_issue<=0;")
    path.write_text("// 迭代：组索引在稠密字装入期间串行写入 128×15 位 BRAM，计算预读下一位置。\n"+s,encoding="utf8")
    for suffix,attribute in (("rm/hqc_rm_prefix_rom8.v","rom_style"),("rm/hqc_rm_stream8_table.v","ram_style"),("rs/hqc_wb_basis_scheduled.v","ram_style")):
        path=trial/"rtl/decaps/decoding"/suffix
        change(path,attribute+' = "distributed"',attribute+' = "block"')
        path.write_text("// 迭代：20k LUT 版将同步系数表和暂存库映射到 BRAM。\n"+path.read_text(encoding="utf8"),encoding="utf8")

if args.window_bram:
    path=trial/"rtl/shared/multiplier/hqc_mul_fir_word.v"
    s=path.read_text(encoding="utf8")
    a=s.index("    reg [F-1:0] shift;")
    b=s.index("    reg [W+14:0] coarse;",a)
    if args.width==256 and not args.direct_positions:
        loader="""    // 相邻三字形成两个间隔 64 位的窗口，装入时双口同时写，计算时只需一次读。
    reg [127:0] older, previous;
    reg [5:0] shift;
    reg [319:0] window;
    wire [383:0] triple={load_word,previous,older};
    wire push_pair=write_input && loaded>=2;
    wire [8:0] left_addr={(loaded-8'd2),1'b0};
    wire [8:0] port_a=push_pair ? left_addr : pos[14:6];
    (* ram_style="block" *) reg [319:0] windows[0:511];
    always @(posedge clk) begin
        if(write_input) begin
            older<=previous;
            previous<=load_word;
            if(loaded==0) head[127:0]<=raw;
            if(loaded==1) head[255:128]<=raw;
        end
    end
    always @(posedge clk) begin
        if(push_pair) windows[port_a]<=triple[319:0];
        window<=windows[port_a];
    end
    always @(posedge clk) begin
        if(push_pair) windows[left_addr+1'b1]<=triple[383:64];
    end
"""
    else:
        loader="""    // 以 64 位为步距，每拍写入一对相邻窗口，计算时只需一次读。
    reg [W-1:0] history;
    reg [5:0] shift;
    reg [W+63:0] window;
    wire [W+127:0] span={load_word,history};
    wire push_pair=write_input && loaded>=CHUNKS;
    wire [7:0] base_word=loaded-CHUNKS;
    wire [8:0] left_addr={base_word,1'b0};
    wire [8:0] port_a=push_pair ? left_addr : pos[14:6];
    (* ram_style="block" *) reg [W+63:0] windows[0:511];
    always @(posedge clk) begin
        if(write_input) begin
            history<={load_word,history[W-1:128]};
            if(loaded<CHUNKS) head<={raw,head[W-1:128]};
        end
    end
    always @(posedge clk) begin
        if(push_pair) windows[port_a]<=span[W+63:0];
        window<=windows[port_a];
    end
    always @(posedge clk) begin
        if(push_pair) windows[left_addr+1'b1]<=span[W+127:64];
    end
"""
    s=s[:a]+loader+s[b:]
    s=s.replace("shift<=pos[F-1:0]; odd<=pos[F];","shift<=pos[5:0];")
    s=s.replace("window>>{shift[F-1:4],4'b0}","window>>{shift[5:4],4'b0}")
    if args.width==384 or args.direct_positions:
        s=s.replace("({8'b0,block_num}<<F)-exponent","(block_num*W)-exponent")
    if args.width==384:
        s=s.replace("wire final_store=write_addr%CHUNKS==CHUNKS-1", "reg [1:0] part;\n    wire final_store=part==2")
        s=s.replace("writeback<=writeback>>128;", "part<=part+1'b1; writeback<=writeback>>128;")
        s=s.replace("writing<=1; writeback<=sum;", "part<=0; writing<=1; writeback<=sum;")
    label="256 位环乘" if args.width==256 and not args.direct_positions else "环乘"
    path.write_text(f"// 迭代：{label}按 64 位步距将重叠窗口写入双端口 BRAM，缩小移位网络。\n"+s,encoding="utf8")

if args.sweep_bitmap:
    path=trial/"rtl/shared/sampler/hqc_sampler_fast.v"
    s=path.read_text(encoding="utf8")
    a=s.index("reg [127:0] bitmap_low_q;")
    b=s.index("localparam [0:0] BITMAP_LOOKAHEAD",a)
    s=s[:a]+"""reg [7:0] wipe_addr;
    wire wiping=wipe_addr<139;
    wire [127:0] bitmap_word;
    """+s[b:]
    a=s.index("wire bitmap_query_high")
    b=s.index("wire bitmap_accept",a)
    s=s[:a]+"""wire bitmap_hit=bitmap_word[bitmap_target_q[6:0]];
    """+s[b:]
    s=s.replace("assign s1_assembly_slot = (state_q == 4'd1)", "assign s1_assembly_slot = (!wiping && state_q == 4'd1)")
    a=s.index("wire bitmap_high_write")
    b=s.index("function automatic [14:0] reduce_radix4_two",a)
    s=s[:a]+"""// Support1 查询和 Support2 倒序输出均间隔至少两拍。读后下一拍写回。
    (* ram_style="block" *) reg [127:0] rows [0:138];
    reg [127:0] row_q;
    reg [14:0] location;
    reg scan_pending;
    wire [14:0] requested=scan_write ? scan_index : bitmap_query_target;
    wire [7:0] read_row=dense_re ? dense_addr : requested[14:7];
    wire [7:0] write_row=wiping ? wipe_addr : location[14:7];
    wire [127:0] updated=row_q | (128'b1 << location[6:0]);
    assign bitmap_word=row_q;
    assign dense_data=row_q;
    always @(posedge clk) begin
        if(!rst_n) wipe_addr<=139;
        else if(scan_clear || (state_q==0 && start)) wipe_addr<=0;
        else if(wiping) wipe_addr<=wipe_addr+1'b1;
        scan_pending<=rst_n && scan_write;
        dense_valid<=rst_n && dense_re;
        if(scan_write || bitmap_query) location<=requested;
        if(scan_write || bitmap_query || dense_re) row_q<=rows[read_row];
        if(rst_n && (wiping || scan_pending || bitmap_accept))
            rows[write_row]<=wiping ? 128'b0 : updated;
    end
    // synthesis translate_off
    // 保留整机测试台统计高地址访问的观察点。
    wire bitmap_query_high=bitmap_query_target>=128;
    wire bitmap_high_write=bitmap_accept && bitmap_chosen>=128;
    always @(posedge clk) if(rst_n) begin
        if((wiping && (scan_write || bitmap_query || dense_re)) ||
           (scan_pending && scan_write) || (dense_re && (scan_write || bitmap_query)))
            $fatal(1,"sampler bitmap access collision");
        if(dense_re && (scan_pending || bitmap_accept) && read_row==write_row)
            $fatal(1,"sampler bitmap stale read");
    end
    // synthesis translate_on
    """+s[b:]
    path.write_text("// 迭代：用共享 128 位 BRAM 和 139 拍后台清空替换有效位向量与低位旁路。\n"+s,encoding="utf8")

if args.seed_absorb:
    control=trial/"rtl/shared/hash/hqc51_public_first.v"
    change(control,"SQUEEZE=3;", "SQUEEZE=3,INIT=4;")
    change(control,"reg [1:0] state;", "reg [2:0] state;")
    change(control,"assign join_clear=join_load && lane==0;", "assign join_clear=state==INIT;")
    change(control,"start ? LOAD : IDLE;", "start ? INIT : IDLE;")
    change(control,"secret<=1; lane<=0; state<=LOAD;", "secret<=1; lane<=0; state<=INIT;")
    change(control,"            LOAD: if(lane==3)", "            INIT: state<=LOAD;\n            LOAD: if(lane==3)")
    control.write_text("// 迭代：写种子前用一拍清空状态并置入 SHAKE 填充。\n"+control.read_text(encoding="utf8"),encoding="utf8")
    change(sp,"wire d=seed_lane ? jseed[z] : next_lane[z];","wire d=next_lane[z];")
    change(sp,".permute(join_live || (sponge_state_q == 4'd5))", ".permute(join_live ? js : (sponge_state_q == 4'd5))")
    change(sp,".absorb_data(lane_xor_data)",".absorb_data(join_live ? jseed : lane_xor_data)")
    sp.write_text("// 迭代：种子复用消息吸收异或器，免去四个 64 位写入选择器。\n"+sp.read_text(encoding="utf8"),encoding="utf8")

if args.encode_rom:
    from encode_tables import prepare_encoder
    prepare_encoder(trial)

if args.direct_positions:
    path=trial/"rtl/shared/multiplier/hqc_mul_fir_word.v"
    s=path.read_text(encoding="utf8")
    a=s.index("    output wire idx_re,")
    b=s.index("    output wire [7:0] src_re",a)
    s=s[:a]+"""    input wire index_we,input wire [6:0] index_address,input wire [14:0] index_data,
"""+s[b:]
    a=s.index("    reg [3:0] coeff_issue")
    b=s.index("    wire request=",a)
    s=s[:a]+"""    (* ram_style="block" *) reg [14:0] positions [0:127];
    reg [14:0] exponent;
    // 上游先按位置写完一整个支撑集，重用该集合的多次乘法直接读同一块 RAM。
    always @(posedge clk) begin
        if(index_we) positions[index_address]<=index_data;
        exponent<=positions[state==DOT && tap+1'b1<count ? tap+1'b1 : 7'd0];
    end
    // synthesis translate_off
    always @(posedge clk) if(rst_n && index_we && state==DOT)
        $fatal(1,"overwriting locations during ring product");
    // synthesis translate_on
"""+s[b:]
    a=s.index("        // DOT 中预读")
    b=s.index("        pos<=",a)
    s=s[:a]+s[b:]
    s=s.replace("request_phase<=0; index_write<=0; remaining<=0; coeff_issue<=0; ","")
    path.write_text("// 迭代：采样器直接写入单份位置 BRAM，省去八库和二次装载。\n"+s,encoding="utf8")
    s=seq.read_text(encoding="utf8")
    a=s.index("reg [3:0] y_idx_we;")
    b=s.index("reg [6:0] copy_req_q;",a)
    s=s[:a]+s[b:]
    a=s.index("function automatic signed [1:0] sv2v_cast_2_signed;")
    b=s.index("reg codec_start_q;",a)
    s=s[:a]+s[b:]
    a=s.index(".idx_re(mul_idx_re),")
    b=s.index(".src_re(mem_mul_re)",a)
    s=s[:a]+""".index_we(direct_index_we),
        .index_address(direct_index_waddr),
        .index_data(direct_index_wdata),
        """+s[b:]
    s=re.sub(r"^.*mul_prior_idx_req_q.*\n","",s,flags=re.M)
    seq.write_text("// 迭代：把已登记的支撑位置直接送往环乘 BRAM。\n"+s,encoding="utf8")
    change(sources,"rtl/shared/multiplier/hqc_mul_idx_store8.v\n","")

if args.bit_ports:
    path=trial/"rtl/shared/sampler/hqc_support2_bitmap_scan.v"
    s=path.read_text(encoding="utf8")
    a=s.index("    reg [127:0] low;")
    b=s.index("    assign busy=",a)
    s=s[:a]+"""    // 四库按位置低两位分配。A 口逐位查询和写入，B 口一次清连续 16 位。
    reg [14:0] current, request;
    wire [3:0] hit;
    wire duplicate=hit[current[1:0]];
    wire [14:0] selected=duplicate ? {8'b0,cursor} : current;
    wire [14:0] location=state==QUERY ? request : selected;
    wire clearing=state==GATHER && wipe<=276;
    genvar bank;
    generate for(bank=0; bank<4; bank=bank+1) begin : g_bitmap
        wire [15:0] data;
        wire set_bit=state==RETIRE && selected[1:0]==bank;
        RAMB18E1 #(
            .RAM_MODE("TDP"), .READ_WIDTH_A(1), .WRITE_WIDTH_A(1),
            .READ_WIDTH_B(0), .WRITE_WIDTH_B(18), .DOA_REG(0), .DOB_REG(0)
        ) bits (
            .CLKARDCLK(clk), .CLKBWRCLK(clk),
            .ENARDEN(state==QUERY || set_bit), .ENBWREN(clearing),
            .ADDRARDADDR({1'b0,location[14:2]}), .ADDRBWRADDR({1'b0,wipe,4'b0}),
            .WEA({2{set_bit}}), .WEBWE({2'b00,{2{clearing}}}),
            .DIADI(16'd1), .DIBDI(16'b0), .DIPADIP(2'b0), .DIPBDIP(2'b0),
            .REGCEAREGCE(1'b0), .REGCEB(1'b0), .RSTRAMARSTRAM(1'b0), .RSTRAMB(1'b0),
            .RSTREGARSTREG(1'b0), .RSTREGB(1'b0), .DOADO(data), .DOBDO(), .DOPADOP(), .DOPBDOP()
        );
        assign hit[bank]=data[0];
    end endgenerate
    // 在 RAM 之前选择预取地址，推断单个同步读口。
    wire [6:0] prefetch_address=state==RETIRE && cursor!=0 ? cursor-1'b1 : WEIGHT-1;
    always @(posedge clk) begin
        if(mapped_valid) raw[stored]<=mapped;
        if(state==QUERY) current<=request;
        if((state==GATHER && stored==WEIGHT) || (state==RETIRE && cursor!=0))
            request<=raw[prefetch_address];
    end
"""+s[b:]
    s=s.replace('ram_style="distributed"','ram_style="block"')
    s=s.replace("wipe<=2;low<=0;","wipe<=0;")
    s=s.replace("                if(selected<128) low[selected[6:0]]<=1'b1;\n","")
    s=s[s.index("module hqc_support2_bitmap_scan"):]
    path.write_text("// 作用：倒序检查 Support2 候选，重复时改选当前索引。\n"
                    "// 迭代：四块非对称 BRAM 每拍清 64 位，每两拍查询并设置一位。\n"+s,encoding="utf8")
    path=trial/"rtl/shared/sampler/hqc_rand_replay_local.v"
    s=path.read_text(encoding="utf8")
    a=s.index("    reg [63:0] data_q, bypass_data;")
    b=s.index("    always @(posedge clk) begin",s.index("    assign replay_data",a))
    s=s[:a]+"""    // 回放首地址为 0 或 38，完整接收 114 个字后才允许取数。
    reg [63:0] data_q;
    always @(posedge clk) data_q<=words[address];
    assign replay_data=data_q;
    // synthesis translate_off
    initial if(BYPASS_WORDS>=RAW_WORDS-1) $fatal(1,"replay start overlaps last write");
    // synthesis translate_on
"""+s[b:]
    path.write_text("// 迭代：回放起点先于捕获末字写入，直接使用 RAM 预读数据。\n"+s,encoding="utf8")
