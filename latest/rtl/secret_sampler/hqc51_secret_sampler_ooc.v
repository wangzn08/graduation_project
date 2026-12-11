// hqc51_secret_sampler_ooc.v
// 作用：固定工作量秘密采样器的独立综合顶层，接收随机字并输出索引。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 b77e05a。

(* use_dsp = "no" *) module hqc51_secret_sampler_ooc (
	clk,
	rst_n,
	start,
	rand_word,
	rand_valid,
	rand_ready,
	busy,
	done,
	idx_valid,
	idx_addr,
	idx_data
);
	parameter signed [31:0] LIMB_W = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [31:0] rand_word;
	input wire rand_valid;
	output wire rand_ready;
	output wire busy;
	output wire done;
	output wire idx_valid;
	output wire [6:0] idx_addr;
	output wire [14:0] idx_data;
	localparam signed [31:0] WEIGHT = 67;
	wire scan_ready;
	wire scan_valid;
	wire [31:0] scan_word;
	hqc_support2_public_scan #(
		.WEIGHT(WEIGHT),
		.STREAM_RETIRE(1),
		.SINGLE_PREFETCH(1),
		.PREMAPPED(LIMB_W != 0)
	) u_scan(
		.clk(clk),
		.rst_n(rst_n),
		.start(start),
		.rand_word(scan_word),
		.rand_valid(scan_valid),
		.rand_ready(scan_ready),
		.busy(busy),
		.done(done),
		.idx_valid(idx_valid),
		.idx_addr(idx_addr),
		.idx_data(idx_data)
	);
	function automatic signed [2:0] sv2v_cast_3_signed;
		input reg signed [2:0] inp;
		sv2v_cast_3_signed = inp;
	endfunction
	function automatic [14:0] sv2v_cast_15;
		input reg [14:0] inp;
		sv2v_cast_15 = inp;
	endfunction
	function automatic signed [6:0] sv2v_cast_7_signed;
		input reg signed [6:0] inp;
		sv2v_cast_7_signed = inp;
	endfunction
	generate
		if (LIMB_W == 0) begin : g_a
			assign rand_ready = scan_ready;
			assign scan_word = rand_word;
			assign scan_valid = rand_valid;
		end
		else begin : g_b
			reg [1:0] state_q;
			reg [255:0] block_q;
			reg [2:0] word_q;
			reg [2:0] limb_q;
			reg [6:0] index_q;
			reg [14:0] carry_q;
			reg [14:0] candidate_q;
			reg candidate_valid_q;
			wire last_limb = limb_q == sv2v_cast_3_signed((256 / LIMB_W) - 1);
			wire [14:0] radix = 15'd17669 - sv2v_cast_15(index_q);
			wire [LIMB_W + 14:0] product = block_q[LIMB_W - 1:0] * radix;
			wire [LIMB_W + 14:0] step = product + carry_q;
			assign rand_ready = state_q == 2'd1;
			assign scan_word = {17'd0, candidate_q};
			assign scan_valid = candidate_valid_q;
			always @(posedge clk)
				if (!rst_n) begin
					state_q <= 2'd0;
					candidate_valid_q <= 0;
					word_q <= 0;
					limb_q <= 0;
					carry_q <= 0;
					index_q <= 0;
				end
				else begin
					candidate_valid_q <= 0;
					case (state_q)
						2'd0:
							if (start && !busy) begin
								word_q <= 0;
								index_q <= 0;
								state_q <= 2'd1;
							end
						2'd1:
							if (rand_valid) begin
								block_q <= {rand_word, block_q[255:32]};
								word_q <= word_q + 1'b1;
								if (word_q == 7) begin
									limb_q <= 0;
									carry_q <= 0;
									state_q <= 2'd2;
								end
							end
						2'd2: begin
							block_q <= {step[LIMB_W - 1:0], block_q[255:LIMB_W]};
							carry_q <= step[LIMB_W+:15];
							limb_q <= limb_q + 1'b1;
							if (last_limb) begin
								candidate_q <= sv2v_cast_15(index_q) + step[LIMB_W+:15];
								candidate_valid_q <= 1;
								index_q <= index_q + 1'b1;
								limb_q <= 0;
								carry_q <= 0;
								if (index_q == sv2v_cast_7_signed(66))
									state_q <= 2'd0;
								else if (index_q[2:0] == 7)
									state_q <= 2'd1;
							end
						end
						default: state_q <= 2'd0;
					endcase
				end
			always @(posedge clk)
				if (rst_n && candidate_valid_q)
					;
		end
	endgenerate
endmodule
