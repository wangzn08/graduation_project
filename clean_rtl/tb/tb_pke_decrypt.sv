`timescale 1ns/1ps
module tb_pke_decrypt;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64, OMEGA=66;
    localparam int N1=46, K=16, N2=384, MULT=3, DELTA=15;
    localparam int N1N2W=(N1*N2)/64;            // 276

    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, busy, done;
    logic [MAX_W*LOGN-1:0]      y_idx_flat;
    logic [$clog2(MAX_W+1)-1:0] y_weight;
    logic [NWORDS*W-1:0]        u_flat;
    logic [N1*N2-1:0]           v_flat;
    logic [K*8-1:0]             m_flat;

    hqc_pke_decrypt #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),
                      .N1(N1),.K(K),.N2(N2),.MULT(MULT),.DELTA(DELTA)) dut (
        .clk,.rst_n,.start,.y_idx_flat,.y_weight,.u_flat,.v_flat,.m_flat,.busy,.done);

    logic [63:0] yidx[0:OMEGA-1], um[0:NWORDS-1], vm[0:N1N2W-1];
    logic [7:0]  mexp[0:K-1];
    integer i, errors, cyc;
    initial begin
        $readmemh("../tb/vectors/pkdy.mem", yidx);
        $readmemh("../tb/vectors/pkdu.mem", um);
        $readmemh("../tb/vectors/pkdv.mem", vm);
        $readmemh("../tb/vectors/pkdm.mem", mexp);
        y_idx_flat = '0;
        for (i=0;i<OMEGA;i++) y_idx_flat[i*LOGN +: LOGN] = yidx[i][LOGN-1:0];
        y_weight = OMEGA[$clog2(MAX_W+1)-1:0];
        for (i=0;i<NWORDS;i++) u_flat[64*i +: 64] = um[i];
        for (i=0;i<N1N2W;i++) v_flat[64*i +: 64] = vm[i];

        rst_n=0; start=0; repeat(4)@(posedge clk); rst_n=1; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>500000) begin $display("MISMATCH timeout"); $fatal(1); end end
        errors=0;
        for (i=0;i<K;i++) if (m_flat[8*i +: 8] !== mexp[i]) begin
            if(errors<8) $display("MISMATCH m %0d got %02h exp %02h", i, m_flat[8*i+:8], mexp[i]);
            errors=errors+1; end
        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (pke_decrypt cycles=%0d)", cyc);
        else begin $display("MISMATCH: %0d/%0d (pke_decrypt)", errors, K); $fatal(1); end
        $finish;
    end
endmodule
