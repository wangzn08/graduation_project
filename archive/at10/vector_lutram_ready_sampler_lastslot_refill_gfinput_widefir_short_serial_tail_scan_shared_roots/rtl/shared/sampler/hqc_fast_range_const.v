// hqc_fast_range_const.v
// 作用：将随机字按当前索引对应的范围映射为采样候选值。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 b0f7dbb。

(* use_dsp = "no" *) module hqc_fast_range_const (
	clk,
	rst_n,
	in_valid,
	random_word,
	index,
	out_valid,
	candidate
);
	input wire clk;
	input wire rst_n;
	input wire in_valid;
	input wire [31:0] random_word;
	input wire [6:0] index;
	output wire out_valid;
	output reg [14:0] candidate;
	wire [46:0] x = {15'b000000000000000, random_word};
	reg [46:0] n_product_q;
	reg [46:0] i_product_q;
	reg [6:0] index_first_q;
	reg [6:0] index_second_q;
	wire [46:0] difference = n_product_q - i_product_q;
	reg [2:0] valid_q;
	assign out_valid = valid_q[2];
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			valid_q <= 1'sb0;
		else
			valid_q <= {valid_q[1:0], in_valid};
	reg [46:0] n_low_q;
	reg [46:0] n_high_q;
	reg [46:0] i_low_q;
	reg [46:0] i_high_q;
	always @(posedge clk) begin
		if (in_valid) begin
			n_high_q <= ((x << 14) + (x << 10)) + (x << 8);
			n_low_q <= (x << 2) + x;
			i_low_q <= (((index[0] ? x : 47'b00000000000000000000000000000000000000000000000) + (index[1] ? x << 1 : 47'b00000000000000000000000000000000000000000000000)) + (index[2] ? x << 2 : 47'b00000000000000000000000000000000000000000000000)) + (index[3] ? x << 3 : 47'b00000000000000000000000000000000000000000000000);
			i_high_q <= ((index[4] ? x << 4 : 47'b00000000000000000000000000000000000000000000000) + (index[5] ? x << 5 : 47'b00000000000000000000000000000000000000000000000)) + (index[6] ? x << 6 : 47'b00000000000000000000000000000000000000000000000);
			index_first_q <= index;
		end
		if (valid_q[0]) begin
			n_product_q <= n_high_q + n_low_q;
			i_product_q <= i_high_q + i_low_q;
			index_second_q <= index_first_q;
		end
		if (valid_q[1])
			candidate <= {8'b00000000, index_second_q} + difference[46:32];
	end
endmodule
