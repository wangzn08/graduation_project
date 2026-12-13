// 迭代：种子复用消息吸收异或器，免去四个 64 位写入选择器。
// 迭代：完整 Keccak 状态的普通位直接使用器件触发器的同步清零与写使能。
// 迭代：20k LUT 公有向量和私有随机流分时占用同一个 Keccak 状态。
// 迭代：AT10 共用普通哈希和双流任务的轮结果写入口，按 lane 译码使能。
// 迭代：AT10 向共享置换控制传递 Y 输入等待信号。
// hqc_sponge_fast.v
// 作用：调度 Keccak 置换，完成消息吸收及 SHAKE/SHA3 输出。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 b10fdf6。

module hqc_sponge_fast (
	clk,
	join_start,
	secret_refill_request,
	secret_seed,
	public_seed,
	join_h_we,
	join_h_addr,
	join_h_data,
	rst_n,
	start,
	domain,
	msg_len_bytes,
	sq_len_bytes,
	sq_continuous,
	sq_stop,
	msg_data,
	msg_keep,
	msg_valid,
	msg_last,
	msg_ready,
	sq_data,
	sq_valid,
	sq_data_hi,
	sq_two,
	sq_ready,
	busy,
	done
);
	reg _sv2v_0;
	parameter [0:0] WIDE_SQUEEZE = 0;
	parameter [0:0] PAIR_ROUNDS = 0;
	input wire clk;
	input wire join_start;
	input wire secret_refill_request;
	input wire [255:0] secret_seed;
	input wire [255:0] public_seed;
	output wire join_h_we;
	output wire [7:0] join_h_addr;
	output wire [127:0] join_h_data;
	input wire rst_n;
	input wire start;
	input wire [2:0] domain;
	input wire [15:0] msg_len_bytes;
	input wire [15:0] sq_len_bytes;
	input wire sq_continuous;
	input wire sq_stop;
	input wire [63:0] msg_data;
	input wire [7:0] msg_keep;
	input wire msg_valid;
	input wire msg_last;
	output wire msg_ready;
	output wire [63:0] sq_data;
	output wire sq_valid;
	output wire [63:0] sq_data_hi;
	output wire sq_two;
	input wire sq_ready;
	output wire busy;
	output reg done;
	reg [3:0] sponge_state_q;
	reg [1:0] perm_target_q;
	(* use_dsp = "no" *) wire [63:0] state_lane_q [0:24];
	wire [1599:0] state_flat;
	wire [1599:0] round_state;
	wire [1599:0] first_round;
	reg [4:0] round_q;
	reg [4:0] rate_lanes_q;
	reg [7:0] suffix_q;
	reg [4:0] absorb_lane_q;
	reg [4:0] pad_lane_q;
	reg [2:0] pad_byte_q;
	reg [4:0] squeeze_lane_q;
	reg [7:0] block_bytes_q;
	reg [15:0] msg_remaining_q;
	reg [15:0] sq_remaining_q;
	reg sq_continuous_q;
	reg lane_we;
	reg [4:0] lane_waddr;
	reg [63:0] lane_xor_data;
	reg [63:0] msg_byte_mask;
	reg [3:0] accepted_bytes;
	reg [8:0] block_bytes_after;
	wire msg_fire = msg_valid && msg_ready;
	wire sq_fire = sq_valid && sq_ready;
	localparam [0:0] PACKED_UPDATE = 1;
	function automatic [4:0] rate_lanes;
		input reg [2:0] selected_domain;
		if ((selected_domain == 3'd0) || (selected_domain == 3'd2))
			rate_lanes = 5'd9;
		else
			rate_lanes = 5'd17;
	endfunction
	function automatic [7:0] fips_suffix;
		input reg [2:0] selected_domain;
		if (selected_domain == 3'd4)
			fips_suffix = 8'h1f;
		else
			fips_suffix = 8'h06;
	endfunction
	function automatic [3:0] transfer_bytes;
		input reg [15:0] remaining;
		if (remaining >= 8)
			transfer_bytes = 4'd8;
		else
			transfer_bytes = remaining[3:0];
	endfunction
	function automatic [63:0] byte_at;
		input reg [7:0] value;
		input reg [2:0] byte_pos;
		case (byte_pos)
			3'd0: byte_at = {56'd0, value};
			3'd1: byte_at = {48'd0, value, 8'd0};
			3'd2: byte_at = {40'd0, value, 16'd0};
			3'd3: byte_at = {32'd0, value, 24'd0};
			3'd4: byte_at = {24'd0, value, 32'd0};
			3'd5: byte_at = {16'd0, value, 40'd0};
			3'd6: byte_at = {8'd0, value, 48'd0};
			default: byte_at = {value, 56'd0};
		endcase
	endfunction
	reg join_live;
	wire js;
	wire jr;
	wire jl;
	wire jc;
	wire jvalid;
	wire [4:0] ji;
	wire [1:0] jlane;
	wire [63:0] jseed;
	wire [63:0] jword;
	wire [1599:0] parked;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			join_live <= 0;
		else if (join_start)
			join_live <= 1;
		else if (sq_stop)
			join_live <= 0;
	wire [4:0] public_read_lane;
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
    genvar _gv_lane_2;
	generate
		for (_gv_lane_2 = 0; _gv_lane_2 < 25; _gv_lane_2 = _gv_lane_2 + 1) begin : g_state_lanes
			localparam lane = _gv_lane_2;
			assign state_flat[64 * lane+:64] = state_lane_q[lane];
            wire restore_lane = join_live && jr;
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
            genvar z;
            for(z=0;z<64;z=z+1) begin : g_bit
                wire d=next_lane[z];
                if(JOIN_PADDING[z]) begin : g_pad
                    FDRE state_ff(.C(clk),.CE(advance_lane || clear_lane),.R(clear_lane && !join_live),
                                  .D((clear_lane && join_live) || d),.Q(state_lane_q[lane][z]));
                end else begin : g_regular
                    FDRE state_ff(.C(clk),.CE(advance_lane),.R(clear_lane),.D(d),.Q(state_lane_q[lane][z]));
                end
            end
		end
	endgenerate
	hqc_keccak_round #(.PACKED_UPDATE(PACKED_UPDATE)) u_round(
		.state_in(state_flat),
		.round_index((join_live ? ji : round_q)),
		.permute(join_live ? js : (sponge_state_q == 4'd5)),
		.state_out(first_round),
		.absorb_data(join_live ? jseed : lane_xor_data)
	);
	generate
		if (PAIR_ROUNDS) begin : g_pair_rounds
			wire [1599:0] second_round;
			hqc_keccak_round u_second_round(
				.state_in(first_round),
				.round_index({round_q[4:1], 1'b1}),
				.state_out(second_round),
				.permute(1'b1),
				.absorb_data(64'b0000000000000000000000000000000000000000000000000000000000000000)
			);
			assign round_state = (sponge_state_q == 4'd5 ? second_round : first_round);
		end
		else begin : g_single_round
			assign round_state = first_round;
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		accepted_bytes = transfer_bytes(msg_remaining_q);
		block_bytes_after = block_bytes_q + accepted_bytes;
		msg_byte_mask = 1'sb0;
		begin : sv2v_autoblock_1
			reg signed [31:0] byte_i;
			for (byte_i = 0; byte_i < 8; byte_i = byte_i + 1)
				if (msg_keep[byte_i])
					msg_byte_mask[8 * byte_i+:8] = 8'hff;
		end
		lane_we = 1'b0;
		lane_waddr = 1'sb0;
		lane_xor_data = 1'sb0;
		(* full_case, parallel_case *)
		case (sponge_state_q)
			4'd2:
				if (msg_fire) begin
					lane_we = 1'b1;
					lane_waddr = absorb_lane_q;
					lane_xor_data = msg_data & msg_byte_mask;
				end
			4'd3: begin
				lane_we = 1'b1;
				lane_waddr = pad_lane_q;
				lane_xor_data = byte_at(suffix_q, pad_byte_q);
				if (pad_lane_q == (rate_lanes_q - 1'b1))
					lane_xor_data = lane_xor_data ^ 64'h8000000000000000;
			end
			4'd4: begin
				lane_we = 1'b1;
				lane_waddr = rate_lanes_q - 1'b1;
				lane_xor_data = 64'h8000000000000000;
			end
			default:
				;
		endcase
	end
	assign msg_ready = (join_live && (msg_remaining_q != 0)) || ((sponge_state_q == 4'd2) && (msg_remaining_q != 0));
	assign sq_valid = ((join_live && jvalid) && !sq_stop) || (((sponge_state_q == 4'd6) && !sq_stop) && (sq_continuous_q || (sq_remaining_q != 0)));
	wire [4:0] squeeze_next_lane = squeeze_lane_q + 1'b1;
	assign sq_two = (((WIDE_SQUEEZE && sq_valid) && !sq_continuous_q) && (sq_remaining_q >= 16)) && (squeeze_next_lane < rate_lanes_q);
	generate
		if (WIDE_SQUEEZE) begin : g_squeeze_pairs
			wire [63:0] even_lanes [0:8];
			wire [63:0] odd_lanes [0:7];
			wire [3:0] pair_addr = squeeze_lane_q[4:1];
			genvar _gv_i_1;
			for (_gv_i_1 = 0; _gv_i_1 < 9; _gv_i_1 = _gv_i_1 + 1) begin : g_even
				localparam i = _gv_i_1;
				assign even_lanes[i] = state_lane_q[2 * i];
				if (i < 8) begin : genblk1
					assign odd_lanes[i] = state_lane_q[(2 * i) + 1];
				end
			end
			assign sq_data_hi = odd_lanes[pair_addr[2:0]];
			assign sq_data = (squeeze_lane_q[0] ? sq_data_hi : even_lanes[pair_addr]);
			always @(posedge clk)
				if (rst_n && sq_two)
					;
		end
		else begin : g_squeeze_single
			assign sq_data = jword;
			assign sq_data_hi = 1'sb0;
		end
	endgenerate
	wire [15:0] squeeze_bytes = (sq_two ? 16'd16 : 16'd8);
	assign busy = join_live || (sponge_state_q != 4'd0);
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			sponge_state_q <= 4'd0;
			perm_target_q <= 2'd0;
			round_q <= 1'sb0;
			rate_lanes_q <= 5'd17;
			suffix_q <= 8'h06;
			absorb_lane_q <= 1'sb0;
			pad_lane_q <= 1'sb0;
			pad_byte_q <= 1'sb0;
			squeeze_lane_q <= 1'sb0;
			block_bytes_q <= 1'sb0;
			msg_remaining_q <= 1'sb0;
			sq_remaining_q <= 1'sb0;
			sq_continuous_q <= 1'b0;
			done <= 1'b0;
		end
		else begin
			done <= 1'b0;
			if (join_start || join_live) begin
				sponge_state_q <= 4'd0;
				done <= join_live && sq_stop;
				if (join_start)
					sq_continuous_q <= sq_continuous;
				else if (sq_stop)
					sq_continuous_q <= 0;
				if (join_start)
					msg_remaining_q <= msg_len_bytes;
				else if (msg_fire)
					msg_remaining_q <= msg_remaining_q - 8;
			end
			else if ((sq_stop && sq_continuous_q) && ((sponge_state_q == 4'd6) || ((sponge_state_q == 4'd5) && (perm_target_q == 2'd2)))) begin
				sq_continuous_q <= 1'b0;
				sponge_state_q <= 4'd0;
				done <= 1'b1;
			end
			else
				(* full_case, parallel_case *)
				case (sponge_state_q)
					4'd0:
						if (start) begin
							rate_lanes_q <= rate_lanes(domain);
							suffix_q <= fips_suffix(domain);
							absorb_lane_q <= 1'sb0;
							block_bytes_q <= 1'sb0;
							msg_remaining_q <= msg_len_bytes;
							sq_remaining_q <= sq_len_bytes;
							sq_continuous_q <= sq_continuous;
							sponge_state_q <= 4'd1;
						end
					4'd1: begin
						pad_lane_q <= 1'sb0;
						pad_byte_q <= 1'sb0;
						if (msg_remaining_q == 0)
							sponge_state_q <= 4'd3;
						else
							sponge_state_q <= 4'd2;
					end
					4'd2:
						if (msg_fire) begin
							if ((msg_remaining_q <= 8) != msg_last)
								sponge_state_q <= 4'd0;
							else if (msg_remaining_q <= 8) begin
								msg_remaining_q <= 1'sb0;
								if (block_bytes_after == ({4'd0, rate_lanes_q} << 3)) begin
									absorb_lane_q <= 1'sb0;
									block_bytes_q <= 1'sb0;
									pad_lane_q <= 1'sb0;
									pad_byte_q <= 1'sb0;
									round_q <= 1'sb0;
									perm_target_q <= 2'd1;
									sponge_state_q <= 4'd5;
								end
								else begin
									pad_lane_q <= block_bytes_after[8:3];
									pad_byte_q <= block_bytes_after[2:0];
									sponge_state_q <= 4'd3;
								end
							end
							else begin
								msg_remaining_q <= msg_remaining_q - 8;
								if (block_bytes_after == ({4'd0, rate_lanes_q} << 3)) begin
									absorb_lane_q <= 1'sb0;
									block_bytes_q <= 1'sb0;
									round_q <= 1'sb0;
									perm_target_q <= 2'd0;
									sponge_state_q <= 4'd5;
								end
								else begin
									absorb_lane_q <= absorb_lane_q + 1'b1;
									block_bytes_q <= block_bytes_after[7:0];
								end
							end
						end
					4'd3:
						if (pad_lane_q == (rate_lanes_q - 1'b1)) begin
							round_q <= 1'sb0;
							perm_target_q <= 2'd2;
							sponge_state_q <= 4'd5;
						end
						else
							sponge_state_q <= 4'd4;
					4'd4: begin
						round_q <= 1'sb0;
						perm_target_q <= 2'd2;
						sponge_state_q <= 4'd5;
					end
					4'd5:
						if (round_q == (PAIR_ROUNDS ? 5'd22 : 5'd23)) begin
							round_q <= 1'sb0;
							(* full_case, parallel_case *)
							case (perm_target_q)
								2'd0: sponge_state_q <= 4'd2;
								2'd1: sponge_state_q <= 4'd3;
								default: begin
									squeeze_lane_q <= 1'sb0;
									if (!sq_continuous_q && (sq_remaining_q == 0)) begin
										sponge_state_q <= 4'd0;
										done <= 1'b1;
									end
									else
										sponge_state_q <= 4'd6;
								end
							endcase
						end
						else
							round_q <= round_q + (PAIR_ROUNDS ? 5'd2 : 5'd1);
					4'd6:
						if (sq_fire) begin
							if (!sq_continuous_q && (sq_remaining_q <= squeeze_bytes)) begin
								sq_remaining_q <= 1'sb0;
								sponge_state_q <= 4'd0;
								done <= 1'b1;
							end
							else begin
								if (!sq_continuous_q)
									sq_remaining_q <= sq_remaining_q - squeeze_bytes;
								if ((sq_two ? squeeze_next_lane : squeeze_lane_q) == (rate_lanes_q - 1'b1)) begin
									squeeze_lane_q <= 1'sb0;
									round_q <= 1'sb0;
									perm_target_q <= 2'd2;
									sponge_state_q <= 4'd5;
								end
								else
									squeeze_lane_q <= squeeze_next_lane + {4'b0000, sq_two};
							end
						end
					default: sponge_state_q <= 4'd0;
				endcase
		end
	always @(posedge clk) begin
		if (rst_n && msg_fire) begin
			if ((msg_remaining_q <= 8) != msg_last)
				$error("Sponge msg_last disagrees with msg_len_bytes");
			if (msg_keep != (msg_remaining_q >= 8 ? 8'hff : (9'h001 << msg_remaining_q[3:0]) - 1'b1))
				$error("Sponge msg_keep disagrees with msg_len_bytes");
		end
		if (rst_n && sq_stop)
			;
	end
	initial _sv2v_0 = 0;
endmodule
