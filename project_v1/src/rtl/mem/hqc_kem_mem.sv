// -----------------------------------------------------------------------------
// hqc_kem_mem : the ONE shared dense-vector store for the unified KEM engine.
//
// Replaces the three private per-op vector sets (h/s/y/x/u/v/...) with a single
// bank of memories time-shared across modes. Two access faces:
//
//  (1) Multiplier face -- the P-ported b/acc/o interface that hqc_sparse_mul_p
//      expects (same shape as the inline arrays in hqc_pke_keygen.sv:39-57):
//        b   : P sync reads of the DENSE operand   (aliased to a named bank)
//        o   : P writes      of the RESULT          (aliased to a named bank)
//        acc : P sync reads + P writes, 2*NWORDS scratch accumulator (private)
//      `b_bank_sel`/`o_bank_sel` point the multiplier's b/o ports at any named
//      bank WITHOUT duplicating storage -- this aliasing is the whole memory-
//      sharing trick (the dense operand and result are just named vectors).
//
//  (2) Sequencer face -- a generic one-word read/write port into any named bank
//      (load inputs, move vectors, read outputs).
//
// [BRAM PHASE 1] The three read faces (b, acc, seq) are SYNCHRONOUS: the
// addressed word is sampled at posedge and appears on the *_rdata output ONE
// cycle later (registered read, BRAM-style). Read-during-write to the SAME
// address returns OLD data ("read-first", the simple-dual-port BRAM default).
// The acc face carries a SEPARATE write address (acc_waddr_flat) so the
// multiplier can read-ahead / write-behind: in the S_STREAM RMW the read
// pointer leads the write pointer by P words, so read and write addresses are
// always disjoint and no forwarding is needed.
//
// [BRAM PHASE 2] Storage is restructured into P word-interleaved sub-banks so
// each physical RAM has <=1 write port + 1 registered read port = simple-dual-
// port, and is tagged (* ram_style = "block" *) so Xilinx Vivado infers BRAM.
// Word w maps to physical (sub-bank = w % P, offset = w / P); for P in {2,4,8}
// these are free bit-slices, correct for any P. Two shapes:
//
//   * bank_ps (named banks: b read / o write / seq R/W) -- LANE-ALIGNED, NO
//     crossbar. The b-read and o-write lanes are aligned: lane p always touches
//     word == p (mod P) (base steps by P), so lane p wires straight to sub-bank
//     p. Per physical sub-bank [bank][p] the single WRITE port is muxed between
//     its o-lane write and the seq write (never fire the same cycle per the
//     schedule; o priority), and the single registered READ port between its
//     b-lane read and the seq read (mul vs top never overlap; b priority -- when
//     seq is meaningfully read seq_bank != b_bank_sel so b never hijacks it, and
//     during a mul only b is consumed). The bank-select mux moves to the OUTPUT
//     (registered b_bank_sel/seq_bank/seq_addr pick among the per-sub-bank read
//     regs), keeping the SAME 1-cycle read latency as phase 1.
//
//   * acc_ps (P read + P write RMW) -- needs a P x P CROSSBAR. The acc lanes are
//     NOT lane-aligned: the `coarse` offset rotates lane->bank. But the P
//     addresses in any cycle are P-consecutive (distinct mod P), so each
//     physical bank is hit by exactly one lane. Read: drive each phys bank from
//     the lane whose addr%P==bank, register the P bank outputs AND the per-lane
//     bank-select, then combinationally route accr[sel_q[p]] -> lane p (the
//     registered selector reproduces the routing valid when the read issued ->
//     same 1-cycle latency). Write: a combinational P->P crossbar routes each
//     lane's we/offset/wdata to phys bank acc_waddr%P.
//
// Ports are UNCHANGED and behaviour is BIT-EXACT vs phase 1 (only the storage
// shape changed); the register arrays that lack reset are datapath regs written
// before read (R16).
// -----------------------------------------------------------------------------
module hqc_kem_mem #(
    parameter int N      = 17669,
    parameter int NWORDS = 277,
    parameter int W      = 64,
    // P default tracks the sim's PVAL define. Only matters for the PARAMLESS
    // gate-netlist re-attach (hqc_kem_mem is black-boxed in synth): the netlist
    // drives P-width ports, so the behavioral model must match. In RTL the top
    // always passes .P explicitly, so this default is unused there.
