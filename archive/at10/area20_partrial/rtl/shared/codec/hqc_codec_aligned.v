// hqc_codec_aligned.v
// 作用：调度串接的 RS/RM 编码和 RM/RS 译码，协调数据流和译码状态。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 1000e64。

module hqc_codec_aligned (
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
	parameter MATRIX_FILE = "";
	parameter METADATA_FILE = "";
	parameter POLYNOMIAL_FILE = "";
	parameter OUTPUT_METADATA_FILE = "";
	parameter GAO_MATRIX_FILE = "";
	parameter GAO_MODULUS_FILE = "";
	parameter [0:0] PIPELINED_DIVISION = 1;
	parameter [0:0] DECODE_ONLY = 0;
	parameter [0:0] HQC51 = 0;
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
	reg [1:0] state;
	reg decode_selected_q;
	wire decode_q = DECODE_ONLY || decode_selected_q;
	reg [1:0] word_count_q;
	reg [5:0] launched_q;
	reg [5:0] retired_q;
	reg [127:0] staging_q [0:1];
	(* ram_style = "distributed" *) reg [7:0] symbol_fifo [0:7];
	reg [2:0] read_q;
	reg [2:0] write_q;
	reg [3:0] occupancy_q;
	wire encode_ready;
	wire encode_valid;
	wire encode_last;
	wire encode_busy;
	wire encode_done;
	wire [127:0] encode_word;
	wire [15:0] encode_keep;
	wire rm_ready;
	wire rm_done;
	wire [7:0] rm_symbol;
	wire rs_ready;
	wire rs_valid;
	wire rs_bad;
	wire rs_done;
	wire rs_busy;
	wire [127:0] rs_message;
	wire [127:0] native_message;
	wire [383:0] rm_frame;
	wire [127:0] incoming_rm;
	genvar _gv_b_10;
	generate
		for (_gv_b_10 = 0; _gv_b_10 < 128; _gv_b_10 = _gv_b_10 + 1) begin : g_rm_coordinate
			localparam b = _gv_b_10;
			assign incoming_rm[b] = in_word[(HQC51 ? b ^ 7 : b)];
		end
	endgenerate
	assign rm_frame[256+:128] = staging_q[0];
	assign rm_frame[128+:128] = staging_q[1];
	assign rm_frame[0+:128] = incoming_rm;
	function automatic [7:0] change_basis;
		input reg [7:0] v;
		change_basis = {v[7], ^(v & 8'hc0), ^(v & 8'ha0), ^(v & 8'hf0), ^(v & 8'h88), ^(v & 8'hcc), ^(v & 8'haa), ^v};
	endfunction
	wire [7:0] symbol_to_rs = (occupancy_q != 0 ? symbol_fifo[read_q] : rm_symbol);
	genvar _gv_b_11;
	generate
		for (_gv_b_11 = 0; _gv_b_11 < 16; _gv_b_11 = _gv_b_11 + 1) begin : g_rs_output_basis
			localparam b = _gv_b_11;
			assign native_message[8 * b+:8] = (HQC51 ? change_basis(rs_message[8 * b+:8]) : rs_message[8 * b+:8]);
		end
	endgenerate
	wire launch = ((((state == 2'd1) && (((word_count_q == 2) && in_valid) && in_ready)) && (launched_q < 46)) && rm_ready) && ((launched_q - retired_q) < 8);
	wire pop = ((state == 2'd1) && (occupancy_q != 0)) && rs_ready;
	wire direct = (((state == 2'd1) && (occupancy_q == 0)) && rm_done) && rs_ready;
	wire enqueue = rm_done && !direct;
	wire retire = pop || direct;
	assign in_ready = (decode_q ? ((state == 2'd1) && (launched_q < 46)) && ((word_count_q < 2) || (((word_count_q == 2) && rm_ready) && ((launched_q - retired_q) < 8))) : encode_ready);
	assign out_word = (decode_q ? native_message : encode_word);
	assign out_keep = (decode_q ? 16'hffff : encode_keep);
	assign out_valid = (decode_q ? (state == 2'd2) && rs_valid : encode_valid);
	assign out_last = (decode_q ? out_valid : encode_last);
	assign busy = (decode_q ? state != 2'd0 : encode_busy);
	assign done = (decode_q ? state == 2'd3 : encode_done);
	assign uncorrectable = (decode_q && out_valid) && rs_bad;
	generate
		if (!DECODE_ONLY) begin : g_encode
			hqc_codec_encode_only #(.HQC51(HQC51)) u_encoder(
				.clk(clk),
				.rst_n(rst_n),
				.start(start && !decode),
				.in_word(in_word),
				.in_keep(in_keep),
				.in_valid(in_valid && !decode_q),
				.in_last(in_last),
				.in_ready(encode_ready),
				.out_word(encode_word),
				.out_keep(encode_keep),
				.out_valid(encode_valid),
				.out_last(encode_last),
				.out_ready(out_ready && !decode_q),
				.busy(encode_busy),
				.done(encode_done)
			);
		end
		else begin : g_decode_only
			assign {encode_ready, encode_valid, encode_last, encode_busy, encode_done} = 0;
			assign encode_word = 0;
			assign encode_keep = 0;
		end
	endgenerate
	localparam [0:0] USE_SHARED_PREFIX = 0;
	wire [31:0] shared_prefix_address;
	wire [63:0] shared_prefix_coefficient;
	wire shared_prefix_enable;
	wire shared_prefix_real;
	hqc_rm_stream8_table #(.SHARE_PREFIX_ROM(USE_SHARED_PREFIX)) u_rm(
		.shared_prefix_address(shared_prefix_address),
		.shared_prefix_enable(shared_prefix_enable),
		.shared_prefix_real(shared_prefix_real),
		.shared_prefix_coefficient(shared_prefix_coefficient),
		.clk(clk),
		.rst_n(rst_n),
		.init(((state == 2'd0) && start) && decode),
		.start(launch),
		.rm_word_in(rm_frame),
		.ready(rm_ready),
		.symbol_out(rm_symbol),
		.done(rm_done)
	);
	hqc_rs_aligned #(
		.MATRIX_FILE(MATRIX_FILE),
		.METADATA_FILE(METADATA_FILE),
		.POLYNOMIAL_FILE(POLYNOMIAL_FILE),
		.OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE),
		.SHARE_PREFIX_ROM(USE_SHARED_PREFIX),
		.PIPELINED_DIVISION(PIPELINED_DIVISION)
	) u_rs(
		.shared_prefix_address(shared_prefix_address),
		.shared_prefix_enable(shared_prefix_enable),
		.shared_prefix_real(shared_prefix_real),
		.shared_prefix_coefficient(shared_prefix_coefficient),
		.clk(clk),
		.rst_n(rst_n),
		.start(((state == 2'd0) && start) && decode),
		.in_symbol((HQC51 ? change_basis(symbol_to_rs) : symbol_to_rs)),
		.in_valid((state == 2'd1) && ((occupancy_q != 0) || rm_done)),
		.in_ready(rs_ready),
		.busy(rs_busy),
		.message(rs_message),
		.out_valid(rs_valid),
		.out_ready(out_ready && (state == 2'd2)),
		.uncorrectable(rs_bad),
		.done(rs_done)
	);
	always @(posedge clk) begin
		if ((((state == 2'd1) && in_valid) && in_ready) && (word_count_q < 2))
			staging_q[word_count_q] <= incoming_rm;
		if (enqueue && (state == 2'd1))
			symbol_fifo[write_q] <= rm_symbol;
	end
	always @(posedge clk or negedge rst_n)
		if (!rst_n) begin
			state <= 2'd0;
			decode_selected_q <= 0;
			word_count_q <= 0;
			launched_q <= 0;
			retired_q <= 0;
			read_q <= 0;
			write_q <= 0;
			occupancy_q <= 0;
		end
		else begin
			if (state == 2'd1) begin
				if (in_valid && in_ready)
					word_count_q <= word_count_q + 1'b1;
				if (launch) begin
					word_count_q <= 0;
					launched_q <= launched_q + 1'b1;
				end
				if (enqueue)
					write_q <= write_q + 1'b1;
				if (pop)
					read_q <= read_q + 1'b1;
				if (retire)
					retired_q <= retired_q + 1'b1;
				case ({enqueue, pop})
					2'b10: occupancy_q <= occupancy_q + 1'b1;
					2'b01: occupancy_q <= occupancy_q - 1'b1;
					default:
						;
				endcase
				if (retire && (retired_q == 45))
					state <= 2'd2;
			end
			case (state)
				2'd0:
					if (start) begin
						decode_selected_q <= decode;
						word_count_q <= 0;
						launched_q <= 0;
						retired_q <= 0;
						read_q <= 0;
						write_q <= 0;
						occupancy_q <= 0;
						if (decode)
							state <= 2'd1;
					end
				2'd2:
					if (rs_valid && out_ready)
						state <= 2'd3;
				2'd3: state <= 2'd0;
				default:
					;
			endcase
		end
	always @(posedge clk)
		if (rst_n && (state == 2'd1)) begin
			if (rm_done)
				;
		end
endmodule
