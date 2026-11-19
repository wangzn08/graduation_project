# HQC-128 Decode-Only Area and Speed

Target: xc7a200tfbg484-3, 125 MHz OOC, at most 2500 routed LUT,
2.5 BRAM36-equivalent tiles and 1300 benchmark clocks, zero DSP.
Do not replace the qualified complete-KEM checkpoint or C model.

The first tied-mode wrapper retained hundreds of LUTs in the
encoder because the mode register resets to encode. Its
`*_baseline` reports are invalid as decode-only measurements.
The `*_v1` builds explicitly omit the encoder at elaboration
and reject any surviving encoder hierarchy in the synthesis DCP.
The default dual-mode build passes 100 encode and 100 bounded
decode cases at unchanged 326/1300 clocks.

| Decode-only variant | Routed LUT | BRAM tiles | WNS ns | WHS ns |
| --- | ---: | ---: | ---: | ---: |
| compact (integrated codec source selection) | 2731 | 6 | +0.013 | +0.075 |
| compact_lut (registered logic GF product) | 2941 | 2 | -0.423 | +0.072 |
| hybrid (table-heavy independent codec) | 2373 | 17 | -0.120 | +0.073 |
| compact_lut_pair (arithmetic RM prefix) | 2984 | 2 | -0.452 | +0.061 |

All four have zero DSP/latches and pass the same 100 bounded C
fixtures. Maxima: legacy bench boundary to done 1300, first
accepted word to first valid 1293, last accepted word to first
valid 569 clocks, under identical 128-bit ready/valid stimulus.
Five bounded rejection payloads differ from raw C, as before;
successful payloads match. Each run preserves input and report
SHA-256 manifests. The arithmetic-prefix experiment passes
2048 lane cases and hold checks but increases LUT; do not adopt.

