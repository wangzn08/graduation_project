// -----------------------------------------------------------------------------
// hqc_sample2_core : EXACT copy of hqc_sample2's support1 (rejection) sampling
// FSM, with the internal hqc_xof REMOVED. The 64-bit SHAKE word stream now comes
// from an EXTERNAL shared sponge via the xof-compatible handshake ports
//   xinit (init pulse), wword/wvalid (word + level), wack (advance pulse), xbusy.
// All sampling logic (states, Barrett reduce, dedup, packing) is byte-for-byte
// identical to hqc_sample2 -- only the randomness source changed. NROUNDS kept
// (2 = (y,x) keygen; 1 = (y) decaps).
// -----------------------------------------------------------------------------
module hqc_sample2_core #(
    parameter int N      = 17669,
    parameter int OMEGA  = 66,
    parameter int LOGN   = 15,
    parameter int MAX_W  = 75,          // output slot count (multiplier width)
    parameter int NROUNDS = 2,          // 2 = (y,x) for keygen; 1 = (y) for decaps
    parameter longint N_MU   = 243079,
    parameter longint THRESH = 16767881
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
    localparam int RBS = 3*OMEGA;               // bytes per refill request (used)
    localparam int NW  = (RBS + 7)/8;            // 27 words per refill
    localparam int REFILL_BYTES = NW*8;           // 216 bytes; last 18 are discarded

    logic [2:0] byte_idx;
    logic [$clog2(REFILL_BYTES)-1:0] refill_byte;
    logic [1:0] cand_fill;
    logic [23:0] cand_shift, cand_q;
    logic discard_refill;
    logic [$clog2(OMEGA+1)-1:0] i;               // accepted count this round
    logic round;                                 // 0 = y, 1 = x

    // Candidate bytes are consumed in SHAKE stream order and assembled big-endian.
    logic [7:0] stream_byte;
    assign stream_byte = wword[byte_idx*8 +: 8];

    // barrett_reduce(cand)
    (* use_dsp = "no" *) logic [41:0] qprod;
    logic [9:0] q; logic [31:0] r0; logic [LOGN-1:0] red;
    assign qprod = cand_q * N_MU[17:0];
    assign q     = qprod[41:32];
    assign r0    = cand_q - q * N[15:0];
    assign red   = (r0 >= N) ? (r0 - N) : r0[LOGN-1:0];

    // Scan the accepted support one entry per cycle. The old parallel compare
    // synthesized into a long priority chain (up to 66 entries) and missed the
    // 50 MHz target; this preserves the rejection-sampling sequence exactly.
    logic [$clog2(OMEGA+1)-1:0] check_k;

    typedef enum logic [3:0] {S_IDLE,S_INIT,S_FETCH,S_CAND,S_CHECK_REQ,
                              S_CHECK_WAIT,S_ACCEPT,S_PACK,S_DONE} st_t;
    st_t st;
    assign wack = (st==S_FETCH) && wvalid && (byte_idx==3'd7);
    assign idx_re = (st == S_CHECK_REQ);
    assign idx_rbank = {2'b0, round};
    assign idx_raddr = check_k[6:0];
    assign idx_we = (st == S_ACCEPT);
    assign idx_wbank = {2'b0, round};
    assign idx_waddr = i[6:0];
    assign idx_wdata = red;

    logic done_r; assign done = done_r;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st<=S_IDLE; xinit<=0; done_r<=0; round<=0; i<=0;
            byte_idx<=0; refill_byte<=0; cand_fill<=0; discard_refill<=0; check_k<=0;
        end else begin
            xinit<=0; done_r<=0;
            unique case (st)
                S_IDLE: if (start) begin
                            xinit<=1; round<=0; i<=0; byte_idx<=0; refill_byte<=0;
                            cand_fill<=0; discard_refill<=0; st<=S_INIT;
                        end
                S_INIT: st<=S_FETCH;
                S_FETCH: if (wvalid) begin
                    if (!discard_refill && refill_byte < RBS) begin
                        cand_shift <= {cand_shift[15:0], stream_byte};
                        if (cand_fill == 2) begin
                            cand_q <= {cand_shift[15:0], stream_byte};
                            cand_fill <= 0;
                            st <= S_CAND;
                        end else cand_fill <= cand_fill + 1'b1;
                    end
                    if (byte_idx == 3'd7) byte_idx <= 0;
                    else byte_idx <= byte_idx + 1'b1;
                    if (refill_byte == REFILL_BYTES-1) begin
                        refill_byte <= 0;
                        cand_fill <= 0;
                        discard_refill <= 0;
                    end else refill_byte <= refill_byte + 1'b1;
                end
                S_CAND: begin
                    if (cand_q >= THRESH) st <= S_FETCH;
                    else if (i == 0) st <= S_ACCEPT;
                    else begin check_k <= 0; st <= S_CHECK_REQ; end
                end
                S_CHECK_REQ: st <= S_CHECK_WAIT;
                S_CHECK_WAIT: if (idx_rvalid) begin
                    if (idx_rdata == red) st <= S_FETCH;
                    else if (check_k + 1'b1 == i) st <= S_ACCEPT;
                    else begin check_k <= check_k + 1'b1; st <= S_CHECK_REQ; end
                end
                S_ACCEPT: begin
                    if (i==OMEGA-1) st<=S_PACK;
                    else begin i<=i+1; st<=S_FETCH; end
                end
                S_PACK: begin
                            if (round != (NROUNDS-1)) begin
                                round<=round+1'b1; i<=0;
                                discard_refill <= (refill_byte != 0);
                                st<=S_FETCH;
                            end else begin
                                done_r<=1'b1; st<=S_DONE;
                            end
                        end
                S_DONE: st<=S_IDLE;
                default: st<=S_IDLE;
            endcase
        end
    end
endmodule
