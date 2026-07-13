// -----------------------------------------------------------------------------
// rm_codec : duplicated Reed-Muller RM(1,7).  *** STAGE-5 STUB ***
// Real: encode (generator) + decode via Fast Hadamard Transform over n2 bits
// per block. Decaps-only on the decode side. Stub = passthrough.
// -----------------------------------------------------------------------------
module rm_codec #(
    parameter int N1  = 46,
    parameter int N2  = 384
) (
    input  logic              clk,
    input  logic              rst_n,
    input  logic              start,
    input  logic              enc_n_dec,    // 1 = encode, 0 = decode
    input  logic [N1*N2-1:0]  data_in,
    output logic [N1*N2-1:0]  data_out,
    output logic              done
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin data_out <= '0; done <= 1'b0; end
        else begin
            done <= 1'b0;
            if (start) begin data_out <= data_in; done <= 1'b1; end // TODO(stage 5)
        end
    end
endmodule
