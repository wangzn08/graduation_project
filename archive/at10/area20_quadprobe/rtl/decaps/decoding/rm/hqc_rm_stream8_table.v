// 迭代：并行乘法版恢复分布式译码表以降低等效面积。
// 迭代：20k LUT 版将同步系数表和暂存库映射到 BRAM。
// hqc_rm_stream8_table.v
// 作用：接收 RM 码字，经前缀查表、变换和峰值判决恢复消息符号。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。

module hqc_rm_stream8_table (
	clk,
	rst_n,
	init,
	start,
	rm_word_in,
	ready,
	symbol_out,
	done,
	shared_prefix_address,
	shared_prefix_enable,
	shared_prefix_real,
	shared_prefix_coefficient
);
	reg _sv2v_0;
	parameter [0:0] SHARE_PREFIX_ROM = 0;
	input wire clk;
	input wire rst_n;
	input wire init;
	input wire start;
	input wire [383:0] rm_word_in;
	output wire ready;
	output reg [7:0] symbol_out;
	output reg done;
	output wire [31:0] shared_prefix_address;
	output wire shared_prefix_enable;
	output wire shared_prefix_real;
	input wire [63:0] shared_prefix_coefficient;
	reg running_q;
	reg frame_q;
	reg [3:0] phase_q;
	reg [1:0] frame_slot_q;
	reg [3:0] prefix_phase_q;
	reg tick_q;
	reg [23:0] source_q [0:2][0:3];
	wire accept = start && ready;
	wire tick = running_q || accept;
	wire real_beat = (phase_q == 0 ? accept : frame_q);
	wire signed [31:0] prefix_data;
	wire [31:0] prefix_write [1:3];
	reg [31:0] prefix_read_q [1:3];
	wire signed [39:0] s2;
	wire signed [47:0] s3;
	wire en2;
	wire en3;
	reg [9:0] pair_peak_q [0:3];
	reg [6:0] valid_pipe;
	reg [3:0] phase_pipe [0:6];
	reg [16:0] best_q;
	reg peak_valid_q;
	reg [3:0] peak_phase_q;
	reg [16:0] winner_q [0:3];
	function automatic [16:0] pick;
		input reg [16:0] a;
		input reg [16:0] b;
		pick = (b[16:8] > a[16:8] ? b : a);
	endfunction
	wire [16:0] batch = pick(pick(winner_q[0], winner_q[1]), pick(winner_q[2], winner_q[3]));
	wire [16:0] reduce_item = batch;
	wire reduce_valid = peak_valid_q;
	wire [3:0] reduce_phase = peak_phase_q;
	wire [16:0] next_best = (reduce_phase == 0 ? reduce_item : pick(best_q, reduce_item));
	assign ready = !running_q || (phase_q == 0);
	wire [63:0] prefix_counts;
	wire [127:0] prefix_coefficients;
	wire prefix_enable = tick && (phase_q[3:2] == 0);
	assign shared_prefix_enable = prefix_enable;
	assign shared_prefix_real = prefix_enable && real_beat;
	generate
		if (SHARE_PREFIX_ROM) begin : g_shared_prefix
			wire [31:0] local_counts;
			wire [63:0] local_coefficients;
			genvar _gv_lane_8;
			for (_gv_lane_8 = 0; _gv_lane_8 < 4; _gv_lane_8 = _gv_lane_8 + 1) begin : g_lane
				localparam lane = _gv_lane_8;
				assign shared_prefix_address[8 * lane+:8] = prefix_counts[(7 - lane) * 8+:8];
				assign prefix_coefficients[(7 - lane) * 16+:16] = shared_prefix_coefficient[16 * lane+:16];
				assign local_counts[(3 - lane) * 8+:8] = prefix_counts[(7 - (4 + lane)) * 8+:8];
				assign prefix_coefficients[(7 - (4 + lane)) * 16+:16] = local_coefficients[(3 - lane) * 16+:16];
			end
			hqc_rm_prefix_rom8 #(.LANES(4)) u_local(
				.clk(clk),
				.enable(prefix_enable),
				.counts(local_counts),
				.coefficients(local_coefficients)
			);
		end
		else begin : g_local_prefix
			assign shared_prefix_address = 0;
			hqc_rm_prefix_rom8 u_prefix_rom(
				.clk(clk),
				.enable(prefix_enable),
				.counts(prefix_counts),
				.coefficients(prefix_coefficients)
			);
		end
	endgenerate
	genvar _gv_lane_9;
	generate
		for (_gv_lane_9 = 0; _gv_lane_9 < 8; _gv_lane_9 = _gv_lane_9 + 1) begin : g_prefix
			localparam lane = _gv_lane_9;
			wire signed [3:0] value [0:3];
			wire signed [3:0] cached [1:3];
			genvar _gv_quarter_1;
			for (_gv_quarter_1 = 0; _gv_quarter_1 < 4; _gv_quarter_1 = _gv_quarter_1 + 1) begin : g_count
				localparam quarter = _gv_quarter_1;
				wire [2:0] bits_in = {(accept ? rm_word_in[0 + ((quarter * 32) + lane)] : source_q[2][quarter][lane]), (accept ? rm_word_in[128 + ((quarter * 32) + lane)] : source_q[1][quarter][lane]), (accept ? rm_word_in[256 + ((quarter * 32) + lane)] : source_q[0][quarter][lane])};
				assign prefix_counts[((7 - lane) * 8) + (2 * quarter)+:2] = ({1'b0, bits_in[0]} + {1'b0, bits_in[1]}) + {1'b0, bits_in[2]};
				assign value[quarter] = prefix_coefficients[((7 - lane) * 16) + (4 * quarter)+:4];
			end
			genvar _gv_branch_1;
			for (_gv_branch_1 = 1; _gv_branch_1 < 4; _gv_branch_1 = _gv_branch_1 + 1) begin : g_cache
				localparam branch = _gv_branch_1;
				assign prefix_write[branch][4 * lane+:4] = value[branch];
				assign cached[branch] = prefix_read_q[branch][4 * lane+:4];
			end
			assign prefix_data[(7 - lane) * 4+:4] = (prefix_phase_q[3:2] == 0 ? value[0] : cached[prefix_phase_q[3:2]]);
		end
	endgenerate
	genvar _gv_branch_2;
	function automatic [1:0] sv2v_cast_2;
		input reg [1:0] inp;
		sv2v_cast_2 = inp;
	endfunction
	generate
		for (_gv_branch_2 = 1; _gv_branch_2 < 4; _gv_branch_2 = _gv_branch_2 + 1) begin : g_prefix_memory
			localparam branch = _gv_branch_2;
			(* ram_style = "distributed" *) reg [31:0] memory [0:15];
			always @(posedge clk)
				if (tick_q && (prefix_phase_q[3:2] == 0))
					memory[{frame_slot_q, prefix_phase_q[1:0]}] <= prefix_write[branch];
			always @(posedge clk) prefix_read_q[branch] <= memory[{(prefix_phase_q == 15 ? frame_slot_q + 2'd1 : frame_slot_q), sv2v_cast_2(prefix_phase_q + 1'b1)}];
		end
	endgenerate
	wire active_reset = rst_n && !init;
	hqc_rm_sdf8_registered #(
		.WIDTH(4),
		.LOG_DELAY(1)
	) u_stage2(
		.clk(clk),
		.rst_n(active_reset),
		.enable(tick_q),
		.in_data(prefix_data),
		.out_data(s2),
		.out_enable(en2)
	);
	hqc_rm_sdf8_small #(
		.WIDTH(5),
		.LOG_DELAY(0)
	) u_stage3(
		.clk(clk),
		.rst_n(active_reset),
		.enable(en2),
		.in_data(s2),
		.out_data(s3),
		.out_enable(en3)
	);
	localparam signed [31:0] LOCAL0_W = 7;
	localparam signed [31:0] LOCAL1_W = 8;
	reg signed [6:0] local0 [0:7];
	reg signed [7:0] local1 [0:7];
	function automatic [6:0] sv2v_cast_7;
		input reg [6:0] inp;
		sv2v_cast_7 = inp;
	endfunction
	function automatic [7:0] sv2v_cast_CFC09;
		input reg [7:0] inp;
		sv2v_cast_CFC09 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				begin
					local0[i] = sv2v_cast_7($signed(s3[(7 - i) * 6+:6])) + sv2v_cast_7($signed(s3[(7 - (i + 4)) * 6+:6]));
					local0[i + 4] = sv2v_cast_7($signed(s3[(7 - i) * 6+:6])) - sv2v_cast_7($signed(s3[(7 - (i + 4)) * 6+:6]));
				end
		end
		begin : sv2v_autoblock_2
			reg signed [31:0] group_id;
			for (group_id = 0; group_id < 2; group_id = group_id + 1)
				begin : sv2v_autoblock_3
					reg signed [31:0] i;
					for (i = 0; i < 2; i = i + 1)
						begin
							local1[(4 * group_id) + i] = sv2v_cast_CFC09(local0[(4 * group_id) + i]) + sv2v_cast_CFC09(local0[((4 * group_id) + i) + 2]);
							local1[((4 * group_id) + i) + 2] = sv2v_cast_CFC09(local0[(4 * group_id) + i]) - sv2v_cast_CFC09(local0[((4 * group_id) + i) + 2]);
						end
				end
		end
	end
	genvar _gv_i_3;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	generate
		for (_gv_i_3 = 0; _gv_i_3 < 4; _gv_i_3 = _gv_i_3 + 1) begin : g_pair_peak
			localparam i = _gv_i_3;
			wire [9:0] peak;
			hqc_rm_pair_peak u_peak(
				.a(local1[2 * i]),
				.b(local1[(2 * i) + 1]),
				.peak(peak)
			);
			always @(posedge clk) pair_peak_q[i] <= peak;
			always @(posedge clk)
				if ((rst_n && !init) && valid_pipe[5]) begin : sv2v_autoblock_4
					reg signed [31:0] x;
					reg signed [31:0] y;
					x = sv2v_cast_32_signed(local1[2 * i]);
					y = sv2v_cast_32_signed(local1[(2 * i) + 1]);
				end
		end
	endgenerate
	function automatic signed [1:0] sv2v_cast_2_signed;
		input reg signed [1:0] inp;
		sv2v_cast_2_signed = inp;
	endfunction
	always @(posedge clk) begin
		phase_pipe[0] <= phase_q;
		prefix_phase_q <= phase_q;
		begin : sv2v_autoblock_5
			reg signed [31:0] i;
			for (i = 1; i < 7; i = i + 1)
				phase_pipe[i] <= phase_pipe[i - 1];
		end
		begin : sv2v_autoblock_6
			reg signed [31:0] i;
			for (i = 0; i < 3; i = i + 1)
				begin : sv2v_autoblock_7
					reg signed [31:0] quarter;
					for (quarter = 0; quarter < 4; quarter = quarter + 1)
						if (tick && (phase_q[3:2] == 0))
							source_q[i][quarter] <= (accept ? rm_word_in[((2 - i) * 128) + ((32 * quarter) + 8)+:24] : source_q[i][quarter] >> 8);
				end
		end
		if (valid_pipe[6]) begin : sv2v_autoblock_8
			reg signed [31:0] i;
			for (i = 0; i < 4; i = i + 1)
				winner_q[i] <= {1'b0, pair_peak_q[i][9:1], phase_pipe[6], sv2v_cast_2_signed(i), pair_peak_q[i][0]};
		end
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			running_q <= 0;
			tick_q <= 0;
			phase_q <= 0;
			frame_slot_q <= 0;
			frame_q <= 0;
			valid_pipe <= 0;
			peak_valid_q <= 0;
			peak_phase_q <= 0;
			best_q <= 0;
			done <= 0;
			symbol_out <= 0;
		end
		else if (init) begin
			running_q <= 0;
			tick_q <= 0;
			phase_q <= 0;
			frame_slot_q <= 0;
			frame_q <= 0;
			valid_pipe <= 0;
			peak_valid_q <= 0;
			done <= 0;
			best_q <= 0;
		end
		else begin
			if (accept)
				running_q <= 1;
			tick_q <= tick;
			if (tick_q && (prefix_phase_q == 15))
				frame_slot_q <= frame_slot_q + 1'b1;
			if (tick) begin
				phase_q <= phase_q + 1'b1;
				if (phase_q == 0)
					frame_q <= accept;
			end
			valid_pipe <= {valid_pipe[5:0], tick && real_beat};
			peak_valid_q <= valid_pipe[6];
			peak_phase_q <= phase_pipe[6];
			done <= 0;
			if (reduce_valid) begin
				best_q <= next_best;
				if (reduce_phase == 15) begin
					symbol_out <= next_best[7:0];
					done <= 1;
				end
			end
		end
	always @(posedge clk)
		if ((rst_n && !init) && start)
			;
	initial _sv2v_0 = 0;
endmodule
