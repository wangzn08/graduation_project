# HQC-128 L=8 Multiplier Datapath Area Design

## Objective

Reduce the production `hqc_sparse_mul_b128_l8` area without changing its
external interface, L=8 parallelism, canonical vector storage, mathematical
result, or accepted latency.

The measured baselines are:

| Metric | Baseline |
| --- | ---: |
| Full-design `u_mul` | 17,533 LUT |
| OOC `u_dut` | 21,606 LUT |
| OOC top | 22,929 LUT |
| Multiplier partial-result storage | 16 RAMB36E1 |
| Weight-66 maximum | 1,538 cycles |
| Weight-75 maximum | 1,693 cycles |
| DSP48E1 | 0 |

Raw synthesized primitive-name analysis finds 13,321 LUTs under the eight
`g_partial_bank` scopes. About 10,029 LUT names are associated with the
contribution datapath. The request and token copies of the 128-bit previous
logical word account for another 3,254 named LUT primitives. These categories
overlap and are diagnostic, not additive.

## Constraints

- Preserve the current HQC-128 ring and official C bit ordering.
- Preserve eight sparse-index lanes and 128-bit dense words.
- Preserve the canonical single-copy, low-address-interleaved vector BRAM.
- Do not materialize `A || A` and do not add a bank-to-lane data crossbar.
- Keep weight-75 latency below 1,700 cycles.
- Do not increase any ten-case KEM maximum:
  - keygen 4,835 cycles;
  - encaps 8,714 cycles;
  - valid decaps 15,021 cycles;
  - FO-reject decaps 15,021 cycles.
- Keep `DSP48E1=0`, canonical vector RAM at 32 RAMB36E1, and multiplier
  partial-result RAM at 16 RAMB36E1.
- Each accepted step must reduce OOC `u_dut` LUTs. A functionally correct step
  with no measurable LUT reduction is reverted.

## Considered Approaches

### A. Preserve L=8 and remove redundant local logic

Use one explicit 256-to-128 funnel operation per bank, eliminate the dynamic
partial-row validity bitmap after proving first-group coverage, and collapse
duplicated token state. This keeps throughput and BRAM ownership unchanged.

This is the selected approach because it attacks measured netlist hot spots
without changing the scheduling model.

### B. Share two or four funnel shifters

This gives a predictable LUT reduction, but serializes contributions and
increases the group scan time. It violates the current performance-first
constraint and is rejected for this iteration.

### C. Re-encode coefficients into bit-phase banks

Decomposing `fine_shift` into bank rotation and a narrower intra-bank shift has
the largest long-term potential. It changes the physical vector format and
requires a new conflict-free schedule for all eight lanes. It remains the next
architectural option if approach A cannot reduce the multiplier sufficiently.

## Selected Changes

### 1. Single Funnel Network

Replace:

```systemverilog
(low_word >> shift) ^ (high_word << (128-shift))
```

with the low 128 bits of:

```systemverilog
{high_word, low_word} >> shift
```

The two shifted regions in the old expression never overlap, so the result is
identical for shifts 0 through 127. The new expression describes one funnel
barrel network instead of two independent barrel shifters plus an XOR.

The module test must exhaustively compare both formulations for all 128 shift
values and randomized adjacent words before production RTL changes.

### 2. First-Group Direct Initialization

The first eight-index group is expected to produce exactly one contribution
for every `(partial_bank, result_word)` pair. Add a simulation monitor that
records the first group and fails on a duplicate or missing pair.

Only after that invariant passes:

- first-group writes use the contribution directly;
- later groups use BRAM read-modify-write;
- remove all eight `valid_rows_q[138:0]` arrays;
- remove dynamic `valid_rows_q[contribution_addr]` reads;
- retain same-address forwarding for later groups.

No clear pass and no additional cycle are allowed.

### 3. Unified Per-Bank Token State

Replace separate 128-bit request and no-read token payload registers with one
per-bank payload record:

- valid and operation kind;
- source and logical word address;
- stream count and fine shift;
- previous logical word;
- tail and boundary metadata.

A BRAM request records only the metadata needed to interpret its one-cycle
response. A no-read hop advances the same token record to the fixed neighboring
bank. There must not be separate `req_low_logical_q` and
`token_low_logical_q` 128-bit register banks after this step.

The combinational `selected_*` wires may remain as next-state signals; they
must not create a second registered payload copy.

### 4. Merge Tree

Keep the 139-cycle result merge. Express the eight-input 128-bit XOR as a
balanced fixed tree. Registering an extra level is allowed only if it is hidden
inside the existing merge drain and does not change KEM latency.

This step is accepted only after the first three steps and only if synthesis
shows a further LUT or timing improvement.

## Verification

Each change is an independent red-green-refactor cycle:

1. Add or tighten a structural, invariant, or area gate and observe it fail on
   the current implementation.
2. Implement one structural change.
3. Run the 120-case multiplier RTL test and official C `gf2x` comparison.
4. Run OOC Vivado synthesis and record `u_dut` LUT, FF, BRAM, DSP, and timing.
5. Accept only a strict LUT reduction with unchanged latency.
6. Run the ten-case complete KEM and FO-reject regression.
7. Commit the accepted step before starting the next one.

Final integration additionally runs the formal `hqc_kem_top` synthesis and
updates the hierarchy and RAM reports.

## Acceptance

- All 120 multiplier cases and official C comparisons pass.
- All ten KEM vector sets and ten FO-reject mutations pass.
- Weight-75 remains below 1,700 cycles.
- The ten-case KEM maxima do not increase.
- OOC `u_dut` is below 15,000 LUT after the three selected changes.
- Full-design `u_mul` is below 12,000 LUT.
- `DSP48E1=0`.
- No operand copy, materialized `A || A`, wide bank crossbar, or LUTRAM
  regression is introduced.
- Canonical vector and partial-result memories remain block RAM.
