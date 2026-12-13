// hqc_sparse_mul_b128_l8.v
// 作用：按稀疏索引循环移位并异或累加稠密多项式，采用八路 128 位数据通路。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 9c063ac。

(* use_dsp = "no" *) module hqc_sparse_mul_b128_l8 (
	clk,
	rst_n,
	start,
	weight,
	window_we, window_wa, window_wslot, window_rslot, window_wdata, window_ct_ready, window_key_ready,
	idx_re,
	idx_group,
	idx_rdata,
	idx_rvalid,
	src_re,
	src_row,
	src_rdata,
	src_rvalid,
	result_we,
	result_waddr,
	result_wdata,
	result_preview_valid,
	result_preview_addr,
	stream_result,
	product_re,
	product_we,
	product_raddr,
	product_waddr,
	product_wdata,
	product_rvalid,
	product_rdata,
	busy,
	done
);
	reg _sv2v_0;
	parameter signed [31:0] N = 17669;
	parameter signed [31:0] B = 128;
	parameter signed [31:0] WORDS = 139;
	parameter signed [31:0] LOGN = 15;
	parameter signed [31:0] MAX_W = 75;
	parameter signed [31:0] BANKS = 8;
	parameter [0:0] WINDOW_MODE = 0;
	parameter signed [31:0] READ_AHEAD = 0;
	parameter [0:0] RESIDENT_PRODUCT = 0;
	parameter [0:0] STREAM_RESULT_PORT = 0;
	parameter [0:0] BRAM_ACCUM = 0;
	parameter [0:0] SHARED_FUNNEL = 1;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [6:0] weight;
    input wire window_we;
    input wire [7:0] window_wa;
    input wire [1:0] window_wslot, window_rslot;
    input wire [127:0] window_wdata;
    output wire window_ct_ready, window_key_ready;
    reg [2:0] window_cooldown;
    reg [1:0] last_window_slot;
    reg last_window_end;
    always @(posedge clk) begin
        if(!rst_n) window_cooldown <= 0;
        else if(window_we) begin
            window_cooldown <= 7;
            last_window_slot <= window_wslot;
            last_window_end <= window_wa==138;
        end else if(window_cooldown!=0) window_cooldown <= window_cooldown-1'b1;
    end
    assign window_ct_ready = window_cooldown==0 || (!last_window_end && last_window_slot==1);
    assign window_key_ready = window_cooldown==0 || (!last_window_end && last_window_slot==2);

    wire [127:0] prepared_data [0:7];

	output reg idx_re;
	output reg [3:0] idx_group;
	input wire [(BANKS * LOGN) - 1:0] idx_rdata;
	input wire [BANKS - 1:0] idx_rvalid;
	output reg [BANKS - 1:0] src_re;
	output wire [(BANKS * 6) - 1:0] src_row;
	input wire [(BANKS * B) - 1:0] src_rdata;
	input wire [BANKS - 1:0] src_rvalid;
	output reg result_we;
	output reg [7:0] result_waddr;
	output reg [B - 1:0] result_wdata;
	output wire result_preview_valid;
	output wire [7:0] result_preview_addr;
	input wire stream_result;
	input wire product_re;
	input wire product_we;
	input wire [7:0] product_raddr;
	input wire [7:0] product_waddr;
	input wire [B - 1:0] product_wdata;
	output wire product_rvalid;
	output wire [B - 1:0] product_rdata;
	output reg busy;
	output reg done;
	localparam [B - 1:0] LAST_MASK = {{B - 5 {1'b0}}, 5'b11111};
	localparam [0:0] RETIRE_WINDOW = WINDOW_MODE && !BRAM_ACCUM;
	localparam [0:0] RETIRE_MASK = 0;
	reg [3:0] state;
	reg [6:0] weight_q;
	reg [3:0] group_q;
	reg [3:0] group_count_q;
	reg [7:0] age_q;
	reg lane_active_q [0:BANKS - 1];
	reg lane_injected_q [0:BANKS - 1];
	reg [8:0] lane_base_q [0:BANKS - 1];
	reg [6:0] lane_fine_q [0:BANKS - 1];
	reg [2:0] lane_delay_q [0:BANKS - 1];
	reg inject_fire [0:BANKS - 1];
	reg prefetch_requested_q;
	reg prefetch_valid_q;
	reg [LOGN - 1:0] prefetch_idx_q [0:BANKS - 1];
	reg payload_valid_q [0:BANKS - 1];
	reg [(38 + B) + 9:0] payload_q [0:BANKS - 1];
	reg [(38 + B) + 9:0] response_token [0:BANKS - 1];
	wire response_valid [0:BANKS - 1];
	reg selected_valid [0:BANKS - 1];
	reg selected_read [0:BANKS - 1];
	reg selected_synth [0:BANKS - 1];
	reg selected_tail_read [0:BANKS - 1];
	reg [2:0] selected_hops [0:BANKS - 1];
	reg [7:0] selected_source_word [0:BANKS - 1];
	reg [8:0] selected_logical_word [0:BANKS - 1];
	reg [7:0] selected_stream_count [0:BANKS - 1];
	reg [6:0] selected_fine [0:BANKS - 1];
	reg [B - 1:0] selected_low_logical [0:BANKS - 1];
	reg [4:0] selected_tail5 [0:BANKS - 1];
	reg [4:0] selected_previous_top5 [0:BANKS - 1];
	reg request_collision;
	reg response_logical_valid [0:BANKS - 1];
	reg [B - 1:0] response_logical_data [0:BANKS - 1];
	reg contribution_valid [0:BANKS - 1];
	reg [7:0] contribution_addr [0:BANKS - 1];
	reg [B - 1:0] contribution_data [0:BANKS - 1];
	reg [BANKS - 1:0] contribution_valid_vec;
	wire [BANKS - 1:0] partial_write_event;
	reg [10:0] contribution_count_q;
	reg [10:0] partial_write_count_q;
	reg [10:0] expected_contributions_q;
	reg [3:0] contribution_increment;
	reg [3:0] partial_write_increment;
	reg merge_re;
	reg [7:0] merge_issue_addr_q;
	reg [7:0] merge_response_addr_q;
	reg merge_response_valid;
	wire [B - 1:0] merge_rdata [0:BANKS - 1];
	wire [BANKS - 1:0] merge_rvalid;
	reg [B - 1:0] merged_data;
	localparam signed [31:0] RETIRE_DELAY = 16 + READ_AHEAD;
	localparam signed [31:0] WINDOW_SLOTS = 16;
	localparam signed [31:0] WINDOW_ADDR_W = 4;
	localparam [0:0] EARLY_GROUP = 1;
	localparam [0:0] FIXED_HANDOFF = EARLY_GROUP && RETIRE_WINDOW;
	localparam signed [31:0] GROUP_STRIDE = 153;
	localparam signed [31:0] OLD_TAIL = (WORDS + RETIRE_DELAY) - GROUP_STRIDE;
	reg [7:0] window_cycle_q;
	reg early_started_q;
	wire early_tail = (EARLY_GROUP && early_started_q) && (window_cycle_q < OLD_TAIL);
	wire early_issue = (((EARLY_GROUP && (state == 4'd3)) && (window_cycle_q == 152)) && ((group_q + 1'b1) < group_count_q)) && prefetch_valid_q;
	wire window_retire = (RETIRE_WINDOW && (state == 4'd3)) && (early_tail || ((window_cycle_q >= RETIRE_DELAY) && (window_cycle_q < (WORDS + RETIRE_DELAY))));
	function automatic signed [7:0] sv2v_cast_8_signed;
		input reg signed [7:0] inp;
		sv2v_cast_8_signed = inp;
	endfunction
	wire [7:0] window_retire_addr = (early_tail ? sv2v_cast_8_signed(GROUP_STRIDE - RETIRE_DELAY) + {6'd0, window_cycle_q[1:0]} : window_cycle_q - RETIRE_DELAY);
	wire window_group_done = window_cycle_q >= ((WORDS + RETIRE_DELAY) + 2);
	wire counted_group_done = ((expected_contributions_q != 0) && (!RETIRE_WINDOW || window_group_done)) && ((partial_write_count_q + partial_write_increment) == expected_contributions_q);
	wire group_handoff = early_issue || (FIXED_HANDOFF ? window_group_done : counted_group_done);
	localparam signed [31:0] PREVIEW_START = RETIRE_DELAY - 3;
	assign result_preview_valid = ((((STREAM_RESULT_PORT && RETIRE_WINDOW) && (state == 4'd3)) && ((group_q + 1'b1) == group_count_q)) && (window_cycle_q >= PREVIEW_START)) && (window_cycle_q < (WORDS + PREVIEW_START));
	assign result_preview_addr = window_cycle_q - sv2v_cast_8_signed(PREVIEW_START);
	wire window_output_valid;
	wire [7:0] window_output_addr;
	wire [B - 1:0] window_output_data;
	function automatic [4:0] wrap_class;
		input reg [8:0] word;
		wrap_class = {word < 32'sd138, word >= 32'sd138, (word >= 32'sd138) && (word < 32'sd276), word == 32'sd138, word > 32'sd138};
	endfunction
	wire [4:0] response_wrap [0:BANKS - 1];
	wire [6:0] response_phase [0:BANKS - 1];
	genvar _gv_b_3;
	generate
		for (_gv_b_3 = 0; _gv_b_3 < BANKS; _gv_b_3 = _gv_b_3 + 1) begin : g_response
			localparam b = _gv_b_3;
			if (READ_AHEAD) begin : g_ahead
				localparam signed [31:0] PREV = ((b + BANKS) - 1) % BANKS;
				reg [(38 + B) + 9:0] meta_q [0:READ_AHEAD - 1];
				reg [READ_AHEAD - 1:0] valid_q;
				reg [B - 1:0] low_q;
				reg [4:0] tail_q;
				reg [4:0] top_q;
				reg [6:0] phase_q [0:READ_AHEAD - 1];
				always @(posedge clk) begin
					if (payload_valid_q[b])
						phase_q[0] <= payload_q[b][7 + (B + 9)-:((7 + (B + 9)) >= (B + 10) ? ((7 + (B + 9)) - (B + 10)) + 1 : ((B + 10) - (7 + (B + 9))) + 1)] - ((payload_q[b][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] >= 138) && !payload_q[b][37 + (B + 9)] ? 7'd5 : 7'd0);
					begin : sv2v_autoblock_1
						reg signed [31:0] d;
						for (d = 1; d < READ_AHEAD; d = d + 1)
							if (valid_q[d - 1])
								phase_q[d] <= phase_q[d - 1];
					end
				end
				assign response_phase[b] = phase_q[READ_AHEAD - 1];
                wire [7:0] high_addr = meta_q[0][B+34+:8];
                wire [7:0] base_addr = high_addr - 1'b1;
                if(b!=0) hqc_window_slot_bank #(.BANK(PREV)) u_prepared(
                    .clk(clk), .rst_n(rst_n), .we(window_we), .wa(window_wa),
                    .ws(window_wslot), .rs(window_rslot), .wd(window_wdata),
                    .row(base_addr[7:3]), .offset(phase_q[0]), .value(prepared_data[b]));

				reg [4:0] wrap_q [0:READ_AHEAD - 1];
				always @(posedge clk) begin
					if (payload_valid_q[b])
						wrap_q[0] <= wrap_class(payload_q[b][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)]);
					begin : sv2v_autoblock_2
						reg signed [31:0] d;
						for (d = 1; d < READ_AHEAD; d = d + 1)
							if (valid_q[d - 1])
								wrap_q[d] <= wrap_q[d - 1];
					end
				end
				assign response_wrap[b] = wrap_q[READ_AHEAD - 1];
				always @(posedge clk)
					if (rst_n && response_valid[b])
						;
				always @(posedge clk or negedge rst_n)
					if (!rst_n)
						valid_q <= 1'sb0;
					else begin
						valid_q[0] <= payload_valid_q[b];
						begin : sv2v_autoblock_3
							reg signed [31:0] d;
							for (d = 1; d < READ_AHEAD; d = d + 1)
								valid_q[d] <= valid_q[d - 1];
						end
					end
				always @(posedge clk) begin
					if (payload_valid_q[b])
						meta_q[0] <= payload_q[b];
					begin : sv2v_autoblock_4
						reg signed [31:0] d;
						for (d = 1; d < READ_AHEAD; d = d + 1)
							if (valid_q[d - 1])
								meta_q[d] <= meta_q[d - 1];
					end
					if (response_valid[PREV]) begin
						if (response_token[PREV][37 + (B + 9)] && src_rvalid[PREV])
							tail_q <= src_rdata[(((BANKS - 1) - PREV) * B) + 4-:5];
						else
							tail_q <= response_token[PREV][9-:5];
						if (response_logical_valid[PREV]) begin
							low_q <= response_logical_data[PREV];
							top_q <= src_rdata[(((BANKS - 1) - PREV) * B) + 127-:5];
						end
						else begin
							low_q <= response_token[PREV][B + 9-:((B + 9) >= 10 ? B + 0 : 11 - (B + 9))];
							top_q <= response_token[PREV][4-:5];
						end
					end
				end
				always @(*) begin
					if (_sv2v_0)
						;
					response_token[b] = meta_q[READ_AHEAD - 1];
					response_token[b][B + 9-:((B + 9) >= 10 ? B + 0 : 11 - (B + 9))] = low_q;
					response_token[b][9-:5] = tail_q;
					response_token[b][4-:5] = top_q;
				end
				assign response_valid[b] = valid_q[READ_AHEAD - 1];
			end
			else begin : g_direct
				assign response_wrap[b] = wrap_class(response_token[b][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)]);
				wire [(((38 + B) + 9) >= 0 ? (38 + B) + 10 : 1 - ((38 + B) + 9)):1] sv2v_tmp_DF35F;
				assign sv2v_tmp_DF35F = payload_q[b];
				always @(*) response_token[b] = sv2v_tmp_DF35F;
				assign response_valid[b] = payload_valid_q[b];
			end
		end
	endgenerate
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			window_cycle_q <= 1'sb0;
		else if (((state != 4'd3) || window_group_done) || early_issue)
			window_cycle_q <= 1'sb0;
		else
			window_cycle_q <= window_cycle_q + 1'b1;
	function automatic signed [LOGN - 1:0] sv2v_cast_0FCEB_signed;
		input reg signed [LOGN - 1:0] inp;
		sv2v_cast_0FCEB_signed = inp;
	endfunction
	function automatic [LOGN - 1:0] circular_start;
		input reg [LOGN - 1:0] index;
		if (index == 0)
			circular_start = 1'sb0;
		else
			circular_start = sv2v_cast_0FCEB_signed(N) - index;
	endfunction
	function automatic [8:0] base_word;
		input reg [LOGN - 1:0] index;
		reg [LOGN - 1:0] start_bit;
		begin
			start_bit = circular_start(index);
			base_word = start_bit[LOGN - 1:7];
		end
	endfunction
	function automatic [6:0] fine_shift;
		input reg [LOGN - 1:0] index;
		reg [LOGN - 1:0] start_bit;
		begin
			start_bit = circular_start(index);
			fine_shift = start_bit[6:0];
		end
	endfunction
	function automatic [2:0] injection_delay;
		input reg [LOGN - 1:0] index;
		input integer lane;
		reg [8:0] base;
		begin
			base = base_word(index);
			injection_delay = (base[2:0] - lane[2:0]) & 3'b111;
		end
	endfunction
	function automatic [3:0] active_lanes;
		input reg [6:0] total_weight;
		input reg [3:0] group_number;
		integer remaining;
		begin
			remaining = total_weight - (group_number * BANKS);
			if (remaining >= BANKS)
				active_lanes = BANKS;
			else if (remaining > 0)
				active_lanes = remaining[3:0];
			else
				active_lanes = 1'sb0;
		end
	endfunction
	function automatic [10:0] contribution_total;
		input reg [3:0] lanes;
		contribution_total = (((lanes << 7) + (lanes << 3)) + (lanes << 1)) + lanes;
	endfunction
	function automatic [3:0] popcount8;
		input reg [7:0] value;
		reg [3:0] count;
		begin
			count = 1'sb0;
			begin : sv2v_autoblock_5
				reg signed [31:0] bit_idx;
				for (bit_idx = 0; bit_idx < 8; bit_idx = bit_idx + 1)
					count = count + value[bit_idx];
			end
			popcount8 = count;
		end
	endfunction
	function automatic [B - 1:0] funnel_shift;
		input reg [B - 1:0] low_word;
		input reg [B - 1:0] high_word;
		input reg [6:0] shift;
		reg [(2 * B) - 1:0] joined_words;
		begin
			joined_words = {high_word, low_word};
			funnel_shift = joined_words >> shift;
		end
	endfunction
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		idx_re = 1'b0;
		idx_group = group_q;
		if (state == 4'd1)
			idx_re = 1'b1;
		else if (((state == 4'd3) && !prefetch_requested_q) && ((group_q + 1'b1) < group_count_q)) begin
			idx_re = 1'b1;
			idx_group = group_q + 1'b1;
		end
		begin : sv2v_autoblock_6
			reg signed [31:0] bank;
			for (bank = 0; bank < BANKS; bank = bank + 1)
				begin
					selected_valid[bank] = 1'b0;
					selected_read[bank] = 1'b0;
					selected_synth[bank] = 1'b0;
					selected_tail_read[bank] = 1'b0;
					selected_hops[bank] = 1'sb0;
					selected_source_word[bank] = 1'sb0;
					selected_logical_word[bank] = 1'sb0;
					selected_stream_count[bank] = 1'sb0;
					selected_fine[bank] = 1'sb0;
					selected_low_logical[bank] = 1'sb0;
					selected_tail5[bank] = 1'sb0;
					selected_previous_top5[bank] = 1'sb0;
					response_logical_valid[bank] = 1'b0;
					response_logical_data[bank] = 1'sb0;
					src_re[bank] = 1'b0;
					contribution_valid[bank] = 1'b0;
					contribution_addr[bank] = 1'sb0;
					contribution_data[bank] = 1'sb0;
					contribution_valid_vec[bank] = 1'b0;
				end
		end
		begin : sv2v_autoblock_7
			reg signed [31:0] lane;
			for (lane = 0; lane < BANKS; lane = lane + 1)
				inject_fire[lane] = 1'b0;
		end
		request_collision = 1'b0;
		if (state == 4'd3) begin
			begin : sv2v_autoblock_8
				reg signed [31:0] bank;
				for (bank = 0; bank < BANKS; bank = bank + 1)
					begin : sv2v_autoblock_9
						reg early;
						reg tail;
						reg real_word;
						reg emit;
						reg [B - 1:0] low_word;
						reg [B - 1:0] high_word;
						early = response_token[bank][7 + (B + 9)-:((7 + (B + 9)) >= (B + 10) ? ((7 + (B + 9)) - (B + 10)) + 1 : ((B + 10) - (7 + (B + 9))) + 1)] < 5;
						tail = response_token[bank][37 + (B + 9)];
						real_word = (response_valid[bank] && response_token[bank][38 + (B + 9)]) && src_rvalid[bank];
						response_logical_valid[bank] = real_word && !tail;
						response_logical_data[bank] = src_rdata[((BANKS - 1) - bank) * B+:B];
						low_word = response_token[bank][B + 9-:((B + 9) >= 10 ? B + 0 : 11 - (B + 9))];
						high_word = (response_token[bank][38 + (B + 9)] ? src_rdata[((BANKS - 1) - bank) * B+:B] : {B {1'sb0}});
						emit = 1'b0;
						if (((real_word && !tail) && early) && (response_token[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] >= 138)) begin
							emit = response_token[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] < WORDS;
							contribution_addr[bank] = response_token[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)];
						end
						else begin
							emit = (response_token[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] != 0) && ((real_word && (!tail || early)) || ((response_valid[bank] && response_token[bank][36 + (B + 9)]) && !early));
							contribution_addr[bank] = response_token[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] - 1'b1;
						end
						if ((response_token[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] == 138) && !tail)
							low_word = {response_token[bank][9-:5], low_word[B - 1:5]};
						contribution_valid[bank] = emit;
						// At logical word 138 the first word and five-bit ring tail meet.
                        if(bank==0)
                            contribution_data[bank] = funnel_shift(low_word, high_word, response_phase[bank]);
                        else contribution_data[bank] = prepared_data[bank];
						if (!RETIRE_MASK && (contribution_addr[bank] == (WORDS - 1)))
							contribution_data[bank] = contribution_data[bank] & LAST_MASK;
						contribution_valid_vec[bank] = contribution_valid[bank];
					end
			end
			if (WINDOW_MODE) begin : sv2v_autoblock_10
				reg signed [31:0] bank;
				for (bank = 0; bank < BANKS; bank = bank + 1)
					begin : sv2v_autoblock_11
						reg signed [31:0] previous_bank;
						reg signed [31:0] injecting_lane;
						previous_bank = ((bank + BANKS) - 1) & (BANKS - 1);
						injecting_lane = (bank - sv2v_cast_32_signed(age_q[2:0])) & (BANKS - 1);
						if (payload_valid_q[previous_bank] && ((payload_q[previous_bank][38 + (B + 9)] && (READ_AHEAD || src_rvalid[previous_bank])) || (!payload_q[previous_bank][38 + (B + 9)] && !payload_q[previous_bank][36 + (B + 9)]))) begin
							if ((!payload_q[previous_bank][38 + (B + 9)] || payload_q[previous_bank][37 + (B + 9)]) || (payload_q[previous_bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] < WORDS)) begin
								selected_valid[bank] = 1'b1;
								selected_source_word[bank] = payload_q[previous_bank][32 + (B + 9)-:((32 + (B + 9)) >= (24 + (B + 10)) ? ((32 + (B + 9)) - (24 + (B + 10))) + 1 : ((24 + (B + 10)) - (32 + (B + 9))) + 1)];
								selected_logical_word[bank] = payload_q[previous_bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)];
								selected_stream_count[bank] = payload_q[previous_bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)];
								selected_fine[bank] = payload_q[previous_bank][7 + (B + 9)-:((7 + (B + 9)) >= (B + 10) ? ((7 + (B + 9)) - (B + 10)) + 1 : ((B + 10) - (7 + (B + 9))) + 1)];
								selected_low_logical[bank] = payload_q[previous_bank][B + 9-:((B + 9) >= 10 ? B + 0 : 11 - (B + 9))];
								selected_tail5[bank] = payload_q[previous_bank][9-:5];
								selected_previous_top5[bank] = payload_q[previous_bank][4-:5];
								if (!payload_q[previous_bank][38 + (B + 9)]) begin
									selected_read[bank] = payload_q[previous_bank][35 + (B + 9)-:((35 + (B + 9)) >= (32 + (B + 10)) ? ((35 + (B + 9)) - (32 + (B + 10))) + 1 : ((32 + (B + 10)) - (35 + (B + 9))) + 1)] <= 1;
									selected_hops[bank] = (payload_q[previous_bank][35 + (B + 9)-:((35 + (B + 9)) >= (32 + (B + 10)) ? ((35 + (B + 9)) - (32 + (B + 10))) + 1 : ((32 + (B + 10)) - (35 + (B + 9))) + 1)] > 1 ? payload_q[previous_bank][35 + (B + 9)-:((35 + (B + 9)) >= (32 + (B + 10)) ? ((35 + (B + 9)) - (32 + (B + 10))) + 1 : ((32 + (B + 10)) - (35 + (B + 9))) + 1)] - 1'b1 : {3 {1'sb0}});
								end
								else if (payload_q[previous_bank][37 + (B + 9)]) begin
									selected_hops[bank] = 3'd5;
									selected_source_word[bank] = 1'sb0;
									selected_tail5[bank] = src_rdata[(((BANKS - 1) - previous_bank) * B) + 4-:5];
								end
								else begin
									selected_stream_count[bank] = payload_q[previous_bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] + 1'b1;
									selected_low_logical[bank] = response_logical_data[previous_bank];
									selected_previous_top5[bank] = src_rdata[(((BANKS - 1) - previous_bank) * B) + 127-:5];
									selected_logical_word[bank] = payload_q[previous_bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] + 1'b1;
									if (payload_q[previous_bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] == 137) begin
										selected_read[bank] = 1'b1;
										selected_tail_read[bank] = 1'b1;
										selected_source_word[bank] = 8'd138;
									end
									else if (payload_q[previous_bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] < 276) begin
										selected_read[bank] = 1'b1;
										selected_source_word[bank] = payload_q[previous_bank][32 + (B + 9)-:((32 + (B + 9)) >= (24 + (B + 10)) ? ((32 + (B + 9)) - (24 + (B + 10))) + 1 : ((24 + (B + 10)) - (32 + (B + 9))) + 1)] + 1'b1;
									end
									else
										selected_synth[bank] = 1'b1;
								end
							end
						end
						if (((lane_active_q[injecting_lane] && !lane_injected_q[injecting_lane]) && (lane_delay_q[injecting_lane] == age_q[2:0])) && (lane_base_q[injecting_lane][2:0] == bank[2:0])) begin
							if (selected_valid[bank])
								request_collision = 1'b1;
							else begin
								selected_valid[bank] = 1'b1;
								selected_read[bank] = 1'b1;
								selected_tail_read[bank] = lane_base_q[injecting_lane] == 138;
								selected_source_word[bank] = lane_base_q[injecting_lane][7:0];
								selected_logical_word[bank] = lane_base_q[injecting_lane];
								selected_stream_count[bank] = 1'sb0;
								selected_fine[bank] = lane_fine_q[injecting_lane];
								inject_fire[injecting_lane] = 1'b1;
							end
						end
					end
			end
			else begin
				begin : sv2v_autoblock_12
					reg signed [31:0] bank;
					for (bank = 0; bank < BANKS; bank = bank + 1)
						begin : sv2v_autoblock_13
							reg signed [31:0] target_bank;
							target_bank = (bank + 1) & (BANKS - 1);
							if ((src_rvalid[bank] && payload_valid_q[bank]) && payload_q[bank][38 + (B + 9)]) begin
								if (payload_q[bank][37 + (B + 9)]) begin
									if (selected_valid[target_bank])
										request_collision = 1'b1;
									else begin
										selected_valid[target_bank] = 1'b1;
										selected_read[target_bank] = 1'b0;
										selected_hops[target_bank] = 3'd5;
										selected_source_word[target_bank] = 1'sb0;
										selected_logical_word[target_bank] = payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)];
										selected_stream_count[target_bank] = payload_q[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)];
										selected_fine[target_bank] = payload_q[bank][7 + (B + 9)-:((7 + (B + 9)) >= (B + 10) ? ((7 + (B + 9)) - (B + 10)) + 1 : ((B + 10) - (7 + (B + 9))) + 1)];
										selected_low_logical[target_bank] = payload_q[bank][B + 9-:((B + 9) >= 10 ? B + 0 : 11 - (B + 9))];
										selected_tail5[target_bank] = src_rdata[(((BANKS - 1) - bank) * B) + 4-:5];
										selected_previous_top5[target_bank] = payload_q[bank][4-:5];
									end
								end
								else if (payload_q[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] < WORDS) begin
									if (selected_valid[target_bank])
										request_collision = 1'b1;
									else begin
										selected_valid[target_bank] = 1'b1;
										selected_stream_count[target_bank] = payload_q[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] + 1'b1;
										selected_fine[target_bank] = payload_q[bank][7 + (B + 9)-:((7 + (B + 9)) >= (B + 10) ? ((7 + (B + 9)) - (B + 10)) + 1 : ((B + 10) - (7 + (B + 9))) + 1)];
										selected_low_logical[target_bank] = response_logical_data[bank];
										selected_tail5[target_bank] = payload_q[bank][9-:5];
										selected_previous_top5[target_bank] = src_rdata[(((BANKS - 1) - bank) * B) + 127-:5];
										if (payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] < 137) begin
											selected_read[target_bank] = 1'b1;
											selected_source_word[target_bank] = payload_q[bank][32 + (B + 9)-:((32 + (B + 9)) >= (24 + (B + 10)) ? ((32 + (B + 9)) - (24 + (B + 10))) + 1 : ((24 + (B + 10)) - (32 + (B + 9))) + 1)] + 1'b1;
											selected_logical_word[target_bank] = payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] + 1'b1;
										end
										else if (payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] == 137) begin
											selected_read[target_bank] = 1'b1;
											selected_tail_read[target_bank] = 1'b1;
											selected_source_word[target_bank] = 8'd138;
											selected_logical_word[target_bank] = 9'd138;
										end
										else if (payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] < 276) begin
											selected_read[target_bank] = 1'b1;
											selected_source_word[target_bank] = payload_q[bank][32 + (B + 9)-:((32 + (B + 9)) >= (24 + (B + 10)) ? ((32 + (B + 9)) - (24 + (B + 10))) + 1 : ((24 + (B + 10)) - (32 + (B + 9))) + 1)] + 1'b1;
											selected_logical_word[target_bank] = payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] + 1'b1;
										end
										else begin
											selected_read[target_bank] = 1'b0;
											selected_synth[target_bank] = 1'b1;
											selected_logical_word[target_bank] = 9'd277;
										end
									end
								end
							end
						end
				end
				begin : sv2v_autoblock_14
					reg signed [31:0] bank;
					for (bank = 0; bank < BANKS; bank = bank + 1)
						begin : sv2v_autoblock_15
							reg signed [31:0] target_bank;
							target_bank = (bank + 1) & (BANKS - 1);
							if ((payload_valid_q[bank] && !payload_q[bank][38 + (B + 9)]) && !payload_q[bank][36 + (B + 9)]) begin
								if (selected_valid[target_bank])
									request_collision = 1'b1;
								else begin
									selected_valid[target_bank] = 1'b1;
									selected_synth[target_bank] = 1'b0;
									selected_source_word[target_bank] = payload_q[bank][32 + (B + 9)-:((32 + (B + 9)) >= (24 + (B + 10)) ? ((32 + (B + 9)) - (24 + (B + 10))) + 1 : ((24 + (B + 10)) - (32 + (B + 9))) + 1)];
									selected_logical_word[target_bank] = payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)];
									selected_stream_count[target_bank] = payload_q[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)];
									selected_fine[target_bank] = payload_q[bank][7 + (B + 9)-:((7 + (B + 9)) >= (B + 10) ? ((7 + (B + 9)) - (B + 10)) + 1 : ((B + 10) - (7 + (B + 9))) + 1)];
									selected_low_logical[target_bank] = payload_q[bank][B + 9-:((B + 9) >= 10 ? B + 0 : 11 - (B + 9))];
									selected_tail5[target_bank] = payload_q[bank][9-:5];
									selected_previous_top5[target_bank] = payload_q[bank][4-:5];
									if (payload_q[bank][35 + (B + 9)-:((35 + (B + 9)) >= (32 + (B + 10)) ? ((35 + (B + 9)) - (32 + (B + 10))) + 1 : ((32 + (B + 10)) - (35 + (B + 9))) + 1)] > 1) begin
										selected_read[target_bank] = 1'b0;
										selected_hops[target_bank] = payload_q[bank][35 + (B + 9)-:((35 + (B + 9)) >= (32 + (B + 10)) ? ((35 + (B + 9)) - (32 + (B + 10))) + 1 : ((32 + (B + 10)) - (35 + (B + 9))) + 1)] - 1'b1;
									end
									else begin
										selected_read[target_bank] = 1'b1;
										selected_hops[target_bank] = 1'sb0;
									end
								end
							end
						end
				end
				begin : sv2v_autoblock_16
					reg signed [31:0] lane;
					for (lane = 0; lane < BANKS; lane = lane + 1)
						begin : sv2v_autoblock_17
							reg signed [31:0] target_bank;
							target_bank = lane_base_q[lane][2:0];
							if ((lane_active_q[lane] && !lane_injected_q[lane]) && (lane_delay_q[lane] == age_q[2:0])) begin
								if (selected_valid[target_bank])
									request_collision = 1'b1;
								else begin
									selected_valid[target_bank] = 1'b1;
									selected_read[target_bank] = 1'b1;
									selected_tail_read[target_bank] = lane_base_q[lane] == 138;
									selected_source_word[target_bank] = lane_base_q[lane][7:0];
									selected_logical_word[target_bank] = lane_base_q[lane];
									selected_stream_count[target_bank] = 1'sb0;
									selected_fine[target_bank] = lane_fine_q[lane];
									selected_low_logical[target_bank] = 1'sb0;
									selected_tail5[target_bank] = 1'sb0;
									selected_previous_top5[target_bank] = 1'sb0;
									inject_fire[lane] = 1'b1;
								end
							end
						end
				end
			end
			begin : sv2v_autoblock_18
				reg signed [31:0] bank;
				for (bank = 0; bank < BANKS; bank = bank + 1)
					src_re[bank] = selected_valid[bank] && selected_read[bank];
			end
		end
		contribution_increment = popcount8(contribution_valid_vec);
		partial_write_increment = popcount8(partial_write_event);
		busy = state != 4'd0;
		done = state == 4'd6;
		merge_re = (state == 4'd4) && (merge_issue_addr_q < WORDS);
		merged_data = 1'sb0;
		begin : sv2v_autoblock_19
			reg signed [31:0] bank;
			for (bank = 0; bank < BANKS; bank = bank + 1)
				merged_data = merged_data ^ merge_rdata[bank];
		end
	end
	generate
		if (!RETIRE_WINDOW) begin : g_full_partial
			assign product_rvalid = 1'b0;
			assign product_rdata = 1'sb0;
			assign window_output_valid = 1'b0;
			assign window_output_addr = 1'sb0;
			assign window_output_data = 1'sb0;
			genvar _gv_bank_3;
			for (_gv_bank_3 = 0; _gv_bank_3 < BANKS; _gv_bank_3 = _gv_bank_3 + 1) begin : g_partial_bank
				localparam bank = _gv_bank_3;
				(* ram_style = "block" *) reg [B - 1:0] mem [0:WORDS - 1];
				reg [WORDS - 1:0] valid_rows_q;
				reg stage_valid_q;
				reg [7:0] stage_addr_q;
				reg [B - 1:0] stage_contribution_q;
				reg stage_base_valid_q;
				reg stage_forward_q;
				reg [B - 1:0] stage_forward_data_q;
				reg [B - 1:0] bank_raw_rdata_q;
				reg merge_rvalid_q;
				reg merge_row_valid_q;
				wire bank_read_en;
				wire [7:0] bank_read_addr;
				wire [B - 1:0] stage_base_data;
				wire [B - 1:0] stage_write_data;
				assign stage_base_data = (stage_forward_q ? stage_forward_data_q : bank_raw_rdata_q);
				assign stage_write_data = stage_contribution_q ^ (stage_base_valid_q ? stage_base_data : {B {1'sb0}});
				assign bank_read_en = contribution_valid[bank] || merge_re;
				assign bank_read_addr = (contribution_valid[bank] ? contribution_addr[bank] : merge_issue_addr_q);
				assign partial_write_event[bank] = stage_valid_q;
				assign merge_rdata[bank] = (merge_row_valid_q ? bank_raw_rdata_q : {B {1'sb0}});
				assign merge_rvalid[bank] = merge_rvalid_q;
				assign src_row[((BANKS - 1) - bank) * 6+:6] = selected_source_word[bank][7:3];
				if (BRAM_ACCUM) begin : g_bram_mem
					xpm_memory_sdpram #(
						.ADDR_WIDTH_A(8),
						.ADDR_WIDTH_B(8),
						.BYTE_WRITE_WIDTH_A(B),
						.CLOCKING_MODE("common_clock"),
						.ECC_MODE("no_ecc"),
						.MEMORY_INIT_FILE("none"),
						.MEMORY_INIT_PARAM("0"),
						.MEMORY_PRIMITIVE("block"),
						.MEMORY_SIZE(256 * B),
						.READ_DATA_WIDTH_B(B),
						.READ_LATENCY_B(1),
						.WRITE_DATA_WIDTH_A(B),
						.WRITE_MODE_B("read_first"),
						.USE_MEM_INIT(0),
						.SIM_ASSERT_CHK(1)
					) u_mem(
						.clka(clk),
						.clkb(clk),
						.ena(stage_valid_q),
						.wea(stage_valid_q),
						.addra(stage_addr_q),
						.dina(stage_write_data),
						.enb(bank_read_en),
						.addrb(bank_read_addr),
						.doutb(bank_raw_rdata_q),
						.rstb(1'b0),
						.regceb(1'b1),
						.sleep(1'b0),
						.injectsbiterra(1'b0),
						.injectdbiterra(1'b0),
						.sbiterrb(),
						.dbiterrb()
					);
				end
				else begin : g_read_first
					always @(posedge clk) begin
						if (stage_valid_q)
							mem[stage_addr_q] <= stage_write_data;
						if (bank_read_en)
							bank_raw_rdata_q <= mem[bank_read_addr];
					end
				end
				always @(posedge clk or negedge rst_n)
					if (!rst_n) begin
						valid_rows_q <= 1'sb0;
						stage_valid_q <= 1'b0;
						stage_addr_q <= 1'sb0;
						stage_contribution_q <= 1'sb0;
						stage_base_valid_q <= 1'b0;
						stage_forward_q <= 1'b0;
						stage_forward_data_q <= 1'sb0;
						merge_rvalid_q <= 1'b0;
						merge_row_valid_q <= 1'b0;
					end
					else begin
						if (start)
							valid_rows_q <= 1'sb0;
						if (stage_valid_q)
							valid_rows_q[stage_addr_q] <= 1'b1;
						merge_rvalid_q <= merge_re;
						if (merge_re)
							merge_row_valid_q <= valid_rows_q[merge_issue_addr_q];
						stage_valid_q <= contribution_valid[bank];
						if (contribution_valid[bank]) begin
							stage_addr_q <= contribution_addr[bank];
							stage_contribution_q <= contribution_data[bank];
							stage_base_valid_q <= valid_rows_q[contribution_addr[bank]] || (stage_valid_q && (stage_addr_q == contribution_addr[bank]));
							stage_forward_q <= stage_valid_q && (stage_addr_q == contribution_addr[bank]);
							stage_forward_data_q <= stage_write_data;
						end
					end
			end
		end
		else begin : g_window
			wire [B - 1:0] retiring_data [0:BANKS - 1];
			reg [B - 1:0] retiring_xor;
			(* ram_style = "block" *) reg [B - 1:0] result_mem [0:WORDS - 1];
			reg [B - 1:0] result_raw_q;
			reg result_stage_valid_q;
			reg result_stage_first_q;
			reg result_stage_old_q;
			reg [7:0] result_stage_addr_q;
			reg [B - 1:0] result_stage_data_q;
			reg merge_valid_q;
			reg product_valid_q;
			wire consumer_re = RESIDENT_PRODUCT && product_re;
			wire consumer_we = RESIDENT_PRODUCT && product_we;
			wire stream_select = (STREAM_RESULT_PORT && stream_result) && window_output_valid;
			assign product_rvalid = RESIDENT_PRODUCT && (product_valid_q || stream_select);
			assign product_rdata = (RESIDENT_PRODUCT ? (stream_select && result_stage_first_q ? {B {1'sb0}} : result_raw_q) ^ (stream_select ? result_stage_data_q : {B {1'sb0}}) : {B {1'sb0}});
			wire [B - 1:0] result_write_data = result_stage_data_q ^ (result_stage_first_q ? {B {1'sb0}} : result_raw_q);
			assign window_output_valid = (result_stage_valid_q && !result_stage_old_q) && ((group_q + 1'b1) == group_count_q);
			assign window_output_addr = result_stage_addr_q;
			assign window_output_data = result_write_data;
			always @(*) begin
				if (_sv2v_0)
					;
				retiring_xor = 1'sb0;
				begin : sv2v_autoblock_20
					reg signed [31:0] bank;
					for (bank = 0; bank < BANKS; bank = bank + 1)
						retiring_xor = retiring_xor ^ retiring_data[bank];
				end
			end
			always @(posedge clk) begin
				if (result_stage_valid_q || consumer_we)
					result_mem[(consumer_we ? product_waddr : result_stage_addr_q)] <= (consumer_we ? product_wdata : result_write_data);
				if ((window_retire || merge_re) || consumer_re)
					result_raw_q <= result_mem[(consumer_re ? product_raddr : (window_retire ? window_retire_addr : merge_issue_addr_q))];
			end
			always @(posedge clk or negedge rst_n)
				if (!rst_n) begin
					result_stage_valid_q <= 1'b0;
					result_stage_first_q <= 1'b0;
					result_stage_old_q <= 1'b0;
					result_stage_addr_q <= 1'sb0;
					result_stage_data_q <= 1'sb0;
					merge_valid_q <= 1'b0;
					product_valid_q <= 1'b0;
				end
				else begin
					result_stage_valid_q <= window_retire;
					merge_valid_q <= merge_re;
					product_valid_q <= consumer_re;
					if (window_retire) begin
						result_stage_first_q <= (early_tail ? group_q == 1 : group_q == 0);
						result_stage_old_q <= early_tail;
						result_stage_addr_q <= window_retire_addr;
						result_stage_data_q <= retiring_xor;
					end
				end
			always @(posedge clk)
				if (rst_n && (consumer_re || consumer_we))
					;
			genvar _gv_bank_4;
			for (_gv_bank_4 = 0; _gv_bank_4 < BANKS; _gv_bank_4 = _gv_bank_4 + 1) begin : g_bank
				localparam bank = _gv_bank_4;
				reg [15:0] valid_q;
				wire update_valid;
				wire [7:0] update_addr;
				wire [B - 1:0] update_data;
				assign update_valid = contribution_valid[bank];
				assign update_addr = contribution_addr[bank];
				assign update_data = contribution_data[bank];
				wire [3:0] write_slot = update_addr[3:0];
				wire [3:0] retire_slot = window_retire_addr[3:0];
				wire forward_retire = 1'b0;
				wire store_update = update_valid && !forward_retire;
				wire [B - 1:0] prior_value;
				wire [B - 1:0] retire_value;
				assign retiring_data[bank] = (valid_q[retire_slot] ? retire_value : {B {1'sb0}}) ^ (forward_retire ? update_data : {B {1'sb0}});
				assign partial_write_event[bank] = update_valid;
				assign src_row[((BANKS - 1) - bank) * 6+:6] = selected_source_word[bank][7:3];
				assign merge_rdata[bank] = (bank == 0 ? result_raw_q : {B {1'sb0}});
				assign merge_rvalid[bank] = merge_valid_q;
				wire [B - 1:0] next_value;
				assign next_value = update_data ^ (valid_q[write_slot] ? prior_value : {B {1'sb0}});
				genvar _gv_n_1;
				for (_gv_n_1 = 0; _gv_n_1 < B; _gv_n_1 = _gv_n_1 + 4) begin : g_ram_word
					localparam n = _gv_n_1;
					RAM32M u_ram(
						.ADDRA({1'b0, retire_slot}),
						.ADDRB({1'b0, retire_slot}),
						.ADDRC({1'b0, write_slot}),
						.ADDRD({1'b0, write_slot}),
						.DIA(next_value[n+:2]),
						.DIB(next_value[n + 2+:2]),
						.DIC(next_value[n+:2]),
						.DID(next_value[n + 2+:2]),
						.DOA(retire_value[n+:2]),
						.DOB(retire_value[n + 2+:2]),
						.DOC(prior_value[n+:2]),
						.DOD(prior_value[n + 2+:2]),
						.WCLK(clk),
						.WE(store_update)
					);
				end
				always @(posedge clk or negedge rst_n)
					if (!rst_n)
						valid_q <= 1'sb0;
					else if (start || ((state == 4'd3) && window_group_done))
						valid_q <= 1'sb0;
					else begin
						if (window_retire)
							valid_q[retire_slot] <= 1'b0;
						if (store_update)
							valid_q[write_slot] <= 1'b1;
					end
				reg [7:0] debug_addr [0:15];
				always @(posedge clk) begin
					if (rst_n && update_valid)
						debug_addr[write_slot] <= update_addr;
					if ((rst_n && window_retire) && valid_q[retire_slot])
						;
					if ((rst_n && (state == 4'd3)) && window_group_done)
						;
				end
			end
		end
	endgenerate
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state <= 4'd0;
			weight_q <= 1'sb0;
			group_q <= 1'sb0;
			group_count_q <= 1'sb0;
			age_q <= 1'sb0;
			early_started_q <= 1'b0;
			prefetch_requested_q <= 1'b0;
			prefetch_valid_q <= 1'b0;
			contribution_count_q <= 1'sb0;
			partial_write_count_q <= 1'sb0;
			expected_contributions_q <= 1'sb0;
			merge_issue_addr_q <= 1'sb0;
			merge_response_addr_q <= 1'sb0;
			merge_response_valid <= 1'b0;
			result_we <= 1'b0;
			result_waddr <= 1'sb0;
			result_wdata <= 1'sb0;
			begin : sv2v_autoblock_21
				reg signed [31:0] lane;
				for (lane = 0; lane < BANKS; lane = lane + 1)
					begin
						lane_active_q[lane] <= 1'b0;
						lane_injected_q[lane] <= 1'b0;
						lane_base_q[lane] <= 1'sb0;
						lane_fine_q[lane] <= 1'sb0;
						lane_delay_q[lane] <= 1'sb0;
						prefetch_idx_q[lane] <= 1'sb0;
						payload_valid_q[lane] <= 1'b0;
						payload_q[lane] <= 1'sb0;
					end
			end
		end
		else begin
			result_we <= 1'b0;
			if (RETIRE_WINDOW && window_output_valid) begin
				result_we <= 1'b1;
				result_waddr <= window_output_addr;
				result_wdata <= window_output_data;
			end
			merge_response_valid <= merge_re;
			if (merge_re) begin
				merge_response_addr_q <= merge_issue_addr_q;
				merge_issue_addr_q <= merge_issue_addr_q + 1'b1;
			end
			begin : sv2v_autoblock_22
				reg signed [31:0] bank;
				for (bank = 0; bank < BANKS; bank = bank + 1)
					begin
						payload_valid_q[bank] <= selected_valid[bank] && (state == 4'd3);
						if (selected_valid[bank] && (state == 4'd3)) begin
							payload_q[bank][38 + (B + 9)] <= selected_read[bank];
							payload_q[bank][37 + (B + 9)] <= selected_tail_read[bank];
							payload_q[bank][36 + (B + 9)] <= selected_synth[bank];
							payload_q[bank][35 + (B + 9)-:((35 + (B + 9)) >= (32 + (B + 10)) ? ((35 + (B + 9)) - (32 + (B + 10))) + 1 : ((32 + (B + 10)) - (35 + (B + 9))) + 1)] <= selected_hops[bank];
							payload_q[bank][32 + (B + 9)-:((32 + (B + 9)) >= (24 + (B + 10)) ? ((32 + (B + 9)) - (24 + (B + 10))) + 1 : ((24 + (B + 10)) - (32 + (B + 9))) + 1)] <= selected_source_word[bank];
							payload_q[bank][24 + (B + 9)-:((24 + (B + 9)) >= (15 + (B + 10)) ? ((24 + (B + 9)) - (15 + (B + 10))) + 1 : ((15 + (B + 10)) - (24 + (B + 9))) + 1)] <= selected_logical_word[bank];
							payload_q[bank][15 + (B + 9)-:((15 + (B + 9)) >= (7 + (B + 10)) ? ((15 + (B + 9)) - (7 + (B + 10))) + 1 : ((7 + (B + 10)) - (15 + (B + 9))) + 1)] <= selected_stream_count[bank];
							payload_q[bank][7 + (B + 9)-:((7 + (B + 9)) >= (B + 10) ? ((7 + (B + 9)) - (B + 10)) + 1 : ((B + 10) - (7 + (B + 9))) + 1)] <= selected_fine[bank];
							if (!READ_AHEAD) begin
								payload_q[bank][B + 9-:((B + 9) >= 10 ? B + 0 : 11 - (B + 9))] <= selected_low_logical[bank];
								payload_q[bank][9-:5] <= selected_tail5[bank];
								payload_q[bank][4-:5] <= selected_previous_top5[bank];
							end
						end
					end
			end
			case (state)
				4'd0: begin
					early_started_q <= 1'b0;
					prefetch_requested_q <= 1'b0;
					prefetch_valid_q <= 1'b0;
					if (start) begin
						weight_q <= weight;
						group_q <= 1'sb0;
						group_count_q <= ((weight + BANKS) - 1) >> 3;
						state <= (weight == 0 ? 4'd6 : 4'd1);
					end
				end
				4'd1: state <= 4'd2;
				4'd2:
					if (&idx_rvalid) begin
						begin : sv2v_autoblock_23
							reg signed [31:0] lane;
							for (lane = 0; lane < BANKS; lane = lane + 1)
								begin
									lane_active_q[lane] <= lane < weight_q;
									lane_injected_q[lane] <= 1'b0;
									lane_base_q[lane] <= base_word(idx_rdata[((BANKS - 1) - lane) * LOGN+:LOGN]);
									lane_fine_q[lane] <= fine_shift(idx_rdata[((BANKS - 1) - lane) * LOGN+:LOGN]);
									lane_delay_q[lane] <= injection_delay(idx_rdata[((BANKS - 1) - lane) * LOGN+:LOGN], lane);
								end
						end
						age_q <= 1'sb0;
						contribution_count_q <= 1'sb0;
						partial_write_count_q <= 1'sb0;
						expected_contributions_q <= contribution_total(active_lanes(weight_q, 0));
						prefetch_requested_q <= 1'b0;
						prefetch_valid_q <= 1'b0;
						state <= 4'd3;
					end
				4'd3: begin
					if (age_q < 7)
						age_q <= age_q + 1'b1;
					begin : sv2v_autoblock_24
						reg signed [31:0] lane;
						for (lane = 0; lane < BANKS; lane = lane + 1)
							if (inject_fire[lane])
								lane_injected_q[lane] <= 1'b1;
					end
					contribution_count_q <= contribution_count_q + contribution_increment;
					partial_write_count_q <= partial_write_count_q + partial_write_increment;
					if (early_tail && (window_cycle_q == (OLD_TAIL - 1))) begin
						contribution_count_q <= 1'sb0;
						partial_write_count_q <= 1'sb0;
						expected_contributions_q <= contribution_total(active_lanes(weight_q, group_q));
					end
					if (idx_re)
						prefetch_requested_q <= 1'b1;
					if (prefetch_requested_q && &idx_rvalid) begin
						begin : sv2v_autoblock_25
							reg signed [31:0] lane;
							for (lane = 0; lane < BANKS; lane = lane + 1)
								prefetch_idx_q[lane] <= idx_rdata[((BANKS - 1) - lane) * LOGN+:LOGN];
						end
						prefetch_valid_q <= 1'b1;
					end
					if (group_handoff) begin
						if ((group_q + 1'b1) < group_count_q) begin
							begin : sv2v_autoblock_26
								reg signed [31:0] lane;
								for (lane = 0; lane < BANKS; lane = lane + 1)
									begin
										lane_active_q[lane] <= (((group_q * BANKS) + BANKS) + lane) < weight_q;
										lane_injected_q[lane] <= 1'b0;
										lane_base_q[lane] <= base_word(prefetch_idx_q[lane]);
										lane_fine_q[lane] <= fine_shift(prefetch_idx_q[lane]);
										lane_delay_q[lane] <= injection_delay(prefetch_idx_q[lane], lane);
									end
							end
							group_q <= group_q + 1'b1;
							age_q <= 1'sb0;
							early_started_q <= early_issue;
							if (!early_issue) begin
								contribution_count_q <= 1'sb0;
								partial_write_count_q <= 1'sb0;
								expected_contributions_q <= contribution_total(active_lanes(weight_q, group_q + 1'b1));
							end
							prefetch_requested_q <= 1'b0;
							prefetch_valid_q <= 1'b0;
						end
						else begin
							merge_issue_addr_q <= 1'sb0;
							merge_response_valid <= 1'b0;
							state <= (RETIRE_WINDOW ? 4'd5 : 4'd4);
						end
					end
				end
				4'd4:
					if (merge_response_valid && &merge_rvalid) begin
						result_we <= 1'b1;
						result_waddr <= merge_response_addr_q;
						result_wdata <= (merge_response_addr_q == (WORDS - 1) ? merged_data & LAST_MASK : merged_data);
						if (merge_response_addr_q == (WORDS - 1))
							state <= 4'd5;
					end
				4'd5: state <= 4'd6;
				4'd6: state <= 4'd0;
				default: state <= 4'd0;
			endcase
		end
	always @(posedge clk) begin
		if (rst_n && (state == 4'd3)) begin
			if (FIXED_HANDOFF)
				;
			begin : sv2v_autoblock_27
				reg signed [31:0] bank;
				for (bank = 0; bank < BANKS; bank = bank + 1)
					begin
						if ((READ_AHEAD && response_valid[bank]) && response_token[bank][38 + (B + 9)])
							;
						if (selected_valid[bank] && selected_read[bank])
							;
					end
			end
		end
		if (((rst_n && (state == 4'd3)) && early_tail) && (window_cycle_q == (OLD_TAIL - 1)))
			;
		if ((((rst_n && (state == 4'd3)) && !early_tail) && ((group_q + 1'b1) < group_count_q)) && ((partial_write_count_q + partial_write_increment) == expected_contributions_q))
			;
	end
	initial begin
		if (((!SHARED_FUNNEL || !EARLY_GROUP) || !FIXED_HANDOFF) || (READ_AHEAD != 2))
			$error("Physical rephase requires the fixed early-group shared window");
		if ((READ_AHEAD < 0) || (READ_AHEAD > 2))
			$error("READ_AHEAD must be 0, 1 or 2");
		if (READ_AHEAD && !RETIRE_WINDOW)
			$error("READ_AHEAD requires the window accumulator");
		if (EARLY_GROUP && (!RETIRE_WINDOW || (READ_AHEAD != 2)))
			$error("Early group issue requires the two-cycle window accumulator");
		if (RESIDENT_PRODUCT && !RETIRE_WINDOW)
			$error("RESIDENT_PRODUCT requires the window accumulator");
		if ((((N != 17669) || (B != 128)) || (WORDS != 139)) || (BANKS != 8))
			$error("hqc_sparse_mul_b128_l8 is specialized for HQC-128");
	end
	initial _sv2v_0 = 0;
endmodule
