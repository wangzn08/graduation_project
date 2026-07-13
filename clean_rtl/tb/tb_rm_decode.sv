`timescale 1ns/1ps
module tb_rm_decode;
    localparam int N1=46, N2=384, MULT=3;
    localparam int CW64 = (N1*N2)/64;
    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, busy, done;
    logic [N1*N2-1:0] cdw_flat;
    logic [N1*8-1:0]  msg_flat;
    reed_muller_decode #(.N1(N1),.N2(N2),.MULT(MULT)) dut (.clk,.rst_n,.start,.cdw_flat,.msg_flat,.busy,.done);

    logic [63:0] cw_b  [0:CW64-1];
    logic [7:0]  msg_e [0:N1-1];
    integer i, errors, cyc;
    initial begin
        $readmemh($sformatf("../tb/vectors/rmdcdw_%0d.mem", N2), cw_b);
        $readmemh($sformatf("../tb/vectors/rmdmsg_%0d.mem", N2), msg_e);
        for (i=0;i<CW64;i++) cdw_flat[64*i +: 64] = cw_b[i];
        rst_n=0; start=0; repeat(3) @(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>200*N1+500) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for (i=0;i<N1;i++)
            if (msg_flat[8*i +: 8] !== msg_e[i]) begin
                if(errors<8) $display("MISMATCH msg %0d got %02h exp %02h", i, msg_flat[8*i+:8], msg_e[i]);
                errors=errors+1;
            end
        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (RM decode N2=%0d cycles=%0d)", N2, cyc);
        else begin $display("MISMATCH: %0d/%0d msg bytes (RM decode)", errors, N1); $fatal(1); end
        $finish;
    end
endmodule
