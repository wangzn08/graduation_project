`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// tb_hqc_kem : bit-exactness for the unified hqc_kem_top. Runs three sequential
// sub-tests on the SAME shared engine:
//   (1) KEYGEN  -> compares seed_ek, seed_dk, every word of s   (keygen golden)
//   (2) ENCAPS  -> compares every word of u, every word of v, K (encaps golden)
//   (3) DECAPS  -> compares K and optionally exercises the FO reject path
// -----------------------------------------------------------------------------
module tb_hqc_kem;
    import hqc_kem_pkg::*;
    localparam int N=17669, NWORDS=277, MAX_W=75, LOGN=15, W=64, OMEGA=66;
    localparam int N1=46, K=16, N2=384, MULT=3, OMEGA_R=75, OMEGA_E=75;
    localparam int N1N2W=(N1*N2)/64;
`ifdef PVAL
    localparam int P=`PVAL;
`else
    localparam int P=8;
`endif
    logic clk=0; always #5 clk=~clk;
    logic rst_n, start, busy, done;
    mode_e mode;
    logic [255:0] seed, seed_ek, seed_dk, k_out;
    logic [255:0] seed_ek_in, seed_dk_in;
    logic [NWORDS*W-1:0] u_in;
    logic [127:0] m_in, salt_in, sigma_in;
    logic [N1*N2-1:0] v_in;
    // streamed dense-vector I/O ports
    logic [1:0]  wr_vec;  logic [9:0] wr_addr;  logic [63:0] wr_data;  logic wr_en;
    logic [1:0]  rd_vec;
    logic [9:0]  rd_addr;
    logic [63:0] rd_data;
    logic        rd_valid;
    logic [63:0] rdw;            // scratch: one streamed output word

    // read one output word: pick vector (0=s,1=u,2=v), drive addr, sample the
    // registered bank read one cycle later. Only valid while the engine is idle.
    task automatic read_vec(input [1:0] vec, input [9:0] addr, output [63:0] data);
        rd_vec = vec; rd_addr = addr;
        @(posedge clk);          // addr sampled into the bank read
        @(negedge clk);          // seq_rdata (=rd_data) settled
        data = rd_data;
    endtask

    // stream one input word into a bank (engine must be idle). Word committed at
    // the posedge; leaves wr_en low afterwards.
    task automatic wr_word(input [1:0] vec, input [9:0] addr, input [63:0] data);
        wr_vec = vec; wr_addr = addr; wr_data = data; wr_en = 1'b1;
        @(posedge clk);
        wr_en = 1'b0;
    endtask

`ifdef GATE_SIM
    // gate netlist: parameters are baked in (module renamed to hqc_kem_top), no #()
    hqc_kem_top dut(
        .clk,.rst_n,.start,.mode,.seed,.seed_ek_in,.m_in,.salt_in,
        .seed_dk_in,.sigma_in,.u_in,.v_in,
        .seed_ek,.seed_dk,.wr_vec,.wr_addr,.wr_data,.wr_en,
        .rd_vec,.rd_addr,.rd_data,.rd_valid,.k_out,.busy,.done);
