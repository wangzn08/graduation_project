`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// tb_sampler_idx : EQUIVALENCE TB for the unified hqc_sampler_idx over the shared
// sponge. The DUT is wired to ONE hqc_sponge (the top-owned single sponge). Its
// outputs are compared BIT-EXACT against the golden stacked samplers
// (hqc_sample2 #(.NROUNDS(2)) and hqc_sample3), which embed their own hqc_xof.
//   Test A (SUPPORT1, stype=0): s0==y, s1==x        vs hqc_sample2(seed)
//   Test B (SUPPORT2, stype=1): s0==r2, s1==e, s2==r1 vs hqc_sample3(theta)
// -----------------------------------------------------------------------------
module tb_sampler_idx;
    localparam int N=17669, MAX_W=75, LOGN=15, OMEGA=66, W_R=75, W_E=75;

    logic clk=0; always #5 clk=~clk;
    logic rst_n;
    integer errors=0, i, cyc;

    // ---- DUT control / outputs -----------------------------------------------
    logic                  si_start, si_done;
    logic [0:0]            si_stype;
    logic [255:0]          si_seed;
    logic [MAX_W*LOGN-1:0] s0_idx_flat, s1_idx_flat, s2_idx_flat;

    // ---- DUT <-> shared sponge handshake nets --------------------------------
    logic                  sp_start, sp_sq_valid, sp_sq_next, sp_busy, sp_done;
    logic [2:0]            sp_domain;
    logic [15:0]           sp_msglen;
    logic [9:0]            sp_msg_addr;
    logic [63:0]           sp_msg_lane, sp_sq_lane;

    hqc_sampler_idx #(.N(N), .MAX_W(MAX_W), .LOGN(LOGN), .OMEGA(OMEGA), .W_R(W_R), .W_E(W_E)) dut (
        .clk, .rst_n, .start(si_start), .stype(si_stype), .seed(si_seed),
        .sp_start(sp_start), .sp_domain(sp_domain), .sp_msglen(sp_msglen),
        .sp_msg_addr(sp_msg_addr), .sp_msg_lane(sp_msg_lane),
        .sp_sq_valid(sp_sq_valid), .sp_sq_lane(sp_sq_lane), .sp_sq_next(sp_sq_next),
        .sp_busy(sp_busy), .sp_done(sp_done),
        .s0_idx_flat(s0_idx_flat), .s1_idx_flat(s1_idx_flat), .s2_idx_flat(s2_idx_flat),
        .done(si_done)
    );

    // ---- the ONE shared sponge (top-owned) -----------------------------------
    hqc_sponge #(.MAX_MSG_LANES(640)) u_sp (
        .clk, .rst_n, .start(sp_start), .domain(sp_domain), .msg_len_bytes(sp_msglen),
        .msg_rd_addr(sp_msg_addr), .msg_rd_lane(sp_msg_lane),
        .sq_valid(sp_sq_valid), .sq_lane(sp_sq_lane), .sq_next(sp_sq_next),
        .busy(sp_busy), .done(sp_done)
    );

    // ---- golden references (embed their own hqc_xof) -------------------------
    logic                  r2_start, r2_done;
    logic [255:0]          ref_seed;
    logic [MAX_W*LOGN-1:0] ry, rx;
    hqc_sample2 #(.N(N), .OMEGA(OMEGA), .LOGN(LOGN), .MAX_W(MAX_W), .NROUNDS(2)) ref2 (
        .clk, .rst_n, .start(r2_start), .seed(ref_seed),
        .y_idx_flat(ry), .x_idx_flat(rx), .done(r2_done));

    logic                  r3_start, r3_done;
    logic [255:0]          ref_theta;
    logic [MAX_W*LOGN-1:0] rr2, re, rr1;
    hqc_sample3 #(.N(N), .MAX_W(MAX_W), .LOGN(LOGN), .W_R(W_R), .W_E(W_E)) ref3 (
        .clk, .rst_n, .start(r3_start), .theta(ref_theta),
        .r2_idx_flat(rr2), .e_idx_flat(re), .r1_idx_flat(rr1), .done(r3_done));

    // ---- sticky done latches (cleared by each unit's own start) --------------
    logic si_done_lat, r2_done_lat, r3_done_lat;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) si_done_lat <= 1'b0;
        else if (si_start) si_done_lat <= 1'b0;
        else if (si_done)  si_done_lat <= 1'b1;
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) r2_done_lat <= 1'b0;
        else if (r2_start) r2_done_lat <= 1'b0;
        else if (r2_done)  r2_done_lat <= 1'b1;
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) r3_done_lat <= 1'b0;
        else if (r3_start) r3_done_lat <= 1'b0;
        else if (r3_done)  r3_done_lat <= 1'b1;
    end

    logic [255:0] seedA, seedB;

    initial begin
        rst_n=0; si_start=0; r2_start=0; r3_start=0; si_stype=0; si_seed='0; ref_seed='0; ref_theta='0;
        repeat(4) @(posedge clk); rst_n=1; @(posedge clk);

        // ===================== Test A : SUPPORT1 (stype=0) ====================
        for (i=0;i<8;i++) seedA[32*i +: 32] = $random;
        si_seed = seedA; si_stype = 1'b0; ref_seed = seedA;
        @(posedge clk); si_start=1; r2_start=1; @(posedge clk); si_start=0; r2_start=0;
        cyc=0;
        while (!(si_done_lat && r2_done_lat)) begin
            @(posedge clk); cyc=cyc+1;
            if (cyc>200000) begin $display("MISMATCH timeout (SUPPORT1)"); $fatal(1); end
        end
        if (s0_idx_flat !== ry) begin $display("MISMATCH SUPPORT1 s0(y): got %h exp %h", s0_idx_flat, ry); errors++; end
        if (s1_idx_flat !== rx) begin $display("MISMATCH SUPPORT1 s1(x): got %h exp %h", s1_idx_flat, rx); errors++; end

        // ===================== Test B : SUPPORT2 (stype=1) ====================
        for (i=0;i<8;i++) seedB[32*i +: 32] = $random;
        si_seed = seedB; si_stype = 1'b1; ref_theta = seedB;
        @(posedge clk); si_start=1; r3_start=1; @(posedge clk); si_start=0; r3_start=0;
        cyc=0;
        while (!(si_done_lat && r3_done_lat)) begin
            @(posedge clk); cyc=cyc+1;
            if (cyc>200000) begin $display("MISMATCH timeout (SUPPORT2)"); $fatal(1); end
        end
        if (s0_idx_flat !== rr2) begin $display("MISMATCH SUPPORT2 s0(r2): got %h exp %h", s0_idx_flat, rr2); errors++; end
        if (s1_idx_flat !== re)  begin $display("MISMATCH SUPPORT2 s1(e): got %h exp %h",  s1_idx_flat, re);  errors++; end
        if (s2_idx_flat !== rr1) begin $display("MISMATCH SUPPORT2 s2(r1): got %h exp %h", s2_idx_flat, rr1); errors++; end

        if (errors==0) $display("SIM RESULT: ALL TESTS PASSED  (sampler_idx)");
        else begin $display("MISMATCH: %0d (sampler_idx)", errors); $fatal(1); end
        $finish;
    end
endmodule
