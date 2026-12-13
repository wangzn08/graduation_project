module hqc_decode_v51_ooc (
    input wire clk, rst_n, start, in_valid, in_last, out_ready,
    input wire [127:0] in_word,
    output wire in_ready, out_valid, out_last, uncorrectable, busy, done,
    output wire [127:0] out_word,
    output wire [15:0] out_keep
);
    hqc_codec_aligned #(
        .HQC51(1),.DECODE_ONLY(1),
        .MATRIX_FILE("../reports/wb_anchor_vectors/anchor_matrix.mem"),
        .METADATA_FILE("../reports/wb_anchor_vectors/point_metadata.mem"),
        .POLYNOMIAL_FILE("../reports/wb_anchor_vectors/anchor_polynomial.mem"),
        .OUTPUT_METADATA_FILE("../reports/wb_anchor_vectors/output_metadata.mem")
    ) dut(.clk,.rst_n,.start,.decode(1'b1),.in_word,.in_keep(16'hffff),.in_valid,.in_last,
          .in_ready,.out_word,.out_keep,.out_valid,.out_last,.out_ready,.uncorrectable,.busy,.done);
endmodule
