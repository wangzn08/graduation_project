// gf256_mul.v
// 作用：计算两个 GF(256) 元素的乘积，供编译码运算使用。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 2724db1。

module gf256_mul (
	a,
	b,
	p
);
	reg _sv2v_0;
	input wire [7:0] a;
	input wire [7:0] b;
	output reg [7:0] p;
	reg [14:0] m;
	function automatic [14:0] sv2v_cast_15;
		input reg [14:0] inp;
		sv2v_cast_15 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		m = 1'sb0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 8; i = i + 1)
				if (b[i])
					m = m ^ (sv2v_cast_15(a) << i);
		end
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 14; i >= 8; i = i - 1)
				if (m[i])
					m = m ^ (15'h011d << (i - 8));
		end
		p = m[7:0];
	end
	initial _sv2v_0 = 0;
endmodule
