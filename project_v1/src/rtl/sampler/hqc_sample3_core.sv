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
    logic [$clog2(MAX_W+1)-1:0] i;
    logic signed [31:0] di;
    logic [1:0]  round;
    logic        half;                       // 0: next u32 = low; 1: high
    logic [$clog2(MAX_W+1)-1:0] cur_w;

    // Current u32 is multiplied by (N-i) with one 48-bit shift/add datapath.
    // Serializing 16 multiplier bits removes the large LUT multiplier.
    logic [31:0] u32;
    assign u32  = half ? wword[63:32] : wword[31:0];
    logic [47:0] mul_acc, mul_mcand, mul_sum;
    logic [15:0] mul_factor;
    logic [4:0]  mul_count;
    logic        mul_half;
    assign mul_sum = mul_acc + (mul_factor[0] ? mul_mcand : 48'd0);

    // Scan later entries with one comparator. This is the same reverse
    // duplicate-fix rule, serialized to avoid MAX_W dynamic read muxes.
    logic [$clog2(MAX_W+1)-1:0] scan_j;
    logic dup_found;
    logic [15:0] dup_target;
    logic [$clog2(MAX_W)-1:0] support_rd_addr;
    logic [15:0] support_rd;

    typedef enum logic [3:0] {S_IDLE,S_INIT,S_READ,S_MUL,S_SKIP,S_DUP,S_DUP_LOAD,S_DUP_SCAN,
                              S_STORE,S_DONE} st_t;
    st_t st;
    assign support_rd_addr = (st == S_DUP_LOAD) ? di[$clog2(MAX_W)-1:0]
                                                 : scan_j[$clog2(MAX_W)-1:0];
    assign support_rd = support[support_rd_addr];
    assign wack = ((st==S_MUL) && (mul_count==5'd15) && mul_half) ||
                  ((st==S_SKIP) && wvalid && half);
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
                    mul_acc    <= '0;
                    mul_mcand  <= {16'd0, u32};
                    mul_factor <= 16'(N-i);
                    mul_count  <= '0;
                    mul_half   <= half;
                    st         <= S_MUL;
                end
                S_MUL: begin
                    mul_acc    <= mul_sum;
                    mul_mcand  <= mul_mcand << 1;
                    mul_factor <= mul_factor >> 1;
                    if (mul_count == 5'd15) begin
                        support[i] <= 16'(i + mul_sum[47:32]);
                        i <= i + 1'b1;
                        half <= ~mul_half;
                        if (i == cur_w-1) st <= S_SKIP;
                        else st <= S_READ;
                    end else mul_count <= mul_count + 1'b1;
                end
                S_SKIP: begin                         // skip dangling high u32 if odd weight
                    if (!half) begin di <= $signed({1'b0,cur_w})-2; st<=S_DUP; end
                    else if (wvalid) begin half<=1'b0; di <= $signed({1'b0,cur_w})-2; st<=S_DUP; end
                end
                S_DUP: if (di < 0) st<=S_STORE;
                       else begin
                           scan_j <= di[$clog2(MAX_W+1)-1:0] + 1'b1;
                            dup_found <= 1'b0;
                            st <= S_DUP_LOAD;
                       end
                S_DUP_LOAD: begin
                    dup_target <= support_rd;
                    st <= S_DUP_SCAN;
                end
                S_DUP_SCAN: begin
                    if (support_rd == dup_target) dup_found <= 1'b1;
                    if (scan_j == cur_w-1) begin
                        if (dup_found || support_rd == dup_target)
                            support[di] <= di[15:0];
                        di <= di-1;
                        st <= S_DUP;
                    end else scan_j <= scan_j + 1'b1;
                end
                S_STORE: begin
                    for (k=0;k<MAX_W;k++) begin
                        if (round==0) begin
                            r2_idx_flat[k*LOGN +: LOGN] <= support[k][LOGN-1:0];
                        end else if (round==1) begin
                            e_idx_flat[k*LOGN +: LOGN] <= support[k][LOGN-1:0];
                        end else begin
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
