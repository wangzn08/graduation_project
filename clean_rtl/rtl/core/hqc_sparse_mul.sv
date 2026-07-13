// -----------------------------------------------------------------------------
// hqc_sparse_mul  (P = 1 reference lane)
//
//   Computes  o = a * b  mod (X^N - 1)  over GF(2), where the sparse operand a
//   is given as its support: `weight` indices in idx_flat. This is THE ~98% HQC
//   kernel (vect_mul). Result is bit-exact vs the C reference (schoolbook_mul +
//   reduce): for each support index s = coarse*64 + fine, the contribution
//   X^s * b is added by a linear shifted-XOR into a double-width accumulator;
//   after all indices, one fold reduces mod (X^N - 1).
//
//   Memories are EXTERNAL (so synthesis area = datapath+control only; SRAM is
//   accounted separately): b (NWORDS words, async read), acc (2*NWORDS words,
//   async read / sync write), o (NWORDS words, sync write).
//
//   Constant-time: loop runs exactly `weight` times; the funnel shift is
//   data-independent; no secret-dependent control flow.
// -----------------------------------------------------------------------------
module hqc_sparse_mul #(
    parameter int N      = 17669,
    parameter int NWORDS = 277,
    parameter int MAX_W  = 75,
    parameter int LOGN   = 15,
    parameter int W      = 64
) (
    input  logic                         clk,
    input  logic                         rst_n,
    input  logic                         start,
    input  logic [$clog2(MAX_W+1)-1:0]   weight,
    input  logic [MAX_W*LOGN-1:0]        idx_flat,   // support indices, packed

    // dense operand b : async read
    output logic [$clog2(NWORDS)-1:0]    b_addr,
    input  logic [W-1:0]                 b_rdata,

    // accumulator (2*NWORDS words) : async read, sync write
    output logic [$clog2(2*NWORDS)-1:0]  acc_addr,
    input  logic [W-1:0]                 acc_rdata,
    output logic                         acc_we,
    output logic [W-1:0]                 acc_wdata,

    // result o (NWORDS words) : sync write
    output logic [$clog2(NWORDS)-1:0]    o_addr,
    output logic                         o_we,
    output logic [W-1:0]                 o_wdata,

    output logic                         busy,
    output logic                         done
);
    // ---- derived constants ----
    localparam int ACC_DEPTH = 2*NWORDS;
    localparam int AW_B   = $clog2(NWORDS);
    localparam int AW_ACC = $clog2(ACC_DEPTH);
    localparam int LOG_W  = $clog2(W);                 // 6
    localparam int MCNT   = $clog2(NWORDS+1)+1;        // m : 0..NWORDS
    localparam int RMOD   = N % W;                      // reduce fine shift (!=0 for HQC)
    localparam logic [W-1:0] MASK_LAST =
        (RMOD == 0) ? {W{1'b1}} : ((W'(1) << RMOD) - W'(1));

    typedef enum logic [2:0] {S_IDLE, S_CLR, S_LOAD, S_STREAM,
                              S_RED0, S_RED1, S_RED2, S_DONE} state_t;
    state_t state;

    logic [AW_ACC:0]            clr_ptr;
    logic [$clog2(MAX_W+1)-1:0] k;
    logic [MCNT-1:0]            m;
    logic [AW_ACC-1:0]          coarse;
    logic [LOG_W-1:0]           fine;
    logic [W-1:0]              prev;
    logic [AW_B:0]            red_i;
    logic [W-1:0]             t0, t1;

    // current support index (combinational slice of the packed bus)
    logic [LOGN-1:0] idx_k;
    assign idx_k = idx_flat[k*LOGN +: LOGN];

    // [R18] shared "m in range" decode (was computed twice: cur + b_addr)
    logic m_valid;
    assign m_valid = (m < MCNT'(NWORDS));

    // dense word for current m (zero past the array -> produces the carry word)
    logic [W-1:0] cur;
    assign cur = m_valid ? b_rdata : '0;

    // funnel: contribution word = X^fine * {prev,cur}
    logic [W-1:0] fnl;
    hqc_funnel_shifter #(.W(W)) u_fs (.w_lo(prev), .w_hi(cur), .sh(fine), .y(fnl));

    // [R3/R6] reduce value computed once (was duplicated inside S_RED2)
    logic [W-1:0] red_val;
    assign red_val = t0 ^ (t1 >> RMOD) ^ (acc_rdata << (W-RMOD));

    // ---------------------------------------------------------------- outputs
    always_comb begin
        b_addr    = m_valid ? m[AW_B-1:0] : '0;
        acc_addr  = '0;
        acc_we    = 1'b0;
        acc_wdata = '0;
        o_addr    = '0;
        o_we      = 1'b0;
        o_wdata   = '0;
        busy      = (state != S_IDLE);
        done      = (state == S_DONE);

        unique case (state)
            S_CLR: begin
                acc_addr  = clr_ptr[AW_ACC-1:0];
                acc_we    = 1'b1;
                acc_wdata = '0;
            end
            S_STREAM: begin
                acc_addr  = coarse + m[AW_ACC-1:0];
                acc_we    = 1'b1;
                acc_wdata = acc_rdata ^ fnl;
            end
            S_RED0: acc_addr = red_i[AW_ACC-1:0];
            S_RED1: acc_addr = red_i[AW_ACC-1:0] + AW_ACC'(NWORDS-1);
            S_RED2: begin
                acc_addr = red_i[AW_ACC-1:0] + AW_ACC'(NWORDS);
                o_addr   = red_i[AW_B-1:0];
                o_we     = 1'b1;
                // [R3/R6] single compute + conditional mask (no duplicated XOR tree)
                o_wdata  = (red_i == AW_B'(NWORDS-1)) ? (red_val & MASK_LAST) : red_val;
            end
            default: ;
        endcase
    end

    // ------------------------------------------------------------------ state
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state   <= S_IDLE;
            clr_ptr <= '0; k <= '0; m <= '0;
            coarse  <= '0; fine <= '0; red_i <= '0;
            // [R16] prev/t0/t1 are datapath regs (always written before read) -> no reset
        end else begin
            unique case (state)
                S_IDLE: if (start) begin clr_ptr <= '0; state <= S_CLR; end

                S_CLR: begin
                    if (clr_ptr == ACC_DEPTH-1) begin
                        k <= '0; state <= S_LOAD;
                    end else clr_ptr <= clr_ptr + 1'b1;
                end

                S_LOAD: begin
                    coarse <= idx_k[LOGN-1:LOG_W];   // idx >> 6
                    fine   <= idx_k[LOG_W-1:0];      // idx & 63
                    prev   <= '0;
                    m      <= '0;
                    state  <= S_STREAM;
                end

                S_STREAM: begin
                    prev <= cur;
                    if (m == NWORDS[MCNT-1:0]) begin
                        if (k + 1 < weight) begin
                            k <= k + 1'b1; state <= S_LOAD;
                        end else begin
                            red_i <= '0; state <= S_RED0;
                        end
                    end else m <= m + 1'b1;
                end

                S_RED0: begin t0 <= acc_rdata; state <= S_RED1; end
                S_RED1: begin t1 <= acc_rdata; state <= S_RED2; end
                S_RED2: begin
                    if (red_i == AW_B'(NWORDS-1)) state <= S_DONE;
                    else begin red_i <= red_i + 1'b1; state <= S_RED0; end
                end

                S_DONE: state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
