// -----------------------------------------------------------------------------
// hqc_decaps : full HQC decapsulation (mirrors C crypto_kem_dec).
//   dk = ek(seed_ek‖s) ‖ seed_dk ‖ sigma ;  ct = u ‖ v ‖ salt
//   y       = sample1(seed_dk)                       [support1, weight OMEGA]
//   m'      = pke_decrypt(y, u, v)                   [code_decode(v ⊕ trunc(u·y))]
//   (u',v',K') = encaps(seed_ek, s, m', salt)        [re-encryption; K'=K_theta'[0:31]]
//   K_bar   = hash_j(hash_ek ‖ sigma ‖ u ‖ v ‖ salt ‖ 0x03)
//   K       = (u==u' & v==v' & salt==salt') ? K' : K_bar       [FO select]
//
// OVERLAP SCHEDULE (cycle-opt): hash_ek = hash_h(seed_ek‖s) and y/m' depend only
// on inputs, so they run CONCURRENTLY. hash_j depends only on inputs+hash_ek (not
// on m' or the re-enc outputs) so it runs CONCURRENTLY with the re-encryption.
// The precomputed hash_ek is fed into the re-encaps (which then skips its own
// hash_h). Bit-exact vs the serial version (verified by tb_decaps).
//   track A: hash_ek -------------------\
//   track B: sample1 -> pke_decrypt ----+-> re-encaps(no hash_h) --\
//   track C:   hash_ek -> hash_j --------------------------------- +-> select
// -----------------------------------------------------------------------------
module hqc_decaps #(
    parameter int N=17669, parameter int NWORDS=277, parameter int MAX_W=75,
    parameter int LOGN=15, parameter int W=64,
    parameter int N1=46, parameter int K=16, parameter int N2=384, parameter int MULT=3,
    parameter int OMEGA=66, parameter int OMEGA_R=75, parameter int OMEGA_E=75,
    parameter int DELTA=15,
    parameter int P=1                          // multiplier lanes (perf/area knee = 2)
) (
    input  logic                clk, rst_n, start,
    // decapsulation key
    input  logic [255:0]        seed_ek,
    input  logic [NWORDS*W-1:0] s_flat,
    input  logic [255:0]        seed_dk,
    input  logic [127:0]        sigma,
    // ciphertext
    input  logic [NWORDS*W-1:0] u_flat,
    input  logic [N1*N2-1:0]    v_flat,
    input  logic [127:0]        salt,
    output logic [255:0]        k_out,
    output logic                busy, done
);
    localparam int VEC_NB  = 2209;            // VEC_N_SIZE_BYTES
    localparam int VEC_VB  = (N1*N2)/8;       // VEC_N1N2_SIZE_BYTES = 2208
    localparam int HJ_MB   = 32 + 16 + VEC_NB + VEC_VB + 16 + 1;   // 4482
    localparam int SB      = 2209;            // s bytes folded into ek
    localparam int HH_MB   = 32 + SB + 1;     // 2242 (ek ‖ 0x01)

    // ---- hash_ek = hash_h(seed_ek ‖ s ‖ 0x01), precomputed concurrently ----
    logic [HH_MB*8-1:0] hh_msg;
    assign hh_msg = {8'h01, s_flat[SB*8-1:0], seed_ek};
    logic hh_start, hh_done; logic [255:0] hash_ek_pre;
    hqc_sha3_hash #(.RATE(136),.OUTLEN(32),.MSGBYTES(HH_MB)) u_hh (
        .clk,.rst_n,.start(hh_start),.msg_flat(hh_msg),.msg_len(HH_MB[$clog2(HH_MB+1)-1:0]),
        .digest(hash_ek_pre),.busy(),.done(hh_done));

    // ---- y = sample1(seed_dk) ----
    logic s1_start, s1_done;
    logic [MAX_W*LOGN-1:0] y_idx;
    hqc_sample2 #(.N(N),.OMEGA(OMEGA),.LOGN(LOGN),.MAX_W(MAX_W),.NROUNDS(1)) u_s1 (
        .clk,.rst_n,.start(s1_start),.seed(seed_dk),
        .y_idx_flat(y_idx),.x_idx_flat(),.done(s1_done));

    // ---- m' = pke_decrypt(y, u, v) ----
    logic dec_start, dec_done;
    logic [K*8-1:0] m_dec;
    hqc_pke_decrypt #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),
                      .N1(N1),.K(K),.N2(N2),.MULT(MULT),.DELTA(DELTA),.P(P)) u_dec (
        .clk,.rst_n,.start(dec_start),.y_idx_flat(y_idx),.y_weight(OMEGA[$clog2(MAX_W+1)-1:0]),
        .u_flat(u_flat),.v_flat(v_flat),.m_flat(m_dec),.busy(),.done(dec_done));

    // ---- (u',v',K') = encaps(seed_ek, s, m', salt) with precomputed hash_ek ----
    logic re_start, re_done; logic ek_valid; logic [255:0] hash_ek_lat;
    logic [NWORDS*W-1:0] up_flat; logic [N1*N2-1:0] vp_flat; logic [255:0] k_prime;
    hqc_encaps #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),
                 .N1(N1),.K(K),.N2(N2),.MULT(MULT),.OMEGA_R(OMEGA_R),.OMEGA_E(OMEGA_E),.P(P)) u_re (
        .clk,.rst_n,.start(re_start),.seed_ek(seed_ek),.s_flat(s_flat),.m(m_dec),.salt(salt),
        .hash_ek_pre_valid(ek_valid),.hash_ek_pre(hash_ek_lat),
        .u_flat(up_flat),.v_flat(vp_flat),.k_out(k_prime),.hash_ek_out(),.busy(),.done(re_done));

    // ---- K_bar = hash_j(hash_ek ‖ sigma ‖ u ‖ v ‖ salt ‖ 0x03) ----
    logic [HJ_MB*8-1:0] hj_msg;
    assign hj_msg = {8'h03, salt, v_flat[VEC_VB*8-1:0], u_flat[VEC_NB*8-1:0], sigma, hash_ek_lat};
    logic hj_start, hj_done; logic [255:0] k_bar;
    hqc_sha3_hash #(.RATE(136),.OUTLEN(32),.MSGBYTES(HJ_MB)) u_hj (
        .clk,.rst_n,.start(hj_start),.msg_flat(hj_msg),.msg_len(HJ_MB[$clog2(HJ_MB+1)-1:0]),
        .digest(k_bar),.busy(),.done(hj_done));

    // ---- FO select ----
    logic [255:0] K_sel;
    hqc_fo_select #(.NU(NWORDS),.NV((N1*N2)/W),.W(W),.SS(32)) u_fo (
        .decrypt_ok(1'b1),
        .u(u_flat),.u_p(up_flat),.v(v_flat),.v_p(vp_flat),
        .salt(salt),.salt_p(salt),.k_prime(k_prime),.k_bar(k_bar),
        .K(K_sel),.match());

    // ---- concurrent control ----
    typedef enum logic [1:0] {D_IDLE, D_RUN, D_DONE} st_t;
    st_t state;
    logic dec_l, hh_l, re_l, hj_l, re_started;
    assign busy = (state == D_RUN);
    assign done = (state == D_DONE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state<=D_IDLE; s1_start<=0; hh_start<=0; dec_start<=0; re_start<=0; hj_start<=0;
            ek_valid<=0; dec_l<=0; hh_l<=0; re_l<=0; hj_l<=0; re_started<=0; k_out<='0;
        end else begin
            s1_start<=0; hh_start<=0; dec_start<=0; re_start<=0; hj_start<=0;
            unique case (state)
                D_IDLE: if (start) begin
                    s1_start<=1; hh_start<=1;                       // tracks A & B kick off together
                    dec_l<=0; hh_l<=0; re_l<=0; hj_l<=0; re_started<=0; ek_valid<=0;
                    state<=D_RUN;
                end
                D_RUN: begin
                    if (s1_done) dec_start<=1;                      // y ready -> decrypt
                    if (hh_done) begin                             // hash_ek ready -> latch + start hash_j
                        hash_ek_lat<=hash_ek_pre; ek_valid<=1; hh_l<=1; hj_start<=1;
                    end
                    if (dec_done) dec_l<=1;
                    if (dec_l && hh_l && !re_started) begin         // m' AND hash_ek ready -> re-encrypt
                        re_start<=1; re_started<=1;
                    end
                    if (re_done) re_l<=1;
                    if (hj_done) hj_l<=1;
                    if (re_l && hj_l) begin k_out<=K_sel; state<=D_DONE; end
                end
                D_DONE: state<=D_IDLE;
                default: state<=D_IDLE;
            endcase
        end
    end
endmodule
