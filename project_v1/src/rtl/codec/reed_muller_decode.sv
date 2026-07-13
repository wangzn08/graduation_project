// -----------------------------------------------------------------------------
// reed_muller_decode : duplicated RM(1,7) decoder via Fast Hadamard Transform.
// Per block (one RS symbol): expand_and_sum the MULT copies -> 128 small ints;
// 7-pass FHT butterfly; transform[0] -= 64*MULT; argmax|.| (find_peaks) ->
// message byte = peak_pos | (peak_val>0 ? 128 : 0). Bit-exact vs C.
// Defaults hqc-1: N1=46, N2=384, MULT=3.
// -----------------------------------------------------------------------------
module reed_muller_decode #(
    parameter int N1     = 46,
    parameter int N2     = 384,
    parameter int MULT   = 3,
    parameter int STREAM = 0            // 0: flat cdw_flat ; 1: block-serial bank read
) (
    input  logic              clk,
    input  logic              rst_n,
    input  logic              start,
    input  logic [N1*N2-1:0]  cdw_flat,   // used when STREAM==0
    // block-serial codeword read (STREAM==1): drive cdw_addr, the addressed 64-bit
    // word returns on cdw_word ONE cycle later (registered/BRAM-style read). Left
    // unconnected (and unused) when STREAM==0.
    output logic [9:0]        cdw_addr,
    input  logic [63:0]       cdw_word,
    output logic [N1*8-1:0]   msg_flat,
    output logic              busy,
    output logic              done
);
    localparam int NBW = N2/64;         // 64-bit words per block (384/64 = 6)
    logic signed [15:0] had [0:127];
    logic [$clog2(N1+1)-1:0] bi;        // block index
    logic [2:0]  pass;                  // FHT pass 0..6
    logic [3:0]  wl;                    // STREAM: word-load counter (0..NBW)
    logic [N2-1:0] blk;                 // STREAM: the currently loaded block
    logic [N1*8-1:0] msg_r;
    assign msg_flat = msg_r;

    // block source: loaded block reg (STREAM) or a slice of the flat codeword.
    wire [N2-1:0] blk_src = (STREAM != 0) ? blk : cdw_flat[bi*N2 +: N2];
    // STREAM: address the bank word bi*NBW + wl (issue pointer)
    assign cdw_addr = 10'(bi) * NBW + 10'(wl);

    typedef enum logic [2:0] {R_IDLE, R_LOAD, R_INIT, R_HAD, R_PEAK, R_DONE} st_t;
    st_t st;

    // expand_and_sum for the current block: exp[p] = sum_c block[c*128+p]
    function automatic logic signed [15:0] expsum(input int p);
        logic [15:0] s; s = '0;
        for (int c = 0; c < MULT; c++) s += blk_src[c*128 + p] ? 16'd1 : 16'd0;
        return $signed(s);
    endfunction

    // one FHT pass (combinational next-state)
    logic signed [15:0] nhad [0:127];
    always_comb begin
        for (int j = 0; j < 64; j++) begin
            nhad[j]      = had[2*j] + had[2*j+1];
            nhad[j+64]   = had[2*j] - had[2*j+1];
        end
    end

    // find_peaks: BALANCED-TREE first-argmax of |had[q]| over q=0..127 (lowest q
    // wins ties). 7-level structural tree — a sequential scan instead ripples into
    // a 128-deep comparator chain (~110 ns crit path under DC; see README §4).
    // Key = {|val|, ~q}: one max() picks max-abs, then (via ~q) min index. Keys are
    // unique (the ~q field), so `>=` is exact. Carry the sign bit (val>0) for the
    // message byte. Bit-exact with the original scan.  Node i: kids 2i, 2i+1; root=1.
    logic [23:0] tkey [1:255];
    logic        tsgn [1:255];
    genvar gi;
    generate
        for (gi = 0; gi < 128; gi++) begin : g_leaf
            wire signed [15:0] lv = (gi==0) ? (had[0] - 16'(64*MULT)) : had[gi];
            wire [15:0]        la = lv[15] ? (-lv) : lv;
            assign tkey[128+gi] = {la, ~gi[7:0]};      // higher key: bigger |val|, then lower q
            assign tsgn[128+gi] = (lv > 0);
        end
        for (gi = 1; gi < 128; gi++) begin : g_node
            wire sel = (tkey[2*gi] >= tkey[2*gi+1]);
            assign tkey[gi] = sel ? tkey[2*gi] : tkey[2*gi+1];
            assign tsgn[gi] = sel ? tsgn[2*gi] : tsgn[2*gi+1];
        end
    endgenerate
    logic       best_sgn;
    logic [7:0] best_pos;
    assign best_sgn = tsgn[1];
    assign best_pos = ~tkey[1][7:0];                   // recover q from the ~q field

    assign busy = (st != R_IDLE) && (st != R_DONE);
    assign done = (st == R_DONE);

    integer p;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) st <= R_IDLE;
        else unique case (st)
            R_IDLE: if (start) begin bi <= '0; wl <= '0; st <= (STREAM != 0) ? R_LOAD : R_INIT; end
            // STREAM: pipelined block load. cdw_addr = bi*NBW+wl (issue pointer);
            // the word returns 1 cycle later, so capture blk[wl-1] while issuing wl.
            R_LOAD: begin
                if (wl != 0) blk[(wl-1)*64 +: 64] <= cdw_word;
                if (wl == NBW[3:0]) st <= R_INIT;
                else wl <= wl + 4'd1;
            end
            R_INIT: begin
                for (p = 0; p < 128; p++) had[p] <= expsum(p);
                pass <= '0; st <= R_HAD;
            end
            R_HAD: begin
                for (p = 0; p < 128; p++) had[p] <= nhad[p];
                if (pass == 3'd6) st <= R_PEAK; else pass <= pass + 1'b1;
            end
            R_PEAK: begin
                // 1-cycle balanced-tree argmax (was a 128-cycle serial scan)
                msg_r[8*bi +: 8] <= {best_sgn, best_pos[6:0]};
                if (bi == N1-1) st <= R_DONE;
                else begin bi <= bi + 1'b1; wl <= '0; st <= (STREAM != 0) ? R_LOAD : R_INIT; end
            end
            R_DONE: st <= R_IDLE;
            default: st <= R_IDLE;
        endcase
    end
endmodule
