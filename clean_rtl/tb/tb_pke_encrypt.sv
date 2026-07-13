`timescale 1ns/1ps
module tb_pke_encrypt;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64, OMEGA_R=75;
    localparam int N1=46, K=16, N2=384, MULT=3;
    localparam int N1N2W=(N1*N2)/64;            // 276
    logic clk=0; always #5 clk=~clk;
    logic rst_n,start,busy,done;
    logic [MAX_W*LOGN-1:0] r2_idx_flat;
    logic [$clog2(MAX_W+1)-1:0] r2_weight;
    logic [NWORDS*W-1:0] h_flat,s_flat,r1_flat,e_flat,u_flat;
    logic [K*8-1:0] m_flat;
    logic [N1*N2-1:0] v_flat;
    hqc_pke_encrypt #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),.N1(N1),.K(K),.N2(N2),.MULT(MULT)) dut(
        .clk,.rst_n,.start,.r2_idx_flat,.r2_weight,.h_flat,.s_flat,.r1_flat,.e_flat,.m_flat,.u_flat,.v_flat,.busy,.done);
    logic [63:0] r2i[0:OMEGA_R-1],hm[0:NWORDS-1],sm[0:NWORDS-1],r1m[0:NWORDS-1],em[0:NWORDS-1],ue[0:NWORDS-1],ve[0:N1N2W-1];
    logic [7:0] mm[0:K-1];
    integer i,errors,cyc;
    initial begin
        $readmemh("../tb/vectors/enr2.mem",r2i); $readmemh("../tb/vectors/enh.mem",hm);
        $readmemh("../tb/vectors/ens.mem",sm); $readmemh("../tb/vectors/enr1.mem",r1m);
        $readmemh("../tb/vectors/ene.mem",em); $readmemh("../tb/vectors/enm.mem",mm);
        $readmemh("../tb/vectors/enu.mem",ue); $readmemh("../tb/vectors/env.mem",ve);
        r2_idx_flat='0; for(i=0;i<OMEGA_R;i++) r2_idx_flat[i*LOGN+:LOGN]=r2i[i][LOGN-1:0];
        r2_weight=OMEGA_R[$clog2(MAX_W+1)-1:0];
        for(i=0;i<NWORDS;i++) begin h_flat[64*i+:64]=hm[i]; s_flat[64*i+:64]=sm[i]; r1_flat[64*i+:64]=r1m[i]; e_flat[64*i+:64]=em[i]; end
        for(i=0;i<K;i++) m_flat[8*i+:8]=mm[i];
        rst_n=0;start=0;repeat(4)@(posedge clk);rst_n=1;@(posedge clk);
        start=1;@(posedge clk);start=0;
        cyc=0;while(!done)begin @(posedge clk);cyc=cyc+1;if(cyc>200000)begin $display("MISMATCH timeout");$fatal(1);end end
        errors=0;
        for(i=0;i<NWORDS;i++) if(u_flat[64*i+:64]!==ue[i])begin if(errors<6)$display("MISMATCH u %0d got %016h exp %016h",i,u_flat[64*i+:64],ue[i]);errors=errors+1;end
        for(i=0;i<N1N2W;i++) if(v_flat[64*i+:64]!==ve[i])begin if(errors<12)$display("MISMATCH v %0d got %016h exp %016h",i,v_flat[64*i+:64],ve[i]);errors=errors+1;end
        if(errors==0)$display("SIM RESULT: ALL TESTS PASSED  (pke_encrypt cycles=%0d)",cyc);
        else begin $display("MISMATCH: %0d (pke_encrypt)",errors);$fatal(1);end
        $finish;
    end
endmodule
