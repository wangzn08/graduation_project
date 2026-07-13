`timescale 1ns/1ps
module tb_decaps;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64;
    localparam int N1=46, K=16, N2=384, MULT=3, OMEGA=66, OMEGA_R=75, OMEGA_E=75, DELTA=15;
    localparam int N1N2W=(N1*N2)/64;
`ifdef PVAL
    localparam int P=`PVAL;
`else
    localparam int P=1;
`endif
    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, busy, done;
    logic [255:0] seed_ek, seed_dk; logic [127:0] sigma, salt;
    logic [NWORDS*W-1:0] s_flat, u_flat; logic [N1*N2-1:0] v_flat;
    logic [255:0] k_out;
    hqc_decaps #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),.N1(N1),.K(K),.N2(N2),
                 .MULT(MULT),.OMEGA(OMEGA),.OMEGA_R(OMEGA_R),.OMEGA_E(OMEGA_E),.DELTA(DELTA),.P(P)) dut(
        .clk,.rst_n,.start,.seed_ek,.s_flat,.seed_dk,.sigma,.u_flat,.v_flat,.salt,.k_out,.busy,.done);

    logic [63:0] eke[0:3], se[0:NWORDS-1], dke[0:3], sig[0:1], ue[0:NWORDS-1], ve[0:N1N2W-1], sae[0:1], Ke[0:3];
    integer i, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/dseedek.mem",eke); $readmemh("../tb/vectors/ds.mem",se);
        $readmemh("../tb/vectors/dseeddk.mem",dke); $readmemh("../tb/vectors/dsigma.mem",sig);
        $readmemh("../tb/vectors/du.mem",ue);       $readmemh("../tb/vectors/dv.mem",ve);
        $readmemh("../tb/vectors/dsalt.mem",sae);   $readmemh("../tb/vectors/dK.mem",Ke);
        for(i=0;i<4;i++) begin seed_ek[64*i+:64]=eke[i]; seed_dk[64*i+:64]=dke[i]; end
        for(i=0;i<2;i++) begin sigma[64*i+:64]=sig[i]; salt[64*i+:64]=sae[i]; end
        for(i=0;i<NWORDS;i++) begin s_flat[64*i+:64]=se[i]; u_flat[64*i+:64]=ue[i]; end
        for(i=0;i<N1N2W;i++) v_flat[64*i+:64]=ve[i];
        rst_n=0; start=0; repeat(4)@(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0;
`ifdef PHASE
        begin automatic logic [2:0] ps=dut.state; automatic integer pc=0;
        while(!done) begin @(posedge clk); cyc=cyc+1;
            if(dut.state!==ps) begin $display("PHASE %0d->%0d at cyc=%0d (dur=%0d)",ps,dut.state,cyc,cyc-pc); ps=dut.state; pc=cyc; end
            if(cyc>120000) begin $display("MISMATCH timeout state=%0d",dut.state); $fatal(1); end end
        end
`else
        while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>120000) begin $display("MISMATCH timeout state=%0d",dut.state); $fatal(1); end end
`endif
        errors=0;
        for(i=0;i<4;i++) if(k_out[64*i+:64]!==Ke[i]) begin $display("MISMATCH K %0d got %016h exp %016h",i,k_out[64*i+:64],Ke[i]); errors++; end
        if(errors==0) $display("SIM RESULT: ALL TESTS PASSED  (decaps cycles=%0d)",cyc);
        else begin $display("MISMATCH: %0d (decaps)",errors); $fatal(1); end
        $finish;
    end
endmodule
