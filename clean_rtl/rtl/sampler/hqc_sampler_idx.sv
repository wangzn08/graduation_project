// -----------------------------------------------------------------------------
// hqc_sampler_idx : unified fixed-weight sampler-index unit that drives a SHARED
// sponge (top-owned hqc_sponge) instead of an embedded Keccak/XOF.
//
// Collapses the two stacked samplers (each of which embedded its OWN hqc_xof/
// Keccak) into one block that reuses the VERIFIED sampling FSMs (copied verbatim
// into hqc_sample2_core / hqc_sample3_core) and takes its randomness from the
// single shared sponge via the exposed handshake below.
//
//   stype = 0 (SUPPORT1): run sample2_core #(.NROUNDS(2))  -> s0=y, s1=x
//   stype = 1 (SUPPORT2): run sample3_core                 -> s0=r2, s1=e, s2=r1
//
// The shared sponge in SHAKE mode (domain X_SHAKE=4) produces a 64-bit word
// stream BIT-IDENTICAL to hqc_xof(seed) (proven in tb_sponge Test 4). The xof
// handshake maps 1:1 onto the sponge squeeze:
//   word_valid<->sq_valid, word_out<->sq_lane, word_ack<->sq_next,
//   init(seed)<->start(domain=X_SHAKE, msg = 32 seed bytes + 0x01 domain byte,
//                      msg_len_bytes=33).
// This module owns the tiny 5-lane seed->message buffer the sponge reads (lanes
// 0-3 = seed words, lane 4 byte0 = 0x01) and exposes ONLY the sponge control +
// squeeze handshake. The TOP owns the single hqc_sponge instance.
//
// No Keccak / hqc_xof is instantiated here: randomness is entirely the shared
// sponge supplied through the exposed ports.
// -----------------------------------------------------------------------------
module hqc_sampler_idx #(
    parameter int N      = 17669,
    parameter int MAX_W  = 75,
    parameter int LOGN   = 15,
    parameter int OMEGA  = 66,
    parameter int W_R    = 75,
    parameter int W_E    = 75
) (
    input  logic                  clk, rst_n, start,
    input  logic [0:0]            stype,         // 0 = SUPPORT1, 1 = SUPPORT2
    input  logic [255:0]          seed,          // seed_dk (support1) / theta (support2)
    // ---- exposed shared-sponge handshake (the TOP owns the hqc_sponge) -------
    output logic                  sp_start,
    output logic [2:0]            sp_domain,
    output logic [15:0]           sp_msglen,
    input  logic [9:0]            sp_msg_addr,   // sponge msg_rd_addr  -> wrapper
    output logic [63:0]           sp_msg_lane,   // wrapper -> sponge msg_rd_lane
    input  logic                  sp_sq_valid,
    input  logic [63:0]           sp_sq_lane,
    output logic                  sp_sq_next,
    input  logic                  sp_busy,
    input  logic                  sp_done,
    // ---- index outputs -------------------------------------------------------
    output logic [MAX_W*LOGN-1:0] s0_idx_flat,   // y  / r2
    output logic [MAX_W*LOGN-1:0] s1_idx_flat,   // x  / e
    output logic [MAX_W*LOGN-1:0] s2_idx_flat,   //    / r1
    output logic                  done
);
    localparam logic [2:0] X_SHAKE = 3'd4;

    // ---- latched selection + seed (the small seed->message buffer source) ----
    logic         active_q;            // 0 = support1 (sample2_core), 1 = support2
    logic [255:0] seed_q;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin active_q <= 1'b0; seed_q <= '0; end
        else if (start) begin active_q <= stype[0]; seed_q <= seed; end
    end

    // ---- per-core start (only the selected core starts; keyed on live stype) --
    logic c2_start, c3_start;
    assign c2_start = start & ~stype[0];
    assign c3_start = start &  stype[0];

    // ---- 5-lane seed -> SHAKE message for the shared sponge ------------------
    // lanes 0-3 = seed words; lane 4 byte0 = 0x01 (HQC SHAKE domain), msg_len=33.
    always_comb begin
        case (sp_msg_addr)
            10'd0:   sp_msg_lane = seed_q[63:0];
            10'd1:   sp_msg_lane = seed_q[127:64];
            10'd2:   sp_msg_lane = seed_q[191:128];
            10'd3:   sp_msg_lane = seed_q[255:192];
            10'd4:   sp_msg_lane = 64'h0000_0000_0000_0001;
            default: sp_msg_lane = 64'd0;
        endcase
    end
    assign sp_domain = X_SHAKE;
    assign sp_msglen = 16'd33;

    // ---- support1 core (sample2) : y, x --------------------------------------
    logic                  c2_xinit, c2_wack, c2_done;
    logic [MAX_W*LOGN-1:0] c2_y, c2_x;
    hqc_sample2_core #(.N(N), .OMEGA(OMEGA), .LOGN(LOGN), .MAX_W(MAX_W), .NROUNDS(2)) u_s1 (
        .clk, .rst_n, .start(c2_start),
        .y_idx_flat(c2_y), .x_idx_flat(c2_x), .done(c2_done),
        .xinit (c2_xinit),
        .wword (sp_sq_lane),
        .wvalid(sp_sq_valid & ~active_q),   // stream only to the active core
        .wack  (c2_wack),
        .xbusy (sp_busy)
    );

    // ---- support2 core (sample3) : r2, e, r1 ---------------------------------
    logic                  c3_xinit, c3_wack, c3_done;
    logic [MAX_W*LOGN-1:0] c3_r2, c3_e, c3_r1;
    hqc_sample3_core #(.N(N), .MAX_W(MAX_W), .LOGN(LOGN), .W_R(W_R), .W_E(W_E)) u_s2 (
        .clk, .rst_n, .start(c3_start),
        .r2_idx_flat(c3_r2), .e_idx_flat(c3_e), .r1_idx_flat(c3_r1), .done(c3_done),
        .xinit (c3_xinit),
        .wword (sp_sq_lane),
        .wvalid(sp_sq_valid & active_q),    // stream only to the active core
        .wack  (c3_wack),
        .xbusy (sp_busy)
    );

    // ---- sponge control: active core's xof handshake bridged to the sponge ---
    assign sp_start   = c2_xinit | c3_xinit;   // only the active core pulses xinit
    assign sp_sq_next = c2_wack  | c3_wack;     // inactive core's wack is 0 (wvalid=0)

    // ---- outputs / done : steered by the latched selection -------------------
    assign done        = c2_done | c3_done;
    assign s0_idx_flat = active_q ? c3_r2 : c2_y;
    assign s1_idx_flat = active_q ? c3_e  : c2_x;
    assign s2_idx_flat = active_q ? c3_r1 : '0;
endmodule
