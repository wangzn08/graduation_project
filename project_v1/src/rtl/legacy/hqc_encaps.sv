// -----------------------------------------------------------------------------
// hqc_encaps : full HQC encapsulation (Stage 6b) — first complete KEM operation.
// Composes only already-verified blocks (mirrors C crypto_kem_enc; m/salt as
// inputs instead of from the DRBG):
//   hash_ek = SHA3-256(ek‖0x01)                       (ek = seed_ek ‖ s_bytes)
//   K_theta = SHA3-512(hash_ek‖m‖salt‖0x00) = K(32)‖theta(32)
//   (r2,e,r1) = sample3(theta)
//   h = genh(seed_ek) ; (u,v) = pke_encrypt(h,s,m,r2,r1,e) ; K = K_theta[0:31]
// ek given as seed_ek(32B) + s (dense NWORDS words). Defaults hqc-1.
// -----------------------------------------------------------------------------
module hqc_encaps #(
    parameter int N=17669, parameter int NWORDS=277, parameter int MAX_W=75,
    parameter int LOGN=15, parameter int W=64,
    parameter int N1=46, parameter int K=16, parameter int N2=384, parameter int MULT=3,
    parameter int OMEGA_R=75, parameter int OMEGA_E=75,
    parameter int P=1                          // multiplier lanes (perf/area knee = 2)
) (
    input  logic                clk, rst_n, start,
    input  logic [255:0]        seed_ek,
    input  logic [NWORDS*W-1:0] s_flat,
    input  logic [127:0]        m,
    input  logic [127:0]        salt,
    input  logic                hash_ek_pre_valid, // overlap: skip hash_h, use hash_ek_pre
    input  logic [255:0]        hash_ek_pre,
    output logic [NWORDS*W-1:0] u_flat,
    output logic [N1*N2-1:0]    v_flat,
    output logic [255:0]        k_out,
    output logic [255:0]        hash_ek_out,   // = hash_h(ek); reused by decaps hash_j
    output logic                busy, done
);
    localparam int SB    = 2209;              // VEC_N_SIZE_BYTES
    localparam int HH_MB = 32 + SB + 1;       // ek(2241) + domain = 2242
    localparam int HG_MB = 65;

    typedef enum logic [3:0] {G_IDLE,G_HH,G_HG,G_XW,G_HCAP,G_WS3,G_CLR,G_SC,G_ENC,G_DONE} st_t;
    st_t state;

    // ---- hash_h : SHA3-256(seed_ek ‖ s_bytes(2209) ‖ 0x01) ----
    logic [HH_MB*8-1:0] hh_msg;
    assign hh_msg = {8'h01, s_flat[SB*8-1:0], seed_ek};
    logic hh_start, hh_done; logic [255:0] hh_digest;
    hqc_sha3_hash #(.RATE(136),.OUTLEN(32),.MSGBYTES(HH_MB)) u_hh (
        .clk,.rst_n,.start(hh_start),.msg_flat(hh_msg),.msg_len(HH_MB[$clog2(HH_MB+1)-1:0]),
        .digest(hh_digest),.busy(),.done(hh_done));
    logic [255:0] hash_ek;
    assign hash_ek = hash_ek_pre_valid ? hash_ek_pre : hh_digest;  // overlap: use precomputed ek
    assign hash_ek_out = hash_ek;

    // ---- hash_g : SHA3-512(hash_ek ‖ m ‖ salt ‖ 0x00) ----
    logic [HG_MB*8-1:0] hg_msg;
    assign hg_msg = {8'h00, salt, m, hash_ek};
    logic hg_start, hg_done; logic [511:0] k_theta;
    hqc_sha3_hash #(.RATE(72),.OUTLEN(64),.MSGBYTES(HG_MB)) u_hg (
        .clk,.rst_n,.start(hg_start),.msg_flat(hg_msg),.msg_len(HG_MB[$clog2(HG_MB+1)-1:0]),
        .digest(k_theta),.busy(),.done(hg_done));
    assign k_out = k_theta[255:0];

    // ---- sample3(theta) ----
    logic s3_start, s3_done;
    logic [MAX_W*LOGN-1:0] r2_idx, e_idx, r1_idx;
    hqc_sample3 #(.N(N),.MAX_W(MAX_W),.LOGN(LOGN),.W_R(OMEGA_R),.W_E(OMEGA_E)) u_s3 (
        .clk,.rst_n,.start(s3_start),.theta(k_theta[511:256]),
        .r2_idx_flat(r2_idx),.e_idx_flat(e_idx),.r1_idx_flat(r1_idx),.done(s3_done));

    // ---- genh : xof(seed_ek) -> dense h ----
    logic xh_init, xh_valid, xh_ack, xh_busy; logic [63:0] xh_word;
    hqc_xof u_xh (.clk,.rst_n,.init(xh_init),.seed(seed_ek),
                  .word_out(xh_word),.word_valid(xh_valid),.word_ack(xh_ack),.busy(xh_busy));
    logic [W-1:0] h_mem [0:NWORDS-1];
    logic [$clog2(NWORDS+1)-1:0] hc;
    logic [NWORDS*W-1:0] h_flat;
    genvar gw;
    generate for (gw=0; gw<NWORDS; gw++)
        assign h_flat[64*gw +: 64] = (gw==NWORDS-1) ? (h_mem[gw] & 64'h1f) : h_mem[gw];
    endgenerate
    assign xh_ack = (state==G_HCAP) && xh_valid;

    // ---- index -> dense scatter for r1, e ----
    logic [NWORDS*W-1:0] r1_dense, e_dense;
    logic [$clog2(MAX_W+1)-1:0] sc;
    logic [LOGN-1:0] r1_i, e_i;
    assign r1_i = r1_idx[sc*LOGN +: LOGN];
    assign e_i  = e_idx [sc*LOGN +: LOGN];

    // ---- pke_encrypt ----
    logic en_start, en_done;
    hqc_pke_encrypt #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),
                      .N1(N1),.K(K),.N2(N2),.MULT(MULT),.P(P)) u_en (
        .clk,.rst_n,.start(en_start),.r2_idx_flat(r2_idx),.r2_weight(OMEGA_R[$clog2(MAX_W+1)-1:0]),
        .h_flat(h_flat),.s_flat(s_flat),.r1_flat(r1_dense),.e_flat(e_dense),
        .m_flat(m[K*8-1:0]),.u_flat(u_flat),.v_flat(v_flat),.busy(),.done(en_done));

    assign busy = (state!=G_IDLE) && (state!=G_DONE);
    assign done = (state==G_DONE);

    logic s3_done_lat;                 // sample3 finishes concurrently (1-cyc pulse) -> latch it
    integer k_;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin state<=G_IDLE; hh_start<=0; hg_start<=0; s3_start<=0; xh_init<=0; en_start<=0; s3_done_lat<=0; end
        else begin
            hh_start<=0; hg_start<=0; s3_start<=0; xh_init<=0; en_start<=0;
            if (s3_done) s3_done_lat <= 1'b1;
            unique case (state)
                G_IDLE: if (start) begin
                            if (hash_ek_pre_valid) begin hg_start<=1; state<=G_HG; end // skip hash_h
                            else begin hh_start<=1; state<=G_HH; end
                        end
                G_HH:   if (hh_done) begin hg_start<=1; state<=G_HG; end
                G_HG:   if (hg_done) begin s3_start<=1; xh_init<=1; hc<=0; s3_done_lat<=0; state<=G_XW; end
                G_XW:   if (xh_valid) state<=G_HCAP;
                G_HCAP: if (xh_valid) begin
                            h_mem[hc] <= xh_word;
                            if (hc==NWORDS-1) state<=G_WS3; else hc<=hc+1;
                        end
                G_WS3:  if (s3_done_lat) begin sc<=0; state<=G_CLR; end
                G_CLR:  begin
                            for (k_=0;k_<NWORDS;k_++) begin r1_dense[64*k_+:64]<='0; e_dense[64*k_+:64]<='0; end
                            state<=G_SC;
                        end
                G_SC:   begin
                            r1_dense[ {r1_i[LOGN-1:6],6'b0} +: 64 ] <= r1_dense[ {r1_i[LOGN-1:6],6'b0} +: 64 ] | (64'd1 << r1_i[5:0]);
                            e_dense [ {e_i [LOGN-1:6],6'b0} +: 64 ] <= e_dense [ {e_i [LOGN-1:6],6'b0} +: 64 ] | (64'd1 << e_i[5:0]);
                            if (sc==OMEGA_R-1) begin en_start<=1; state<=G_ENC; end
                            else sc<=sc+1;
                        end
                G_ENC:  if (en_done) state<=G_DONE;
                G_DONE: state<=G_IDLE;
                default: state<=G_IDLE;
            endcase
        end
    end
endmodule
