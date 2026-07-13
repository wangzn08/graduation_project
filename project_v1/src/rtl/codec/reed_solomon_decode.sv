// -----------------------------------------------------------------------------
// reed_solomon_decode : RS(N1,K) GF(256) decoder (Stage 4b). Bit-exact vs the C
// reference, except root-finding uses a Chien search instead of the additive FFT
// (identical roots -> identical corrected codeword).
//   syndromes (Horner) -> Berlekamp ELP (C's masked recurrence) -> Chien roots
//   -> z-poly (C) -> Forney error values (C) -> correct -> msg = cdw[N1-K..N1-1]
// Sequential micro-architecture: ONE shared gf256_mul + ONE gf256_inv, operands
// muxed per state (<=1 mul, <=1 inv per cycle). Decaps-only; latency uncritical.
// Defaults = hqc-1 (N1=46,K=16,DELTA=15).
// -----------------------------------------------------------------------------
module reed_solomon_decode #(
    parameter int N1    = 46,
    parameter int K     = 16,
    parameter int DELTA = 15
) (
    input  logic            clk,
    input  logic            rst_n,
    input  logic            start,
    input  logic [N1*8-1:0] cdw_flat,
    output logic [K*8-1:0]  msg_flat,
    output logic            busy,
    output logic            done
);
    localparam int TD   = 2*DELTA;
    localparam int NPAR = N1 - K;

    // shared GF resources (combinational; operands set per state)
    logic [7:0] ga, gb, gp, va, vp;
    gf256_mul u_g (.a(ga), .b(gb), .p(gp));
    gf256_inv u_v (.a(va), .inv(vp));

    // storage
    logic [7:0] cdw [0:N1-1];
    logic [7:0] synd[0:TD-1];
    logic [7:0] sigma[0:DELTA];
    logic [7:0] scopy[0:DELTA];
    logic [7:0] xsp [0:DELTA];
    logic [7:0] zp  [0:DELTA];
    logic [7:0] beta[0:DELTA-1];
    logic [7:0] ej  [0:DELTA-1];
    logic [7:0] eval[0:N1-1];
    logic       errf[0:N1-1];

    // scalars
    logic [15:0] mu, pp, degs, degsp, degsc, degX, degXsp;
    logic [7:0]  d, dp, dd;
    logic        mask12;
    logic [7:0]  xneg, ainv, acc, hv, tmp1, tmp2, invb, invpow, tmpz, factor;
    logic [7:0]  ci, cj, cp, ctr, dreal;

    function automatic logic [7:0] minw(input logic [15:0] x);
        minw = (x < DELTA) ? x[7:0] : DELTA[7:0];
    endfunction

    // ---- parallel syndrome evaluation (replaces the serial single-mul Horner) ----
    // points[i] = alpha^(i+1) (alpha=2): a constant by-2 chain that folds at synth.
    logic [7:0] points [0:TD-1];
    assign points[0] = 8'd2;
    genvar gpp;
    generate for (gpp = 1; gpp < TD; gpp++)
        gf256_mul u_pgen (.a(points[gpp-1]), .b(8'd2), .p(points[gpp]));
    endgenerate
    // sg[i] = synd[i] * points[i] : TD parallel field mults => one Horner step/cycle.
    logic [7:0] sg [0:TD-1];
    genvar gss;
    generate for (gss = 0; gss < TD; gss++)
        gf256_mul u_synmul (.a(synd[gss]), .b(points[gss]), .p(sg[gss]));
    endgenerate

    // ---- Chien sigma(xneg): TWO pipelined half-Horners (~7-8 gf_mul deep each) ----
    // The full 15-deep combinational Horner synthesized to a ~17 ns critical path;
    // splitting it at chev[HSPLIT] with a midpoint register keeps each per-cycle GF
    // chain shallow (2 cycles/position). Bit-exact: same Horner, registered midway.
    localparam int HSPLIT = 8;
    genvar gch;
    // hi: chev[DELTA..HSPLIT] = Horner over sigma[DELTA..HSPLIT]
    logic [7:0] chev_hi [HSPLIT:DELTA];
    assign chev_hi[DELTA] = sigma[DELTA];
    generate for (gch = DELTA-1; gch >= HSPLIT; gch--) begin : g_chi_hi
        logic [7:0] cm;
        gf256_mul u_chh (.a(chev_hi[gch+1]), .b(xneg), .p(cm));
        assign chev_hi[gch] = cm ^ sigma[gch];
    end endgenerate
    logic [7:0] chmid;                          // = chev[HSPLIT], registered
    // lo: chev[HSPLIT..0] continuing from chmid over sigma[HSPLIT-1..0]
    logic [7:0] chev_lo [0:HSPLIT];
    assign chev_lo[HSPLIT] = chmid;
    generate for (gch = HSPLIT-1; gch >= 0; gch--) begin : g_chi_lo
        logic [7:0] cm;
        gf256_mul u_chl (.a(chev_lo[gch+1]), .b(xneg), .p(cm));
        assign chev_lo[gch] = cm ^ sigma[gch];
    end endgenerate
    logic [7:0] sigma_at_xneg;
    assign sigma_at_xneg = chev_lo[0];

    // ---- parallel Berlekamp-Massey datapaths (replace the two serial inner loops) ----
    // UP: sigma[k] ^= dd*xsp[k]  (k=1..DELTA, masked by minw(mu+1))
    logic [7:0] bmup [1:DELTA];
    genvar gup;
    generate for (gup = 1; gup <= DELTA; gup++)
        gf256_mul u_bmup (.a(dd), .b(xsp[gup]), .p(bmup[gup]));
    endgenerate
    // DL: discrepancy d = synd[mu+1] ^ XOR_{i<=minw} sigma[i]*synd[mu+1-i]
    logic [7:0] dlb [1:DELTA];
    always_comb begin
        for (int i = 1; i <= DELTA; i++) begin
            logic [7:0] ix;
            ix     = ((mu + 16'd1) >= i) ? (mu[7:0] + 8'd1 - i[7:0]) : 8'd0;
            dlb[i] = ((mu + 16'd1) >= i) ? synd[ix] : 8'd0;
        end
    end
    logic [7:0] dlp [1:DELTA];
    genvar gdl;
    generate for (gdl = 1; gdl <= DELTA; gdl++)
        gf256_mul u_bmdl (.a(sigma[gdl]), .b(dlb[gdl]), .p(dlp[gdl]));
    endgenerate
    logic [7:0] bmd;
    always_comb begin
        logic [5:0] mp1;
        mp1 = (mu < TD-1) ? (mu[5:0] + 6'd1) : 6'd0;   // synd[mu+1]; valid only when DL runs
        bmd = synd[mp1];
        for (int i = 1; i <= DELTA; i++)
            if (i <= minw(mu + 16'd1)) bmd = bmd ^ dlp[i];
    end

    typedef enum logic [5:0] {
        T_IDLE, T_SY_INIT, T_SY_H,
        T_BM_INIT, T_BM_CP, T_BM_DD, T_BM_UP, T_BM_MK, T_BM_XS, T_BM_DL,
        T_CH_INIT, T_CH_HI, T_CH_LO, T_CH_NX,
        T_Z_INIT, T_Z1, T_ZI, T_ZJ,
        T_F_INIT, T_F_I, T_FJ, T_FJ2, T_FK, T_FK2, T_FE,
        T_FP_INIT, T_FP, T_CORR, T_DONE
    } st_t;
    st_t st;

    integer k;
    genvar gc;
    generate for (gc = 0; gc < K; gc++)
        assign msg_flat[8*gc +: 8] = cdw[NPAR + gc];
    endgenerate
    assign busy = (st != T_IDLE) && (st != T_DONE);
    assign done = (st == T_DONE);

    // ---- operand mux ----
    always_comb begin
        ga = 8'd0; gb = 8'd0; va = 8'd0;
        unique case (st)
            T_BM_DD : begin va = dp; ga = d;   gb = vp;                       end
            T_CH_INIT:begin va = 8'd2;                                        end
            T_CH_LO : begin va = xneg;                                        end
            T_CH_NX : begin ga = xneg;         gb = ainv;                     end
            T_ZJ    : begin ga = sigma[cj];    gb = synd[ci - cj - 8'd1];     end
            T_F_I   : begin va = beta[ci];                                    end
            T_FJ    : begin ga = invpow;       gb = invb;                     end
            T_FJ2   : begin ga = invpow;       gb = zp[cj];                   end
            T_FK    : begin ga = invb;         gb = beta[(ci + cj) % DELTA];  end
            T_FK2   : begin ga = tmp2;         gb = factor;                   end
            T_FE    : begin va = tmp2; ga = tmp1; gb = vp;                    end
            default : ;
        endcase
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) st <= T_IDLE;
        else unique case (st)
        T_IDLE: if (start) begin
            for (k=0;k<N1;k++) begin cdw[k] <= cdw_flat[8*k +: 8]; errf[k] <= 1'b0; eval[k] <= 8'd0; end
            for (k=0;k<TD;k++) synd[k] <= 8'd0;
            st <= T_SY_INIT;
        end
        // ---------- syndromes (parallel: TD accumulators, 1 Horner step/cycle) ----------
        T_SY_INIT: begin
            for (k=0;k<TD;k++) synd[k] <= 8'd0;
            cj <= N1-1; st <= T_SY_H;
        end
        T_SY_H: begin
            for (k=0;k<TD;k++) synd[k] <= sg[k] ^ cdw[cj];   // synd[k] = synd[k]*pt[k] ^ cdw[cj]
            if (cj == 0) st <= T_BM_INIT;
            else cj <= cj - 8'd1;
        end
        // ---------- Berlekamp ELP ----------
        T_BM_INIT: begin
            for (k=0;k<=DELTA;k++) begin sigma[k]<=8'd0; xsp[k]<=8'd0; end
            sigma[0] <= 8'd1; xsp[1] <= 8'd1;
            pp <= 16'hFFFF; dp <= 8'd1; d <= synd[0];
            degs <= 16'd0; degsp <= 16'd0; mu <= 16'd0; st <= T_BM_CP;
        end
        T_BM_CP: begin for (k=0;k<=DELTA;k++) scopy[k] <= sigma[k]; degsc <= degs; st <= T_BM_DD; end
        T_BM_DD: begin dd <= gp; st <= T_BM_UP; end                  // dd = d * inv(dp)
        T_BM_UP: begin                                              // sigma[k] ^= dd*xsp[k] (parallel)
            for (k=1;k<=DELTA;k++) if (k <= minw(mu+1)) sigma[k] <= sigma[k] ^ bmup[k];
            st <= T_BM_MK;
        end
        T_BM_MK: begin
            degX   = mu - pp;
            degXsp = degX + degsp;
            mask12 <= (d != 8'd0) && (degXsp > degs);
            if ((d != 8'd0) && (degXsp > degs)) degs <= degXsp;
            st <= (mu == TD-1) ? T_CH_INIT : T_BM_XS;
        end
        T_BM_XS: begin
            if (mask12) begin pp <= mu; dp <= d; degsp <= degsc; end
            for (k=DELTA;k>=1;k--) xsp[k] <= mask12 ? scopy[k-1] : xsp[k-1];
            st <= T_BM_DL;
        end
        T_BM_DL: begin d <= bmd; mu <= mu + 16'd1; st <= T_BM_CP; end // discrepancy (parallel dot-product)
        // ---------- Chien search (2-stage pipelined Horner: shallow GF chain) ----------
        T_CH_INIT: begin ainv <= vp; xneg <= 8'd1; cp <= 8'd0; ctr <= 8'd0; st <= T_CH_HI; end
        T_CH_HI:   begin chmid <= chev_hi[HSPLIT]; st <= T_CH_LO; end        // register midpoint
        T_CH_LO:   begin                                                    // sigma_at_xneg now valid
            if (sigma_at_xneg == 8'd0) begin
                errf[cp] <= 1'b1; beta[ctr] <= vp; ctr <= ctr + 8'd1;       // vp = inv(xneg) = alpha^cp
            end else errf[cp] <= 1'b0;
            st <= T_CH_NX;
        end
        T_CH_NX: begin
            if (cp == N1-1) begin
                dreal <= ctr;
                for (k=0;k<DELTA;k++) if (k >= ctr) beta[k] <= 8'd0;
                st <= T_Z_INIT;
            end else begin xneg <= gp; cp <= cp + 8'd1; st <= T_CH_HI; end
        end
        // ---------- z-poly ----------
        T_Z_INIT: begin
            zp[0] <= 8'd1;
            for (k=1;k<=DELTA;k++) zp[k] <= (k <= degs) ? sigma[k] : 8'd0;
            st <= T_Z1;
        end
        T_Z1: begin zp[1] <= zp[1] ^ synd[0]; ci <= 8'd2; st <= T_ZI; end
        T_ZI: begin
            if (ci > DELTA) st <= T_F_INIT;
            else if (ci > degs) ci <= ci + 8'd1;
            else begin tmpz <= zp[ci] ^ synd[ci-1]; cj <= 8'd1; st <= T_ZJ; end
        end
        T_ZJ: begin
            if (cj == ci - 8'd1) begin zp[ci] <= tmpz ^ gp; ci <= ci + 8'd1; st <= T_ZI; end
            else begin tmpz <= tmpz ^ gp; cj <= cj + 8'd1; end
        end
        // ---------- Forney error values ----------
        T_F_INIT: begin ci <= 8'd0; st <= T_F_I; end
        T_F_I: begin
            if (ci >= DELTA) st <= T_FP_INIT;
            else if (ci >= dreal) begin ej[ci] <= 8'd0; ci <= ci + 8'd1; end
            else begin invb <= vp; tmp1 <= 8'd1; invpow <= 8'd1; tmp2 <= 8'd1; cj <= 8'd1; st <= T_FJ; end
        end
        T_FJ : begin invpow <= gp; st <= T_FJ2; end                  // invpow *= invb
        T_FJ2: begin
            tmp1 <= tmp1 ^ gp;                                       // tmp1 ^= invpow*zp[cj]
            if (cj == DELTA) begin cj <= 8'd1; st <= T_FK; end
            else begin cj <= cj + 8'd1; st <= T_FJ; end
        end
        T_FK : begin factor <= 8'd1 ^ gp; st <= T_FK2; end           // factor = 1 ^ invb*beta[]
        T_FK2: begin
            tmp2 <= gp;                                              // tmp2 *= factor
            if (cj == DELTA-1) st <= T_FE;
            else begin cj <= cj + 8'd1; st <= T_FK; end
        end
        T_FE: begin ej[ci] <= gp; ci <= ci + 8'd1; st <= T_F_I; end  // e = tmp1 * inv(tmp2)
        // ---------- place + correct ----------
        T_FP_INIT: begin cp <= 8'd0; ctr <= 8'd0; st <= T_FP; end
        T_FP: begin
            if (cp >= N1) st <= T_CORR;
            else begin
                if (errf[cp]) begin eval[cp] <= ej[ctr]; ctr <= ctr + 8'd1; end
                cp <= cp + 8'd1;
            end
        end
        T_CORR: begin for (k=0;k<N1;k++) cdw[k] <= cdw[k] ^ eval[k]; st <= T_DONE; end
        T_DONE: st <= T_IDLE;
        default: st <= T_IDLE;
        endcase
    end
endmodule
