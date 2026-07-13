// -----------------------------------------------------------------------------
// tb_rs_encode : self-checking TB for reed_solomon_encode vs C reference (hqc-1).
// Pass signature: "SIM RESULT: ALL TESTS PASSED".
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
module tb_rs_encode;
    localparam int N1 = 46;
    localparam int K  = 16;

    logic clk = 0; always #5 clk = ~clk;
    logic rst_n, start, busy, done;
    logic [K*8-1:0]  msg_flat;
    logic [N1*8-1:0] cdw_flat;

    reed_solomon_encode #(.N1(N1), .K(K)) dut (
        .clk, .rst_n, .start, .msg_flat, .cdw_flat, .busy, .done);

    logic [7:0] msg_b [0:K-1];
    logic [7:0] cdw_e [0:N1-1];
    integer i, errors, cyc;
    initial begin
        $readmemh($sformatf("../tb/vectors/rsmsg_%0d.mem", N1), msg_b);
        $readmemh($sformatf("../tb/vectors/rscdw_%0d.mem", N1), cdw_e);
        for (i = 0; i < K; i++) msg_flat[8*i +: 8] = msg_b[i];

        rst_n = 0; start = 0;
        repeat (3) @(posedge clk); rst_n = 1; @(posedge clk);
        start = 1; @(posedge clk); start = 0;

        cyc = 0;
        while (!done) begin @(posedge clk); cyc = cyc + 1;
            if (cyc > 4*K + 50) begin $display("MISMATCH: timeout"); $fatal(1); end end

        errors = 0;
        for (i = 0; i < N1; i++)
            if (cdw_flat[8*i +: 8] !== cdw_e[i]) begin
                if (errors < 8) $display("MISMATCH byte %0d: got %02h exp %02h", i, cdw_flat[8*i +: 8], cdw_e[i]);
                errors = errors + 1;
            end
        if (errors == 0) $display("SIM RESULT: ALL TESTS PASSED  (RS encode N1=%0d K=%0d cycles=%0d)", N1, K, cyc);
        else begin $display("MISMATCH: %0d/%0d bytes (RS encode)", errors, N1); $fatal(1); end
        $finish;
    end
endmodule
