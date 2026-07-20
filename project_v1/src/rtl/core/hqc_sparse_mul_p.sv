// -----------------------------------------------------------------------------
// hqc_sparse_mul_p : functional P-lane sparse x dense GF(2) multiplier.
//
// Generalizes hqc_sparse_mul to process P output words per cycle. Same algorithm
// (per support index: linear shifted-XOR into a 2*NWORDS accumulator; then one
// fold reduce mod X^N-1), bit-exact vs C vect_mul. The P-lane stream datapath is
// the verified hqc_macc_stage; CLR and REDUCE are also P-parallel.
//
// External memories are P-ported (P words/cycle): b (SYNC read), acc (SYNC read +
// sync write with a SEPARATE write address), o (write). Flattened buses for DC.
//
// [BRAM PHASE 1] hqc_kem_mem reads are now registered (1-cycle latency). This
// module is re-pipelined so the MACC/compare use the DELAYED data:
//   S_STREAM : read-ahead / write-behind. The read pointer `base` drives the b
//     and acc READ addresses; one cycle later the returned words belong to the
//     write pointer `base_wr` (= base delayed). The MACC runs on those and writes
//     acc via a SEPARATE write address coarse+base_wr. Since base steps by P,
//     read and write addresses are always P apart -> disjoint -> no forwarding.
//     A `str_valid` fill flag suppresses the first (no-data) write; one DRAIN
//     cycle flushes the last group before S_LOAD/S_RED0 (so the next coarse never
//     races an in-flight write).
//   S_RED0..3 : the three acc reads (t0 low, t1, t2 high) each gain a 1-cycle
//     read wait -- drive addr in one state, capture the registered data in the
//     next; S_RED3 forms redv and writes o.
// The hqc_macc_stage datapath is purely combinational and UNCHANGED; only WHICH
// cycle its inputs/outputs are valid changed.
//
// cycles/mult ~ clr + weight*(1 + ceil((NWORDS+1)/P) + 1) + 4*ceil(NWORDS/P) + 1.
// -----------------------------------------------------------------------------
module hqc_sparse_mul_p #(
    parameter int N      = 17669,
    parameter int NWORDS = 553,
    parameter int MAX_W  = 75,
    parameter int LOGN   = 15,
    parameter int W      = 32,
    parameter int P      = 4
) (
    input  logic                          clk,
    input  logic                          rst_n,
    input  logic                          start,
    input  logic [$clog2(MAX_W+1)-1:0]    weight,
    output logic                          idx_re,
    output logic [6:0]                    idx_addr,
    input  logic [LOGN-1:0]               idx_rdata,
    input  logic                          idx_rvalid,

    output logic [P*$clog2(NWORDS)-1:0]   b_addr_flat,
    input  logic [P*W-1:0]                b_rdata_flat,

    output logic [P*$clog2(2*NWORDS)-1:0] acc_addr_flat,   // acc READ address
    input  logic [P*W-1:0]                acc_rdata_flat,
    output logic [P*$clog2(2*NWORDS)-1:0] acc_waddr_flat,  // acc WRITE address
    output logic [P-1:0]                  acc_we,
    output logic [P*W-1:0]                acc_wdata_flat,

    output logic [P*$clog2(NWORDS)-1:0]   o_addr_flat,
    output logic [P-1:0]                  o_we,
    output logic [P*W-1:0]                o_wdata_flat,

    output logic                          busy,
    output logic                          done
);
    localparam int ACC_DEPTH = 2*NWORDS;
    localparam int AW_B   = $clog2(NWORDS);
    localparam int AW_ACC = $clog2(ACC_DEPTH);
    localparam int LOG_W  = $clog2(W);
    localparam int BW     = $clog2(ACC_DEPTH) + 2;     // base counter (steps of P)
    localparam int RMOD   = N % W;
    localparam logic [W-1:0] MASK_LAST =
        (RMOD == 0) ? {W{1'b1}} : ((W'(1) << RMOD) - W'(1));

    typedef enum logic [3:0] {S_IDLE, S_CLR, S_LOAD, S_IDX_WAIT, S_STREAM,
                              S_RED0, S_RED1, S_RED2, S_RED3, S_DONE} state_t;
    state_t state;

    logic [BW-1:0]              base;      // read pointer (drives read addresses)
    logic [BW-1:0]              base_wr;   // write pointer (= base delayed 1 cycle)
    logic                      str_valid; // write stage holds valid data
    logic                      str_last;  // last read issued -> next cycle drains
    logic [$clog2(MAX_W+1)-1:0] k;
    logic [AW_ACC-1:0]          coarse;
    logic [LOG_W-1:0]           fine;
    logic [W-1:0]              prev_boundary;
    logic [W-1:0]              t0 [P];
    logic [W-1:0]              t1 [P];

    assign idx_re = (state == S_LOAD);
    assign idx_addr = k[6:0];

    // ---- stream datapath = verified MACC stage (cur aligned to base_wr) ----
    logic [P*W-1:0] cur_msk_flat, stream_out;
    hqc_macc_stage #(.W(W), .P(P)) u_macc (
        .cur_flat(cur_msk_flat), .acc_in_flat(acc_rdata_flat),
        .prev0(prev_boundary), .fine(fine), .acc_out_flat(stream_out));

    // -------------------------------------------------------------- outputs
    integer p;
    logic [BW-1:0] mpr, mpw;
    logic [W-1:0]  t2p, redv;
    always_comb begin
        b_addr_flat    = '0;
        acc_addr_flat  = '0;
        acc_waddr_flat = '0;
        acc_we         = '0;
        acc_wdata_flat = '0;
        o_addr_flat    = '0;
        o_we           = '0;
        o_wdata_flat   = '0;
        cur_msk_flat   = '0;
        busy = (state != S_IDLE);
        done = (state == S_DONE);

        // masked current dense words aligned to the WRITE pointer base_wr: b_rdata
        // returned this cycle corresponds to addresses driven last cycle (base_wr).
        for (p = 0; p < P; p++) begin
            mpw = base_wr + BW'(p);
            cur_msk_flat[p*W +: W] = (mpw < BW'(NWORDS)) ? b_rdata_flat[p*W +: W] : '0;
        end

        unique case (state)
            S_CLR: for (p = 0; p < P; p++) begin
                mpw = base + BW'(p);
                acc_waddr_flat[p*AW_ACC +: AW_ACC] = mpw[AW_ACC-1:0];
                acc_we[p]    = (mpw < BW'(ACC_DEPTH));
                acc_wdata_flat[p*W +: W] = '0;
            end

            S_STREAM: begin
                // READ stage: drive b + acc read addresses from the read pointer
                for (p = 0; p < P; p++) begin
                    mpr = base + BW'(p);
                    b_addr_flat[p*AW_B +: AW_B]       = (mpr < BW'(NWORDS)) ? mpr[AW_B-1:0] : '0;
                    acc_addr_flat[p*AW_ACC +: AW_ACC] = coarse + mpr[AW_ACC-1:0];
                end
                // WRITE stage: MACC result (from delayed data) to base_wr address
                for (p = 0; p < P; p++) begin
                    mpw = base_wr + BW'(p);
                    acc_waddr_flat[p*AW_ACC +: AW_ACC] = coarse + mpw[AW_ACC-1:0];
                    acc_we[p]                          = str_valid && (mpw <= BW'(NWORDS));
                    acc_wdata_flat[p*W +: W]           = stream_out[p*W +: W];
                end
            end

            S_RED0: for (p = 0; p < P; p++) begin       // drive t0 (low) read
                mpr = base + BW'(p);
                acc_addr_flat[p*AW_ACC +: AW_ACC] = mpr[AW_ACC-1:0];
            end
            S_RED1: for (p = 0; p < P; p++) begin       // drive t1 read (t0 captured)
                mpr = base + BW'(p);
                acc_addr_flat[p*AW_ACC +: AW_ACC] = mpr[AW_ACC-1:0] + AW_ACC'(NWORDS-1);
            end
            S_RED2: for (p = 0; p < P; p++) begin       // drive t2 read (t1 captured)
                mpr = base + BW'(p);
                acc_addr_flat[p*AW_ACC +: AW_ACC] = mpr[AW_ACC-1:0] + AW_ACC'(NWORDS);
            end
            S_RED3: for (p = 0; p < P; p++) begin       // t2p valid -> redv + o write
                mpw  = base + BW'(p);
                t2p  = acc_rdata_flat[p*W +: W];
                redv = t0[p] ^ (t1[p] >> RMOD) ^ (t2p << (W-RMOD));
                o_addr_flat[p*AW_B +: AW_B] = mpw[AW_B-1:0];
                o_we[p]                     = (mpw < BW'(NWORDS));
                o_wdata_flat[p*W +: W] =
                    (mpw == BW'(NWORDS-1)) ? (redv & MASK_LAST) : redv;
            end
            default: ;
        endcase
    end

    // ------------------------------------------------------------------ state
    integer q;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; base <= '0; base_wr <= '0; k <= '0;
            coarse <= '0; fine <= '0; str_valid <= 1'b0; str_last <= 1'b0;
            // [R16] prev_boundary/t0/t1 are datapath regs (written before read) -> no reset
        end else begin
            unique case (state)
                S_IDLE: if (start) begin base <= '0; state <= S_CLR; end

                S_CLR: if (base + BW'(P) >= BW'(ACC_DEPTH)) begin
                           k <= '0; state <= S_LOAD;
                       end else base <= base + BW'(P);

                S_LOAD: state <= S_IDX_WAIT;

                S_IDX_WAIT: if (idx_rvalid) begin
                    coarse        <= idx_rdata[LOGN-1:LOG_W];
                    fine          <= idx_rdata[LOG_W-1:0];
                    prev_boundary <= '0;
                    base          <= '0;
                    base_wr       <= '0;
                    str_valid     <= 1'b0;   // fill: first cycle has no data yet
                    str_last      <= 1'b0;
                    state         <= S_STREAM;
                end

                S_STREAM: begin
                    // advance the write pointer to follow the read pointer, and
                    // roll the group boundary from the just-processed write group.
                    base_wr <= base;
                    if (str_valid) prev_boundary <= cur_msk_flat[(P-1)*W +: W];

                    if (str_last) begin
                        // DRAIN cycle: the last group (base_wr) was written above.
                        str_valid <= 1'b0;
                        str_last  <= 1'b0;
                        if (k + 1 < weight) begin k <= k + 1'b1; state <= S_LOAD; end
                        else begin base <= '0; state <= S_RED0; end
                    end else if (base + BW'(P) > BW'(NWORDS)) begin
                        // last read issued this cycle; hold base so the drain
                        // re-read stays in range, then flush next cycle.
                        str_last  <= 1'b1;
                        str_valid <= 1'b1;
                    end else begin
                        base      <= base + BW'(P);
                        str_valid <= 1'b1;
                    end
                end

                S_RED0: state <= S_RED1;                 // t0 read in flight
                S_RED1: begin                            // capture t0, t1 read issued
                    for (q = 0; q < P; q++) t0[q] <= acc_rdata_flat[q*W +: W];
                    state <= S_RED2;
                end
                S_RED2: begin                            // capture t1, t2 read issued
                    for (q = 0; q < P; q++) t1[q] <= acc_rdata_flat[q*W +: W];
                    state <= S_RED3;
                end
                S_RED3: if (base + BW'(P) >= BW'(NWORDS)) state <= S_DONE;
                        else begin base <= base + BW'(P); state <= S_RED0; end

                S_DONE: state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
