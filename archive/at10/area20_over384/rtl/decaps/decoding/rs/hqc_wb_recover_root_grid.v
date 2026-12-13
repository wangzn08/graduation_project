// 迭代：AT10 根搜索先寄存两路域乘合成值，下一拍判零、计数并登记奇异标志。
// hqc_wb_recover_root_grid.v
// 作用：在求值点网格上检查定位多项式的根，恢复系统消息并给出译码状态。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 cd0264e。

module hqc_wb_recover_root_grid (
	clk,
	rst_n,
	start,
	anchor_values,
	received_symbols,
	ready,
	coefficient_read,
	coefficient_address,
	coefficient_valid,
	coefficient_data,
	mul_a,
	mul_b,
	mul_product,
	inverse_a,
	inverse_value,
	out_valid,
	out_ready,
	message,
	uncorrectable
);
	reg _sv2v_0;
	parameter PAIR_FILE = "";
	parameter QUAD_FILE = "";
	parameter [0:0] LIVE_INPUTS = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [127:0] anchor_values;
	input wire [127:0] received_symbols;
	output wire ready;
	output wire coefficient_read;
	output wire [3:0] coefficient_address;
	input wire coefficient_valid;
	input wire [15:0] coefficient_data;
	output reg [31:0] mul_a;
	output reg [31:0] mul_b;
	input wire [31:0] mul_product;
	output wire [7:0] inverse_a;
	input wire [7:0] inverse_value;
	output wire out_valid;
	input wire out_ready;
	output wire [127:0] message;
	output wire uncorrectable;
	reg [2:0] state_q;
	reg [4:0] request_q;
	reg [4:0] response_q;
	reg [4:0] pair_q;
	reg [2:0] step_q;
	reg [1:0] row_q;
	reg [7:0] e [0:15];
	reg [7:0] odd_u [0:6];
	reg [7:0] accum [0:3];
	reg [7:0] u [0:3][0:3];
	reg [7:0] active_u [0:3];
	reg [7:0] active_inverse [0:3];
	reg [7:0] active_h [0:3];
	reg [7:0] inverse_cache [0:15];
	reg [7:0] pending_odd [0:1];
	reg [3:0] inverse_index_q;
	reg [3:0] e_degree_q;
	reg [3:0] u_degree_q;
	reg [1:0] inverse_left_q;
	reg e_nonzero_q;
	reg u_nonzero_q;
	reg singular_q;
	reg [5:0] roots_q;
	reg [15:0] root_mask_q;
	wire [127:0] h_data;
	wire [127:0] received_data;
	reg [127:0] result_q;
	reg [31:0] pairs [0:22];
	reg [31:0] pair_data_q;
	reg [95:0] quads [0:3];
	reg [95:0] quad_data_q;
	initial begin
		$readmemh(PAIR_FILE, pairs);
		$readmemh(QUAD_FILE, quads);
	end
	assign ready = state_q == 3'd0;
	assign coefficient_read = (state_q == 3'd1) && (request_q < 16);
	assign coefficient_address = request_q[3:0];
	assign inverse_a = pending_odd[inverse_index_q[0]];
	assign out_valid = state_q == 3'd6;
	assign uncorrectable = ((!e_nonzero_q || (u_nonzero_q && (u_degree_q >= e_degree_q))) || (roots_q != {2'b00, e_degree_q})) || singular_q;
	assign message = (uncorrectable ? 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000 : result_q);
	generate
		if (LIVE_INPUTS) begin : g_live
			assign h_data = anchor_values;
			assign received_data = received_symbols;
		end
		else begin : g_capture
			reg [127:0] h_q;
			reg [127:0] received_q;
			always @(posedge clk)
				if ((rst_n && (state_q == 3'd0)) && start) begin
					h_q <= anchor_values;
					received_q <= received_symbols;
				end
			assign h_data = h_q;
			assign received_data = received_q;
		end
		if (LIVE_INPUTS) begin : g_check_live
			reg [255:0] snapshot_q;
			always @(posedge clk)
				if (rst_n) begin
					if ((state_q == 3'd0) && start)
						snapshot_q <= {anchor_values, received_symbols};
					if (state_q != 3'd0)
						;
				end
		end
	endgenerate
	wire [1:0] merge_row = pair_q[2:1];
	wire [1:0] merge_bank = {pair_q[0], 1'b0};
	wire [2:0] merge_coefficient = 3'd5 - pair_q[4:3];
	wire [7:0] root0 = accum[0] ^ mul_product[7:0];
	wire [7:0] root1 = accum[2] ^ mul_product[15:8];
	wire last_drain = step_q == (row_q == 3 ? 3'd3 : 3'd2);
	wire [1:0] next_row = row_q + 1'b1;
	always @(*) begin
		if (_sv2v_0)
			;
		mul_a = 1'sb0;
		mul_b = 1'sb0;
		begin : sv2v_autoblock_1
			reg signed [31:0] lane;
			for (lane = 0; lane < 4; lane = lane + 1)
				case (state_q)
					3'd2: begin
						mul_a[8 * lane+:8] = (step_q == 0 ? e[14 + (lane % 2)] : accum[lane]);
						mul_b[8 * lane+:8] = pair_data_q[(16 * (lane / 2)) + 8+:8];
					end
					3'd3:
						if (lane < 2) begin
							mul_a[8 * lane+:8] = accum[(2 * lane) + 1];
							mul_b[8 * lane+:8] = pair_data_q[16 * lane+:8];
						end
						else begin
							mul_a[8 * lane+:8] = (pair_q < 8 ? odd_u[6] : u[((merge_bank + lane) - 2) & 3][merge_row]);
							mul_b[8 * lane+:8] = quad_data_q[(24 * (((merge_bank + lane) - 2) & 3)) + 16+:8];
						end
					3'd4: begin
						mul_a[8 * lane+:8] = active_u[lane];
						mul_b[8 * lane+:8] = quad_data_q[(24 * lane) + 16+:8];
					end
					3'd5:
						case (step_q)
							0: begin
								mul_a[8 * lane+:8] = active_u[lane];
								mul_b[8 * lane+:8] = active_inverse[lane];
							end
							1: begin
								mul_a[8 * lane+:8] = active_u[lane];
								mul_b[8 * lane+:8] = quad_data_q[(24 * lane) + 8+:8];
							end
							default: begin
								mul_a[8 * lane+:8] = active_h[lane];
								mul_b[8 * lane+:8] = quad_data_q[24 * lane+:8];
							end
						endcase
					default:
						;
				endcase
		end
	end
	always @(posedge clk) begin
		if (((state_q == 3'd1) && coefficient_valid) && (response_q == 15))
			pair_data_q <= pairs[0];
		else if ((state_q == 3'd3) && (pair_q < 22))
			pair_data_q <= pairs[pair_q + 1'b1];
		if ((state_q == 3'd2) && (step_q == 6))
			quad_data_q <= quads[merge_row];
		else if ((state_q == 3'd3) && (pair_q == 22))
			quad_data_q <= quads[0];
		else if (((state_q == 3'd4) && last_drain) || ((state_q == 3'd5) && (step_q == 2)))
			quad_data_q <= quads[row_q + 1'b1];
	end
	function automatic [5:0] sv2v_cast_6;
		input reg [5:0] inp;
		sv2v_cast_6 = inp;
	endfunction
	function automatic signed [31:0] sv2v_cast_32_signed;
		input reg signed [31:0] inp;
		sv2v_cast_32_signed = inp;
	endfunction
	reg root_pending;
    reg [7:0] root_even_q, root_odd_q;
    reg [4:0] root_pair_q;
    reg [1:0] derivative_zero_q;
    wire [1:0] root_zero = {root_odd_q == 0, root_even_q == 0};
    always @(posedge clk) begin
        root_pending <= rst_n && state_q == 3'd3;
        if (state_q == 3'd3) begin
            root_even_q <= root0;
            root_odd_q <= root1;
            root_pair_q <= pair_q;
            derivative_zero_q <= {accum[3] == 0, accum[1] == 0};
        end
    end
    always @(posedge clk)
		if (!rst_n) begin
			state_q <= 3'd0;
			inverse_left_q <= 0;
		end
		else begin
			if (root_pending) begin
                roots_q <= roots_q + sv2v_cast_6(root_zero[0]) + sv2v_cast_6(root_zero[1]);
                if (root_pair_q >= 15) begin
                    root_mask_q[2*(root_pair_q-15)+:2] <= root_zero;
                    singular_q <= singular_q || (|(root_zero & derivative_zero_q));
                end
            end
            if (inverse_left_q != 0) begin
				inverse_cache[inverse_index_q] <= inverse_value;
				inverse_index_q <= inverse_index_q + 1'b1;
				inverse_left_q <= inverse_left_q - 1'b1;
			end
			case (state_q)
				3'd0:
					if (start) begin
						request_q <= 0;
						response_q <= 0;
						pair_q <= 0;
						step_q <= 0;
						row_q <= 0;
						roots_q <= 0;
						inverse_index_q <= 0;
						singular_q <= 0;
						e_nonzero_q <= 0;
						u_nonzero_q <= 0;
						e_degree_q <= 0;
						u_degree_q <= 0;
						state_q <= 3'd1;
					end
				3'd1: begin
					if (coefficient_read)
						request_q <= request_q + 1'b1;
					if (coefficient_valid) begin
						e[response_q[3:0]] <= coefficient_data[15:8];
						if (response_q[0] && (response_q < 14))
							odd_u[response_q[3:1]] <= coefficient_data[7:0];
						if (|coefficient_data[15:8]) begin
							e_nonzero_q <= 1;
							e_degree_q <= response_q[3:0];
						end
						if (|coefficient_data[7:0]) begin
							u_nonzero_q <= 1;
							u_degree_q <= response_q[3:0];
						end
						response_q <= response_q + 1'b1;
						if (response_q == 15)
							state_q <= 3'd2;
					end
				end
				3'd2: begin
					begin : sv2v_autoblock_2
						reg signed [31:0] lane;
						for (lane = 0; lane < 4; lane = lane + 1)
							accum[lane] <= mul_product[8 * lane+:8] ^ e[(12 - (2 * sv2v_cast_32_signed(step_q))) + (lane % 2)];
					end
					if (step_q == 6)
						state_q <= 3'd3;
					else
						step_q <= step_q + 1'b1;
				end
				3'd3: begin
					
					begin : sv2v_autoblock_3
						reg signed [31:0] lane;
						for (lane = 0; lane < 4; lane = lane + 1)
							if ((lane / 2) == sv2v_cast_32_signed(pair_q[0]))
								u[lane][merge_row] <= mul_product[16 + (8 * (lane % 2))+:8] ^ odd_u[merge_coefficient];
					end
					if (pair_q >= 15) begin
						
						
						pending_odd[0] <= accum[1];
						pending_odd[1] <= accum[3];
						inverse_left_q <= 2;
					end
					step_q <= 0;
					pair_q <= pair_q + 1'b1;
					state_q <= (pair_q == 22 ? 3'd4 : 3'd2);
					if (pair_q == 22) begin : sv2v_autoblock_4
						reg signed [31:0] lane;
						for (lane = 0; lane < 4; lane = lane + 1)
							active_u[lane] <= u[lane][0];
					end
				end
				3'd4: begin
					begin : sv2v_autoblock_5
						reg signed [31:0] lane;
						for (lane = 0; lane < 4; lane = lane + 1)
							begin : sv2v_autoblock_6
								reg [7:0] advanced;
								advanced = active_u[lane];
								if ((step_q < 3) || (lane >= 2))
									advanced = mul_product[8 * lane+:8] ^ odd_u[((row_q == 3) && (lane >= 2) ? 3 : 2) - sv2v_cast_32_signed(step_q)];
								if (last_drain) begin
									u[lane][row_q] <= advanced;
									active_u[lane] <= u[lane][next_row];
								end
								else
									active_u[lane] <= advanced;
								if (last_drain && (row_q == 3))
									active_inverse[lane] <= inverse_cache[lane];
							end
					end
					if (last_drain) begin
						step_q <= 0;
						row_q <= row_q + 1'b1;
						if (row_q == 3)
							state_q <= 3'd5;
					end
					else
						step_q <= step_q + 1'b1;
				end
				3'd5: begin
					begin : sv2v_autoblock_7
						reg signed [31:0] lane;
						for (lane = 0; lane < 4; lane = lane + 1)
							begin
								if (step_q < 2)
									active_u[lane] <= mul_product[8 * lane+:8];
								if (step_q == 1)
									active_h[lane] <= h_data[(32 * row_q) + (8 * lane)+:8];
								if (step_q == 2) begin
									result_q[(32 * row_q) + (8 * lane)+:8] <= (root_mask_q[(4 * row_q) + lane] ? mul_product[8 * lane+:8] ^ active_u[lane] : received_data[(32 * row_q) + (8 * lane)+:8]);
									active_u[lane] <= u[lane][next_row];
									active_inverse[lane] <= inverse_cache[(4 * next_row) + lane];
								end
							end
					end
					if (step_q == 2) begin
						row_q <= row_q + 1'b1;
						if (row_q == 3)
							state_q <= 3'd6;
					end
					step_q <= (step_q == 2 ? 0 : step_q + 1'b1);
				end
				3'd6:
					if (out_ready)
						state_q <= 3'd0;
				default: state_q <= 3'd0;
			endcase
		end
	initial _sv2v_0 = 0;
endmodule
