"""Isolate the all-distributed eight-bank vector-store trial and its reports."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser()
parser.add_argument('action', choices=['prepare', 'simulate', 'route'])
parser.add_argument('--specialize-ready', action='store_true',
                    help='Also specialize sponge consumers with unconditional ready')
parser.add_argument('--sampler-lutram', action='store_true',
                    help='Map the sampler bitmap and index RAM to LUTRAM')
parser.add_argument('--last-slot', action='store_true',
                    help='Defer fetching the next Support1 candidate during the last-position bitmap check')
parser.add_argument('--refill', action='store_true',
                    help='Service a starved Y stream at public permutation boundaries')
parser.add_argument('--gf-input', action='store_true',
                    help='Move the four RS multipliers’ falling-edge register to their operands')
parser.add_argument('--gf-linear', action='store_true',
                    help='Register A and the constant-mask parities of B at the RS half-cycle boundary')
parser.add_argument('--wide-fir', action='store_true',
                    help='Compute four 512-bit sparse contributions per global clock')
parser.add_argument('--short-calendar', action='store_true',
                    help='Use the wide-FIR experimental public deadlines 1400/4150/6100')
parser.add_argument('--serial-result', action='store_true',
                    help='Serialize each completed 512-bit FIR block into one 128-bit result RAM')
parser.add_argument('--tail-at-ram', action='store_true',
                    help='Register the tail flag alongside the vector data and apply it at the RAM write')
parser.add_argument('--cases', type=int, default=100)
parser.add_argument('--build-dir', type=Path,
                    help='Use a separate directory when reproducing a trial with existing reports')
parser.add_argument('--scan-dense', action='store_true',
                    help='Reuse the reverse scan for r2, e and r1 and assemble the dense output during retirement')
parser.add_argument('--shared-bitmap', action='store_true',
                    help='Write the retired Support2 indices into the existing Support1 bitmap')
parser.add_argument('--root-pipeline', action='store_true',
                    help='Pipeline RS root counting and singular detection into the next unused cycle')
parser.add_argument('--local-replay', action='store_true',
                    help='Replay 64-bit Support2 randomness from a local LUTRAM')
parser.add_argument('--single-bitmap-port', action='store_true',
                    help='Select one read and one write address before each shared bitmap half bank')
parser.add_argument('--banked-result', action='store_true',
                    help='Write four 128-bit result banks in parallel instead of buffering the 512-bit block')
parser.add_argument('--three-taps', action='store_true',
                    help='Use three 512-bit sparse contributions per clock to reduce LUT count')
parser.add_argument('--compact-sponge', action='store_true',
                    help='Use indexed SHAKE rate readout and a shared lane write path')
parser.add_argument('--clear-inactive-taps', action='store_true',
                    help='Clear inactive FIR pipeline registers before the block XOR')
parser.add_argument('--vector-bram', action='store_true',
                    help='Keep the eight vector banks in synchronous block RAM')
args = parser.parse_args()
name = 'vector_lutram'
if args.vector_bram:
    name += '_bram'
if args.specialize_ready:
    name += '_ready'
if args.sampler_lutram:
    name += '_sampler'
if args.last_slot:
    name += '_lastslot'
if args.refill:
    name += '_refill'
if args.gf_input:
    name += '_gfinput'
if args.gf_linear:
    if args.gf_input:
        parser.error('select one GF register placement')
    name += '_gflinear'
if args.wide_fir:
    name += '_widefir'
if args.short_calendar:
    if not args.wide_fir:
        parser.error('--short-calendar requires --wide-fir')
    name += '_short'
if args.serial_result:
    if not args.wide_fir:
        parser.error('--serial-result requires --wide-fir')
    name += '_serial'
if args.tail_at_ram:
    name += '_tail'
if args.scan_dense:
    name += '_scan'
if args.shared_bitmap:
    if not args.scan_dense:
        parser.error('--shared-bitmap requires --scan-dense')
    name += '_shared'
if args.root_pipeline:
    name += '_roots'
if args.local_replay:
    name += '_local'
if args.single_bitmap_port:
    if not args.shared_bitmap:
        parser.error('--single-bitmap-port requires --shared-bitmap')
    name += '_port'
if args.banked_result:
    if not args.serial_result:
        parser.error('--banked-result requires the --serial-result interface')
    name += '_banks'
if args.three_taps:
    if not (args.short_calendar and args.scan_dense and args.local_replay):
        parser.error('--three-taps requires the local-replay scan schedule and short calendar')
    name += '_tap3'
if args.compact_sponge:
    name += '_hash'
if args.clear_inactive_taps:
    if not args.wide_fir:
        parser.error('--clear-inactive-taps requires --wide-fir')
    name += '_clear'
TRIAL = args.build_dir.resolve() if args.build_dir else ROOT / 'build' / name
if args.action == 'prepare':
    for folder in ('rtl', 'constraints', 'scripts', 'docs'):
        shutil.copytree(ROOT / folder, TRIAL / folder, dirs_exist_ok=True)
    (TRIAL / 'tb').mkdir(exist_ok=True)
    for source in (ROOT / 'tb').glob('*.sv'):
        shutil.copy2(source, TRIAL / 'tb' / source.name)
    path = TRIAL / 'rtl/platform/memory/hqc_vec128_single_clock.v'
    code = path.read_text(encoding='utf8')
    assert code.count('ram_style="block"') == 1
    if not args.vector_bram:
        path.write_text('// 迭代：AT10 向量存储实验，同步接口与原时序保持一致，八个 bank 映射到分布式 RAM。\n' + code.replace('ram_style="block"','ram_style="distributed"'), encoding='utf8')
    if args.tail_at_ram:
        code = path.read_text(encoding='utf8')
        for old, new in (
            ('reg [127:0] write_data_q;', "reg [127:0] write_data_q;\n    reg write_tail_q;\n    wire [127:0] masked_data = write_tail_q ? {123'd0,write_data_q[4:0]} : write_data_q;"),
            ('mem[scalar_row_q]<=write_data_q;', 'mem[scalar_row_q]<=masked_data;'),
            ("write_data_q<=scalar_tail ? {123'd0,scalar_wdata[4:0]} : scalar_wdata;", 'write_data_q<=scalar_wdata;\n        write_tail_q<=scalar_tail;'),
        ):
            assert code.count(old) == 1
            code = code.replace(old, new)
        path.write_text('// 迭代：AT10 将尾字标志和数据一起寄存，写入 RAM 时再清除高 123 位。\n' + code, encoding='utf8')
    if args.specialize_ready:
        path = TRIAL / 'rtl/kem/hqc_kem_seq_fast.v'
        code = path.read_text(encoding='utf8')
        for state in (1, 6, 18, 19, 49, 61):
            guard = f"7'd{state}:\n\t\t\t\t\tif (sp_sq_valid && sp_sq_ready)"
            assert code.count(guard) == 1, guard
            code = code.replace(guard, guard.replace(' && sp_sq_ready', ''))
        for before, after in (
            ("(((state_q == 7'd6) && sp_sq_valid) && sp_sq_ready)", "((state_q == 7'd6) && sp_sq_valid)"),
            ('dec_h_ready_q || (sp_sq_valid && sp_sq_ready)', 'dec_h_ready_q || sp_sq_valid'),
        ):
            assert code.count(before) == 1, before
            code = code.replace(before, after)
        path.write_text('// 迭代：AT10 在恒定接收的哈希状态就地判定握手，移除采样器到哈希写使能的路径。\n' + code, encoding='utf8')
    if args.sampler_lutram:
        for filename in ('hqc_sampler_fast.v', 'hqc_sampler_idx_ram.v'):
            path = TRIAL / 'rtl/shared/sampler' / filename
            code = path.read_text(encoding='utf8')
            assert code.count('ram_style = "block"') == 1
            code = code.replace('ram_style = "block"', 'ram_style = "distributed"')
            path.write_text('// 迭代：AT10 采样存储采用分布式 RAM，保持原读写地址和使能。\n' + code, encoding='utf8')
    if args.last_slot:
        path = TRIAL / 'rtl/shared/sampler/hqc_sampler_fast.v'
        code = path.read_text(encoding='utf8')
        old = '&& bitmap_support1_q) && !s1_last_commit);'
        assert code.count(old) == 1
        code = code.replace(old, "&& bitmap_support1_q) && (accepted_count_q != weight_q - 1'b1));")
        path.write_text('// 迭代：AT10 最后一个支撑位置先确认位图，拒绝后重新取候选，解除随机流 ready 对位图读结果的同拍依赖。\n' + code, encoding='utf8')
    if args.refill:
        import refill
        refill.prepare(TRIAL)
    if args.compact_sponge:
        import compact_sponge
        compact_sponge.prepare(TRIAL)
    if args.gf_input or args.gf_linear:
        path = TRIAL / 'rtl/shared/codec/gf256/gf256_mul_rom_pair.v'
        code = path.read_text(encoding='utf8')
        before = code.index('\t\t\treg low_q;')
        end = code.index('\n\t\tend', before)
        code = code[:before] + '\t\t\tassign p[bit_id] = ^terms;' + code[end:]
        assert code.count('a[i] & ^(b & MASK)') == 1
        marker = 'output wire [7:0] p;'
        assert code.count(marker) == 1
        if args.gf_input:
            code = code.replace('a[i] & ^(b & MASK)', 'a_q[i] & ^(b_q & MASK)')
            code = code.replace(marker, marker + '''
    reg [7:0] a_q, b_q;
    always @(negedge clk) begin
        a_q <= a;
        b_q <= b;
    end''')
            note = '下降沿寄存域乘输入，留出前级 RS 操作数选择时间。'
        else:
            code = code.replace('assign terms[i] = a[i] & ^(b & MASK);',
                                'reg parity_q;\n                always @(negedge clk) parity_q <= ^(b & MASK);\n                assign terms[i] = a_q[i] & parity_q;')
            code = code.replace(marker, marker + '\n    reg [7:0] a_q;\n    always @(negedge clk) a_q <= a;')
            note = '将 B 的线性映射置于下降沿之前，乘积与归约留给后半拍。'
        path.write_text('// 迭代：AT10 ' + note + '\n' + code, encoding='utf8')
    if args.wide_fir:
        relative = Path('rtl/shared/multiplier/hqc_mul_fir_wide.v')
        shutil.copy2(ROOT/'experiments/fir_wide'/relative, TRIAL/relative)
        if args.clear_inactive_taps:
            path = TRIAL/relative
            code = path.read_text(encoding='utf8')
            for old, new in (
                ('enabled0,enabled1,enabled2,enabled3', 'enabled0,enabled1,enabled2'),
                (' enabled3<=enabled2;', ''),
                ('aligned<=coarse>>fine;', "aligned<=enabled2 ? coarse>>fine : {W{1'b0}};"),
                ("enabled3 ? aligned : {W{1'b0}}", 'aligned'),
                ('first[3] ? beat : dot^beat', "beat ^ (dot & {W{!first[3]}})"),
            ):
                assert code.count(old) == 1, old
                code = code.replace(old, new)
            path.write_text('// 迭代：AT10 在对齐寄存器中清零无效抽头，四项异或直接接收寄存结果。\n'+code, encoding='utf8')
        if args.three_taps:
            path = TRIAL/relative
            code = path.read_text(encoding='utf8')
            old = 'wire [2:0] slot=group_base[2:0]+lane;'
            lookup = 'coefficients[group_base[6:3]][(7-slot)*15+:15]'
            assert code.count(old) == code.count(lookup) == 1
            code = code.replace(old, 'wire [6:0] tap_index = group_base + lane;')
            code = code.replace(lookup, 'coefficients[tap_index[6:3]][(7-tap_index[2:0])*15+:15]')
            path.write_text('// 迭代：三个抽头按完整索引寻址，允许每组三个位置跨越八项存储字。\n' + code, encoding='utf8')
        for path in (TRIAL/'rtl/sources.f', TRIAL/'rtl/kem/hqc_kem_seq_fast.v'):
            code = path.read_text(encoding='utf8')
            assert code.count('hqc_sparse_mul_b128_l8') == 1
            code = code.replace('hqc_sparse_mul_b128_l8', 'hqc_mul_fir_wide')
            if path.suffix == '.v':
                code = '// 迭代：AT10 四抽头 FIR 替换八路乘法，沿用原共享向量库接口。\n' + code
                marker = '.start(mul_start_q),'
                assert code.count(marker) == 1
                code = code.replace(marker, marker + "\n\t\t.consumer_ready(!sampler_type || state_q == 7'd36),")
                if args.three_taps:
                    code = code.replace('hqc_mul_fir_wide #(', 'hqc_mul_fir_wide #(.TAPS(3),')
            path.write_text(code, encoding='utf8')
    if args.short_calendar:
        seq = TRIAL/'rtl/kem/hqc_kem_seq_fast.v'
        code = seq.read_text(encoding='utf8')
        enc_limit, dec_limit = (3540, 5490) if args.scan_dense else (4150, 6100)
        if args.scan_dense and args.local_replay:
            enc_limit, dec_limit = 3400, 5370
        kg_limit = 1400
        if args.three_taps:
            kg_limit, enc_limit, dec_limit = 1620, 3890, 6100
        for op, old, new, bench in [('KG',2000,kg_limit,'keygen'), ('ENC',5000,enc_limit,'encaps'), ('DEC',8000,dec_limit,'decaps')]:
            constant = f'{op}_RELEASE_CLOCKS = {old}'
            assert code.count(constant) == 1
            code = code.replace(constant, f'{op}_RELEASE_CLOCKS = {new}')
            path = TRIAL/'tb'/f'tb_hqc51_{bench}.sv'
            check = path.read_text(encoding='utf8')
            assert f'cycles!={old}' in check
            for previous, current in ((old, new), (old-1, new-1), (old-2, new-2)):
                check = check.replace(str(previous), str(current))
            path.write_text(check, encoding='utf8')
        taps = '三' if args.three_taps else '四'
        seq.write_text(f'// 迭代：AT10 {taps}抽头试验的外部发布周期为 {kg_limit}/{enc_limit}/{dec_limit}。\n' + code, encoding='utf8')
    if args.scan_dense:
        import scan_dense
        scan_dense.prepare(TRIAL, args.shared_bitmap, args.single_bitmap_port)
    if args.root_pipeline:
        import root_pipeline
        root_pipeline.prepare(TRIAL)
    if args.local_replay:
        relative = Path('rtl/shared/sampler/hqc_rand_replay_local.v')
        shutil.copy2(ROOT/'experiments/fir_wide'/relative, TRIAL/relative)
        listing = TRIAL/'rtl/sources.f'
        code = listing.read_text(encoding='utf8')
        assert code.count('hqc_rand_replay128.v') == 1
        listing.write_text(code.replace('hqc_rand_replay128.v', relative.name), encoding='utf8')
        seq = TRIAL/'rtl/kem/hqc_kem_seq_fast.v'
        code = seq.read_text(encoding='utf8')
        assert code.count('hqc_rand_replay128 #(') == 1
        code = code.replace('hqc_rand_replay128 #(', '''assign rng_mem_we = 0;
    assign rng_mem_re = 0;
    assign rng_mem_addr = 0;
    assign rng_mem_wdata = 0;
    hqc_rand_replay_local #(''')
        a = code.index(',\n\t\t.mem_issue_ready(rng_scalar_ready)')
        b = code.index('\n\t);', a)
        code = code[:a] + code[b:]
        seq.write_text('// 迭代：AT10 封装的随机流在本地保存并按需回放。\n'+code, encoding='utf8')
    if args.serial_result:
        folder = Path('rtl/shared/multiplier')
        store = folder/'hqc_fir_result_store.v'
        shutil.copy2(ROOT/'experiments/fir_wide'/store, TRIAL/store)
        if args.banked_result:
            shutil.copy2(ROOT/'experiments/fir_wide/banked'/store.name, TRIAL/store)
        path = TRIAL/folder/'hqc_mul_fir_wide.v'
        code = path.read_text(encoding='utf8')
        a = code.index('    wire [127:0] replay')
        b = code.index('    assign result_preview_valid', a)
        code = code[:a] + '''    wire [127:0] stored_word;
    hqc_fir_result_store result_store(
        .clk(clk), .rst_n(rst_n), .block_valid(token[3] && last[3]),
        .block_num(tag[3]), .block_data(accumulated), .external_write(product_we),
        .zero_write(streaming && count==0), .external_addr(product_waddr),
        .stream_addr(stream_word), .read_addr(product_re ? product_raddr : stream_word),
        .external_data(product_wdata), .read_data(stored_word)
    );
''' + code[b:]
        for subscript in ('stream_word','product_raddr'):
            word = f'replay[{subscript}%WORDS_PER_BLOCK]'
            assert code.count(word) == 1
            code = code.replace(word,'stored_word')
        assert code.count('group_base+TAPS>=count') == 2
        code = code.replace('group_base+TAPS>=count','(group_base+TAPS>=count && group_base+TAPS>=4*TAPS)')
        path.write_text('// 迭代：AT10 输出块按 128 位串行写回，每块至少分配四个计算发射槽。\n' + code, encoding='utf8')
        with (TRIAL/'rtl/sources.f').open('a', encoding='utf8') as listing:
            listing.write(store.as_posix()+'\n')
    flow = TRIAL / 'scripts/implement_ooc.tcl'
    with flow.open('a', encoding='utf8') as script:
        script.write('\nwrite_checkpoint -force routed.dcp\n')
        script.write('source {' + (ROOT/'experiments/vector_store/check_routed_clocks.tcl').as_posix() + '}\n')
elif args.action == 'simulate':
    subprocess.run([sys.executable, str(TRIAL/'scripts/simulate.py'), '--cases', str(args.cases), '--vectors', str(ROOT/'tb/vectors_v51')], cwd=TRIAL, check=True)
else:
    import os
    vivado = Path(os.environ['VIVADO_HOME'])/'bin/vivado.bat'
    subprocess.run([str(vivado), '-mode', 'batch', '-source', str(TRIAL/'scripts/implement_ooc.tcl')], cwd=TRIAL, check=True)
