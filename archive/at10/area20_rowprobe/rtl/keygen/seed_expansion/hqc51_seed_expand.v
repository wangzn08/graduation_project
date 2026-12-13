// 迭代：20k LUT 实验按 64 位字显式译码种子与摘要写使能。
// hqc51_seed_expand.v
// 作用：调用共享 sponge 从 KEM 种子派生 PKE 种子、公私钥种子和拒绝用秘密值。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 e3a6c90。

module hqc51_seed_expand (
	clk,
	rst_n,
	start,
	seed_kem,
	busy,
	done,
	seed_pke,
	seed_dk,
	seed_ek,
	sigma,
	sp_start,
	sp_domain,
	sp_msg_len,
	sp_sq_len,
	sp_msg_data,
	sp_msg_keep,
	sp_msg_valid,
	sp_msg_last,
	sp_msg_ready,
	sp_sq_data,
	sp_sq_valid,
	sp_sq_ready
);
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [255:0] seed_kem;
	output wire busy;
	output reg done;
	output reg [255:0] seed_pke;
	output reg [255:0] seed_dk;
	output reg [255:0] seed_ek;
	output reg [127:0] sigma;
	output wire sp_start;
	output wire [2:0] sp_domain;
	output wire [15:0] sp_msg_len;
	output wire [15:0] sp_sq_len;
	output wire [63:0] sp_msg_data;
	output wire [7:0] sp_msg_keep;
	output wire sp_msg_valid;
	output wire sp_msg_last;
	input wire sp_msg_ready;
	input wire [63:0] sp_sq_data;
	input wire sp_sq_valid;
	output wire sp_sq_ready;
	localparam [7:0] KEM_SEP = 8'h10;
	localparam [7:0] HASH_I_SEP = 8'h02;
	reg [1:0] state_q;
	reg hash_i_q;
	reg [2:0] lane_q;
	reg [255:0] seed_kem_q;
	wire [255:0] message_seed = (hash_i_q ? seed_pke : seed_kem_q);
	assign busy = state_q != 2'd0;
	assign sp_start = state_q == 2'd1;
	assign sp_domain = (hash_i_q ? 3'd0 : 3'd4);
	assign sp_msg_len = 16'd33;
	assign sp_sq_len = (hash_i_q ? 16'd64 : 16'd48);
	assign sp_msg_valid = state_q == 2'd2;
	assign sp_msg_last = sp_msg_valid && (lane_q == 4);
	assign sp_msg_keep = (sp_msg_last ? 8'h01 : 8'hff);
	assign sp_msg_data = (sp_msg_last ? {56'b00000000000000000000000000000000000000000000000000000000, (hash_i_q ? HASH_I_SEP : KEM_SEP)} : message_seed[64 * lane_q[1:0]+:64]);
	assign sp_sq_ready = state_q == 2'd3;
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state_q <= 2'd0;
			lane_q <= 1'sb0;
			hash_i_q <= 1'b0;
			done <= 1'b0;
			seed_kem_q <= 1'sb0;
			seed_pke <= 1'sb0;
			sigma <= 1'sb0;
			seed_dk <= 1'sb0;
			seed_ek <= 1'sb0;
		end
		else begin
			done <= 1'b0;
			case (state_q)
				2'd0:
					if (start) begin
						seed_kem_q <= seed_kem;
						hash_i_q <= 1'b0;
						state_q <= 2'd1;
					end
				2'd1: begin
					lane_q <= 1'sb0;
					state_q <= 2'd2;
				end
				2'd2:
					if (sp_msg_ready) begin
						if (sp_msg_last) begin
							lane_q <= 1'sb0;
							state_q <= 2'd3;
						end
						else
							lane_q <= lane_q + 1'b1;
					end
				2'd3:
					if (sp_sq_valid) begin
						lane_q <= lane_q + 1'b1;
						if (!hash_i_q) begin
							if (lane_q < 4)
								case (lane_q[1:0])
								    0: seed_pke[0+:64] <= sp_sq_data;
								    1: seed_pke[64+:64] <= sp_sq_data;
								    2: seed_pke[128+:64] <= sp_sq_data;
								    3: seed_pke[192+:64] <= sp_sq_data;
								    default: ;
								endcase
							else
								case (lane_q[0])
								    0: sigma[0+:64] <= sp_sq_data;
								    1: sigma[64+:64] <= sp_sq_data;
								    default: ;
								endcase
							if (lane_q == 5) begin
								hash_i_q <= 1'b1;
								state_q <= 2'd1;
							end
						end
						else begin
							if (lane_q < 4)
								case (lane_q[1:0])
								    0: seed_dk[0+:64] <= sp_sq_data;
								    1: seed_dk[64+:64] <= sp_sq_data;
								    2: seed_dk[128+:64] <= sp_sq_data;
								    3: seed_dk[192+:64] <= sp_sq_data;
								    default: ;
								endcase
							else
								case (lane_q[1:0])
								    0: seed_ek[0+:64] <= sp_sq_data;
								    1: seed_ek[64+:64] <= sp_sq_data;
								    2: seed_ek[128+:64] <= sp_sq_data;
								    3: seed_ek[192+:64] <= sp_sq_data;
								    default: ;
								endcase
							if (lane_q == 7) begin
								state_q <= 2'd0;
								done <= 1'b1;
							end
						end
					end
				default: state_q <= 2'd0;
			endcase
		end
endmodule
