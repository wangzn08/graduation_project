# RS active-prefix experiment

This follows the isolated RS/RM exploration in commit 233fe18.
No KEM files, defaults, golden vectors, or code constants are changed.
HQC_RS_ACTIVE_SPAN is an opt-in compile definition.

## Why not begin with RM-to-syndrome fusion?

The current syndrome stage consumes 46 symbol cycles, while BM and
Z dot-product sweeps consume hundreds. Moreover, RM delivers ascending
coefficient order whereas RS currently uses descending Horner evaluation.
An inverse-Horner implementation would need fixed-field normalization;
an ascending powers implementation would require additional state and
products. This does not make fusion impossible, but hiding approximately
46 cycles alone cannot deliver a large codec gain. Full staging/control
costs would need separate measurement.

## Fixed schedule

The experiment retains two GF multipliers and the existing two-bank
coefficient RAM. It shortens only these vector operations:

- BM discrepancy: only coefficient indices j with j+1 <= mu contribute.
  Start at row floor(min(mu-1,14)/2).
- Z dot product: only j+1 < z_i contributes.
  Start at row floor((z_i-2)/2).
- BM update: the shifted auxiliary polynomial may reach index mu+1.
  Start at floor((mu+1)/2), capped at row 7. SIG/XSIG entries beyond
  this bound remain zero from CLEAR_RF; the auxiliary shift advances
  support by at most one each iteration.

The first two changes remove masked arithmetic only. The third also
omits writes of provably zero tails. The full-scan control now asserts
the SIG/XSIG bound on every tail row it reads, and passed its C suite.
This is a tested invariant plus an inductive support argument, not a
formal-equivalence certificate.

Limits depend exclusively on public iteration counters mu and z_i,
not error count, locator degree, discrepancies or ciphertext values.
All 30 BM iterations and 15 Z coefficients are still processed.
There is no zero-syndrome early return or data-dependent shortening.

## Functional results

Vendor XPM simulation, unchanged C module vectors:

| RS standalone | Previous max cycles | Active-prefix max |
|---|---:|---:|
| Baseline denominator | 1779 | 1618 |
| Compact pair denominator | 1532 | 1371 |

Each RS configuration passes 200 encode/decode cases and four
abort/reset/restart checks. The full-scan control was rerun with
the prefix assertion. The first two scheduling changes alone took
1667 cycles; shortening BM update recovers another 49.

| Standalone codec | Previous | Active-prefix |
|---|---:|---:|
| Baseline RM, baseline RS | 3316 | 3155 |
| Streaming folded RM, baseline RS | 3224 | 3063 |
| Fast RM, compact pair RS | 2471 | 2310 |

All three active-prefix codec configurations pass 200 C cases with
vendor XPM. Encode remains 378 cycles. Relative to the initial 3316
cycle codec, the low-area and fastest combinations save 7.6% and
30.3%, respectively. These are test-suite maximum cycle counts,
not whole-KEM results, initiation intervals or measured runtimes.

## Reproduce

Matched standalone codec synthesis, same part and flow as the prior
experiment (Vivado 2022.2, xc7a200tfbg484-3, 8 ns constraint):

| Configuration | LUT | FF | RAMB36 | DSP | Decode cycles |
|---|---:|---:|---:|---:|---:|
| Initial baseline | 5584 | 4093 | 4 | 0 | 3316 |
| Baseline RM, active-prefix RS | 5602 | 4093 | 4 | 0 | 3155 |
| Streaming folded RM, active-prefix RS | 5443 | 4041 | 4 | 0 | 3063 |
| Fast RM, compact pair and active-prefix RS | 6635 | 3803 | 4 | 0 | 2310 |

All new synthesis runs pass DSP/latch gates. Low-area combined LUT
reduction is 2.5%, against 7.6% fewer cycles. Fast combined LUT
increase is 18.8%, against 30.3% fewer cycles. Active-prefix alone
costs 18 LUT in the baseline wrapper and 51 LUT in the fast wrapper.
There is no new physical RAM or GF multiplier. These are synthesis
numbers only; post-route frequency and area are not measured here.

```powershell
./project_v1/scripts/run_modelsim_rs_bram.ps1 -VendorRam -ActiveSpan
./project_v1/scripts/run_modelsim_rs_bram.ps1 -VendorRam -ActiveSpan -PairDen -Compact
./project_v1/scripts/run_modelsim_codec_fast.ps1 -VendorRam -RsActiveSpan -RmStreamPeak
./project_v1/scripts/run_modelsim_codec_fast.ps1 -VendorRam -RsActiveSpan -RmUnfold -RmStreamPeak -RmPeakLanes 32 -RsPairDen -RsCompact
$env:HQC_RS_ACTIVE_SPAN = '1'
$env:HQC_CODEC_EXPLORE_ONLY = 'stream_rm'
E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_explore.tcl
```

Use baseline, stream_rm and fast_pair as the synthesis label.
Reports go to project_v1/reports/codec_explore/*_span.
Clear HQC_RS_ACTIVE_SPAN or set it to 0 for the prior controls.

No novelty claim is made for skipping zero polynomial tails.
This is a low-cost component improvement and a stronger baseline for
future folded key-equation-solver/storage scheduling research.
