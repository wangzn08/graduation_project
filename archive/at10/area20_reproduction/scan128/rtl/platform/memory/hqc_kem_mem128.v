// hqc_kem_mem128.v
// 作用：在时序控制、乘法、结果读取等访问方之间组织向量存储。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 6241391。

// 迭代：向量存储和计算共用主时钟。
module hqc_kem_mem128 (
	clk,
	rst,
	owner,
	seq_slot,
	seq_addr,
	seq_we,
	seq_re,
	seq_wdata,
	seq_rdata,
	seq_rvalid,
	result_slot,
	result_addr,
	result_re,
	result_rdata,
	result_rvalid,
	compare_slot,
	compare_addr,
	compare_re,
	compare_rdata,
	compare_rvalid,
	mul_slot,
	mul_prepare,
	mul_ready,
	mul_bank_re,
	mul_bank_row,
	mul_bank_rdata,
	mul_bank_rvalid,
	owner_conflict,
	slot_loaded,
	key_stream_valid,
	key_stream_ready,
	ct_stream_valid,
	ct_stream_ready
);
	reg _sv2v_0;
	parameter [0:0] IMMUTABLE_V_DUAL_READ = 0;
	input wire clk;
	input wire rst;
	input wire [2:0] owner;
	input wire [2:0] seq_slot;
	input wire [7:0] seq_addr;
	input wire seq_we;
	input wire seq_re;
	input wire [127:0] seq_wdata;
	output reg [127:0] seq_rdata;
	output reg seq_rvalid;
	input wire [2:0] result_slot;
	input wire [7:0] result_addr;
	input wire result_re;
	output reg [127:0] result_rdata;
	output reg result_rvalid;
	input wire [2:0] compare_slot;
	input wire [7:0] compare_addr;
	input wire compare_re;
	output reg [127:0] compare_rdata;
	output reg compare_rvalid;
	input wire [2:0] mul_slot;
	input wire mul_prepare;
	output reg mul_ready;
	input wire [7:0] mul_bank_re;
	input wire [47:0] mul_bank_row;
	output wire [1023:0] mul_bank_rdata;
	output wire [7:0] mul_bank_rvalid;
	output wire owner_conflict;
	output reg [6:0] slot_loaded;
	input wire key_stream_valid;
	output wire key_stream_ready;
	input wire ct_stream_valid;
	output wire ct_stream_ready;
	localparam signed [31:0] hqc_kem_pkg_VEC128_WORDS = 139;
	localparam signed [31:0] WORDS = hqc_kem_pkg_VEC128_WORDS;
	wire seq_request;
	wire result_request;
	wire compare_request;
	wire mul_request;
	wire seq_allowed;
	wire result_allowed;
	wire compare_allowed;
	wire mul_allowed;
	wire seq_accept;
	wire result_accept;
	wire compare_accept;
	reg seq_cmd_we_q;
	reg seq_cmd_re_q;
	reg [2:0] seq_cmd_slot_q;
	reg [7:0] seq_cmd_addr_q;
	reg [127:0] seq_cmd_wdata_q;
	reg compare_cmd_re_q;
	reg [2:0] compare_cmd_slot_q;
	reg [7:0] compare_cmd_addr_q;
	wire aux_re;
	wire [2:0] aux_slot;
	wire [7:0] aux_addr;
	wire [127:0] store_scalar_rdata;
	wire store_scalar_rvalid;
	wire [127:0] store_aux_rdata;
	wire store_aux_rvalid;
	reg aux_result_q;
	reg [2:0] mul_slot_q;
	wire [7:0] store_mul_re;
	assign seq_allowed = ((((owner == 3'd1) || (owner == 3'd2)) || (owner == 3'd4)) || (owner == 3'd7)) || ((owner == 3'd6) && !seq_we);
	assign result_allowed = owner == 3'd5;
	assign compare_allowed = (owner == 3'd2) || (owner == 3'd4);
	assign mul_allowed = ((owner == 3'd3) || (owner == 3'd6)) || (owner == 3'd7);
	assign seq_request = seq_we || seq_re;
	assign result_request = result_re;
	assign compare_request = compare_re;
	assign mul_request = |mul_bank_re;
	assign seq_accept = seq_allowed && seq_re;
	assign result_accept = result_allowed && result_re;
	wire immutable_v_read = (((IMMUTABLE_V_DUAL_READ && (owner == 3'd4)) && !seq_we) && (seq_slot == 3'd3)) && (compare_slot == 3'd3);
	wire compare_collision = (seq_slot == compare_slot) && ((seq_re && !immutable_v_read) || ((IMMUTABLE_V_DUAL_READ && (owner == 3'd4)) && seq_we));
	assign compare_accept = (compare_allowed && compare_re) && !compare_collision;
	assign aux_re = result_accept || compare_cmd_re_q;
	assign aux_slot = (result_accept ? result_slot : compare_cmd_slot_q);
	assign aux_addr = (result_accept ? result_addr : compare_cmd_addr_q);
	assign store_mul_re = (mul_allowed && mul_ready ? mul_bank_re : {8 {1'sb0}});
	assign owner_conflict = ((((seq_request && !seq_allowed) || (result_request && !result_allowed)) || (compare_request && (!compare_allowed || compare_collision))) || (mul_request && !mul_allowed)) || (mul_prepare && ((!seq_allowed || (owner == 3'd6)) || (owner == 3'd7)));
	assign ct_stream_ready = owner == 3'd1;
	assign key_stream_ready = (owner == 3'd1) && !ct_stream_valid;
	function automatic [6:0] physical_row;
		input reg [2:0] slot;
		input reg [5:0] row;
		physical_row = (row[4] ? {3'd7, slot, row[0]} : {slot, row[3:0]});
	endfunction
	wire [55:0] mul_phys_row;
	wire mask_last = (seq_addr == 8'd138) && (seq_slot != 3'd2);
	genvar _gv_b_2;
	generate
		for (_gv_b_2 = 0; _gv_b_2 < 8; _gv_b_2 = _gv_b_2 + 1) begin : genblk1
			localparam b = _gv_b_2;
			assign mul_phys_row[(7 - b) * 7+:7] = physical_row(mul_slot_q, mul_bank_row[(7 - b) * 6+:6]);
		end
	endgenerate
	wire [6:0] scalar_phys_row = physical_row(seq_slot, {1'b0, seq_addr[7:3]});
	wire [6:0] compare_phys_row = physical_row(compare_slot, {1'b0, compare_addr[7:3]});
	hqc_vec128_single_clock u_vectors(
		.clk(clk),
		.rst(rst),
		.scalar_bank(seq_addr[2:0]),
		.scalar_row(scalar_phys_row),
		.scalar_we(seq_allowed && seq_we),
		.scalar_re(seq_accept),
		.scalar_wdata(seq_wdata),
		.scalar_tail(mask_last),
		.scalar_data(store_scalar_rdata),
		.scalar_valid(store_scalar_rvalid),
		.aux_bank(compare_addr[2:0]),
		.aux_row(compare_phys_row),
		.aux_re(compare_accept),
		.aux_data(store_aux_rdata),
		.aux_valid(store_aux_rvalid),
		.mul_re(store_mul_re),
		.mul_row(mul_phys_row),
		.mul_data(mul_bank_rdata),
		.mul_valid(mul_bank_rvalid)
	);
	always @(posedge clk)
		if (rst) begin
			slot_loaded <= 1'sb0;
			seq_cmd_we_q <= 1'b0;
			seq_cmd_re_q <= 1'b0;
			seq_cmd_slot_q <= 3'd0;
			seq_cmd_addr_q <= 1'sb0;
			seq_cmd_wdata_q <= 1'sb0;
			compare_cmd_re_q <= 1'b0;
			compare_cmd_slot_q <= 3'd0;
			compare_cmd_addr_q <= 1'sb0;
			aux_result_q <= 1'b0;
			mul_slot_q <= 3'd0;
			mul_ready <= 1'b0;
		end
		else begin
			seq_cmd_we_q <= seq_allowed && seq_we;
			seq_cmd_re_q <= seq_accept;
			compare_cmd_re_q <= compare_accept;
			aux_result_q <= result_accept;
			if (seq_allowed && (seq_we || seq_re)) begin
				seq_cmd_slot_q <= seq_slot;
				seq_cmd_addr_q <= seq_addr;
				seq_cmd_wdata_q <= seq_wdata;
			end
			if (compare_accept) begin
				compare_cmd_slot_q <= compare_slot;
				compare_cmd_addr_q <= compare_addr;
			end
			if (seq_cmd_we_q && (seq_cmd_addr_q < WORDS))
				slot_loaded[seq_cmd_slot_q] <= 1'b1;
			if (((seq_allowed && mul_prepare) && (owner != 3'd6)) && (owner != 3'd7)) begin
				mul_slot_q <= mul_slot;
				mul_ready <= slot_loaded[mul_slot];
			end
		end
	always @(*) begin
		if (_sv2v_0)
			;
		seq_rdata = store_scalar_rdata;
		seq_rvalid = store_scalar_rvalid;
		result_rdata = store_aux_rdata;
		result_rvalid = store_aux_rvalid && aux_result_q;
		compare_rdata = store_aux_rdata;
		compare_rvalid = store_aux_rvalid && !aux_result_q;
	end
	always @(posedge clk)
		if (!rst) begin
			begin : sv2v_autoblock_1
				reg signed [31:0] b;
				for (b = 0; b < 8; b = b + 1) begin end
			end
			if (owner == 3'd7)
				;
			if (mul_allowed && mul_request)
				;
		end
	initial _sv2v_0 = 0;
endmodule
