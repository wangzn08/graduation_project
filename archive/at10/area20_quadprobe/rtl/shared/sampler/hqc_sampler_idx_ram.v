// 迭代：改用分布式小容量存储。
// 迭代：20k LUT 版的同步采样存储映射到 BRAM。
// 迭代：AT10 采样存储采用分布式 RAM，保持原读写地址和使能。
// hqc_sampler_idx_ram.v
// 作用：保存采样索引，提供独立读写地址。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。

module hqc_sampler_idx_ram (
	clk,
	we,
	waddr,
	wdata,
	re,
	raddr,
	rdata
);
	parameter signed [31:0] DATA_W = 15;
	input wire clk;
	input wire we;
	input wire [6:0] waddr;
	input wire [DATA_W - 1:0] wdata;
	input wire re;
	input wire [6:0] raddr;
	output reg [DATA_W - 1:0] rdata;
	(* ram_style = "distributed" *) reg [DATA_W - 1:0] mem [0:127];
	always @(posedge clk) begin
		if (we)
			mem[waddr] <= wdata;
		if (re)
			rdata <= mem[raddr];
	end
endmodule
