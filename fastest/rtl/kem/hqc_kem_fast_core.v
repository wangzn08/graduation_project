// hqc_kem_fast_core.v
// 作用：将顶层参数和数据接口连接到 KEM 时序控制器。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 4b0fd14。

module hqc_kem_fast_core (
	clk,
	rst_n,
	start,
	mode,
	seed,
	seed_ek_in,
	m_in,
	salt_in,
	seed_dk_in,
	sigma_in,
	key_data,
	key_valid,
	key_ready,
	key_last,
	ct_data,
	ct_valid,
	ct_ready,
	ct_last,
	seed_ek,
	seed_dk,
	rd_vec,
	rd_addr,
	rd_data,
	rd_valid,
	k_out,
	busy,
	done
);
	parameter signed [31:0] VARIANT = 1;
	parameter signed [31:0] N = 17669;
	parameter signed [31:0] NWORDS = 277;
	parameter signed [31:0] MAX_W = 75;
	parameter signed [31:0] LOGN = 15;
	parameter signed [31:0] W = 64;
	parameter signed [31:0] OMEGA = 66;
	parameter signed [31:0] N1 = 46;
	parameter signed [31:0] K = 16;
	parameter signed [31:0] N2 = 384;
	parameter signed [31:0] MULT = 3;
	parameter signed [31:0] DELTA = 15;
	parameter signed [31:0] OMEGA_R = 75;
	parameter signed [31:0] OMEGA_E = 75;
	parameter signed [31:0] P = 2;
	input wire clk;
	input wire rst_n;
	input wire start;
	input wire [1:0] mode;
	input wire [255:0] seed;
	input wire [255:0] seed_ek_in;
	input wire [127:0] m_in;
	input wire [127:0] salt_in;
	input wire [255:0] seed_dk_in;
	input wire [127:0] sigma_in;
	input wire [63:0] key_data;
	input wire key_valid;
	output wire key_ready;
	input wire key_last;
	input wire [63:0] ct_data;
	input wire ct_valid;
	output wire ct_ready;
	input wire ct_last;
	output wire [255:0] seed_ek;
	output wire [255:0] seed_dk;
	input wire [1:0] rd_vec;
	input wire [9:0] rd_addr;
	output wire [63:0] rd_data;
	output wire rd_valid;
	output wire [255:0] k_out;
	output wire busy;
	output wire done;
	hqc_kem_seq_fast #(
		.N(N),
		.LOGN(LOGN),
		.OMEGA(OMEGA),
		.OMEGA_R(OMEGA_R),
		.OMEGA_E(OMEGA_E)
	) u_seq(
		.clk(clk),
		.rst_n(rst_n),
		.start(start),
		.mode(mode),
		.seed(seed),
		.seed_ek_in(seed_ek_in),
		.m_in(m_in),
		.salt_in(salt_in),
		.seed_dk_in(seed_dk_in),
		.sigma_in(sigma_in),
		.key_data(key_data),
		.key_valid(key_valid),
		.key_ready(key_ready),
		.key_last(key_last),
		.ct_data(ct_data),
		.ct_valid(ct_valid),
		.ct_ready(ct_ready),
		.ct_last(ct_last),
		.seed_ek(seed_ek),
		.seed_dk(seed_dk),
		.rd_vec(rd_vec),
		.rd_addr(rd_addr),
		.rd_data(rd_data),
		.rd_valid(rd_valid),
		.k_out(k_out),
		.busy(busy),
		.done(done)
	);
	wire unused_inputs = ^{VARIANT[0], NWORDS[0], MAX_W[0], W[0], N1[0], K[0], N2[0], MULT[0], DELTA[0], OMEGA_R[0], OMEGA_E[0], P[0], seed[0]};
endmodule
