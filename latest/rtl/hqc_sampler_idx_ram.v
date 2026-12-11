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
