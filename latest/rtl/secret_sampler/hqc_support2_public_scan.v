// hqc_support2_public_scan.v
// 作用：独立固定工作量采样实验使用。扫描并输出 Support2 的支撑索引，处理随机字输入和索引写出。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 b77e05a。

module hqc_support2_public_scan (
	clk,
	rst_n,
	start,
	rand_word,
	rand_valid,
	rand_ready,
	busy,
	done,
	idx_valid,
	idx_addr,
	idx_data
);
	parameter signed [31:0] WEIGHT = 76;
	parameter [0:0] FAST_READ = 0;
	parameter [0:0] STREAM_RETIRE = 0;
	parameter [0:0] SINGLE_PREFETCH = 0;
	parameter [0:0] PREMAPPED = 0;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [31:0] rand_word;
	input wire rand_valid;
	output wire rand_ready;
	output wire busy;
	output wire done;
	output wire idx_valid;
	output wire [6:0] idx_addr;
	output wire [14:0] idx_data;
	reg [2:0] state_q;
	function automatic signed [6:0] sv2v_cast_7_signed;
		input reg signed [6:0] inp;
		sv2v_cast_7_signed = inp;
	endfunction
	localparam [6:0] LIMIT = sv2v_cast_7_signed(WEIGHT);
	reg [6:0] issued_q;
	reg [6:0] stored_q;
	reg [6:0] read_index_q;
	reg [14:0] raw_q [0:WEIGHT - 1];
	reg [14:0] head_q;
	reg [14:0] selected_q;
	reg head_duplicate_q;
	reg [WEIGHT - 1:0] duplicate_q;
	wire mapped_valid;
	wire [14:0] mapped_value;
	wire [6:0] next_index = read_index_q - 1'b1;
	wire [6:0] following_index = read_index_q - 7'd2;
	wire prefetch_enable = ((state_q == 3'd2) || ((state_q == 3'd3) && (read_index_q != 0))) || ((state_q == 3'd4) && (read_index_q > 1));
	reg [6:0] prefetch_cursor_q;
	generate
		if (SINGLE_PREFETCH) begin : g_cursor
			always @(posedge clk)
				if (!rst_n || ((state_q == 3'd0) && start))
					prefetch_cursor_q <= LIMIT - 1'b1;
				else if (prefetch_enable && (prefetch_cursor_q != 0))
					prefetch_cursor_q <= prefetch_cursor_q - 1'b1;
		end
		else begin : g_no_cursor
			wire [7:1] sv2v_tmp_E92CD;
			assign sv2v_tmp_E92CD = 0;
			always @(*) prefetch_cursor_q = sv2v_tmp_E92CD;
		end
	endgenerate
	assign rand_ready = (state_q == 3'd1) && (issued_q < LIMIT);
	assign busy = state_q != 3'd0;
	assign done = state_q == 3'd5;
	assign idx_valid = state_q == 3'd4;
	assign idx_addr = read_index_q;
	assign idx_data = selected_q;
	generate
		if (PREMAPPED) begin : g_premapped
			assign mapped_valid = rand_ready && rand_valid;
			assign mapped_value = rand_word[14:0];
		end
		else begin : g_range
			hqc_fast_range_const u_range(
				.clk(clk),
				.rst_n(rst_n),
				.in_valid(rand_ready && rand_valid),
				.random_word(rand_word),
				.index(issued_q),
				.out_valid(mapped_valid),
				.candidate(mapped_value)
			);
		end
	endgenerate
	genvar _gv_g_1;
	generate
		for (_gv_g_1 = 0; _gv_g_1 < WEIGHT; _gv_g_1 = _gv_g_1 + 1) begin : g_slot
			localparam g = _gv_g_1;
			always @(posedge clk) begin
				if (((state_q == 3'd1) && mapped_valid) && (stored_q == sv2v_cast_7_signed(g)))
					raw_q[g] <= mapped_value;
				if (!rst_n || ((state_q == 3'd0) && start))
					duplicate_q[g] <= 0;
				else if (state_q == 3'd4)
					duplicate_q[g] <= duplicate_q[g] || (raw_q[g] == selected_q);
			end
		end
	endgenerate
	function automatic [14:0] sv2v_cast_15;
		input reg [14:0] inp;
		sv2v_cast_15 = inp;
	endfunction
	generate
		if (SINGLE_PREFETCH) begin : g_single_port
			always @(posedge clk) begin
				if (prefetch_enable)
					head_q <= raw_q[prefetch_cursor_q];
				if (state_q == 3'd3)
					selected_q <= head_q;
				if ((state_q == 3'd4) && (read_index_q != 0))
					selected_q <= (duplicate_q[next_index] || (head_q == selected_q) ? sv2v_cast_15(next_index) : head_q);
			end
			always @(posedge clk)
				if (rst_n && prefetch_enable)
					;
		end
		else begin : g_multiple_reads
			always @(posedge clk) begin
				if (state_q == 3'd2) begin
					if (FAST_READ)
						selected_q <= (duplicate_q[read_index_q] ? sv2v_cast_15(read_index_q) : raw_q[read_index_q]);
					else begin
						head_q <= raw_q[read_index_q];
						head_duplicate_q <= duplicate_q[read_index_q];
					end
				end
				if (state_q == 3'd3) begin
					selected_q <= (head_duplicate_q ? sv2v_cast_15(read_index_q) : head_q);
					if (STREAM_RETIRE && (read_index_q != 0))
						head_q <= raw_q[next_index];
				end
				if ((STREAM_RETIRE && (state_q == 3'd4)) && (read_index_q != 0)) begin
					selected_q <= (duplicate_q[next_index] || (head_q == selected_q) ? sv2v_cast_15(next_index) : head_q);
					if (read_index_q > 1)
						head_q <= raw_q[following_index];
				end
			end
		end
	endgenerate
	always @(posedge clk)
		if (!rst_n) begin
			state_q <= 3'd0;
			issued_q <= 0;
			stored_q <= 0;
			read_index_q <= 0;
		end
		else
			case (state_q)
				3'd0:
					if (start) begin
						issued_q <= 0;
						stored_q <= 0;
						read_index_q <= LIMIT - 1'b1;
						state_q <= 3'd1;
					end
				3'd1: begin
					if (rand_ready && rand_valid)
						issued_q <= issued_q + 1'b1;
					if (mapped_valid) begin
						stored_q <= stored_q + 1'b1;
						if (stored_q == (LIMIT - 1'b1))
							state_q <= 3'd2;
					end
				end
				3'd2: state_q <= (FAST_READ ? 3'd4 : 3'd3);
				3'd3: state_q <= 3'd4;
				3'd4:
					if (read_index_q == 0)
						state_q <= 3'd5;
					else begin
						read_index_q <= next_index;
						state_q <= (STREAM_RETIRE ? 3'd4 : 3'd2);
					end
				3'd5: state_q <= 3'd0;
				default: state_q <= 3'd0;
			endcase
	always @(posedge clk)
		if (rst_n && idx_valid)
			;
endmodule
