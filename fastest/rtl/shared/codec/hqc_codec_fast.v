// hqc_codec_fast.v
// 作用：通过统一的流接口调度 RS 与 RM 编码、译码。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 8f393f9。

module hqc_codec_fast (
	clk,
	rst_n,
	start,
	decode,
	in_word,
	in_keep,
	in_valid,
	in_last,
	in_ready,
	out_word,
	out_keep,
	out_valid,
	out_last,
	out_ready,
	uncorrectable,
	busy,
	done
);
	reg _sv2v_0;
	parameter signed [31:0] RM_PEAK_LANES = 16;
	parameter [0:0] RM_FOLD_FHT = 1;
	parameter [0:0] RM_STREAM_PEAK = 0;
	parameter [0:0] FUSED_DECODE = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire decode;
	input wire [127:0] in_word;
	input wire [15:0] in_keep;
	input wire in_valid;
	input wire in_last;
	output reg in_ready;
	output reg [127:0] out_word;
	output reg [15:0] out_keep;
	output reg out_valid;
	output reg out_last;
	input wire out_ready;
	output wire uncorrectable;
	output wire busy;
	output wire done;
	reg [4:0] state_q;
	reg [4:0] state_d;
	reg [1:0] rs_word_q;
	reg [1:0] rm_word_q;
	reg [5:0] symbol_q;
	reg [127:0] rs_buffer_q [0:2];
	reg [127:0] rm_input_q [0:2];
	reg uncorrectable_q;
	reg rs_start;
	reg rs_decode;
	reg [127:0] rs_in_word;
	reg [15:0] rs_in_keep;
	reg rs_in_valid;
	reg rs_in_last;
	wire rs_in_ready;
	wire [127:0] rs_out_word;
	wire [15:0] rs_out_keep;
	wire rs_out_valid;
	wire rs_out_last;
	reg rs_out_ready;
	wire rs_uncorrectable;
	wire rs_busy;
	wire rs_done;
	reg rm_start;
	reg rm_decode;
	reg [7:0] rm_symbol_in;
	reg [383:0] rm_word_in;
	wire [383:0] rm_word_out;
	wire [7:0] rm_symbol_out;
	wire rm_busy;
	wire rm_done;
	hqc_rs_bram #(.SYMBOL_STREAM(FUSED_DECODE)) u_rs(
		.clk(clk),
		.rst_n(rst_n),
		.start(rs_start),
		.decode(rs_decode),
		.in_word(rs_in_word),
		.in_keep(rs_in_keep),
		.in_valid(rs_in_valid),
		.in_last(rs_in_last),
		.in_ready(rs_in_ready),
		.out_word(rs_out_word),
		.out_keep(rs_out_keep),
		.out_valid(rs_out_valid),
		.out_last(rs_out_last),
		.out_ready(rs_out_ready),
		.uncorrectable(rs_uncorrectable),
		.busy(rs_busy),
		.done(rs_done)
	);
	hqc_rm_fast #(
		.PEAK_LANES(RM_PEAK_LANES),
		.FOLD_FHT(RM_FOLD_FHT),
		.STREAM_PEAK(RM_STREAM_PEAK)
	) u_rm(
		.clk(clk),
		.rst_n(rst_n),
		.start(rm_start),
		.decode(rm_decode),
		.symbol_in(rm_symbol_in),
		.rm_word_in(rm_word_in),
		.rm_word_out(rm_word_out),
		.symbol_out(rm_symbol_out),
		.busy(rm_busy),
		.done(rm_done)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		rs_start = 1'b0;
		rs_decode = 1'b0;
		rs_in_word = 128'd0;
		rs_in_keep = 16'd0;
		rs_in_valid = 1'b0;
		rs_in_last = 1'b0;
		rs_out_ready = 1'b0;
		rm_start = 1'b0;
		rm_decode = 1'b0;
		rm_symbol_in = 8'd0;
		rm_word_in[256+:128] = rm_input_q[0];
		rm_word_in[128+:128] = rm_input_q[1];
		rm_word_in[0+:128] = (FUSED_DECODE ? rm_input_q[2] : in_word);
		in_ready = 1'b0;
		out_word = 128'd0;
		out_keep = 16'd0;
		out_valid = 1'b0;
		out_last = 1'b0;
		(* full_case, parallel_case *)
		case (state_q)
			5'd1: rs_start = 1'b1;
			5'd2: begin
				in_ready = rs_in_ready;
				rs_in_word = in_word;
				rs_in_keep = in_keep;
				rs_in_valid = in_valid;
				rs_in_last = in_last;
			end
			5'd3: rs_out_ready = 1'b1;
			5'd4: begin
				rm_start = 1'b1;
				(* full_case, parallel_case *)
				case (symbol_q[5:4])
					2'd0: rm_symbol_in = rs_buffer_q[0][8 * symbol_q[3:0]+:8];
					2'd1: rm_symbol_in = rs_buffer_q[1][8 * symbol_q[3:0]+:8];
					default: rm_symbol_in = rs_buffer_q[2][8 * symbol_q[3:0]+:8];
				endcase
			end
			5'd6, 5'd7, 5'd8: begin
				out_valid = 1'b1;
				out_keep = 16'hffff;
				(* full_case, parallel_case *)
				case (state_q)
					5'd6: out_word = rm_word_out[256+:128];
					5'd7: out_word = rm_word_out[128+:128];
					default: out_word = rm_word_out[0+:128];
				endcase
			end
			5'd9: begin
				out_word = 128'd0;
				out_keep = 16'h0001;
				out_valid = 1'b1;
				out_last = 1'b1;
			end
			5'd10: begin
				in_ready = !FUSED_DECODE || (rm_word_q < 3);
				rm_start = (!FUSED_DECODE && in_valid) && (rm_word_q == 2);
				rm_decode = 1'b1;
			end
			5'd16: begin
				rm_start = 1'b1;
				rm_decode = 1'b1;
			end
			5'd11:
				if (FUSED_DECODE) begin
					in_ready = (symbol_q < 45) && (rm_word_q < 3);
					rs_decode = 1'b1;
					rs_in_word[7:0] = rm_symbol_out;
					rs_in_keep = 16'h0001;
					rs_in_valid = rm_done;
					rs_in_last = symbol_q == 45;
				end
			5'd12: begin
				rs_start = 1'b1;
				rs_decode = 1'b1;
			end
			5'd13: begin
				rs_decode = 1'b1;
				rs_in_word = rs_buffer_q[rs_word_q];
				rs_in_keep = (rs_word_q == 2 ? 16'h3fff : 16'hffff);
				rs_in_valid = 1'b1;
				rs_in_last = rs_word_q == 2;
			end
			5'd14: begin
				rs_decode = 1'b1;
				rs_out_ready = out_ready;
				out_word = rs_out_word;
				out_keep = rs_out_keep;
				out_valid = rs_out_valid;
				out_last = rs_out_last;
			end
			default:
				;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		state_d = state_q;
		(* full_case, parallel_case *)
		case (state_q)
			5'd0:
				if (start)
					state_d = (decode ? (FUSED_DECODE ? 5'd12 : 5'd10) : 5'd1);
			5'd1: state_d = 5'd2;
			5'd2:
				if ((in_valid && in_ready) && in_last)
					state_d = 5'd3;
			5'd3:
				if ((rs_out_valid && rs_out_ready) && rs_out_last)
					state_d = 5'd4;
			5'd4: state_d = 5'd5;
			5'd5:
				if (rm_done)
					state_d = 5'd6;
			5'd6:
				if (out_valid && out_ready)
					state_d = 5'd7;
			5'd7:
				if (out_valid && out_ready)
					state_d = 5'd8;
			5'd8:
				if (out_valid && out_ready)
					state_d = (symbol_q == 45 ? 5'd9 : 5'd4);
			5'd9:
				if (out_valid && out_ready)
					state_d = 5'd15;
			5'd10:
				if (FUSED_DECODE && (rm_word_q == 3))
					state_d = 5'd16;
				else if ((in_valid && in_ready) && (rm_word_q == 2))
					state_d = (FUSED_DECODE ? 5'd16 : 5'd11);
			5'd16: state_d = 5'd11;
			5'd11:
				if (rm_done)
					state_d = (FUSED_DECODE ? (symbol_q == 45 ? 5'd14 : (rm_word_q == 3 ? 5'd16 : 5'd10)) : (symbol_q == 45 ? 5'd12 : 5'd10));
			5'd12: state_d = (FUSED_DECODE ? 5'd10 : 5'd13);
			5'd13:
				if ((rs_in_valid && rs_in_ready) && rs_in_last)
					state_d = 5'd14;
			5'd14:
				if ((out_valid && out_ready) && out_last)
					state_d = 5'd15;
			5'd15: state_d = 5'd0;
			default: state_d = 5'd0;
		endcase
	end
	assign busy = state_q != 5'd0;
	assign done = state_q == 5'd15;
	assign uncorrectable = ((state_q == 5'd14) || (state_q == 5'd15) ? uncorrectable_q | rs_uncorrectable : 1'b0);
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			state_q <= 5'd0;
		else
			state_q <= state_d;
	always @(posedge clk) begin
		if ((state_q == 5'd0) && start) begin
			rs_word_q <= 1'sb0;
			rm_word_q <= 1'sb0;
			symbol_q <= 1'sb0;
			uncorrectable_q <= 1'b0;
		end
		if (((state_q == 5'd3) && rs_out_valid) && rs_out_ready) begin
			rs_buffer_q[rs_word_q] <= rs_out_word;
			if (!rs_out_last)
				rs_word_q <= rs_word_q + 1'b1;
		end
		if ((((state_q == 5'd8) && out_valid) && out_ready) && (symbol_q != 45))
			symbol_q <= symbol_q + 1'b1;
		if ((((state_q == 5'd10) || (FUSED_DECODE && (state_q == 5'd11))) && in_valid) && in_ready) begin
			if (FUSED_DECODE) begin
				rm_input_q[rm_word_q] <= in_word;
				rm_word_q <= rm_word_q + 1'b1;
			end
			else if (rm_word_q == 2)
				rm_word_q <= 1'sb0;
			else begin
				rm_input_q[rm_word_q[0]] <= in_word;
				rm_word_q <= rm_word_q + 1'b1;
			end
		end
		if (FUSED_DECODE && (state_q == 5'd16))
			rm_word_q <= 1'sb0;
		if ((state_q == 5'd11) && rm_done) begin
			if (!FUSED_DECODE)
				(* full_case, parallel_case *)
				case (symbol_q[5:4])
					2'd0: rs_buffer_q[0][8 * symbol_q[3:0]+:8] <= rm_symbol_out;
					2'd1: rs_buffer_q[1][8 * symbol_q[3:0]+:8] <= rm_symbol_out;
					default: rs_buffer_q[2][8 * symbol_q[3:0]+:8] <= rm_symbol_out;
				endcase
			if (symbol_q != 45)
				symbol_q <= symbol_q + 1'b1;
		end
		if (state_q == 5'd12)
			rs_word_q <= 1'sb0;
		else if ((((state_q == 5'd13) && rs_in_valid) && rs_in_ready) && !rs_in_last)
			rs_word_q <= rs_word_q + 1'b1;
		if ((state_q == 5'd14) && rs_out_valid)
			uncorrectable_q <= rs_uncorrectable;
	end
	initial _sv2v_0 = 0;
endmodule
