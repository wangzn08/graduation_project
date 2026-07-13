`timescale 1ns/1ps
module tb_rm_encode;
    localparam int N1=46, N2=384, MULT=3;
    localparam int CW64 = (N1*N2)/64;          // 276
    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, busy, done;
    logic [N1*8-1:0]  msg_flat;
    logic [N1*N2-1:0] cdw_flat;
    reed_muller_encode #(.N1(N1),.N2(N2),.MULT(MULT)) dut (.clk,.rst_n,.start,.msg_flat,.cdw_flat,.busy,.done);

    logic [7:0]  msg_b [0:N1-1];
    logic [63:0] cw_e  [0:CW64-1];
    integer i, errors, cyc;
    initial begin
        $readmemh($sformatf("../tb/vectors/rmmsg_%0d.mem", N2), msg_b);
        $readmemh($sformatf("../tb/vectors/rmecdw_%0d.mem", N2), cw_e);
        for (i=0;i<N1;i++) msg_flat[8*i +: 8] = msg_b[i];
        rst_n=0; start=0; repeat(3) @(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>4*N1+50) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for (i=0;i<CW64;i++)
            if (cdw_flat[64*i +: 64] !== cw_e[i]) begin
                if(errors<8) $display("MISMATCH word %0d got %016h exp %016h", i, cdw_flat[64*i+:64], cw_e[i]);
                errors=errors+1;
            end
        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (RM encode N2=%0d cycles=%0d)", N2, cyc);
        else begin $display("MISMATCH: %0d/%0d words (RM encode)", errors, CW64); $fatal(1); end
        $finish;
    end
endmodule
