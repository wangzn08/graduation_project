// hqc_wb_anchor_aligned.v
// 作用：由输入符号和逆权重计算 RS 译码所需的锚点数据。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。

module hqc_wb_anchor_aligned (
	clk,
	rst_n,
	start,
	in_symbol,
	inverse_weight,
	in_valid,
	in_ready,
	busy,
	done,
	mul_a,
	mul_b,
	mul_product,
	read_valid,
	read_base,
	read_ready,
	read_done,
	read_data
);
	parameter MATRIX_FILE = "";
	parameter METADATA_FILE = "";
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [7:0] in_symbol;
	input wire [7:0] inverse_weight;
	input wire in_valid;
	output wire in_ready;
	output wire busy;
	output reg done;
	output wire [31:0] mul_a;
	output wire [31:0] mul_b;
	input wire [31:0] mul_product;
	input wire read_valid;
	input wire [4:0] read_base;
	output wire read_ready;
	output reg read_done;
	output wire [31:0] read_data;
	reg [1:0] state;
	reg active_q;
	reg finished_q;
	reg [3:0] anchor_q;
	reg [2:0] group_q;
	reg [7:0] scaled_q;
	(* rom_style = "block" *) reg [31:0] matrix [0:127];
	reg [31:0] matrix_q;
	reg write_valid_q;
	reg [2:0] write_row_q;
	reg [31:0] write_data_q;
	wire [7:0] bank_data [0:3];
	wire [7:0] memory_data [0:3];
	reg [1:0] read_offset_q;
	reg [3:0] read_mask_q;
	wire accept = in_valid && in_ready;
	wire reading = read_valid && read_ready;
	wire matrix_re = (state == 2'd1) || ((state == 2'd2) && (group_q < 7));
	wire [6:0] matrix_address = {anchor_q, (state == 2'd1 ? 3'd0 : group_q + 1'b1)};
	assign in_ready = ((state == 2'd0) && active_q) && !start;
	assign busy = state != 2'd0;
	assign read_ready = ((state == 2'd0) && finished_q) && !start;
	initial $readmemh(MATRIX_FILE, matrix);
	genvar _gv_bank_6;
	function automatic signed [1:0] sv2v_cast_2_signed;
		input reg signed [1:0] inp;
		sv2v_cast_2_signed = inp;
	endfunction
	generate
		for (_gv_bank_6 = 0; _gv_bank_6 < 4; _gv_bank_6 = _gv_bank_6 + 1) begin : g_bank
			localparam bank = _gv_bank_6;
			(* ram_style = "distributed" *) reg [7:0] values [0:7];
			reg [7:0] read_q;
			wire [1:0] read_delta = sv2v_cast_2_signed(bank) - read_base[1:0];
			wire [5:0] logical_index = {1'b0, read_base} + {4'b0000, read_delta};
			wire value_re = (((state == 2'd1) && (anchor_q != 0)) || (((state == 2'd2) && (group_q < 7)) && (anchor_q != 0))) || (reading && (logical_index < 30));
			wire [2:0] value_address = (state == 2'd1 ? 3'd0 : (state == 2'd2 ? group_q + 1'b1 : logical_index[4:2]));
			wire [1:0] selected_bank = (reading ? read_base[1:0] + sv2v_cast_2_signed(bank) : sv2v_cast_2_signed(bank));
			wire computing_read = ((state == 2'd1) || ((state == 2'd2) && (group_q < 7))) && (anchor_q != 0);
			assign memory_data[bank] = values[value_address];
			assign bank_data[bank] = read_q;
			assign mul_a[8 * bank+:8] = (state == 2'd0 ? (bank == 0 ? in_symbol : 8'd0) : (state == 2'd2 ? scaled_q : 8'd0));
			assign mul_b[8 * bank+:8] = (state == 2'd0 ? (bank == 0 ? inverse_weight : 8'd0) : (state == 2'd2 ? matrix_q[8 * bank+:8] : 8'd0));
			always @(posedge clk) begin
				if (computing_read || reading)
					read_q <= memory_data[selected_bank];
				if (write_valid_q)
					values[write_row_q] <= write_data_q[8 * bank+:8];
			end
		end
	endgenerate
	genvar _gv_lane_10;
	generate
		for (_gv_lane_10 = 0; _gv_lane_10 < 4; _gv_lane_10 = _gv_lane_10 + 1) begin : g_read_output
			localparam lane = _gv_lane_10;
			wire [1:0] bank = read_offset_q + sv2v_cast_2_signed(lane);
			assign read_data[8 * lane+:8] = (read_mask_q[lane] ? bank_data[lane] : 8'd0);
		end
	endgenerate
	always @(negedge clk)
		if (matrix_re)
			matrix_q <= matrix[matrix_address];
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state <= 2'd0;
			active_q <= 0;
			finished_q <= 0;
			anchor_q <= 0;
			write_valid_q <= 0;
			done <= 0;
			read_done <= 0;
			read_mask_q <= 0;
		end
		else begin
			write_valid_q <= 0;
			done <= 0;
			read_done <= reading;
			if (reading) begin
				read_offset_q <= read_base[1:0];
				begin : sv2v_autoblock_1
					reg signed [31:0] lane;
					for (lane = 0; lane < 4; lane = lane + 1)
						read_mask_q[lane] <= (sv2v_cast_32_signed(read_base) + lane) < 30;
				end
			end
			if (start && (state == 2'd0)) begin
				active_q <= 1;
				finished_q <= 0;
				anchor_q <= 0;
			end
			else
				case (state)
					2'd0:
						if (accept) begin
							scaled_q <= mul_product[7:0];
							group_q <= 0;
							state <= 2'd1;
						end
					2'd1: state <= 2'd2;
					2'd2: begin
						write_valid_q <= 1;
						write_row_q <= group_q;
						begin : sv2v_autoblock_2
							reg signed [31:0] bank;
							for (bank = 0; bank < 4; bank = bank + 1)
								write_data_q[8 * bank+:8] <= mul_product[8 * bank+:8] ^ (anchor_q != 0 ? bank_data[bank] : 8'd0);
						end
						if (group_q == 7)
							state <= 2'd3;
						else
							group_q <= group_q + 1'b1;
					end
					2'd3: begin
						state <= 2'd0;
						if (anchor_q == 15) begin
							active_q <= 0;
							finished_q <= 1;
							done <= 1;
						end
						else
							anchor_q <= anchor_q + 1'b1;
					end
					default: state <= 2'd0;
				endcase
		end
	always @(posedge clk)
		if (rst_n && start)
			;
endmodule
