// 迭代：20k LUT 版的同步采样存储映射到 BRAM。
// 迭代：AT10 三种稠密支撑复用已有位图，同半行连续写通过前递保持完整。
// 迭代：AT10 采样存储采用分布式 RAM，保持原读写地址和使能。
// hqc_sampler_fast.v
// 作用：按指定类型和权重消耗随机数据，生成并保存稀疏支撑索引。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 d1e8e13。

module hqc_sampler_fast (
	clk,
	rst_n,
	start,
	stype,
	weight,
	rand_data,
	rand_valid,
	rand_last,
	rand_ready,
	idx_re,
	idx_raddr_flat,
	idx_rdata_flat,
	idx_rvalid,
	rand_bytes_used,
	busy,
	final_idx_valid,
	support1_flush_committed,
	final_idx_addr,
	final_idx_data,
	dense_re,
	dense_addr,
	dense_data,
	dense_valid,
    scan_start, scan_valid, scan_index,
	done
);
	reg _sv2v_0;
	parameter signed [31:0] N = 17669;
	parameter signed [31:0] LOGN = 15;
	parameter signed [31:0] MAX_W = 75;
	parameter [0:0] RANGE_PIPELINE = 0;
	parameter [0:0] SUPPORT1_ONLY = 0;
	parameter [0:0] BITMAP = 1;
	parameter [0:0] SINGLE_INDEX_SCAN = 0;
    parameter SCAN_WRITES = 0;
    input wire scan_start, scan_valid;
    input wire [14:0] scan_index;
    wire scan_clear = SCAN_WRITES && scan_start;
    wire scan_write = SCAN_WRITES && scan_valid;
    input wire clk;
	input wire rst_n;
	input wire start;
	input wire [0:0] stype;
	input wire [6:0] weight;
	input wire [63:0] rand_data;
	input wire rand_valid;
	input wire rand_last;
	output reg rand_ready;
	input wire [3:0] idx_re;
	input wire [27:0] idx_raddr_flat;
	output reg [(4 * LOGN) - 1:0] idx_rdata_flat;
	output reg [3:0] idx_rvalid;
	output reg [15:0] rand_bytes_used;
	output wire busy;
	output wire final_idx_valid;
	output wire support1_flush_committed;
	output wire [6:0] final_idx_addr;
	output wire [LOGN - 1:0] final_idx_data;
	input wire dense_re;
	input wire [7:0] dense_addr;
	output wire [127:0] dense_data;
	output reg dense_valid;
	output wire done;
	localparam [23:0] REJECTION_LIMIT = 24'd16767881;
	localparam [15:0] N16 = N;
	reg [3:0] state_q;
	reg [6:0] weight_q;
	reg [6:0] accepted_count_q;
	reg [63:0] rand_word_q;
	reg [3:0] rand_byte_pos_q;
	reg rand_word_valid_q;
	reg rand_last_word_q;
	reg [7:0] stream_byte;
	reg need_random;
	wire rand_fire = rand_valid && rand_ready;
	localparam [0:0] S1_DIRECT_WORD = 1'b1;
	wire s1_get_fire = rand_word_valid_q || (S1_DIRECT_WORD && rand_fire);
	wire s1_assembly_slot;
	wire s1_assembly_fire = s1_assembly_slot && s1_get_fire;
	wire [3:0] s1_byte_pos = (!(!(!rand_word_valid_q)) ? 4'd0 : rand_byte_pos_q);
	reg [23:0] candidate_q;
	reg [1:0] candidate_byte_q;
	reg [14:0] reduce_rem_q;
	reg [2:0] reduce_group_q;
	reg [3:0] reduce_digits;
	reg [14:0] reduce_next;
	wire [14:0] reduce_result;
	reg [23:0] completed_candidate;
	reg candidate_complete;
	localparam [0:0] S1_EARLY_FOLD = 1'b1;
	initial if ((N != 17669) || (LOGN != 15))
		$error("Folded Support1 reduction requires HQC-1");
	hqc51_support1_fold_reduce u_fold_reduce(
		.clk(clk),
		.load((S1_EARLY_FOLD ? s1_assembly_fire && candidate_complete : (state_q == 4'd2) && (reduce_group_q == 3'd4))),
		.candidate((S1_EARLY_FOLD ? completed_candidate : candidate_q)),
		.residue(reduce_result)
	);
	reg [14:0] reduced_candidate_q;
	reg [3:0] bytes_next_pos;
	reg [1:0] bytes_take;
	reg s1_threshold_reject_q;
	wire s1_rejected = s1_threshold_reject_q;
	initial if (!BITMAP)
		$error("Fixed Support1 service requires bitmap duplicate checking");
	reg [23:0] candidate_chunk;
	reg [47:0] mul_acc_q;
	reg [47:0] mul_mcand_q;
	reg [15:0] mul_factor_q;
	reg [3:0] mul_step_q;
	reg [47:0] mul_term;
	reg [47:0] mul_sum;
	reg [47:0] mul_final_sum;
	reg [31:0] selected_u32;
	wire range_valid;
	wire [14:0] range_candidate;
	generate
		if (RANGE_PIPELINE && !SUPPORT1_ONLY) begin : g_range_pipeline
			hqc_fast_range_const u_range(
				.clk(clk),
				.rst_n(rst_n),
				.in_valid((state_q == 4'd6) && (rand_word_valid_q || rand_fire)),
				.random_word((rand_word_valid_q ? selected_u32 : rand_data[31:0])),
				.index(accepted_count_q),
				.out_valid(range_valid),
				.candidate(range_candidate)
			);
		end
		else begin : g_range_serial
			assign range_valid = 1'b0;
			assign range_candidate = 1'sb0;
		end
	endgenerate
	reg [6:0] fix_i_q;
	reg [14:0] fix_target_q;
	reg first_fix_scan_q;
	reg scan_decision_valid_q;
	reg scan_duplicate_q;
	reg scan_stop_q;
	reg [6:0] scan_base_q;
	localparam signed [31:0] SCAN_LANES = (BITMAP ? (SINGLE_INDEX_SCAN ? 1 : 4) : 14);
	wire [LOGN - 1:0] scan_rdata [0:SCAN_LANES - 1];
	reg scan_re;
	reg [6:0] scan_raddr [0:SCAN_LANES - 1];
	reg compare_duplicate;
	reg sample_we;
	reg [6:0] sample_waddr;
	reg [LOGN - 1:0] sample_wdata;
	reg mem_we_q;
	reg [6:0] mem_waddr_q;
	reg [LOGN - 1:0] mem_wdata_q;
	localparam signed [31:0] BITMAP_WORDS = (N + 63) / 64;
	reg bitmap_support1_mode_q;
	wire bitmap_support1_q = SUPPORT1_ONLY || bitmap_support1_mode_q;
	reg [LOGN - 1:0] bitmap_target_q;
	reg [127:0] bitmap_low_q;
	reg [BITMAP_WORDS - 1:0] bitmap_valid_q;
	reg bitmap_word_valid_q;
	wire [63:0] bitmap_rdata;
	wire bitmap_low = bitmap_target_q < 128;
	localparam [0:0] BITMAP_LOOKAHEAD = BITMAP;
	wire fix_query = BITMAP_LOOKAHEAD && (state_q == 4'd13);
	localparam [0:0] S1_QUERY_FOLD = 1'b1;
	initial if (!(BITMAP && S1_EARLY_FOLD))
		$error("Support1 query fold requires early fold and bitmap");
	wire s1_query_fold = (S1_QUERY_FOLD && (state_q == 4'd2)) && (reduce_group_q == 3'd5);
	wire [LOGN - 1:0] s1_query_addr = (s1_rejected ? {15 {1'sb0}} : reduce_result);
	wire bitmap_query = ((state_q == 4'd14) || fix_query) || s1_query_fold;
	wire [LOGN - 1:0] bitmap_query_target = (s1_query_fold ? s1_query_addr : (fix_query ? scan_rdata[0] : bitmap_target_q));
	wire bitmap_query_high = bitmap_query_target >= 128;
	wire bitmap_low_hit;
	wire bitmap_hit = (bitmap_low ? bitmap_low_hit : bitmap_word_valid_q && bitmap_rdata[bitmap_target_q[5:0]]);
	wire bitmap_accept = (state_q == 4'd15) && (!bitmap_support1_q || (!bitmap_hit && !s1_rejected));
	localparam [0:0] S1_COMMIT_OVERLAP = 1'b1;
	wire s1_last_commit = (bitmap_accept && bitmap_support1_q) && (accepted_count_q == (weight_q - 1'b1));
	assign s1_assembly_slot = (state_q == 4'd1) || (((S1_COMMIT_OVERLAP && (state_q == 4'd15)) && bitmap_support1_q) && !s1_last_commit);
	assign final_idx_valid = BITMAP && bitmap_accept;
	assign support1_flush_committed = (BITMAP && bitmap_support1_q) && (state_q == 4'd11);
	assign final_idx_addr = sample_waddr;
	assign final_idx_data = sample_wdata;
	function automatic [LOGN - 1:0] sv2v_cast_0FCEB;
		input reg [LOGN - 1:0] inp;
		sv2v_cast_0FCEB = inp;
	endfunction
	wire [LOGN - 1:0] bitmap_chosen = (!bitmap_support1_q && bitmap_hit ? sv2v_cast_0FCEB(fix_i_q) : bitmap_target_q);
	wire bitmap_high_write = bitmap_accept && (bitmap_chosen >= 128);
	assign bitmap_low_hit = bitmap_low_q[bitmap_target_q[6:0]];
	generate
		if (BITMAP) begin : g_bitmap
			localparam signed [31:0] ROWS = (N + 127) / 128;
			wire query = bitmap_query && bitmap_query_high;
			reg query_half_q;
			reg dense_low_q;
			wire [63:0] bank_data [0:1];
			wire [63:0] dense_half [0:1];
			assign bitmap_rdata = bank_data[query_half_q];
			assign dense_data = (dense_low_q ? bitmap_low_q : {dense_half[1], dense_half[0]});
			always @(posedge clk) begin
				dense_valid <= rst_n && dense_re;
				if (dense_re)
					dense_low_q <= dense_addr == 0;
				if (query)
					query_half_q <= bitmap_query_target[6];
				if (rst_n && dense_re)
					;
			end
			genvar _gv_b_1;
			for (_gv_b_1 = 0; _gv_b_1 < 2; _gv_b_1 = _gv_b_1 + 1) begin : g_half
				localparam b = _gv_b_1;
				localparam [0:0] HALF = b != 0;
				(* ram_style = "block" *) reg [63:0] words [0:ROWS - 1];
				reg [63:0] ram_read, forwarded; reg use_forward; wire [63:0] rdata_q = use_forward ? forwarded : ram_read;
				reg row_valid_q;
				wire [8:0] dense_tag = {dense_addr, HALF};
				assign bank_data[b] = rdata_q;
				assign dense_half[b] = (row_valid_q ? rdata_q : 64'd0);
				wire scan_read = scan_write && scan_index >= 128 && scan_index[6] == HALF;
                reg scan_pending, scan_present;
                reg [7:0] scan_row;
                reg [5:0] scan_bit;
                wire [63:0] scan_word = (scan_present ? rdata_q : 64'd0) | (64'd1 << scan_bit);
                wire [7:0] read_row = scan_read ? scan_index[14:7] :
                                      dense_re ? dense_addr : bitmap_query_target[LOGN-1:7];
                wire [7:0] write_row = scan_pending ? scan_row : bitmap_target_q[LOGN-1:7];
                wire forward = scan_pending && scan_row == scan_index[14:7];
                always @(posedge clk) begin
                    scan_pending <= rst_n && scan_read;
                    if (scan_read) begin
                        scan_row <= scan_index[14:7];
                        scan_bit <= scan_index[5:0];
                        scan_present <= bitmap_valid_q[scan_index[14:6]] || forward;
                    end
                end
                wire local_we = (((state_q == 4'd15) && !bitmap_low) && (bitmap_target_q[6] == HALF)) && !(bitmap_word_valid_q && rdata_q[bitmap_target_q[5:0]]);
				wire [63:0] local_word = (bitmap_word_valid_q ? rdata_q : 64'd0) | (64'd1 << bitmap_target_q[5:0]);
				always @(posedge clk)
					if (rst_n) begin
						if (local_we)
							;
					end
				always @(posedge clk) begin
					if (scan_read || dense_re || (query && bitmap_query_target[6] == HALF))
                            begin ram_read <= words[read_row]; use_forward <= scan_read && forward; if(scan_read && forward) forwarded <= scan_word; end
                        if (dense_re)
						row_valid_q <= (dense_tag < BITMAP_WORDS) && bitmap_valid_q[dense_tag];
					if (scan_pending || local_we)
                            words[write_row] <= scan_pending ? scan_word : local_word;
				end
			end
			always @(posedge clk)
				if (!rst_n || scan_clear || ((state_q == 4'd0) && start)) begin
                    bitmap_valid_q <= 1'sb0;
					bitmap_low_q <= 1'sb0;
					bitmap_word_valid_q <= 1'b0;
				end
				else begin
					if (bitmap_query)
						bitmap_word_valid_q <= bitmap_valid_q[bitmap_query_target[LOGN - 1:6]];
					if (scan_write && scan_index < 128)
                        bitmap_low_q[scan_index[6:0]] <= 1'b1;
                    else if (bitmap_accept && (bitmap_chosen < 128))
						bitmap_low_q[bitmap_chosen[6:0]] <= 1'b1;
					if (scan_write && scan_index >= 128)
                        bitmap_valid_q[scan_index[14:6]] <= 1'b1;
                    else if (bitmap_high_write)
						bitmap_valid_q[bitmap_chosen[LOGN - 1:6]] <= 1'b1;
				end
		end
		else begin : g_no_bitmap
			assign dense_data = 1'sb0;
			wire [1:1] sv2v_tmp_A702E;
			assign sv2v_tmp_A702E = 1'b0;
			always @(*) dense_valid = sv2v_tmp_A702E;
			assign bitmap_rdata = 1'sb0;
			wire [BITMAP_WORDS:1] sv2v_tmp_B794D;
			assign sv2v_tmp_B794D = 1'sb0;
			always @(*) bitmap_valid_q = sv2v_tmp_B794D;
			wire [128:1] sv2v_tmp_1E07D;
			assign sv2v_tmp_1E07D = 1'sb0;
			always @(*) bitmap_low_q = sv2v_tmp_1E07D;
			wire [1:1] sv2v_tmp_8FB53;
			assign sv2v_tmp_8FB53 = 1'b0;
			always @(*) bitmap_word_valid_q = sv2v_tmp_8FB53;
		end
	endgenerate
	function automatic [14:0] reduce_radix4_two;
		input reg [14:0] remainder;
		input reg [3:0] digits;
		reg [16:0] value;
		begin
			value = remainder;
			begin : sv2v_autoblock_1
				reg signed [31:0] digit_i;
				for (digit_i = 1; digit_i >= 0; digit_i = digit_i - 1)
					begin
						value = (value << 2) + digits[2 * digit_i+:2];
						if (value >= (3 * N))
							value = value - (3 * N);
						else if (value >= (2 * N))
							value = value - (2 * N);
						else if (value >= N)
							value = value - N;
					end
			end
			reduce_radix4_two = value[14:0];
		end
	endfunction
	function automatic [47:0] times_nibble;
		input reg [47:0] value;
		input reg [3:0] nibble;
		case (nibble)
			4'd0: times_nibble = 1'sb0;
			4'd1: times_nibble = value;
			4'd2: times_nibble = value << 1;
			4'd3: times_nibble = (value << 1) + value;
			4'd4: times_nibble = value << 2;
			4'd5: times_nibble = (value << 2) + value;
			4'd6: times_nibble = (value << 2) + (value << 1);
			4'd7: times_nibble = (value << 3) - value;
			4'd8: times_nibble = value << 3;
			4'd9: times_nibble = (value << 3) + value;
			4'd10: times_nibble = (value << 3) + (value << 1);
			4'd11: times_nibble = ((value << 3) + (value << 1)) + value;
			4'd12: times_nibble = (value << 3) + (value << 2);
			4'd13: times_nibble = ((value << 4) - (value << 1)) - value;
			4'd14: times_nibble = (value << 4) - (value << 1);
			default: times_nibble = (value << 4) - value;
		endcase
	endfunction
	function automatic [23:0] sv2v_cast_24;
		input reg [23:0] inp;
		sv2v_cast_24 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		case (rand_byte_pos_q[2:0])
			3'd0: stream_byte = rand_word_q[7:0];
			3'd1: stream_byte = rand_word_q[15:8];
			3'd2: stream_byte = rand_word_q[23:16];
			3'd3: stream_byte = rand_word_q[31:24];
			3'd4: stream_byte = rand_word_q[39:32];
			3'd5: stream_byte = rand_word_q[47:40];
			3'd6: stream_byte = rand_word_q[55:48];
			default: stream_byte = rand_word_q[63:56];
		endcase
		reduce_digits = candidate_q[23:20];
		reduce_next = reduce_radix4_two(reduce_rem_q, reduce_digits);
		candidate_chunk = (!(!(!rand_word_valid_q)) ? rand_data[23:0] : sv2v_cast_24(rand_word_q >> (8 * s1_byte_pos[2:0])));
		bytes_take = 2'd3 - candidate_byte_q;
		if (s1_byte_pos == 4'd7)
			bytes_take = 2'd1;
		else if ((s1_byte_pos == 4'd6) && (bytes_take == 2'd3))
			bytes_take = 2'd2;
		case (candidate_byte_q)
			2'd0: completed_candidate = candidate_chunk;
			2'd1: completed_candidate = {candidate_chunk[15:0], candidate_q[7:0]};
			default: completed_candidate = {candidate_chunk[7:0], candidate_q[15:0]};
		endcase
		bytes_next_pos = s1_byte_pos + {2'b00, bytes_take};
		candidate_complete = (candidate_byte_q + bytes_take) == 2'd3;
		selected_u32 = (rand_byte_pos_q == 0 ? rand_word_q[31:0] : rand_word_q[63:32]);
		mul_term = times_nibble(mul_mcand_q, mul_factor_q[3:0]);
		mul_sum = mul_acc_q + mul_term;
		mul_final_sum = mul_acc_q + (mul_mcand_q << 2);
		need_random = s1_assembly_slot || (!SUPPORT1_ONLY && (state_q == 4'd6));
		rand_ready = (need_random && !rand_word_valid_q) && !rand_last_word_q;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		compare_duplicate = 1'b0;
		begin : sv2v_autoblock_2
			reg signed [31:0] lane;
			for (lane = 0; lane < SCAN_LANES; lane = lane + 1)
				begin
					if (((state_q == 4'd4) && ((scan_base_q + lane) < accepted_count_q)) && (scan_rdata[lane] == reduced_candidate_q))
						compare_duplicate = 1'b1;
					if ((((state_q == 4'd9) && !first_fix_scan_q) && ((scan_base_q + lane) < weight_q)) && (scan_rdata[lane] == fix_target_q))
						compare_duplicate = 1'b1;
					if (((((state_q == 4'd9) && first_fix_scan_q) && (lane > 0)) && (((scan_base_q + lane) - 1) < weight_q)) && (scan_rdata[lane] == scan_rdata[0]))
						compare_duplicate = 1'b1;
				end
		end
		sample_we = 1'b0;
		sample_waddr = 1'sb0;
		sample_wdata = 1'sb0;
		if (BITMAP && bitmap_accept) begin
			sample_we = 1'b1;
			sample_waddr = (bitmap_support1_q ? accepted_count_q : fix_i_q);
			sample_wdata = bitmap_chosen;
		end
		else if ((((state_q == 4'd4) && scan_decision_valid_q) && scan_stop_q) && !scan_duplicate_q) begin
			sample_we = 1'b1;
			sample_waddr = accepted_count_q;
			sample_wdata = reduced_candidate_q;
		end
		else if ((!SUPPORT1_ONLY && (state_q == 4'd7)) && (RANGE_PIPELINE ? range_valid : mul_step_q == 4'd3)) begin
			sample_we = 1'b1;
			sample_waddr = accepted_count_q;
			sample_wdata = (RANGE_PIPELINE ? range_candidate : accepted_count_q + mul_final_sum[47:32]);
		end
		else if ((((state_q == 4'd9) && scan_decision_valid_q) && scan_stop_q) && scan_duplicate_q) begin
			sample_we = 1'b1;
			sample_waddr = fix_i_q;
			sample_wdata = fix_i_q;
		end
		scan_re = 1'b0;
		begin : sv2v_autoblock_3
			reg signed [31:0] lane;
			for (lane = 0; lane < SCAN_LANES; lane = lane + 1)
				scan_raddr[lane] = 1'sb0;
		end
		if (!busy && (idx_re != 0)) begin
			scan_re = 1'b1;
			begin : sv2v_autoblock_4
				reg signed [31:0] lane;
				for (lane = 0; (lane < 4) && (lane < SCAN_LANES); lane = lane + 1)
					scan_raddr[lane] = idx_raddr_flat[lane * 7+:7];
			end
		end
		else if (((BITMAP_LOOKAHEAD && (state_q == 4'd15)) && !bitmap_support1_q) && (fix_i_q != 0)) begin
			scan_re = 1'b1;
			scan_raddr[0] = fix_i_q - 1'b1;
		end
		else if (BITMAP && (state_q == 4'd8)) begin
			scan_re = 1'b1;
			scan_raddr[0] = fix_i_q;
		end
		else if (!BITMAP && (state_q == 4'd8)) begin
			scan_re = 1'b1;
			scan_raddr[0] = fix_i_q;
			begin : sv2v_autoblock_5
				reg signed [31:0] lane;
				for (lane = 1; lane < SCAN_LANES; lane = lane + 1)
					scan_raddr[lane] = fix_i_q + lane;
			end
		end
		else if (!BITMAP && ((state_q == 4'd3) || (state_q == 4'd4))) begin
			scan_re = 1'b1;
			begin : sv2v_autoblock_6
				reg signed [31:0] lane;
				for (lane = 0; lane < SCAN_LANES; lane = lane + 1)
					scan_raddr[lane] = (state_q == 4'd3 ? lane : (scan_base_q + SCAN_LANES) + lane);
			end
		end
		else if (!BITMAP && (state_q == 4'd9)) begin
			scan_re = 1'b1;
			begin : sv2v_autoblock_7
				reg signed [31:0] lane;
				for (lane = 0; lane < SCAN_LANES; lane = lane + 1)
					scan_raddr[lane] = (scan_base_q + (first_fix_scan_q ? SCAN_LANES - 1 : SCAN_LANES)) + lane;
			end
		end
	end
	genvar _gv_lane_3;
	generate
		for (_gv_lane_3 = 0; _gv_lane_3 < SCAN_LANES; _gv_lane_3 = _gv_lane_3 + 1) begin : g_scan_read_banks
			localparam lane = _gv_lane_3;
			hqc_sampler_idx_ram #(.DATA_W(LOGN)) u_mem(
				.clk(clk),
				.we(mem_we_q),
				.waddr(mem_waddr_q),
				.wdata(mem_wdata_q),
				.re(scan_re),
				.raddr(scan_raddr[lane]),
				.rdata(scan_rdata[lane])
			);
		end
		if (SINGLE_INDEX_SCAN) begin : g_single_scan
			wire [4 * LOGN:1] sv2v_tmp_3974A;
			assign sv2v_tmp_3974A = {{3 * LOGN {1'b0}}, scan_rdata[0]};
			always @(*) idx_rdata_flat = sv2v_tmp_3974A;
			initial $display("SINGLE SAMPLER INDEX SCAN ACTIVE");
			always @(posedge clk)
				if (rst_n)
					;
		end
		else begin : g_scan_outputs
			always @(*) begin : sv2v_autoblock_8
				reg signed [31:0] lane;
				if (_sv2v_0)
					;
				for (lane = 0; lane < 4; lane = lane + 1)
					idx_rdata_flat[lane * LOGN+:LOGN] = scan_rdata[lane];
			end
		end
	endgenerate
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			idx_rvalid <= 1'sb0;
			mem_we_q <= 1'b0;
		end
		else begin
			idx_rvalid <= (idx_re & {4 {!busy}}) & (SINGLE_INDEX_SCAN ? 4'b0001 : 4'b1111);
			mem_we_q <= sample_we;
		end
	always @(posedge clk) begin
		if (sample_we) begin
			mem_waddr_q <= sample_waddr;
			mem_wdata_q <= sample_wdata;
		end
		if ((state_q == 4'd9) && first_fix_scan_q)
			fix_target_q <= scan_rdata[0];
	end
	assign done = state_q == 4'd12;
	assign busy = (state_q != 4'd0) && (state_q != 4'd12);
	function automatic [15:0] sv2v_cast_16;
		input reg [15:0] inp;
		sv2v_cast_16 = inp;
	endfunction
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state_q <= 4'd0;
			weight_q <= 1'sb0;
			accepted_count_q <= 1'sb0;
			rand_word_q <= 1'sb0;
			rand_byte_pos_q <= 1'sb0;
			rand_word_valid_q <= 1'b0;
			rand_last_word_q <= 1'b0;
			rand_bytes_used <= 1'sb0;
			candidate_q <= 1'sb0;
			candidate_byte_q <= 1'sb0;
			s1_threshold_reject_q <= 1'b0;
			reduce_rem_q <= 1'sb0;
			reduce_group_q <= 1'sb0;
			reduced_candidate_q <= 1'sb0;
			mul_acc_q <= 1'sb0;
			mul_mcand_q <= 1'sb0;
			mul_factor_q <= 1'sb0;
			mul_step_q <= 1'sb0;
			fix_i_q <= 1'sb0;
			first_fix_scan_q <= 1'b0;
			scan_decision_valid_q <= 1'b0;
			scan_duplicate_q <= 1'b0;
			scan_stop_q <= 1'b0;
			scan_base_q <= 1'sb0;
			bitmap_support1_mode_q <= 1'b0;
			bitmap_target_q <= 1'sb0;
		end
		else begin
			if (rand_fire) begin
				rand_word_q <= rand_data;
				rand_byte_pos_q <= 1'sb0;
				rand_word_valid_q <= 1'b1;
				rand_last_word_q <= rand_last;
			end
			(* full_case, parallel_case *)
			case (state_q)
				4'd0:
					if (start) begin
						bitmap_support1_mode_q <= stype == 1'd0;
						weight_q <= weight;
						accepted_count_q <= 1'sb0;
						rand_word_valid_q <= 1'b0;
						rand_last_word_q <= 1'b0;
						rand_bytes_used <= 1'sb0;
						candidate_byte_q <= 1'sb0;
						state_q <= (SUPPORT1_ONLY || (stype == 1'd0) ? 4'd1 : 4'd6);
					end
				4'd1, 4'd15: begin
					if (state_q == 4'd15) begin
						if (bitmap_support1_q) begin
							if (s1_last_commit)
								state_q <= 4'd11;
							else begin
								if (bitmap_accept)
									accepted_count_q <= accepted_count_q + 1'b1;
								state_q <= 4'd1;
							end
						end
						else if (fix_i_q == 0)
							state_q <= 4'd11;
						else begin
							fix_i_q <= fix_i_q - 1'b1;
							state_q <= (BITMAP_LOOKAHEAD ? 4'd13 : 4'd8);
						end
					end
					if (s1_assembly_fire) begin
						rand_bytes_used <= rand_bytes_used + sv2v_cast_16(bytes_take);
						if (bytes_next_pos == 4'd8) begin
							rand_byte_pos_q <= 1'sb0;
							rand_word_valid_q <= 1'b0;
						end
						else
							rand_byte_pos_q <= bytes_next_pos;
						candidate_q <= completed_candidate;
						if (candidate_complete) begin
							candidate_q <= completed_candidate;
							candidate_byte_q <= 1'sb0;
							s1_threshold_reject_q <= completed_candidate >= REJECTION_LIMIT;
							reduce_group_q <= (S1_EARLY_FOLD ? 3'd5 : 3'd4);
							state_q <= 4'd2;
						end
						else
							candidate_byte_q <= candidate_byte_q + bytes_take;
					end
				end
				4'd2:
					if (reduce_group_q == 3'd5) begin
						reduced_candidate_q <= reduce_result;
						scan_base_q <= 1'sb0;
						if (BITMAP) begin
							bitmap_target_q <= s1_query_addr;
							state_q <= (S1_QUERY_FOLD ? 4'd15 : 4'd14);
						end
						else
							state_q <= 4'd3;
					end
					else
						reduce_group_q <= reduce_group_q + 1'b1;
				4'd3: begin
					scan_base_q <= 1'sb0;
					scan_decision_valid_q <= 1'b0;
					state_q <= 4'd4;
				end
				4'd4: begin
					scan_decision_valid_q <= 1'b1;
					scan_duplicate_q <= compare_duplicate;
					scan_stop_q <= compare_duplicate || ((scan_base_q + SCAN_LANES) >= accepted_count_q);
					scan_base_q <= scan_base_q + SCAN_LANES;
					if (scan_decision_valid_q && scan_stop_q) begin
						scan_decision_valid_q <= 1'b0;
						if (scan_duplicate_q)
							state_q <= 4'd1;
						else if (accepted_count_q == (weight_q - 1'b1))
							state_q <= 4'd11;
						else begin
							accepted_count_q <= accepted_count_q + 1'b1;
							state_q <= 4'd1;
						end
					end
				end
				4'd5: state_q <= 4'd1;
				4'd6:
					if (!rand_word_valid_q && rand_fire) begin
						mul_acc_q <= 1'sb0;
						mul_mcand_q <= {16'd0, rand_data[31:0]};
						mul_factor_q <= N16 - accepted_count_q;
						mul_step_q <= 1'sb0;
						rand_bytes_used <= rand_bytes_used + 4;
						rand_word_q <= rand_data;
						rand_byte_pos_q <= 4'd4;
						rand_word_valid_q <= 1'b1;
						state_q <= 4'd7;
					end
					else if (rand_word_valid_q) begin
						mul_acc_q <= 1'sb0;
						mul_mcand_q <= {16'd0, selected_u32};
						mul_factor_q <= N16 - accepted_count_q;
						mul_step_q <= 1'sb0;
						rand_bytes_used <= rand_bytes_used + 4;
						if (rand_byte_pos_q == 0)
							rand_byte_pos_q <= 4'd4;
						else begin
							rand_byte_pos_q <= 1'sb0;
							rand_word_valid_q <= 1'b0;
						end
						state_q <= 4'd7;
					end
				4'd7: begin
					mul_acc_q <= mul_sum;
					mul_mcand_q <= mul_mcand_q << 4;
					mul_factor_q <= mul_factor_q >> 4;
					if ((RANGE_PIPELINE ? range_valid : mul_step_q == 4'd3)) begin
						if (accepted_count_q == (weight_q - 1'b1)) begin
							if (BITMAP) begin
								fix_i_q <= weight_q - 1'b1;
								state_q <= 4'd10;
							end
							else if (weight_q <= 1)
								state_q <= 4'd11;
							else begin
								fix_i_q <= weight_q - 2;
								state_q <= 4'd8;
							end
						end
						else begin
							accepted_count_q <= accepted_count_q + 1'b1;
							state_q <= 4'd6;
						end
					end
					else
						mul_step_q <= mul_step_q + 1'b1;
				end
				4'd8: begin
					scan_base_q <= fix_i_q + 1'b1;
					first_fix_scan_q <= 1'b1;
					scan_decision_valid_q <= 1'b0;
					state_q <= (BITMAP ? 4'd13 : 4'd9);
				end
				4'd9: begin
					scan_decision_valid_q <= 1'b1;
					scan_duplicate_q <= compare_duplicate;
					scan_stop_q <= (compare_duplicate || (first_fix_scan_q && (((scan_base_q + SCAN_LANES) - 1) >= weight_q))) || (!first_fix_scan_q && ((scan_base_q + SCAN_LANES) >= weight_q));
					scan_base_q <= scan_base_q + (first_fix_scan_q ? SCAN_LANES - 1 : SCAN_LANES);
					first_fix_scan_q <= 1'b0;
					if (scan_decision_valid_q && scan_stop_q) begin
						scan_decision_valid_q <= 1'b0;
						if (fix_i_q == 0)
							state_q <= 4'd11;
						else begin
							fix_i_q <= fix_i_q - 1'b1;
							state_q <= 4'd8;
						end
					end
				end
				4'd10: state_q <= 4'd8;
				4'd13: begin
					bitmap_target_q <= scan_rdata[0];
					state_q <= (BITMAP_LOOKAHEAD ? 4'd15 : 4'd14);
				end
				4'd14: state_q <= 4'd15;
				4'd11: state_q <= 4'd12;
				4'd12: state_q <= 4'd0;
				default: state_q <= 4'd0;
			endcase
		end
	initial _sv2v_0 = 0;
endmodule