`else
    hqc_kem_top #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),.OMEGA(OMEGA),
                  .N1(N1),.K(K),.N2(N2),.MULT(MULT),.OMEGA_R(OMEGA_R),.OMEGA_E(OMEGA_E),.P(P)) dut(
        .clk,.rst_n,.start,.mode,.seed,.seed_ek_in,.m_in,.salt_in,
        .seed_dk_in,.sigma_in,.u_in,.v_in,
        .seed_ek,.seed_dk,.wr_vec,.wr_addr,.wr_data,.wr_en,
        .rd_vec,.rd_addr,.rd_data,.rd_valid,.k_out,.busy,.done);
`endif

    // keygen golden
    logic [63:0] sw[0:3], eke[0:3], dke[0:3], se[0:NWORDS-1];
    // encaps golden
    logic [63:0] esw[0:3], esm[0:NWORDS-1], emw[0:1], esa[0:1];
    logic [63:0] ue[0:NWORDS-1], ve[0:N1N2W-1], kw[0:3];
    // decaps golden
    logic [63:0] deke[0:3], dse[0:NWORDS-1], ddke[0:3], dsig[0:1];
    logic [63:0] due[0:NWORDS-1], dve[0:N1N2W-1], dsae[0:1], dKe[0:3];
    logic [63:0] rdue[0:NWORDS-1], rdve[0:N1N2W-1], rdKe[0:3];
    integer i, errors, cyc, kgcyc, encyc, dccyc, rejcyc, run_reject, key_differs;
    string vec_dir;

    initial begin
        vec_dir = "../tb/vectors";
        run_reject = 0;
        void'($value$plusargs("VEC_DIR=%s", vec_dir));
        run_reject = $test$plusargs("RUN_REJECT");

        // ---------------- load golden vectors ----------------
        $readmemh($sformatf("%s/kgseed.mem",vec_dir),sw);
        $readmemh($sformatf("%s/kgseedek.mem",vec_dir),eke);
        $readmemh($sformatf("%s/kgseeddk.mem",vec_dir),dke);
        $readmemh($sformatf("%s/kgs.mem",vec_dir),se);
        $readmemh($sformatf("%s/ekseed.mem",vec_dir),esw);
        $readmemh($sformatf("%s/eks.mem",vec_dir),esm);
        $readmemh($sformatf("%s/ekm.mem",vec_dir),emw);
        $readmemh($sformatf("%s/eksalt.mem",vec_dir),esa);
        $readmemh($sformatf("%s/eku.mem",vec_dir),ue);
        $readmemh($sformatf("%s/ekv.mem",vec_dir),ve);
        $readmemh($sformatf("%s/ekK.mem",vec_dir),kw);

        for(i=0;i<4;i++) seed[64*i+:64]=sw[i];
        for(i=0;i<4;i++) seed_ek_in[64*i+:64]=esw[i];
        for(i=0;i<2;i++) begin m_in[64*i+:64]=emw[i]; salt_in[64*i+:64]=esa[i]; end

        // ---------------- reset ----------------
        rd_vec=0; rd_addr=0; wr_vec=0; wr_addr=0; wr_data=0; wr_en=0;
        rst_n=0; start=0; mode=KEYGEN; repeat(4)@(posedge clk); rst_n=1; @(posedge clk);

        // ================= sub-test 1 : KEYGEN =================
        mode=KEYGEN; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>1687000) begin $display("MISMATCH keygen timeout"); $fatal(1); end end
        kgcyc=cyc;
        errors=0;
        for(i=0;i<4;i++) if(seed_ek[64*i+:64]!==eke[i]) begin $display("MISMATCH seed_ek %0d got %016h exp %016h",i,seed_ek[64*i+:64],eke[i]); errors++; end
        for(i=0;i<4;i++) if(seed_dk[64*i+:64]!==dke[i]) begin $display("MISMATCH seed_dk %0d got %016h exp %016h",i,seed_dk[64*i+:64],dke[i]); errors++; end
        for(i=0;i<NWORDS;i++) begin read_vec(2'd0,i[9:0],rdw); if(rdw!==se[i]) begin if(errors<8)$display("MISMATCH s %0d got %016h exp %016h",i,rdw,se[i]); errors++; end end
        if(errors!=0) begin $display("MISMATCH: %0d (keygen)",errors); $fatal(1); end
        $display("SIM RESULT: ALL TESTS PASSED  (keygen cycles=%0d)",kgcyc);

        // wait for the engine to settle back to idle
        repeat(3)@(posedge clk);

        // ================= sub-test 2 : ENCAPS =================
        // stream the input s (of the ek) into BANK_S (was the flat s_in load)
        for(i=0;i<NWORDS;i++) wr_word(2'd0,i[9:0],esm[i]);
        mode=ENCAPS; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>2782400) begin $display("MISMATCH encaps timeout state=%0d",dut.state); $fatal(1); end end
        encyc=cyc;
        errors=0;
        for(i=0;i<NWORDS;i++) begin read_vec(2'd1,i[9:0],rdw); if(rdw!==ue[i]) begin if(errors<4)$display("MISMATCH u %0d got %016h exp %016h",i,rdw,ue[i]); errors++; end end
        for(i=0;i<N1N2W;i++) begin read_vec(2'd2,i[9:0],rdw); if(rdw!==ve[i]) begin if(errors<8)$display("MISMATCH v %0d got %016h exp %016h",i,rdw,ve[i]); errors++; end end
        for(i=0;i<4;i++) if(k_out[64*i+:64]!==kw[i]) begin if(errors<12)$display("MISMATCH K %0d got %016h exp %016h",i,k_out[64*i+:64],kw[i]); errors++; end
        if(errors!=0) begin $display("MISMATCH: %0d (encaps)",errors); $fatal(1); end
        $display("SIM RESULT: ALL TESTS PASSED  (encaps cycles=%0d)",encyc);

        // wait for the engine to settle back to idle
        repeat(3)@(posedge clk);

        // ================= sub-test 3 : DECAPS =================
        $readmemh($sformatf("%s/dseedek.mem",vec_dir),deke); $readmemh($sformatf("%s/ds.mem",vec_dir),dse);
        $readmemh($sformatf("%s/dseeddk.mem",vec_dir),ddke); $readmemh($sformatf("%s/dsigma.mem",vec_dir),dsig);
        $readmemh($sformatf("%s/du.mem",vec_dir),due);       $readmemh($sformatf("%s/dv.mem",vec_dir),dve);
        $readmemh($sformatf("%s/dsalt.mem",vec_dir),dsae);   $readmemh($sformatf("%s/dK.mem",vec_dir),dKe);
        for(i=0;i<4;i++) begin seed_ek_in[64*i+:64]=deke[i]; seed_dk_in[64*i+:64]=ddke[i]; end
        for(i=0;i<2;i++) begin sigma_in[64*i+:64]=dsig[i]; salt_in[64*i+:64]=dsae[i]; end
        // The area interface streams all large vectors. Poison the legacy flat
        // ciphertext ports so this test cannot pass through the old wide muxes.
        u_in='1; v_in='0;
        for(i=0;i<NWORDS;i++) wr_word(2'd0,i[9:0],dse[i]);
        for(i=0;i<NWORDS;i++) wr_word(2'd1,i[9:0],due[i]);
        for(i=0;i<N1N2W;i++) wr_word(2'd2,i[9:0],dve[i]);

        mode=DECAPS; @(posedge clk);
        start=1; @(posedge clk); start=0;
        cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>4722200) begin $display("MISMATCH decaps timeout state=%0d",dut.state); $fatal(1); end end
        dccyc=cyc;
        errors=0;
        for(i=0;i<4;i++) if(k_out[64*i+:64]!==dKe[i]) begin $display("MISMATCH dK %0d got %016h exp %016h",i,k_out[64*i+:64],dKe[i]); errors++; end
        if(errors!=0) begin $display("MISMATCH: %0d (decaps)",errors); $fatal(1); end
        $display("SIM RESULT: ALL TESTS PASSED  (decaps cycles=%0d)",dccyc);

        if(run_reject) begin
            // The C oracle flips one ciphertext bit and computes the implicit-
            // rejection key from sigma and the received ciphertext.
            repeat(3)@(posedge clk);
            $readmemh($sformatf("%s/rdu.mem",vec_dir),rdue);
            $readmemh($sformatf("%s/rdv.mem",vec_dir),rdve);
            $readmemh($sformatf("%s/rdK.mem",vec_dir),rdKe);
            u_in='1; v_in='0;
            for(i=0;i<NWORDS;i++) wr_word(2'd0,i[9:0],dse[i]);
            for(i=0;i<NWORDS;i++) wr_word(2'd1,i[9:0],rdue[i]);
            for(i=0;i<N1N2W;i++) wr_word(2'd2,i[9:0],rdve[i]);

            mode=DECAPS; @(posedge clk);
            start=1; @(posedge clk); start=0;
            cyc=0; while(!done) begin @(posedge clk); cyc=cyc+1; if(cyc>4722200) begin $display("MISMATCH FO reject timeout state=%0d",dut.state); $fatal(1); end end
            rejcyc=cyc;
            errors=0;
            key_differs=0;
            for(i=0;i<4;i++) begin
                if(k_out[64*i+:64]!==rdKe[i]) begin $display("MISMATCH reject K %0d got %016h exp %016h",i,k_out[64*i+:64],rdKe[i]); errors++; end
                if(rdKe[i]!==dKe[i]) key_differs=1;
            end
            if(!key_differs) begin $display("MISMATCH reject K equals valid K"); errors++; end
            if(errors!=0) begin $display("MISMATCH: %0d (FO reject)",errors); $fatal(1); end
            $display("SIM RESULT: FO REJECT PASSED  (decaps cycles=%0d)",rejcyc);
        end

        $finish;
    end
endmodule
