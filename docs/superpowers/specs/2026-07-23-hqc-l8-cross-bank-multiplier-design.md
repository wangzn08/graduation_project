# HQC-128 L=8 Cross-Bank Sparse Multiplier Design

## Goal

Replace the current four-read-view `hqc_sparse_mul_b128_l4` path with an
HQC-128-specific, eight-lane sparse multiplier that uses one banked operand
representation, no full operand replication per read port, and no arbitrary
wide data crossbar.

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

### Conflict stalls

Serving colliding banks over extra cycles makes execution dependent on secret
sparse indices and removes the deterministic latency property.

## Operand Layout

The active operand cache stores the continuous bit string `A || A`, not two
word-padded copies:

```text
extended_bit[k] = A[k mod 17669], 0 <= k < 35338
```

It is packed into 277 128-bit words plus one zero sentinel word. A shifted
128-bit contribution for sparse index `s` and output word `q` is the window
starting at:

```text
bit_start = ((s == 0) ? 0 : 17669 - s) + 128*q
```

The sentinel supplies the unused high part of the final masked output word.
This representation turns every lane's source accesses into a monotonically
increasing word stream and removes the 139-word bank-phase discontinuity.

The 278 words are interleaved across eight physical banks:

```text
bank = extended_word_address[2:0]
row  = extended_word_address >> 3
```

Each word exists in exactly one bank.

## Conflict-Free Schedule

For lane `l`, let `b_l` be the bank containing its first extended word. Its
injection delay is:

```text
delay_l = (b_l - l) mod 8
```

After injection, the lane reads monotonically increasing extended addresses.
At global stream cycle `t`, lane `l` therefore accesses bank:

```text
bank_l(t) = (t + l) mod 8
```

The eight active lanes occupy all eight banks exactly once per cycle. Inactive
lanes in the final group issue the same schedule with zero contributions so
cycle count does not depend on index values.

The implementation binds one read engine to each bank. Descriptors advance
through fixed neighboring control paths; operand data never passes through an
arbitrary lane selector.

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

### `hqc_mul_operand_banked8`

- Sequential 139-word source-load interface.
- `prepare_start`, `prepare_busy`, and `prepare_done`.
- Eight fixed bank read ports: one row address and one 128-bit response per
  bank.
- Writes the continuous `A || A` layout and zero sentinel.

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
- At most 285 prepare cycles for the continuous doubled operand.
- At most 145 merge cycles.
- Accepted multiplier start to done: less than 1,650 cycles.
- Prepare plus multiply: less than 1,935 cycles.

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
- Assert no result padding bit `[127:5]` is set.
- Assert weight-75 latency is below 1,650 cycles.

### KEM regression

- Ten generated C vector sets.
- KeyGen, Encaps, Decaps, and all ten FO-reject mutations.
- Record maximum and production-case cycles.

### Vivado

- `DSP48E1 = 0`.
- Operand cache is eight physical address banks with no duplicated complete
  logical operand.
- No inferred wide dynamic data selector between operand banks and engines.
- All operand and partial-result arrays map to block RAM.
- Report post-route LUT, FF, BRAM, WNS, and KEM latency at 150 MHz.

## Acceptance

The iteration is accepted only when:

- all module and KEM comparisons pass bit-for-bit;
- weight-75 multiplier cycles are below 1,650;
- production KeyGen, Encaps, and Decaps cycle counts all decrease;
- DSP count is zero;
- the structural report proves one banked operand copy and eight local
  partial-result banks;
- routed timing and resource results are recorded, even if the first L=8
  version needs a later timing pipeline pass.
