`timescale 1ns/1ps
module tb_sample3;
    localparam int N=17669, MAX_W=75, LOGN=15, W_R=75, W_E=75;
    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, done;
    logic [255:0] theta;
    logic [MAX_W*LOGN-1:0] r2_idx_flat, e_idx_flat, r1_idx_flat;
    hqc_sample3 #(.N(N),.MAX_W(MAX_W),.LOGN(LOGN),.W_R(W_R),.W_E(W_E)) dut(
        .clk,.rst_n,.start,.theta,.r2_idx_flat,.e_idx_flat,.r1_idx_flat,.done);

    logic [63:0] tw[0:3], r2e[0:W_R-1], ee[0:W_E-1], r1e[0:W_R-1];
    integer i, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/s3theta.mem",tw);
        $readmemh("../tb/vectors/s3r2.mem",r2e);
        $readmemh("../tb/vectors/s3e.mem",ee);
        $readmemh("../tb/vectors/s3r1.mem",r1e);
        for(i=0;i<4;i++) theta[64*i+:64]=tw[i];
        rst_n=0; start=0; repeat(4)@(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>30000) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for(i=0;i<W_R;i++) if(r2_idx_flat[i*LOGN+:LOGN]!==r2e[i][LOGN-1:0]) begin if(errors<6)$display("MISMATCH r2 %0d got %0d exp %0d",i,r2_idx_flat[i*LOGN+:LOGN],r2e[i][LOGN-1:0]); errors++; end
        for(i=0;i<W_E;i++) if(e_idx_flat[i*LOGN+:LOGN] !==ee[i][LOGN-1:0])  begin if(errors<12)$display("MISMATCH e %0d got %0d exp %0d",i,e_idx_flat[i*LOGN+:LOGN],ee[i][LOGN-1:0]); errors++; end
        for(i=0;i<W_R;i++) if(r1_idx_flat[i*LOGN+:LOGN]!==r1e[i][LOGN-1:0]) begin if(errors<18)$display("MISMATCH r1 %0d got %0d exp %0d",i,r1_idx_flat[i*LOGN+:LOGN],r1e[i][LOGN-1:0]); errors++; end
        if(errors==0) $display("SIM RESULT: ALL TESTS PASSED  (sample3 cycles=%0d)",cyc);
        else begin $display("MISMATCH: %0d (sample3)",errors); $fatal(1); end
        $finish;
    end
endmodule