Deshpande et al., [NIST PQC 2022 Table 8](https://csrc.nist.gov/csrc/media/Events/2022/fourth-pqc-standardization-conference/documents/papers/fast-and-efficient-hardware-impl-of-hqc-pqc2022.pdf),
report 2817 LUT, 2.5 BRAM,
4611 clocks and 205 MHz for their HQC-128 decode module, based on
synthesis. The public input cadence and cycle endpoints have not
been independently matched. Our results are routed and the
internal OOC clock excludes board I/O. Do not report a matched
external speedup ratio until the measurement boundaries agree.

## Bilinear GF Timing Experiment

The `compact_bilinear` target replaces only the shared GF product in
the compact LUT-only variant. It precomputes the reduction masks for
the 0x11d polynomial and registers two four-term XOR partials per
output bit on the original falling edge. Their XOR feeds the original
consumer. No cycle or BRAM is added.

ModelSim passes all 65536 GF products against the independent
shift/reduce oracle and all 100 complete decode fixtures. The three
cycle boundaries remain 1300 / 1293 / 569, including the same five
bounded rejection differences. Routing is 2960 LUT, 2 BRAM tiles,
DSP0, WNS -0.338 ns and WHS +0.073 ns. Relative to compact_lut,
setup improves by 85 ps but LUT increases by 19. Neither meets the
joint gate. See `project_v1/reports/codec_decode_compact_bilinear_v1`.

The limiting half-cycle has moved from the GF product input to the
recovery-cache read: `power_q[1]` through the public schedule and
bank selection to a falling-edge cache register. It takes five logic
levels and 4.220 ns data delay, 3.394 ns of which is routing. Next
evaluate prefetch of the narrow row and mask fields from the original
issue schedule, preserving the cache edge and the 1300-clock boundary.
Anchor-matrix storage is the next isolated LUT/BRAM candidate: the low
BRAM controls have room for only one more RAMB18.

Run `scripts/run_codec_decode_only.ps1 -Variant compact_bilinear`
from the project, then `scripts/check_codec_decode_only_gate.ps1`
with the resulting report directory. The gate verifies the source
and report SHA manifests against the producing checkout; use the
original commit for older manifests whose driver changed.

## Registered Issue and Anchor ROM

The two isolated experiments each pass the 100 complete decode
fixtures at unchanged 1300 / 1293 / 569 clocks. An additional 128
variable-gap RS replays per variant check 3968 numerator, 2048 quotient,
and 1920 remainder bytes with all 16 divisor degrees covered.

| Variant | Routed LUT | BRAM tiles | WNS ns | WHS ns |
| --- | ---: | ---: | ---: | ---: |
| Bilinear control | 2960 | 2 | -0.338 | +0.073 |
| Registered recovery issue | 2951 | 2 | -0.212 | +0.070 |
| Anchor ROM in RAMB18 | 2893 | 2.5 | -0.198 | +0.076 |

The early issue flags are asserted against the original control
on every cycle. The matrix variant changes only the storage attribute
and adds exactly one RAMB18. Counts are whole-design routed totals;
mapping shifts elsewhere cannot be assigned solely to either leaf.
Neither is a joint pass. The worst paths now start at the WB basis
Horner count and the recovery numerator pending flag, respectively,
and end at the shared GF falling-edge partial-product registers.

## Combined Issue, Anchor, and GF Enable

`compact_bilinear_joint` combines both isolated changes and registers
the basis Horner-active flags and recovery numerator lane enables. It
passes the same 100 full fixtures and 128 variable-gap RS replays with
the same rejection semantics, intermediate checks, and cycle counts.
Routed: 2879 LUT, 2.5 BRAM tiles, DSP0, WNS -0.248 ns, WHS +0.049 ns.
The combined point saves 81 LUT over bilinear control but loses 50 ps
against the anchor-only point. Neither replaces the qualified KEM.

The limiting recovery-state-to-GF half-cycle is 4.209 ns, including
3.092 ns routing. The routed hierarchy attributes 1843 LUT to RS and
978 to RM. Within RS, recovery uses 751 LUT and basis 620; these are
better area targets than further registering individual enables.
Reports and both regular and variable-gap input receipts are in
`project_v1/reports/codec_decode_compact_bilinear_joint_v1`.

## Shared Quotient/Remainder Rotation

`compact_shared_rotation` registers one rotation and two lane-valid
masks at issue instead of duplicating the four-way coefficient steering
for quotient and remainder. The new masks and rotation are checked
against the original per-phase controls; the two issue enables are
asserted mutually exclusive. The cache and multiplier edges do not move.

The routed result is 2824 LUT, 2.5 BRAM tiles, DSP0, WNS -0.163 ns
and WHS +0.074 ns. That is 55 fewer LUT and 85 ps better setup than
the combined control. Full regression and variable-gap replays pass
at unchanged boundaries, including all 16 divisor degrees and all
N/F/R comparisons. The joint goal still fails on area and setup.
The worst path now runs from the basis FSM to a shared GF partial
product register (4.178 ns, of which 3.061 ns is routing). The isolated
experiment has no effect on the default KEM configuration.

Next area candidate: the RM prefix has exact range [-6,6] according
to its four-point equations. After the two SDF stages the bound is
[-24,24], then the three local butterflies require only 7, 8 and 9
signed bits respectively, rather than 8, 9 and 10. Test exact
coefficient bounds, peak ties and unchanged frame cadence before
measuring the narrower datapath. This bound does not imply a LUT
saving until measured. Rotation reports and receipts are in
`project_v1/reports/codec_decode_compact_shared_rotation_v1`.

## RM Pair-Peak Reduction

`compact_rm_pair_peak` narrows the two preceding local butterflies
to 7 and 8 signed bits and replaces the final sum/difference pair and
absolute-value comparison with `max(abs(a+b), abs(a-b))=abs(a)+abs(b)`.
The difference is selected only for opposite nonzero signs; zero
inputs retain the lower-index sum on ties. The pipeline stages and
phase/valid alignment are unchanged.

ModelSim exhaustively checks all 37249 operand pairs in [-96,96],
100799 RM module cases against a full transform including 23 reset
positions, 64 burst frames with gaps, 100 complete decode fixtures,
and 128 variable-gap RS replays. The complete boundaries remain
1300 / 1293 / 569 with the same five bounded rejection differences.

Routed: 2622 LUT, 2.5 BRAM tiles, DSP0, WNS -0.070 ns, WHS +0.073 ns.
Compared with shared rotation, this saves 202 LUT at top and 141 LUT
in the routed RM hierarchy, with 93 ps setup improvement. The joint
area and setup gate has not passed. The critical path remains in
RS, from front-end state to a falling-edge GF partial-product
register (4.049 ns, including 3.074 ns of routing).
Reports and separate RM and RS receipts are in
`project_v1/reports/codec_decode_compact_rm_pair_peak_v1`.

## RM Resident Source Control

`compact_rm_resident` keeps the 24 queued bits per source quarter
stationary and uses a fixed four-way bit select per stream lane.
The three held bytes update only at frame acceptance; dummy beats
produce zero population counts. It passes the same complete decode,
RM boundary, and variable-gap RS checks at unchanged cycle boundaries.

Routed: 2658 LUT, 2.5 BRAM tiles, DSP0, WNS -0.257 ns, WHS +0.075 ns.
The RM hierarchy is 6 LUT smaller but total LUT is 36 higher and
setup is 187 ps worse than pair peak. Do not adopt this variant.
The worst path is again in RS, from the output Horner phase state
to a falling-edge GF register. Across the two placements, ownership
and operand steering remain visible in the worst RS half-cycle.
Use the 2622-LUT pair-peak point as the control for the next RS
experiment. Reports and receipts for this negative result are in
`project_v1/reports/codec_decode_compact_rm_resident_v1`.

## Shared RS Operand Paths

`compact_rs_operands` starts from the pair-peak control. It registers
one-hot GF front-end owners and selects their operands in parallel.
Recovery Horner and output scale share the accumulator gate and the
metadata selector. Simulation checks each original operand choice
at the same edge, including idle phases. Both the 100 complete decode
fixtures and 128 RS replays pass, as do the RM boundary checks.

Routed 2622 LUT, 2.5 BRAM tiles, DSP0, WNS +0.077 ns and WHS +0.063 ns.
The 1300 / 1293 / 569 cycle boundaries and five raw-C invalid
payload differences are unchanged. The physical and timing checks
pass; the joint gate fails only on the 2500-LUT limit.
The limiting path now starts at recovery factor state instead of
the front owner, with 3.918 ns data delay. See
`project_v1/reports/codec_decode_compact_rs_operands_v1`.

## Factored RM Prefix, Inferred Mapping

`compact_rm_prefix_factored` splits the four-point lookup into
two pair transforms and four six-input bit maps with a shared
output parity. All 2048 per-lane lookup cases and register holds,
the full RM test, and the complete decode and RS replays pass.
The inferred mapping uses 290 routed prefix LUT, up from 281.
Whole decoder: 2669 routed LUT, 2.5 BRAM tiles, DSP0, 1300 clocks,
WNS -0.048 ns and WHS +0.073 ns. This negative result is not the
new control. Reports: `project_v1/reports/codec_decode_compact_rm_prefix_factored_v1`.

## Explicit Dual-Output LUT Mapping

`compact_rm_prefix_packed` uses LUT6_2 for pairs of four-input
functions and LUT6 for the six-input upper result bits. The low
bit inversion for centered addition is absorbed into each LUT
truth table. ModelSim compiles and hashes the Vivado UNISIM models,
passes all 2048 leaf checks, 100799 RM cases, 64 burst frames,
100 decode fixtures and 128 RS replays at unchanged boundaries.

Routed 2665 LUT (314 in the prefix hierarchy), 2.5 BRAM tiles,
DSP0, WNS -0.135 ns, WHS +0.044 ns, 1300 clocks. The tool did
not turn the primitive mapping into an area win; do not adopt.
See `project_v1/reports/codec_decode_compact_rm_prefix_packed_v1`
and `project_v1/reports/modelsim/rm_prefix_packed_sha256.csv`.

The 2622-LUT 125 MHz control remains the best accepted physical
point. Its RAM report shows two RAMB18 for the public numerator
schedule, using at most 128 addresses each. A phase-sharing
candidate can place the 256-entry, 13-bit RM prefix lookup above
the numerator entries in each ROM. During RM, two independent
read ports per tile can serve four lanes; after all RM symbols
have retired, read both halves of the numerator schedule on the
original edge. The other four RM lanes remain in logic. This
requires ownership, address and edge assertions plus physical
confirmation that the shared tables still map to two RAMB18.

## RM/NUM ROM Overlay, Inferred

`compact_shared_prefix_rom` overlays four RM prefix lanes on the
high rows of the two numerator ROM banks. The recovery owner switches
the A port to the original low-row NUM schedule; B is idle during
recovery. The RTL asserts valid RM and NUM ownership and compares
every checked read with the private table at the original edge.

Complete decode and the dedicated shared-ROM RM/RS replays pass at
unchanged boundaries. Routed: 2565 LUT, WNS -0.001 ns, WHS +0.085 ns,
DSP0. Vivado replicated each inferred two-read ROM, raising BRAM
to 3.5 tiles. This variant therefore fails the resource gate.
Use explicit 18-bit true-dual-port RAMB18 if testing the overlay
again; do not assume the logical bank count implies physical tiles.
See `project_v1/reports/codec_decode_compact_shared_prefix_rom_v1`.

## RM/NUM ROM Overlay, Explicit TDP

`compact_shared_prefix_rom_tdp` generates data and parity INIT
parameters directly from the same tables and instantiates exactly
two 18-bit RAMB18E1 TDP primitives. ModelSim runs the Vivado 2022.2
RAMB18E1 and glbl models, verifies original reads and ownership,
and passes the 100 complete cases and both dedicated boundary tests.
The post-route RAM detail confirms two actual overlay primitives,
both with two read ports. Whole result: 2577 LUT, 2.5 tiles, DSP0,
WNS -0.101 ns, WHS +0.085 ns and unchanged 1300 clocks. LUT and setup
remain outside the joint goal. Reports and boundary SHA receipt:
`project_v1/reports/codec_decode_compact_shared_prefix_rom_tdp_v1`.

## RM/NUM/REM ROM Overlay

`compact_shared_prefix_rom_rem` adds the 36 REM entries to rows
128--163 of the same two TDP primitives. NUM occupies 0--75, RM
256--511. Port A selects NUM while priming or issuing the numerator
schedule and REM otherwise during recovery. RM still uses both
ports before recovery. The simulation checks exact NUM and REM
responses on every valid issue, as well as ownership and the
original edge for the four RM lookup lanes.

| Variant | Routed LUT | BRAM tiles | DSP | WNS ns | WHS ns | Bench cycles |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| RS operand control | 2622 | 2.5 | 0 | +0.077 | +0.063 | 1300 |
| RM/NUM explicit TDP | 2577 | 2.5 | 0 | -0.101 | +0.085 | 1300 |
| RM/NUM/REM explicit TDP | 2549 | 2.5 | 0 | -0.260 | +0.069 | 1300 |

The three-table point saves 73 routed LUT relative to the 125 MHz
control, and is 49 LUT above target. Setup does not pass. The worst
path goes from a shared RAMB18 A-port parity pin to a falling-edge
RS Q/F cache register, with a 4.061 ns data path on a 4 ns edge
interval. BRAM clock-to-out is 1.846 ns; the path includes two LUTs
and a distributed RAM read. This is now a measured steering and
placement problem, not a route for further increasing BRAM.

The 100 bounded decode cases retain cycle boundaries 1300/1293/569
and five differing raw-C rejection payloads. Shared-ROM boundaries
pass 100799 RM cases, 64 burst frames, 23 reset positions, all 37249
pair-peak combinations and 128 RS frames with checks on N, F and R.
The no-overlay current codec independently passes 100 encode and
100 decode cases at 326/1300 cycles; the frozen full-KEM archive
still passes `check_enc5000_gate.ps1`. Neither the archived KEM
configuration nor the golden C files are replaced.

Run `run_codec_decode_only.ps1 -Variant compact_shared_prefix_rom_rem`
and `run_codec_overlay_boundaries.ps1 -Variant compact_shared_prefix_rom_rem`.
Reports, source and boundary manifests:
`project_v1/reports/codec_decode_compact_shared_prefix_rom_rem_v1`.
Until timing and area pass together, retain `compact_rs_operands` as
the 125 MHz control and do not use the smaller point to claim a
matched result against the NIST report's synthesis-only measurements.

## RS ROM Lookahead

The early-read variant advances only the RS address by one edge
and captures the A-port result in a rising-edge response register.
RM still uses the raw synchronous BRAM output. The ready/valid
boundaries remain 1300/1293/569 and every original NUM and REM
row is asserted on the corresponding issue edge.

| Synthesis strategy | Routed LUT | BRAM tiles | DSP | WNS ns | WHS ns |
| --- | ---: | ---: | ---: | ---: | ---: |
| Default | 2555 | 2.5 | 0 | -0.067 | +0.073 |
| AreaOptimized_high | 2505 | 2.5 | 0 | -0.258 | +0.068 |

Both pass the 100 complete bounded cases and the dedicated RM/RS
boundary checks; neither passes the joint gate. Both move the
limiting path from BRAM to a falling-edge GF register. Default is
limited by the output scale state; AreaOptimized_high is limited
by the remainder pending flag. Reports and SHA receipts are in
`project_v1/reports/codec_decode_compact_shared_prefix_rom_rem_early_v1`
and the corresponding `_early_area_v1` directory.

## Issue-Qualified GF Lane Masks

`compact_shared_prefix_rom_rem_early_pulse` folds MAC issue
validity into the previously registered E/F lane masks, including
zero masks on idle edges. Simulation asserts equivalence to the
old quotient/remainder operands on issue and zero activity outside
those phases. This removes the late pending/state gate before GF.

With AreaOptimized_high synthesis it routes at 2472 LUT, 2.5 BRAM
tiles, DSP0, WNS -0.122 ns and WHS +0.061 ns. The 1300-clock and
other cycle boundaries and all rejection semantics are unchanged;
the full and overlay boundary regressions pass. Area passes for
the first time at the target BRAM count. The remaining failing
setup path is from the basis FSM to a falling-edge GF register,
not from the remainder pending flag. Reports:
`project_v1/reports/codec_decode_compact_shared_prefix_rom_rem_early_pulse_v1`.

## Qualified Decode-Only Point

Run one post-route `phys_opt_design -directive AggressiveExplore`
pass on the exact issue-qualified checkpoint. No RTL, clock,
timing exceptions or resource limits are changed. On
`xc7a200tfbg484-3`, Vivado 2022.2 reports:

| Design / stage | LUT | FF | BRAM36 equivalents | DSP | Clock | Decode cycles |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| Integrated codec source selection as decode-only / routed | 2731 | See control report | 6 | 0 | 125 MHz OOC | 1300 |
| Low-BRAM logic GF control / routed | 2941 | See control report | 2 | 0 | 125 MHz target, fails setup | 1300 |
| Qualified shared-ROM decoder / routed + postopt | 2472 | 2115 | 2.5 | 0 | 125 MHz OOC | 1300 |
| Deshpande et al., NIST PQC 2022 Table 8 / synthesis | 2817 | 3779 | 2.5 | 0 | 205 MHz reported | 4611 |

The final point saves 259 LUT and 3.5 BRAM36 equivalents against
the integrated-source decode-only control at unchanged cycles,
and is 345 LUT (12.2%) below the published synthesis count.
The peer result is a comparison point, not a matched speedup:
the 1300 benchmark clocks include local command/stimulus and output
handshake, while 1293 and 569 measure from the first or last of
138 accepted 128-bit words to first valid. The paper's public input
cadence and corresponding cycle endpoints are not matched. The
125 MHz result is internal OOC signoff, not board I/O timing or Fmax.

Setup WNS is 0.000 ns at report precision and the worst path is
explicitly MET; hold WHS is +0.061 ns. TNS/THS and failing endpoint
counts are all zero, with no unconstrained internal endpoints,
routing errors, DSPs or latches. Both overlay RAMB18 primitives have
two synchronous read ports; the other tiles are one anchor RAMB18
and one RM delay RAMB36. Do not treat the setup margin as headroom.

The exact routed variant passes 100 bounded decode fixtures against
the established C and bounded oracle, 128 variable-gap RS replays
with all 16 degrees and full N/F/R checks, and the RM exhaustive
pair, frame, burst and reset checks. Five rejected frames still
differ in their invalid output payload from raw C; successful
payloads agree. The separately qualified complete KEM archive
passes its frozen C-vector and physical gate and is not replaced.

Reproduce from the producing Git revision and project root:

```powershell
$v = 'compact_shared_prefix_rom_rem_early_pulse'
$r = "project_v1/reports/codec_decode_${v}_v1"
& ./project_v1/scripts/run_codec_decode_only.ps1 -Variant $v
& ./project_v1/scripts/run_codec_overlay_boundaries.ps1 -Variant $v
& ./project_v1/scripts/run_codec_decode_only_postopt.ps1 -ReportDirectory $r
& ./project_v1/scripts/check_codec_decode_only_gate.ps1 -ReportDirectory "${r}_postopt" -RequireOverlayEvidence
& ./project_v1/scripts/check_enc5000_gate.ps1 -Identity enc5000prime10_8ns -RouteTag prime8post
```

The final report directory is
`project_v1/reports/codec_decode_compact_shared_prefix_rom_rem_early_pulse_v1_postopt`.
It contains the checkpoint, STA, utilization, RAM report and SHA
manifests for inputs, outputs, boundary replays and postopt provenance.
