// hqc_rs_fast.v
// 作用：执行 RS 编码或译码，处理输入输出握手和不可纠正状态。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 048e491。

module hqc_rs_fast (
	clk,
	rst_n,
	start,
	decode,
	in_word,
	in_keep,
	in_valid,
	in_last,
	in_ready,
	out_word,
	out_keep,
	out_valid,
	out_last,
	out_ready,
	uncorrectable,
	busy,
	done
);
	reg _sv2v_0;
	parameter signed [31:0] GF_LANES = 2;
	parameter [0:0] CONST_NETWORK = 1;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire decode;
	input wire [127:0] in_word;
	input wire [15:0] in_keep;
	input wire in_valid;
	input wire in_last;
	output wire in_ready;
	output wire [127:0] out_word;
	output wire [15:0] out_keep;
	output wire out_valid;
	output wire out_last;
	input wire out_ready;
	output wire uncorrectable;
	output wire busy;
	output wire done;
	localparam signed [31:0] N1 = 46;
	localparam signed [31:0] K = 16;
	localparam signed [31:0] T = 15;
	localparam signed [31:0] NSYND = 30;
	localparam signed [31:0] GF_GROUPS = ((T + GF_LANES) - 1) / GF_LANES;
	localparam signed [31:0] GF_GROUP_W = (GF_GROUPS > 1 ? $clog2(GF_GROUPS) : 1);
	localparam [239:0] RS_POLY = 240'h59459974b0756f4b49e9f2e941d2158b67ad437669d2ae6e4a45e452ffb5;
	localparam [239:0] ALPHA_POW = 240'h020408102040801d3a74e8cd8713264c982d5ab475eac98f03060c183060;
	localparam [119:0] ALPHA_INV_POW = 120'h8e47add86c361b83cfe9fa7db0582c;
	(* fsm_encoding = "one_hot" *) reg [5:0] state_q;
	(* fsm_encoding = "one_hot" *) reg [5:0] state_d;
	reg [GF_GROUP_W - 1:0] gf_group_q;
	reg gf_vector;
	wire gf_last = gf_group_q == 0;
	reg decode_q;
	reg [1:0] input_word_q;
	reg [1:0] output_word_q;
	reg [1:0] output_count_q;
	reg [4:0] enc_i_q;
	reg [5:0] symbol_i_q;
	reg [5:0] mu_q;
	reg [5:0] chien_pos_q;
	reg [4:0] root_count_q;
	reg [4:0] root_total_q;
	reg [4:0] z_i_q;
	reg [4:0] num_i_q;
	reg [4:0] den_k_q;
	reg [4:0] mag_i_q;
	reg [4:0] corr_i_q;
	reg [7:0] message_q [0:15];
	reg [7:0] parity_q [0:29];
	reg [7:0] codeword_q [0:45];
	reg [7:0] syndrome_q [0:29];
	reg [7:0] check_syndrome_q [0:29];
	reg [7:0] sigma_q [0:15];
	reg [7:0] x_sigma_q [0:15];
	reg [7:0] z_q [0:15];
	reg [7:0] x_power_q [0:15];
	reg [7:0] root_x_q [0:14];
	reg [7:0] beta_q [0:14];
	reg [5:0] root_pos_q [0:14];
	reg [7:0] numerator_q [0:14];
	reg [7:0] denominator_q [0:14];
	reg [7:0] factor_q [0:14];
	reg [7:0] magnitude_q [0:14];
	reg [7:0] reduce_product_q [0:14];
	reg [7:0] chien_advance_q [0:14];
	reg [7:0] bm_syndrome_q [0:14];
	reg [7:0] den_beta_q [0:14];
	reg [127:0] output_q [0:2];
	reg [15:0] pp_q;
	reg [5:0] degree_q;
	reg [5:0] degree_p_q;
	reg [7:0] discrepancy_q;
	reg [7:0] discrepancy_p_q;
	reg [7:0] ratio_q;
	reg [7:0] bm_syndrome_base_q;
	reg [7:0] z_base_q;
	reg [7:0] num_z_q;
	reg [4:0] z_target_q;
	reg [7:0] magnitude_num_q;
	reg [7:0] magnitude_den_q;
	reg [7:0] magnitude_value_q;
	reg [5:0] corr_pos_q;
	reg [7:0] corr_value_q;
	reg [7:0] xneg_q;
	reg [7:0] beta_pos_q;
	reg uncorrectable_q;
	reg check_final_nonzero;
	reg root_now_q;
	reg [7:0] const_a [0:29];
	reg [7:0] const_b [0:29];
	wire [7:0] const_p [0:29];
	reg [7:0] gen_a [0:14];
	reg [7:0] gen_b [0:14];
	wire [7:0] gen_p [0:14];
	reg [7:0] folded_a [0:GF_LANES - 1];
	reg [7:0] folded_b [0:GF_LANES - 1];
	wire [7:0] folded_p [0:GF_LANES - 1];
	reg [7:0] inv_a;
	wire [7:0] inv_p;
	reg [7:0] bm_disc_value;
	reg [7:0] chien_value;
	reg [7:0] z_value;
	wire root_now;
	wire [4:0] root_count_next;
	wire bm_degree_increase;
	wire [15:0] bm_x_degree;
	function automatic [7:0] coefficient_mask;
		input reg [7:0] coefficient;
		input integer output_bit;
		reg [7:0] column;
		begin
			column = coefficient;
			begin : sv2v_autoblock_1
				reg signed [31:0] input_bit;
				for (input_bit = 0; input_bit < 8; input_bit = input_bit + 1)
					begin
						coefficient_mask[input_bit] = column[output_bit];
						column = {column[6:0], 1'b0} ^ (8'h1d & {8 {column[7]}});
					end
			end
		end
	endfunction
	wire [7:0] encode_operand = message_q[15 - enc_i_q] ^ parity_q[29];
	genvar _gv_lane_4;
	generate
		for (_gv_lane_4 = 0; _gv_lane_4 < 30; _gv_lane_4 = _gv_lane_4 + 1) begin : g_const_mul
			localparam lane = _gv_lane_4;
			if (CONST_NETWORK) begin : g_linear
				wire [7:0] encode_product;
				wire [7:0] syndrome_product;
				wire [7:0] syndrome_operand = (state_q == 6'd35 ? check_syndrome_q[lane] : syndrome_q[lane]);
				genvar _gv_output_bit_1;
				for (_gv_output_bit_1 = 0; _gv_output_bit_1 < 8; _gv_output_bit_1 = _gv_output_bit_1 + 1) begin : g_bit
					localparam output_bit = _gv_output_bit_1;
					localparam [7:0] ENCODE_MASK = coefficient_mask(RS_POLY[(29 - lane) * 8+:8], output_bit);
					localparam [7:0] SYNDROME_MASK = coefficient_mask(ALPHA_POW[(29 - lane) * 8+:8], output_bit);
					assign encode_product[output_bit] = ^(encode_operand & ENCODE_MASK);
					assign syndrome_product[output_bit] = ^(syndrome_operand & SYNDROME_MASK);
				end
				assign const_p[lane] = (state_q == 6'd2 ? encode_product : ((state_q == 6'd5) || (state_q == 6'd35) ? syndrome_product : 8'b00000000));
			end
			else begin : g_variable
				gf256_mul u_mul(
					.a(const_a[lane]),
					.b(const_b[lane]),
					.p(const_p[lane])
				);
			end
		end
		for (_gv_lane_4 = 0; _gv_lane_4 < GF_LANES; _gv_lane_4 = _gv_lane_4 + 1) begin : g_general_mul
			localparam lane = _gv_lane_4;
			gf256_mul u_mul(
				.a(folded_a[lane]),
				.b(folded_b[lane]),
				.p(folded_p[lane])
			);
		end
		for (_gv_lane_4 = 0; _gv_lane_4 < T; _gv_lane_4 = _gv_lane_4 + 1) begin : g_general_results
			localparam lane = _gv_lane_4;
			assign gen_p[lane] = folded_p[lane % GF_LANES];
		end
	endgenerate
	gf256_inv u_inv(
		.a(inv_a),
		.inv(inv_p)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		gf_vector = (((((((state_q == 6'd8) || (state_q == 6'd10)) || (state_q == 6'd13)) || (state_q == 6'd14)) || (state_q == 6'd18)) || (state_q == 6'd22)) || (state_q == 6'd25)) || (state_q == 6'd26);
		begin : sv2v_autoblock_2
			reg signed [31:0] unit_id;
			for (unit_id = 0; unit_id < GF_LANES; unit_id = unit_id + 1)
				begin
					folded_a[unit_id] = 1'sb0;
					folded_b[unit_id] = 1'sb0;
				end
		end
		begin : sv2v_autoblock_3
			reg signed [31:0] coefficient;
			for (coefficient = 0; coefficient < T; coefficient = coefficient + 1)
				if ((gf_vector && ((coefficient / GF_LANES) == gf_group_q)) || (!gf_vector && (coefficient < GF_LANES))) begin
					folded_a[coefficient % GF_LANES] = gen_a[coefficient];
					folded_b[coefficient % GF_LANES] = gen_b[coefficient];
				end
		end
	end
	function automatic signed [GF_GROUP_W - 1:0] sv2v_cast_549E6_signed;
		input reg signed [GF_GROUP_W - 1:0] inp;
		sv2v_cast_549E6_signed = inp;
	endfunction
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			gf_group_q <= sv2v_cast_549E6_signed(GF_GROUPS - 1);
		else if (!gf_vector || gf_last)
			gf_group_q <= sv2v_cast_549E6_signed(GF_GROUPS - 1);
		else
			gf_group_q <= gf_group_q - 1'b1;
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_4
			reg signed [31:0] i;
			for (i = 0; i < 30; i = i + 1)
				begin
					const_a[i] = 8'd0;
					const_b[i] = 8'd0;
				end
		end
		begin : sv2v_autoblock_5
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				begin
					gen_a[i] = 8'd0;
					gen_b[i] = 8'd0;
				end
		end
		inv_a = 8'd0;
		(* full_case, parallel_case *)
		case (state_q)
			6'd2: begin : sv2v_autoblock_6
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					begin
						const_a[i] = message_q[15 - enc_i_q] ^ parity_q[29];
						const_b[i] = RS_POLY[(29 - i) * 8+:8];
					end
			end
			6'd5: begin : sv2v_autoblock_7
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					begin
						const_a[i] = syndrome_q[i];
						const_b[i] = ALPHA_POW[(29 - i) * 8+:8];
					end
			end
			6'd7: begin
				inv_a = discrepancy_p_q;
				gen_a[0] = discrepancy_q;
				gen_b[0] = inv_p;
			end
			6'd8: begin : sv2v_autoblock_8
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					begin
						gen_a[i] = ratio_q;
						gen_b[i] = x_sigma_q[i + 1];
					end
			end
			6'd10: begin : sv2v_autoblock_9
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					if ((i + 1) <= mu_q) begin
						gen_a[i] = sigma_q[i + 1];
						gen_b[i] = bm_syndrome_q[i];
					end
			end
			6'd13: begin : sv2v_autoblock_10
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					begin
						gen_a[i] = sigma_q[i + 1];
						gen_b[i] = x_power_q[i + 1];
					end
			end
			6'd14: begin : sv2v_autoblock_11
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					begin
						gen_a[i] = x_power_q[i + 1];
						gen_b[i] = ALPHA_INV_POW[(14 - i) * 8+:8];
					end
			end
			6'd18: begin : sv2v_autoblock_12
				reg signed [31:0] i;
				for (i = 0; i < 14; i = i + 1)
					if ((i + 1) < z_i_q) begin
						gen_a[i] = sigma_q[i + 1];
						gen_b[i] = bm_syndrome_q[i];
					end
			end
			6'd22: begin : sv2v_autoblock_13
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					begin
						gen_a[i] = numerator_q[i];
						gen_b[i] = root_x_q[i];
					end
			end
			6'd25: begin : sv2v_autoblock_14
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					begin
						gen_a[i] = root_x_q[i];
						gen_b[i] = den_beta_q[i];
					end
			end
			6'd26: begin : sv2v_autoblock_15
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					begin
						gen_a[i] = denominator_q[i];
						gen_b[i] = factor_q[i];
					end
			end
			6'd29: begin
				inv_a = magnitude_den_q;
				gen_a[0] = magnitude_num_q;
				gen_b[0] = inv_p;
			end
			6'd35: begin : sv2v_autoblock_16
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					begin
						const_a[i] = check_syndrome_q[i];
						const_b[i] = ALPHA_POW[(29 - i) * 8+:8];
					end
			end
			default:
				;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		bm_disc_value = bm_syndrome_base_q;
		begin : sv2v_autoblock_17
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				if ((i + 1) <= mu_q)
					bm_disc_value = bm_disc_value ^ reduce_product_q[i];
		end
		chien_value = sigma_q[0];
		begin : sv2v_autoblock_18
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				chien_value = chien_value ^ reduce_product_q[i];
		end
		z_value = z_base_q;
		begin : sv2v_autoblock_19
			reg signed [31:0] i;
			for (i = 0; i < 14; i = i + 1)
				if ((i + 1) < z_i_q)
					z_value = z_value ^ reduce_product_q[i];
		end
	end
	assign root_now = chien_value == 8'd0;
	assign root_count_next = root_count_q + root_now_q;
	assign bm_x_degree = (mu_q - pp_q) + degree_p_q;
	assign bm_degree_increase = (discrepancy_q != 8'd0) && (bm_x_degree > degree_q);
	always @(*) begin
		if (_sv2v_0)
			;
		check_final_nonzero = 1'b0;
		begin : sv2v_autoblock_20
			reg signed [31:0] i;
			for (i = 0; i < 30; i = i + 1)
				check_final_nonzero = check_final_nonzero | (check_syndrome_q[i] != 8'd0);
		end
	end
	always @(*) begin
		if (_sv2v_0)
			;
		state_d = state_q;
		(* full_case, parallel_case *)
		case (state_q)
			6'd0:
				if (start)
					state_d = 6'd1;
			6'd1:
				if ((in_valid && in_ready) && in_last)
					state_d = (decode_q ? 6'd4 : 6'd2);
			6'd2:
				if (enc_i_q == 15)
					state_d = 6'd3;
			6'd3: state_d = 6'd38;
			6'd4: state_d = 6'd5;
			6'd5:
				if (symbol_i_q == 0)
					state_d = 6'd6;
			6'd6: state_d = 6'd7;
			6'd7: state_d = 6'd8;
			6'd8: state_d = (mu_q == 29 ? 6'd12 : 6'd9);
			6'd9: state_d = 6'd10;
			6'd10: state_d = 6'd11;
			6'd11: state_d = 6'd7;
			6'd12: state_d = 6'd13;
			6'd13: state_d = 6'd14;
			6'd14: state_d = 6'd15;
			6'd15: state_d = (chien_pos_q == 45 ? 6'd16 : 6'd13);
			6'd16: state_d = 6'd17;
			6'd17: state_d = 6'd18;
			6'd18: state_d = 6'd19;
			6'd19: state_d = (z_i_q == 15 ? 6'd20 : 6'd17);
			6'd20: state_d = 6'd21;
			6'd21: state_d = 6'd22;
			6'd22: state_d = (num_i_q == 0 ? 6'd23 : 6'd21);
			6'd23: state_d = 6'd24;
			6'd24: state_d = 6'd25;
			6'd25: state_d = 6'd26;
			6'd26:
				if (den_k_q == 14)
					state_d = 6'd27;
				else
					state_d = 6'd24;
			6'd27: state_d = 6'd28;
			6'd28: state_d = 6'd29;
			6'd29: state_d = 6'd30;
			6'd30: state_d = (mag_i_q == 14 ? 6'd31 : 6'd28);
			6'd31: state_d = 6'd32;
			6'd32: state_d = 6'd33;
			6'd33: state_d = (corr_i_q == 14 ? 6'd34 : 6'd32);
			6'd34: state_d = 6'd35;
			6'd35:
				if (symbol_i_q == 0)
					state_d = 6'd36;
			6'd36: state_d = 6'd37;
			6'd37: state_d = 6'd38;
			6'd38:
				if ((out_valid && out_ready) && out_last)
					state_d = 6'd39;
			6'd39: state_d = 6'd0;
			default: state_d = 6'd0;
		endcase
		if (gf_vector && !gf_last)
			state_d = state_q;
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			state_q <= 6'd0;
		else
			state_q <= state_d;
	assign in_ready = state_q == 6'd1;
	assign out_valid = state_q == 6'd38;
	assign out_word = output_q[output_word_q];
	assign out_keep = ((output_count_q == 3) && (output_word_q == 2) ? 16'h3fff : 16'hffff);
	assign out_last = (state_q == 6'd38) && (output_word_q == (output_count_q - 1'b1));
	assign busy = state_q != 6'd0;
	assign done = state_q == 6'd39;
	assign uncorrectable = ((state_q == 6'd38) || (state_q == 6'd39) ? uncorrectable_q : 1'b0);
	always @(posedge clk) begin
		if ((state_q == 6'd0) && start) begin
			decode_q <= decode;
			input_word_q <= 1'sb0;
			output_word_q <= 1'sb0;
			enc_i_q <= 1'sb0;
			uncorrectable_q <= 1'b0;
			begin : sv2v_autoblock_21
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					parity_q[i] <= 8'd0;
			end
		end
		if (((state_q == 6'd1) && in_valid) && in_ready) begin
			begin : sv2v_autoblock_22
				reg signed [31:0] i;
				for (i = 0; i < 16; i = i + 1)
					if (in_keep[i]) begin
						if (decode_q)
							codeword_q[(16 * input_word_q) + i] <= in_word[8 * i+:8];
						else
							message_q[i] <= in_word[8 * i+:8];
					end
			end
			if (!in_last)
				input_word_q <= input_word_q + 1'b1;
		end
		if (state_q == 6'd2) begin
			parity_q[0] <= const_p[0];
			begin : sv2v_autoblock_23
				reg signed [31:0] i;
				for (i = 1; i < 30; i = i + 1)
					parity_q[i] <= parity_q[i - 1] ^ const_p[i];
			end
			if (enc_i_q != 15)
				enc_i_q <= enc_i_q + 1'b1;
		end
		if (state_q == 6'd3) begin
			output_q[0] <= 1'sb0;
			output_q[1] <= 1'sb0;
			output_q[2] <= 1'sb0;
			begin : sv2v_autoblock_24
				reg signed [31:0] i;
				for (i = 0; i < 16; i = i + 1)
					output_q[0][8 * i+:8] <= parity_q[i];
			end
			begin : sv2v_autoblock_25
				reg signed [31:0] i;
				for (i = 0; i < 14; i = i + 1)
					output_q[1][8 * i+:8] <= parity_q[i + 16];
			end
			output_q[1][112+:8] <= message_q[0];
			output_q[1][120+:8] <= message_q[1];
			begin : sv2v_autoblock_26
				reg signed [31:0] i;
				for (i = 0; i < 14; i = i + 1)
					output_q[2][8 * i+:8] <= message_q[i + 2];
			end
			output_word_q <= 1'sb0;
			output_count_q <= 3;
		end
		if (state_q == 6'd4) begin
			begin : sv2v_autoblock_27
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					syndrome_q[i] <= 8'd0;
			end
			symbol_i_q <= 45;
		end
		else if (state_q == 6'd5) begin
			begin : sv2v_autoblock_28
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					syndrome_q[i] <= const_p[i] ^ codeword_q[45];
			end
			if (symbol_i_q != 0)
				symbol_i_q <= symbol_i_q - 1'b1;
		end
		if (state_q == 6'd6) begin
			begin : sv2v_autoblock_29
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					bm_syndrome_q[i] <= 1'sb0;
			end
			begin : sv2v_autoblock_30
				reg signed [31:0] i;
				for (i = 0; i < 16; i = i + 1)
					begin
						sigma_q[i] <= (i == 0 ? 8'd1 : 8'd0);
						x_sigma_q[i] <= (i == 1 ? 8'd1 : 8'd0);
					end
			end
			pp_q <= 16'hffff;
			discrepancy_p_q <= 8'd1;
			discrepancy_q <= syndrome_q[0];
			degree_q <= 1'sb0;
			degree_p_q <= 1'sb0;
			mu_q <= 1'sb0;
		end
		else if (state_q == 6'd7)
			ratio_q <= gen_p[0];
		else if (state_q == 6'd8) begin
			begin : sv2v_autoblock_31
				reg signed [31:0] i;
				for (i = 1; i < 16; i = i + 1)
					if (((i - 1) / GF_LANES) == gf_group_q) begin
						if (i <= (mu_q + 1))
							sigma_q[i] <= sigma_q[i] ^ gen_p[i - 1];
						if (mu_q != 29)
							x_sigma_q[i] <= (bm_degree_increase ? sigma_q[i - 1] : x_sigma_q[i - 1]);
					end
			end
			if (gf_last && bm_degree_increase) begin
				degree_q <= bm_x_degree[5:0];
				if (mu_q != 29) begin
					pp_q <= mu_q;
					discrepancy_p_q <= discrepancy_q;
					degree_p_q <= degree_q;
				end
			end
			if (gf_last && (mu_q != 29))
				mu_q <= mu_q + 1'b1;
		end
		else if (state_q == 6'd9) begin
			bm_syndrome_base_q <= syndrome_q[1];
			bm_syndrome_q[0] <= syndrome_q[0];
			begin : sv2v_autoblock_32
				reg signed [31:0] i;
				for (i = 1; i < 15; i = i + 1)
					bm_syndrome_q[i] <= bm_syndrome_q[i - 1];
			end
		end
		else if (state_q == 6'd10) begin : sv2v_autoblock_33
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				if ((i / GF_LANES) == gf_group_q)
					reduce_product_q[i] <= gen_p[i];
		end
		else if (state_q == 6'd11)
			discrepancy_q <= bm_disc_value;
		if (state_q == 6'd12) begin
			begin : sv2v_autoblock_34
				reg signed [31:0] i;
				for (i = 0; i < 16; i = i + 1)
					x_power_q[i] <= 8'd1;
			end
			begin : sv2v_autoblock_35
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					begin
						beta_q[i] <= 8'd0;
						root_x_q[i] <= 8'd0;
						root_pos_q[i] <= 1'sb0;
					end
			end
			xneg_q <= 8'd1;
			beta_pos_q <= 8'd1;
			chien_pos_q <= 1'sb0;
			root_count_q <= 1'sb0;
		end
		else if (state_q == 6'd13) begin : sv2v_autoblock_36
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				if ((i / GF_LANES) == gf_group_q)
					reduce_product_q[i] <= gen_p[i];
		end
		else if (state_q == 6'd14) begin
			root_now_q <= root_now;
			begin : sv2v_autoblock_37
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					if ((i / GF_LANES) == gf_group_q)
						chien_advance_q[i] <= gen_p[i];
			end
		end
		else if (state_q == 6'd15) begin
			if (root_now_q && (root_count_q < 15)) begin
				root_x_q[root_count_q] <= xneg_q;
				beta_q[root_count_q] <= beta_pos_q;
				root_pos_q[root_count_q] <= chien_pos_q;
			end
			if (root_now_q)
				root_count_q <= root_count_next;
			if (chien_pos_q == 45) begin
				root_total_q <= root_count_next;
				uncorrectable_q <= (root_count_next != degree_q) || (root_count_next > 15);
			end
			else begin
				x_power_q[0] <= 8'd1;
				begin : sv2v_autoblock_38
					reg signed [31:0] i;
					for (i = 1; i < 16; i = i + 1)
						x_power_q[i] <= chien_advance_q[i - 1];
				end
				xneg_q <= chien_advance_q[0];
				beta_pos_q <= {beta_pos_q[6:0], 1'b0} ^ (beta_pos_q[7] ? 8'h1d : 8'h00);
				chien_pos_q <= chien_pos_q + 1'b1;
			end
		end
		if (state_q == 6'd16) begin
			z_q[0] <= 8'd1;
			z_q[1] <= (degree_q >= 1 ? sigma_q[1] : 8'd0) ^ syndrome_q[0];
			begin : sv2v_autoblock_39
				reg signed [31:0] i;
				for (i = 2; i < 16; i = i + 1)
					z_q[i] <= (i <= degree_q ? sigma_q[i] : 8'd0);
			end
			z_i_q <= 2;
			begin : sv2v_autoblock_40
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					bm_syndrome_q[i] <= 1'sb0;
			end
		end
		else if (state_q == 6'd17) begin
			z_base_q <= sigma_q[z_i_q] ^ syndrome_q[1];
			z_target_q <= z_i_q;
			bm_syndrome_q[0] <= syndrome_q[0];
			begin : sv2v_autoblock_41
				reg signed [31:0] i;
				for (i = 1; i < 15; i = i + 1)
					bm_syndrome_q[i] <= bm_syndrome_q[i - 1];
			end
		end
		else if (state_q == 6'd18) begin : sv2v_autoblock_42
			reg signed [31:0] i;
			for (i = 0; i < 14; i = i + 1)
				if ((i / GF_LANES) == gf_group_q)
					reduce_product_q[i] <= gen_p[i];
		end
		else if (state_q == 6'd19) begin
			if (z_target_q <= degree_q)
				z_q[z_target_q] <= z_value;
			else
				z_q[z_target_q] <= 8'd0;
			if (z_i_q != 15)
				z_i_q <= z_i_q + 1'b1;
		end
		if (state_q == 6'd20) begin
			begin : sv2v_autoblock_43
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					numerator_q[i] <= z_q[15];
			end
			num_i_q <= 14;
		end
		else if (state_q == 6'd21)
			num_z_q <= z_q[num_i_q];
		else if (state_q == 6'd22) begin
			begin : sv2v_autoblock_44
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					if ((i / GF_LANES) == gf_group_q)
						numerator_q[i] <= gen_p[i] ^ num_z_q;
			end
			if (gf_last && (num_i_q != 0))
				num_i_q <= num_i_q - 1'b1;
		end
		if (state_q == 6'd23) begin
			begin : sv2v_autoblock_45
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					denominator_q[i] <= 8'd1;
			end
			den_k_q <= 1;
		end
		else if (state_q == 6'd24) begin : sv2v_autoblock_46
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				begin
					den_beta_q[i] <= beta_q[(i + 1) % 15];
					beta_q[i] <= beta_q[(i + 1) % 15];
				end
		end
		else if (state_q == 6'd25) begin : sv2v_autoblock_47
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				if ((i / GF_LANES) == gf_group_q)
					factor_q[i] <= 8'd1 ^ gen_p[i];
		end
		else if (state_q == 6'd26) begin
			begin : sv2v_autoblock_48
				reg signed [31:0] i;
				for (i = 0; i < 15; i = i + 1)
					if ((i / GF_LANES) == gf_group_q)
						denominator_q[i] <= gen_p[i];
			end
			if (gf_last && (den_k_q != 14))
				den_k_q <= den_k_q + 1'b1;
		end
		if (state_q == 6'd27)
			mag_i_q <= 1'sb0;
		else if (state_q == 6'd28) begin
			magnitude_num_q <= numerator_q[mag_i_q];
			magnitude_den_q <= denominator_q[mag_i_q];
		end
		else if (state_q == 6'd29)
			magnitude_value_q <= gen_p[0];
		else if (state_q == 6'd30) begin
			magnitude_q[mag_i_q] <= (mag_i_q < root_total_q ? magnitude_value_q : 8'd0);
			if (mag_i_q != 14)
				mag_i_q <= mag_i_q + 1'b1;
		end
		if (state_q == 6'd31)
			corr_i_q <= 1'sb0;
		else if (state_q == 6'd32) begin
			corr_pos_q <= root_pos_q[corr_i_q];
			corr_value_q <= magnitude_q[corr_i_q];
		end
		else if (state_q == 6'd33) begin
			if (corr_i_q < root_total_q)
				codeword_q[corr_pos_q] <= codeword_q[corr_pos_q] ^ corr_value_q;
			if (corr_i_q != 14)
				corr_i_q <= corr_i_q + 1'b1;
		end
		if (state_q == 6'd34) begin
			begin : sv2v_autoblock_49
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					check_syndrome_q[i] <= 8'd0;
			end
			symbol_i_q <= 45;
		end
		else if (state_q == 6'd35) begin
			begin : sv2v_autoblock_50
				reg signed [31:0] i;
				for (i = 0; i < 30; i = i + 1)
					check_syndrome_q[i] <= const_p[i] ^ codeword_q[45];
			end
			if (symbol_i_q != 0)
				symbol_i_q <= symbol_i_q - 1'b1;
		end
		else if (state_q == 6'd36)
			uncorrectable_q <= uncorrectable_q || check_final_nonzero;
		if (state_q == 6'd37) begin
			output_q[0] <= 1'sb0;
			begin : sv2v_autoblock_51
				reg signed [31:0] i;
				for (i = 0; i < 16; i = i + 1)
					output_q[0][8 * i+:8] <= codeword_q[30 + i];
			end
			output_word_q <= 1'sb0;
			output_count_q <= 1;
		end
		if (((state_q == 6'd38) && out_valid) && out_ready) begin
			if (!out_last)
				output_word_q <= output_word_q + 1'b1;
		end
		if (((state_q == 6'd9) || (state_q == 6'd12)) || (state_q == 6'd17)) begin
			begin : sv2v_autoblock_52
				reg signed [31:0] i;
				for (i = 0; i < 29; i = i + 1)
					syndrome_q[i] <= syndrome_q[i + 1];
			end
			syndrome_q[29] <= syndrome_q[0];
		end
		if ((state_q == 6'd5) || (state_q == 6'd35)) begin
			codeword_q[0] <= codeword_q[45];
			begin : sv2v_autoblock_53
				reg signed [31:0] i;
				for (i = 1; i < 46; i = i + 1)
					codeword_q[i] <= codeword_q[i - 1];
			end
		end
	end
	initial _sv2v_0 = 0;
endmodule
