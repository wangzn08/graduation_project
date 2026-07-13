`timescale 1ns/1ps
module tb_keygen;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64, OMEGA=66;
`ifdef PVAL
    localparam int P=`PVAL;
`else
    localparam int P=1;
`endif
    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, busy, done;
    logic [255:0] seed, seed_ek, seed_dk;
    logic [NWORDS*W-1:0] s_flat;
    hqc_keygen #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),.OMEGA(OMEGA),.P(P)) dut(
        .clk,.rst_n,.start,.seed,.seed_ek,.s_flat,.seed_dk,.busy,.done);

    logic [63:0] sw[0:3], eke[0:3], dke[0:3], se[0:NWORDS-1];
    integer i, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/kgseed.mem",sw);
        $readmemh("../tb/vectors/kgseedek.mem",eke);
        $readmemh("../tb/vectors/kgseeddk.mem",dke);
        $readmemh("../tb/vectors/kgs.mem",se);
        for(i=0;i<4;i++) seed[64*i+:64]=sw[i];
        rst_n=0; start=0; repeat(4)@(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>60000) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for(i=0;i<4;i++) if(seed_ek[64*i+:64]!==eke[i]) begin $display("MISMATCH seed_ek %0d got %016h exp %016h",i,seed_ek[64*i+:64],eke[i]); errors++; end
        for(i=0;i<4;i++) if(seed_dk[64*i+:64]!==dke[i]) begin $display("MISMATCH seed_dk %0d got %016h exp %016h",i,seed_dk[64*i+:64],dke[i]); errors++; end
        for(i=0;i<NWORDS;i++) if(s_flat[64*i+:64]!==se[i]) begin if(errors<8)$display("MISMATCH s %0d got %016h exp %016h",i,s_flat[64*i+:64],se[i]); errors++; end
        if(errors==0) $display("SIM RESULT: ALL TESTS PASSED  (keygen cycles=%0d)",cyc);
        else begin $display("MISMATCH: %0d (keygen)",errors); $fatal(1); end
        $finish;
    end
endmodule
