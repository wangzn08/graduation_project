"""Generate the area trial without changing Keccak rounds or controller cycles."""


def prepare(design):
    folder = design/'rtl/shared/hash'
    path = folder/'hqc51_join_core.v'
    code = path.read_text(encoding='utf8')
    old = """		else if (writing)
			rate_q <= rate_q >> 128;
	end
	assign beat = rate_q[127:0];"""
    assert code.count(old) == 1
    code = code.replace(old, """	end
    wire [1151:0] rate_padded = {64'b0, rate_q};
    assign beat = rate_padded[beat_q*128+:128];""")
    path.write_text('// 迭代：AT10 固定保存末轮的 1088 位输出，按拍号选字，取消整块移位。\n'+code, encoding='utf8')

    path = folder/'hqc_sponge_fast.v'
    code = path.read_text(encoding='utf8')
    at = code.index('assign state_flat[64 * lane+:64]')
    begin = code.index('\t\t\talways @(posedge clk)', at)
    end = code.index('\n\t\tend\n\tendgenerate', begin)
    code = code[:begin] + """            wire restore_lane = join_live && jr;
            wire seed_lane = join_live && jl && lane < 4 && jlane == lane;
            wire clear_lane = join_live ? (jc && !restore_lane && !seed_lane)
                                       : sponge_state_q == 4'd1;
            wire absorb_lane = lane < 17 && lane_we && lane_waddr == lane;
            wire advance_lane = join_live ? (jr || seed_lane || js)
                                    : (sponge_state_q == 4'd5 || absorb_lane);
            wire [63:0] round_lane = (PAIR_ROUNDS && !join_live)
                                 ? round_state[64*lane+:64] : first_round[64*lane+:64];
            wire [63:0] next_lane = !PACKED_UPDATE && !join_live && sponge_state_q != 4'd5
                                 ? state_lane_q[lane] ^ lane_xor_data : round_lane;
            localparam [63:0] JOIN_PADDING = lane == 4 ? 64'h1f :
                                    lane == 16 ? 64'h8000000000000000 : 64'd0;
            always @(posedge clk) begin
                if (clear_lane)
                    state_lane_q[lane] <= join_live ? JOIN_PADDING : 64'd0;
                else if (advance_lane)
                    state_lane_q[lane] <= restore_lane ? parked[64*lane+:64]
                                               : seed_lane ? jseed : next_lane;
            end""" + code[end:]
    path.write_text('// 迭代：AT10 共用普通哈希和双流任务的轮结果写入口，按 lane 译码使能。\n'+code, encoding='utf8')
