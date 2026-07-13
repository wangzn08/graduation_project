// -----------------------------------------------------------------------------
// hqc_keygen : full HQC PKE key generation (mirrors C hqc_pke_keygen):
//   (seed_dk‖seed_ek) = hash_i(seed) = SHA3-512(seed‖0x02)
//   (y,x) = sample2(seed_dk)            [support1 rejection, weight OMEGA]
//   h     = genh(seed_ek)               [SHAKE256 xof -> dense]
//   s     = x + y*h                     [pke_keygen]
//   ek = seed_ek ‖ s   ;  dk = seed_dk
// Composes only already-verified blocks. Defaults hqc-1.
// -----------------------------------------------------------------------------
module hqc_keygen #(
    parameter int N=17669, parameter int NWORDS=277, parameter int MAX_W=75,
    parameter int LOGN=15, parameter int W=64, parameter int OMEGA=66,
    parameter int P=1                          // multiplier lanes (perf/area knee = 2)
) (
    input  logic                clk, rst_n, start,
    input  logic [255:0]        seed,
    output logic [255:0]        seed_ek,
    output logic [NWORDS*W-1:0] s_flat,
    output logic [255:0]        seed_dk,
    output logic                busy, done
);
    localparam int HI_MB = 33;                  // seed(32) + domain(1)

    typedef enum logic [3:0] {K_IDLE,K_HI,K_XW,K_HCAP,K_WS2,K_CLR,K_SC,K_KG,K_DONE} st_t;
    st_t state;

    // ---- hash_i : SHA3-512(seed ‖ 0x02) ----
    logic [HI_MB*8-1:0] hi_msg;
    assign hi_msg = {8'h02, seed};
    logic hi_start, hi_done; logic [511:0] k_seed;
    hqc_sha3_hash #(.RATE(72),.OUTLEN(64),.MSGBYTES(HI_MB)) u_hi (
        .clk,.rst_n,.start(hi_start),.msg_flat(hi_msg),.msg_len(HI_MB[$clog2(HI_MB+1)-1:0]),
        .digest(k_seed),.busy(),.done(hi_done));
    assign seed_dk = k_seed[255:0];
    assign seed_ek = k_seed[511:256];

    // ---- sample2(seed_dk) -> y,x indices (support1) ----
    logic s2_start, s2_done, s2_done_lat;
    logic [MAX_W*LOGN-1:0] y_idx, x_idx;
    hqc_sample2 #(.N(N),.OMEGA(OMEGA),.LOGN(LOGN),.MAX_W(MAX_W)) u_s2 (
        .clk,.rst_n,.start(s2_start),.seed(seed_dk),
        .y_idx_flat(y_idx),.x_idx_flat(x_idx),.done(s2_done));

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
    assign xh_ack = (state==K_HCAP) && xh_valid;

    // ---- index -> dense scatter for x ----
    logic [NWORDS*W-1:0] x_dense;
    logic [$clog2(MAX_W+1)-1:0] sc;
    logic [LOGN-1:0] x_i;
    assign x_i = x_idx[sc*LOGN +: LOGN];

    // ---- pke_keygen : s = x + y*h ----
    logic kg_start, kg_done;
    hqc_pke_keygen #(.N(N),.NWORDS(NWORDS),.MAX_W(MAX_W),.LOGN(LOGN),.W(W),.P(P)) u_kg (
        .clk,.rst_n,.start(kg_start),.y_idx_flat(y_idx),.y_weight(OMEGA[$clog2(MAX_W+1)-1:0]),
        .x_flat(x_dense),.h_flat(h_flat),.s_flat(s_flat),.busy(),.done(kg_done));

    assign busy = (state!=K_IDLE) && (state!=K_DONE);
    assign done = (state==K_DONE);

    integer k_;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin state<=K_IDLE; hi_start<=0; s2_start<=0; xh_init<=0; kg_start<=0; s2_done_lat<=0; end
        else begin
            hi_start<=0; s2_start<=0; xh_init<=0; kg_start<=0;
            if (s2_done) s2_done_lat <= 1'b1;
            unique case (state)
                K_IDLE: if (start) begin hi_start<=1; state<=K_HI; end
                K_HI:   if (hi_done) begin s2_start<=1; xh_init<=1; hc<=0; s2_done_lat<=0; state<=K_XW; end
                K_XW:   if (xh_valid) state<=K_HCAP;
                K_HCAP: if (xh_valid) begin
                            h_mem[hc] <= xh_word;
                            if (hc==NWORDS-1) state<=K_WS2; else hc<=hc+1;
                        end
                K_WS2:  if (s2_done_lat) begin sc<=0; state<=K_CLR; end
                K_CLR:  begin
                            for (k_=0;k_<NWORDS;k_++) x_dense[64*k_+:64]<='0;
                            state<=K_SC;
                        end
                K_SC:   begin
                            x_dense[ {x_i[LOGN-1:6],6'b0} +: 64 ] <= x_dense[ {x_i[LOGN-1:6],6'b0} +: 64 ] | (64'd1 << x_i[5:0]);
                            if (sc==OMEGA-1) begin kg_start<=1; state<=K_KG; end
                            else sc<=sc+1;
                        end
                K_KG:   if (kg_done) state<=K_DONE;
                K_DONE: state<=K_IDLE;
                default: state<=K_IDLE;
            endcase
        end
    end
endmodule
