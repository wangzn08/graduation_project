`timescale 1ns/1ps
module tb_pke_keygen;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64, OMEGA=66;
    logic clk=0; always #5 clk=~clk;
    logic rst_n,start,busy,done;
    logic [MAX_W*LOGN-1:0] y_idx_flat;
    logic [$clog2(MAX_W+1)-1:0] y_weight;
    logic [NWORDS*W-1:0] x_flat,h_flat,s_flat;
    hqc_pke_keygen #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W)) dut(
        .clk,.rst_n,.start,.y_idx_flat,.y_weight,.x_flat,.h_flat,.s_flat,.busy,.done);
    logic [63:0] yi[0:OMEGA-1], xm[0:NWORDS-1], hm[0:NWORDS-1], se[0:NWORDS-1];
    integer i,errors,cyc;
    initial begin
        $readmemh("../tb/vectors/kgy.mem",yi); $readmemh("../tb/vectors/kgx.mem",xm);
        $readmemh("../tb/vectors/kgh.mem",hm); $readmemh("../tb/vectors/kgs_pke.mem",se);
        y_idx_flat='0; for(i=0;i<OMEGA;i++) y_idx_flat[i*LOGN+:LOGN]=yi[i][LOGN-1:0];
        y_weight=OMEGA[$clog2(MAX_W+1)-1:0];
        for(i=0;i<NWORDS;i++) begin x_flat[64*i+:64]=xm[i]; h_flat[64*i+:64]=hm[i]; end
        rst_n=0;start=0;repeat(4)@(posedge clk);rst_n=1;@(posedge clk);
        start=1;@(posedge clk);start=0;
        cyc=0;while(!done)begin @(posedge clk);cyc=cyc+1;if(cyc>200000)begin $display("MISMATCH timeout");$fatal(1);end end
        errors=0;
        for(i=0;i<NWORDS;i++) if(s_flat[64*i+:64]!==se[i])begin if(errors<8)$display("MISMATCH s %0d got %016h exp %016h",i,s_flat[64*i+:64],se[i]);errors=errors+1;end
        if(errors==0)$display("SIM RESULT: ALL TESTS PASSED  (pke_keygen cycles=%0d)",cyc);
        else begin $display("MISMATCH: %0d/%0d (pke_keygen)",errors,NWORDS);$fatal(1);end
        $finish;
    end
endmodule
