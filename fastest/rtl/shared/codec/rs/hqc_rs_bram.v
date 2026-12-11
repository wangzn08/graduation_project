// hqc_rs_bram.v
// 作用：使用存储器保存 RS 中间量，支持流式输入输出和编译码控制。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 8f393f9。

module hqc_rs_bram (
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
	parameter [0:0] SYMBOL_STREAM = 0;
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
	localparam [0:0] ACTIVE_SPAN = 0;
	localparam [239:0] RS_POLY = 240'h59459974b0756f4b49e9f2e941d2158b67ad437669d2ae6e4a45e452ffb5;
	localparam [239:0] ALPHA_POW = 240'h020408102040801d3a74e8cd8713264c982d5ab475eac98f03060c183060;
	localparam [119:0] ALPHA_INV = 120'h8e47add86c361b83cfe9fa7db0582c;
	localparam signed [31:0] SIG = 0;
	localparam signed [31:0] XSIG = 1;
	localparam signed [31:0] Z = 2;
	localparam signed [31:0] ROOT = 3;
	localparam signed [31:0] BETA = 4;
	localparam signed [31:0] NUM = 5;
	localparam signed [31:0] DEN = 6;
	localparam signed [31:0] FACTOR = 7;
	localparam signed [31:0] MAG = 8;
	localparam signed [31:0] POS = 9;
	reg [5:0] state_q;
	reg [2:0] vector_q;
	reg decode_q;
	reg uncorrectable_q;
	reg [1:0] input_word_q;
	reg [1:0] output_word_q;
	reg [1:0] output_count_q;
	reg [4:0] enc_i_q;
	reg [5:0] symbol_i_q;
	reg [5:0] mu_q;
	reg [5:0] degree_q;
	reg [5:0] degree_p_q;
	reg [5:0] chien_pos_q;
	reg [4:0] root_count_q;
	reg [4:0] root_total_q;
	reg [4:0] z_i_q;
	reg [4:0] num_i_q;
	reg [4:0] den_j_q;
	reg [4:0] mag_i_q;
	reg [4:0] corr_i_q;
	reg [15:0] pp_q;
	reg [7:0] discrepancy_q;
	reg [7:0] discrepancy_p_q;
	reg [7:0] ratio_q;
	reg [7:0] xneg_q;
	reg [7:0] beta_pos_q;
	reg [7:0] beta_scalar_q;
	reg [7:0] num_z_q;
	reg [7:0] num_initial_q;
	reg [7:0] magnitude_num_q;
	reg [7:0] magnitude_den_q;
	reg [7:0] magnitude_value_q;
	localparam [0:0] PAIR_DEN = 0;
	reg [3:0] pair_i_q;
	reg [3:0] pair_j_q;
	reg [7:0] beta14_q;
	reg [7:0] scale_q;
	reg [7:0] pair_scale_q [0:14];
	reg [7:0] pair_den_q [0:14];
	localparam [0:0] PAIR_COMPACT = 0;
	(* ram_style = "distributed" *) reg [7:0] pair_beta_q [0:15];
	wire [7:0] beta14_next;
	wire [7:0] pair_beta_i = pair_beta_q[pair_i_q];
	wire [7:0] pair_beta_j = pair_beta_q[pair_j_q];
	wire [7:0] pair_difference = pair_beta_i ^ pair_beta_j;
	wire [7:0] magnitude_scale;
	reg [5:0] corr_pos_q;
	reg [7:0] corr_value_q;
	reg [7:0] dot_q;
	reg root_now_q;
	reg [2:0] fill_group_q;
	reg [2:0] issue_group_q;
	reg [2:0] read_group_q;
	reg [2:0] pipe_group_q;
	reg issue_active_q;
	reg pipe_valid_q;
	reg [7:0] pipe_a_q [0:1];
	reg [7:0] pipe_b_q [0:1];
	reg [7:0] pipe_sigma_q [0:1];
	reg [7:0] message_q [0:15];
	reg [7:0] codeword_q [0:45];
	reg [7:0] syndrome_q [0:29];
	reg [7:0] history_q [0:14];
	reg [7:0] chien_term_q [0:14];
	wire [7:0] check_syndrome_q [0:29];
	wire [7:0] enc_product [0:29];
	wire [7:0] synd_product [0:29];
	wire [7:0] chien_next [0:14];
	wire [7:0] stream_product [0:29];
	wire [7:0] stream_scaled [0:29];
	reg [7:0] gf_a [0:1];
	reg [7:0] gf_b [0:1];
	wire [7:0] gf_p [0:1];
	reg [7:0] inv_a;
	wire [7:0] inv_p;
	reg [1:0] rf_re;
	reg [5:0] rf_raddr;
	reg [5:0] rf_waddr;
	wire [255:0] rf_rdata;
	wire [1:0] rf_rvalid;
	reg [31:0] rf_we;
	reg [255:0] rf_wdata;
	reg [3:0] scalar_coefficient;
	reg scalar_request;
	reg [7:0] dot_next;
	reg [7:0] chien_value;
	reg check_nonzero;
	wire [15:0] bm_x_degree = (mu_q - pp_q) + degree_p_q;
	wire bm_increase = (discrepancy_q != 0) && (bm_x_degree > degree_q);
	wire [127:0] output_view [0:2];
	wire [7:0] encode_operand = message_q[15 - enc_i_q] ^ syndrome_q[29];
	function automatic [7:0] coefficient_mask;
		input reg [7:0] c;
		input reg signed [31:0] bit_id;
		reg [7:0] column;
		begin
			column = c;
			begin : sv2v_autoblock_1
				reg signed [31:0] i;
				for (i = 0; i < 8; i = i + 1)
					begin
						coefficient_mask[i] = column[bit_id];
						column = {column[6:0], 1'b0} ^ (8'h1d & {8 {column[7]}});
					end
			end
		end
	endfunction
	function automatic [63:0] scale_mask;
		input reg signed [31:0] bit_id;
		reg [7:0] power;
		begin
			power = 1;
			scale_mask = 1'sb0;
			begin : sv2v_autoblock_2
				reg signed [31:0] pos;
				for (pos = 0; pos < 46; pos = pos + 1)
					begin
						scale_mask[pos] = power[bit_id];
						begin : sv2v_autoblock_3
							reg signed [31:0] i;
							for (i = 0; i < 14; i = i + 1)
								power = {power[6:0], 1'b0} ^ (8'h1d & {8 {power[7]}});
						end
					end
			end
		end
	endfunction
	function automatic [7:0] alpha_power;
		input reg signed [31:0] exponent;
		reg [7:0] value;
		begin
			value = 1;
			begin : sv2v_autoblock_4
				reg signed [31:0] i;
				for (i = 0; i < (exponent % 255); i = i + 1)
					value = {value[6:0], 1'b0} ^ (8'h1d & {8 {value[7]}});
			end
			alpha_power = value;
		end
	endfunction
	generate
		if (PAIR_DEN) begin : g_pair_den
			genvar _gv_b_4;
			for (_gv_b_4 = 0; _gv_b_4 < 8; _gv_b_4 = _gv_b_4 + 1) begin : g_beta14
				localparam b = _gv_b_4;
				localparam [7:0] MASK = coefficient_mask(ALPHA_POW[128+:8], b);
				localparam [63:0] SCALE_LUT = scale_mask(b);
				wire [5:0] pos = rf_rdata[((1 - mag_i_q[0]) * 128) + 72+:6];
				assign beta14_next[b] = ^(beta14_q & MASK);
				assign magnitude_scale[b] = (PAIR_COMPACT ? SCALE_LUT[pos] : pair_scale_q[mag_i_q][b]);
			end
			always @(posedge clk) begin
				if (state_q == 6'd7) begin
					beta14_q <= 8'd1;
					if (!PAIR_COMPACT) begin : sv2v_autoblock_5
						reg signed [31:0] i;
						for (i = 0; i < 15; i = i + 1)
							begin
								pair_beta_q[i] <= 1'sb0;
								pair_scale_q[i] <= 1'sb0;
							end
					end
				end
				else if (state_q == 6'd15) begin
					beta14_q <= beta14_next;
					if (root_now_q && (root_count_q < 15)) begin
						pair_beta_q[root_count_q] <= beta_pos_q;
						pair_scale_q[root_count_q] <= beta14_q;
					end
				end
				if (state_q == 6'd25) begin
					pair_i_q <= 0;
					pair_j_q <= 1;
					begin : sv2v_autoblock_6
						reg signed [31:0] i;
						for (i = 0; i < 15; i = i + 1)
							pair_den_q[i] <= 8'd1;
					end
				end
				else if (state_q == 6'd45) begin
					pair_den_q[pair_i_q] <= gf_p[0];
					pair_den_q[pair_j_q] <= gf_p[1];
					if (pair_j_q < 14)
						pair_j_q <= pair_j_q + 1'b1;
					else if (pair_i_q < 13) begin
						pair_i_q <= pair_i_q + 1'b1;
						pair_j_q <= pair_i_q + 4'd2;
					end
				end
				if ((state_q == 6'd32) && rf_rvalid[mag_i_q[0]])
					scale_q <= magnitude_scale;
			end
		end
	endgenerate
	hqc_rs_coeff_rf u_coeff(
		.clk(clk),
		.rst_n(rst_n),
		.re(rf_re),
		.raddr(rf_raddr),
		.rdata(rf_rdata),
		.rvalid(rf_rvalid),
		.we(rf_we),
		.waddr(rf_waddr),
		.wdata(rf_wdata)
	);
	gf256_inv u_inv(
		.a(inv_a),
		.inv(inv_p)
	);
	genvar _gv_lane_5;
	generate
		for (_gv_lane_5 = 0; _gv_lane_5 < 2; _gv_lane_5 = _gv_lane_5 + 1) begin : g_mul
			localparam lane = _gv_lane_5;
			gf256_mul u_mul(
				.a(gf_a[lane]),
				.b(gf_b[lane]),
				.p(gf_p[lane])
			);
		end
	endgenerate
	genvar _gv_c_1;
	generate
		for (_gv_c_1 = 0; _gv_c_1 < 30; _gv_c_1 = _gv_c_1 + 1) begin : g_constants
			localparam c = _gv_c_1;
			assign check_syndrome_q[c] = syndrome_q[c];
			genvar _gv_b_5;
			for (_gv_b_5 = 0; _gv_b_5 < 8; _gv_b_5 = _gv_b_5 + 1) begin : g_bit
				localparam b = _gv_b_5;
				localparam [7:0] EM = coefficient_mask(RS_POLY[(29 - c) * 8+:8], b);
				localparam [7:0] SM = coefficient_mask(ALPHA_POW[(29 - c) * 8+:8], b);
				localparam [7:0] IM = coefficient_mask(alpha_power((255 - c) - 1), b);
				localparam [7:0] FM = coefficient_mask(alpha_power(45 * (c + 1)), b);
				assign enc_product[c][b] = ^(encode_operand & EM);
				assign synd_product[c][b] = ^(syndrome_q[c] & SM);
				assign stream_product[c][b] = ^(syndrome_q[c] & IM);
				assign stream_scaled[c][b] = ^(syndrome_q[c] & FM);
			end
		end
	endgenerate
	genvar _gv_c_2;
	generate
		for (_gv_c_2 = 0; _gv_c_2 < 15; _gv_c_2 = _gv_c_2 + 1) begin : g_chien_constants
			localparam c = _gv_c_2;
			genvar _gv_b_6;
			for (_gv_b_6 = 0; _gv_b_6 < 8; _gv_b_6 = _gv_b_6 + 1) begin : g_bit
				localparam b = _gv_b_6;
				localparam [7:0] CM = coefficient_mask(ALPHA_INV[(14 - c) * 8+:8], b);
				assign chien_next[c][b] = ^(chien_term_q[c] & CM);
			end
		end
	endgenerate
	genvar _gv_b_7;
	generate
		for (_gv_b_7 = 0; _gv_b_7 < 16; _gv_b_7 = _gv_b_7 + 1) begin : g_output
			localparam b = _gv_b_7;
			assign output_view[0][8 * b+:8] = (decode_q ? codeword_q[30 + b] : syndrome_q[b]);
			if (b < 14) begin : g_body
				assign output_view[1][8 * b+:8] = syndrome_q[16 + b];
				assign output_view[2][8 * b+:8] = message_q[2 + b];
			end
			else begin : g_tail
				assign output_view[1][8 * b+:8] = message_q[b - 14];
				assign output_view[2][8 * b+:8] = 8'd0;
			end
		end
	endgenerate
	assign out_word = output_view[output_word_q];
	assign out_valid = state_q == 6'd43;
	assign out_keep = ((output_count_q == 3) && (output_word_q == 2) ? 16'h3fff : 16'hffff);
	assign out_last = out_valid && (output_word_q == (output_count_q - 1'b1));
	assign in_ready = state_q == 6'd2;
	assign done = state_q == 6'd44;
	assign busy = state_q != 6'd0;
	assign uncorrectable = (out_valid || done) && uncorrectable_q;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		inv_a = (state_q == 6'd8 ? discrepancy_p_q : magnitude_den_q);
		begin : sv2v_autoblock_7
			reg signed [31:0] lane;
			for (lane = 0; lane < 2; lane = lane + 1)
				begin
					gf_a[lane] = pipe_a_q[lane];
					gf_b[lane] = pipe_b_q[lane];
				end
		end
		if (state_q == 6'd8) begin
			gf_a[0] = discrepancy_q;
			gf_b[0] = inv_p;
		end
		else if (state_q == 6'd33) begin
			gf_a[0] = magnitude_num_q;
			gf_b[0] = inv_p;
		end
		dot_next = dot_q;
		begin : sv2v_autoblock_8
			reg signed [31:0] lane;
			for (lane = 0; lane < 2; lane = lane + 1)
				if ((((2 * sv2v_cast_32_signed(pipe_group_q)) + lane) < 15) && (((vector_q == 3'd1) && ((((2 * sv2v_cast_32_signed(pipe_group_q)) + lane) + 1) <= mu_q)) || ((vector_q == 3'd3) && ((((2 * sv2v_cast_32_signed(pipe_group_q)) + lane) + 1) < z_i_q))))
					dot_next = dot_next ^ gf_p[lane];
		end
		chien_value = 8'd1;
		begin : sv2v_autoblock_9
			reg signed [31:0] i;
			for (i = 0; i < 15; i = i + 1)
				chien_value = chien_value ^ chien_term_q[i];
		end
		check_nonzero = 1'b0;
		begin : sv2v_autoblock_10
			reg signed [31:0] i;
			for (i = 0; i < 30; i = i + 1)
				check_nonzero = check_nonzero | (syndrome_q[i] != 0);
		end
	end
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	function automatic [2:0] sv2v_cast_3;
		input reg [2:0] inp;
		sv2v_cast_3 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		scalar_request = 1'b1;
		scalar_coefficient = 1'sb0;
		case (state_q)
			6'd17: scalar_coefficient = sv2v_cast_4(z_i_q - 1'b1);
			6'd20: scalar_coefficient = 4'd14;
			6'd23: begin
				scalar_coefficient = sv2v_cast_4(num_i_q - 1'b1);
				scalar_request = num_i_q != 0;
			end
			6'd26: scalar_coefficient = den_j_q[3:0];
			6'd31: scalar_coefficient = mag_i_q[3:0];
			6'd36: scalar_coefficient = corr_i_q[3:0];
			default: scalar_request = 1'b0;
		endcase
		rf_re = 1'sb0;
		begin : sv2v_autoblock_11
			reg signed [31:0] bank;
			for (bank = 0; bank < 2; bank = bank + 1)
				begin
					rf_raddr[(1 - bank) * 3+:3] = issue_group_q;
					rf_we[(1 - bank) * 16+:16] = 1'sb0;
					rf_waddr[(1 - bank) * 3+:3] = 1'sb0;
					rf_wdata[(1 - bank) * 128+:128] = 1'sb0;
					rf_wdata[((1 - bank) * 128) + 0+:8] = (state_q == 6'd1 ? 8'd0 : pipe_sigma_q[bank] ^ gf_p[bank]);
					if (state_q == 6'd1)
						rf_wdata[((1 - bank) * 128) + 8+:8] = 1'sb0;
					else if (state_q == 6'd7)
						rf_wdata[((1 - bank) * 128) + 8+:8] = 1;
					else if (bank == 1)
						rf_wdata[((1 - bank) * 128) + 8+:8] = (bm_increase ? pipe_sigma_q[0] : pipe_b_q[0]);
					else if (pipe_group_q == 0)
						rf_wdata[((1 - bank) * 128) + 8+:8] = (bm_increase ? 8'd1 : 8'd0);
					else
						rf_wdata[((1 - bank) * 128) + 8+:8] = (bm_increase ? rf_rdata[0+:8] : rf_rdata[8+:8]);
					rf_wdata[((1 - bank) * 128) + 24+:8] = (state_q == 6'd1 ? 8'd0 : xneg_q);
					rf_wdata[((1 - bank) * 128) + 32+:8] = (state_q == 6'd1 ? 8'd0 : beta_pos_q);
					rf_wdata[((1 - bank) * 128) + 72+:8] = (state_q == 6'd1 ? 8'd0 : {2'b00, chien_pos_q});
					rf_wdata[((1 - bank) * 128) + 40+:8] = (state_q == 6'd22 ? num_initial_q : gf_p[bank] ^ num_z_q);
					rf_wdata[((1 - bank) * 128) + 48+:8] = (state_q == 6'd25 ? 8'd1 : gf_p[bank]);
					rf_wdata[((1 - bank) * 128) + 56+:8] = (((2 * sv2v_cast_32_signed(pipe_group_q)) + bank) == den_j_q ? 8'd1 : 8'd1 ^ gf_p[bank]);
					rf_wdata[((1 - bank) * 128) + 64+:8] = (mag_i_q < root_total_q ? magnitude_value_q : 8'd0);
					if (state_q == 6'd19)
						rf_wdata[((1 - bank) * 128) + 16+:8] = (z_i_q <= degree_q ? dot_q : 8'd0);
					else begin
						rf_wdata[((1 - bank) * 128) + 16+:8] = ((((2 * sv2v_cast_32_signed(pipe_group_q)) + bank) + 1) <= degree_q ? pipe_sigma_q[bank] : 8'd0);
						if ((pipe_group_q == 0) && (bank == 0))
							rf_wdata[((1 - bank) * 128) + 16+:8] = rf_wdata[((1 - bank) * 128) + 16+:8] ^ syndrome_q[0];
					end
				end
		end
		if (((state_q == 6'd11) || (state_q == 6'd12)) && issue_active_q)
			rf_re = 2'b11;
		else if (scalar_request) begin
			rf_re[scalar_coefficient[0]] = 1'b1;
			rf_raddr[3+:3] = scalar_coefficient[3:1];
			rf_raddr[0+:3] = scalar_coefficient[3:1];
		end
		if (((state_q == 6'd1) || (state_q == 6'd22)) || (state_q == 6'd25)) begin : sv2v_autoblock_12
			reg signed [31:0] bank;
			for (bank = 0; bank < 2; bank = bank + 1)
				begin
					rf_waddr[(1 - bank) * 3+:3] = fill_group_q;
					if (state_q == 6'd1)
						rf_we[(1 - bank) * 16+:16] = 16'h021b;
					else if (state_q == 6'd22) begin
						rf_we[((1 - bank) * 16) + NUM] = 1'b1;
						rf_wdata[((1 - bank) * 128) + 40+:8] = num_initial_q;
					end
					else begin
						rf_we[((1 - bank) * 16) + DEN] = 1'b1;
						rf_wdata[((1 - bank) * 128) + 48+:8] = 8'd1;
					end
				end
		end
		else if (state_q == 6'd7) begin
			rf_we[17] = 1'b1;
			rf_wdata[136+:8] = 8'd1;
		end
		else if ((state_q == 6'd11) && pipe_valid_q) begin : sv2v_autoblock_13
			reg signed [31:0] bank;
			for (bank = 0; bank < 2; bank = bank + 1)
				begin
					rf_waddr[(1 - bank) * 3+:3] = pipe_group_q;
					if (((2 * sv2v_cast_32_signed(pipe_group_q)) + bank) < 15)
						case (vector_q)
							3'd0: begin
								if (((2 * sv2v_cast_32_signed(pipe_group_q)) + bank) <= mu_q) begin
									rf_we[((1 - bank) * 16) + SIG] = 1'b1;
									rf_wdata[((1 - bank) * 128) + 0+:8] = pipe_sigma_q[bank] ^ gf_p[bank];
								end
								if (mu_q != 29) begin
									rf_we[((1 - bank) * 16) + XSIG] = 1'b1;
									if (bank == 1)
										rf_wdata[((1 - bank) * 128) + 8+:8] = (bm_increase ? pipe_sigma_q[0] : pipe_b_q[0]);
									else if (pipe_group_q == 0)
										rf_wdata[((1 - bank) * 128) + 8+:8] = (bm_increase ? 8'd1 : 8'd0);
									else
										rf_wdata[((1 - bank) * 128) + 8+:8] = (bm_increase ? rf_rdata[0+:8] : rf_rdata[8+:8]);
								end
							end
							3'd2: begin
								rf_we[((1 - bank) * 16) + Z] = 1'b1;
								rf_wdata[((1 - bank) * 128) + 16+:8] = ((((2 * sv2v_cast_32_signed(pipe_group_q)) + bank) + 1) <= degree_q ? pipe_sigma_q[bank] : 8'd0);
								if ((pipe_group_q == 0) && (bank == 0))
									rf_wdata[((1 - bank) * 128) + 16+:8] = rf_wdata[((1 - bank) * 128) + 16+:8] ^ syndrome_q[0];
							end
							3'd4: begin
								rf_we[((1 - bank) * 16) + NUM] = 1'b1;
								rf_wdata[((1 - bank) * 128) + 40+:8] = gf_p[bank] ^ num_z_q;
							end
							3'd5: begin
								rf_we[((1 - bank) * 16) + FACTOR] = 1'b1;
								rf_wdata[((1 - bank) * 128) + 56+:8] = (((2 * sv2v_cast_32_signed(pipe_group_q)) + bank) == den_j_q ? 8'd1 : 8'd1 ^ gf_p[bank]);
							end
							3'd6: begin
								rf_we[((1 - bank) * 16) + DEN] = 1'b1;
								rf_wdata[((1 - bank) * 128) + 48+:8] = gf_p[bank];
							end
							default:
								;
						endcase
				end
		end
		else if (((state_q == 6'd15) && root_now_q) && (root_count_q < 15)) begin
			rf_waddr[(1 - root_count_q[0]) * 3+:3] = root_count_q[3:1];
			rf_we[((1 - root_count_q[0]) * 16) + ROOT] = 1'b1;
			rf_we[((1 - root_count_q[0]) * 16) + BETA] = 1'b1;
			rf_we[((1 - root_count_q[0]) * 16) + POS] = 1'b1;
			rf_wdata[((1 - root_count_q[0]) * 128) + 24+:8] = xneg_q;
			rf_wdata[((1 - root_count_q[0]) * 128) + 32+:8] = beta_pos_q;
			rf_wdata[((1 - root_count_q[0]) * 128) + 72+:8] = {2'b00, chien_pos_q};
		end
		else if (state_q == 6'd19) begin
			rf_waddr[(1 - ((z_i_q - 1'b1) & 1)) * 3+:3] = sv2v_cast_3((z_i_q - 1'b1) >> 1);
			rf_we[((1 - ((z_i_q - 1'b1) & 1)) * 16) + Z] = 1'b1;
			rf_wdata[((1 - ((z_i_q - 1'b1) & 1)) * 128) + 16+:8] = (z_i_q <= degree_q ? dot_q : 8'd0);
		end
		else if (state_q == 6'd34) begin
			rf_waddr[(1 - mag_i_q[0]) * 3+:3] = mag_i_q[3:1];
			rf_we[((1 - mag_i_q[0]) * 16) + MAG] = 1'b1;
			rf_wdata[((1 - mag_i_q[0]) * 128) + 64+:8] = (mag_i_q < root_total_q ? magnitude_value_q : 8'd0);
		end
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state_q <= 6'd0;
			pipe_valid_q <= 1'b0;
			issue_active_q <= 1'b0;
			issue_group_q <= 1'sb0;
			read_group_q <= 1'sb0;
			pipe_group_q <= 1'sb0;
			vector_q <= 3'd0;
			decode_q <= 1'b0;
			uncorrectable_q <= 1'b0;
			input_word_q <= 1'sb0;
			output_word_q <= 1'sb0;
			output_count_q <= 1'sb0;
			fill_group_q <= 1'sb0;
		end
		else begin
			if (rf_re == 2'b11) begin
				read_group_q <= rf_raddr[3+:3];
				if (issue_group_q == 0)
					issue_active_q <= 1'b0;
				else
					issue_group_q <= issue_group_q - 1'b1;
			end
			pipe_valid_q <= (state_q == 6'd11) && &rf_rvalid;
			if ((state_q == 6'd11) && &rf_rvalid) begin
				pipe_group_q <= read_group_q;
				begin : sv2v_autoblock_14
					reg signed [31:0] bank;
					for (bank = 0; bank < 2; bank = bank + 1)
						begin
							pipe_sigma_q[bank] <= rf_rdata[((1 - bank) * 128) + 0+:8];
							case (vector_q)
								3'd0: begin
									pipe_a_q[bank] <= ratio_q;
									pipe_b_q[bank] <= rf_rdata[((1 - bank) * 128) + 8+:8];
								end
								3'd1, 3'd3: begin
									pipe_a_q[bank] <= rf_rdata[((1 - bank) * 128) + 0+:8];
									if (((2 * sv2v_cast_32_signed(read_group_q)) + bank) < 15)
										pipe_b_q[bank] <= history_q[(2 * sv2v_cast_32_signed(read_group_q)) + bank];
									else
										pipe_b_q[bank] <= 1'sb0;
								end
								3'd4: begin
									pipe_a_q[bank] <= rf_rdata[((1 - bank) * 128) + 40+:8];
									pipe_b_q[bank] <= rf_rdata[((1 - bank) * 128) + 24+:8];
								end
								3'd5: begin
									pipe_a_q[bank] <= rf_rdata[((1 - bank) * 128) + 24+:8];
									pipe_b_q[bank] <= beta_scalar_q;
								end
								3'd6: begin
									pipe_a_q[bank] <= rf_rdata[((1 - bank) * 128) + 48+:8];
									pipe_b_q[bank] <= rf_rdata[((1 - bank) * 128) + 56+:8];
								end
								default: begin
									pipe_a_q[bank] <= 1'sb0;
									pipe_b_q[bank] <= 1'sb0;
								end
							endcase
						end
				end
			end
			case (state_q)
				6'd0:
					if (start) begin
						decode_q <= decode;
						uncorrectable_q <= 1'b0;
						input_word_q <= 1'sb0;
						output_word_q <= 1'sb0;
						enc_i_q <= 1'sb0;
						fill_group_q <= 3'd7;
						begin : sv2v_autoblock_15
							reg signed [31:0] i;
							for (i = 0; i < 30; i = i + 1)
								syndrome_q[i] <= 1'sb0;
						end
						state_q <= (decode ? 6'd1 : 6'd2);
					end
				6'd1:
					if (fill_group_q == 0)
						state_q <= 6'd2;
					else
						fill_group_q <= fill_group_q - 1'b1;
				6'd2:
					if (in_valid && in_ready) begin
						if (SYMBOL_STREAM && decode_q) begin
							begin : sv2v_autoblock_16
								reg signed [31:0] i;
								for (i = 0; i < 45; i = i + 1)
									codeword_q[i] <= codeword_q[i + 1];
							end
							codeword_q[45] <= in_word[7:0];
							begin : sv2v_autoblock_17
								reg signed [31:0] i;
								for (i = 0; i < 30; i = i + 1)
									syndrome_q[i] <= stream_product[i] ^ in_word[7:0];
							end
						end
						else begin : sv2v_autoblock_18
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								if (in_keep[i]) begin
									if (decode_q && (((16 * sv2v_cast_32_signed(input_word_q)) + i) < 46))
										codeword_q[(16 * sv2v_cast_32_signed(input_word_q)) + i] <= in_word[8 * i+:8];
									else if (!decode_q)
										message_q[i] <= in_word[8 * i+:8];
								end
						end
						if (in_last)
							state_q <= (decode_q ? 6'd5 : 6'd3);
						else
							input_word_q <= input_word_q + 1'b1;
					end
				6'd3: begin
					syndrome_q[0] <= enc_product[0];
					begin : sv2v_autoblock_19
						reg signed [31:0] i;
						for (i = 1; i < 30; i = i + 1)
							syndrome_q[i] <= syndrome_q[i - 1] ^ enc_product[i];
					end
					if (enc_i_q == 15)
						state_q <= 6'd4;
					else
						enc_i_q <= enc_i_q + 1'b1;
				end
				6'd4: begin
					output_word_q <= 1'sb0;
					output_count_q <= 3;
					state_q <= 6'd43;
				end
				6'd5, 6'd39:
					if (SYMBOL_STREAM && (state_q == 6'd5)) begin
						begin : sv2v_autoblock_20
							reg signed [31:0] i;
							for (i = 0; i < 30; i = i + 1)
								syndrome_q[i] <= stream_scaled[i];
						end
						state_q <= 6'd7;
					end
					else begin
						begin : sv2v_autoblock_21
							reg signed [31:0] i;
							for (i = 0; i < 30; i = i + 1)
								syndrome_q[i] <= 1'sb0;
						end
						symbol_i_q <= 45;
						state_q <= (state_q == 6'd5 ? 6'd6 : 6'd40);
					end
				6'd6, 6'd40: begin
					begin : sv2v_autoblock_22
						reg signed [31:0] i;
						for (i = 0; i < 30; i = i + 1)
							syndrome_q[i] <= synd_product[i] ^ codeword_q[45];
					end
					codeword_q[0] <= codeword_q[45];
					begin : sv2v_autoblock_23
						reg signed [31:0] i;
						for (i = 1; i < 46; i = i + 1)
							codeword_q[i] <= codeword_q[i - 1];
					end
					if (symbol_i_q == 0)
						state_q <= (state_q == 6'd6 ? 6'd7 : 6'd41);
					else
						symbol_i_q <= symbol_i_q - 1'b1;
				end
				6'd7: begin
					pp_q <= 16'hffff;
					discrepancy_p_q <= 1;
					discrepancy_q <= syndrome_q[0];
					degree_q <= 1'sb0;
					degree_p_q <= 1'sb0;
					mu_q <= 1'sb0;
					begin : sv2v_autoblock_24
						reg signed [31:0] i;
						for (i = 0; i < 15; i = i + 1)
							history_q[i] <= 1'sb0;
					end
					state_q <= 6'd8;
				end
				6'd8: begin
					ratio_q <= gf_p[0];
					vector_q <= 3'd0;
					issue_active_q <= 1'b1;
					issue_group_q <= (ACTIVE_SPAN ? (mu_q >= 13 ? 3'd7 : sv2v_cast_3((mu_q + 1'b1) >> 1)) : 3'd7);
					state_q <= 6'd11;
				end
				6'd9: begin
					dot_q <= syndrome_q[1];
					history_q[0] <= syndrome_q[0];
					begin : sv2v_autoblock_25
						reg signed [31:0] i;
						for (i = 1; i < 15; i = i + 1)
							history_q[i] <= history_q[i - 1];
					end
					begin : sv2v_autoblock_26
						reg signed [31:0] i;
						for (i = 0; i < 29; i = i + 1)
							syndrome_q[i] <= syndrome_q[i + 1];
					end
					syndrome_q[29] <= syndrome_q[0];
					vector_q <= 3'd1;
					issue_active_q <= 1'b1;
					issue_group_q <= (ACTIVE_SPAN ? (mu_q >= 15 ? 3'd7 : sv2v_cast_3((mu_q - 1'b1) >> 1)) : 3'd7);
					state_q <= 6'd11;
				end
				6'd10: begin
					discrepancy_q <= dot_q;
					state_q <= 6'd8;
				end
				6'd11:
					if (pipe_valid_q) begin
						if ((vector_q == 3'd1) || (vector_q == 3'd3))
							dot_q <= dot_next;
						if (pipe_group_q == 0)
							case (vector_q)
								3'd0: begin
									if (bm_increase) begin
										degree_q <= bm_x_degree[5:0];
										if (mu_q != 29) begin
											pp_q <= mu_q;
											discrepancy_p_q <= discrepancy_q;
											degree_p_q <= degree_q;
										end
									end
									if (mu_q == 29) begin
										begin : sv2v_autoblock_27
											reg signed [31:0] i;
											for (i = 0; i < 29; i = i + 1)
												syndrome_q[i] <= syndrome_q[i + 1];
										end
										syndrome_q[29] <= syndrome_q[0];
										issue_active_q <= 1'b1;
										issue_group_q <= 7;
										chien_pos_q <= 1'sb0;
										root_count_q <= 1'sb0;
										xneg_q <= 1;
										beta_pos_q <= 1;
										state_q <= 6'd12;
									end
									else begin
										mu_q <= mu_q + 1'b1;
										state_q <= 6'd9;
									end
								end
								3'd1: state_q <= 6'd10;
								3'd2: state_q <= 6'd17;
								3'd3: state_q <= 6'd19;
								3'd4:
									if (num_i_q == 0) begin
										fill_group_q <= 7;
										state_q <= 6'd25;
									end
									else begin
										num_i_q <= num_i_q - 1'b1;
										state_q <= 6'd23;
									end
								3'd5: state_q <= 6'd28;
								3'd6: state_q <= 6'd29;
								default: state_q <= 6'd0;
							endcase
					end
				6'd12:
					if (&rf_rvalid) begin
						begin : sv2v_autoblock_28
							reg signed [31:0] bank;
							for (bank = 0; bank < 2; bank = bank + 1)
								if (((2 * sv2v_cast_32_signed(read_group_q)) + bank) < 15)
									chien_term_q[(2 * sv2v_cast_32_signed(read_group_q)) + bank] <= rf_rdata[((1 - bank) * 128) + 0+:8];
						end
						if (read_group_q == 0)
							state_q <= 6'd13;
					end
				6'd13: state_q <= 6'd14;
				6'd14: begin
					root_now_q <= chien_value == 0;
					begin : sv2v_autoblock_29
						reg signed [31:0] i;
						for (i = 0; i < 15; i = i + 1)
							chien_term_q[i] <= chien_next[i];
					end
					state_q <= 6'd15;
				end
				6'd15: begin
					if (root_now_q)
						root_count_q <= root_count_q + 1'b1;
					if (chien_pos_q == 45) begin
						root_total_q <= root_count_q + root_now_q;
						uncorrectable_q <= ((root_count_q + root_now_q) != degree_q) || ((root_count_q + root_now_q) > 15);
						state_q <= 6'd16;
					end
					else begin
						chien_pos_q <= chien_pos_q + 1'b1;
						xneg_q <= (xneg_q >> 1) ^ (8'h8e & {8 {xneg_q[0]}});
						beta_pos_q <= {beta_pos_q[6:0], 1'b0} ^ (8'h1d & {8 {beta_pos_q[7]}});
						state_q <= 6'd13;
					end
				end
				6'd16: begin
					begin : sv2v_autoblock_30
						reg signed [31:0] i;
						for (i = 0; i < 15; i = i + 1)
							history_q[i] <= 1'sb0;
					end
					z_i_q <= 2;
					vector_q <= 3'd2;
					issue_active_q <= 1'b1;
					issue_group_q <= 7;
					state_q <= 6'd11;
				end
				6'd17: state_q <= 6'd18;
				6'd18:
					if (rf_rvalid[(z_i_q - 1'b1) & 1]) begin
						dot_q <= rf_rdata[((1 - ((z_i_q - 1'b1) & 1)) * 128) + 0+:8] ^ syndrome_q[1];
						history_q[0] <= syndrome_q[0];
						begin : sv2v_autoblock_31
							reg signed [31:0] i;
							for (i = 1; i < 15; i = i + 1)
								history_q[i] <= history_q[i - 1];
						end
						begin : sv2v_autoblock_32
							reg signed [31:0] i;
							for (i = 0; i < 29; i = i + 1)
								syndrome_q[i] <= syndrome_q[i + 1];
						end
						syndrome_q[29] <= syndrome_q[0];
						vector_q <= 3'd3;
						issue_active_q <= 1'b1;
						issue_group_q <= (ACTIVE_SPAN ? sv2v_cast_3((z_i_q - 2) >> 1) : 3'd7);
						state_q <= 6'd11;
					end
				6'd19:
					if (z_i_q == 15)
						state_q <= 6'd20;
					else begin
						z_i_q <= z_i_q + 1'b1;
						state_q <= 6'd17;
					end
				6'd20: state_q <= 6'd21;
				6'd21:
					if (rf_rvalid[0]) begin
						num_initial_q <= rf_rdata[144+:8];
						fill_group_q <= 7;
						num_i_q <= 14;
						state_q <= 6'd22;
					end
				6'd22:
					if (fill_group_q == 0)
						state_q <= 6'd23;
					else
						fill_group_q <= fill_group_q - 1'b1;
				6'd23:
					if (num_i_q == 0) begin
						num_z_q <= 1;
						vector_q <= 3'd4;
						issue_active_q <= 1'b1;
						issue_group_q <= 7;
						state_q <= 6'd11;
					end
					else
						state_q <= 6'd24;
				6'd24:
					if (rf_rvalid[(num_i_q - 1'b1) & 1]) begin
						num_z_q <= rf_rdata[((1 - ((num_i_q - 1'b1) & 1)) * 128) + 16+:8];
						vector_q <= 3'd4;
						issue_active_q <= 1'b1;
						issue_group_q <= 7;
						state_q <= 6'd11;
					end
				6'd25:
					if (PAIR_DEN)
						state_q <= 6'd45;
					else if (fill_group_q == 0) begin
						den_j_q <= 1'sb0;
						state_q <= 6'd26;
					end
					else
						fill_group_q <= fill_group_q - 1'b1;
				6'd26: state_q <= 6'd27;
				6'd27:
					if (rf_rvalid[den_j_q[0]]) begin
						beta_scalar_q <= rf_rdata[((1 - den_j_q[0]) * 128) + 32+:8];
						vector_q <= 3'd5;
						issue_active_q <= 1'b1;
						issue_group_q <= 7;
						state_q <= 6'd11;
					end
				6'd28: begin
					vector_q <= 3'd6;
					issue_active_q <= 1'b1;
					issue_group_q <= 7;
					state_q <= 6'd11;
				end
				6'd29:
					if (den_j_q == 14)
						state_q <= 6'd30;
					else begin
						den_j_q <= den_j_q + 1'b1;
						state_q <= 6'd26;
					end
				6'd45:
					if ((pair_i_q == 13) && (pair_j_q == 14))
						state_q <= 6'd30;
				6'd30: begin
					mag_i_q <= 1'sb0;
					state_q <= 6'd31;
				end
				6'd31: state_q <= 6'd32;
				6'd32:
					if (rf_rvalid[mag_i_q[0]]) begin
						magnitude_num_q <= rf_rdata[((1 - mag_i_q[0]) * 128) + 40+:8];
						magnitude_den_q <= (PAIR_DEN ? pair_den_q[mag_i_q] : rf_rdata[((1 - mag_i_q[0]) * 128) + 48+:8]);
						state_q <= (PAIR_DEN ? 6'd46 : 6'd33);
					end
				6'd46: begin
					magnitude_num_q <= gf_p[0];
					state_q <= 6'd33;
				end
				6'd33: begin
					magnitude_value_q <= gf_p[0];
					state_q <= 6'd34;
				end
				6'd34:
					if (mag_i_q == 14)
						state_q <= 6'd35;
					else begin
						mag_i_q <= mag_i_q + 1'b1;
						state_q <= 6'd31;
					end
				6'd35: begin
					corr_i_q <= 1'sb0;
					state_q <= 6'd36;
				end
				6'd36: state_q <= 6'd37;
				6'd37:
					if (rf_rvalid[corr_i_q[0]]) begin
						corr_pos_q <= rf_rdata[((1 - corr_i_q[0]) * 128) + 72+:6];
						corr_value_q <= rf_rdata[((1 - corr_i_q[0]) * 128) + 64+:8];
						state_q <= 6'd38;
					end
				6'd38: begin
					if (corr_i_q < root_total_q)
						codeword_q[corr_pos_q] <= codeword_q[corr_pos_q] ^ corr_value_q;
					if (corr_i_q == 14)
						state_q <= 6'd39;
					else begin
						corr_i_q <= corr_i_q + 1'b1;
						state_q <= 6'd36;
					end
				end
				6'd41: begin
					uncorrectable_q <= uncorrectable_q || check_nonzero;
					state_q <= 6'd42;
				end
				6'd42: begin
					output_word_q <= 1'sb0;
					output_count_q <= 1;
					state_q <= 6'd43;
				end
				6'd43:
					if (out_ready) begin
						if (out_last)
							state_q <= 6'd44;
						else
							output_word_q <= output_word_q + 1'b1;
					end
				6'd44: state_q <= 6'd0;
				default: state_q <= 6'd0;
			endcase
		end
	always @(posedge clk)
		if (((rst_n && (state_q == 6'd11)) && (vector_q == 3'd0)) && &rf_rvalid) begin : sv2v_autoblock_33
			reg signed [31:0] b;
			for (b = 0; b < 2; b = b + 1)
				if ((((2 * sv2v_cast_32_signed(read_group_q)) + b) > (sv2v_cast_32_signed(mu_q) + 1)) && (((2 * sv2v_cast_32_signed(read_group_q)) + b) < 15))
					;
		end
	always @(posedge clk)
		if ((((rst_n && (state_q == 6'd11)) && pipe_valid_q) && (vector_q == 3'd0)) && (pipe_group_q != 0))
			;
	initial _sv2v_0 = 0;
endmodule
