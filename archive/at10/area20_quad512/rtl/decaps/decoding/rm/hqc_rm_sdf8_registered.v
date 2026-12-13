// 迭代：改用分布式小容量存储。
// hqc_rm_sdf8_registered.v
// 作用：对 RM 译码数据执行带寄存级的流式蝶形变换。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 376a957。

module hqc_rm_sdf8_registered (
	clk,
	rst_n,
	enable,
	in_data,
	out_data,
	out_enable
);
	parameter signed [31:0] WIDTH = 4;
	parameter signed [31:0] LOG_DELAY = 1;
	input wire clk;
	input wire rst_n;
	input wire enable;
	input wire [(8 * WIDTH) - 1:0] in_data;
	output reg [(8 * (WIDTH + 1)) - 1:0] out_data;
	output reg out_enable;
	localparam signed [31:0] DEPTH = 1 << LOG_DELAY;
	localparam signed [31:0] WORD_W = 8 * (WIDTH + 1);
	(* ram_style = "distributed" *) reg [WORD_W - 1:0] memory [0:15];
	reg [WORD_W - 1:0] read_q;
	reg [WORD_W - 1:0] registered_q;
	wire [WORD_W - 1:0] write_data;
	reg [LOG_DELAY:0] phase_q;
	reg [3:0] pointer_q;
	reg warm_q;
	wire upper = phase_q[LOG_DELAY];
	function automatic signed [3:0] sv2v_cast_4_signed;
		input reg signed [3:0] inp;
		sv2v_cast_4_signed = inp;
	endfunction
	wire [3:0] read_address = pointer_q - sv2v_cast_4_signed(DEPTH - 1);
	always @(negedge clk) begin
		read_q <= memory[read_address];
		registered_q <= read_q;
	end
	always @(posedge clk)
		if (enable)
			memory[pointer_q] <= write_data;
	genvar _gv_lane_7;
	generate
		for (_gv_lane_7 = 0; _gv_lane_7 < 8; _gv_lane_7 = _gv_lane_7 + 1) begin : g_lane
			localparam lane = _gv_lane_7;
			wire signed [WIDTH:0] old = registered_q[(WIDTH + 1) * lane+:WIDTH + 1];
			// A slice of a packed Verilog bus is unsigned. Recover each signed lane before widening.
			wire signed [WIDTH:0] incoming = $signed(in_data[(7 - lane) * WIDTH+:WIDTH]);
			assign write_data[(WIDTH + 1) * lane+:WIDTH + 1] = (upper ? old - incoming : incoming);
			always @(posedge clk)
				if (enable)
					out_data[(7 - lane) * (WIDTH + 1)+:WIDTH + 1] <= (upper ? old + incoming : old);
		end
	endgenerate
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			phase_q <= 0;
			pointer_q <= 0;
			warm_q <= 0;
			out_enable <= 0;
		end
		else begin
			out_enable <= 0;
			if (enable) begin
				phase_q <= phase_q + 1'b1;
				pointer_q <= pointer_q + 1'b1;
				if (upper)
					warm_q <= 1;
				out_enable <= warm_q || upper;
			end
		end
endmodule