`ifdef PVAL
    parameter int P      = `PVAL,
`else
    parameter int P      = 8,
`endif
    parameter int NBANK  = 16,
    // 1: flatten named banks into one memory per P lane. The multiplier and
    // sequencer are mutually exclusive owners of its synchronous read port.
    parameter bit PACKED_BANKS = 1'b1
) (
    input  logic clk, rst_n,
    // ---- multiplier P-ported face (mem is the storage; the multiplier drives addr/we/wdata)
    input  logic [P*$clog2(NWORDS)-1:0]   b_addr_flat,
    output logic [P*W-1:0]                b_rdata_flat,
    input  logic [P*$clog2(2*NWORDS)-1:0] acc_addr_flat,   // acc READ address
    output logic [P*W-1:0]                acc_rdata_flat,
    input  logic [P*$clog2(2*NWORDS)-1:0] acc_waddr_flat,  // acc WRITE address (BRAM phase 1)
    input  logic [P-1:0]                  acc_we,
    input  logic [P*W-1:0]                acc_wdata_flat,
    input  logic [P*$clog2(NWORDS)-1:0]   o_addr_flat,
    input  logic [P-1:0]                  o_we,
    input  logic [P*W-1:0]                o_wdata_flat,
    // ---- bank aliasing: which named bank backs the multiplier b (read) and o (write)
    input  logic [$clog2(NBANK)-1:0]      b_bank_sel,
    input  logic [$clog2(NBANK)-1:0]      o_bank_sel,
    input  logic                          mul_read_en,
    // ---- sequencer generic face: one W-word read/write into a named bank
    input  logic [$clog2(NBANK)-1:0]      seq_bank,
    input  logic [$clog2(NWORDS)-1:0]     seq_addr,
    input  logic                          seq_we,
    input  logic [W-1:0]                  seq_wdata,
    output logic [W-1:0]                  seq_rdata
);
    localparam int AWB    = $clog2(NWORDS);          // named-bank word address width
    localparam int AWA    = $clog2(2*NWORDS);        // accumulator word address width
    localparam int BSW    = $clog2(NBANK);           // bank-select width
    localparam int BDEPTH = (NWORDS + P - 1) / P;    // words per named sub-bank
    localparam int ADEPTH = (2*NWORDS + P - 1) / P;  // words per acc sub-bank
    localparam int BDW    = (BDEPTH <= 1) ? 1 : $clog2(BDEPTH);
    localparam int ADW    = (ADEPTH <= 1) ? 1 : $clog2(ADEPTH);
    localparam int PW     = (P      <= 1) ? 1 : $clog2(P);

    // =========================================================================
    //  (a) NAMED BANKS : P word-interleaved sub-banks per bank (lane-aligned)
    // =========================================================================
    // Word w of bank bk lives at bank_ps[bk][w % P][w / P].
    // per-sub-bank registered read output (bank-select mux is on the OUTPUT side)
    generate if (!PACKED_BANKS) begin : g_unpacked
    logic [W-1:0] rd_reg [0:NBANK-1][0:P-1];

    genvar gb, gp;
        for (gb = 0; gb < NBANK; gb++) begin : g_bank
            for (gp = 0; gp < P; gp++) begin : g_sub
                // Keep each physical RAM in a fixed generate scope. Vivado does
                // not infer BRAM reliably from a dynamically indexed outer
                // dimension, even when every write process uses constant gb/gp.
                (* ram_style = "block" *) logic [W-1:0] mem [0:BDEPTH-1];
                logic [W-1:0] mem_rdata;
                logic           wr_en;
                logic [BDW-1:0] wr_off;
                logic [W-1:0]   wr_dat;
                logic [BDW-1:0] rd_off;
                logic           o_hit, sq_hit;

                // single WRITE port : o-lane gp (priority) muxed with seq write.
                // They never target this sub-bank the same cycle (schedule).
                always_comb begin
                    o_hit  = (o_bank_sel == BSW'(gb)) && o_we[gp];
                    sq_hit = (seq_bank   == BSW'(gb)) && seq_we &&
                             ((seq_addr % P) == gp);
                    wr_en  = o_hit || sq_hit;
                    if (o_hit) begin
                        wr_off = BDW'(o_addr_flat[gp*AWB +: AWB] / P);
                        wr_dat = o_wdata_flat[gp*W +: W];
                    end else begin
                        wr_off = BDW'(seq_addr / P);
                        wr_dat = seq_wdata;
                    end
                end

                // single READ port : b-lane gp (priority) muxed with seq read.
                // When a seq read is consumed, seq_bank != b_bank_sel, so b never
                // steals it; during a mul only b_rdata is consumed.
                always_comb begin
                    if (b_bank_sel == BSW'(gb))
                        rd_off = BDW'(b_addr_flat[gp*AWB +: AWB] / P);
                    else if ((seq_bank == BSW'(gb)) && ((seq_addr % P) == gp))
                        rd_off = BDW'(seq_addr / P);
                    else
                        rd_off = '0;
                end

                // 1 write + 1 registered read  ->  simple-dual-port BRAM
                always_ff @(posedge clk) begin
                    if (wr_en) mem[wr_off] <= wr_dat;
                    mem_rdata <= mem[rd_off];
                end
                assign rd_reg[gb][gp] = mem_rdata;
            end
        end

    // registered output selectors : reproduce the bank/word valid when the read
    // was issued (registered read -> 1-cycle latency, phase-1 identical).
    logic [BSW-1:0] b_bank_sel_q, seq_bank_q;
    logic [AWB-1:0] seq_addr_q;
    always_ff @(posedge clk) begin
        b_bank_sel_q <= b_bank_sel;
        seq_bank_q   <= seq_bank;
        seq_addr_q   <= seq_addr;
    end

    // OUTPUT crossbar (combinational after the read reg): lane p <- sub-bank p of
    // the selected named bank; seq <- the routed sub-bank of its bank.
    always_comb begin
        for (int p = 0; p < P; p++)
            b_rdata_flat[p*W +: W] = rd_reg[b_bank_sel_q][p];
        seq_rdata = rd_reg[seq_bank_q][seq_addr_q % P];
    end
    end else begin : g_packed
        localparam int MD  = NBANK * BDEPTH;
        localparam int MDW = (MD <= 1) ? 1 : $clog2(MD);

        logic [W-1:0] rd [0:P-1];
        logic [MDW-1:0] wr_addr [0:P-1], rd_addr [0:P-1];
        logic [P-1:0] wr_en;
        logic [W-1:0] wr_data [0:P-1];
        logic [PW-1:0] seq_lane_q;

        // A small constant table avoids synthesizing bank*BDEPTH as a general
        // multiplier when DSP use is disabled.
        function automatic logic [MDW-1:0] bank_base(input logic [BSW-1:0] bank);
            begin
                case (bank)
                    0:  bank_base = MDW'(0*BDEPTH);
                    1:  bank_base = MDW'(1*BDEPTH);
                    2:  bank_base = MDW'(2*BDEPTH);
                    3:  bank_base = MDW'(3*BDEPTH);
                    4:  bank_base = MDW'(4*BDEPTH);
                    5:  bank_base = MDW'(5*BDEPTH);
                    6:  bank_base = MDW'(6*BDEPTH);
                    7:  bank_base = MDW'(7*BDEPTH);
                    8:  bank_base = MDW'(8*BDEPTH);
                    9:  bank_base = MDW'(9*BDEPTH);
                    10: bank_base = MDW'(10*BDEPTH);
                    11: bank_base = MDW'(11*BDEPTH);
                    12: bank_base = MDW'(12*BDEPTH);
                    13: bank_base = MDW'(13*BDEPTH);
                    14: bank_base = MDW'(14*BDEPTH);
                    15: bank_base = MDW'(15*BDEPTH);
                    default: bank_base = '0;
                endcase
            end
        endfunction

        always_comb begin
            for (int p = 0; p < P; p++) begin
                // The original schedule gives the multiplier write priority.
                // A sequencer write targets one physical lane; simultaneous
                // writes to different lanes remain independent RAM writes.
                wr_en[p] = o_we[p] || (seq_we && ((seq_addr % P) == p));
                if (o_we[p]) begin
                    wr_addr[p] = bank_base(o_bank_sel) +
                                 MDW'(o_addr_flat[p*AWB +: AWB] / P);
                    wr_data[p] = o_wdata_flat[p*W +: W];
                end else begin
                    wr_addr[p] = bank_base(seq_bank) + MDW'(seq_addr / P);
                    wr_data[p] = seq_wdata;
                end
                if (mul_read_en)
                    rd_addr[p] = bank_base(b_bank_sel) +
                                 MDW'(b_addr_flat[p*AWB +: AWB] / P);
                else
                    rd_addr[p] = bank_base(seq_bank) + MDW'(seq_addr / P);
            end
        end

        genvar pp;
        for (pp = 0; pp < P; pp++) begin : g_packed_lane
            hqc_bram_sdpram #(.DEPTH(MD), .AW(MDW), .W(W)) u_ram (
                .clk, .we(wr_en[pp]), .waddr(wr_addr[pp]),
                .wdata(wr_data[pp]), .raddr(rd_addr[pp]), .rdata(rd[pp]));
        end

        always_ff @(posedge clk) seq_lane_q <= PW'(seq_addr % P);
        always_comb begin
            for (int p = 0; p < P; p++)
                b_rdata_flat[p*W +: W] = rd[p];
            seq_rdata = rd[seq_lane_q];
        end
    end
    endgenerate

    // =========================================================================
    //  (b) ACCUMULATOR : P sub-banks + P x P crossbar (coarse offset rotates)
    // =========================================================================
    // Word w lives at acc_ps[w % P][w / P].
    (* ram_style = "block" *) logic [W-1:0] acc_ps [0:P-1][0:ADEPTH-1];

    // ---- READ crossbar -------------------------------------------------------
    logic [ADW-1:0] acc_roff [0:P-1];   // per phys-bank read offset
    logic [PW-1:0]  acc_rsel [0:P-1];   // per-lane phys-bank index = addr % P
    logic [AWA-1:0] ra;
    always_comb begin
        for (int j = 0; j < P; j++) acc_roff[j] = '0;
        for (int p = 0; p < P; p++) begin
            ra              = acc_addr_flat[p*AWA +: AWA];
            acc_rsel[p]     = PW'(ra % P);
            acc_roff[ra % P] = ADW'(ra / P);   // P-consecutive => one lane per bank
        end
    end

    // ---- WRITE crossbar (combinational P->P routing) -------------------------
    logic           acc_bwe  [0:P-1];
    logic [ADW-1:0] acc_woff [0:P-1];
    logic [W-1:0]   acc_wdat [0:P-1];
    logic [AWA-1:0] wa;
    always_comb begin
        for (int j = 0; j < P; j++) begin
            acc_bwe[j]  = 1'b0;
            acc_woff[j] = '0;
            acc_wdat[j] = '0;
        end
        for (int p = 0; p < P; p++) begin
            wa = acc_waddr_flat[p*AWA +: AWA];
            if (acc_we[p]) begin
                acc_bwe [wa % P] = 1'b1;
                acc_woff[wa % P] = ADW'(wa / P);
                acc_wdat[wa % P] = acc_wdata_flat[p*W +: W];
            end
        end
    end

    // ---- storage : P simple-dual-port BRAMs (1 write + 1 registered read) ----
    logic [W-1:0] accr [0:P-1];
    genvar gj;
    generate
        for (gj = 0; gj < P; gj++) begin : g_acc
            always_ff @(posedge clk) begin
                if (acc_bwe[gj]) acc_ps[gj][acc_woff[gj]] <= acc_wdat[gj];
                accr[gj] <= acc_ps[gj][acc_roff[gj]];
            end
        end
    endgenerate

    // register the per-lane bank select alongside the read data, then route back
    logic [PW-1:0] acc_sel_q [0:P-1];
    always_ff @(posedge clk) begin
        for (int p = 0; p < P; p++) acc_sel_q[p] <= acc_rsel[p];
    end
    always_comb begin
        for (int p = 0; p < P; p++)
            acc_rdata_flat[p*W +: W] = accr[acc_sel_q[p]];
    end
endmodule
