// hqc_kem_top.v
// 作用：提供 KEM 操作选择、密钥和密文输入、结果读取及完成握手接口。
// 迭代：125 MHz 版源快照 4e2ab7b，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 129d1b6。

module hqc_kem_top (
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
	parameter signed [31:0] P = 8;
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
	hqc_kem_fast_core #(
		.VARIANT(VARIANT),
		.N(N),
		.NWORDS(NWORDS),
		.MAX_W(MAX_W),
		.LOGN(LOGN),
		.W(W),
		.OMEGA(OMEGA),
		.N1(N1),
		.K(K),
		.N2(N2),
		.MULT(MULT),
		.DELTA(DELTA),
		.OMEGA_R(OMEGA_R),
		.OMEGA_E(OMEGA_E),
		.P(P)
	) u_fast_core(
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
endmodule
