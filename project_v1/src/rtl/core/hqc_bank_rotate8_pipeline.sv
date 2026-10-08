// Bounded cyclic bank shuffle: three local 2:1 stages, not an 8x8 crossbar.
// out[lane] = in[(lane + rotation) mod 8], latency three rising edges, II=1.
module hqc_bank_rotate8_pipeline (
    input logic clk, rst_n, in_valid,
    input wire [127:0] in_word [0:7],
    input logic [2:0] rotation,
    output logic out_valid,
    output wire [127:0] out_word [0:7]
);
    logic [127:0] stage1 [0:7], stage2 [0:7], stage3 [0:7];
    logic [2:1] rotation1;
    logic rotation2;
    logic valid1, valid2;
    always_ff @(posedge clk) begin
        if (!rst_n) begin valid1 <= 0; valid2 <= 0; out_valid <= 0; end
        else begin valid1 <= in_valid; valid2 <= valid1; out_valid <= valid2; end
        rotation1 <= rotation[2:1];
        rotation2 <= rotation1[2];
    end
    for (genvar bank = 0; bank < 8; bank++) begin : g_bank
        always_ff @(posedge clk) begin
            stage1[bank] <= rotation[0] ? in_word[(bank+1)%8] : in_word[bank];
            stage2[bank] <= rotation1[1] ? stage1[(bank+2)%8] : stage1[bank];
            stage3[bank] <= rotation2 ? stage2[(bank+4)%8] : stage2[bank];
        end
        assign out_word[bank] = stage3[bank];
    end
endmodule
