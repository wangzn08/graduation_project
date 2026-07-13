`timescale 1ns/1ps
// Equivalence TB: hqc_sponge (runtime rate/len/pad) vs the already-verified
// compile-time hqc_sha3_hash (digests) and hqc_xof (SHAKE stream). Same message
// in -> bit-identical out. Covers rate-72 single+multi-block, rate-136 multi-block,
// and SHAKE streaming across a permute boundary.
module tb_sponge;
    localparam int MAXL = 640;
    localparam logic [2:0] D_I=3'd0, D_H=3'd1, D_G=3'd2, D_J=3'd3, D_SHAKE=3'd4;

    logic clk=0; always #5 clk=~clk;
    logic rst_n;
    integer errors=0, i, w;

    // ---- shared byte message + sponge lane bank --------------------------------
    logic [7:0]  gmsg [0:MAXL*8-1];
    logic [63:0] mbank [0:MAXL-1];
    logic [$clog2(MAXL)-1:0] sp_addr; logic [63:0] sp_rlane;
    assign sp_rlane = mbank[sp_addr];

    // ---- DUT -------------------------------------------------------------------
    logic sp_start, sp_sqv, sp_sqnext, sp_busy, sp_done;
    logic [2:0] sp_dom; logic [15:0] sp_mlen; logic [63:0] sp_sqlane;
    hqc_sponge #(.MAX_MSG_LANES(MAXL)) dut(
        .clk,.rst_n,.start(sp_start),.domain(sp_dom),.msg_len_bytes(sp_mlen),
        .msg_synced(1'b0),
        .msg_rd_addr(sp_addr),.msg_rd_lane(sp_rlane),
        .sq_valid(sp_sqv),.sq_lane(sp_sqlane),.sq_next(sp_sqnext),.busy(sp_busy),.done(sp_done));

    // ---- reference instances (fixed params) ------------------------------------
    logic ri_s, ri_b, ri_d; logic [33*8-1:0]  mi;  logic [511:0] di;
    hqc_sha3_hash #(72,64,33)  ref_i(.clk,.rst_n,.start(ri_s),.msg_flat(mi),.msg_len(6'd33),.digest(di),.busy(ri_b),.done(ri_d));
    logic rg_s, rg_b, rg_d; logic [100*8-1:0] mg;  logic [511:0] dg;
    hqc_sha3_hash #(72,64,100) ref_g(.clk,.rst_n,.start(rg_s),.msg_flat(mg),.msg_len(7'd100),.digest(dg),.busy(rg_b),.done(rg_d));
    logic rh_s, rh_b, rh_d; logic [200*8-1:0] mh;  logic [255:0] dh;
    hqc_sha3_hash #(136,32,200) ref_h(.clk,.rst_n,.start(rh_s),.msg_flat(mh),.msg_len(8'd200),.digest(dh),.busy(rh_b),.done(rh_d));

    logic xo_init, xo_v, xo_ack, xo_busy; logic [63:0] xo_word; logic [255:0] xseed;
    hqc_xof ref_xof(.clk,.rst_n,.init(xo_init),.seed(xseed),.word_out(xo_word),.word_valid(xo_v),.word_ack(xo_ack),.busy(xo_busy));

    // ---- helpers ---------------------------------------------------------------
    task automatic gen_msg(input int n, input logic [7:0] dom_byte);
        for (i=0;i<n-1;i++) gmsg[i] = $random;
        gmsg[n-1] = dom_byte;
        for (i=n;i<MAXL*8;i++) gmsg[i] = 8'h00;
        for (i=0;i<MAXL;i++) begin
            mbank[i] = 64'h0;
            for (w=0;w<8;w++) mbank[i][8*w +: 8] = gmsg[8*i + w];
        end
    endtask

    // run sponge as a hash, collect `nb` digest bytes into `out`
    task automatic sponge_hash(input logic [2:0] dom, input int mlen, input int nlanes, output logic [511:0] out);
        @(posedge clk); sp_dom=dom; sp_mlen=mlen[15:0]; sp_start=1; @(posedge clk); sp_start=0;
        while(!sp_done) @(posedge clk);
        out = '0;
        for (i=0;i<nlanes;i++) begin
            out[64*i +: 64] = sp_sqlane;
            sp_sqnext=1; @(posedge clk); sp_sqnext=0; @(posedge clk);
        end
    endtask

    logic [511:0] got;
    logic [63:0]  sw, xw;

    initial begin
        rst_n=0; sp_start=0; sp_sqnext=0; ri_s=0; rg_s=0; rh_s=0; xo_init=0; xo_ack=0;
        repeat(4) @(posedge clk); rst_n=1; @(posedge clk);

        // ---- Test 1: H_I  SHA3-512 rate72 single block (33 bytes, dom 0x02) ----
        gen_msg(33, 8'h02);
        for (i=0;i<33;i++) mi[8*i +: 8] = gmsg[i];
        @(posedge clk); ri_s=1; @(posedge clk); ri_s=0; while(!ri_d) @(posedge clk);
        sponge_hash(D_I, 33, 8, got);
        if (got[511:0] !== di) begin $display("MISMATCH H_I: got %h exp %h", got, di); errors++; end

        // ---- Test 2: H_G  SHA3-512 rate72 MULTI block (100 bytes, dom 0x00) ----
        gen_msg(100, 8'h00);
        for (i=0;i<100;i++) mg[8*i +: 8] = gmsg[i];
        @(posedge clk); rg_s=1; @(posedge clk); rg_s=0; while(!rg_d) @(posedge clk);
        sponge_hash(D_G, 100, 8, got);
        if (got[511:0] !== dg) begin $display("MISMATCH H_G: got %h exp %h", got, dg); errors++; end

        // ---- Test 3: H_H  SHA3-256 rate136 MULTI block (200 bytes, dom 0x01) ---
        gen_msg(200, 8'h01);
        for (i=0;i<200;i++) mh[8*i +: 8] = gmsg[i];
        @(posedge clk); rh_s=1; @(posedge clk); rh_s=0; while(!rh_d) @(posedge clk);
        sponge_hash(D_H, 200, 4, got);
        if (got[255:0] !== dh) begin $display("MISMATCH H_H: got %h exp %h", got[255:0], dh); errors++; end

        // ---- Test 4: X_SHAKE vs hqc_xof, 40 words (crosses permute boundary) ---
        for (i=0;i<4;i++) xseed[64*i +: 64] = {$random,$random};
        // sponge message = 32 seed bytes + 0x01 domain
        for (i=0;i<32;i++) gmsg[i] = xseed[8*i +: 8];
        gmsg[32] = 8'h01;
        for (i=33;i<MAXL*8;i++) gmsg[i]=8'h00;
        for (i=0;i<MAXL;i++) begin mbank[i]=64'h0; for (w=0;w<8;w++) mbank[i][8*w +: 8]=gmsg[8*i+w]; end
        // start both
        @(posedge clk); xo_init=1; sp_dom=D_SHAKE; sp_mlen=16'd33; sp_start=1;
        @(posedge clk); xo_init=0; sp_start=0;
        while(!sp_done) @(posedge clk);           // sponge ready to squeeze
        while(!xo_v) @(posedge clk);              // xof ready
        for (w=0; w<40; w++) begin
            sw = sp_sqlane; xw = xo_word;
            if (sw !== xw) begin $display("MISMATCH SHAKE word %0d: got %h exp %h", w, sw, xw); errors++; end
            sp_sqnext=1; xo_ack=1; @(posedge clk); sp_sqnext=0; xo_ack=0;
            while(!sp_sqv || !xo_v) @(posedge clk);
        end

        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (sponge)");
        else begin $display("MISMATCH: %0d (sponge)", errors); $fatal(1); end
        $finish;
    end
endmodule
