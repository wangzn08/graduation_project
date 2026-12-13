// hqc_codec_encode_only.v
// 作用：把输入消息经 RS 外码和 RM 内码编码为密文计算所需的码字。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 ca1f5f6。

module encoder_reference (
	clk,
	rst_n,
	start,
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
	busy,
	done
);
	reg _sv2v_0;
	parameter [0:0] HQC51 = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [127:0] in_word;
	input wire [15:0] in_keep;
	input wire in_valid;
	input wire in_last;
	output wire in_ready;
	output reg [127:0] out_word;
	output wire [15:0] out_keep;
	output wire out_valid;
	output wire out_last;
	input wire out_ready;
	output wire busy;
	output wire done;
	localparam [239:0] GENERATOR_50 = 240'h59459974b0756f4b49e9f2e941d2158b67ad437669d2ae6e4a45e452ffb5;
	localparam [239:0] GENERATOR_51 = 240'h4a51e072dd736e585b978b9754b815f261c7577168b8c56f59519c4780d9;
	localparam [7:0] REDUCTION = (HQC51 ? 8'h1b : 8'h1d);
	localparam [6:0] RM_COORD_XOR = (HQC51 ? 7'h07 : 7'h00);
	reg [2:0] state;
	reg [127:0] message_q;
	reg [7:0] parity_q [0:29];
	reg [3:0] byte_q;
	reg [5:0] symbol_q;
	reg [1:0] repeat_q;
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	wire [7:0] operand = message_q[8 * (15 - sv2v_cast_32_signed(byte_q))+:8] ^ parity_q[29];
	wire [7:0] encoded_symbol = (symbol_q < 30 ? parity_q[symbol_q] : message_q[8 * (sv2v_cast_32_signed(symbol_q) - 30)+:8]);
	wire [7:0] product [0:29];
	function automatic [7:0] mask;
		input reg [7:0] c;
		input reg signed [31:0] bit_id;
		reg [7:0] column;
		begin
			column = c;
			begin : sv2v_autoblock_1
				reg signed [31:0] i;
				for (i = 0; i < 8; i = i + 1)
					begin
						mask[i] = column[bit_id];
						column = {column[6:0], 1'b0} ^ (REDUCTION & {8 {column[7]}});
					end
			end
		end
	endfunction
	genvar _gv_c_3;
	generate
		for (_gv_c_3 = 0; _gv_c_3 < 30; _gv_c_3 = _gv_c_3 + 1) begin : g_constant
			localparam c = _gv_c_3;
			genvar _gv_b_8;
			for (_gv_b_8 = 0; _gv_b_8 < 8; _gv_b_8 = _gv_b_8 + 1) begin : g_bit
				localparam b = _gv_b_8;
				localparam [7:0] M = mask((HQC51 ? GENERATOR_51[(29 - c) * 8+:8] : GENERATOR_50[(29 - c) * 8+:8]), b);
				assign product[c][b] = ^(operand & M);
			end
		end
	endgenerate
	function automatic signed [6:0] sv2v_cast_7_signed;
		input reg signed [6:0] inp;
		sv2v_cast_7_signed = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		out_word = 0;
		if (state == 3'd3) begin : sv2v_autoblock_2
			reg signed [31:0] bit_id;
			for (bit_id = 0; bit_id < 128; bit_id = bit_id + 1)
				out_word[bit_id] = encoded_symbol[7] ^ ^(encoded_symbol[6:0] & (sv2v_cast_7_signed(bit_id) ^ RM_COORD_XOR));
		end
	end
	assign in_ready = state == 3'd1;
	assign out_valid = (state == 3'd3) || (state == 3'd4);
	assign out_keep = (state == 3'd4 ? 16'h0001 : 16'hffff);
	assign out_last = state == 3'd4;
	assign busy = state != 3'd0;
	assign done = state == 3'd5;
	always @(posedge clk or negedge rst_n)
		if (!rst_n)
			state <= 3'd0;
		else
			case (state)
				3'd0:
					if (start) begin
						byte_q <= 0;
						symbol_q <= 0;
						repeat_q <= 0;
						begin : sv2v_autoblock_3
							reg signed [31:0] i;
							for (i = 0; i < 30; i = i + 1)
								parity_q[i] <= 0;
						end
						state <= 3'd1;
					end
				3'd1:
					if (in_valid) begin
						begin : sv2v_autoblock_4
							reg signed [31:0] i;
							for (i = 0; i < 16; i = i + 1)
								if (in_keep[i])
									message_q[8 * i+:8] <= in_word[8 * i+:8];
						end
						if (in_last)
							state <= 3'd2;
					end
				3'd2: begin
					parity_q[0] <= product[0];
					begin : sv2v_autoblock_5
						reg signed [31:0] i;
						for (i = 1; i < 30; i = i + 1)
							parity_q[i] <= parity_q[i - 1] ^ product[i];
					end
					if (byte_q == 15)
						state <= 3'd3;
					else
						byte_q <= byte_q + 1'b1;
				end
				3'd3:
					if (out_ready) begin
						if (repeat_q == 2) begin
							repeat_q <= 0;
							if (symbol_q == 45)
								state <= 3'd4;
							else
								symbol_q <= symbol_q + 1'b1;
						end
						else
							repeat_q <= repeat_q + 1'b1;
					end
				3'd4:
					if (out_ready)
						state <= 3'd5;
				3'd5: state <= 3'd0;
				default: state <= 3'd0;
			endcase
	initial _sv2v_0 = 0;
endmodule
