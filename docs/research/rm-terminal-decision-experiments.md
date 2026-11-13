# Exact terminal-decision RM experiments

This is an isolated experiment, not a KEM integration or a claim of
publication-level novelty. Default TERMINAL_BITS=0 preserves the
existing transform/decision path. The existing public interfaces,
HQC constants and C golden vectors are unchanged.

## Exact kernel

For a final butterfly, max(abs(a+b),abs(a-b)) = abs(a)+abs(b).
The difference branch wins strictly only for nonzero opposite-sign
inputs. Zero-input ties select the sum branch, whose global index
is lower. The positive-sign bit is (a>0) if a is nonzero, else (b>0).
Global witnesses are ordered by magnitude, then ascending index.

Stop the 128-point Stockham transform after 7-r passes. There are
128/2^r terminal groups; group g reads consecutive indices
g*2^r through (g+1)*2^r-1. Apply r-1 local butterfly passes, then
the exact final-pair rule. Local result k has global index
g+k*(128/2^r). Keep a decision witness, not a full terminal spectrum.
No earlier arbitrary coefficients are pruned.

The original expansion uses counts 0..3 rather than centered values.
At this boundary only the first group needs centering: subtract
192/2^r from each of its inputs. This reproduces the original
final DC subtraction of 192 without changing the differences.
All centered group inputs have magnitude <=192/2^r. Each local
pass doubles that bound; final-pair inputs have magnitude <=96,
and their winning score <=192. Thus signed eight-bit local
arithmetic and an unsigned eight-bit score suffice for all inputs.
The RTL asserts the prefix bound before narrowing.

## Functional evidence

- Reproducible C model: 100000 random/edge count states, each checked
  for r=1,2,3 against a complete 128-bin transform.
- RTL r=2 (16 lanes), r=2/r=3 (8 lanes), r=1 (16 lanes), and both
  eight-bit variants pass 100000 random 384-bit received words using
  the independent direct Walsh oracle. Each also runs 630 fixed
  tests: all-byte encoding, clean decoding, C vectors, boundary
  errors and tied peaks, plus protocol/reset checks.
- The fast32 control also passes the expanded random suite. Other
  initial configurations pass the original 1142-test suite.

These are simulation checks plus an algebraic derivation, not a formal
equivalence certificate. No full-KEM or FO regression was performed.

## Fresh synthesis

Vivado 2022.2, xc7a200tfbg484-3, same default synthesis flow,
8 ns constraint, no DSP. All entries use zero BRAM/DSP.

| Configuration | Terminal bits | Peak lanes | Local width | LUT | FF | Cycles |
|---|---:|---:|---:|---:|---:|---:|
| Original folded control | 0 | 16 | n/a | 1713 | 2172 | 27 |
| Fast unfolded control | 0 | 32 | n/a | 2400 | 1757 | 14 |
| Terminal pair | 1 | 16 | 10 | 2409 | 1565 | 13 |
| Two terminal levels | 2 | 16 | 10 | 3895 | 1591 | 10 |
| Two levels, folded prefix | 2 | 16 | 10 | 3328 | 2160 | 15 |
| Three terminal levels | 3 | 16 | 10 | 7256 | 1593 | 8 |
| Two levels, narrow lanes | 2 | 8 | 10 | 2872 | 1455 | 12 |
| Three levels, narrow lanes | 3 | 8 | 10 | 4665 | 1458 | 9 |
| Terminal pair, bounded width | 1 | 16 | 8 | 2222 | 1430 | 13 |
| Two levels, bounded width | 2 | 8 | 8 | 2698 | 1326 | 12 |

Multi-level kernels duplicate arithmetic after the shared prefix.
Saving terminal registers does not eliminate that logic. Three-level
narrow-lane synthesis already has WNS -4.837 ns at 8 ns and is rejected.
The <=1400 LUT / <=12-cycle aspiration has not been achieved.

## Paired physical test

Leaf OOC route at 6.667 ns, same part, Explore place/physopt/route,
no false paths or invented I/O delays. This covers internal paths,
not board-level timing or KEM integration.

| Configuration | Routed LUT | FF | WNS / WHS ns | Cycles |
|---|---:|---:|---:|---:|
| Fast32 | 2309 | 1757 | +0.016 / +0.169 | 14 |
| Terminal pair, width 10 | 2396 | 1565 | +0.387 / +0.083 | 13 |
| Terminal pair, width 8 | 2120 | 1430 | +0.221 / +0.102 | 13 |
| Two levels, 8 lanes, width 8 | 2512 | 1326 | -0.087 / +0.089 | 12 |

All three have zero TNS/THS, zero routing errors and zero BRAM/DSP.
The bounded pair saves 8.2% LUT, 18.6% FF and 7.1% cycles against
the fast32 control. Its LUT-cycle product improves by 14.7%.
This is useful but not a large architectural breakthrough.
The two-level bounded-width variant fails 150 MHz setup, with
TNS -0.183 ns and four failing endpoints; THS and routing errors
are zero. Its 12-cycle simulation number is not a signed-off
80 ns implementation. It is not preferred over the bounded pair.

## Novelty audit and disposition

The absolute-value identity is elementary and not a novelty claim.
Recursive Hadamard decoding has long-standing prior art:
[Be'ery and Snyders, 1987](https://epubs.siam.org/doi/abs/10.1137/0608063).
The publisher abstract establishes recursive ML Hadamard decoding
and VLSI motivation, but full-text comparison is still needed; this
review does not assert that its detailed hardware equals our kernel.
General FHT-based decoder simplification also predates HQC:
[Be'ery and Snyders, 1986](https://doi.org/10.1109/TIT.1986.1057189).
Do not present terminal witnesses as a verified first contribution.

Retain the bounded pair as a control improvement. Reject deep direct
unrolling as the main area-saving strategy. Any paper-level next
proposal must materially change the dominant remaining work and be
compared with both this control and established recursive decoders.

## Reproduce

```powershell
C:/msys64/mingw64/bin/gcc.exe -O2 -Wall -Wextra project_v1/sim/check_rm_decision.c -o project_v1/sim/rm_fast_work/check_rm_decision.exe
./project_v1/sim/rm_fast_work/check_rm_decision.exe
./project_v1/scripts/run_modelsim_rm_fast.ps1 -Unfold -StreamPeak -TerminalBits 1 -TerminalWidth 8 -RandomCases 100000
./project_v1/scripts/run_modelsim_rm_fast.ps1 -Unfold -StreamPeak -TerminalBits 2 -PeakLanes 8 -TerminalWidth 8 -RandomCases 100000
E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_rm_decision.tcl
$env:HQC_RM_ROUTE_LABELS = 'fast32 term1 term1_w8 term2_narrow8_w8'
E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_rm_decision.tcl
```

Optional HQC_RM_DECISION_ONLY selects a space-separated synthesis
label list. Reports are in project_v1/reports/rm_decision and modelsim.
