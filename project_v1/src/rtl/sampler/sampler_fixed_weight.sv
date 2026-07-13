// -----------------------------------------------------------------------------
// sampler_fixed_weight : constant-time fixed-weight sampler (Stage 3, R14-opt).
//
// HQC v5 GenerateRandomSupport (vect_generate_random_support2), bit-exact:
//   xof = SHAKE256(seed ∥ 0x01); bytes = squeeze; little-endian u32 per index
//   support[i] = i + (rand[i]*(N-i)) >> 32 ; reverse duplicate-fix
//
// [R14 / area] The first cut used a register array rand[] filled by a 34-way
// scatter-write + a redundant 1600-bit kstate -> giant MUX trees (1.49M µm²).
// This version:
//   - drops rand[] : each squeezed u32 is consumed the SAME cycle to compute
//     one support[i] (sequential, single mult, single write port);
//   - drops kstate : the Keccak state_in is mux(first ? init_state(seed)
//     : keccak.state_out), so the core re-permutes its own (stable, IDLE-held)
//     output for the next squeeze block;
//   - keeps the O(w) parallel duplicate-fix (small; not the area problem).
// Same idx_flat interface -> hqc_top / multiplier unchanged.
// -----------------------------------------------------------------------------
module sampler_fixed_weight #(
    parameter int N     = 17669,
    parameter int MAX_W = 75,
    parameter int LOGN  = 15
) (
    input  logic                       clk,
    input  logic                       rst_n,
    input  logic                       start,
    input  logic [255:0]               seed,
    input  logic [$clog2(MAX_W+1)-1:0] weight,
    output logic [MAX_W*LOGN-1:0]      idx_flat,
    output logic                       done
);
    localparam int U32PB = 34;                       // u32 words per squeeze block (136 B)
    localparam int WCW   = $clog2(U32PB);

    function automatic logic [1599:0] init_state(input logic [255:0] s);
        logic [1599:0] v;
        v = '0;
        v[64*0  +: 64] = s[63:0];
        v[64*1  +: 64] = s[127:64];
        v[64*2  +: 64] = s[191:128];
        v[64*3  +: 64] = s[255:192];
        v[64*4  +: 64] = 64'h0000_0000_0000_1f01;    // byte32=0x01 domain, byte33=0x1F pad
        v[64*16 +: 64] = 64'h8000_0000_0000_0000;    // byte135 = 0x80
        return v;
    endfunction

    // ---- keccak core; state_in is muxed (no separate state register) ----
    logic          kstart, kdone, first;
    logic [1599:0] kstate_in, kout;
    logic [255:0]  seed_r;
    assign kstate_in = first ? init_state(seed_r) : kout;
    keccak_f1600 u_kec (.clk, .rst_n, .start(kstart),
                        .state_in(kstate_in), .state_out(kout), .done(kdone));

    typedef enum logic [2:0] {S_IDLE, S_KBUSY, S_SQ, S_DUP, S_DONE} st_t;
    st_t st;

    logic [31:0]                support [MAX_W];
    logic [$clog2(MAX_W+1)-1:0] gi;                  // overall index 0..weight-1
    logic [WCW-1:0]             wc;                   // word within current block 0..33
    logic signed [31:0]         di;

    // fused squeeze-word -> support compute
    logic [31:0] cur_word;
    (* use_dsp = "no" *) logic [63:0] prod;
    assign cur_word = kout[32*wc +: 32];
    assign prod     = cur_word * (N - gi);

    // parallel duplicate test for current di
    logic found;
    always_comb begin
        found = 1'b0;
        for (int j = 0; j < MAX_W; j++)
            if (j > di && j < weight && support[j] == support[di]) found = 1'b1;
    end

    genvar gj;
    generate for (gj = 0; gj < MAX_W; gj++)
        assign idx_flat[gj*LOGN +: LOGN] = support[gj][LOGN-1:0];
    endgenerate
    assign done = (st == S_DONE);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st <= S_IDLE; kstart <= 1'b0; first <= 1'b0; gi <= '0; wc <= '0; di <= '0;
        end else begin
            kstart <= 1'b0;
            unique case (st)
                S_IDLE: if (start) begin
                    seed_r <= seed; first <= 1'b1; gi <= '0;
                    kstart <= 1'b1; st <= S_KBUSY;
                end
                S_KBUSY: if (kdone) begin wc <= '0; st <= S_SQ; end
                S_SQ: begin
                    support[gi] <= gi + prod[63:32];          // i + (rand*(N-i))>>32
                    if (gi + 1 == weight) begin
                        di <= $signed({1'b0, weight}) - 2; st <= S_DUP;
                    end else begin
                        gi <= gi + 1'b1;
                        if (wc == WCW'(U32PB-1)) begin        // block exhausted -> re-permute
                            first <= 1'b0; kstart <= 1'b1; st <= S_KBUSY;
                        end else wc <= wc + 1'b1;
                    end
                end
                S_DUP: if (di < 0) st <= S_DONE;
                       else begin
                           if (found) support[di] <= di[31:0];
                           di <= di - 1;
                       end
                S_DONE: st <= S_IDLE;
                default: st <= S_IDLE;
            endcase
        end
    end
endmodule
