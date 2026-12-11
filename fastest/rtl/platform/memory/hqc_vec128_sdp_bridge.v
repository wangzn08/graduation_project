// hqc_vec128_sdp_bridge.v
// 作用：在主时钟与存储快时钟之间传递向量读写请求及返回数据。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 d881b22。

module hqc_vec128_sdp_bridge (
	clk,
	clk_fast,
	rst,
	rst_fast,
	mul_re,
	mul_row,
	mul_valid,
	mul_data,
	scalar_re,
	scalar_we,
	scalar_bank,
	scalar_row,
	scalar_wdata,
	scalar_tail,
	scalar_valid,
	scalar_data,
	aux_re,
	aux_bank,
	aux_row,
	aux_valid,
	aux_data
);
	input wire clk;
	input wire clk_fast;
	input wire rst;
	input wire rst_fast;
	input wire [7:0] mul_re;
	input wire [55:0] mul_row;
	output reg [7:0] mul_valid;
	output reg [1023:0] mul_data;
	input wire scalar_re;
	input wire scalar_we;
	input wire [2:0] scalar_bank;
	input wire [6:0] scalar_row;
	input wire [127:0] scalar_wdata;
	input wire scalar_tail;
	output reg scalar_valid;
	output reg [127:0] scalar_data;
	input wire aux_re;
	input wire [2:0] aux_bank;
	input wire [6:0] aux_row;
	output reg aux_valid;
	output reg [127:0] aux_data;
	reg [10:0] scalar_core_q;
	reg [10:0] aux_core_q;
	reg [10:0] scalar_fast_q;
	reg [10:0] aux_fast_q;
	reg [7:0] mul_core_q;
	reg [7:0] mul_fast_q;
	reg [6:0] row_core_q [0:7];
	reg [55:0] row_fast_q;
	reg we_core_q;
	reg we_fast_q;
	reg [127:0] wdata_core_q;
	reg [127:0] wdata_fast_q;
	wire phase;
	wire [7:0] mul_fast_valid;
	wire [1023:0] mul_fast_data;
	wire scalar_fast_valid;
	wire aux_fast_valid;
	wire [127:0] scalar_fast_data;
	wire [127:0] aux_fast_data;
	reg aux_return_valid_q;
	reg tail_core_q;
	reg tail_fast_q;
	always @(posedge clk)
		if (scalar_we)
			tail_core_q <= scalar_tail;
	always @(posedge clk_fast)
		if ((!rst_fast && phase) && we_core_q)
			tail_fast_q <= tail_core_q;
	wire [127:0] store_wdata = (tail_fast_q ? {123'd0, wdata_fast_q[4:0]} : wdata_fast_q);
	always @(posedge clk) begin
		scalar_core_q <= {!rst && scalar_re, scalar_bank, scalar_row};
		aux_core_q <= {!rst && aux_re, aux_bank, aux_row};
		mul_core_q <= (rst ? {8 {1'sb0}} : mul_re);
		we_core_q <= !rst && scalar_we;
		if (scalar_we)
			wdata_core_q <= scalar_wdata;
		begin : sv2v_autoblock_1
			reg signed [31:0] b;
			for (b = 0; b < 8; b = b + 1)
				if (mul_re[b])
					row_core_q[b] <= mul_row[(7 - b) * 7+:7];
		end
		mul_valid <= (rst ? {8 {1'sb0}} : mul_fast_valid);
		scalar_valid <= !rst && scalar_fast_valid;
		aux_valid <= !rst && aux_return_valid_q;
		begin : sv2v_autoblock_2
			reg signed [31:0] b;
			for (b = 0; b < 8; b = b + 1)
				if (mul_fast_valid[b])
					mul_data[(7 - b) * 128+:128] <= mul_fast_data[(7 - b) * 128+:128];
		end
		if (scalar_fast_valid)
			scalar_data <= scalar_fast_data;
		if (aux_return_valid_q)
			aux_data <= aux_fast_data;
	end
	always @(posedge clk_fast)
		if (rst_fast) begin
			scalar_fast_q <= 1'sb0;
			aux_fast_q <= 1'sb0;
			mul_fast_q <= 1'sb0;
			we_fast_q <= 1'b0;
			aux_return_valid_q <= 1'b0;
		end
		else if (!phase) begin
			aux_fast_q <= aux_core_q;
			mul_fast_q <= mul_core_q;
			begin : sv2v_autoblock_3
				reg signed [31:0] b;
				for (b = 0; b < 8; b = b + 1)
					if (mul_core_q[b])
						row_fast_q[(7 - b) * 7+:7] <= row_core_q[b];
			end
		end
		else begin
			scalar_fast_q <= scalar_core_q;
			we_fast_q <= we_core_q;
			if (we_core_q)
				wdata_fast_q <= wdata_core_q;
			aux_return_valid_q <= aux_fast_valid;
		end
	hqc_vec128_sdp_phase u_store(
		.clk_fast(clk_fast),
		.rst(rst_fast),
		.phase(phase),
		.mul_re(mul_fast_q),
		.mul_row(row_fast_q),
		.mul_valid(mul_fast_valid),
		.mul_data(mul_fast_data),
		.scalar_re(scalar_fast_q[10]),
		.scalar_bank(scalar_fast_q[9-:3]),
		.scalar_row(scalar_fast_q[6-:7]),
		.scalar_valid(scalar_fast_valid),
		.scalar_data(scalar_fast_data),
		.aux_re(aux_fast_q[10]),
		.aux_bank(aux_fast_q[9-:3]),
		.aux_row(aux_fast_q[6-:7]),
		.aux_valid(aux_fast_valid),
		.aux_data(aux_fast_data),
		.we(we_fast_q),
		.write_bank(scalar_fast_q[9-:3]),
		.write_row(scalar_fast_q[6-:7]),
		.write_data(store_wdata)
	);
	always @(posedge clk)
		if (!rst && !rst_fast)
			;
endmodule
