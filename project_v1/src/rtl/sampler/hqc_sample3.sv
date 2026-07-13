// -----------------------------------------------------------------------------
// hqc_sample3 : the encaps/decaps fixed-weight sampling (Stage 6b).
// xof_init(theta) then 3 sequential vect_sample_fixed_weight2 (support2):
//   r2 (weight W_R), e (W_E), r1 (W_R)  -- all from ONE continuous SHAKE stream.
// Consumes u32 from hqc_xof's 64-bit word stream via a low/high toggle; after a
// sample of odd weight the dangling high u32 is skipped (matches C xof_get_bytes
// rounding 4*weight up to a multiple of 8). support[i]=i+(rand[i]*(N-i))>>32 then
// reverse duplicate-fix, per sample. Outputs the 3 index sets. Defaults hqc-1.
// -----------------------------------------------------------------------------
module hqc_sample3 #(
    parameter int N=17669, parameter int MAX_W=75, parameter int LOGN=15,
    parameter int W_R=75, parameter int W_E=75
) (
    input  logic                  clk, rst_n, start,
    input  logic [255:0]          theta,
    output logic [MAX_W*LOGN-1:0] r2_idx_flat, e_idx_flat, r1_idx_flat,
    output logic                  done
);
    logic        xinit, wvalid, wack, xbusy;
    logic [63:0] wout;
    hqc_xof u_xof (.clk, .rst_n, .init(xinit), .seed(theta),
                   .word_out(wout), .word_valid(wvalid), .word_ack(wack), .busy(xbusy));

    logic [31:0] support [0:MAX_W-1];
    logic [31:0] r2s [0:MAX_W-1], es [0:MAX_W-1], r1s [0:MAX_W-1];
    logic [$clog2(MAX_W+1)-1:0] i;
    logic signed [31:0] di;
    logic [1:0]  round;
    logic        half;                       // 0: next u32 = low; 1: high
    logic [$clog2(MAX_W+1)-1:0] cur_w;

    // current u32 + fused support value
    logic [31:0] u32;
    (* use_dsp = "no" *) logic [63:0] prod;
    assign u32  = half ? wout[63:32] : wout[31:0];
    assign prod = u32 * (N - i);

    // dup-fix candidate
    logic found;
    always_comb begin
        found = 1'b0;
        for (int j = 0; j < MAX_W; j++)
            if (j > di && j < cur_w && support[j] == support[di]) found = 1'b1;
    end

    function automatic logic [MAX_W*LOGN-1:0] pack(input logic [31:0] a[0:MAX_W-1]);
        for (int k = 0; k < MAX_W; k++) pack[k*LOGN +: LOGN] = a[k][LOGN-1:0];
    endfunction
    assign r2_idx_flat = pack(r2s);
    assign e_idx_flat  = pack(es);
    assign r1_idx_flat = pack(r1s);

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
                    support[i] <= i + prod[63:32];
                    i <= i + 1'b1; half <= ~half;
                    if (i == cur_w-1) st <= S_SKIP;
                end
                S_SKIP: begin                         // skip dangling high u32 if odd weight
                    if (!half) begin di <= $signed({1'b0,cur_w})-2; st<=S_DUP; end
                    else if (wvalid) begin half<=1'b0; di <= $signed({1'b0,cur_w})-2; st<=S_DUP; end
                end
                S_DUP: if (di < 0) st<=S_STORE;
                       else begin if (found) support[di]<=di[31:0]; di<=di-1; end
                S_STORE: begin
                    for (k=0;k<MAX_W;k++) begin
                        if (round==0) r2s[k]<=support[k];
                        else if (round==1) es[k]<=support[k];
                        else r1s[k]<=support[k];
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
