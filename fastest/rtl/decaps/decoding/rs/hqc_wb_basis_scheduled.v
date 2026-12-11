// hqc_wb_basis_scheduled.v
// 作用：按步更新 Welch–Berlekamp 插值基，提供候选行与系数读取接口。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。

module hqc_wb_basis_scheduled (
	clk,
	rst_n,
	init,
	step_valid,
	step_ready,
	symbol_in,
	anchor_value,
	inverse_weight,
	inverse_anchor,
	point,
	next_point,
	busy,
	step_done,
	step_index,
	winner_row,
	peek_valid,
	peek_addr,
	peek_done,
	peek_data,
	shared_mul_a,
	shared_mul_b,
	shared_mul_product,
	shared_inverse_a,
	shared_inverse_value
);
	reg _sv2v_0;
	parameter [0:0] EXTERNAL_ARITH = 0;
	parameter [0:0] SYNC_ANCHOR = 0;
	input wire clk;
	input wire rst_n;
	input wire init;
	input wire step_valid;
	output wire step_ready;
	input wire [7:0] symbol_in;
	input wire [7:0] anchor_value;
	input wire [7:0] inverse_weight;
	input wire [7:0] inverse_anchor;
	input wire [7:0] point;
	input wire [7:0] next_point;
	output wire busy;
	output reg step_done;
	output wire [5:0] step_index;
	output wire winner_row;
	input wire peek_valid;
	input wire [4:0] peek_addr;
	output reg peek_done;
	output wire [31:0] peek_data;
	output wire [31:0] shared_mul_a;
	output wire [31:0] shared_mul_b;
	input wire [31:0] shared_mul_product;
	output wire [7:0] shared_inverse_a;
	input wire [7:0] shared_inverse_value;
	(* fsm_encoding = "one_hot" *) reg [3:0] state;
	reg initialized;
	reg pivot_q;
	reg zero_ratio_q;
	reg first_q;
	reg [5:0] index_q;
	reg [5:0] age_q;
	reg [6:0] rank_q [0:1];
	wire [4:0] bound [0:1];
	assign bound[0] = (rank_q[0] - 7'd2) >> 1;
	assign bound[1] = (rank_q[1] - 7'd1) >> 1;
	reg [4:0] k_q;
	reg [4:0] remaining_q [0:1];
	reg [1:0] eval_product_active;
	always @(posedge clk)
		if (!rst_n)
			eval_product_active <= 0;
		else begin : sv2v_autoblock_1
			reg signed [31:0] r;
			for (r = 0; r < 2; r = r + 1)
				if (state == 4'd8)
					eval_product_active[r] <= (!zero_ratio_q || (r != pivot_q)) && ((bound[r] != 0) || (r == pivot_q));
				else if ((state != 4'd9) || (remaining_q[r] == 1))
					eval_product_active[r] <= 0;
		end
	reg [7:0] scale_q;
	reg [7:0] h_q;
	reg [7:0] ia_q;
	reg [7:0] a_q;
	reg [7:0] next_a_q;
	reg [7:0] reciprocal_q;
	reg [7:0] ratio_q;
	reg [7:0] delta_q [0:1];
	reg [7:0] high_q [0:3];
	reg [7:0] acc_q [0:3];
	reg [7:0] cache_q [0:3];
	reg [3:0] read_enable;
	reg [3:0] write_enable_q;
	reg [4:0] read_address [0:3];
	reg [4:0] write_address_q;
	reg [7:0] write_data_q [0:3];
	reg [7:0] gf_a [0:3];
	reg [7:0] gf_b [0:3];
	wire [7:0] read_data [0:3];
	wire [7:0] product [0:3];
	wire [7:0] inverse_delta;
	wire choose_pivot = ((delta_q[0] != 0) && ((delta_q[1] == 0) || (rank_q[0] < rank_q[1])) ? 1'b0 : 1'b1);
	wire accept = step_valid && step_ready;
	assign step_ready = (((initialized && (index_q < 30)) && (state == 4'd0)) && !init) && !peek_valid;
	assign busy = state != 4'd0;
	assign step_index = index_q;
	assign winner_row = rank_q[0] > rank_q[1];
	assign shared_inverse_a = delta_q[choose_pivot];
	generate
		if (EXTERNAL_ARITH) begin : g_external_inv
			assign inverse_delta = shared_inverse_value;
		end
		else begin : g_local_inv
			gf256_inv u_inverse(
				.a(shared_inverse_a),
				.inv(inverse_delta)
			);
		end
	endgenerate
	wire initialize = init && (state == 4'd0);
	genvar _gv_row_id_1;
	generate
		for (_gv_row_id_1 = 0; _gv_row_id_1 < 2; _gv_row_id_1 = _gv_row_id_1 + 1) begin : g_coefficients
			localparam row_id = _gv_row_id_1;
			(* ram_style = "distributed" *) reg [15:0] memory [0:31];
			reg [15:0] read_q;
			reg read_zero_q;
			wire evaluating = ((state == 4'd7) || (state == 4'd8)) || (state == 4'd9);
			wire [5:0] live_bound = {1'b0, bound[row_id]} + (evaluating && (pivot_q == row_id) ? 6'd1 : 6'd0);
			wire we = initialize || write_enable_q[2 * row_id];
			wire [4:0] wa = (initialize ? 5'd0 : write_address_q);
			wire [15:0] wd = (initialize ? (row_id == 0 ? 16'h0001 : 16'h0100) : {write_data_q[(2 * row_id) + 1], write_data_q[2 * row_id]});
			always @(posedge clk) begin
				if (read_enable[2 * row_id]) begin
					read_q <= memory[read_address[2 * row_id]];
					read_zero_q <= read_address[2 * row_id] > live_bound;
				end
				if (we)
					memory[wa] <= wd;
			end
			assign read_data[2 * row_id] = (read_zero_q ? 8'd0 : read_q[7:0]);
			assign read_data[(2 * row_id) + 1] = (read_zero_q ? 8'd0 : read_q[15:8]);
			always @(posedge clk)
				if (rst_n) begin
					if (read_enable[2 * row_id])
						;
				end
		end
	endgenerate
	wire high_update = (state == 4'd5) && !zero_ratio_q;
	wire high_acc = ((state == 4'd5) || (state == 4'd6)) && zero_ratio_q;
	wire high_eval = (state == 4'd9) && eval_product_active[1];
	wire [1:0] high_row = {pivot_q, !pivot_q};
	genvar _gv_b_9;
	generate
		for (_gv_b_9 = 0; _gv_b_9 < 4; _gv_b_9 = _gv_b_9 + 1) begin : g_product
			localparam b = _gv_b_9;
			assign peek_data[8 * b+:8] = read_data[b];
			if ((b >= 2) && EXTERNAL_ARITH) begin : g_flat
				localparam signed [31:0] COL = b - 2;
				wire [7:0] a_flat;
				wire [7:0] b_flat;
				assign a_flat = (((high_q[COL] & {8 {high_update && high_row[0]}}) | (high_q[COL + 2] & {8 {high_update && high_row[1]}})) | (acc_q[COL] & {8 {high_acc && high_row[0]}})) | (acc_q[COL + 2] & {8 {(high_acc && high_row[1]) || high_eval}});
				assign b_flat = (ratio_q & {8 {high_update}}) | (next_a_q & {8 {high_acc || high_eval}});
				assign shared_mul_a[8 * b+:8] = a_flat;
				assign shared_mul_b[8 * b+:8] = b_flat;
				always @(negedge clk)
					if (rst_n)
						;
			end
			else begin : g_original
				assign shared_mul_a[8 * b+:8] = gf_a[b];
				assign shared_mul_b[8 * b+:8] = gf_b[b];
			end
			if (EXTERNAL_ARITH) begin : genblk2
				assign product[b] = shared_mul_product[8 * b+:8];
			end
			else begin : genblk2
				gf256_mul u_mul(
					.a(gf_a[b]),
					.b(gf_b[b]),
					.p(product[b])
				);
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		read_enable = 0;
		begin : sv2v_autoblock_2
			reg signed [31:0] b;
			for (b = 0; b < 4; b = b + 1)
				begin
					read_address[b] = 0;
					gf_a[b] = 0;
					gf_b[b] = 0;
					if ((state == 4'd0) && peek_valid) begin
						read_enable[b] = 1;
						read_address[b] = peek_addr;
					end
					if (state == 4'd3) begin
						read_enable[b] = 1;
						read_address[b] = bound[choose_pivot];
					end
					if ((state == 4'd4) && (bound[pivot_q] != 0)) begin
						read_enable[b] = 1;
						read_address[b] = bound[pivot_q] - 1'b1;
					end
					if ((state == 4'd5) && (k_q >= 2)) begin
						read_enable[b] = 1;
						read_address[b] = k_q - 2;
					end
					if ((state == 4'd7) && (!zero_ratio_q || ((b / 2) != pivot_q))) begin
						read_enable[b] = 1;
						read_address[b] = bound[b / 2] + ((b / 2) == pivot_q ? 5'd1 : 5'd0);
					end
					if (((state == 4'd8) && (!zero_ratio_q || ((b / 2) != pivot_q))) && (({1'b0, bound[b / 2]} + ((b / 2) == pivot_q ? 6'd1 : 6'd0)) != 0)) begin
						read_enable[b] = 1;
						read_address[b] = (bound[b / 2] + ((b / 2) == pivot_q ? 5'd1 : 5'd0)) - 1'b1;
					end
					if ((state == 4'd9) && (remaining_q[b / 2] > 1)) begin
						read_enable[b] = 1;
						read_address[b] = remaining_q[b / 2] - 2;
					end
				end
		end
		if (state == 4'd0) begin
			gf_a[0] = symbol_in;
			gf_b[0] = inverse_weight;
		end
		else
			case (state)
				4'd1: begin
					gf_a[0] = scale_q ^ (SYNC_ANCHOR ? anchor_value : h_q);
					gf_b[0] = ia_q;
				end
				4'd2: begin : sv2v_autoblock_3
					reg signed [31:0] r;
					for (r = 0; r < 2; r = r + 1)
						begin
							gf_a[r] = scale_q;
							gf_b[r] = cache_q[(2 * r) + 1];
						end
				end
				4'd4: begin
					gf_a[0] = delta_q[!pivot_q];
					gf_b[0] = reciprocal_q;
				end
				4'd5: begin : sv2v_autoblock_4
					reg signed [31:0] c;
					for (c = 0; c < 2; c = c + 1)
						begin
							gf_a[c] = high_q[(2 * pivot_q) + c];
							gf_b[c] = a_q;
							if (zero_ratio_q) begin
								gf_a[2 + c] = acc_q[(2 * pivot_q) + c];
								gf_b[2 + c] = next_a_q;
							end
							else begin
								gf_a[2 + c] = high_q[(2 * pivot_q) + c];
								gf_b[2 + c] = ratio_q;
							end
						end
				end
				4'd6:
					if (zero_ratio_q) begin : sv2v_autoblock_5
						reg signed [31:0] c;
						for (c = 0; c < 2; c = c + 1)
							begin
								gf_a[2 + c] = acc_q[(2 * pivot_q) + c];
								gf_b[2 + c] = next_a_q;
							end
					end
				4'd9: begin : sv2v_autoblock_6
					reg signed [31:0] b;
					for (b = 0; b < 4; b = b + 1)
						if (eval_product_active[b / 2]) begin
							gf_a[b] = acc_q[b];
							gf_b[b] = next_a_q;
						end
				end
				default:
					;
			endcase
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state <= 4'd0;
			initialized <= 0;
			index_q <= 0;
			write_enable_q <= 0;
			step_done <= 0;
			peek_done <= 0;
		end
		else begin
			step_done <= 0;
			peek_done <= (state == 4'd0) && peek_valid;
			write_enable_q <= 0;
			if (state != 4'd0)
				age_q <= age_q + 1'b1;
			if (init && (state == 4'd0)) begin
				initialized <= 1;
				index_q <= 0;
				rank_q[0] <= 2;
				rank_q[1] <= 1;
				cache_q[0] <= 1;
				cache_q[1] <= 0;
				cache_q[2] <= 0;
				cache_q[3] <= 1;
			end
			else
				case (state)
					4'd0:
						if (accept) begin
							scale_q <= product[0];
							h_q <= anchor_value;
							ia_q <= inverse_anchor;
							a_q <= point;
							next_a_q <= next_point;
							age_q <= 0;
							state <= 4'd1;
						end
					4'd1: begin
						scale_q <= product[0];
						state <= 4'd2;
					end
					4'd2: begin
						begin : sv2v_autoblock_7
							reg signed [31:0] r;
							for (r = 0; r < 2; r = r + 1)
								delta_q[r] <= cache_q[2 * r] ^ product[r];
						end
						state <= 4'd3;
					end
					4'd3: begin
						pivot_q <= choose_pivot;
						reciprocal_q <= inverse_delta;
						zero_ratio_q <= delta_q[!choose_pivot] == 0;
						state <= 4'd4;
					end
					4'd4: begin
						ratio_q <= product[0];
						k_q <= bound[pivot_q];
						first_q <= 1;
						write_address_q <= bound[pivot_q] + 1'b1;
						begin : sv2v_autoblock_8
							reg signed [31:0] b;
							for (b = 0; b < 4; b = b + 1)
								begin
									high_q[b] <= read_data[b];
									if ((b / 2) == pivot_q) begin
										write_enable_q[b] <= 1;
										write_data_q[b] <= read_data[b];
										acc_q[b] <= read_data[b];
									end
								end
						end
						state <= 4'd5;
					end
					4'd5: begin
						write_address_q <= k_q;
						begin : sv2v_autoblock_9
							reg signed [31:0] c;
							for (c = 0; c < 2; c = c + 1)
								begin
									write_enable_q[(2 * pivot_q) + c] <= 1;
									write_data_q[(2 * pivot_q) + c] <= product[c] ^ (k_q != 0 ? read_data[(2 * pivot_q) + c] : 8'd0);
									if (!zero_ratio_q) begin
										write_enable_q[(2 * !pivot_q) + c] <= 1;
										write_data_q[(2 * !pivot_q) + c] <= high_q[(2 * !pivot_q) + c] ^ product[2 + c];
									end
									else if (!first_q)
										acc_q[(2 * pivot_q) + c] <= product[2 + c] ^ write_data_q[(2 * pivot_q) + c];
								end
						end
						begin : sv2v_autoblock_10
							reg signed [31:0] b;
							for (b = 0; b < 4; b = b + 1)
								high_q[b] <= (k_q != 0 ? read_data[b] : 8'd0);
						end
						first_q <= 0;
						if (k_q == 0)
							state <= 4'd6;
						else
							k_q <= k_q - 1'b1;
					end
					4'd6: begin
						if (zero_ratio_q) begin : sv2v_autoblock_11
							reg signed [31:0] c;
							for (c = 0; c < 2; c = c + 1)
								cache_q[(2 * pivot_q) + c] <= product[2 + c] ^ write_data_q[(2 * pivot_q) + c];
						end
						state <= 4'd7;
					end
					4'd7: state <= 4'd8;
					4'd8: begin
						begin : sv2v_autoblock_12
							reg signed [31:0] r;
							for (r = 0; r < 2; r = r + 1)
								begin
									remaining_q[r] <= (zero_ratio_q && (r == pivot_q) ? 5'd0 : bound[r] + (r == pivot_q ? 5'd1 : 5'd0));
									if (!zero_ratio_q || (r != pivot_q)) begin : sv2v_autoblock_13
										reg signed [31:0] c;
										for (c = 0; c < 2; c = c + 1)
											begin
												acc_q[(2 * r) + c] <= read_data[(2 * r) + c];
												cache_q[(2 * r) + c] <= read_data[(2 * r) + c];
											end
									end
								end
						end
						state <= (zero_ratio_q && (bound[!pivot_q] == 0) ? 4'd10 : 4'd9);
					end
					4'd9: begin
						begin : sv2v_autoblock_14
							reg signed [31:0] r;
							for (r = 0; r < 2; r = r + 1)
								if (remaining_q[r] != 0) begin
									remaining_q[r] <= remaining_q[r] - 1'b1;
									begin : sv2v_autoblock_15
										reg signed [31:0] c;
										for (c = 0; c < 2; c = c + 1)
											begin
												acc_q[(2 * r) + c] <= product[(2 * r) + c] ^ read_data[(2 * r) + c];
												if (remaining_q[r] == 1)
													cache_q[(2 * r) + c] <= product[(2 * r) + c] ^ read_data[(2 * r) + c];
											end
									end
								end
						end
						if ((remaining_q[0] <= 1) && (remaining_q[1] <= 1))
							state <= 4'd10;
					end
					4'd10:
						;
					default: state <= 4'd0;
				endcase
			if (((state == 4'd10) || (((state == 4'd9) && (remaining_q[0] <= 1)) && (remaining_q[1] <= 1))) && (age_q >= (index_q + 8))) begin
				rank_q[pivot_q] <= rank_q[pivot_q] + 2;
				index_q <= index_q + 1'b1;
				step_done <= 1;
				state <= 4'd0;
			end
		end
	always @(posedge clk)
		if (rst_n) begin
			if (state == 4'd9)
				;
			if (state == 4'd3) begin
				if (delta_q[!choose_pivot] != 0)
					;
			end
			if (state != 4'd0)
				;
			if (init)
				;
		end
	initial _sv2v_0 = 0;
endmodule
