// -----------------------------------------------------------------------------
// hqc_sponge : ONE keccak_f1600 + a runtime-configurable FIPS-202 sponge serving
// every HQC hash/XOF call (I/H/G/J + SHAKE256) from a single shared core. Replaces
// the 6-8 separate keccak instances of the stacked design.
//
// Unlike hqc_sha3_hash (compile-time rate/length/pad), here rate, message length
// and the FIPS pad are RUNTIME inputs:
//   domain -> rate (lanes/block LPB), FIPS pad byte, squeeze mode
//     H_I,H_G : SHA3-512  rate 72  (LPB=9 ), pad 0x06, single-block digest
//     H_H,H_J : SHA3-256  rate 136 (LPB=17), pad 0x06, single-block digest
//     X_SHAKE : SHAKE256  rate 136 (LPB=17), pad 0x1F, streaming squeeze
// The HQC domain byte (0x00..0x03 / 0x01) is the LAST MESSAGE byte supplied by the
// caller (msg_len_bytes counts it), exactly as hqc_sha3_hash's MSGBYTES does.
//
// Pad is placed in lane/byte terms (no runtime divider, keeping area low): the
// 0x06/0x1F goes at byte msg_len_bytes; the closing 0x80 goes at the last byte of
// the rate block that CONTAINS that pad start (pad10*1). Bit-exact vs hqc_sha3_hash
// (digests) and hqc_xof (SHAKE stream) -- see tb_sponge.
// -----------------------------------------------------------------------------
module hqc_sponge #(
    parameter int MAX_MSG_LANES = 640          // >= ceil(max padded msg bytes / 8); J ~4.5KB -> ~563
) (
    input  logic                         clk, rst_n, start,
    input  logic [2:0]                   domain,        // hqc_kem_pkg::hdom_e (H_I=0,H_H=1,H_G=2,H_J=3,X_SHAKE=4)
    input  logic [15:0]                  msg_len_bytes, // pre-FIPS-pad length, incl. HQC domain byte
    // message source: caller-provided lane memory (8 bytes/lane), little-endian within lane
    // msg_synced=1: the source has 1-cycle READ LATENCY (e.g. a synchronous bank);
    //   absorb takes 2 cycles/lane -- drive msg_rd_addr, absorb the read next cycle.
    //   msg_synced=0: combinational source (register/mux), 1 cycle/lane (default).
    input  logic                         msg_synced,
    output logic [$clog2(MAX_MSG_LANES)-1:0] msg_rd_addr,
    input  logic [63:0]                  msg_rd_lane,
    // squeeze stream (digest lanes for hashes; indefinite for SHAKE)
    output logic                         sq_valid,
    output logic [63:0]                  sq_lane,
    input  logic                         sq_next,
    output logic                         busy, done
);
    // hdom_e encodings (kept local to avoid a package dep in this data-plane leaf)
    localparam logic [2:0] D_I=3'd0, D_H=3'd1, D_G=3'd2, D_J=3'd3, D_SHAKE=3'd4;

    logic [1599:0] s, kout;
    logic          kstart, kdone;
    keccak_f1600_serial u_kec (
        .clk, .rst_n, .start(kstart), .state_in(s), .state_out(kout), .done(kdone));

    // ---- latched per-call config (derived from domain at start) ---------------
    logic [4:0]  lpb;          // lanes per rate block: 9 (rate 72) or 17 (rate 136)
    logic [7:0]  fips_pad;     // 0x06 (SHA3) or 0x1F (SHAKE)
    logic [15:0] mlen;         // latched msg_len_bytes
    logic [15:0] pad_lane;     // msg_len_bytes >> 3
    logic [2:0]  pad_byte;     // msg_len_bytes[2:0]

    function automatic [4:0] lpb_of(input logic [2:0] d);
        lpb_of = (d==D_I || d==D_G) ? 5'd9 : 5'd17;
    endfunction
    function automatic [7:0] pad_of(input logic [2:0] d);
        pad_of = (d==D_SHAKE) ? 8'h1F : 8'h06;
    endfunction

    // ---- absorb/squeeze counters ---------------------------------------------
    logic [$clog2(MAX_MSG_LANES)-1:0] li;   // global absorb lane index
    logic [4:0] lb;                          // lane within current rate block (0..lpb-1)
    logic [4:0] sq_idx;                      // squeeze lane within block
    logic       fin_blk;                     // current block is the pad block -> finish after permute
    logic       msg_synced_q;                // latched: source has 1-cycle read latency
    logic       rd_rdy;                       // synced absorb: 0 = drive addr, 1 = read valid

    typedef enum logic [2:0] {SP_IDLE, SP_ABS, SP_PERM, SP_SQ, SP_SQPERM} st_t;
    st_t st;

    assign busy     = (st != SP_IDLE);
    assign done     = (st == SP_SQ) || (st == SP_SQPERM);
    assign sq_valid = (st == SP_SQ);
    assign sq_lane  = s[64*sq_idx +: 64];
    assign msg_rd_addr = li;

    // low-byte mask for the partial pad lane
    function automatic [63:0] lowmask(input logic [2:0] nb);
        lowmask = (nb==3'd0) ? 64'd0 : ((64'd1 << (8*nb)) - 64'd1);
    endfunction

    // value absorbed into lane `lb` for global lane `li`
    logic [63:0] lane_in;
    logic        pad_in_blk;
    always_comb begin
        // message / FIPS-0x06|0x1F portion
        if (li < pad_lane)            lane_in = msg_rd_lane;
        else if (li == pad_lane[$bits(li)-1:0])
                                      lane_in = (msg_rd_lane & lowmask(pad_byte)) ^ ({56'd0,fips_pad} << (8*pad_byte));
        else                          lane_in = 64'd0;
        // closing 0x80 at the last byte of the pad block
        pad_in_blk = ((li - {{($bits(li)-5){1'b0}},lb}) <= pad_lane[$bits(li)-1:0]) && (pad_lane[$bits(li)-1:0] <= li);
        if ((lb == lpb-5'd1) && pad_in_blk) lane_in[63:56] = lane_in[63:56] ^ 8'h80;
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin st <= SP_IDLE; kstart <= 1'b0; end
        else begin
            kstart <= 1'b0;
            unique case (st)
                SP_IDLE, SP_SQ, SP_SQPERM: begin
                    if (start) begin
                        s        <= '0;
                        lpb      <= lpb_of(domain);
                        fips_pad <= pad_of(domain);
                        mlen     <= msg_len_bytes;
                        pad_lane <= msg_len_bytes >> 3;
                        pad_byte <= msg_len_bytes[2:0];
                        li <= '0; lb <= '0; fin_blk <= 1'b0;
                        msg_synced_q <= msg_synced; rd_rdy <= 1'b0;
                        st <= SP_ABS;
                    end else if (st == SP_SQ && sq_next) begin
                        if (sq_idx == lpb-5'd1) begin kstart <= 1'b1; st <= SP_SQPERM; end
                        else sq_idx <= sq_idx + 5'd1;
                    end else if (st == SP_SQPERM && kdone) begin
                        s <= kout; sq_idx <= '0; st <= SP_SQ;
                    end
                end
                SP_ABS: begin
                    if (msg_synced_q && !rd_rdy) begin
                        // cycle 1: msg_rd_addr=li is driven; wait one cycle for the
                        // synchronous source to return msg_rd_lane. li/lb unchanged, so
                        // the pad computation (lane_in) is identical -> bit-exact.
                        rd_rdy <= 1'b1;
                    end else begin
                        rd_rdy <= 1'b0;
                        s[64*lb +: 64] <= s[64*lb +: 64] ^ lane_in;
                        li <= li + 1'b1;
                        if (lb == lpb-5'd1) begin
                            lb <= '0; kstart <= 1'b1; fin_blk <= pad_in_blk; st <= SP_PERM;
                        end else lb <= lb + 5'd1;
                    end
                end
                SP_PERM: if (kdone) begin
                    s <= kout;
                    if (fin_blk) begin sq_idx <= '0; st <= SP_SQ; end
                    else st <= SP_ABS;
                end
                default: st <= SP_IDLE;
            endcase
        end
    end
endmodule
