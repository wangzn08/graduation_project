// -----------------------------------------------------------------------------
// tb_sampler : self-checking TB for sampler_fixed_weight (support2) vs C ref.
// Pass signature: "SIM RESULT: ALL TESTS PASSED". +define+VARIANT=1|3|5.
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
`ifndef VARIANT
 `define VARIANT 1
`endif
module tb_sampler;
    import hqc_pkg::*;
    localparam int VARIANT = `VARIANT;
    localparam int N      = hqc_N(VARIANT);
    localparam int MAX_W  = hqc_OMEGA_R(VARIANT);
    localparam int LOGN   = hqc_LOGN(VARIANT);

    logic clk = 0; always #5 clk = ~clk;
    logic rst_n, start, done;
    logic [255:0] seed;
    logic [$clog2(MAX_W+1)-1:0] weight;
    logic [MAX_W*LOGN-1:0] idx_flat;

    sampler_fixed_weight #(.N(N), .MAX_W(MAX_W), .LOGN(LOGN)) dut (
        .clk, .rst_n, .start, .seed, .weight, .idx_flat, .done);

    logic [63:0] seed_arr [0:3];
    logic [31:0] supp_exp [0:MAX_W-1];
    integer i, errors, cyc;
    initial begin
        $readmemh($sformatf("../tb/vectors/seed_%0d.mem", N), seed_arr);
        $readmemh($sformatf("../tb/vectors/supp_%0d.mem", N), supp_exp);
        for (i = 0; i < 4; i++) seed[64*i +: 64] = seed_arr[i];
        weight = MAX_W[$clog2(MAX_W+1)-1:0];

        rst_n = 0; start = 0;
        repeat (4) @(posedge clk); rst_n = 1; @(posedge clk);
        start = 1; @(posedge clk); start = 0;

        cyc = 0;
        while (!done) begin
            @(posedge clk); cyc = cyc + 1;
            if (cyc > 4*MAX_W*MAX_W + 100000) begin $display("MISMATCH: timeout"); $fatal(1); end
        end

        errors = 0;
        for (i = 0; i < MAX_W; i++)
            if (idx_flat[i*LOGN +: LOGN] !== supp_exp[i][LOGN-1:0]) begin
                if (errors < 8)
                    $display("MISMATCH idx %0d: got %0d exp %0d", i,
                             idx_flat[i*LOGN +: LOGN], supp_exp[i][LOGN-1:0]);
                errors = errors + 1;
            end
        if (errors == 0)
            $display("SIM RESULT: ALL TESTS PASSED  (sampler N=%0d weight=%0d cycles=%0d)", N, MAX_W, cyc);
        else begin $display("MISMATCH: %0d/%0d (sampler N=%0d)", errors, MAX_W, N); $fatal(1); end
        $finish;
    end
endmodule
