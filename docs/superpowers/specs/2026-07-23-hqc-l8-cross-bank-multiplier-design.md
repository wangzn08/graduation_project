# HQC-128 L=8 Cross-Bank Sparse Multiplier Design

## Goal

Replace the current four-read-view `hqc_sparse_mul_b128_l4` path with an
HQC-128-specific, eight-lane sparse multiplier that stores every dense
polynomial exactly once in a canonical low-bit-interleaved memory, uses no
derived `A || A` cache, and has no arbitrary wide data crossbar.

The first optimization target is KEM latency. Additional BRAM is accepted in
this iteration; LUT and BRAM compaction follows only after the cycle reduction
is verified.

## Frozen Behavior

- Ring: `R = GF(2)[x] / (x^17669 - 1)`.
- Dense word width: 128 bits.
- Dense polynomial representation: 139 logical words; only bits `[4:0]` of
  word 138 are valid.
- Sparse weights: 66 and 75 in production, with 1 through 75 supported by the
  module test.
- KEM top, external streams, mode behavior, and `start/busy/done` protocol do
  not change.
- Outputs remain bit-exact with the project-local official C model.
- DSP use remains forbidden.

## Rejected Structures

### Eight full read replicas

This gives eight unconstrained read addresses but directly violates the
single-copy objective and adds another seven complete logical copies.

### Eight-to-one 128-bit read crossbar

Address banking followed by an arbitrary bank-to-lane selector creates a wide
dynamic network. It is easy to describe in RTL but recreates the LUT and
routing problem this work is intended to remove.

### Materialized `A || A`

Creating 278 extended words makes the access stream convenient, but it is
still a physical transformed copy of the operand. It violates the shared
storage objective and adds a prepare pass before every multiplication.

## Operand Layout

The seven lifecycle slots are stored directly in eight physical banks. A
logical polynomial word address is decoded with its low three bits:

```text
bank = word_address[2:0]
row  = word_address >> 3
```

Each slot reserves 18 rows in every bank, so the physical row is:

```text
physical_row = slot * 18 + row
```

Banks 0 through 2 contain 18 valid words per slot. Banks 3 through 7 contain
17 valid words and one unused row per slot. The complete seven-slot store is
therefore eight `126 x 128-bit` arrays. Every logical word exists once.

Each physical bank is true-dual-port:

- Port A serves the sequencer scalar read/write request.
- Port B serves the compare/result scalar request or the multiplier's fixed
  request for that bank.

The multiplier owner excludes scalar traffic while the eight Port B reads are
active. Scalar responses use one registered 8-to-1 result selector per scalar
port; there is no eight-lane bank-to-lane data crossbar.

## Conflict-Free Schedule

For sparse index `s`, the first source bit is:

```text
start_bit = (s == 0) ? 0 : 17669 - s
base_word = start_bit >> 7
fine_shift = start_bit[6:0]
```

For lane `l`, the token injection delay remains:

```text
delay_l = (base_word[2:0] - l) mod 8
```

The token then advances only to the fixed neighboring bank while the source
word address increments. Addresses 0 through 138 are read modulo 139. The
physical wrap is from word 138 in bank 2 to word 0 in bank 0. To preserve the
lane phase without a crossbar, the token traverses banks 3, 4, 5, 6, and 7 for
five cycles without issuing a memory request, then resumes in bank 0.

Logical `A || A` words are generated transiently in the token pipeline:

```text
E[0..137] = A[0..137]
E[138]    = {A[0][122:0], A[138][4:0]}
E[139+j]  = {A[j+1][122:0], A[j][127:123]}   for 0 <= j < 137
E[276]    = {118'b0, A[138][4:0], A[137][127:123]}
E[277]    = 0
```

Only the current and previous source words are held in token registers.
`E[k]` is never written to RAM. The existing 256-to-128 funnel operation
combines consecutive transient `E` words using `fine_shift`.

The implementation binds one read engine to each bank. Token metadata and its
two-word local pipeline state move through fixed neighboring registers;
operand data never passes through an arbitrary bank-to-lane selector.

