# RS/RM architecture review, 2026-11-13

## Evidence scope

This is a research review, not a new synthesis or simulation claim.
The matched whole-KEM resource snapshot is the POST_SYNTH_ONLY_NOT_ROUTED
R16 report under project_v1/reports/l8_window/*_r16/hierarchy.rpt.
It has HASH_MUL_OVERLAP=0; it must not be combined with an experimental
multiplier harness or a later overlap configuration.

| R16 hierarchy | Total LUT | Fraction of 27626 |
|---|---:|---:|
| Multiplier | 10326 | 37.4% |
| Codec | 5667 | 20.5% |
| RS, included in codec | 3048 | 11.0% |
| RM, included in codec | 2551 | 9.2% |
| Sponge | 5119 | 18.5% |

The earlier 10423-LUT codec snapshot is obsolete for this comparison.
Area attribution does not establish the frequency-critical path.

The existing matched case-00 R16 profile in hqc-dominant-block-audit.md
has 10261 decapsulation cycles and 3224 codec-feed cycles:
143 RM input, 1288 RM wait, 12 RS start/send, 1780 RS wait, 1 done.
This is one seed, not a C100 maximum. RM wait splits into 644 FHT
and 644 peak/reduction/control cycles. RS vector traversals occupy
1190 cycles. Only five cycles were input-ready without a residual.
Optimizing residual delivery alone cannot recover most codec latency.

## Primary literature

1. Deshpande et al., Fast and Efficient Hardware Implementation of HQC,
   NIST PQC 2022:
   https://csrc.nist.gov/csrc/media/Events/2022/fourth-pqc-standardization-conference/documents/papers/fast-and-efficient-hardware-impl-of-hqc-pqc2022.pdf
   Uses expand/sum, a seven-layer radix-2 Hadamard architecture and
   overlapping peak evaluation. FHT and overlapping peak evaluation
   are prior art, not proposed novelty.
2. Li et al., SOCC 2023, An Efficient Hardware Design for Fast
   Implementation of HQC, DOI 10.1109/SOCC58585.2023.10257054:
   https://cetinkayakoc.net/docs/c62.pdf
   Uses ePIBM RS decoding and FHT RM decoding. Parallel inversionless
   BM is established; implementing it is an optimization baseline.
3. LTE: Lightweight and Time-Efficient Hardware Encoder for Post-Quantum
   Scheme HQC, IEEE Computer Architecture Letters 23(2), 2024,
   DOI 10.1109/LCA.2024.3435495:
   https://ieeexplore.ieee.org/document/10614799/
   Publisher abstract reports streamlined RS/RM encoder dataflow and
   optimized GF multiplication. It is encoder work, not evidence for
   speeding up the decoder by the same percentage. Full text was not
   accessible in this review.
4. Cai and Zhang, HQC Post-Quantum Cryptography Decryption with
   Generalized Minimum-Distance Reed-Solomon Decoder, 2026 preprint:
   https://arxiv.org/html/2603.20156v1
   Exploits RM reliability and changes RS length from 46 to 36.
   The reported 20% latency and 15% area reductions are decryption
   results with modified code parameters, not a drop-in architecture
   result for our unchanged golden model. Different decoding decisions
   can also change behavior outside the guaranteed correction radius.
   Treat soft decoding as a separate algorithm/DFR project.

## Candidate research question

Can a fixed-port, fixed-schedule concatenated decoder eliminate explicit
transform permutation, peak-array rereads and RM-to-syndrome staging
while retaining bit-exact decisions for every input?

The current RM has 128 signed metric registers, 64 shared arithmetic
lanes, a sum temporary array, and dynamic indexing for 16 peak lanes.
The codec waits for each symbol and buffers the full RS word before
starting RS. These are concrete structures to measure, not proof of
unnecessary area. Small arrays should not automatically become BRAM.

Proposed ablations:

- RM terminal-stage generation and peak evaluation fused in a fixed
  index order; explicitly preserve smallest-index ties, sign and the
  DC correction. Compare against both folded and nonfolded FHT.
- Compile-time per-stage permutations and exact numerical bounds,
  with a bank/port schedule for 8/16/32 butterfly options. Reject any
  saving obtained by adding a large dynamic shuffle.
- Incremental RS syndromes on each RM symbol, preserving symbol order
  and all received symbols needed for correction. Overlap only the
  independent syndrome portion: BM cannot use incomplete syndromes.
- Fixed-schedule folded ePIBM with 2/4/8 GF lanes, jointly scheduling
  coefficient updates, discrepancy and later evaluator traversals.
  Compare BRAM latency with small LUTRAM/register files; do not assume
  more GF lanes are free. Normalize any scaled locator/evaluator and
  verify error magnitudes, not just recovered valid messages.

Neither stream fusion nor ePIBM alone is novel. A possible contribution
is a proven storage/port schedule combining these consumers at lower
area and latency than the strongest component baselines. A literature
search and implementation comparison are still required for novelty.

## Gates and expected whole-system impact

Target codec <=4000 LUT and codec-feed <=1200..1600 cycles, with the
same part, frequency constraints and decoding semantics. These are
research targets, not predicted results. Against case 00, saving
1624..2024 cycles means at most 15.8..19.7% lower total decapsulation
cycles if those cycles are exposed. Removing the entire codec-feed
stage would cap the saving at 31.4%. A 25% total improvement by codec
alone would require <=659 remaining codec-feed cycles.

Run random and adversarial RM tests, all-byte encode, tied peaks,
DC/extreme metrics, every error weight through t=15, boundary positions,
uncorrectable C-reference outputs/flags, reset and backpressure.
Then full KEM C100 valid/reject, hierarchy synthesis and related-clock
route timing. Report latency and initiation interval separately.
No guarantee of publication or firstness is implied.
