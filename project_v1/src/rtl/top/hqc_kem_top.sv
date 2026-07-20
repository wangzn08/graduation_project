// -----------------------------------------------------------------------------
// hqc_kem_top : unified HQC KEM engine with a `mode` selector and ONE shared copy
// of every heavy resource -- a single hqc_sponge (Keccak), a single P-lane
// hqc_sparse_mul_p, a single hqc_kem_mem vector store, a single hqc_sampler_idx,
// and a single hqc_code_encode -- all driven by an inline mode-FSM. KEYGEN and
// ENCAPS are wired; DECAPS extends the same FSM/resources later.
//
// KEYGEN program (mirrors hqc_keygen.sv, SERIALIZED on the one shared sponge):
//   (seed_dk || seed_ek) = hash_i(seed) = SHA3-512(seed || 0x02)
//   (y,x)                = sample2(seed_dk)
//   h                    = genh(seed_ek)
//   x_dense              = scatter(x)
//   s                    = x + y*h
//
// ENCAPS program (mirrors hqc_encaps.sv + hqc_pke_encrypt.sv, SERIALIZED on the
// one shared sponge / one multiplier / one encoder):
//   hash_ek = SHA3-256(seed_ek || s_bytes(2209) || 0x01)   [big message streamed
//                                                            out of BANK_S]
//   K||theta= SHA3-512(hash_ek || m || salt || 0x00)
//   (r2,e,r1)=sample3(theta)
//   h       = genh(seed_ek)              -> BANK_H
//   code_em = code_encode(m)
//   r1_dense= scatter(r1) -> BANK_R1 ; e_dense = scatter(e) -> BANK_E
//   u       = r1 + r2*h                  [mul #1: b=BANK_H -> BANK_TMP ; u=r1^tmp]
//   v[i<276]= code_em ^ e ^ trunc(r2*s)  [mul #2: b=BANK_S -> BANK_TMP2]
//   K       = K_theta[255:0]
//
// Resource sharing trick: dense operands / results are NAMED BANKS in hqc_kem_mem;
// the multiplier b (read) / o (write) ports are aliased onto those banks
// (b_bank_sel/o_bank_sel) per the running multiply with NO storage duplication.
// The single seq face of the memory does loads, clear/scatter, the big-message
// hash_h read, and the multi-operand combines. The single sponge is arbitrated
// between the sampler (which owns the handshake while sampling) and this top.
// -----------------------------------------------------------------------------
module hqc_kem_top import hqc_kem_pkg::*; #(
    parameter int VARIANT = 1,
    parameter int N       = 17669,
    parameter int NWORDS  = 277,
    parameter int MAX_W   = 75,
    parameter int LOGN    = 15,
    parameter int W       = 64,
    parameter int OMEGA   = 66,
    parameter int N1      = 46,
    parameter int K       = 16,
    parameter int N2      = 384,
    parameter int MULT    = 3,
    parameter int DELTA   = 15,
    parameter int OMEGA_R = 75,
    parameter int OMEGA_E = 75,
    parameter int P       = 8
) (
    input  logic                clk, rst_n, start,
    input  mode_e               mode,
    input  logic [255:0]        seed,        // KEYGEN input
    input  logic [255:0]        seed_ek_in,  // ENCAPS input  (= seed_ek of the ek)
    input  logic [127:0]        m_in,        // ENCAPS input  (message)
    input  logic [127:0]        salt_in,     // ENCAPS input salt
    input  logic [255:0]        seed_dk_in,  // DECAPS input  (seed_dk of the dk)
    input  logic [127:0]        sigma_in,    // DECAPS input  (sigma of the dk)
    // ---- semantic input streams (active only while busy==0) -----------------
    input  logic [63:0]         key_data,    // serialized public-key vector s
    input  logic                key_valid,
    output logic                key_ready,
    input  logic                key_last,
    input  logic [63:0]         ct_data,     // serialized cKEM = u || v || salt
    input  logic                ct_valid,
    output logic                ct_ready,
    input  logic                ct_last,
    output logic [255:0]        seed_ek,     // KEYGEN output
    output logic [255:0]        seed_dk,     // KEYGEN output
    // ---- streamed dense-vector outputs (active only while busy==0) -----------
    input  logic [1:0]          rd_vec,      // read : 0=s(BANK_S) 1=u(BANK_U) 2=v_out(BANK_XD)
    input  logic [9:0]          rd_addr,     // word address
    output logic [63:0]         rd_data,     // registered read data (1-cycle latency)
    output logic                rd_valid,    // high when rd_data is a valid read result
    output logic [255:0]        k_out,       // ENCAPS output shared key K
    output logic                busy, done
);
    // ---- shared bank map (hqc_kem_mem named banks) ---------------------------
    localparam int BANK_H    = 0;   // dense h
    localparam int BANK_TMP  = 1;   // y*h (keygen) / r2*h (encaps)
    localparam int BANK_S    = 2;   // keygen output s / encaps input s
    localparam int BANK_XD   = 3;   // keygen x dense
    localparam int BANK_TMP2 = 4;   // r2*s (encaps)
    localparam int BANK_R1   = 5;   // r1 dense (encaps)
    localparam int BANK_E    = 6;   // e dense  (encaps)
    localparam int BANK_U    = 7;   // decaps ciphertext u (b operand of pke_decrypt mul)
    localparam int BANK_V    = 8;   // decaps ciphertext v (streamed in; FO compare + hash_j + em)
    localparam int BANK_ORIG_U = 9; // immutable decaps ciphertext u for hash_j
    localparam int BANK_ORIG_V = 10;// immutable decaps ciphertext v for hash_j
    localparam int NBANK     = 11;

    localparam int N1N2W = (N1*N2)/W;          // 276 (v words)
    localparam int SB    = 2209;               // VEC_N_SIZE_BYTES
    localparam int VB    = (N1*N2)/8;          // 2208
    localparam int CTB   = SB + VB + 16;        // 4433 serialized cKEM bytes
    localparam int CTW   = (CTB + 7)/8;         // 555 stream words
    localparam int HH_MB = 32 + SB + 1;        // 2242 (hash_h message bytes)
    localparam int HG_MB = 65;                 // hash_g message bytes

    // ---- decaps hash_j message geometry --------------------------------------
    localparam int VEC_NB   = 2209;            // u bytes folded into hash_j
    localparam int VEC_VB   = (N1*N2)/8;       // 2208 (v bytes)
    localparam int HJ_MB    = 32 + 16 + VEC_NB + VEC_VB + 16 + 1; // 4482
    localparam int HJ_NLANE = (HJ_MB + 7) / 8; // 561 (64-bit lanes feeding the sponge)

    localparam int AWB  = $clog2(NWORDS);      // bank word address width
    localparam int AWA  = $clog2(2*NWORDS);    // accumulator address width
    localparam int BSW  = $clog2(NBANK);       // bank-select width (NBANK=9)
    localparam int WGW  = $clog2(MAX_W+1);     // weight width

    // ---- sparse support indices latched from the sampler ---------------------
    // keygen: y/x ; encaps: r2/e/r1.  Declared early: the shared multiplier and
    // the mode-dependent control muxes below reference them.

    // ---- per-op latched state (encaps inputs / hash results) -----------------
    mode_e        op_mode;                        // latched `mode` at start
    logic [255:0] seed_ek_q, hash_ek_q;
    logic [127:0] m_q, salt_q;
    logic [511:0] k_theta_reg;                    // K_theta = K(256) || theta(256)

    // ---- decaps-only latched state ------------------------------------------
    logic [255:0]        seed_dk_q, sigma_q;      // input seed_dk / sigma
    // Before DECAPS starts, the environment streams the received ciphertext into
    // BANK_ORIG_U/V. Those immutable banks feed decrypt, FO compare, hash_j and em;
    // no wide ciphertext latch or dynamic flat-bus selector is instantiated.
    logic [255:0]        hash_ek_reg;             // hash_h(seed_ek||s||0x01)
    logic [255:0]        k_bar_reg;               // implicit-reject key
    logic [255:0]        k_dec_reg;               // FO-selected decaps shared key
    logic [127:0]        ct_salt;                  // salt parsed from cKEM
    logic [55:0]         ct_carry;                 // seven-byte alignment carry
    logic [$clog2(NWORDS)-1:0] key_count;
    logic [$clog2(CTW)-1:0]    ct_count;
    logic                key_loaded, ct_loaded;
    logic                key_fire, ct_fire, start_accept;
    // em = v ^ trunc(u*y) is stored in BANK_XD (a bank) and streamed block-serial
    // into the code decoder (STREAM=1) -- no wide em_dec top register.
    logic [9:0]          cd_em_addr;              // decoder's block-serial em read addr
    logic                reenc;                   // 1 => ENCAPS states run the re-encrypt

    // ---- mode-dependent shared-resource controls -----------------------------
    logic        samp_stype;  logic [255:0] samp_seed;
    logic [WGW-1:0] mul_weight;
    logic idx_re_mux, idx_rvalid;
    logic [2:0] idx_rbank_mux;
    logic [6:0] idx_raddr_mux;
    logic [LOGN-1:0] idx_rdata;
    logic mul_idx_re;
    logic [6:0] mul_idx_addr;

    // ENCAPS, or the decaps re-encrypt (reenc) => SUPPORT2 / theta / r2 / OMEGA_R.
    // decaps pke_decrypt (op_mode==DECAPS, reenc=0) => SUPPORT1 / seed_dk_q / y / OMEGA.
    wire samp_r2 = (op_mode == ENCAPS) || reenc;
    assign samp_stype = samp_r2 ? 1'b1 : 1'b0;
    assign samp_seed  = samp_r2              ? k_theta_reg[511:256] :
                        (op_mode == DECAPS)  ? seed_dk_q            : seed_dk;
    assign mul_weight = samp_r2 ? OMEGA_R[WGW-1:0] : OMEGA[WGW-1:0];

    // =====================================================================
    //  Shared sponge wiring (arbitrated between sampler and this top's FSM)
    // =====================================================================
    logic        sponge_start;
    logic        sponge_msg_synced;   // 1 for hash_h: the s-lanes come from BANK_S (sync read)
    logic [2:0]  sponge_domain;
    logic [15:0] sponge_msglen;
    logic [9:0]  sponge_msg_rd_addr;
    logic [63:0] sponge_msg_lane;
    logic        sponge_sq_valid;
    logic [63:0] sponge_sq_lane;
    logic        sponge_sq_next;
    logic        sponge_busy, sponge_done;

    hqc_sponge u_sponge (
        .clk, .rst_n,
        .start        (sponge_start),
        .domain       (sponge_domain),
        .msg_len_bytes(sponge_msglen),
        .msg_synced   (sponge_msg_synced),
        .msg_rd_addr  (sponge_msg_rd_addr),
        .msg_rd_lane  (sponge_msg_lane),
        .sq_valid     (sponge_sq_valid),
        .sq_lane      (sponge_sq_lane),
        .sq_next      (sponge_sq_next),
        .busy         (sponge_busy),
        .done         (sponge_done)
    );

    // =====================================================================
    //  Shared sampler-idx (owns the sponge handshake while sampling)
    // =====================================================================
    logic                  smp_start, smp_done;
    logic                  smp_sp_start;
    logic [2:0]            smp_sp_domain;
    logic [15:0]           smp_sp_msglen;
    logic [63:0]           smp_sp_msg_lane;
    logic                  smp_sp_sq_next;

    hqc_sampler_idx #(.N(N), .MAX_W(MAX_W), .LOGN(LOGN), .OMEGA(OMEGA),
                      .W_R(OMEGA_R), .W_E(OMEGA_E)) u_sampler (
        .clk, .rst_n,
        .start      (smp_start),
        .stype      (samp_stype),            // keygen: 0 (SUPPORT1) ; encaps: 1 (SUPPORT2)
        .seed       (samp_seed),             // keygen: seed_dk       ; encaps: theta
        .sp_start   (smp_sp_start),
        .sp_domain  (smp_sp_domain),
        .sp_msglen  (smp_sp_msglen),
        .sp_msg_addr(sponge_msg_rd_addr),
        .sp_msg_lane(smp_sp_msg_lane),
        .sp_sq_valid(sponge_sq_valid),
        .sp_sq_lane (sponge_sq_lane),
        .sp_sq_next (smp_sp_sq_next),
        .sp_busy    (sponge_busy),
        .sp_done    (sponge_done),
        .idx_re     (idx_re_mux),
        .idx_rbank  (idx_rbank_mux),
        .idx_raddr  (idx_raddr_mux),
        .idx_rdata  (idx_rdata),
        .idx_rvalid (idx_rvalid),
        .done       (smp_done)
    );

    // =====================================================================
    //  Shared vector memory + shared P-lane multiplier
    // =====================================================================
    logic [P*AWB-1:0] m_b_addr;   logic [P*W-1:0] m_b_rdata;
    logic [P*AWA-1:0] m_acc_addr, m_acc_waddr; logic [P*W-1:0] m_acc_rdata, m_acc_wdata; logic [P-1:0] m_acc_we;
    logic [P*AWB-1:0] m_o_addr;   logic [P*W-1:0] m_o_wdata;   logic [P-1:0] m_o_we;

    logic [BSW-1:0]  b_bank_sel, o_bank_sel;
    logic [BSW-1:0]  seq_bank;
    logic [AWB-1:0]  seq_addr;
    logic            seq_we;
    logic [W-1:0]    seq_wdata, seq_rdata;

    logic            mul_start, mul_busy, mul_done;

    hqc_sparse_mul_p #(.N(N), .NWORDS(NWORDS), .MAX_W(MAX_W), .LOGN(LOGN), .W(W), .P(P)) u_mul (
        .clk, .rst_n,
        .start       (mul_start),
        .weight      (mul_weight),
        .idx_re      (mul_idx_re),
        .idx_addr    (mul_idx_addr),
        .idx_rdata   (idx_rdata),
        .idx_rvalid  (idx_rvalid),
        .b_addr_flat (m_b_addr),
        .b_rdata_flat(m_b_rdata),
        .acc_addr_flat(m_acc_addr),
        .acc_rdata_flat(m_acc_rdata),
        .acc_waddr_flat(m_acc_waddr),
        .acc_we      (m_acc_we),
        .acc_wdata_flat(m_acc_wdata),
        .o_addr_flat (m_o_addr),
        .o_we        (m_o_we),
        .o_wdata_flat(m_o_wdata),
        .busy        (mul_busy),
        .done        (mul_done)
    );

    hqc_kem_mem #(.N(N), .NWORDS(NWORDS), .W(W), .P(P), .NBANK(NBANK)) u_mem (
        .clk, .rst_n,
        .b_addr_flat (m_b_addr),
        .b_rdata_flat(m_b_rdata),
        .acc_addr_flat(m_acc_addr),
        .acc_rdata_flat(m_acc_rdata),
        .acc_waddr_flat(m_acc_waddr),
        .acc_we      (m_acc_we),
        .acc_wdata_flat(m_acc_wdata),
        .o_addr_flat (m_o_addr),
        .o_we        (m_o_we),
        .o_wdata_flat(m_o_wdata),
        .b_bank_sel  (b_bank_sel),
        .o_bank_sel  (o_bank_sel),
        .mul_read_en (mul_busy),
        .seq_bank    (seq_bank),
        .seq_addr    (seq_addr),
        .seq_we      (seq_we),
        .seq_wdata   (seq_wdata),
        .seq_rdata   (seq_rdata)
    );

    // =====================================================================
    //  Shared concatenated-code encoder (encaps code_encode(m))
    // =====================================================================
    logic        ce_start, ce_done;
    logic [63:0] ce_rd_word;          // COMB word-read: code_em word at ac
    logic [9:0]  ac;                  // add/output word counter (declared early:
                                      // referenced by u_ce's em_rd_addr below)
    // COMB=1: word-addressed encoder -- ES_VADD drives ce_rd_addr=ac and reads the
    // one codeword word combinationally. No 17.7k-bit code_em register OR flat
    // expansion + top-level 276:1 word mux (only the addressed block's rm_word).
    hqc_code_encode #(.N1(N1), .K(K), .N2(N2), .MULT(MULT), .COMB(1)) u_ce (
        .clk, .rst_n, .start(ce_start), .msg_flat(m_q[K*8-1:0]),
        .em_flat(), .em_rd_addr(ac), .em_rd_word(ce_rd_word), .busy(), .done(ce_done));

    // =====================================================================
    //  Shared concatenated-code decoder (decaps code_decode(em) -> m')
    // =====================================================================
    logic           cd_start, cd_done;
    logic [K*8-1:0] m_dec_w;
    // STREAM=1: the decoder reads em block-serial from BANK_XD via the seq face
    // (em_addr routed to seq_addr during DS_DEC; em_word = seq_rdata, 1-cyc later).
    hqc_code_decode #(.N1(N1), .K(K), .N2(N2), .MULT(MULT), .DELTA(DELTA), .STREAM(1)) u_cd (
        .clk, .rst_n, .start(cd_start), .em_flat('0),
        .em_addr(cd_em_addr), .em_word(seq_rdata), .msg_flat(m_dec_w),
        .busy(), .done(cd_done));

    // =====================================================================
    //  Mode-FSM
    // =====================================================================
    typedef enum logic [5:0] {
        // keygen
        KS_IDLE, KS_HI_RUN, KS_HI_PULL, KS_SAMP, KS_GENH_RUN, KS_GENH_PULL,
        KS_XCLR, KS_SCAT, KS_MUL, KS_ADD, KS_DONE,
        // encaps
        ES_HH_RUN, ES_HH_PULL, ES_HG_SET, ES_HG_RUN, ES_HG_PULL,
        ES_S3, ES_GENH_RUN, ES_GENH_PULL, ES_CE, ES_R1CLR, ES_R1SCAT,
        ES_ECLR, ES_ESCAT, ES_MUL1, ES_UADD, ES_MUL2, ES_VADD,
        // decaps  (re-encrypt reuses the ES_* states with reenc=1)
        DS_HH_RUN, DS_HH_PULL, DS_SAMPY, DS_MUL,
        DS_EM, DS_DEC, DS_CMP, DS_HJSET, DS_HJ_RUN, DS_HJ_PULL, DS_FO
    } ks_t;
    ks_t state;

    // small <=9-lane (<=72-byte) message buffer for the top's own small hashes
    // (hash_i / genh use 5 lanes ; hash_g uses 9 lanes)
    logic [63:0] msg_buf [0:8];

    logic [3:0]  di;                 // hash squeeze lane index
    logic [9:0]  hc, cc;             // genh / clear word counters (ac above)
    logic [7:0]  sc;                 // scatter index
    logic [1:0]  aph;                // multi-operand add phase
    logic        dec_match;          // FO-compare accumulator (1 = all words equal)
    logic        cmp_vp;             // DS_CMP phase: 0 = u banks, 1 = v banks

    logic [W-1:0] xd_lat, tmp_lat;   // add-combine operand latches
    logic [7:0] hj_u_tail, hj_v_tail, hj_v_prev;
    logic [9:0] hj_addr_q;

    logic seq_sp_start;              // this-top's sponge start pulse (registered)

    // ---- shared sparse-index read arbitration -------------------------------
    // Multiplier always consumes bank0 (y/r2). Scatter consumes bank1 for x/e
    // and bank2 for r1. Operations are sequenced and therefore never contend.
    wire scat_active = (state == KS_SCAT) || (state == ES_R1SCAT) ||
                       (state == ES_ESCAT);
    wire scat_idx_req = scat_active && (aph == 2'd0);
    assign idx_re_mux = mul_idx_re | scat_idx_req;
    assign idx_rbank_mux = mul_idx_re ? 3'd0 :
                           (state == ES_R1SCAT) ? 3'd2 : 3'd1;
    assign idx_raddr_mux = mul_idx_re ? mul_idx_addr : sc[6:0];

    logic [LOGN-1:0] scat_xi;
    logic [AWB-1:0]  scat_word;
    logic [5:0]      scat_bit;
    assign scat_word = scat_xi[LOGN-1:6];
    assign scat_bit  = scat_xi[5:0];

    // ---- hash_h big-message read address (BANK_S word = msg lane - 4) ---------
    logic [9:0] hh_addr_m4;
    logic [AWB-1:0] hh_seq_addr;
    assign hh_addr_m4  = sponge_msg_rd_addr - 10'd4;
    assign hh_seq_addr = (sponge_msg_rd_addr >= 10'd4 && hh_addr_m4 < 10'd277)
                       ? hh_addr_m4[AWB-1:0] : '0;

    // ---- sponge arbitration mux ----------------------------------------------
    wire samp_active = (state == KS_SAMP) || (state == ES_S3) || (state == DS_SAMPY);

    // this-top sponge controls (combinational from state)
    logic [2:0]  seq_sp_domain;
    logic [15:0] seq_sp_msglen;
    logic        seq_sq_next;

    always_comb begin
        unique case (state)
            KS_GENH_RUN, ES_GENH_RUN: seq_sp_domain = 3'(X_SHAKE);
            ES_HH_RUN, DS_HH_RUN:     seq_sp_domain = 3'(H_H);
            ES_HG_RUN:                seq_sp_domain = 3'(H_G);
            DS_HJ_RUN:                seq_sp_domain = 3'(H_J);
            default:                  seq_sp_domain = 3'(H_I);
        endcase
    end
    always_comb begin
        unique case (state)
            ES_HH_RUN, DS_HH_RUN: seq_sp_msglen = 16'(HH_MB);
            ES_HG_RUN:            seq_sp_msglen = 16'(HG_MB);
            DS_HJ_RUN:            seq_sp_msglen = 16'(HJ_MB);
            default:              seq_sp_msglen = 16'd33;
        endcase
    end
    assign seq_sq_next = ((state == KS_HI_PULL)  || (state == KS_GENH_PULL) ||
                         (state == ES_HH_PULL)  || (state == ES_HG_PULL)  ||
                         (state == ES_GENH_PULL) ||
                         (state == DS_HH_PULL)  || (state == DS_HJ_PULL)) && sponge_sq_valid;

    assign sponge_start  = samp_active ? smp_sp_start   : seq_sp_start;
    assign sponge_domain = samp_active ? smp_sp_domain  : seq_sp_domain;
    assign sponge_msglen = samp_active ? smp_sp_msglen  : seq_sp_msglen;
    assign sponge_sq_next= samp_active ? smp_sp_sq_next : seq_sq_next;
    // hash_h streams s from BANK_S (synchronous read) -> tell the sponge to use its
    // 2-cycle synced absorb so the 1-cycle-late seq_rdata lines up. All other calls
    // (sampler seed / msg_buf hashes) are combinational sources -> 0.
    assign sponge_msg_synced = (state == ES_HH_RUN) || (state == DS_HH_RUN);

    // message-lane source for the sponge:
    //   sampling      -> sampler's seed buffer
    //   hash_h        -> seed_ek (lanes 0-3) then BANK_S stream (lanes 4-279) +
    //                    {0x01, s_byte2208} at lane 280
    //   other hashes  -> the small msg_buf (hash_i / genh / hash_g)
    always_comb begin
        if (samp_active)
            sponge_msg_lane = smp_sp_msg_lane;
        else if (state == ES_HH_RUN || state == DS_HH_RUN) begin
            // [BRAM PHASE 1] the sponge consumes one message lane per cycle and
            // cannot tolerate the memory's 1-cycle read latency; the s vector is
            // exactly the s_in input (loaded to BANK_S), so feed it directly.
            if (sponge_msg_rd_addr < 10'd4)
                sponge_msg_lane = seed_ek_q[64*sponge_msg_rd_addr[1:0] +: 64];
            else if (sponge_msg_rd_addr < 10'd280)
                sponge_msg_lane = seq_rdata;                         // BANK_S[addr-4] (synced read)
            else if (sponge_msg_rd_addr == 10'd280)
                sponge_msg_lane = {48'd0, 8'h01, seq_rdata[7:0]};    // last s byte (BANK_S[276]) + domain
            else
                sponge_msg_lane = 64'd0;
        end else if (state == DS_HJ_RUN) begin
            if (sponge_msg_rd_addr < 10'd4)
                sponge_msg_lane = hash_ek_reg[64*sponge_msg_rd_addr[1:0] +: 64];
            else if (sponge_msg_rd_addr < 10'd6)
                sponge_msg_lane = sigma_q[64*(sponge_msg_rd_addr-10'd4) +: 64];
            else if (sponge_msg_rd_addr < 10'd282)
                sponge_msg_lane = seq_rdata;
            else if (sponge_msg_rd_addr == 10'd282)
                sponge_msg_lane = {seq_rdata[55:0], hj_u_tail};
            else if (sponge_msg_rd_addr < 10'd558)
                sponge_msg_lane = {seq_rdata[55:0], hj_v_prev};
            else if (sponge_msg_rd_addr == 10'd558)
                sponge_msg_lane = {salt_q[55:0], hj_v_tail};
            else if (sponge_msg_rd_addr == 10'd559)
                sponge_msg_lane = {salt_q[119:64], salt_q[63:56]};
            else if (sponge_msg_rd_addr == 10'd560)
                sponge_msg_lane = {48'd0, 8'h03, salt_q[127:120]};
            else
                sponge_msg_lane = 64'd0;
        end
        else
            sponge_msg_lane = (sponge_msg_rd_addr < 10'd9)
                            ? msg_buf[sponge_msg_rd_addr[3:0]] : 64'd0;
    end

    // ---- multiplier bank aliasing (per the running multiply) -----------------
    always_comb begin
        b_bank_sel = BSW'(BANK_H);
        o_bank_sel = BSW'(BANK_TMP);
        if (state == ES_MUL2) begin
            b_bank_sel = BSW'(BANK_S);
            o_bank_sel = BSW'(BANK_TMP2);
        end else if (state == DS_MUL) begin
            b_bank_sel = BSW'(BANK_ORIG_U);     // pke_decrypt: y * original u
        end
    end

    // ---- sequencer (single-port) face: combinational from state --------------
    always_comb begin
        seq_bank  = BSW'(BANK_H);
        seq_addr  = '0;
        seq_we    = 1'b0;
        seq_wdata = '0;
        unique case (state)
            // ---- keygen ----
            KS_GENH_PULL: begin
                seq_bank  = BSW'(BANK_H);
                seq_addr  = hc[AWB-1:0];
                seq_we    = sponge_sq_valid;
                seq_wdata = (hc == NWORDS-1) ? (sponge_sq_lane & 64'h1f) : sponge_sq_lane;
            end
            KS_XCLR: begin
                seq_bank  = BSW'(BANK_XD);
                seq_addr  = cc[AWB-1:0];
                seq_we    = 1'b1;
                seq_wdata = '0;
            end
            // scatter RMW split into aph0 (drive read) / aph1 (write) for sync read
            KS_SCAT: begin
                seq_bank  = BSW'(BANK_XD);
                seq_addr  = scat_word;
                seq_we    = (aph == 2'd3);
                seq_wdata = seq_rdata | (64'd1 << scat_bit);
            end
            // aph0 drive BANK_XD read ; aph1 capture xd + drive BANK_TMP read ;
            // aph2 seq_rdata=BANK_TMP -> write BANK_S = xd_lat ^ seq_rdata
            KS_ADD: begin
                unique case (aph)
                    2'd0: begin seq_bank = BSW'(BANK_XD);  seq_addr = ac[AWB-1:0]; end
                    2'd1: begin seq_bank = BSW'(BANK_TMP); seq_addr = ac[AWB-1:0]; end
                    default: begin
                        seq_bank  = BSW'(BANK_S);
                        seq_addr  = ac[AWB-1:0];
                        seq_we    = 1'b1;
                        seq_wdata = xd_lat ^ seq_rdata;
                    end
                endcase
            end
            ES_HH_RUN, DS_HH_RUN: begin
                seq_bank  = BSW'(BANK_S);
                seq_addr  = hh_seq_addr;        // BANK_S word feeding the sponge stream
            end
            DS_EM: begin
                unique case (aph)
                    2'd0: begin seq_bank = BSW'(BANK_ORIG_V); seq_addr = ac[AWB-1:0]; end
                    2'd1: begin seq_bank = BSW'(BANK_TMP); seq_addr = ac[AWB-1:0]; end
                    default: begin
                        seq_bank  = BSW'(BANK_XD);
                        seq_addr  = ac[AWB-1:0];
                        seq_we    = 1'b1;
                        seq_wdata = xd_lat ^ seq_rdata;
                    end
                endcase
            end
            DS_DEC: begin            // decoder streams em block-serial from BANK_XD
                seq_bank = BSW'(BANK_XD);
                seq_addr = cd_em_addr[AWB-1:0];
            end
            ES_GENH_PULL: begin
                seq_bank  = BSW'(BANK_H);
                seq_addr  = hc[AWB-1:0];
                seq_we    = sponge_sq_valid;
                seq_wdata = (hc == NWORDS-1) ? (sponge_sq_lane & 64'h1f) : sponge_sq_lane;
            end
            ES_R1CLR: begin
                seq_bank  = BSW'(BANK_R1);
                seq_addr  = cc[AWB-1:0];
                seq_we    = 1'b1;
                seq_wdata = '0;
            end
            ES_R1SCAT: begin
                seq_bank  = BSW'(BANK_R1);
                seq_addr  = scat_word;
                seq_we    = (aph == 2'd3);
                seq_wdata = seq_rdata | (64'd1 << scat_bit);
            end
            ES_ECLR: begin
                seq_bank  = BSW'(BANK_E);
                seq_addr  = cc[AWB-1:0];
                seq_we    = 1'b1;
                seq_wdata = '0;
            end
            ES_ESCAT: begin
                seq_bank  = BSW'(BANK_E);
                seq_addr  = scat_word;
                seq_we    = (aph == 2'd3);
                seq_wdata = seq_rdata | (64'd1 << scat_bit);
            end
            ES_UADD: begin
                unique case (aph)
                    2'd0:    begin seq_bank = BSW'(BANK_R1);  seq_addr = ac[AWB-1:0]; end
                    2'd1:    begin seq_bank = BSW'(BANK_TMP); seq_addr = ac[AWB-1:0]; end
                    default: begin   // phase 2: u' = R1 ^ TMP -> BANK_U (was u_reg)
                        seq_bank  = BSW'(BANK_U);
                        seq_addr  = ac[AWB-1:0];
                        seq_we    = 1'b1;
                        seq_wdata = xd_lat ^ seq_rdata;      // seq_rdata = BANK_TMP[ac]
                    end
                endcase
            end
            ES_VADD: begin
                unique case (aph)
                    2'd0:    begin seq_bank = BSW'(BANK_E);    seq_addr = ac[AWB-1:0]; end
                    2'd1:    begin seq_bank = BSW'(BANK_TMP2); seq_addr = ac[AWB-1:0]; end
                    default: begin   // phase 2: v' = code_em ^ E ^ TMP2 -> BANK_XD (was v_reg)
                        seq_bank  = BSW'(BANK_XD);
                        seq_addr  = ac[AWB-1:0];
                        seq_we    = 1'b1;
                        seq_wdata = ce_rd_word ^ xd_lat ^ seq_rdata; // ce_rd_word=code_em[ac]; seq_rdata=BANK_TMP2[ac]
                    end
                endcase
            end
            DS_CMP: begin            // stream u'(BANK_U)/v'(BANK_XD) for the FO compare
                if (aph == 2'd0)
                    seq_bank = cmp_vp ? BSW'(BANK_XD) : BSW'(BANK_U);
                else
                    seq_bank = cmp_vp ? BSW'(BANK_ORIG_V) : BSW'(BANK_ORIG_U);
                seq_addr = ac[AWB-1:0];
            end
            DS_HJ_RUN: begin
                if (sponge_msg_rd_addr >= 10'd6 && sponge_msg_rd_addr < 10'd282) begin
                    seq_bank = BSW'(BANK_ORIG_U);
                    seq_addr = AWB'(sponge_msg_rd_addr - 10'd6);
                end else if (sponge_msg_rd_addr >= 10'd282 && sponge_msg_rd_addr < 10'd558) begin
                    seq_bank = BSW'(BANK_ORIG_V);
                    seq_addr = AWB'((sponge_msg_rd_addr == 10'd282) ? 0 :
                                    sponge_msg_rd_addr - 10'd282);
                end
            end
            default: ;
        endcase
        // While idle, semantic inputs and output reads share the seq face.
        // Ciphertext has priority if both input valid signals are asserted.
        if (!busy) begin
            if (ct_fire && ct_count <= 10'd275) begin
                seq_we    = 1'b1;
                seq_bank  = BSW'(BANK_ORIG_U);
                seq_addr  = AWB'(ct_count);
                seq_wdata = ct_data;
            end else if (ct_fire && ct_count == 10'd276) begin
                seq_we    = 1'b1;
                seq_bank  = BSW'(BANK_ORIG_U);
                seq_addr  = AWB'(NWORDS-1);
                seq_wdata = {56'd0, ct_data[7:0]};
            end else if (ct_fire && ct_count >= 10'd277 && ct_count <= 10'd552) begin
                seq_we    = 1'b1;
                seq_bank  = BSW'(BANK_ORIG_V);
                seq_addr  = AWB'(ct_count - 10'd277);
                seq_wdata = {ct_data[7:0], ct_carry};
            end else if (key_fire) begin
                seq_we    = 1'b1;
                seq_bank  = BSW'(BANK_S);
                seq_addr  = AWB'(key_count);
                seq_wdata = (key_count == NWORDS-1) ? {56'd0, key_data[7:0]} : key_data;
            end else begin
                seq_we   = 1'b0;
                seq_bank = (rd_vec == 2'd0) ? BSW'(BANK_S) :
                           (rd_vec == 2'd1) ? BSW'(BANK_U) : BSW'(BANK_XD);
                seq_addr = rd_addr[AWB-1:0];
            end
        end
    end

    // ---- streamed output read (s/u/v now live in banks, not top registers) ----
    // rd_data is the registered bank read; rd_valid tracks the 1-cycle-old read
    // window (reads are honoured only while the engine is idle -- see the seq
    // face override below). No wide s_reg/u_reg/v_reg materialization.
    assign start_accept = (state == KS_IDLE) && start &&
                          ((mode == KEYGEN) ||
                           (mode == ENCAPS && key_loaded) ||
                           (mode == DECAPS && key_loaded && ct_loaded));
    assign ct_ready  = !busy && !start_accept;
    assign key_ready = !busy && !start_accept && !ct_valid;
    assign ct_fire   = ct_valid && ct_ready;
    assign key_fire  = key_valid && key_ready;
    assign rd_data   = seq_rdata;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) rd_valid <= 1'b0;
        else        rd_valid <= !busy && !ct_fire && !key_fire;
    end

    // ---- FO re-encryption check : streamed word-wise equality accumulator -----
    // The re-encrypt writes u' -> BANK_U and v' -> BANK_XD. DS_CMP streams those
    // candidates against BANK_ORIG_U/V into one dec_match flop, avoiding a wide
    // ~17.7k-bit comparator and wide ciphertext output registers.
    // (dec_match / cmp_vp declared up with the FSM counters, above.)

    assign busy  = (state != KS_IDLE) && (state != KS_DONE);
    assign done  = (state == KS_DONE);
    assign k_out = (op_mode == DECAPS) ? k_dec_reg : k_theta_reg[255:0];

    // ---- main sequencing -----------------------------------------------------
    integer mb;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= KS_IDLE;
            seq_sp_start <= 1'b0; smp_start <= 1'b0; mul_start <= 1'b0; ce_start <= 1'b0; cd_start <= 1'b0;
            di <= '0; hc <= '0; cc <= '0; ac <= '0; sc <= '0; aph <= '0;
            seed_dk <= '0; seed_ek <= '0;
            seed_ek_q <= '0; hash_ek_q <= '0; m_q <= '0; salt_q <= '0; k_theta_reg <= '0;
            op_mode <= KEYGEN;
            xd_lat <= '0; tmp_lat <= '0;
            seed_dk_q <= '0; sigma_q <= '0;
            hash_ek_reg <= '0; k_bar_reg <= '0; k_dec_reg <= '0; reenc <= 1'b0;
            dec_match <= 1'b1; cmp_vp <= 1'b0;
            hj_u_tail <= '0; hj_v_tail <= '0; hj_v_prev <= '0; hj_addr_q <= '0;
            ct_salt <= '0; ct_carry <= '0; key_count <= '0; ct_count <= '0;
            key_loaded <= 1'b0; ct_loaded <= 1'b0;
            for (mb = 0; mb < 9; mb++) msg_buf[mb] <= '0;
        end else begin
            seq_sp_start <= 1'b0; smp_start <= 1'b0; mul_start <= 1'b0; ce_start <= 1'b0; cd_start <= 1'b0;
            if (start_accept) begin
                key_count  <= '0;
                ct_count   <= '0;
                ct_carry   <= '0;
                key_loaded <= 1'b0;
                ct_loaded  <= 1'b0;
            end
            if (key_fire) begin
                if (key_count == 0) key_loaded <= 1'b0;
                if (key_last || key_count == NWORDS-1) begin
                    key_loaded <= key_last && (key_count == NWORDS-1);
                    key_count  <= '0;
                end else begin
                    key_count <= key_count + 1'b1;
                end
            end
            if (ct_fire) begin
                if (ct_count == 0) ct_loaded <= 1'b0;
                if (ct_count == 10'd276) begin
                    hj_u_tail <= ct_data[7:0];
                    ct_carry  <= ct_data[63:8];
                end else if (ct_count >= 10'd277 && ct_count <= 10'd552) begin
                    ct_carry <= ct_data[63:8];
                    if (ct_count == 10'd552) hj_v_tail <= ct_data[7:0];
                end else if (ct_count == 10'd553) begin
                    ct_salt[63:0] <= {ct_data[7:0], ct_carry};
                    ct_carry      <= ct_data[63:8];
                end else if (ct_count == 10'd554) begin
                    ct_salt[127:64] <= {ct_data[7:0], ct_carry};
                end
                if (ct_last || ct_count == CTW-1) begin
                    ct_loaded <= ct_last && (ct_count == CTW-1);
                    ct_count  <= '0;
                end else begin
                    ct_count <= ct_count + 1'b1;
                end
            end
            if (state == DS_HJ_RUN && sponge_msg_rd_addr != hj_addr_q) begin
                if (sponge_msg_rd_addr > 10'd282 && sponge_msg_rd_addr < 10'd558)
                    hj_v_prev <= seq_rdata[63:56];
                hj_addr_q <= sponge_msg_rd_addr;
            end
            unique case (state)
                // =================== dispatch ===================
                KS_IDLE: begin
                    if (start_accept && mode == KEYGEN) begin
                        op_mode <= KEYGEN;
                        reenc   <= 1'b0;
                        msg_buf[0] <= seed[63:0];
                        msg_buf[1] <= seed[127:64];
                        msg_buf[2] <= seed[191:128];
                        msg_buf[3] <= seed[255:192];
                        msg_buf[4] <= {56'd0, 8'h02};
                        seq_sp_start <= 1'b1;
                        di    <= '0;
                        state <= KS_HI_RUN;
                    end else if (start_accept && mode == ENCAPS) begin
                        op_mode   <= ENCAPS;
                        reenc     <= 1'b0;
                        key_loaded <= 1'b0;
                        seed_ek_q <= seed_ek_in;
                        m_q       <= m_in;
                        salt_q    <= salt_in;
                        seq_sp_start <= 1'b1;   // s pre-streamed to BANK_S -> hash_h now
                        state     <= ES_HH_RUN;
                    end else if (start_accept && mode == DECAPS) begin
                        op_mode   <= DECAPS;
                        reenc     <= 1'b0;
                        key_loaded <= 1'b0;
                        ct_loaded  <= 1'b0;
                        seed_ek_q <= seed_ek_in;
                        seed_dk_q <= seed_dk_in;
                        sigma_q   <= sigma_in;
                        salt_q    <= ct_salt;
                        seq_sp_start <= 1'b1;
                        state     <= DS_HH_RUN;
                    end
                end

                // =================== KEYGEN ===================
                KS_HI_RUN: if (sponge_done && !seq_sp_start) begin
                    di <= '0; state <= KS_HI_PULL;
                end
                KS_HI_PULL: if (sponge_sq_valid) begin
                    unique case (di)
                        4'd0: seed_dk[63:0]    <= sponge_sq_lane;
                        4'd1: seed_dk[127:64]  <= sponge_sq_lane;
                        4'd2: seed_dk[191:128] <= sponge_sq_lane;
                        4'd3: seed_dk[255:192] <= sponge_sq_lane;
                        4'd4: seed_ek[63:0]    <= sponge_sq_lane;
                        4'd5: seed_ek[127:64]  <= sponge_sq_lane;
                        4'd6: seed_ek[191:128] <= sponge_sq_lane;
                        default: seed_ek[255:192] <= sponge_sq_lane;
                    endcase
                    if (di == 4'd7) begin smp_start <= 1'b1; state <= KS_SAMP; end
                    di <= di + 4'd1;
                end
                KS_SAMP: if (smp_done && !smp_start) begin
                    msg_buf[0] <= seed_ek[63:0];
                    msg_buf[1] <= seed_ek[127:64];
                    msg_buf[2] <= seed_ek[191:128];
                    msg_buf[3] <= seed_ek[255:192];
                    msg_buf[4] <= {56'd0, 8'h01};
                    seq_sp_start <= 1'b1;
                    hc    <= '0;
                    state <= KS_GENH_RUN;
                end
                KS_GENH_RUN: if (sponge_done && !seq_sp_start) begin
                    hc <= '0; state <= KS_GENH_PULL;
                end
                KS_GENH_PULL: if (sponge_sq_valid) begin
                    if (hc == NWORDS-1) begin cc <= '0; state <= KS_XCLR; end
                    hc <= hc + 10'd1;
                end
                KS_XCLR: begin
                    if (cc == NWORDS-1) begin sc <= '0; aph <= '0; state <= KS_SCAT; end
                    cc <= cc + 10'd1;
                end
                // scatter RMW: aph0 drive read, aph1 write (sync-read memory)
                KS_SCAT: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1; // issue index read
                        2'd1: if (idx_rvalid) begin scat_xi <= idx_rdata; aph <= 2'd2; end
                        2'd2: aph <= 2'd3; // issue vector word read
                        default: begin
                            aph <= 2'd0;
                            if (sc == OMEGA-1) begin mul_start <= 1'b1; state <= KS_MUL; end
                            else sc <= sc + 8'd1;
                        end
                    endcase
                end
                KS_MUL: if (mul_done && !mul_start) begin
                    ac <= '0; aph <= '0; state <= KS_ADD;
                end
                // aph0 drive BANK_XD read ; aph1 capture xd + drive BANK_TMP read ;
                // aph2 s = xd ^ BANK_TMP(seq_rdata), also stored to BANK_S
                KS_ADD: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1;
                        2'd1: begin xd_lat <= seq_rdata; aph <= 2'd2; end
                        default: begin
                            // s = xd ^ BANK_TMP is written to BANK_S by the seq face;
                            // no s_reg copy -- s_out streams from BANK_S post-done.
                            if (ac == NWORDS-1) state <= KS_DONE;
                            else begin ac <= ac + 10'd1; aph <= 2'd0; end
                        end
                    endcase
                end

                // =================== ENCAPS ===================
                // 1. (s is pre-streamed to BANK_S -- the dense operand of mul #2 and
                //    the big-message source of hash_h -- so no internal s-load.)
                // 2. hash_h = SHA3-256(seed_ek || s_bytes || 0x01) ; pull 4 lanes
                ES_HH_RUN: if (sponge_done && !seq_sp_start) begin
                    di <= '0; state <= ES_HH_PULL;
                end
                ES_HH_PULL: if (sponge_sq_valid) begin
                    unique case (di)
                        4'd0: hash_ek_q[63:0]    <= sponge_sq_lane;
                        4'd1: hash_ek_q[127:64]  <= sponge_sq_lane;
                        4'd2: hash_ek_q[191:128] <= sponge_sq_lane;
                        default: hash_ek_q[255:192] <= sponge_sq_lane;
                    endcase
                    if (di == 4'd3) state <= ES_HG_SET;
                    di <= di + 4'd1;
                end
                // 3. hash_g = SHA3-512(hash_ek || m || salt || 0x00) ; pull 8 lanes
                ES_HG_SET: begin
                    msg_buf[0] <= hash_ek_q[63:0];
                    msg_buf[1] <= hash_ek_q[127:64];
                    msg_buf[2] <= hash_ek_q[191:128];
                    msg_buf[3] <= hash_ek_q[255:192];
                    msg_buf[4] <= m_q[63:0];
                    msg_buf[5] <= m_q[127:64];
                    msg_buf[6] <= salt_q[63:0];
                    msg_buf[7] <= salt_q[127:64];
                    msg_buf[8] <= {56'd0, 8'h00};
                    seq_sp_start <= 1'b1;
                    di    <= '0;
                    state <= ES_HG_RUN;
                end
                ES_HG_RUN: if (sponge_done && !seq_sp_start) begin
                    di <= '0; state <= ES_HG_PULL;
                end
                ES_HG_PULL: if (sponge_sq_valid) begin
                    unique case (di)
                        4'd0: k_theta_reg[63:0]    <= sponge_sq_lane;
                        4'd1: k_theta_reg[127:64]  <= sponge_sq_lane;
                        4'd2: k_theta_reg[191:128] <= sponge_sq_lane;
                        4'd3: k_theta_reg[255:192] <= sponge_sq_lane;
                        4'd4: k_theta_reg[319:256] <= sponge_sq_lane;
                        4'd5: k_theta_reg[383:320] <= sponge_sq_lane;
                        4'd6: k_theta_reg[447:384] <= sponge_sq_lane;
                        default: k_theta_reg[511:448] <= sponge_sq_lane;
                    endcase
                    if (di == 4'd7) begin smp_start <= 1'b1; state <= ES_S3; end
                    di <= di + 4'd1;
                end
                // 4. sample3(theta) -> r2,e,r1 ; then kick genh(seed_ek)
                ES_S3: if (smp_done && !smp_start) begin
                    msg_buf[0] <= seed_ek_q[63:0];
                    msg_buf[1] <= seed_ek_q[127:64];
                    msg_buf[2] <= seed_ek_q[191:128];
                    msg_buf[3] <= seed_ek_q[255:192];
                    msg_buf[4] <= {56'd0, 8'h01};
                    seq_sp_start <= 1'b1;
                    hc    <= '0;
                    state <= ES_GENH_RUN;
                end
                // 5. genh(seed_ek) -> BANK_H
                ES_GENH_RUN: if (sponge_done && !seq_sp_start) begin
                    hc <= '0; state <= ES_GENH_PULL;
                end
                ES_GENH_PULL: if (sponge_sq_valid) begin
                    if (hc == NWORDS-1) begin ce_start <= 1'b1; state <= ES_CE; end
                    hc <= hc + 10'd1;
                end
                // 6. code_encode(m) -> code_em
                ES_CE: if (ce_done) begin cc <= '0; state <= ES_R1CLR; end
                // 7. scatter r1 -> BANK_R1
                ES_R1CLR: begin
                    if (cc == NWORDS-1) begin sc <= '0; aph <= '0; state <= ES_R1SCAT; end
                    cc <= cc + 10'd1;
                end
                ES_R1SCAT: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1;
                        2'd1: if (idx_rvalid) begin scat_xi <= idx_rdata; aph <= 2'd2; end
                        2'd2: aph <= 2'd3;
                        default: begin
                            aph <= 2'd0;
                            if (sc == OMEGA_R-1) begin cc <= '0; state <= ES_ECLR; end
                            else sc <= sc + 8'd1;
                        end
                    endcase
                end
                // 8. scatter e -> BANK_E
                ES_ECLR: begin
                    if (cc == NWORDS-1) begin sc <= '0; aph <= '0; state <= ES_ESCAT; end
                    cc <= cc + 10'd1;
                end
                ES_ESCAT: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1;
                        2'd1: if (idx_rvalid) begin scat_xi <= idx_rdata; aph <= 2'd2; end
                        2'd2: aph <= 2'd3;
                        default: begin
                            aph <= 2'd0;
                            if (sc == OMEGA_E-1) begin mul_start <= 1'b1; state <= ES_MUL1; end
                            else sc <= sc + 8'd1;
                        end
                    endcase
                end
                // 9. mul #1: r2*h -> BANK_TMP ; u = r1 ^ tmp
                ES_MUL1: if (mul_done && !mul_start) begin
                    ac <= '0; aph <= '0; state <= ES_UADD;
                end
                ES_UADD: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1;                                   // BANK_R1[ac] read
                        2'd1: begin xd_lat <= seq_rdata; aph <= 2'd2; end    // cap R1, BANK_TMP read
                        default: begin
                            // u' = R1 ^ TMP written to BANK_U by the seq face (was u_reg)
                            if (ac == NWORDS-1) begin mul_start <= 1'b1; state <= ES_MUL2; end
                            else begin ac <= ac + 10'd1; aph <= 2'd0; end
                        end
                    endcase
                end
                // 10. mul #2: r2*s -> BANK_TMP2 ; v[i] = code_em ^ e ^ tmp2  (i<276)
                ES_MUL2: if (mul_done && !mul_start) begin
                    ac <= '0; aph <= '0; state <= ES_VADD;
                end
                ES_VADD: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1;                                   // BANK_E[ac] read
                        2'd1: begin xd_lat <= seq_rdata; aph <= 2'd2; end    // cap E, BANK_TMP2 read
                        default: begin
                            // v' = code_em ^ E ^ TMP2 written to BANK_XD by the seq face (was v_reg)
                            if (ac == N1N2W-1) begin
                                if (op_mode == DECAPS) begin
                                    // arm the streamed FO compare (u'/v' now in banks)
                                    ac <= '0; aph <= '0; cmp_vp <= 1'b0; dec_match <= 1'b1;
                                    state <= DS_CMP;
                                end else
                                    state <= KS_DONE;
                            end else begin ac <= ac + 10'd1; aph <= 2'd0; end
                        end
                    endcase
                end

                // =================== DECAPS ===================
                // s/u/v are pre-streamed to BANK_S/BANK_ORIG_U/BANK_ORIG_V.
                // 2. hash_ek_reg = hash_h(seed_ek || s_bytes || 0x01) ; pull 4 lanes
                DS_HH_RUN: if (sponge_done && !seq_sp_start) begin
                    di <= '0; state <= DS_HH_PULL;
                end
                DS_HH_PULL: if (sponge_sq_valid) begin
                    unique case (di)
                        4'd0: hash_ek_reg[63:0]    <= sponge_sq_lane;
                        4'd1: hash_ek_reg[127:64]  <= sponge_sq_lane;
                        4'd2: hash_ek_reg[191:128] <= sponge_sq_lane;
                        default: hash_ek_reg[255:192] <= sponge_sq_lane;
                    endcase
                    if (di == 4'd3) begin smp_start <= 1'b1; state <= DS_SAMPY; end
                    di <= di + 4'd1;
                end
                // 3. y = support1(seed_dk) ; take s0 (NROUNDS-invariant), ignore s1
                DS_SAMPY: if (smp_done && !smp_start) begin
                    mul_start <= 1'b1;
                    state     <= DS_MUL;
                end
                // 4. mul y*u -> BANK_TMP
                DS_MUL: if (mul_done && !mul_start) begin
                    ac <= '0; aph <= '0; state <= DS_EM;
                end
                // 4b. em[i] = v[i] ^ trunc(y*u)[i]  (i<276) -> BANK_XD ; then decode
                // aph0 drive BANK_TMP read, aph1 write BANK_XD (seq face) -- sync read
                DS_EM: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1;
                        2'd1: begin xd_lat <= seq_rdata; aph <= 2'd2; end
                        default: begin
                            aph <= 2'd0;
                            if (ac == N1N2W-1) begin cd_start <= 1'b1; state <= DS_DEC; end
                            else ac <= ac + 10'd1;
                        end
                    endcase
                end
                // 4c. m' = code_decode(em from BANK_XD) ; hand off to re-encrypt (ES_HG_SET)
                DS_DEC: if (cd_done) begin
                    m_q       <= m_dec_w;          // re-encrypt message = m'
                    hash_ek_q <= hash_ek_reg;      // skip hash_h: feed precomputed hash_ek
                    reenc     <= 1'b1;
                    state     <= ES_HG_SET;
                end
                // 5. (re-encrypt runs ES_HG_SET .. ES_VADD with reenc=1)
                // 5b. streamed FO compare: u'(BANK_U) vs BANK_ORIG_U, then
                //     v'(BANK_XD) vs BANK_ORIG_V, accumulated into dec_match (aph0
                //     issues the bank read, aph1 compares the returned word).
                DS_CMP: begin
                    unique case (aph)
                        2'd0: aph <= 2'd1;
                        2'd1: begin xd_lat <= seq_rdata; aph <= 2'd2; end
                        default: begin
                            aph <= 2'd0;
                            if (xd_lat != seq_rdata) dec_match <= 1'b0;
                            if (!cmp_vp) begin
                                if (ac == NWORDS-1) begin cmp_vp <= 1'b1; ac <= '0; end
                                else ac <= ac + 10'd1;
                            end else begin
                                if (ac == N1N2W-1) state <= DS_HJSET;
                                else ac <= ac + 10'd1;
                            end
                        end
                    endcase
                end
                // 6. K_bar = hash_j(hash_ek || sigma || u || v || salt || 0x03)
                DS_HJSET: begin
                    seq_sp_start <= 1'b1; di <= '0; hj_addr_q <= '0; state <= DS_HJ_RUN;
                end
                DS_HJ_RUN: if (sponge_done && !seq_sp_start) begin
                    di <= '0; state <= DS_HJ_PULL;
                end
                DS_HJ_PULL: if (sponge_sq_valid) begin
                    unique case (di)
                        4'd0: k_bar_reg[63:0]    <= sponge_sq_lane;
                        4'd1: k_bar_reg[127:64]  <= sponge_sq_lane;
                        4'd2: k_bar_reg[191:128] <= sponge_sq_lane;
                        default: k_bar_reg[255:192] <= sponge_sq_lane;
                    endcase
                    if (di == 4'd3) state <= DS_FO;
                    di <= di + 4'd1;
                end
                // 7. FO select: K = match ? K' : K_bar
                DS_FO: begin
                    k_dec_reg <= dec_match ? k_theta_reg[255:0] : k_bar_reg;
                    state     <= KS_DONE;
                end

                // =================== finish ===================
                KS_DONE: state <= KS_IDLE;
                default: state <= KS_IDLE;
            endcase
        end
    end
endmodule
