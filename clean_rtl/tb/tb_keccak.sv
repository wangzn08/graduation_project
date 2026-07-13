// -----------------------------------------------------------------------------
// tb_keccak : self-checking TB for keccak_f1600 vs the C reference KAT.
// Pass signature: "SIM RESULT: ALL TESTS PASSED".
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
module tb_keccak;
    localparam int NTEST = 64;

    logic clk = 0; always #5 clk = ~clk;
    logic rst_n, start, done;
    logic [1599:0] state_in, state_out;

    keccak_f1600 dut (.clk, .rst_n, .start, .state_in, .state_out, .done);

    logic [63:0] vin  [0:NTEST*25-1];
    logic [63:0] vout [0:NTEST*25-1];
    integer t, i, errors, cyc;

    initial begin
        $readmemh("../tb/vectors/keccak_in.mem",  vin);
        $readmemh("../tb/vectors/keccak_out.mem", vout);
        rst_n = 0; start = 0;
        repeat (3) @(posedge clk); rst_n = 1; @(posedge clk);

        errors = 0;
        for (t = 0; t < NTEST; t++) begin
            for (i = 0; i < 25; i++) state_in[64*i +: 64] = vin[t*25 + i];
            start = 1; @(posedge clk); start = 0;
            cyc = 0;
            while (!done) begin
                @(posedge clk); cyc = cyc + 1;
                if (cyc > 40) begin $display("MISMATCH: timeout t=%0d", t); $fatal(1); end
            end
            for (i = 0; i < 25; i++)
                if (state_out[64*i +: 64] !== vout[t*25 + i]) begin
                    if (errors < 5)
                        $display("MISMATCH t=%0d lane=%0d got %016h exp %016h",
                                 t, i, state_out[64*i +: 64], vout[t*25 + i]);
                    errors = errors + 1;
                end
            @(posedge clk);  // return to IDLE before next vector
        end

        if (errors == 0) $display("SIM RESULT: ALL TESTS PASSED  (keccak %0d tests)", NTEST);
        else begin $display("MISMATCH: %0d errors (keccak)", errors); $fatal(1); end
        $finish;
    end
endmodule
