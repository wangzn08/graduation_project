// Exact alternative to the compact four-point prefix ROM, with one output register.
module hqc_rm_prefix_rom8 (
    input wire clk, enable,
    input wire [7:0] counts [0:7],
    output logic [15:0] coefficients [0:7]
);
    for (genvar lane=0; lane<8; lane++) begin : g_lane
        wire signed [2:0] a = $signed({1'b0, counts[lane][1:0]});
        wire signed [2:0] b = $signed({1'b0, counts[lane][3:2]});
        wire signed [2:0] c = $signed({1'b0, counts[lane][5:4]});
        wire signed [2:0] d = $signed({1'b0, counts[lane][7:6]});
        // Each pair is centered before extension, so its result fits in 3 bits.
        wire signed [2:0] ab_sum = a + b - 3'sd3;
        wire signed [2:0] cd_sum = c + d - 3'sd3;
        wire signed [2:0] ab_diff = a - b;
        wire signed [2:0] cd_diff = c - d;
        always_ff @(posedge clk) if (enable)
            coefficients[lane] <= {
                4'(ab_diff) - 4'(cd_diff), 4'(ab_sum) - 4'(cd_sum),
                4'(ab_diff) + 4'(cd_diff), 4'(ab_sum) + 4'(cd_sum)
            };
    end
endmodule
