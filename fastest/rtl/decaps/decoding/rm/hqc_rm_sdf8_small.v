// hqc_rm_sdf8_small.v
// 作用：对 RM 译码数据执行紧凑的流式蝶形变换。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 376a957。

module hqc_rm_sdf8_small (
	clk,
	rst_n,
	enable,
	in_data,
	out_data,
	out_enable
);
	parameter signed [31:0] WIDTH = 3;
	parameter signed [31:0] LOG_DELAY = 3;
	input wire clk;
	input wire rst_n;
	input wire enable;
	input wire [(8 * WIDTH) - 1:0] in_data;
	output reg [(8 * (WIDTH + 1)) - 1:0] out_data;
	output reg out_enable;
	localparam signed [31:0] DEPTH = 1 << LOG_DELAY;
	reg [LOG_DELAY:0] phase_q;
	reg warm_q;
	wire upper = phase_q[LOG_DELAY];
	wire [LOG_DELAY:0] address = phase_q & (DEPTH - 1);
	genvar _gv_lane_6;
	generate
		for (_gv_lane_6 = 0; _gv_lane_6 < 8; _gv_lane_6 = _gv_lane_6 + 1) begin : g_lane
			localparam lane = _gv_lane_6;
			(* ram_style = "distributed" *) reg signed [WIDTH:0] delay_line [0:DEPTH - 1];
			wire signed [WIDTH:0] old = delay_line[address];
			// A slice of a packed Verilog bus is unsigned. Recover each signed lane before widening.
			wire signed [WIDTH:0] incoming = $signed(in_data[(7 - lane) * WIDTH+:WIDTH]);
			always @(posedge clk)
				if (enable) begin
					delay_line[address] <= (upper ? old - incoming : incoming);
					out_data[(7 - lane) * (WIDTH + 1)+:WIDTH + 1] <= (upper ? old + incoming : old);
				end
		end
	endgenerate
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			phase_q <= 0;
			warm_q <= 0;
			out_enable <= 0;
		end
		else begin
			out_enable <= 0;
			if (enable) begin
				phase_q <= phase_q + 1'b1;
				if (upper)
					warm_q <= 1;
				out_enable <= warm_q || upper;
			end
		end
endmodule
