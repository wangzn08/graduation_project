// hqc51_support1_fold_reduce.v
// 作用：折叠归约 Support1 采样候选值，输出余数。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。

module hqc51_support1_fold_reduce (
	clk,
	load,
	candidate,
	residue
);
	input wire clk;
	input wire load;
	input wire [23:0] candidate;
	output wire [14:0] residue;
	localparam signed [31:0] N = 17669;
	(* rom_style = "distributed" *) reg [14:0] high_rom [0:63];
	(* rom_style = "distributed" *) reg [14:0] mid_rom [0:63];
	reg [15:0] sum_q;
	function automatic signed [14:0] sv2v_cast_15_signed;
		input reg signed [14:0] inp;
		sv2v_cast_15_signed = inp;
	endfunction
	initial begin : sv2v_autoblock_1
		reg signed [31:0] i;
		for (i = 0; i < 64; i = i + 1)
			begin
				high_rom[i] = sv2v_cast_15_signed((i << 18) % N);
				mid_rom[i] = sv2v_cast_15_signed((i << 12) % N);
			end
	end
	always @(posedge clk)
		if (load)
			sum_q <= ({1'b0, high_rom[candidate[23:18]]} + {1'b0, mid_rom[candidate[17:12]]}) + {4'b0000, candidate[11:0]};
	function automatic signed [16:0] sv2v_cast_17_signed;
		input reg signed [16:0] inp;
		sv2v_cast_17_signed = inp;
	endfunction
	wire [16:0] minus_n = {1'b0, sum_q} - sv2v_cast_17_signed(N);
	wire [16:0] minus_2n = {1'b0, sum_q} - sv2v_cast_17_signed(35338);
	assign residue = (!minus_2n[16] ? minus_2n[14:0] : (!minus_n[16] ? minus_n[14:0] : sum_q[14:0]));
endmodule
