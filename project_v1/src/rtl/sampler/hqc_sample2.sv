// -----------------------------------------------------------------------------
// hqc_sample2 : chained support1 (rejection) sampler for keygen.
// Mirrors C: xof_init(seed_dk); vect_sample_fixed_weight1(y,OMEGA);
//                                vect_sample_fixed_weight1(x,OMEGA);
// vect_generate_random_support1 = uniform rejection sampling:
//   refill: xof_get_bytes(rand, 3*OMEGA)  (consumes roundup8(3*OMEGA) stream
//           bytes = NW words; first NW-? ... here 3*66=198 -> 200B = 25 words)
//   per candidate: 3 bytes big-endian  c = b[j]<<16 | b[j+1]<<8 | b[j+2]
//                  reject while c >= UTILS_REJECTION_THRESHOLD
//                  c = barrett_reduce(c)   (mod N, mu = floor(2^32/N))
//                  reject (retry, same slot) if duplicate of an earlier index
// Two supports (y then x) share ONE continuing xof stream (no re-init between).
// Outputs y_idx_flat, x_idx_flat (sparse indices, weight OMEGA). Defaults hqc-1.
// -----------------------------------------------------------------------------
module hqc_sample2 #(
    parameter int N      = 17669,
    parameter int OMEGA  = 66,
    parameter int LOGN   = 15,
    parameter int MAX_W  = 75,          // output slot count (multiplier width)
    parameter int NROUNDS = 2,          // 2 = (y,x) for keygen; 1 = (y) for decaps
    parameter longint N_MU   = 243079,
    parameter longint THRESH = 16767881
) (
    input  logic                  clk, rst_n, start,
    input  logic [255:0]          seed,           // seed_dk
    output logic [MAX_W*LOGN-1:0] y_idx_flat,
    output logic [MAX_W*LOGN-1:0] x_idx_flat,
    output logic                  done
);
    localparam int RBS = 3*OMEGA;               // bytes per refill request (used)
    localparam int NW  = (RBS + 7)/8;            // words squeezed per refill
    localparam int BUFB = NW*64;

    // ---- streaming SHAKE256 XOF ----
    logic xinit, wvalid, wack, xbusy; logic [63:0] wword;
    hqc_xof u_xof (.clk,.rst_n,.init(xinit),.seed(seed),
                   .word_out(wword),.word_valid(wvalid),.word_ack(wack),.busy(xbusy));

    logic [BUFB-1:0] buf_bits;                   // current refill (little-endian bytes)
    logic [$clog2(NW+1)-1:0] wc;                 // refill word counter
    logic [$clog2(RBS+1)-1:0] jb;                // byte offset into refill (0..RBS)
    logic [$clog2(OMEGA+1)-1:0] i;               // accepted count this round
    logic round;                                 // 0 = y, 1 = x
    logic [LOGN-1:0] cur [0:OMEGA-1];            // accepted indices this round

    // candidate: 3 bytes big-endian from buf at offset jb
    logic [23:0] field, cand;
    assign field = buf_bits[jb*8 +: 24];
    assign cand  = {field[7:0], field[15:8], field[23:16]};

    // barrett_reduce(cand)
    (* use_dsp = "no" *) logic [41:0] qprod;
    logic [9:0] q; logic [31:0] r0; logic [LOGN-1:0] red;
    assign qprod = cand * N_MU[17:0];
    assign q     = qprod[41:32];
    assign r0    = cand - q * N[15:0];
    assign red   = (r0 >= N) ? (r0 - N) : r0[LOGN-1:0];

    // parallel duplicate check of red against cur[0..i-1]
    logic dup;
    always_comb begin
        dup = 1'b0;
        for (int k = 0; k < OMEGA; k++)
            if (k < i && cur[k] == red) dup = 1'b1;
    end

    typedef enum logic [2:0] {S_IDLE,S_INIT,S_REFILL,S_CAND,S_PACK,S_DONE} st_t;
    st_t st;
    assign wack = (st==S_REFILL) && wvalid;

    logic done_r; assign done = done_r;

    integer p;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st<=S_IDLE; xinit<=0; done_r<=0; round<=0; i<=0; jb<=RBS[$bits(jb)-1:0]; wc<=0;
            y_idx_flat<='0; x_idx_flat<='0;
        end else begin
            xinit<=0; done_r<=0;
            unique case (st)
                S_IDLE: if (start) begin xinit<=1; round<=0; i<=0; jb<=RBS[$bits(jb)-1:0]; st<=S_INIT; end
                S_INIT: begin wc<=0; st<=S_REFILL; end       // wait for xof, then refill
                S_REFILL: if (wvalid) begin
                            buf_bits[wc*64 +: 64] <= wword;
                            if (wc==NW-1) begin wc<=0; jb<=0; st<=S_CAND; end
                            else wc<=wc+1;
                        end
                S_CAND: begin
                            if (jb == RBS[$bits(jb)-1:0]) begin wc<=0; st<=S_REFILL; end
                            else begin
                                jb <= jb + 3;
                                if (cand >= THRESH) begin
                                    /* reject: just advance jb (handled above) */
                                end else if (!dup) begin
                                    cur[i] <= red;
                                    if (i==OMEGA-1) st<=S_PACK; else i<=i+1;
                                end
                                // dup or reject -> stay in S_CAND, jb advanced
                            end
                        end
                S_PACK: begin
                            for (p=0;p<OMEGA;p++) begin
                                if (round==1'b0) y_idx_flat[p*LOGN +: LOGN] <= cur[p];
                                else             x_idx_flat[p*LOGN +: LOGN] <= cur[p];
                            end
                            if (round != (NROUNDS-1)) begin
                                round<=round+1'b1; i<=0; jb<=RBS[$bits(jb)-1:0]; st<=S_CAND;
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
