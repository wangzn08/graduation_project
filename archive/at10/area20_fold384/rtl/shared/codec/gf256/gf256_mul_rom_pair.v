// 迭代：在原时钟前半拍同时完成线性映射和部分积。
// 迭代：下降沿锁存部分积，缩短 RS 写回半拍的归约路径。
// 迭代：AT10 将 B 的线性映射置于下降沿之前，乘积与归约留给后半拍。
// gf256_mul_rom_pair.v
// 作用：按域乘系数组合部分积，并按时钟输出 GF(256) 乘积。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。

module gf256_mul_rom_pair (
	clk,
	a,
	b,
	p
);
	input wire clk;
	input wire [7:0] a;
	input wire [7:0] b;
	output wire [7:0] p;

	function automatic [7:0] coefficient_mask;
		input reg signed [31:0] output_bit;
		input reg signed [31:0] a_bit;
		reg [7:0] power;
		reg [7:0] mask;
		begin
			power = 8'h01;
			mask = 1'sb0;
			begin : sv2v_autoblock_1
				reg signed [31:0] k;
				for (k = 0; k < a_bit; k = k + 1)
					power = {power[6:0], 1'b0} ^ (power[7] ? 8'h1d : 8'h00);
			end
			begin : sv2v_autoblock_2
				reg signed [31:0] j;
				for (j = 0; j < 8; j = j + 1)
					begin
						mask[j] = power[output_bit];
						power = {power[6:0], 1'b0} ^ (power[7] ? 8'h1d : 8'h00);
					end
			end
			coefficient_mask = mask;
		end
	endfunction
	genvar _gv_bit_id_1;
	generate
		for (_gv_bit_id_1 = 0; _gv_bit_id_1 < 8; _gv_bit_id_1 = _gv_bit_id_1 + 1) begin : g_bit
			localparam bit_id = _gv_bit_id_1;
			wire [7:0] terms;
			genvar _gv_i_2;
			for (_gv_i_2 = 0; _gv_i_2 < 8; _gv_i_2 = _gv_i_2 + 1) begin : g_term
				localparam i = _gv_i_2;
				localparam [7:0] MASK = coefficient_mask(bit_id, i);
				reg parity_q;
                always @(negedge clk) parity_q <= a[i] & (^(b & MASK));
                assign terms[i] = parity_q;
			end
			assign p[bit_id] = ^terms;
		end
	endgenerate
endmodule
