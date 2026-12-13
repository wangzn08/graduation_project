// hqc_rs_aligned.v
// 作用：接收 RS 符号流，协调译码前端与消息恢复，输出消息和不可纠正标志。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 cd0264e。root-grid 两张 ROM 已改从 rtl/data 加载。

module hqc_rs_aligned (
	clk,
	rst_n,
	start,
	in_symbol,
	in_valid,
	in_ready,
	busy,
	message,
	out_valid,
	out_ready,
	uncorrectable,
	done,
	shared_prefix_address,
	shared_prefix_enable,
	shared_prefix_real,
	shared_prefix_coefficient
);
	parameter MATRIX_FILE = "";
	parameter METADATA_FILE = "";
	parameter POLYNOMIAL_FILE = "";
	parameter OUTPUT_METADATA_FILE = "";
	parameter [0:0] PIPELINED_DIVISION = 1;
	parameter [0:0] SHARE_PREFIX_ROM = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [7:0] in_symbol;
	input wire in_valid;
	output wire in_ready;
	output wire busy;
	output wire [127:0] message;
	output wire out_valid;
	input wire out_ready;
	output wire uncorrectable;
	output wire done;
	input wire [31:0] shared_prefix_address;
	input wire shared_prefix_enable;
	input wire shared_prefix_real;
	output wire [63:0] shared_prefix_coefficient;
	reg active_q;
	reg recover_phase_q;
	wire initialize = start && !active_q;
	wire front_done;
	wire front_busy;
	wire recover_ready;
	wire coefficient_read;
	wire coefficient_ready;
	wire coefficient_valid;
	wire winner_row;
	wire [4:0] coefficient_address;
	wire [4:0] anchor_base;
	wire [4:0] queue_count;
	wire [31:0] coefficient_data;
	wire [31:0] anchor_data;
	wire anchor_read;
	wire anchor_ready;
	wire anchor_valid;
	wire [31:0] front_a;
	wire [31:0] front_b;
	wire [31:0] recover_a;
	wire [31:0] recover_b;
	wire [31:0] products;
	wire [7:0] front_inverse_a;
	wire [7:0] recover_inverse_a;
	wire [7:0] inverse_value;
	wire [127:0] root_grid_h;
	wire [127:0] root_grid_received;
	wire [31:0] operand_a = recover_a | front_a;
	wire [31:0] operand_b = recover_b | front_b;
	assign busy = active_q;
	genvar _gv_lane_13;
	generate
		for (_gv_lane_13 = 0; _gv_lane_13 < 4; _gv_lane_13 = _gv_lane_13 + 1) begin : g_shared_product
			localparam lane = _gv_lane_13;
			gf256_mul_rom_pair u_mul(
				.clk(clk),
				.a(operand_a[8 * lane+:8]),
				.b(operand_b[8 * lane+:8]),
				.p(products[8 * lane+:8])
			);
		end
	endgenerate
	gf256_inv u_shared_inverse(
		.a((recover_phase_q ? recover_inverse_a : front_inverse_a)),
		.inv(inverse_value)
	);
	hqc_wb_front_aligned #(
		.MATRIX_FILE(MATRIX_FILE),
		.METADATA_FILE(METADATA_FILE),
		.EXTERNAL_ARITH(1)
	) u_front(
		.clk(clk),
		.rst_n(rst_n),
		.start(initialize),
		.in_symbol(in_symbol),
		.in_valid(in_valid),
		.in_ready(in_ready),
		.busy(front_busy),
		.done(front_done),
		.coefficient_read(coefficient_read),
		.coefficient_address(coefficient_address),
		.coefficient_ready(coefficient_ready),
		.coefficient_valid(coefficient_valid),
		.coefficient_data(coefficient_data),
		.winner_row(winner_row),
		.anchor_read(anchor_read),
		.anchor_base(anchor_base),
		.anchor_ready(anchor_ready),
		.anchor_valid(anchor_valid),
		.anchor_data(anchor_data),
		.queued_symbols(queue_count),
		.shared_mul_a(front_a),
		.shared_mul_b(front_b),
		.shared_mul_product(products),
		.shared_inverse_a(front_inverse_a),
		.shared_inverse_value(inverse_value),
		.root_grid_h(root_grid_h),
		.root_grid_received(root_grid_received)
	);
	assign anchor_read = 0;
	assign anchor_base = 0;
	assign shared_prefix_coefficient = 0;
	reg root_done_q;
	always @(posedge clk) root_done_q <= (rst_n && out_valid) && out_ready;
	assign done = root_done_q;
	assign coefficient_address[4] = 0;
	hqc_wb_recover_root_grid #(
		.PAIR_FILE("../rtl/data/root_grid_pairs.mem"),
		.QUAD_FILE("../rtl/data/root_grid_quads.mem")
	) u_recover(
		.clk(clk),
		.rst_n(rst_n),
		.start(front_done),
		.anchor_values(root_grid_h),
		.received_symbols(root_grid_received),
		.ready(recover_ready),
		.coefficient_read(coefficient_read),
		.coefficient_address(coefficient_address[3:0]),
		.coefficient_valid(coefficient_valid),
		.coefficient_data((winner_row ? coefficient_data[31:16] : coefficient_data[15:0])),
		.mul_a(recover_a),
		.mul_b(recover_b),
		.mul_product(products),
		.inverse_a(recover_inverse_a),
		.inverse_value(inverse_value),
		.message(message),
		.out_valid(out_valid),
		.out_ready(out_ready),
		.uncorrectable(uncorrectable)
	);
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			active_q <= 0;
			recover_phase_q <= 0;
		end
		else begin
			if (initialize) begin
				active_q <= 1;
				recover_phase_q <= 0;
			end
			if (front_done)
				recover_phase_q <= 1;
			if (out_valid && out_ready)
				active_q <= 0;
		end
	always @(posedge clk)
		if (rst_n && active_q) begin
			if (recover_phase_q)
				;
		end
	always @(posedge clk)
		if (rst_n && front_done)
			;
endmodule
