// -----------------------------------------------------------------------------
// hqc_sample3_core : EXACT copy of hqc_sample3's support2 sampling FSM
// (i+(rand*(N-i))>>32 + reverse dup-fix, with odd-weight u32-skip; chained
// r2,e,r1), with the internal hqc_xof REMOVED. The 64-bit SHAKE word stream now
// comes from an EXTERNAL shared sponge via the xof-compatible handshake ports
//   xinit (init pulse), wword/wvalid (word + level), wack (advance pulse), xbusy.
// All sampling logic is byte-for-byte identical to hqc_sample3 -- only the
// randomness source changed. (Internal name `wout` is the `wword` input here.)
// -----------------------------------------------------------------------------
module hqc_sample3_core #(
    parameter int N=17669, parameter int MAX_W=75, parameter int LOGN=15,
    parameter int W_R=75, parameter int W_E=75
) (
    input  logic                  clk, rst_n, start,
    output logic [MAX_W*LOGN-1:0] r2_idx_flat, e_idx_flat, r1_idx_flat,
    output logic                  done,
    // external shared-sponge SHAKE handshake (replaces the internal hqc_xof)
    output logic                  xinit,
    input  logic [63:0]           wword,
    input  logic                  wvalid,
    output logic                  wack,
    input  logic                  xbusy
);
    // [R4] indices are in [0,N) with N=17669 < 2^15, and the dup-fix marker di is
    // an index < MAX_W -- both fit in 16 bits. Storing/comparing at 16b instead of
    // 32b shrinks the arrays, the MAX_W-wide dup comparator, and the read muxes.
    logic [15:0] support [0:MAX_W-1];
    logic [15:0] r2s [0:MAX_W-1], es [0:MAX_W-1], r1s [0:MAX_W-1];
    logic [$clog2(MAX_W+1)-1:0] i;
    logic signed [31:0] di;
    logic [1:0]  round;
    logic        half;                       // 0: next u32 = low; 1: high
    logic [$clog2(MAX_W+1)-1:0] cur_w;

    // current u32 + fused support value. [R4] (N-i) fits 16b -> 32x16 multiply
    // (was 32x32); prod[63:32] (= product>>32 < N < 2^15) is bit-identical.
    logic [31:0] u32;
    (* use_dsp = "no" *) logic [63:0] prod;
    assign u32  = half ? wword[63:32] : wword[31:0];
    assign prod = u32 * 16'(N - i);

    // dup-fix candidate
    logic found;
    always_comb begin
        found = 1'b0;
        for (int j = 0; j < MAX_W; j++)
            if (j > di && j < cur_w && support[j] == support[di]) found = 1'b1;
    end

    typedef enum logic [2:0] {S_IDLE,S_INIT,S_READ,S_SKIP,S_DUP,S_STORE,S_DONE} st_t;
    st_t st;
    assign wack = ((st==S_READ) && wvalid && half) || ((st==S_SKIP) && wvalid && half);
    assign done = (st==S_DONE);

    integer k;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st<=S_IDLE; xinit<=0; end
        else begin
            xinit<=0;
            unique case (st)
                S_IDLE: if (start) begin xinit<=1; round<=0; half<=0; st<=S_INIT; end
                S_INIT: begin
                    cur_w <= W_R[$clog2(MAX_W+1)-1:0];
                    i<=0; if (wvalid) st<=S_READ;   // wait first word
                end
                S_READ: if (wvalid) begin
                    support[i] <= 16'(i + prod[63:32]);   // value < N < 2^15 -> exact
                    i <= i + 1'b1; half <= ~half;
                    if (i == cur_w-1) st <= S_SKIP;
                end
                S_SKIP: begin                         // skip dangling high u32 if odd weight
                    if (!half) begin di <= $signed({1'b0,cur_w})-2; st<=S_DUP; end
                    else if (wvalid) begin half<=1'b0; di <= $signed({1'b0,cur_w})-2; st<=S_DUP; end
                end
                S_DUP: if (di < 0) st<=S_STORE;
                       else begin if (found) support[di]<=di[15:0]; di<=di-1; end
                S_STORE: begin
                    for (k=0;k<MAX_W;k++) begin
                        if (round==0) begin
                            r2s[k]<=support[k];
                            r2_idx_flat[k*LOGN +: LOGN] <= support[k][LOGN-1:0];
                        end else if (round==1) begin
                            es[k]<=support[k];
                            e_idx_flat[k*LOGN +: LOGN] <= support[k][LOGN-1:0];
                        end else begin
                            r1s[k]<=support[k];
                            r1_idx_flat[k*LOGN +: LOGN] <= support[k][LOGN-1:0];
                        end
                    end
                    if (round==2) st<=S_DONE;
                    else begin
                        round<=round+1; i<=0;
                        cur_w <= (round==0) ? W_E[$clog2(MAX_W+1)-1:0] : W_R[$clog2(MAX_W+1)-1:0];
                        st<=S_READ;
                    end
                end
                S_DONE: st<=S_IDLE;
                default: st<=S_IDLE;
            endcase
        end
    end
endmodule
