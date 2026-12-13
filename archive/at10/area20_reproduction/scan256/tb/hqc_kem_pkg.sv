// -----------------------------------------------------------------------------
// hqc_kem_pkg : control-plane types for the unified microcoded HQC KEM top.
//
// Defines the mode selector, the microcode opcode set, the sponge-domain and
// sampler-type selectors, and the fixed microinstruction field layout shared by
// hqc_kem_seq (the sequencer + program ROM) and the resource units it drives.
//
// Kept to ENUMS + LAYOUT CONSTANTS only (no logic) so DC `analyze -format
// sverilog` of this file is trivial; list it FIRST in every filelist so the
// downstream modules that import it elaborate cleanly. The data-plane leaf
// modules (keccak, multiplier, codecs) keep their plain-parameter interfaces and
// do NOT depend on this package.
// -----------------------------------------------------------------------------
package hqc_kem_pkg;

    // ---- 128-bit dense-vector memory layout ---------------------------------
    typedef enum logic [2:0] { SLOT0, SLOT1, SLOT2, SLOT3, SLOT4, SLOT5, SLOT6 } vec_slot_e;
    typedef enum logic [2:0] { OWN_IDLE, OWN_LOAD, OWN_SEQ, OWN_MUL, OWN_HASH, OWN_READ,
                              OWN_HASH_MUL, OWN_SEQ_MUL } mem_owner_e;
    localparam int VEC128_WORDS = 139;
    localparam int VEC128_LAST_BITS = 5;

    // ---- operation selector (top-level `mode`) --------------------------------
    typedef enum logic [1:0] {
        KEYGEN = 2'd0,
        ENCAPS = 2'd1,
        DECAPS = 2'd2
    } mode_e;

    // ---- microcode opcodes ----------------------------------------------------
    // The sequencer fetches one microinstruction, starts the addressed resource
    // unit, and waits for its `done` before advancing -- except OP_FORK_MH which
    // starts the multiplier AND the sponge together and OP_BARRIER which joins
    // them (this realizes the decaps re-encrypt mult || hash_j overlap).
    typedef enum logic [4:0] {
        OP_NOP     = 5'd0,
        OP_HASH    = 5'd1,   // run sponge: imm = hdom_e; src=msg bank, dst=digest bank
        OP_SAMPLE  = 5'd2,   // run sampler-idx: imm = {samp_e, nrounds}; dst=idx bank
        OP_MUL     = 5'd3,   // run P-lane multiplier: a=idx, b=dense bank, dst=result bank
        OP_ENCODE  = 5'd4,   // run code-encode: src=msg bank, dst=codeword bank
        OP_DECODE  = 5'd5,   // run code-decode: src=codeword bank, dst=msg bank
        OP_VXOR    = 5'd6,   // dst = b ^ c  (vector add over GF(2))
        OP_COPY    = 5'd7,   // dst = b      (bank alias/move, no storage dup)
        OP_SELECT  = 5'd8,   // FO implicit-reject: dst = (b==c) ? k_bank : sigma_bank
        OP_FORK_MH = 5'd9,   // start MUL (a,b->dst) and HASH (imm domain) concurrently
        OP_BARRIER = 5'd10,  // wait for both forked units to finish
        OP_HALT    = 5'd11   // raise top-level `done`
    } uop_e;

    // ---- sponge domain selector (rate / domain-byte / outlen / squeeze-mode) --
    //   H_I = SHA3-512(. || 0x02)   rate 72,  out 64B
    //   H_H = SHA3-256(. || 0x01)   rate 136, out 32B   (FIPS pad 0x06)
    //   H_G = SHA3-512(. || 0x00)   rate 72,  out 64B
    //   H_J = SHA3-256(. || 0x03)   rate 136, out 32B
    //   X_SHAKE = SHAKE256(. || 0x01) rate 136, streaming squeeze (pad 0x1F)
    typedef enum logic [2:0] { H_I, H_H, H_G, H_J, X_SHAKE } hdom_e;

    // ---- fixed-weight sampler type --------------------------------------------
    //   S_SUPPORT1 = 24-bit rejection + Barrett mod (keygen y,x; decaps y)
    //   S_SUPPORT2 = i + (rand*(N-i))>>32        (encaps r2,e,r1)
    typedef enum logic [0:0] { S_SUPPORT1, S_SUPPORT2 } samp_e;

    typedef struct packed {
        uop_e op;
        vec_slot_e dst;
        vec_slot_e src0;
        vec_slot_e src1;
        hdom_e hash_domain;
        samp_e sampler_type;
        logic [15:0] length;
        logic [6:0] weight;
    } fast_desc_t;

    // ---- microinstruction layout (one fixed 32-bit word) ----------------------
    // [ 4: 0] opcode (uop_e)
    // [ 9: 5] a  : destination bank id  (or idx bank for OP_MUL)
    // [14:10] b  : source bank id       (or dense bank for OP_MUL)
    // [19:15] c  : second source bank id (OP_VXOR / OP_SELECT)
    // [31:20] imm: domain / {samp_e,nrounds} / weight / length immediate
    localparam int UI_W      = 32;
    localparam int UI_OP_LO  = 0,  UI_OP_HI  = 4;
    localparam int UI_A_LO   = 5,  UI_A_HI   = 9;
    localparam int UI_B_LO   = 10, UI_B_HI   = 14;
    localparam int UI_C_LO   = 15, UI_C_HI   = 19;
    localparam int UI_IMM_LO = 20, UI_IMM_HI = 31;
    localparam int BANK_W    = 5;   // bank id width (UI_A/B/C field width)

    // ---- program ROM layout (base PC per mode; sized at integration) ----------
    localparam int UPROG_DEPTH = 256;        // total microinstructions across 3 programs
    localparam int KEYGEN_PC0  = 0;          // entry PCs assigned when programs are written
    localparam int ENCAPS_PC0  = 64;         // (re-used as the decaps re-encrypt call target)
    localparam int DECAPS_PC0  = 160;

endpackage
