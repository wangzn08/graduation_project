`timescale 1ns/1ps
module tb_sample2;
    localparam int N=17669, OMEGA=66, LOGN=15, MAX_W=75;
    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, done;
    logic [255:0] seed;
    logic [MAX_W*LOGN-1:0] y_idx_flat, x_idx_flat;
    hqc_sample2 #(.N(N),.OMEGA(OMEGA),.LOGN(LOGN),.MAX_W(MAX_W)) dut(
        .clk,.rst_n,.start,.seed,.y_idx_flat,.x_idx_flat,.done);

    logic [63:0] sw[0:3], ye[0:OMEGA-1], xe[0:OMEGA-1];
    integer i, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/s2seed.mem",sw);
        $readmemh("../tb/vectors/s2y.mem",ye);
        $readmemh("../tb/vectors/s2x.mem",xe);
        for(i=0;i<4;i++) seed[64*i+:64]=sw[i];
        rst_n=0; start=0; repeat(4)@(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>50000) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for(i=0;i<OMEGA;i++) if(y_idx_flat[i*LOGN+:LOGN]!==ye[i][LOGN-1:0]) begin if(errors<8)$display("MISMATCH y %0d got %0d exp %0d",i,y_idx_flat[i*LOGN+:LOGN],ye[i][LOGN-1:0]); errors++; end
        for(i=0;i<OMEGA;i++) if(x_idx_flat[i*LOGN+:LOGN]!==xe[i][LOGN-1:0]) begin if(errors<16)$display("MISMATCH x %0d got %0d exp %0d",i,x_idx_flat[i*LOGN+:LOGN],xe[i][LOGN-1:0]); errors++; end
        if(errors==0) $display("SIM RESULT: ALL TESTS PASSED  (sample2 cycles=%0d)",cyc);
        else begin $display("MISMATCH: %0d (sample2)",errors); $fatal(1); end
        $finish;
    end
endmodule
