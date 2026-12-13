// hqc_codec_hybrid_kem.v
// 作用：将 KEM 编译码接口接入底层 codec，并配置译码查找表。
// 迭代：v5.1 源快照 b10fdf6，经 sv2v v0.0.13 转换。 原 SV 文件最近变更 2d0c3f2。

module hqc_codec_hybrid_kem (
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
	hqc_codec_aligned #(
		.HQC51(HQC51),
		.MATRIX_FILE("../rtl/data/anchor_matrix.mem"),
		.METADATA_FILE("../rtl/data/point_metadata.mem"),
		.POLYNOMIAL_FILE("../rtl/data/anchor_polynomial.mem"),
		.OUTPUT_METADATA_FILE("../rtl/data/output_metadata.mem")
	) u_impl(
		.clk(clk),
		.rst_n(rst_n),
		.start(start),
		.decode(decode),
		.in_word(in_word),
		.in_keep(in_keep),
		.in_valid(in_valid),
		.in_last(in_last),
		.in_ready(in_ready),
		.out_word(out_word),
		.out_keep(out_keep),
		.out_valid(out_valid),
		.out_last(out_last),
		.out_ready(out_ready),
		.uncorrectable(uncorrectable),
		.busy(busy),
		.done(done)
	);
endmodule
