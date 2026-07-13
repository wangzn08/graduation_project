// -----------------------------------------------------------------------------
// rs_codec : Reed-Solomon over GF(256).  *** STAGE-4 STUB ***
// Real: encode (systematic) + decode (syndrome / Berlekamp-Massey / Chien /
// Forney) over n1 symbols. Decaps-only on the decode side. Stub = passthrough.
// -----------------------------------------------------------------------------
module rs_codec #(
    parameter int N1 = 46,
    parameter int K  = 16
) (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  logic         enc_n_dec,        // 1 = encode, 0 = decode
    input  logic [8*N1-1:0] data_in,
    output logic [8*N1-1:0] data_out,
    output logic         done
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin data_out <= '0; done <= 1'b0; end
        else begin
            done <= 1'b0;
            if (start) begin data_out <= data_in; done <= 1'b1; end // TODO(stage 4)
        end
    end
endmodule
