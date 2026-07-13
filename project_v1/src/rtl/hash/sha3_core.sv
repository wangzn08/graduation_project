// -----------------------------------------------------------------------------
// sha3_core : FIPS-202 SHA3 sponge over the verified keccak_f1600. (Stage 6b)
// Streaming byte absorb (one byte/cycle), pad 0x06 + 0x80, single-block squeeze
// (OUTLEN <= RATE for SHA3-256/512). Reused by the G/H/I/J hash wrappers.
//   SHA3-256: RATE=136, OUTLEN=32   SHA3-512: RATE=72, OUTLEN=64
// Protocol: pulse start; feed bytes via in_valid/in_ready; pulse fin; read digest.
// -----------------------------------------------------------------------------
module sha3_core #(
    parameter int RATE   = 136,
    parameter int OUTLEN = 32
) (
    input  logic                 clk, rst_n,
    input  logic                 start,
    input  logic                 in_valid,
    input  logic [7:0]           in_byte,
    input  logic                 fin,
    output logic                 in_ready,
    output logic [OUTLEN*8-1:0]  digest,
    output logic                 done
);
    logic [1599:0] s, kout;
    logic          kstart, kdone;
    keccak_f1600 u_kec (.clk, .rst_n, .start(kstart), .state_in(s), .state_out(kout), .done(kdone));

    logic [$clog2(RATE)-1:0] off;

    // combinational padded state for finalize (handles off==RATE-1 same-byte case)
    logic [1599:0] padded;
    always_comb begin
        padded = s;
        padded[8*off +: 8]        = padded[8*off +: 8]        ^ 8'h06;
        padded[8*(RATE-1) +: 8]   = padded[8*(RATE-1) +: 8]   ^ 8'h80;
    end

    typedef enum logic [2:0] {H_IDLE, H_ABS, H_PERM_A, H_PAD, H_PERM_F, H_DONE} st_t;
    st_t st;
    assign in_ready = (st == H_ABS);
    assign done     = (st == H_DONE);
    assign digest   = s[OUTLEN*8-1:0];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st <= H_IDLE; kstart <= 1'b0; end
        else begin
            kstart <= 1'b0;
            unique case (st)
                H_IDLE: if (start) begin s <= '0; off <= '0; st <= H_ABS; end
                H_ABS: begin
                    if (fin) begin st <= H_PAD; end
                    else if (in_valid) begin
                        s[8*off +: 8] <= s[8*off +: 8] ^ in_byte;
                        if (off == RATE-1) begin off <= '0; kstart <= 1'b1; st <= H_PERM_A; end
                        else off <= off + 1'b1;
                    end
                end
                H_PERM_A: if (kdone) begin s <= kout; st <= H_ABS; end  // mid-absorb block permute
                H_PAD:   begin s <= padded; kstart <= 1'b1; st <= H_PERM_F; end
                H_PERM_F: if (kdone) begin s <= kout; st <= H_DONE; end
                H_DONE:  st <= H_IDLE;
                default: st <= H_IDLE;
            endcase
        end
    end
endmodule
