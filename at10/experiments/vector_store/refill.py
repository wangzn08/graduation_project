"""Interleave secret XOF refills at public permutation boundaries using the parked state."""
from pathlib import Path

def edit(path: Path, note: str, changes):
    code = path.read_text(encoding='utf8')
    for old, new in changes:
        if code.count(old) != 1:
            raise ValueError(f'{path.name}: unmatched source: {old}')
        code = code.replace(old, new)
    path.write_text('// 迭代：AT10 ' + note + '\n' + code, encoding='utf8')

def prepare(trial):
    rtl = trial / 'rtl'
    edit(rtl/'kem/hqc_kem_seq_fast.v', '仅在 Y 无可用输入并请求取字时请求补充秘密流。', [
        ('hqc_sponge_fast u_sponge(', 'wire secret_refill_request;\n\thqc_sponge_fast u_sponge(\n\t\t.secret_refill_request(secret_refill_request),'),
        ('wire [63:0] s1_raw_word;', "wire [63:0] s1_raw_word;\n\tassign secret_refill_request = (state_q == 7'd2) && !s1_raw_valid && samp_rand_ready;"),
    ])
    edit(rtl/'shared/hash/hqc_sponge_fast.v', '向共享置换控制传递 Y 输入等待信号。', [
        ('\tjoin_start,', '\tjoin_start,\n\tsecret_refill_request,'),
        ('input wire join_start;', 'input wire join_start;\n\tinput wire secret_refill_request;'),
        ('\t\t.start(join_start),', '\t\t.start(join_start),\n\t\t.secret_refill_request(secret_refill_request),'),
    ])
    edit(rtl/'shared/hash/hqc51_join_core.v', '在公开流块边界交换暂存状态，按需生成一个秘密流块再恢复公开流。', [
        ('\tsecret_seed,', '\tsecret_seed,\n\tsecret_refill_request,'),
        ('input wire [255:0] secret_seed;', 'input wire [255:0] secret_seed;\n\tinput wire secret_refill_request;'),
        ('wire step =', "localparam [3:0] SWAP_TO_SECRET = 9, REFILL_SECRET = 10, SWAP_TO_PUBLIC = 11;\n\twire swap_streams = phase == SWAP_TO_SECRET || phase == SWAP_TO_PUBLIC;\n\twire step = (phase == REFILL_SECRET) ||"),
        ("assign join_restore = phase == 4'd6;", "assign join_restore = (phase == 4'd6) || swap_streams;"),
        ("if (phase == 4'd3)\n\t\t\tparked", "if (phase == 4'd3 || swap_streams)\n\t\t\tparked"),
        ("block_q <= block_q + 1'b1;", "if (phase != REFILL_SECRET)\n\t\t\t\t\tblock_q <= block_q + 1'b1;"),
        ("if (phase == 4'd8)\n", "if (phase == 4'd5 && block_q != 16 && secret_refill_request && !valid && !full[wr_slot])\n\t\t\t\t\tphase <= SWAP_TO_SECRET;\n\t\t\t\tif (phase == REFILL_SECRET)\n\t\t\t\t\tphase <= SWAP_TO_PUBLIC;\n\t\t\t\tif (phase == 4'd8)\n"),
        ("if (phase == 4'd6)\n", "if (phase == SWAP_TO_SECRET)\n\t\t\t\tphase <= REFILL_SECRET;\n\t\t\tif (phase == SWAP_TO_PUBLIC)\n\t\t\t\tphase <= 4'd5;\n\t\t\tif (phase == 4'd6)\n"),
    ])
