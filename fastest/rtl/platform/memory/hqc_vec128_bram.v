// hqc_vec128_bram.v
// 作用：封装 128 位向量字的 BRAM 读写和读有效信号。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 546ea60。

module hqc_vec128_bram (
	clk,
	rst,
	we,
	waddr,
	wdata,
	re,
	raddr,
	rdata,
	rvalid
);
	parameter [0:0] MASK_LAST = 1'b1;
	parameter signed [31:0] WORDS = 139;
	parameter signed [31:0] AW = $clog2(WORDS);
	input wire clk;
	input wire rst;
	input wire we;
	input wire [AW - 1:0] waddr;
	input wire [127:0] wdata;
	input wire re;
	input wire [AW - 1:0] raddr;
	output reg [127:0] rdata;
	output reg rvalid;
	(* ram_style = "block" *) reg [127:0] mem [0:WORDS - 1];
	always @(posedge clk)
		if (rst) begin
			rdata <= 1'sb0;
			rvalid <= 1'b0;
		end
		else begin
			if (we && (waddr < WORDS)) begin
				if (MASK_LAST && (waddr == (WORDS - 1)))
					mem[waddr] <= {123'b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000, wdata[4:0]};
				else
					mem[waddr] <= wdata;
			end
			if (re && (raddr < WORDS)) begin
				rdata <= mem[raddr];
				rvalid <= 1'b1;
			end
			else
				rvalid <= 1'b0;
		end
endmodule
