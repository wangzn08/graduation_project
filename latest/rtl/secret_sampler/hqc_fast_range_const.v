// hqc_fast_range_const.v
// 作用：独立固定工作量采样实验使用。将随机字按当前索引对应的范围映射为采样候选值。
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
	function automatic [93:0] compress;
		input reg [46:0] a;
		input reg [46:0] b;
		input reg [46:0] c;
		compress = {(a ^ b) ^ c, (((a & b) | (a & c)) | (b & c)) << 1};
	endfunction
	wire [46:0] term [0:6];
	genvar _gv_i_1;
	generate
		for (_gv_i_1 = 0; _gv_i_1 < 7; _gv_i_1 = _gv_i_1 + 1) begin : genblk1
			localparam i = _gv_i_1;
			assign term[i] = (index[i] ? x << i : 47'd0);
		end
	endgenerate
	wire [93:0] i0 = compress(term[0], term[1], term[2]);
	wire [93:0] i1 = compress(term[3], term[4], term[5]);
	wire [93:0] i2 = compress(i0[93-:47], i1[93-:47], term[6]);
	wire [93:0] i3 = compress(i0[46-:47], i1[46-:47], i2[46-:47]);
	wire [93:0] i4 = compress(i2[93-:47], i3[93-:47], i3[46-:47]);
	wire [93:0] n0 = compress(x << 14, x << 10, x << 8);
	wire [93:0] n1 = compress(x, x << 2, n0[93-:47]);
	wire [93:0] n2 = compress(n0[46-:47], n1[93-:47], n1[46-:47]);
	reg [93:0] n_pair_q;
	reg [93:0] i_pair_q;
	always @(posedge clk) begin
		if (in_valid) begin
			n_pair_q <= n2;
			i_pair_q <= i4;
			index_first_q <= index;
		end
		if (valid_q[0]) begin
			n_product_q <= n_pair_q[93-:47] + n_pair_q[46-:47];
			i_product_q <= i_pair_q[93-:47] + i_pair_q[46-:47];
			index_second_q <= index_first_q;
		end
		if (valid_q[1])
			candidate <= {8'b00000000, index_second_q} + difference[46:32];
	end
endmodule
