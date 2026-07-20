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
    output logic                  idx_we,
    output logic [2:0]            idx_wbank,
    output logic [6:0]            idx_waddr,
    output logic [LOGN-1:0]       idx_wdata,
    output logic                  idx_re,
    output logic [2:0]            idx_rbank,
    output logic [6:0]            idx_raddr,
    input  logic [LOGN-1:0]       idx_rdata,
    input  logic                  idx_rvalid,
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
    typedef enum logic [3:0] {S_IDLE,S_INIT,S_READ,S_MUL,S_SKIP,S_DUP,
                              S_TARGET_REQ,S_TARGET_WAIT,S_SCAN_REQ,S_SCAN_WAIT,
                              S_DUP_WRITE,S_DONE} st_t;
    st_t st;
    assign wack = ((st==S_MUL) && (mul_count==5'd15) && mul_half) ||
                  ((st==S_SKIP) && wvalid && half);
    assign done = (st==S_DONE);
    assign idx_we = ((st == S_MUL) && (mul_count == 5'd15)) ||
                    (st == S_DUP_WRITE);
    assign idx_wbank = {1'b0, round};
    assign idx_waddr = (st == S_DUP_WRITE) ? di[6:0] : i[6:0];
    assign idx_wdata = (st == S_DUP_WRITE) ? di[LOGN-1:0] :
                       LOGN'(i + mul_sum[47:32]);
    assign idx_re = (st == S_TARGET_REQ) || (st == S_SCAN_REQ);
    assign idx_rbank = {1'b0, round};
    assign idx_raddr = (st == S_TARGET_REQ) ? di[6:0] : scan_j[6:0];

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
                S_DUP: if (di < 0) begin
                           if (round==2) st<=S_DONE;
                           else begin
                               round<=round+1; i<=0;
                               cur_w <= (round==0) ? W_E[$clog2(MAX_W+1)-1:0] : W_R[$clog2(MAX_W+1)-1:0];
                               st<=S_READ;
                           end
                       end
                       else begin
                           scan_j <= di[$clog2(MAX_W+1)-1:0] + 1'b1;
                            dup_found <= 1'b0;
                            st <= S_TARGET_REQ;
                       end
                S_TARGET_REQ: st <= S_TARGET_WAIT;
                S_TARGET_WAIT: if (idx_rvalid) begin
                    dup_target <= {1'b0, idx_rdata};
                    st <= S_SCAN_REQ;
                end
                S_SCAN_REQ: st <= S_SCAN_WAIT;
                S_SCAN_WAIT: if (idx_rvalid) begin
                    if ({1'b0, idx_rdata} == dup_target) dup_found <= 1'b1;
                    if (scan_j == cur_w-1) begin
                        if (dup_found || ({1'b0, idx_rdata} == dup_target))
                            st <= S_DUP_WRITE;
                        else begin di <= di-1; st <= S_DUP; end
                    end else begin scan_j <= scan_j + 1'b1; st <= S_SCAN_REQ; end
                end
                S_DUP_WRITE: begin di <= di-1; st <= S_DUP; end
                S_DONE: st<=S_IDLE;
                default: st<=S_IDLE;
            endcase
        end
    end
endmodule
