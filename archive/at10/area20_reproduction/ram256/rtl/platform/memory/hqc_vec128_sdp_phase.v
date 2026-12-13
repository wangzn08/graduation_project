// hqc_vec128_sdp_phase.v
// 作用：在快时钟的各访问相位调度存储体端口，返回对应读数据。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 4962a9d。

module hqc_vec128_sdp_phase (
	clk_fast,
	rst,
	phase,
	mul_re,
	mul_row,
	mul_valid,
	mul_data,
	scalar_re,
	scalar_bank,
	scalar_row,
	scalar_valid,
	scalar_data,
	aux_re,
	aux_bank,
	aux_row,
	aux_valid,
	aux_data,
	we,
	write_bank,
	write_row,
	write_data
);
	input wire clk_fast;
	input wire rst;
	output reg phase;
	input wire [7:0] mul_re;
	input wire [55:0] mul_row;
	output reg [7:0] mul_valid;
	output reg [1023:0] mul_data;
	input wire scalar_re;
	input wire [2:0] scalar_bank;
	input wire [6:0] scalar_row;
	output reg scalar_valid;
	output reg [127:0] scalar_data;
	input wire aux_re;
	input wire [2:0] aux_bank;
	input wire [6:0] aux_row;
	output reg aux_valid;
	output reg [127:0] aux_data;
	input wire we;
	input wire [2:0] write_bank;
	input wire [6:0] write_row;
	input wire [127:0] write_data;
	wire [127:0] raw [0:7];
	reg [7:0] mul_pending_q;
	reg single_pending_q;
	reg single_stage_q;
	reg single_aux_q;
	reg stage_aux_q;
	reg [2:0] single_bank_q;
	reg scalar_half_q;
	reg [127:0] scalar_lo_q;
	reg [127:0] scalar_hi_q;
	wire aux_issue = !phase && aux_re;
	wire single_issue = (phase ? scalar_re : aux_re);
	genvar _gv_b_12;
	function automatic signed [2:0] sv2v_cast_3_signed;
		input reg signed [2:0] inp;
		sv2v_cast_3_signed = inp;
	endfunction
	generate
		for (_gv_b_12 = 0; _gv_b_12 < 8; _gv_b_12 = _gv_b_12 + 1) begin : g_bank
			localparam b = _gv_b_12;
			wire bank_we = ((!rst && phase) && we) && (write_bank == sv2v_cast_3_signed(b));
			wire [6:0] bank_raddr = (phase ? scalar_row : (aux_re ? aux_row : mul_row[(7 - b) * 7+:7]));
			hqc_bram_sdpram #(
				.DEPTH(128),
				.W(128)
			) u_ram(
				.clk(clk_fast),
				.we(bank_we),
				.waddr(write_row),
				.wdata(write_data),
				.raddr(bank_raddr),
				.rdata(raw[b])
			);
			always @(posedge clk_fast)
				if (mul_pending_q[b])
					mul_data[(7 - b) * 128+:128] <= raw[b];
		end
	endgenerate
	always @(posedge clk_fast) begin
		if (single_pending_q) begin
			scalar_lo_q <= raw[{1'b0, single_bank_q[1:0]}];
			scalar_hi_q <= raw[{1'b1, single_bank_q[1:0]}];
			scalar_half_q <= single_bank_q[2];
			stage_aux_q <= single_aux_q;
		end
		if (single_stage_q) begin
			if (stage_aux_q)
				aux_data <= (scalar_half_q ? scalar_hi_q : scalar_lo_q);
			else
				scalar_data <= (scalar_half_q ? scalar_hi_q : scalar_lo_q);
		end
	end
	always @(posedge clk_fast)
		if (rst) begin
			phase <= 1'b0;
			mul_pending_q <= 1'sb0;
			mul_valid <= 1'sb0;
			single_pending_q <= 1'b0;
			single_stage_q <= 1'b0;
			scalar_valid <= 1'b0;
			aux_valid <= 1'b0;
		end
		else begin
			phase <= !phase;
			mul_pending_q <= (phase || aux_re ? {8 {1'sb0}} : mul_re);
			mul_valid <= mul_pending_q;
			single_pending_q <= single_issue;
			if (single_issue) begin
				single_bank_q <= (phase ? scalar_bank : aux_bank);
				single_aux_q <= aux_issue;
			end
			single_stage_q <= single_pending_q;
			scalar_valid <= single_stage_q && !stage_aux_q;
			aux_valid <= single_stage_q && stage_aux_q;
		end
	always @(posedge clk_fast)
		if ((!rst && !phase) && aux_re)
			;
endmodule
