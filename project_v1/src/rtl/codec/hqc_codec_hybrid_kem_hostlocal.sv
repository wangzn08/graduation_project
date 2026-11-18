// KEM adapter for the independently verified bounded codec. Run tools in sim/.
module hqc_codec_hybrid_kem (
    input logic clk,rst_n,start,decode,
    input logic [127:0] in_word,
    input logic [15:0] in_keep,
    input logic in_valid,in_last,
    output wire in_ready,
    output wire [127:0] out_word,
    output wire [127:0] encoder_word_out,
    output wire [15:0] out_keep,
    output wire out_valid,out_last,
    input logic out_ready,
    output wire uncorrectable,busy,done
);
    hqc_codec_aligned #(
        .MATRIX_FILE("../reports/wb_anchor_vectors/anchor_matrix.mem"),
        .METADATA_FILE("../reports/wb_anchor_vectors/point_metadata.mem"),
        .POLYNOMIAL_FILE("../reports/wb_anchor_vectors/anchor_polynomial.mem"),
        .OUTPUT_METADATA_FILE("../reports/wb_anchor_vectors/output_metadata.mem")
    ) u_impl (.*);
endmodule
