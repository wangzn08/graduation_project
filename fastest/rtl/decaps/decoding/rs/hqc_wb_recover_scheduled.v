// hqc_wb_recover_scheduled.v
// 作用：按调度读取插值系数和锚点，完成多项式恢复及译码状态判定。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。

module hqc_wb_recover_scheduled (
	clk,
	rst_n,
	init,
	start,
	winner_row,
	coefficient_read,
	coefficient_address,
	coefficient_ready,
	coefficient_valid,
	coefficient_data,
	anchor_read,
	anchor_base,
	anchor_ready,
	anchor_valid,
	anchor_data,
	mul_a,
	mul_b,
	mul_product,
	inverse_a,
	inverse_value,
	message,
	out_valid,
	out_ready,
	uncorrectable,
	done,
	ready,
	shared_prefix_address,
	shared_prefix_enable,
	shared_prefix_real,
	recover_owner,
	shared_prefix_coefficient
);
	reg _sv2v_0;
	parameter POLYNOMIAL_FILE = "";
	parameter OUTPUT_METADATA_FILE = "";
	parameter [0:0] SHARE_PREFIX_ROM = 0;
	input wire clk;
	input wire rst_n;
	input wire init;
	input wire start;
	input wire winner_row;
	output wire coefficient_read;
	output wire [4:0] coefficient_address;
	input wire coefficient_ready;
	input wire coefficient_valid;
	input wire [31:0] coefficient_data;
	output wire anchor_read;
	output wire [4:0] anchor_base;
	input wire anchor_ready;
	input wire anchor_valid;
	input wire [31:0] anchor_data;
	output reg [31:0] mul_a;
	output reg [31:0] mul_b;
	input wire [31:0] mul_product;
	output wire [7:0] inverse_a;
	input wire [7:0] inverse_value;
	output wire [127:0] message;
	output wire out_valid;
	input wire out_ready;
	output wire uncorrectable;
	output reg done;
	output wire ready;
	input wire [31:0] shared_prefix_address;
	input wire shared_prefix_enable;
	input wire shared_prefix_real;
	input wire recover_owner;
	output wire [63:0] shared_prefix_coefficient;
	(* fsm_encoding = "none" *) reg [13:0] state;
	reg [7:0] polynomial [0:16];
	reg [15:0] metadata [0:15];
	(* rom_style = "distributed" *) reg [14:0] num_jobs [0:75];
	(* rom_style = "distributed" *) reg [14:0] rem_jobs [0:35];
	function automatic signed [4:0] sv2v_cast_5_signed;
		input reg signed [4:0] inp;
		sv2v_cast_5_signed = inp;
	endfunction
	function automatic signed [3:0] sv2v_cast_4_signed;
		input reg signed [3:0] inp;
		sv2v_cast_4_signed = inp;
	endfunction
	initial begin : init_roms
		reg signed [31:0] address;
		reg signed [31:0] first;
		reg signed [31:0] last;
		reg [3:0] mask;
		$readmemh(POLYNOMIAL_FILE, polynomial);
		$readmemh(OUTPUT_METADATA_FILE, metadata);
		address = 0;
		begin : sv2v_autoblock_1
			reg signed [31:0] k;
			for (k = 30; k >= 0; k = k - 1)
				begin
					first = (k > 16 ? k - 16 : 0);
					last = (k < 14 ? k : 14);
					begin : sv2v_autoblock_2
						reg signed [31:0] base;
						for (base = first; base <= last; base = base + 4)
							begin
								mask = 0;
								begin : sv2v_autoblock_3
									reg signed [31:0] lane;
									for (lane = 0; lane < 4; lane = lane + 1)
										mask[lane] = (base + lane) <= last;
								end
								num_jobs[address] = {sv2v_cast_5_signed(k), sv2v_cast_4_signed(base), mask, base == first, (base + 32'sd4) > last};
								address = address + 1;
							end
					end
				end
		end
		address = 0;
		begin : sv2v_autoblock_4
			reg signed [31:0] k;
			for (k = 0; k < 15; k = k + 1)
				begin : sv2v_autoblock_5
					reg signed [31:0] base;
					for (base = 0; base <= k; base = base + 4)
						begin
							mask = 0;
							begin : sv2v_autoblock_6
								reg signed [31:0] lane;
								for (lane = 0; lane < 4; lane = lane + 1)
									mask[lane] = (base + lane) <= k;
							end
							rem_jobs[address] = {sv2v_cast_5_signed(k), sv2v_cast_4_signed(base), mask, base == 32'sd0, (base + 32'sd4) > k};
							address = address + 1;
						end
				end
		end
	end
	reg winner_q;
	reg bad_q;
	reg e_nonzero_q;
	reg [3:0] load_issue_q;
	reg [3:0] load_tag_q;
	reg [3:0] degree_q;
	reg [3:0] power_q;
	reg [3:0] horner_q;
	reg load_pending_q;
	reg [7:0] leading_e_q;
	reg [7:0] reciprocal_q;
	reg [7:0] accumulator_q;
	reg [7:0] f_head_q;
	reg [7:0] output_acc_q [0:3];
	reg [15:0] metadata_q [0:3];
	wire output_eval = state[11] || state[12];
	wire [31:0] output_a;
	wire [31:0] output_b;
	genvar _gv_lane_12;
	generate
		for (_gv_lane_12 = 0; _gv_lane_12 < 4; _gv_lane_12 = _gv_lane_12 + 1) begin : g_output_operands
			localparam lane = _gv_lane_12;
			assign output_a[8 * lane+:8] = (output_acc_q[lane] & {8 {output_eval}}) ^ (anchor_data[8 * lane+:8] & {8 {state[12]}});
			assign output_b[8 * lane+:8] = (state[12] ? metadata_q[lane][7:0] : metadata_q[lane][15:8]) & {8 {output_eval}};
			always @(posedge clk)
				if (rst_n)
					;
		end
	endgenerate
	reg [127:0] message_q;
	reg [6:0] num_issue_q;
	reg [5:0] rem_issue_q;
	reg num_pending_q;
	reg quot_pending_q;
	reg rem_pending_q;
	reg [14:0] num_tag_q;
	reg [14:0] rem_tag_q;
	reg [3:0] num_valid_q;
	reg [3:0] quot_valid_q;
	reg [3:0] quot_e_valid_q;
	wire [3:0] num_product_active = num_valid_q;
	reg quot_first_q;
	reg quot_last_q;
	reg quot_issue_done_q;
	reg [1:0] quot_issue_group_q;
	reg [1:0] out_group_q;
	reg [1:0] e_rotation_q;
	reg [1:0] mac_rotation_q;
	reg [3:0] mac_e_valid_q;
	reg [3:0] mac_f_valid_q;
	wire mac_active = (state[8] && quot_pending_q) || (state[9] && rem_pending_q);
	wire [1:0] e_top_row_q [0:3];
	wire [3:0] e_top_valid_q;
	wire [3:0] quot_e_bank_valid;
	wire [4:0] quot_base;
	wire [4:0] rem_span;
	reg rem_check_q;
	reg [4:0] rem_check_column_q;
	reg [3:0] cache_re [0:2];
	wire [7:0] horner_data [0:3];
	reg [1:0] cache_ra [0:2][0:3];
	wire [7:0] cache_data [0:2][0:3];
	reg [3:0] a_re;
	reg [2:0] a_ra [0:3];
	reg [7:0] a_data [0:3];
	reg n_re;
	reg n_we_q;
	reg [4:0] n_ra;
	reg [4:0] n_wa_q;
	reg [7:0] n_wd_q;
	reg [7:0] n_data;
	reg num_request;
	reg quot_request;
	reg rem_request;
	reg [14:0] num_request_job;
	reg [14:0] rem_request_job;
	reg [3:0] num_request_valid;
	reg [3:0] quot_request_valid;
	reg [3:0] quot_request_e_valid;
	reg [3:0] quot_request_power;
	reg [1:0] quot_request_group;
	reg quot_request_last;
	wire [7:0] loaded_q = (winner_q ? coefficient_data[23:16] : coefficient_data[7:0]);
	wire [7:0] loaded_e = (winner_q ? coefficient_data[31:24] : coefficient_data[15:8]);
	wire load_response = load_pending_q && coefficient_valid;
	wire [7:0] dot = ((mul_product[7:0] ^ mul_product[15:8]) ^ mul_product[23:16]) ^ mul_product[31:24];
	wire [7:0] num_value = (num_tag_q[1] ? 8'd0 : accumulator_q) ^ dot;
	wire [7:0] quot_value = (quot_first_q ? n_data : accumulator_q) ^ dot;
	wire num_acc_write = num_pending_q;
	wire quot_acc_write = state[8] && quot_pending_q;
	wire rem_acc_write = state[9] && rem_pending_q;
	wire acc_use_n = (quot_acc_write && quot_first_q) || (rem_acc_write && rem_tag_q[1]);
	wire acc_use_old = ((num_acc_write && !num_tag_q[1]) || (quot_acc_write && !quot_first_q)) || (rem_acc_write && !rem_tag_q[1]);
	wire [7:0] accumulator_input = (dot ^ ({8 {acc_use_n}} & n_data)) ^ ({8 {acc_use_old}} & accumulator_q);
	wire [7:0] rem_value = (rem_tag_q[1] ? n_data : accumulator_q) ^ dot;
	assign ready = state[1];
	assign coefficient_read = state[2] && coefficient_ready;
	assign coefficient_address = {1'b0, load_issue_q};
	assign anchor_read = state[10] && anchor_ready;
	assign anchor_base = 5'd14 + {1'b0, out_group_q, 2'b00};
	assign inverse_a = (load_response && (loaded_e != 0) ? loaded_e : (e_nonzero_q ? leading_e_q : 8'd1));
	assign message = message_q;
	assign out_valid = state[13];
	assign uncorrectable = out_valid && bad_q;
	wire [46:0] num_word;
	wire [34:0] rem_word;
	wire [31:0] quot_word;
	genvar _gv_kind_1;
	function automatic signed [1:0] sv2v_cast_2_signed;
		input reg signed [1:0] inp;
		sv2v_cast_2_signed = inp;
	endfunction
	generate
		for (_gv_kind_1 = 0; _gv_kind_1 < 2; _gv_kind_1 = _gv_kind_1 + 1) begin : g_cache
			localparam kind = _gv_kind_1;
			genvar _gv_bank_9;
			for (_gv_bank_9 = 0; _gv_bank_9 < 4; _gv_bank_9 = _gv_bank_9 + 1) begin : g_bank
				localparam bank = _gv_bank_9;
				(* ram_style = "distributed" *) reg [7:0] memory [0:3];
				reg [7:0] read_q;
				wire loading = load_response && (load_tag_q[1:0] == sv2v_cast_2_signed(bank));
				wire factor = ((kind == 0) && state[7]) && (power_q[1:0] == sv2v_cast_2_signed(bank));
				wire we = loading || factor;
				wire [1:0] wa = (loading ? load_tag_q[3:2] : power_q[3:2]);
				wire [7:0] wd = (kind == 1 ? loaded_e : (loading ? loaded_q : mul_product[7:0]));
				wire re = cache_re[kind][bank] || ((kind == 0) && cache_re[2][bank]);
				wire [1:0] ra = ((kind == 0) && !cache_re[0][bank] ? cache_ra[2][bank] : cache_ra[kind][bank]);
				wire [3:0] row_select;
				wire [7:0] row_data [0:3];
				wire anchor_cache_request = state[10];
				genvar _gv_row_1;
				for (_gv_row_1 = 0; _gv_row_1 < 4; _gv_row_1 = _gv_row_1 + 1) begin : g_row
					localparam row = _gv_row_1;
					localparam [1:0] ROW = sv2v_cast_2_signed(row);
					localparam [3:0] NEXT_HORNER = sv2v_cast_4_signed(((4 * row) + bank) + 1);
					if (kind == 0) begin : g_qf
						assign row_select[row] = (((((num_request && num_word[28 + bank]) && (num_word[20 + (2 * bank)+:2] == ROW)) || ((quot_request && quot_word[28 + bank]) && (quot_word[20 + (2 * bank)+:2] == ROW))) || ((rem_request && rem_request_job[2 + bank]) && (rem_word[12 + (2 * bank)+:2] == ROW))) || (((bank == 2) && (row == 3)) && anchor_cache_request)) || ((state[11] && (horner_q != 0)) && (horner_q == NEXT_HORNER));
					end
					else begin : g_e
						assign row_select[row] = ((quot_request && quot_word[16 + bank]) && (quot_word[8 + (2 * bank)+:2] == ROW)) || ((rem_request && rem_word[8 + bank]) && (rem_word[2 * bank+:2] == ROW));
					end
					assign row_data[row] = {8 {row_select[row]}} & memory[row];
				end
				wire [7:0] selected_data = ((row_data[0] | row_data[1]) | row_data[2]) | row_data[3];
				always @(negedge clk)
					if (|row_select)
						read_q <= selected_data;
				if ((kind == 0) && (bank == 0)) begin : g_sim_marker
					initial $display("RS RECOVERY ROW DECODE ACTIVE");
				end
				always @(negedge clk)
					if (rst_n) begin
						if (re)
							;
					end
				if ((kind == 0) && (bank == 2)) begin : g_anchor_data_check
					always @(posedge clk)
						if ((rst_n && state[11]) && (horner_q == 14))
							;
				end
				always @(posedge clk)
					if (we)
						memory[wa] <= wd;
				assign cache_data[kind][bank] = read_q;
				if (kind == 0) begin : g_f_bypass
					reg forward_q;
					reg [7:0] positive_hold_q;
					always @(posedge clk) positive_hold_q <= cache_data[2][bank];
					assign horner_data[bank] = positive_hold_q;
					reg [7:0] forward_data_q;
					assign cache_data[2][bank] = (forward_q ? forward_data_q : read_q);
					always @(posedge clk) begin
						forward_q <= factor;
						if (factor)
							forward_data_q <= wd;
					end
					always @(posedge clk)
						if (rst_n) begin
							if (factor)
								;
						end
				end
			end
		end
	endgenerate
	reg [6:0] num_prefetch_address;
	reg [5:0] rem_prefetch_address;
	reg [3:0] quot_prefetch_power;
	reg [1:0] quot_prefetch_group;
	wire factor_rem = state[7] && (power_q == 0);
	wire factor_quot = state[7] && (power_q != 0);
	wire legacy_rem_request = factor_rem || (state[9] && (rem_issue_q < 36));
	reg factor_rem_q;
	reg factor_quot_q;
	reg rem_issue_active_q;
	wire first_factor = ((state[6] && num_pending_q) && (num_tag_q[14:10] == 0)) && num_tag_q[0];
	wire next_factor = (state[8] && quot_pending_q) && quot_last_q;
	always @(posedge clk)
		if (!rst_n || init) begin
			factor_rem_q <= 0;
			factor_quot_q <= 0;
			rem_issue_active_q <= 0;
		end
		else begin
			factor_rem_q <= next_factor && (power_q == 0);
			factor_quot_q <= first_factor || (next_factor && (power_q != 0));
			if (next_factor && (power_q == 0))
				rem_issue_active_q <= 1;
			else if (state[9] && (rem_issue_q == 35))
				rem_issue_active_q <= 0;
		end
	wire factor_rem_issue = factor_rem_q;
	wire factor_quot_issue = factor_quot_q;
	wire selected_rem_request = rem_issue_active_q;
	wire num_drain_last = (state[3] && load_response) && (load_tag_q == 15);
	wire [6:0] early_num = (state[5] && (num_issue_q < 74) ? num_issue_q + 7'd2 : (num_drain_last ? 7'd1 : 7'd0));
	wire [5:0] early_rem = (next_factor && (power_q == 0) ? 6'd1 : (factor_rem_issue ? 6'd2 : (state[9] && (rem_issue_q < 34) ? rem_issue_q + 6'd2 : 6'd0)));
	wire [8:0] recovery_early_address = ((state[2] || state[3]) || state[5] ? {2'b00, early_num} : {3'b010, early_rem});
	wire [9:0] quot_prefetch_address = {degree_q, quot_prefetch_power, quot_prefetch_group};
	hqc_recovery_schedule #(.SHARE_PREFIX_ROM(SHARE_PREFIX_ROM)) u_schedule(
		.shared_prefix_address(shared_prefix_address),
		.shared_prefix_enable(shared_prefix_enable),
		.shared_prefix_real(shared_prefix_real),
		.shared_prefix_coefficient(shared_prefix_coefficient),
		.recover_owner(recover_owner),
		.num_issue(num_request),
		.rst_n(rst_n),
		.num_read_phase(state[3] || state[5]),
		.rem_issue(rem_request),
		.recovery_early_address(recovery_early_address),
		.clk(clk),
		.num_address(num_prefetch_address),
		.rem_address(rem_prefetch_address),
		.quot_address(quot_prefetch_address),
		.num_word(num_word),
		.rem_word(rem_word),
		.quot_word(quot_word)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		num_prefetch_address = (state[5] && (num_issue_q < 75) ? num_issue_q + 1'b1 : 7'd0);
		rem_prefetch_address = (factor_rem_issue ? 6'd1 : (state[9] && (rem_issue_q < 35) ? rem_issue_q + 1'b1 : 6'd0));
		quot_prefetch_power = 14;
		quot_prefetch_group = 0;
		if (factor_quot_issue) begin
			quot_prefetch_power = power_q - 1'b1;
			quot_prefetch_group = 1;
		end
		if (state[8]) begin
			quot_prefetch_power = power_q;
			quot_prefetch_group = quot_issue_group_q + 1'b1;
			if (quot_pending_q && quot_last_q) begin
				quot_prefetch_power = power_q - 1'b1;
				quot_prefetch_group = 0;
			end
		end
	end
	genvar _gv_bank_10;
	generate
		for (_gv_bank_10 = 0; _gv_bank_10 < 4; _gv_bank_10 = _gv_bank_10 + 1) begin : g_a
			localparam bank = _gv_bank_10;
			always @(posedge clk)
				if (num_request && num_word[28 + bank])
					a_data[bank] <= polynomial[num_word[5 * bank+:5]];
		end
	endgenerate
	(* ram_style = "distributed" *) reg [7:0] numerator [0:31];
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(posedge clk) begin
		if (n_re)
			n_data <= numerator[n_ra];
		if (n_we_q)
			numerator[n_wa_q] <= n_wd_q;
		if (anchor_read) begin : sv2v_autoblock_7
			reg signed [31:0] lane;
			for (lane = 0; lane < 4; lane = lane + 1)
				metadata_q[lane] <= metadata[(4 * sv2v_cast_32_signed(out_group_q)) + lane];
		end
	end
	function automatic [1:0] sv2v_cast_2;
		input reg [1:0] inp;
		sv2v_cast_2 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		num_request = state[5];
		num_request_job = num_word[46:32];
		quot_request = factor_quot_issue || (state[8] && !quot_issue_done_q);
		quot_request_power = (state[7] ? power_q - 1'b1 : power_q);
		quot_request_group = (state[7] ? 2'd0 : quot_issue_group_q);
		quot_request_last = quot_word[3];
		rem_request = selected_rem_request;
		rem_request_job = rem_word[34:20];
		num_request_valid = (num_request ? num_word[31:28] : 4'd0);
		quot_request_valid = (quot_request ? quot_word[31:28] : 4'd0);
		quot_request_e_valid = (quot_request ? quot_word[7:4] : 4'd0);
		a_re = 0;
		n_re = 0;
		n_ra = 0;
		begin : sv2v_autoblock_8
			reg signed [31:0] kind;
			for (kind = 0; kind < 3; kind = kind + 1)
				begin
					cache_re[kind] = 0;
					begin : sv2v_autoblock_9
						reg signed [31:0] bank;
						for (bank = 0; bank < 4; bank = bank + 1)
							cache_ra[kind][bank] = 0;
					end
				end
		end
		begin : sv2v_autoblock_10
			reg signed [31:0] bank;
			for (bank = 0; bank < 4; bank = bank + 1)
				begin
					a_ra[bank] = 0;
					if (num_request && num_word[28 + bank]) begin
						cache_re[0][bank] = 1;
						cache_ra[0][bank] = num_word[20 + (2 * bank)+:2];
					end
					if (quot_request) begin
						cache_re[2][bank] = quot_word[28 + bank];
						cache_ra[2][bank] = quot_word[20 + (2 * bank)+:2];
						cache_re[1][bank] = quot_word[16 + bank];
						cache_ra[1][bank] = quot_word[8 + (2 * bank)+:2];
					end
					if (rem_request) begin
						cache_re[2][bank] = rem_request_job[2 + bank];
						cache_ra[2][bank] = rem_word[12 + (2 * bank)+:2];
						cache_re[1][bank] = rem_word[8 + bank];
						cache_ra[1][bank] = rem_word[2 * bank+:2];
					end
				end
		end
		if (((state[6] && num_pending_q) && (num_tag_q[14:10] == 0)) && num_tag_q[0]) begin
			n_re = 1;
			n_ra = {1'b0, degree_q} + 5'd15;
		end
		if (factor_quot_issue) begin
			n_re = 1;
			n_ra = ({1'b0, degree_q} + {1'b0, power_q}) - 1'b1;
		end
		if (rem_request && rem_request_job[1]) begin
			n_re = 1;
			n_ra = rem_request_job[14:10];
		end
		if (anchor_read) begin
			cache_re[2][2] = 1;
			cache_ra[2][2] = 3;
		end
		if (state[11] && (horner_q != 0)) begin
			cache_re[2][(sv2v_cast_32_signed(horner_q) - 1) % 4] = 1;
			cache_ra[2][(sv2v_cast_32_signed(horner_q) - 1) % 4] = sv2v_cast_2_signed((sv2v_cast_32_signed(horner_q) - 1) / 4);
		end
		mul_a = 0;
		mul_b = 0;
		begin : sv2v_autoblock_11
			reg signed [31:0] bank;
			for (bank = 0; bank < 4; bank = bank + 1)
				if (num_product_active[bank]) begin
					mul_a[8 * bank+:8] = mul_a[8 * bank+:8] | cache_data[0][bank];
					mul_b[8 * bank+:8] = mul_b[8 * bank+:8] | a_data[bank];
				end
		end
		begin : sv2v_autoblock_12
			reg signed [31:0] bank;
			for (bank = 0; bank < 4; bank = bank + 1)
				begin
					if (mac_e_valid_q[bank])
						mul_a[8 * bank+:8] = mul_a[8 * bank+:8] | cache_data[1][sv2v_cast_2(mac_rotation_q - sv2v_cast_2_signed(bank))];
					if (mac_f_valid_q[bank])
						mul_b[8 * bank+:8] = mul_b[8 * bank+:8] | cache_data[2][bank];
				end
		end
		if (state[7]) begin
			mul_a[7:0] = mul_a[7:0] | (power_q == 15 ? n_data : accumulator_q);
			mul_b[7:0] = mul_b[7:0] | reciprocal_q;
		end
		mul_a = mul_a | output_a;
		mul_b = mul_b | output_b;
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state <= 14'b00000000000001;
			done <= 0;
			load_pending_q <= 0;
			num_pending_q <= 0;
			quot_pending_q <= 0;
			rem_pending_q <= 0;
			n_we_q <= 0;
			rem_check_q <= 0;
			mac_e_valid_q <= 0;
			mac_f_valid_q <= 0;
			num_valid_q <= 0;
		end
		else begin
			done <= 0;
			n_we_q <= 0;
			rem_check_q <= 0;
			if ((num_acc_write || quot_acc_write) || rem_acc_write)
				accumulator_q <= accumulator_input;
			load_pending_q <= coefficient_read;
			if (coefficient_read)
				load_tag_q <= load_issue_q;
			if (load_response) begin
				if (loaded_e != 0) begin
					degree_q <= load_tag_q;
					leading_e_q <= loaded_e;
					e_nonzero_q <= 1;
				end
				if ((load_tag_q == 15) && (loaded_q != 0))
					bad_q <= 1;
			end
			num_pending_q <= num_request;
			if (num_request)
				num_tag_q <= num_request_job;
			num_valid_q <= (init ? 4'd0 : num_request_valid);
			quot_pending_q <= quot_request;
			if (quot_request) begin
				quot_valid_q <= quot_request_valid;
				quot_e_valid_q <= quot_request_e_valid;
				quot_first_q <= quot_word[2];
				quot_last_q <= quot_request_last;
				e_rotation_q <= quot_word[1:0];
			end
			rem_pending_q <= rem_request;
			if (rem_request)
				rem_tag_q <= rem_request_job;
			mac_e_valid_q <= (init ? 4'd0 : (rem_request ? rem_request_job[5:2] : quot_request_e_valid));
			mac_f_valid_q <= (init ? 4'd0 : (rem_request ? rem_request_job[5:2] : quot_request_valid));
			if (quot_request || rem_request)
				mac_rotation_q <= (rem_request ? rem_request_job[11:10] : quot_word[1:0]);
			if (num_pending_q) begin
				if (num_tag_q[0]) begin
					n_we_q <= 1;
					n_wa_q <= num_tag_q[14:10];
					n_wd_q <= num_value;
				end
			end
			if ((n_we_q && (n_wa_q > ({1'b0, degree_q} + 5'd15))) && (n_wd_q != 0))
				bad_q <= 1;
			if ((rem_check_q && (rem_check_column_q < {1'b0, degree_q})) && (accumulator_q != 0))
				bad_q <= 1;
			if (init) begin
				state <= 14'b00000000000010;
				load_pending_q <= 0;
				num_pending_q <= 0;
				quot_pending_q <= 0;
				rem_pending_q <= 0;
				n_we_q <= 0;
				rem_check_q <= 0;
			end
			else
				case (1'b1)
					state[1]:
						if (start) begin
							winner_q <= winner_row;
							degree_q <= 0;
							leading_e_q <= 0;
							e_nonzero_q <= 0;
							bad_q <= 0;
							message_q <= 0;
							load_issue_q <= 0;
							state <= 14'b00000000000100;
						end
					state[2]:
						if (coefficient_read) begin
							if (load_issue_q == 15)
								state <= 14'b00000000001000;
							else
								load_issue_q <= load_issue_q + 1'b1;
						end
					state[3]:
						if (load_response && (load_tag_q == 15)) begin
							if (!e_nonzero_q && (loaded_e == 0))
								bad_q <= 1;
							reciprocal_q <= inverse_value;
							num_issue_q <= 0;
							state <= 14'b00000000100000;
						end
					state[5]:
						if (num_issue_q == 75)
							state <= 14'b00000001000000;
						else
							num_issue_q <= num_issue_q + 1'b1;
					state[6]:
						if ((num_pending_q && (num_tag_q[14:10] == 0)) && num_tag_q[0]) begin
							power_q <= 15;
							state <= 14'b00000010000000;
						end
					state[7]: begin
						if (power_q == 15)
							f_head_q <= mul_product[7:0];
						if (power_q != 0) begin
							power_q <= power_q - 1'b1;
							quot_issue_group_q <= 1;
							quot_issue_done_q <= quot_request_last;
							state <= 14'b00000100000000;
						end
						else begin
							rem_issue_q <= 1;
							state <= 14'b00001000000000;
						end
					end
					state[8]: begin
						if (quot_request) begin
							if (quot_request_last)
								quot_issue_done_q <= 1;
							else
								quot_issue_group_q <= quot_issue_group_q + 1'b1;
						end
						if (quot_pending_q && quot_last_q)
							state <= 14'b00000010000000;
					end
					state[9]: begin
						if (rem_request)
							rem_issue_q <= rem_issue_q + 1'b1;
						if (rem_pending_q) begin
							if (rem_tag_q[0]) begin
								rem_check_q <= 1;
								rem_check_column_q <= rem_tag_q[14:10];
							end
							if ((rem_tag_q[14:10] == 14) && rem_tag_q[0]) begin
								out_group_q <= 0;
								state <= 14'b00010000000000;
							end
						end
					end
					state[10]:
						if (anchor_ready) begin
							begin : sv2v_autoblock_13
								reg signed [31:0] lane;
								for (lane = 0; lane < 4; lane = lane + 1)
									output_acc_q[lane] <= f_head_q;
							end
							horner_q <= 14;
							state <= 14'b00100000000000;
						end
					state[11]: begin
						begin : sv2v_autoblock_14
							reg signed [31:0] lane;
							for (lane = 0; lane < 4; lane = lane + 1)
								output_acc_q[lane] <= mul_product[8 * lane+:8] ^ horner_data[horner_q[1:0]];
						end
						if (horner_q == 0)
							state <= 14'b01000000000000;
						else
							horner_q <= horner_q - 1'b1;
					end
					state[12]: begin
						begin : sv2v_autoblock_15
							reg signed [31:0] lane;
							for (lane = 0; lane < 4; lane = lane + 1)
								message_q[8 * ((4 * sv2v_cast_32_signed(out_group_q)) + lane)+:8] <= (bad_q ? 8'd0 : mul_product[8 * lane+:8]);
						end
						if (out_group_q == 3)
							state <= 14'b10000000000000;
						else begin
							out_group_q <= out_group_q + 1'b1;
							state <= 14'b00010000000000;
						end
					end
					state[13]:
						if (out_ready) begin
							state <= 14'b00000000000010;
							done <= 1;
						end
					default:
						;
				endcase
		end
	reg [9:0] quot_debug_tag_q;
	always @(posedge clk) quot_debug_tag_q <= quot_prefetch_address;
	always @(posedge clk)
		if (rst_n) begin
			if (!num_pending_q)
				;
			if (num_request)
				;
			if (rem_request)
				;
			if (quot_request)
				;
			if (state[8])
				;
			if (!mac_active)
				;
			if (state[8] && quot_pending_q)
				;
			if (state[9] && rem_pending_q)
				;
			if (start)
				;
			if (n_we_q && n_re)
				;
			if ((num_pending_q || (state[8] && quot_pending_q)) || (state[9] && rem_pending_q))
				;
			if (state[11] && (horner_q == 14))
				;
		end
	initial _sv2v_0 = 0;
endmodule
