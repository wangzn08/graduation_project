"""Use the same fixed-schedule reverse scan for r2, e and r1."""
from pathlib import Path
import shutil


def prepare(trial, shared_bitmap=False, single_port=False):
    relative = Path('rtl/shared/sampler/hqc_scan_dense.v')
    if not shared_bitmap:
        shutil.copy2(Path(__file__).resolve().parents[1]/'fir_wide'/relative, trial/relative)
        with (trial/'rtl/sources.f').open('a', encoding='utf8') as listing:
            listing.write(relative.as_posix()+'\n')
    seq = trial/'rtl/kem/hqc_kem_seq_fast.v'
    code = seq.read_text(encoding='utf8')
    for before, after in (
        ('wire public_r2_owner = rng_use_replay && rng_r2_phase;',
         '''wire dense_scan = rng_e_phase || rng_r1_phase;
    wire public_r2_owner = (rng_use_replay && rng_r2_phase) || dense_scan;'''),
        ('.RANGE_PIPELINE(0),', '.RANGE_PIPELINE(0),\n        .SUPPORT1_ONLY(1),'),
        ('.dense_data(dense_support_data)', '.dense_data(secret_dense_data)'),
        ('wire support1_flush_committed;', '''wire support1_flush_committed;
    wire [127:0] secret_dense_data, scan_dense_data;
    assign dense_support_data = sampler_type ? scan_dense_data : secret_dense_data;
    hqc_scan_dense u_scan_dense(
        .clk(clk), .rst_n(rst_n), .start(dense_scan && samp_start_q),
        .index_valid(dense_scan && r2_idx_valid), .index_data(r2_idx_data),
        .read_enable(dense_re || direct_r1_read),
        .read_addr(direct_r1_read ? direct_r1_addr : dense_issue_q),
        .read_data(scan_dense_data)
    );'''),
    ):
        assert code.count(before) == 1, before
        code = code.replace(before, after)
    if shared_bitmap:
        a = code.index('    wire [127:0] secret_dense_data')
        b = code.index('    );', a) + len('    );')
        code = code[:a] + code[b:]
        code = code.replace('.dense_data(secret_dense_data)', '.dense_data(dense_support_data)')
        code = code.replace('.SUPPORT1_ONLY(1),','.SUPPORT1_ONLY(1),\n        .SCAN_WRITES(1),')
        code = code.replace('.support1_flush_committed(support1_flush_committed),',
                            '''.support1_flush_committed(support1_flush_committed),
        .scan_start(dense_scan && samp_start_q),
        .scan_valid(dense_scan && r2_idx_valid), .scan_index(r2_idx_data),''')
        prepare_bitmap(trial, single_port)
    seq.write_text('// 迭代：AT10 的 r2、e 与 r1 共用定长扫描器，后两者在线写入稠密向量。\n'+code, encoding='utf8')


def prepare_bitmap(trial, single_port):
    path = trial/'rtl/shared/sampler/hqc_sampler_fast.v'
    code = path.read_text(encoding='utf8')
    # A scan index reads one half-row. The write on the following edge forwards
    # into a simultaneous read of the same row, including when first allocated.
    for before, after in (
        ('\tdense_valid,', '\tdense_valid,\n    scan_start, scan_valid, scan_index,'),
        ('\tinput wire clk;', '''    parameter SCAN_WRITES = 0;
    input wire scan_start, scan_valid;
    input wire [14:0] scan_index;
    wire scan_clear = SCAN_WRITES && scan_start;
    wire scan_write = SCAN_WRITES && scan_valid;
    input wire clk;'''),
        ('wire local_we =', '''wire scan_read = scan_write && scan_index >= 128 && scan_index[6] == HALF;
                reg scan_pending, scan_present;
                reg [7:0] scan_row;
                reg [5:0] scan_bit;
                wire [63:0] scan_word = (scan_present ? rdata_q : 64'd0) | (64'd1 << scan_bit);
                wire forward = scan_pending && scan_row == scan_index[14:7];
                always @(posedge clk) begin
                    scan_pending <= rst_n && scan_read;
                    if (scan_read) begin
                        scan_row <= scan_index[14:7];
                        scan_bit <= scan_index[5:0];
                        scan_present <= bitmap_valid_q[scan_index[14:6]] || forward;
                    end
                end
                wire local_we ='''),
        ('if (dense_re || (query && (bitmap_query_target[6] == HALF)))',
         '''if (scan_read)
                            rdata_q <= forward ? scan_word : words[scan_index[14:7]];
                        else if (dense_re || (query && (bitmap_query_target[6] == HALF)))'''),
        ('if (local_we)\n\t\t\t\t\t\twords', '''if (scan_pending)
                            words[scan_row] <= scan_word;
                        else if (local_we)
                            words'''),
        ("if (!rst_n || ((state_q == 4'd0) && start)) begin\n\t\t\t\t\tbitmap_valid_q",
         "if (!rst_n || scan_clear || ((state_q == 4'd0) && start)) begin\n                    bitmap_valid_q"),
        ('if (bitmap_accept && (bitmap_chosen < 128))',
         '''if (scan_write && scan_index < 128)
                        bitmap_low_q[scan_index[6:0]] <= 1'b1;
                    else if (bitmap_accept && (bitmap_chosen < 128))'''),
        ('if (bitmap_high_write)', '''if (scan_write && scan_index >= 128)
                        bitmap_valid_q[scan_index[14:6]] <= 1'b1;
                    else if (bitmap_high_write)'''),
    ):
        assert code.count(before) == 1, before
        code = code.replace(before, after)
    if single_port:
        first = code.index('if (scan_read)\n                            rdata_q')
        limit = code.index('if (dense_re)\n', first)
        code = code[:first]+'''if (scan_read || dense_re || (query && bitmap_query_target[6] == HALF))
                            rdata_q <= (scan_read && forward) ? scan_word : words[read_row];
                        '''+code[limit:]
        first = code.index('if (scan_pending)\n                            words[scan_row]')
        limit = code.index(' <= local_word;',first)+len(' <= local_word;')
        code = code[:first]+'''if (scan_pending || local_we)
                            words[write_row] <= scan_pending ? scan_word : local_word;'''+code[limit:]
        marker = 'wire forward ='
        code = code.replace(marker, '''wire [7:0] read_row = scan_read ? scan_index[14:7] :
                                      dense_re ? dense_addr : bitmap_query_target[LOGN-1:7];
                wire [7:0] write_row = scan_pending ? scan_row : bitmap_target_q[LOGN-1:7];
                '''+marker)
    path.write_text('// 迭代：AT10 三种稠密支撑复用已有位图，同半行连续写通过前递保持完整。\n'+code, encoding='utf8')
