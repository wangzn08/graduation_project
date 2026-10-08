// Standalone S2 experiment. II=1, two registered stages, no backpressure.
// VARIANT 0 preserves duplicate branch shifters; 1 shares inputs; 2 splits
// coarse/fine selection across registers. All have identical edge latency.
(* use_dsp = "no" *)
module hqc_shift128_pipeline #(
    parameter int VARIANT = 2,
    parameter int LANES = 8
) (
    input logic clk, rst_n, in_valid,
    input wire [127:0] low_word [0:LANES-1],
    input wire [127:0] high_word [0:LANES-1],
    input wire [6:0] shift [0:LANES-1],
    input logic [LANES-1:0] synthetic,
    output logic out_valid,
    output wire [127:0] out_word [0:LANES-1]
);
    logic valid_q;
    always_ff @(posedge clk) begin
        if (!rst_n) begin valid_q <= 1'b0; out_valid <= 1'b0; end
        else begin valid_q <= in_valid; out_valid <= valid_q; end
    end
    for (genvar lane = 0; lane < LANES; lane++) begin : g_lane
        logic [127:0] result_q;
        assign out_word[lane] = result_q;
        if (VARIANT == 2) begin : g_split
            logic [134:0] coarse_q;
            logic [2:0] fine_q;
            wire [255:0] joined = {synthetic[lane] ? 128'b0 : high_word[lane], low_word[lane]};
            wire [255:0] coarse = joined >> {shift[lane][6:3], 3'b000};
            always_ff @(posedge clk) begin
                coarse_q <= coarse[134:0];
                fine_q <= shift[lane][2:0];
                result_q <= coarse_q >> fine_q;
            end
        end else begin : g_full
            logic [127:0] full_q;
            wire [255:0] joined = {synthetic[lane] ? 128'b0 : high_word[lane], low_word[lane]};
            wire [255:0] real_shift = {high_word[lane], low_word[lane]} >> shift[lane];
            wire [255:0] synthetic_shift = {128'b0, low_word[lane]} >> shift[lane];
            wire [255:0] shared_shift = joined >> shift[lane];
            always_ff @(posedge clk) begin
                if (VARIANT == 0)
                    full_q <= synthetic[lane] ? synthetic_shift[127:0] : real_shift[127:0];
                else
                    full_q <= shared_shift[127:0];
                result_q <= full_q;
            end
        end
    end
endmodule