## Partial Accumulation

Each source bank has one local `139 x 128` simple-dual-port partial-result RAM.
The first index group initializes every partial-result location, including zero
contributions from inactive lanes. Later groups use a pipelined read-modify-
write path with same-address forwarding.

After the last group, all eight partial RAMs are read at the same output
address. A registered XOR tree merges them into the existing final result RAM
in 139 sequential writes.

This structure deliberately trades BRAM for deterministic eight-lane
throughput. It contains no full dense-operand read replicas and no dynamic
128-bit bank-selection mux.

## Index Storage

The multiplier index copy becomes eight residue banks. Index `i` is stored in
bank `i mod 8` at row `floor(i/8)`. Four sampler copy responses can write four
different banks in one cycle, and the multiplier reads one index from each
bank for a group.

The complete 75 x 15-bit index set is small enough for distributed memory.
It must not consume eight RAMB18 primitives.

## Interfaces

### `hqc_vec128_interleaved8`

- Seven canonical 139-word lifecycle slots.
- One scalar sequencer read/write port.
- One scalar compare/result read port.
- Eight fixed multiplier reads, one per physical bank.
- Low-bit address decode and per-slot final-word masking.

### `hqc_kem_mem128`

- Preserves the current external memory-owner and stream interfaces.
- Latches `mul_slot` on `mul_prepare` and asserts `mul_ready` without copying
  vector data.
- Contains no `hqc_mul_operand_banked8`, prepare scanner, or transformed
  operand memory.

### `hqc_sparse_mul_b128_l8`

- `start`, `weight`, `busy`, and `done`.
- Eight static index-bank read ports.
- Eight static operand-bank read ports.
- Eight local partial-result RAM interfaces or internal instances.
- Existing final accumulator write interface for the 139-word merged result.

The top-level sequencer continues to select a source vector and wait for
`mul_ready`, so KEM-visible behavior is unchanged.

## Cycle Targets

For weight 75:

- Ten eight-index groups.
- At most 150 cycles per group including injection and pipeline drain.
- At most two cycles from `mul_prepare` to `mul_ready`; no operand scan.
- At most 145 merge cycles.
- Accepted multiplier start to done: less than 1,700 cycles.
- Prepare plus multiply: less than 1,702 cycles.

The previous production baseline is 141 prepare cycles plus 2,705 multiplier
cycles.

## Verification

### Module simulation

- Preserve the existing 118 deterministic and randomized sparse-multiply
  cases.
- Add explicit bank-collision sets where all original indices share the same
  word-bank residue.
- Cover indices `0`, `1`, `127`, `128`, and `17668`.
- Compare every valid output bit against the independent bit-level oracle and
  the official C `gf2x` implementation.
- Assert exactly one request per operand bank per stream cycle.
- Assert every multiplier request addresses the selected canonical slot and
  an original word in the range 0 through 138.
- Assert no transformed operand array has depth greater than 139 words.
- Assert no result padding bit `[127:5]` is set.
- Assert weight-75 latency is below 1,700 cycles.

### KEM regression

- Ten generated C vector sets.
- KeyGen, Encaps, Decaps, and all ten FO-reject mutations.
- Record maximum and production-case cycles.

### Vivado

- `DSP48E1 = 0`.
- Canonical vector storage is exactly eight physical address banks shared by
  all seven lifecycle slots.
- No `hqc_mul_operand_banked8` instance or 278-word operand array exists.
- No inferred wide dynamic data selector between operand banks and engines.
- All canonical vector banks and partial-result arrays map to block RAM.
- Report post-route LUT, FF, BRAM, WNS, and KEM latency at 150 MHz.

## Acceptance

The iteration is accepted only when:

- all module and KEM comparisons pass bit-for-bit;
- weight-75 multiplier cycles are below 1,700;
- production KeyGen, Encaps, and Decaps cycle counts all decrease;
- DSP count is zero;
- the structural report proves eight canonical vector banks, no derived
  operand cache, and eight local partial-result banks;
- routed timing and resource results are recorded, even if the first L=8
  version needs a later timing pipeline pass.
