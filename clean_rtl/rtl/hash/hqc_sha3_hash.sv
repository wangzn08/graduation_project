// -----------------------------------------------------------------------------
// hqc_sha3_hash : FIPS-202 SHA3 over keccak_f1600 with a WIDE absorb — one full
// 64-bit state lane per cycle (8 bytes/cycle) instead of the byte-serial
// sha3_core (8x fewer absorb cycles). The HQC G/H/I/J hashes are this module fed
// the right field concatenation + domain byte:
//   I = SHA3-512(seed ‖ 0x02)            H = SHA3-256(pk ‖ 0x01)
//   G = SHA3-512(h_ek ‖ m ‖ salt ‖ 0x00) J = SHA3-256(h_ek ‖ σ ‖ u ‖ v ‖ salt ‖ 0x03)
// In every HQC use msg_len == MSGBYTES (constant), so the fully-padded message
// (pad10*1: 0x06 .. 0x80) is built at compile time and absorbed lane-by-lane.
// Single-block squeeze (OUTLEN <= RATE). Bit-exact vs the byte-serial sha3_core.
// -----------------------------------------------------------------------------
module hqc_sha3_hash #(
    parameter int RATE     = 72,
    parameter int OUTLEN   = 64,
    parameter int MSGBYTES = 33
) (
    input  logic                         clk, rst_n, start,
    input  logic [MSGBYTES*8-1:0]        msg_flat,
    input  logic [$clog2(MSGBYTES+1)-1:0] msg_len,   // ignored: assumed == MSGBYTES
    output logic [OUTLEN*8-1:0]          digest,
    output logic                         busy, done
);
    localparam int LPB    = RATE/8;                  // lanes per rate block (RATE is a multiple of 8)
    localparam int NBLK   = (MSGBYTES/RATE) + 1;     // blocks incl. the pad block (pad10*1 needs >=1 byte)
    localparam int PADLEN = NBLK*RATE;               // padded length (bytes)
    localparam int NLANES = PADLEN/8;                // total 64-bit lanes to absorb

    // fully-padded message — pad positions are compile-time constants (msg_len==MSGBYTES).
    // 0x06 right after the last message byte; 0x80 at the last byte of the rate block
    // (these coincide -> 0x86 when there is exactly one pad byte).
    logic [PADLEN*8-1:0] pmsg;
    always_comb begin
        pmsg = '0;
        pmsg[MSGBYTES*8-1:0]    = msg_flat;
        pmsg[8*MSGBYTES +: 8]   = pmsg[8*MSGBYTES +: 8]   ^ 8'h06;
        pmsg[8*(PADLEN-1) +: 8] = pmsg[8*(PADLEN-1) +: 8] ^ 8'h80;
    end

    logic [1599:0] s, kout;
    logic kstart, kdone;
    keccak_f1600 u_kec (.clk, .rst_n, .start(kstart), .state_in(s), .state_out(kout), .done(kdone));

    logic [$clog2(NLANES+1)-1:0] li;     // absorbed-lane index (0..NLANES)
    logic [$clog2(LPB+1)-1:0]    lb;     // lane within the current rate block (0..LPB-1)
    typedef enum logic [1:0] {A_IDLE, A_ABS, A_PERM, A_DONE} st_t;
    st_t st;
    assign busy   = (st != A_IDLE) && (st != A_DONE);
    assign done   = (st == A_DONE);
    assign digest = s[OUTLEN*8-1:0];     // single-block squeeze, OUTLEN <= RATE

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st <= A_IDLE; kstart <= 1'b0; end
        else begin
            kstart <= 1'b0;
            unique case (st)
                A_IDLE: if (start) begin s <= '0; li <= '0; lb <= '0; st <= A_ABS; end
                A_ABS: begin                                   // XOR one lane into the rate
                    s[64*lb +: 64] <= s[64*lb +: 64] ^ pmsg[64*li +: 64];
                    li <= li + 1'b1;
                    if (lb == LPB-1) begin lb <= '0; kstart <= 1'b1; st <= A_PERM; end  // block full -> permute
                    else lb <= lb + 1'b1;
                end
                A_PERM: if (kdone) begin s <= kout; st <= (li == NLANES) ? A_DONE : A_ABS; end
                A_DONE: st <= A_IDLE;
                default: st <= A_IDLE;
            endcase
        end
    end
endmodule
