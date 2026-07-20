# HQC Semantic Input Stream Design

## Objective

Replace the transitional decapsulation preload interface with semantic streams
while preserving the low-area BRAM architecture. The production
`hqc_kem_top` must no longer expose unused 17k-bit `u_in/v_in` ports or the
internal `wr_vec/wr_addr` bank-write protocol.

The change must preserve HQC-128 bit-exact behavior, `P=2`, the existing
`start/busy/done` operation handshake, `DSP48E1=0`, and the current sub-12k LUT
area gate.

## Considered Approaches

1. Keep `wr_vec/wr_addr/wr_data/wr_en`. This has the smallest RTL change, but
   exposes physical bank identities and permits out-of-order writes. It is
   suitable for verification, not a production KEM interface.
2. Add separate aligned `u`, `v`, and `salt` streams. This avoids the unaligned
   boundary parser, but makes the caller understand HQC internal fields and is
   not the serialized `cKEM` representation.
3. Accept the serialized `cKEM = u || v || salt` byte string on one 64-bit
   ready/valid stream and parse it internally. This is the selected approach.
   It adds a small fixed shifter but gives the core a format-level interface
   independent of the BRAM layout.

## Production Interface

Remove:

```systemverilog
input logic [NWORDS*W-1:0] u_in;
input logic [N1*N2-1:0]    v_in;
input logic [1:0]          wr_vec;
input logic [9:0]          wr_addr;
input logic [63:0]         wr_data;
input logic                wr_en;
```

Add:

```systemverilog
input  logic [63:0] key_data;
input  logic        key_valid;
output logic        key_ready;
input  logic        key_last;
input  logic [63:0] ct_data;
input  logic        ct_valid;
output logic        ct_ready;
input  logic        ct_last;
```

The existing `rd_vec/rd_addr/rd_data/rd_valid` output-read interface remains
unchanged. Small scalar inputs remain unchanged. `salt_in` is used by ENCAPS;
DECAPS uses the salt parsed from `ct_data`.

The ciphertext stream has priority if `key_valid` and `ct_valid` are asserted
simultaneously. A transfer occurs on `valid && ready` at a rising edge.

## Stream Formats

### Key stream

`key_data` carries the 2,209 serialized bytes of the public-key vector `s` in
little-endian 64-bit words. There are 277 accepted beats. Only byte 0 of the
last beat belongs to the serialized key; unused high bytes are ignored.
`key_last` must be asserted on beat 276. The words are written to `BANK_S`.

### Ciphertext stream

For HQC-128, `cKEM` contains exactly 4,433 bytes:

| Field | Bytes | Byte range |
| --- | ---: | ---: |
| `u` | 2,209 | 0..2,208 |
| `v` | 2,208 | 2,209..4,416 |
| `salt` | 16 | 4,417..4,432 |

The stream has 555 little-endian 64-bit beats. Beat 554 contains the final salt
byte in `ct_data[7:0]`; its upper bytes are ignored. `ct_last` must be asserted
on beat 554.

Because `u` ends one byte into a 64-bit word, the parser retains
`ct_data[63:8]` as a 56-bit carry. Each following beat forms one aligned `v`
word from the previous carry and `ct_data[7:0]`. After the final `v` word, the
same mechanism assembles the two 64-bit salt words.

## Load State and Operation Dispatch

`key_loaded` becomes true only after accepting `key_last` at the expected key
beat. `ct_loaded` becomes true only after accepting `ct_last` at the expected
ciphertext beat. An early `last` resets that stream parser without marking the
object loaded. Starting a new object at beat zero clears the previous loaded
flag.

Dispatch rules are:

- KEYGEN accepts `start` without a preload.
- ENCAPS accepts `start` only when `key_loaded=1`.
- DECAPS accepts `start` only when `key_loaded=1 && ct_loaded=1`.

Accepted ENCAPS/DECAPS starts consume their corresponding loaded flags. The
caller may load another object after the engine returns idle.

## BRAM Data Flow

- Key beats write `BANK_S` sequentially.
- Ciphertext `u` writes `BANK_ORIG_U` sequentially.
- Repacked ciphertext `v` writes `BANK_ORIG_V` sequentially.
- Parsed salt is latched into a 128-bit register.
- PKE decrypt, Hash-J, and FO comparison continue reading immutable
  `BANK_ORIG_U/V` banks.

No wide ciphertext register, dynamic flat-bus select, or extra ciphertext copy
is permitted.

## Verification

The testbench first changes to the wished-for semantic interface. Before the
RTL change, compilation must fail because the new ports do not exist. After the
RTL change it must construct the exact 4,433-byte serialized C ciphertext,
stream it in, and pass valid and FO-reject decapsulation.

Acceptance requires:

- Structural gate rejects `u_in`, `v_in`, and production `wr_vec/wr_addr`.
- Default KEM regression passes all three modes.
- Ten C-generated KEM sets and ten FO-reject cases pass.
- Keccak and index-store module tests pass.
- Vivado synthesis and implementation complete with no errors or critical
  warnings.
- Post-synthesis Slice LUT remains below 12,000, DSP remains zero, LUTRAM
  remains zero, and dense storage remains in BRAM.
- README documents exact stream formats and removes the compatibility-port
  wording.

