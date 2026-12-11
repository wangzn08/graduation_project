// hqc_sampler_idx_ram.v
// 作用：保存采样索引，提供独立读写地址。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。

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
	(* ram_style = "block" *) reg [DATA_W - 1:0] mem [0:127];
	always @(posedge clk) begin
		if (we)
			mem[waddr] <= wdata;
		if (re)
			rdata <= mem[raddr];
	end
endmodule
