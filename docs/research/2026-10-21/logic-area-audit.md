# Routed Logic Area Audit

## Evidence and Scope

Audited E1 commit 1e1a565, using the existing 100 MHz fully routed checkpoint:
`project_v1/reports/l8_window/kem_window_range_fo_shared_rsconst_vector_bitmap/route_100mhz/post_route.dcp`.
The report is an inspection, not a new RTL optimization. No algorithm or RTL
changes were made. The synthesis configuration is the opt-in experimental fast
core; it is not the default root production configuration.

Resource totals: 34418 total LUT, 33278 logic LUT, 1140 LUTRAM, 17502 FF,
41 RAMB36 + 4 RAMB18 (43 tiles), zero DSP.

| Routed hierarchy | Total LUT | FF | Observation |
|---|---:|---:|---|
| Sparse multiplier | 10553 | 2286 | 9419 logic LUT + 1134 LUTRAM |
| Codec | 10415 | 6442 | RS 7217, RM 3160 LUT |
| Sponge | 5937 | 1706 | Full 1600-bit one-round datapath |
| Sequencer own logic | 2479 | 4313 | Not the previous full-polynomial input mux |
| Vector memory interface | 1788 | 183 | 32 RAMB36; payload is already BRAM |
| Sampler | 1578 | 891 | Bitmap enabled |
| Persistent y index store | 1154 | 1401 | No RAM primitives despite RAM attribute |
| Hash message stream | 441 | 277 | Not a primary area target |

Hierarchy totals are not strictly additive because LUTs can combine across
hierarchies. Multiplier and codec are approximately 61% of total LUT; adding
sponge brings the three to approximately 78%.

`tools/audit_lut_names.tcl` reopens the checkpoint and exports primitive names
and name-based groups to `project_v1/reports/architecture_e1/logic_audit/`.
Counts below are mapped LUT primitive counts, NOT packed LUT-site counts or
exclusive logic cones. Optimization can move logic across hierarchy and retain
an unrelated source name. They identify inspection targets, not guaranteed savings.

## 1. Highest-Priority Structural Cost: Multiplier Window

Source: `project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv:633` and `:683`.

There are eight 32x128-bit distributed memories: 32768 logical payload bits.
Each has one asynchronous RMW read, another asynchronous retirement read and
one write. It is explicitly marked distributed, so it is not a failed BRAM
inference. The 32-entry depth does not make its wide port network cheap.

Actual multiplier netlist includes 1024 RAM32X1D primitives. The window `mem`
name group has 4875 combinational LUT primitives, excluding RAM primitives;
the associated validity group has another 299. These are not independent
additive cones, and the shifter can be optimized into these named groups.

Eight variable 256-to-128-bit funnel paths also remain (`funnel_shift`, line
207). SharedFunnel shares real/synthetic response logic WITHIN a bank; it does
not replace eight bank-local shifters with one. The rotating payload carries a
128-bit previous word per bank. Its low_logical group has 2184 LUT primitives,
again not an exact isolated shifter cost.

Judgment: banking the operand eliminated full operand replication, but the
accumulation/retirement network is still expensive. Conflict-free source reads
alone do not make the entire multiplier low area.

Next experiment should separate contribution read/modify/write and retirement
in a proven schedule, with synchronous small bank storage or a more compact
aligned reduction pipeline. It must preserve both RMW RAW forwarding and the
last contribution deadline. Simply changing the RAM attribute to block cannot
implement the existing three logical accesses. This is a larger architectural
target than sampler membership.

## 2. Clear Coding/Interface Mismatch: Tiny y Index Store

Source: `project_v1/src/rtl/mem/hqc_mul_idx_store8.sv:46`.

Eight banks of ten 15-bit entries contain only 1200 allocated payload bits,
but map to 1401 FDRE and 1154 LUT sites, with zero RAM. The generic interface
accepts four writes with independently variable bank AND row. Collision
assertions are simulation-only; they do not establish a single physical write
port per bank for synthesis. The distributed attribute is insufficient.

The real caller is much more restricted: in `hqc_kem_seq_fast.sv:610`, the four
addresses are `copy_rsp_q + lane`. The counter starts at zero and increments
by four (lines 1498/1504, 1645/1657, 1862/1867). Thus lane-to-bank ownership
can be made explicit. An eight-bank, one-write-port-per-bank structure can
preserve four writes per clock and eight index reads without an arbitrary
four-writer register file. This is the clearest localized avoidable cost.
Use narrow distributed RAM first; allocating several BRAMs to 1200 bits is not
automatically a better tradeoff.

