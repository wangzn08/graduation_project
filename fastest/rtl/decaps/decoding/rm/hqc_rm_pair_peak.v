// hqc_rm_pair_peak.v
// 作用：由两个有符号变换值生成幅度及符号信息，供 RM 峰值判决使用。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。

module hqc_rm_pair_peak (
	a,
	b,
	peak
);
	input wire signed [7:0] a;
	input wire signed [7:0] b;
	output wire [9:0] peak;
	wire [7:0] ma = (a[7] ? -a : a);
	wire [7:0] mb = (b[7] ? -b : b);
	wire difference = ((a[7] ^ b[7]) && (a != 0)) && (b != 0);
	wire positive = (difference ? a > 0 : !(a[7] || b[7]) && ((a != 0) || (b != 0)));
	wire [7:0] magnitude = ma + mb;
	assign peak = {magnitude, positive, difference};
endmodule
