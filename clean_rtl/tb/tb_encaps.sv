`timescale 1ns/1ps
module tb_encaps;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64;
    localparam int N1=46, K=16, N2=384, MULT=3, OMEGA_R=75, OMEGA_E=75;
    localparam int N1N2W=(N1*N2)/64;
`ifdef PVAL
    localparam int P=`PVAL;
`else
    localparam int P=1;
`endif
    logic clk=0; always #5 clk=~clk;
    logic rst_n,start,busy,done;
    logic [255:0] seed_ek; logic [NWORDS*W-1:0] s_flat;
    logic [127:0] m, salt;
    logic [NWORDS*W-1:0] u_flat; logic [N1*N2-1:0] v_flat; logic [255:0] k_out;
    hqc_encaps #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),.N1(N1),.K(K),.N2(N2),.MULT(MULT),.OMEGA_R(OMEGA_R),.OMEGA_E(OMEGA_E),.P(P)) dut(
        .clk,.rst_n,.start,.seed_ek,.s_flat,.m,.salt,
        .hash_ek_pre_valid(1'b0),.hash_ek_pre(256'b0),
        .u_flat,.v_flat,.k_out,.busy,.done);

    logic [63:0] sw[0:3], sm[0:NWORDS-1], mw[0:1], saw[0:1], ue[0:NWORDS-1], ve[0:N1N2W-1], kw[0:3];
    integer i, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/ekseed.mem",sw); $readmemh("../tb/vectors/eks.mem",sm);
        $readmemh("../tb/vectors/ekm.mem",mw); $readmemh("../tb/vectors/eksalt.mem",saw);
        $readmemh("../tb/vectors/eku.mem",ue); $readmemh("../tb/vectors/ekv.mem",ve); $readmemh("../tb/vectors/ekK.mem",kw);
        for(i=0;i<4;i++) seed_ek[64*i+:64]=sw[i];
        for(i=0;i<NWORDS;i++) s_flat[64*i+:64]=sm[i];
        for(i=0;i<2;i++) begin m[64*i+:64]=mw[i]; salt[64*i+:64]=saw[i]; end
        rst_n=0;start=0;repeat(4)@(posedge clk);rst_n=1;@(posedge clk);
        start=1;@(posedge clk);start=0;
        cyc=0;while(!done)begin @(posedge clk);cyc=cyc+1;
            if(cyc%5000==0) $display("cyc=%0d state=%0d hh=%b hg=%b s3=%b xhv=%b hc=%0d sc=%0d en=%b",cyc,dut.state,dut.hh_done,dut.hg_done,dut.s3_done,dut.xh_valid,dut.hc,dut.sc,dut.en_done);
            if(cyc>200000)begin $display("MISMATCH timeout state=%0d",dut.state);$fatal(1);end end
        errors=0;
        for(i=0;i<NWORDS;i++) if(u_flat[64*i+:64]!==ue[i])begin if(errors<4)$display("MISMATCH u %0d got %016h exp %016h",i,u_flat[64*i+:64],ue[i]);errors++;end
        for(i=0;i<N1N2W;i++) if(v_flat[64*i+:64]!==ve[i])begin if(errors<8)$display("MISMATCH v %0d got %016h exp %016h",i,v_flat[64*i+:64],ve[i]);errors++;end
        for(i=0;i<4;i++) if(k_out[64*i+:64]!==kw[i])begin if(errors<12)$display("MISMATCH K %0d got %016h exp %016h",i,k_out[64*i+:64],kw[i]);errors++;end
        if(errors==0)$display("SIM RESULT: ALL TESTS PASSED  (encaps cycles=%0d)",cyc);
        else begin $display("MISMATCH: %0d (encaps)",errors);$fatal(1);end
        $finish;
    end
endmodule
