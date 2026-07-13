// -----------------------------------------------------------------------------
// tb_rs_decode : self-checking TB for reed_solomon_decode vs C reference (hqc-1).
// Pass signature: "SIM RESULT: ALL TESTS PASSED".
// -----------------------------------------------------------------------------
`timescale 1ns/1ps
module tb_rs_decode;
    localparam int N1 = 46, K = 16, DELTA = 15;

    logic clk = 0; always #5 clk = ~clk;
    logic rst_n, start, busy, done;
    logic [N1*8-1:0] cdw_flat;
    logic [K*8-1:0]  msg_flat;

    reed_solomon_decode #(.N1(N1), .K(K), .DELTA(DELTA)) dut (
        .clk, .rst_n, .start, .cdw_flat, .msg_flat, .busy, .done);

    logic [7:0] cdw_b [0:N1-1];
    logic [7:0] msg_e [0:K-1];
    integer i, errors, cyc;
    initial begin
        $readmemh($sformatf("../tb/vectors/rsdcdw_%0d.mem", N1), cdw_b);
        $readmemh($sformatf("../tb/vectors/rsdmsg_%0d.mem", N1), msg_e);
        for (i = 0; i < N1; i++) cdw_flat[8*i +: 8] = cdw_b[i];

        rst_n = 0; start = 0;
        repeat (3) @(posedge clk); rst_n = 1; @(posedge clk);
        start = 1; @(posedge clk); start = 0;

        cyc = 0;
        while (!done) begin @(posedge clk); cyc = cyc + 1;
            if (cyc > 200000) begin $display("MISMATCH: timeout"); $fatal(1); end end

        errors = 0;
        for (i = 0; i < K; i++)
            if (msg_flat[8*i +: 8] !== msg_e[i]) begin
                if (errors < 8) $display("MISMATCH msg byte %0d: got %02h exp %02h", i, msg_flat[8*i +: 8], msg_e[i]);
                errors = errors + 1;
            end
        if (errors == 0) $display("SIM RESULT: ALL TESTS PASSED  (RS decode N1=%0d K=%0d cycles=%0d)", N1, K, cyc);
        else begin $display("MISMATCH: %0d/%0d msg bytes (RS decode)", errors, K); $fatal(1); end
        $finish;
    end
endmodule