## 3. RS Operand Selection Is Expensive, Not Just Field Multiplication

Source: `project_v1/src/rtl/codec/hqc_rs_fast.sv`.

- Line 170 instantiates 15 general GF(256) multipliers. Thirty constant lanes
  are additional XOR networks, not free wires.
- Lines 445..451 simultaneously select 15 sliding syndrome operands through
  variable indices `syndrome_q[mu_q-i-1]`.
- Lines 502..510 create a separate 14-operand sliding syndrome read for Z.
- Line 536 constructs 15 cyclic selectors with `(i + den_k_q) % 15`.
  The modulo is not a power-of-two address mask; its actual operator cost
  cannot be separated from selection cost using cell names alone.
- Input packing, byte correction and symbol lookup share a 46-byte register
  codeword, with dynamic access and multi-byte input writes.

Mapped name groups: reduce_product 1505, codeword 1349, syndrome 942,
den_beta 690, bm_syndrome 657, z_syndrome 540 combinational LUT primitives.
These are diagnostics, not nonoverlapping savings estimates.

Judgment: the datapath pays both for parallel field arithmetic and for flexible
multi-operand array selection. Fixed-neighbor syndrome/root rotations and
banked codeword access should be tested before reducing the multiplier count.
A shift schedule must preserve original data dependencies; making a single
port RAM out of every small array would serialize the algorithm unnecessarily.

## 4. RM Uses a Much Wider Compute Engine Than Its 128-bit I/O Suggests

Source: `project_v1/src/rtl/codec/hqc_rm_fast.sv:86`.

Each FHT cycle executes 64 adds AND 64 subtracts on 10-bit metrics. There are
1280 metric register bits, plus 32-way absolute-value and pipelined peak
selection hardware. The peak batch read selects 32 metrics from four groups.
Metric and candidate named groups have 2455 and 720 LUT primitives.

Judgment: this is an intentional fast architecture, not a mysterious inference
failure. A 128-bit input word does not require 128 parallel metric operations.
Reducing FHT lanes trades cycles for area; smaller widths in early stages or
shared peak/FHT scheduling require measured alternatives rather than a blanket
BRAM rewrite.

In seed case 0, codec busy counts are 254/7835 encaps cycles and 2082/13872
decaps cycles, while codec owns about 30% of LUT. These are diagnostic busy
ratios, not an Amdahl critical-path proof; engine busy counts can overlap.

## 5. Sponge Is Still Full Width

Source: `project_v1/src/rtl/hash/hqc_sponge_fast.sv:109`.

The active source flattens all 25 lanes and invokes hqc_keccak_round each
clock. It is NOT the 16/32-bit sliced architecture discussed in older plans.
The whole state updates during permutation; absorb and squeeze add their own
access logic, including a 25-to-1 64-bit squeeze selector.

5937 LUT is a substantial but understandable throughput cost for this choice.
Serializing it is not the first low-risk area action when performance is a
priority: in seed 0 sponge busy counts are 2363 keygen, 3850 encaps, 6174
decaps cycles. Measure clock rate and total latency before accepting slicing.

## What Is NOT the Main Cause

- Named vector storage is already 32 RAMB36, not a missing block-RAM pragma.
- Hash stream logic is 441 LUT. The old whole-ciphertext dynamic mux is not
  present in this accepted checkpoint.
- Sampler owns 1578 LUT. Even removing it entirely would leave over 32000 LUT.
- Extra rounds of sampler-only work cannot reach the 20000-LUT target.

## Recommended Order

1. Fix explicit single-writer bank mapping in the y index store, with unchanged
   copy/read throughput and matched functional/synthesis tests.
2. Evaluate a synchronous, conflict-proven multiplier window/reduction path.
   Account separately for RAM, funnel, payload transport and retirement logic.
3. Replace RS sliding operand selectors with fixed local movement; keep the
   15-lane arithmetic initially so cycle impact can be isolated.
4. Compare RM parallelism/width alternatives using whole-KEM latency, not just
   isolated module cycle counts.
5. Reconsider sponge slicing only after the above costs are measured.

The principal issue is a mixture of high-parallelism compute and overly general
local storage interfaces. There is no evidence here that a single remaining
10000-LUT ciphertext mux explains the total. All projected savings require
paired synthesis and regression; this audit does not promise a 20000-LUT result.
