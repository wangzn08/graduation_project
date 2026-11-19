module hqc_decode_only #(
    parameter MATRIX_FILE="", METADATA_FILE="", POLYNOMIAL_FILE="", OUTPUT_METADATA_FILE=""
) (
    input logic clk, rst_n, start,
    input logic [127:0] in_word,
    input logic [15:0] in_keep,
    input logic in_valid, in_last,
    output wire in_ready,
    output wire [127:0] out_word,
    output wire [15:0] out_keep,
    output wire out_valid, out_last,
    input logic out_ready,
    output wire uncorrectable, busy, done
);
    hqc_codec_aligned #(.MATRIX_FILE(MATRIX_FILE), .METADATA_FILE(METADATA_FILE),
        .POLYNOMIAL_FILE(POLYNOMIAL_FILE), .OUTPUT_METADATA_FILE(OUTPUT_METADATA_FILE), .DECODE_ONLY(1'b1))
        u_codec (.decode(1'b1), .*);
endmodule
