// 迭代：并行乘法版恢复分布式译码表以降低等效面积。
// 迭代：20k LUT 版将同步系数表和暂存库映射到 BRAM。
// hqc_rm_prefix_rom8.v
// 作用：将 RM 前缀计数映射为并行变换系数。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。

module hqc_rm_prefix_rom8 (
	clk,
	enable,
	counts,
	coefficients
);
	parameter signed [31:0] LANES = 8;
	input wire clk;
	input wire enable;
	input wire [(LANES * 8) - 1:0] counts;
	output wire [(LANES * 16) - 1:0] coefficients;
	genvar _gv_pair_id_1;
	function automatic signed [3:0] sv2v_cast_4_signed;
		input reg signed [3:0] inp;
		sv2v_cast_4_signed = inp;
	endfunction
	generate
		for (_gv_pair_id_1 = 0; _gv_pair_id_1 < (LANES / 2); _gv_pair_id_1 = _gv_pair_id_1 + 1) begin : g_pair
			localparam pair_id = _gv_pair_id_1;
			(* rom_style = "distributed" *) reg [15:0] table_q [0:255];
			reg [15:0] first_q;
			reg [15:0] second_q;
			initial begin : sv2v_autoblock_1
				reg signed [31:0] address;
				for (address = 0; address < 256; address = address + 1)
					begin : sv2v_autoblock_2
						reg signed [31:0] a;
						reg signed [31:0] b;
						reg signed [31:0] c;
						reg signed [31:0] d;
						a = address % 4;
						b = (address / 4) % 4;
						c = (address / 16) % 4;
						d = address / 64;
						table_q[address] = {sv2v_cast_4_signed(((a - b) - c) + d), sv2v_cast_4_signed(((a + b) - c) - d), sv2v_cast_4_signed(((a + c) - b) - d), sv2v_cast_4_signed((((a + b) + c) + d) - 6)};
					end
			end
			always @(posedge clk)
				if (enable) begin
					first_q <= table_q[counts[((LANES - 1) - (2 * pair_id)) * 8+:8]];
					second_q <= table_q[counts[((LANES - 1) - ((2 * pair_id) + 1)) * 8+:8]];
				end
			assign coefficients[((LANES - 1) - (2 * pair_id)) * 16+:16] = first_q;
			assign coefficients[((LANES - 1) - ((2 * pair_id) + 1)) * 16+:16] = second_q;
		end
	endgenerate
endmodule
