// hqc_rand_replay128.v
// 作用：缓存随机数据流，并按回放端握手顺序重新送出。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 a704ee0。

module hqc_rand_replay128 (
	clk,
	rst_n,
	capture_start,
	bypass_prefix,
	capture_data,
	capture_valid,
	capture_ready,
	capture_done,
	replay_enable,
	replay_data,
	replay_valid,
	replay_ready,
	mem_issue_ready,
	mem_we,
	mem_re,
	mem_addr,
	mem_wdata,
	mem_rvalid,
	mem_rdata
);
	parameter signed [31:0] RAW_WORDS = 113;
	parameter signed [31:0] BYPASS_WORDS = 0;
	localparam signed [31:0] ROWS = (RAW_WORDS + 1) / 2;
	localparam signed [31:0] RCW = $clog2(ROWS + 1);
	input wire clk;
	input wire rst_n;
	input wire capture_start;
	input wire bypass_prefix;
	input wire [63:0] capture_data;
	input wire capture_valid;
	output wire capture_ready;
	output reg capture_done;
	input wire replay_enable;
	output wire [63:0] replay_data;
	output wire replay_valid;
	input wire replay_ready;
	input wire mem_issue_ready;
	output wire mem_we;
	output wire mem_re;
	output wire [RCW - 1:0] mem_addr;
	output wire [127:0] mem_wdata;
	input wire mem_rvalid;
	input wire [127:0] mem_rdata;
	localparam signed [31:0] WCW = $clog2(RAW_WORDS + 1);
	reg capturing_q;
	reg captured_q;
	reg pending_q;
	reg buffered_q;
	reg [WCW - 1:0] fill_q;
	reg [WCW - 1:0] use_q;
	reg bypass_q;
	reg [RCW - 1:0] issue_q;
	reg [63:0] first_q;
	reg [127:0] response_q;
	function automatic signed [WCW - 1:0] sv2v_cast_13AA5_signed;
		input reg signed [WCW - 1:0] inp;
		sv2v_cast_13AA5_signed = inp;
	endfunction
	wire last_capture = fill_q == sv2v_cast_13AA5_signed(RAW_WORDS - 1);
	wire last_replay = use_q == sv2v_cast_13AA5_signed(RAW_WORDS - 1);
	wire replay_fire = replay_valid && replay_ready;
	wire free_response = replay_fire && (use_q[0] || last_replay);
	assign capture_ready = capturing_q;
	wire capture_fire = capture_valid && capture_ready;
	wire store_word = ((BYPASS_WORDS == 0) || !bypass_q) || (fill_q >= sv2v_cast_13AA5_signed(BYPASS_WORDS));
	assign mem_we = (capture_fire && store_word) && (fill_q[0] || last_capture);
	assign mem_wdata = (fill_q[0] ? {capture_data, first_q} : {64'd0, capture_data});
	function automatic signed [RCW - 1:0] sv2v_cast_C66F0_signed;
		input reg signed [RCW - 1:0] inp;
		sv2v_cast_C66F0_signed = inp;
	endfunction
	assign mem_re = ((((captured_q && replay_enable) && mem_issue_ready) && !pending_q) && !buffered_q) && (issue_q < sv2v_cast_C66F0_signed(ROWS));
	function automatic [RCW - 1:0] sv2v_cast_C66F0;
		input reg [RCW - 1:0] inp;
		sv2v_cast_C66F0 = inp;
	endfunction
	assign mem_addr = (mem_we ? sv2v_cast_C66F0(fill_q >> 1) : issue_q);
	assign replay_valid = replay_enable && buffered_q;
	assign replay_data = (use_q[0] ? response_q[127:64] : response_q[63:0]);
	always @(posedge clk) begin
		if ((capture_fire && !fill_q[0]) && !last_capture)
			first_q <= capture_data;
		if (pending_q && mem_rvalid)
			response_q <= mem_rdata;
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			capturing_q <= 0;
			captured_q <= 0;
			pending_q <= 0;
			buffered_q <= 0;
			fill_q <= 0;
			bypass_q <= 0;
			use_q <= 0;
			issue_q <= 0;
			capture_done <= 0;
		end
		else begin
			capture_done <= 0;
			if (capture_start) begin
				capturing_q <= 1;
				captured_q <= 0;
				pending_q <= 0;
				buffered_q <= 0;
				fill_q <= 0;
				bypass_q <= (BYPASS_WORDS != 0) && bypass_prefix;
				use_q <= ((BYPASS_WORDS != 0) && bypass_prefix ? sv2v_cast_13AA5_signed(BYPASS_WORDS) : {WCW {1'sb0}});
				issue_q <= ((BYPASS_WORDS != 0) && bypass_prefix ? sv2v_cast_C66F0_signed(BYPASS_WORDS / 2) : {RCW {1'sb0}});
			end
			else begin
				if (capture_fire) begin
					fill_q <= fill_q + 1'b1;
					if (last_capture) begin
						capturing_q <= 0;
						captured_q <= 1;
						capture_done <= 1;
					end
				end
				if (mem_re) begin
					issue_q <= issue_q + 1'b1;
					pending_q <= 1;
				end
				if (pending_q && mem_rvalid) begin
					pending_q <= 0;
					buffered_q <= 1;
				end
				if (replay_fire) begin
					use_q <= use_q + 1'b1;
					if (free_response)
						buffered_q <= 0;
					if (last_replay)
						captured_q <= 0;
				end
			end
		end
	always @(posedge clk)
		if (rst_n) begin
			if (capture_start)
				;
		end
endmodule
