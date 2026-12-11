// hqc_quotient_schedule_factored.v
// 作用：按地址输出 RS 商多项式计算的调度控制字。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 a12851a。

module hqc_quotient_schedule_factored (
	clk,
	address,
	word_out
);
	input wire clk;
	input wire [9:0] address;
	output wire [31:0] word_out;
	(* rom_style = "distributed" *) reg [13:0] f_rom [0:63];
	(* rom_style = "distributed" *) reg [11:0] e_rom [0:63];
	reg [13:0] f_q;
	reg [11:0] e_q;
	reg [1:0] rotation_q;
	wire [3:0] paired;
	function automatic signed [1:0] sv2v_cast_2_signed;
		input reg signed [1:0] inp;
		sv2v_cast_2_signed = inp;
	endfunction
	initial begin : sv2v_autoblock_1
		reg signed [31:0] entry;
		for (entry = 0; entry < 64; entry = entry + 1)
			begin : sv2v_autoblock_2
				reg signed [31:0] variable_field;
				reg signed [31:0] group_id;
				reg signed [31:0] base;
				reg [3:0] f_valid;
				reg [3:0] e_valid;
				reg [7:0] f_rows;
				reg [7:0] e_rows;
				variable_field = entry / 4;
				group_id = entry % 4;
				base = (variable_field + 1) + (4 * group_id);
				f_valid = 1'sb0;
				e_valid = 1'sb0;
				f_rows = 1'sb0;
				e_rows = 1'sb0;
				begin : sv2v_autoblock_3
					reg signed [31:0] bank;
					for (bank = 0; bank < 4; bank = bank + 1)
						begin : sv2v_autoblock_4
							reg signed [31:0] f_row;
							reg signed [31:0] e_top;
							f_row = (base / 4) + (bank < (base % 4) ? 1 : 0);
							e_top = (variable_field > bank ? ((variable_field - 1) - bank) / 4 : 0);
							if (f_row < 4) begin
								f_valid[bank] = 1'b1;
								f_rows[2 * bank+:2] = sv2v_cast_2_signed(f_row);
							end
							if ((variable_field > bank) && (e_top >= group_id)) begin
								e_valid[bank] = 1'b1;
								e_rows[2 * bank+:2] = sv2v_cast_2_signed(e_top - group_id);
							end
						end
				end
				f_rom[entry] = {f_valid, f_rows, base >= 32'sd12, group_id == 32'sd0};
				e_rom[entry] = {e_valid, e_rows};
			end
	end
	always @(posedge clk) begin
		f_q <= f_rom[address[5:0]];
		e_q <= e_rom[{address[9:6], address[1:0]}];
		rotation_q <= address[7:6] + address[3:2];
	end
	genvar _gv_bank_8;
	generate
		for (_gv_bank_8 = 0; _gv_bank_8 < 4; _gv_bank_8 = _gv_bank_8 + 1) begin : g_pair
			localparam bank = _gv_bank_8;
			wire [1:0] e_bank = rotation_q - sv2v_cast_2_signed(bank);
			assign paired[bank] = f_q[10 + bank] && e_q[8 + e_bank];
		end
	endgenerate
	assign word_out = {f_q[13:2], e_q, paired, f_q[1:0], rotation_q};
endmodule
