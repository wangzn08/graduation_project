// 迭代：AT10 固定保存末轮的 1088 位输出，按拍号选字，取消整块移位。
// 迭代：AT10 在公开流块边界交换暂存状态，按需生成一个秘密流块再恢复公开流。
// hqc51_join_core.v
// 作用：管理共享 Keccak 状态的暂存与恢复，协调公开扩展与秘密随机流。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 b10fdf6。

module hqc51_join_core (
	clk,
	rst_n,
	start,
	active_state,
	round_result,
	join_round,
	join_step,
	join_restore,
	join_load,
	join_clear,
	join_lane,
	join_seed,
	parked,
	secret_seed,
	secret_refill_request,
	public_seed,
	take,
	valid,
	secret_word,
	h_we,
	h_done,
	h_addr,
	h_data
);
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [1599:0] active_state;
	input wire [1599:0] round_result;
	output wire [4:0] join_round;
	output wire join_step;
	output wire join_restore;
	output wire join_load;
	output wire join_clear;
	output wire [1:0] join_lane;
	output wire [63:0] join_seed;
	output reg [1599:0] parked;
	input wire [255:0] secret_seed;
	input wire secret_refill_request;
	input wire [255:0] public_seed;
	input wire take;
	output wire valid;
	output wire [63:0] secret_word;
	output reg h_we;
	output reg h_done;
	output reg [7:0] h_addr;
	output reg [127:0] h_data;
	reg [3:0] phase;
	reg [1:0] lane;
	reg [4:0] round_q;
	reg [4:0] block_q;
	reg [4:0] dblock;
	reg [4:0] rd_lane;
	reg [3:0] beat_q;
	reg writing;
	reg pub;
	reg wr_slot;
	reg rd_slot;
	reg [1:0] full;
	reg [63:0] lo [0:31];
	reg [63:0] hi [0:31];
	reg [63:0] carry;
	wire [127:0] beat;
	localparam [3:0] SWAP_TO_SECRET = 9, REFILL_SECRET = 10, SWAP_TO_PUBLIC = 11;
	wire swap_streams = phase == SWAP_TO_SECRET || phase == SWAP_TO_PUBLIC;
	wire step = (phase == REFILL_SECRET) || ((phase == 4'd2) || (phase == 4'd5)) || (phase == 4'd8);
	wire cap = step && (round_q == 23);
	wire [4:0] wa = {wr_slot, beat_q};
	wire [4:0] ra = {rd_slot, rd_lane[4:1]};
	assign valid = full[rd_slot];
	assign secret_word = (rd_lane[0] ? hi[ra] : lo[ra]);
	assign join_step = step;
	assign join_round = round_q;
	assign join_restore = (phase == 4'd6) || swap_streams;
	assign join_load = (phase == 4'd1) || (phase == 4'd4);
	assign join_clear = join_load && (lane == 0);
	assign join_lane = lane;
	assign join_seed = (phase == 4'd1 ? secret_seed[lane * 64+:64] : public_seed[lane * 64+:64]);
	reg [1087:0] rate_q;
	always @(posedge clk) begin
		if (phase == 4'd3 || swap_streams)
			parked <= active_state;
		if (cap)
			rate_q <= round_result[1087:0];
	end
    wire [1151:0] rate_padded = {64'b0, rate_q};
    assign beat = rate_padded[beat_q*128+:128];
	always @(posedge clk)
		if (writing && !pub) begin
			lo[wa] <= beat[63:0];
			hi[wa] <= beat[127:64];
		end
	always @(posedge clk)
		if (!rst_n || start) begin
			phase <= (start && rst_n ? 4'd1 : 4'd0);
			lane <= 0;
			round_q <= 0;
			block_q <= 0;
			writing <= 0;
			pub <= 0;
			wr_slot <= 0;
			rd_slot <= 0;
			rd_lane <= 0;
			full <= 0;
			h_we <= 0;
			h_done <= 0;
			h_addr <= 1'sb1;
			beat_q <= 0;
			dblock <= 0;
			carry <= 0;
		end
		else begin
			h_we <= 0;
			if (valid && take) begin
				if (rd_lane == 16) begin
					full[rd_slot] <= 0;
					rd_slot <= !rd_slot;
					rd_lane <= 0;
				end
				else
					rd_lane <= rd_lane + 1'b1;
			end
			if (writing) begin
				beat_q <= beat_q + 1'b1;
				if (pub) begin
					if (((dblock == 16) || (beat_q != 8)) || dblock[0]) begin
						h_we <= 1;
						h_addr <= h_addr + 1'b1;
						h_data <= ((dblock == 16) && (beat_q == 2) ? {123'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, beat[4:0]} : (dblock[0] ? {beat[63:0], carry} : beat));
					end
					carry <= (beat_q == 8 ? beat[63:0] : beat[127:64]);
				end
				if ((beat_q == 8) || ((pub && (dblock == 16)) && (beat_q == 2))) begin
					writing <= 0;
					if (!pub) begin
						full[wr_slot] <= 1;
						wr_slot <= !wr_slot;
					end
					else if (dblock == 16)
						h_done <= 1;
				end
			end
			if ((phase == 4'd1) || (phase == 4'd4)) begin
				lane <= lane + 1'b1;
				if (lane == 3)
					phase <= (phase == 4'd1 ? 4'd2 : 4'd5);
			end
			if (step)
				round_q <= (cap ? 0 : round_q + 1'b1);
			if (cap) begin
				writing <= 1;
				pub <= phase == 4'd5;
				beat_q <= 0;
				dblock <= block_q;
				if (phase != REFILL_SECRET)
					block_q <= block_q + 1'b1;
				if ((phase == 4'd2) && (block_q == 1)) begin
					phase <= 4'd3;
					block_q <= 0;
				end
				if ((phase == 4'd5) && (block_q == 16))
					phase <= 4'd6;
				if (phase == 4'd5 && block_q != 16 && secret_refill_request && !valid && !full[wr_slot])
					phase <= SWAP_TO_SECRET;
				if (phase == REFILL_SECRET)
					phase <= SWAP_TO_PUBLIC;
				if (phase == 4'd8)
					phase <= 4'd7;
			end
			if (phase == 4'd3)
				phase <= 4'd4;
			if (phase == SWAP_TO_SECRET)
				phase <= REFILL_SECRET;
			if (phase == SWAP_TO_PUBLIC)
				phase <= 4'd5;
			if (phase == 4'd6)
				phase <= 4'd7;
			if (((phase == 4'd7) && !writing) && !full[wr_slot])
				phase <= 4'd8;
		end
endmodule
