// hqc_recovery_schedule.v
// 作用：为 RS 消息恢复提供分子、余式和商计算的调度控制字。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。

module hqc_recovery_schedule (
	clk,
	num_address,
	rem_address,
	quot_address,
	num_word,
	rem_word,
	quot_word,
	rst_n,
	recover_owner,
	num_issue,
	shared_prefix_address,
	shared_prefix_enable,
	shared_prefix_real,
	shared_prefix_coefficient,
	num_read_phase,
	rem_issue,
	recovery_early_address
);
	parameter [0:0] SHARE_PREFIX_ROM = 0;
	input wire clk;
	input wire [6:0] num_address;
	input wire [5:0] rem_address;
	input wire [9:0] quot_address;
	output wire [46:0] num_word;
	output reg [34:0] rem_word;
	output wire [31:0] quot_word;
	input wire rst_n;
	input wire recover_owner;
	input wire num_issue;
	input wire [31:0] shared_prefix_address;
	input wire shared_prefix_enable;
	input wire shared_prefix_real;
	output wire [63:0] shared_prefix_coefficient;
	input wire num_read_phase;
	input wire rem_issue;
	input wire [8:0] recovery_early_address;
	(* rom_style = "block" *) reg [46:0] num_rom [0:75];
	(* rom_style = "distributed" *) reg [34:0] rem_rom [0:35];
	(* rom_style = "block" *) reg [31:0] quot_rom [0:1023];
	(* rom_style = "distributed" *) reg [11:0] num_control_rom [0:75];
	(* rom_style = "distributed" *) reg [11:0] quot_f_rom [0:63];
	reg [11:0] num_control_q;
	reg [11:0] quot_f_q;
	reg [46:0] num_rest_q;
	reg [31:0] quot_rest_q;
	assign num_word = {num_rest_q[46:32], num_control_q, num_rest_q[19:0]};
	hqc_quotient_schedule_factored u_quotient(
		.clk(clk),
		.address(quot_address),
		.word_out(quot_word)
	);
	function automatic signed [4:0] sv2v_cast_5_signed;
		input reg signed [4:0] inp;
		sv2v_cast_5_signed = inp;
	endfunction
	function automatic signed [3:0] sv2v_cast_4_signed;
		input reg signed [3:0] inp;
		sv2v_cast_4_signed = inp;
	endfunction
	function automatic signed [1:0] sv2v_cast_2_signed;
		input reg signed [1:0] inp;
		sv2v_cast_2_signed = inp;
	endfunction
	function automatic [46:0] numerator_entry;
		input reg signed [31:0] k;
		input reg signed [31:0] first;
		input reg signed [31:0] last;
		input reg signed [31:0] base;
		reg [3:0] mask;
		reg [3:0] qmask;
		reg [7:0] qrows;
		reg [19:0] aindices;
		reg [14:0] tag;
		begin
			mask = 0;
			qmask = 0;
			qrows = 0;
			aindices = 0;
			begin : sv2v_autoblock_1
				reg signed [31:0] lane;
				for (lane = 0; lane < 4; lane = lane + 1)
					mask[lane] = (base + lane) <= last;
			end
			tag = {sv2v_cast_5_signed(k), sv2v_cast_4_signed(base), mask, base == first, (base + 32'sd4) > last};
			begin : sv2v_autoblock_2
				reg signed [31:0] bank;
				for (bank = 0; bank < 4; bank = bank + 1)
					begin : sv2v_autoblock_3
						reg signed [31:0] rotation;
						reg signed [31:0] j;
						rotation = ((bank - (base % 4)) + 4) % 4;
						j = base + rotation;
						if (mask[rotation]) begin
							qmask[bank] = 1;
							qrows[2 * bank+:2] = sv2v_cast_2_signed(j / 4);
							aindices[5 * bank+:5] = sv2v_cast_5_signed(k - j);
						end
					end
			end
			numerator_entry = {tag, qmask, qrows, aindices};
		end
	endfunction
	function automatic [34:0] remainder_entry;
		input reg signed [31:0] k;
		input reg signed [31:0] base;
		reg signed [31:0] span;
		reg [3:0] mask;
		reg [3:0] evalid;
		reg [7:0] frows;
		reg [7:0] erows;
		reg [14:0] tag;
		begin
			span = k - base;
			mask = 0;
			frows = 0;
			evalid = 0;
			erows = 0;
			begin : sv2v_autoblock_4
				reg signed [31:0] bank;
				for (bank = 0; bank < 4; bank = bank + 1)
					begin
						mask[bank] = (base + bank) <= k;
						if (mask[bank])
							frows[2 * bank+:2] = sv2v_cast_2_signed((base + bank) / 4);
						if (span >= bank) begin
							evalid[bank] = 1;
							erows[2 * bank+:2] = sv2v_cast_2_signed((span - bank) / 4);
						end
					end
			end
			tag = {sv2v_cast_5_signed(k), sv2v_cast_4_signed(base), mask, base == 32'sd0, (base + 32'sd4) > k};
			remainder_entry = {tag, frows, evalid, erows};
		end
	endfunction
	initial begin : sv2v_autoblock_5
		reg signed [31:0] address;
		reg signed [31:0] first;
		reg signed [31:0] last;
		reg [3:0] evalid;
		reg [3:0] fvalid;
		reg [3:0] paired;
		reg [7:0] erows;
		reg [7:0] frows;
		reg [46:0] entry;
		address = 0;
		begin : sv2v_autoblock_6
			reg signed [31:0] k;
			for (k = 30; k >= 0; k = k - 1)
				begin
					first = (k > 16 ? k - 16 : 0);
					last = (k < 14 ? k : 14);
					begin : sv2v_autoblock_7
						reg signed [31:0] base;
						for (base = first; base <= last; base = base + 4)
							begin
								entry = numerator_entry(k, first, last, base);
								num_rom[address] = entry;
								num_control_rom[address] = entry[31:20];
								address = address + 1;
							end
					end
				end
		end
		address = 0;
		begin : sv2v_autoblock_8
			reg signed [31:0] k;
			for (k = 0; k < 15; k = k + 1)
				begin : sv2v_autoblock_9
					reg signed [31:0] base;
					for (base = 0; base <= k; base = base + 4)
						begin
							rem_rom[address] = remainder_entry(k, base);
							address = address + 1;
						end
				end
		end
		begin : sv2v_autoblock_10
			reg signed [31:0] address_q;
			for (address_q = 0; address_q < 1024; address_q = address_q + 1)
				begin : sv2v_autoblock_11
					reg signed [31:0] degree;
					reg signed [31:0] power;
					reg signed [31:0] group_id;
					reg signed [31:0] base;
					degree = address_q / 64;
					power = (address_q / 4) % 16;
					group_id = address_q % 4;
					base = (power + 1) + (4 * group_id);
					fvalid = 0;
					frows = 0;
					evalid = 0;
					erows = 0;
					paired = 0;
					begin : sv2v_autoblock_12
						reg signed [31:0] bank;
						for (bank = 0; bank < 4; bank = bank + 1)
							begin : sv2v_autoblock_13
								reg signed [31:0] row_id;
								reg signed [31:0] top;
								row_id = (base / 4) + (bank < (base % 4) ? 1 : 0);
								if (row_id < 4) begin
									fvalid[bank] = 1;
									frows[2 * bank+:2] = sv2v_cast_2_signed(row_id);
								end
								top = (degree > bank ? ((degree - 1) - bank) / 4 : 0);
								if ((degree > bank) && (top >= group_id)) begin
									evalid[bank] = 1;
									erows[2 * bank+:2] = sv2v_cast_2_signed(top - group_id);
								end
							end
					end
					begin : sv2v_autoblock_14
						reg signed [31:0] bank;
						for (bank = 0; bank < 4; bank = bank + 1)
							paired[bank] = fvalid[bank] && evalid[(((degree + power) - bank) + 32) % 4];
					end
					quot_rom[address_q] = {fvalid, frows, evalid, erows, paired, base >= 32'sd12, group_id == 32'sd0, sv2v_cast_2_signed(degree + power)};
					quot_f_rom[address_q % 64] = {fvalid, frows};
				end
		end
	end
	function automatic [15:0] prefix_entry;
		input reg signed [31:0] index;
		reg signed [31:0] a;
		reg signed [31:0] b;
		reg signed [31:0] c;
		reg signed [31:0] d;
		begin
			a = index % 4;
			b = (index / 4) % 4;
			c = (index / 16) % 4;
			d = index / 64;
			prefix_entry = {sv2v_cast_4_signed(((a - b) - c) + d), sv2v_cast_4_signed(((a + b) - c) - d), sv2v_cast_4_signed(((a + c) - b) - d), sv2v_cast_4_signed((((a + b) + c) + d) - 6)};
		end
	endfunction
	function automatic [9215:0] make_image;
		input reg signed [31:0] bank;
		reg signed [31:0] address;
		reg signed [31:0] first;
		reg signed [31:0] last;
		reg [46:0] entry;
		reg [35:0] value;
		begin
			make_image = 1'sb0;
			address = 0;
			begin : sv2v_autoblock_15
				reg signed [31:0] k;
				for (k = 30; k >= 0; k = k - 1)
					begin
						first = (k > 16 ? k - 16 : 0);
						last = (k < 14 ? k : 14);
						begin : sv2v_autoblock_16
							reg signed [31:0] base;
							for (base = first; base <= last; base = base + 4)
								begin
									entry = numerator_entry(k, first, last, base);
									value = {1'b0, entry[46:32], entry[19:0]};
									make_image[18 * address+:18] = value[18 * bank+:18];
									address = address + 1;
								end
						end
					end
			end
			address = 128;
			begin : sv2v_autoblock_17
				reg signed [31:0] k;
				for (k = 0; k < 15; k = k + 1)
					begin : sv2v_autoblock_18
						reg signed [31:0] base;
						for (base = 0; base <= k; base = base + 4)
							begin
								value = {1'b0, remainder_entry(k, base)};
								make_image[18 * address+:18] = value[18 * bank+:18];
								address = address + 1;
							end
					end
			end
			begin : sv2v_autoblock_19
				reg signed [31:0] i;
				for (i = 0; i < 256; i = i + 1)
					make_image[18 * (256 + i)+:18] = {2'b00, prefix_entry(i)};
			end
		end
	endfunction
	function automatic [255:0] data_init;
		input reg [9215:0] image;
		input reg signed [31:0] block_id;
		reg signed [31:0] row;
		for (row = 0; row < 16; row = row + 1)
			data_init[16 * row+:16] = image[18 * ((16 * block_id) + row)+:16];
	endfunction
	function automatic [255:0] parity_init;
		input reg [9215:0] image;
		input reg signed [31:0] block_id;
		reg signed [31:0] row;
		for (row = 0; row < 128; row = row + 1)
			parity_init[2 * row+:2] = image[(18 * ((128 * block_id) + row)) + 16+:2];
	endfunction
	generate
		if (SHARE_PREFIX_ROM) begin : g_overlay
			wire [35:0] bank_response;
			reg [35:0] numerator;
			always @(posedge clk)
				if (recover_owner)
					numerator <= bank_response;
			wire [8:0] recovery_address = recovery_early_address;
			wire [47:1] sv2v_tmp_362F3;
			assign sv2v_tmp_362F3 = {numerator[34:20], 12'd0, numerator[19:0]};
			always @(*) num_rest_q = sv2v_tmp_362F3;
			wire [35:1] sv2v_tmp_B3ACB;
			assign sv2v_tmp_B3ACB = numerator[34:0];
			always @(*) rem_word = sv2v_tmp_B3ACB;
			genvar _gv_bank_7;
			for (_gv_bank_7 = 0; _gv_bank_7 < 2; _gv_bank_7 = _gv_bank_7 + 1) begin : g_bank
				localparam bank = _gv_bank_7;
				wire [8:0] a_address = (recover_owner ? recovery_address : {1'b1, shared_prefix_address[16 * bank+:8]});
				wire [8:0] b_address = {1'b1, shared_prefix_address[(16 * bank) + 8+:8]};
				wire a_en = recover_owner || shared_prefix_enable;
				wire b_en = !recover_owner && shared_prefix_enable;
				localparam [9215:0] IMAGE = make_image(bank);
				wire [17:0] a_q;
				wire [17:0] b_q;
				RAMB18E1 #(
					.RAM_MODE("TDP"),
					.READ_WIDTH_A(18),
					.READ_WIDTH_B(18),
					.DOA_REG(0),
					.DOB_REG(0),
					.WRITE_WIDTH_A(0),
					.WRITE_WIDTH_B(0),
					.INIT_00(data_init(IMAGE, 0)),
					.INIT_01(data_init(IMAGE, 1)),
					.INIT_02(data_init(IMAGE, 2)),
					.INIT_03(data_init(IMAGE, 3)),
					.INIT_04(data_init(IMAGE, 4)),
					.INIT_05(data_init(IMAGE, 5)),
					.INIT_06(data_init(IMAGE, 6)),
					.INIT_07(data_init(IMAGE, 7)),
					.INIT_08(data_init(IMAGE, 8)),
					.INIT_09(data_init(IMAGE, 9)),
					.INIT_0A(data_init(IMAGE, 10)),
					.INIT_0B(data_init(IMAGE, 11)),
					.INIT_0C(data_init(IMAGE, 12)),
					.INIT_0D(data_init(IMAGE, 13)),
					.INIT_0E(data_init(IMAGE, 14)),
					.INIT_0F(data_init(IMAGE, 15)),
					.INIT_10(data_init(IMAGE, 16)),
					.INIT_11(data_init(IMAGE, 17)),
					.INIT_12(data_init(IMAGE, 18)),
					.INIT_13(data_init(IMAGE, 19)),
					.INIT_14(data_init(IMAGE, 20)),
					.INIT_15(data_init(IMAGE, 21)),
					.INIT_16(data_init(IMAGE, 22)),
					.INIT_17(data_init(IMAGE, 23)),
					.INIT_18(data_init(IMAGE, 24)),
					.INIT_19(data_init(IMAGE, 25)),
					.INIT_1A(data_init(IMAGE, 26)),
					.INIT_1B(data_init(IMAGE, 27)),
					.INIT_1C(data_init(IMAGE, 28)),
					.INIT_1D(data_init(IMAGE, 29)),
					.INIT_1E(data_init(IMAGE, 30)),
					.INIT_1F(data_init(IMAGE, 31)),
					.INITP_00(parity_init(IMAGE, 0)),
					.INITP_01(parity_init(IMAGE, 1)),
					.INITP_02(parity_init(IMAGE, 2)),
					.INITP_03(parity_init(IMAGE, 3))
				) u_tdp(
					.CLKARDCLK(clk),
					.CLKBWRCLK(clk),
					.ENARDEN(a_en),
					.ENBWREN(b_en),
					.ADDRARDADDR({1'b0, a_address, 4'b0000}),
					.ADDRBWRADDR({1'b0, b_address, 4'b0000}),
					.DOADO(a_q[15:0]),
					.DOBDO(b_q[15:0]),
					.DOPADOP(a_q[17:16]),
					.DOPBDOP(b_q[17:16]),
					.WEA(2'b00),
					.WEBWE(4'b0000),
					.DIADI(16'b0000000000000000),
					.DIBDI(16'b0000000000000000),
					.DIPADIP(2'b00),
					.DIPBDIP(2'b00),
					.REGCEAREGCE(1'b1),
					.REGCEB(1'b1),
					.RSTRAMARSTRAM(1'b0),
					.RSTRAMB(1'b0),
					.RSTREGARSTREG(1'b0),
					.RSTREGB(1'b0)
				);
				assign bank_response[18 * bank+:18] = a_q;
				assign shared_prefix_coefficient[32 * bank+:32] = {b_q[15:0], a_q[15:0]};
			end
			reg rm_check_q;
			reg [31:0] rm_tag_q;
			reg [46:0] num_expected_q;
			reg [34:0] rem_expected_q;
			always @(posedge clk) begin
				rm_check_q <= (rst_n && !recover_owner) && shared_prefix_enable;
				rm_tag_q <= shared_prefix_address;
				num_expected_q <= num_rom[num_address];
				rem_expected_q <= rem_rom[rem_address];
				if (rst_n) begin
					if (num_issue)
						;
					if (rem_issue)
						;
					if (rm_check_q) begin : sv2v_autoblock_20
						reg signed [31:0] i;
						for (i = 0; i < 4; i = i + 1)
							if (((^(rm_tag_q[8 * i+:8])) !== 1'bx))
								;
					end
				end
			end
		end
		else begin : g_private_num
			assign shared_prefix_coefficient = 0;
			always @(posedge clk) rem_word <= rem_rom[rem_address];
			always @(posedge clk) num_rest_q <= num_rom[num_address];
		end
	endgenerate
	always @(posedge clk) begin
		num_control_q <= num_control_rom[num_address];
		quot_rest_q <= quot_rom[quot_address];
		quot_f_q <= quot_f_rom[quot_address[5:0]];
	end
endmodule
