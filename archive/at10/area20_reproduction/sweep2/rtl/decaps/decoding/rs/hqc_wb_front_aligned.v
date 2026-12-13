// hqc_wb_front_aligned.v
// 作用：协调锚点计算和插值基更新，向 RS 恢复级提供系数及锚点数据。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。

module hqc_wb_front_aligned (
	clk,
	rst_n,
	start,
	in_symbol,
	in_valid,
	in_ready,
	busy,
	done,
	coefficient_read,
	coefficient_address,
	coefficient_ready,
	coefficient_valid,
	coefficient_data,
	winner_row,
	anchor_read,
	anchor_base,
	anchor_ready,
	anchor_valid,
	anchor_data,
	queued_symbols,
	shared_mul_a,
	shared_mul_b,
	shared_mul_product,
	shared_inverse_a,
	shared_inverse_value,
	root_grid_h,
	root_grid_received
);
	parameter MATRIX_FILE = "";
	parameter METADATA_FILE = "";
	parameter [0:0] EXTERNAL_ARITH = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [7:0] in_symbol;
	input wire in_valid;
	output wire in_ready;
	output wire busy;
	output reg done;
	input wire coefficient_read;
	input wire [4:0] coefficient_address;
	output wire coefficient_ready;
	output wire coefficient_valid;
	output wire [31:0] coefficient_data;
	output wire winner_row;
	input wire anchor_read;
	input wire [4:0] anchor_base;
	output wire anchor_ready;
	output wire anchor_valid;
	output wire [31:0] anchor_data;
	output wire [4:0] queued_symbols;
	output wire [31:0] shared_mul_a;
	output wire [31:0] shared_mul_b;
	input wire [31:0] shared_mul_product;
	output wire [7:0] shared_inverse_a;
	input wire [7:0] shared_inverse_value;
	output reg [127:0] root_grid_h;
	output reg [127:0] root_grid_received;
	reg [1:0] state;
	(* rom_style = "distributed" *) reg [31:0] metadata [0:45];
	reg [31:0] metadata_q;
	reg [5:0] metadata_tag_q;
	initial $readmemh(METADATA_FILE, metadata);
	(* ram_style = "distributed" *) reg [7:0] queue [0:15];
	reg [3:0] read_pointer_q;
	reg [3:0] write_pointer_q;
	reg [4:0] count_q;
	reg [5:0] accepted_q;
	reg [5:0] consumed_q;
	reg [7:0] head_q;
	wire [7:0] head = head_q;
	wire [5:0] metadata_address = (consumed_q < 46 ? consumed_q : 6'd0);
	wire initialize = start && ((state == 2'd0) || (state == 2'd3));
	wire push = in_valid && in_ready;
	wire anchor_in_ready;
	wire anchor_busy;
	wire anchor_done;
	wire basis_ready;
	wire basis_busy;
	wire basis_done;
	wire [5:0] basis_index;
	wire anchor_input = (state == 2'd1) && (count_q != 0);
	wire basis_input = ((state == 2'd2) && (count_q != 0)) && (consumed_q < 46);
	wire basis_accept = basis_input && basis_ready;
	wire pop = (anchor_input && anchor_in_ready) || basis_accept;
	wire [31:0] anchor_a;
	wire [31:0] anchor_b;
	wire [31:0] basis_a;
	wire [31:0] basis_b;
	wire [31:0] product;
	wire [7:0] inverse_a;
	wire [7:0] inverse_value;
	reg anchor_owner_q;
	reg basis_owner_q;
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			anchor_owner_q <= 0;
			basis_owner_q <= 0;
		end
		else if (initialize) begin
			anchor_owner_q <= 1;
			basis_owner_q <= 0;
		end
		else if (anchor_owner_q && anchor_done) begin
			anchor_owner_q <= 0;
			basis_owner_q <= 1;
		end
		else if ((basis_owner_q && basis_done) && (basis_index == 30))
			basis_owner_q <= 0;
	wire [31:0] operand_a = (anchor_a & {32 {anchor_owner_q}}) | (basis_a & {32 {basis_owner_q}});
	wire [31:0] operand_b = (anchor_b & {32 {anchor_owner_q}}) | (basis_b & {32 {basis_owner_q}});
	wire h_read_ready;
	wire h_read_valid;
	wire [31:0] h_read_data;
	wire public_anchor_read = ((state == 2'd3) && anchor_read) && !start;
	function automatic [4:0] sv2v_cast_5;
		input reg [4:0] inp;
		sv2v_cast_5 = inp;
	endfunction
	wire [4:0] h_base = (state == 2'd3 ? anchor_base : sv2v_cast_5(consumed_q - 16));
	assign in_ready = ((((state == 2'd1) || (state == 2'd2)) && (accepted_q < 46)) && (count_q < 16)) && !start;
	assign busy = (state == 2'd1) || (state == 2'd2);
	assign queued_symbols = count_q;
	assign coefficient_ready = (state == 2'd3) && !start;
	assign anchor_ready = ((state == 2'd3) && h_read_ready) && !start;
	assign anchor_valid = (state == 2'd3) && h_read_valid;
	assign anchor_data = h_read_data;
	reg [3:0] root_slot_q;
	reg root_pending_q;
	function automatic [3:0] sv2v_cast_4;
		input reg [3:0] inp;
		sv2v_cast_4 = inp;
	endfunction
	always @(posedge clk)
		if (!rst_n)
			root_pending_q <= 0;
		else begin
			root_pending_q <= basis_accept && (consumed_q >= 30);
			if (basis_accept && (consumed_q >= 30)) begin
				root_slot_q <= sv2v_cast_4(consumed_q - 30);
				root_grid_received[8 * sv2v_cast_4(consumed_q - 30)+:8] <= head;
			end
			if (root_pending_q)
				root_grid_h[8 * root_slot_q+:8] <= h_read_data[7:0];
		end
	always @(posedge clk)
		if (rst_n && root_pending_q)
			;
	assign shared_mul_a = operand_a;
	assign shared_mul_b = operand_b;
	assign shared_inverse_a = inverse_a;
	generate
		if (EXTERNAL_ARITH) begin : g_external
			assign product = shared_mul_product;
			assign inverse_value = shared_inverse_value;
		end
		else begin : g_local
			genvar _gv_lane_11;
			for (_gv_lane_11 = 0; _gv_lane_11 < 4; _gv_lane_11 = _gv_lane_11 + 1) begin : g_product
				localparam lane = _gv_lane_11;
				gf256_mul u_mul(
					.a(operand_a[8 * lane+:8]),
					.b(operand_b[8 * lane+:8]),
					.p(product[8 * lane+:8])
				);
			end
			gf256_inv u_inverse(
				.a(inverse_a),
				.inv(inverse_value)
			);
		end
	endgenerate
	hqc_wb_anchor_aligned #(
		.MATRIX_FILE(MATRIX_FILE),
		.METADATA_FILE(METADATA_FILE)
	) u_anchor(
		.clk(clk),
		.rst_n(rst_n),
		.start(initialize),
		.in_symbol(head),
		.in_valid(anchor_input),
		.inverse_weight(metadata_q[7:0]),
		.in_ready(anchor_in_ready),
		.busy(anchor_busy),
		.done(anchor_done),
		.mul_a(anchor_a),
		.mul_b(anchor_b),
		.mul_product(product),
		.read_valid(basis_accept || public_anchor_read),
		.read_base(h_base),
		.read_ready(h_read_ready),
		.read_done(h_read_valid),
		.read_data(h_read_data)
	);
	hqc_wb_basis_scheduled #(
		.EXTERNAL_ARITH(1),
		.SYNC_ANCHOR(1)
	) u_basis(
		.clk(clk),
		.rst_n(rst_n),
		.init(initialize),
		.step_valid(basis_input),
		.step_ready(basis_ready),
		.symbol_in(head),
		.anchor_value(h_read_data[7:0]),
		.inverse_weight(metadata_q[7:0]),
		.inverse_anchor(metadata_q[15:8]),
		.point(metadata_q[23:16]),
		.next_point(metadata_q[31:24]),
		.busy(basis_busy),
		.step_done(basis_done),
		.step_index(basis_index),
		.winner_row(winner_row),
		.peek_valid(coefficient_read && coefficient_ready),
		.peek_addr(coefficient_address),
		.peek_done(coefficient_valid),
		.peek_data(coefficient_data),
		.shared_mul_a(basis_a),
		.shared_mul_b(basis_b),
		.shared_mul_product(product),
		.shared_inverse_a(inverse_a),
		.shared_inverse_value(inverse_value)
	);
	always @(negedge clk) begin
		metadata_q <= metadata[metadata_address];
		metadata_tag_q <= metadata_address;
	end
	wire [3:0] next_read_pointer = read_pointer_q + (pop ? 4'd1 : 4'd0);
	always @(posedge clk) begin
		if (push)
			queue[write_pointer_q] <= in_symbol;
		if (initialize)
			head_q <= 0;
		else if (push && (write_pointer_q == next_read_pointer))
			head_q <= in_symbol;
		else
			head_q <= queue[next_read_pointer];
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state <= 2'd0;
			done <= 0;
			read_pointer_q <= 0;
			write_pointer_q <= 0;
			count_q <= 0;
			accepted_q <= 0;
			consumed_q <= 0;
		end
		else begin
			done <= 0;
			if (initialize) begin
				state <= 2'd1;
				read_pointer_q <= 0;
				write_pointer_q <= 0;
				count_q <= 0;
				accepted_q <= 0;
				consumed_q <= 0;
			end
			else begin
				case ({push, pop})
					2'b10: count_q <= count_q + 1'b1;
					2'b01: count_q <= count_q - 1'b1;
					default:
						;
				endcase
				if (push) begin
					write_pointer_q <= write_pointer_q + 1'b1;
					accepted_q <= accepted_q + 1'b1;
				end
				if (pop) begin
					read_pointer_q <= read_pointer_q + 1'b1;
					consumed_q <= consumed_q + 1'b1;
				end
				if ((state == 2'd1) && anchor_done)
					state <= 2'd2;
				if (((state == 2'd2) && basis_done) && (basis_index == 30)) begin
					state <= 2'd3;
					done <= 1;
				end
			end
		end
	always @(posedge clk)
		if (rst_n) begin
			if (basis_accept)
				;
			if (pop)
				;
		end
	always @(posedge clk)
		if (rst_n && pop)
			;
endmodule
