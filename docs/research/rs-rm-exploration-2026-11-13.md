# Isolated RS/RM experiments

No KEM top, algorithm constants, golden vectors or default codec behavior
are changed. New RM parameters are opt-in. This work tests an actual
streaming peak implementation plus existing FHT/peak-width alternatives.

## Streaming winner

The old RM stores each batch winner in batch_best_q, reads it for a
pairwise reduction, and then selects the final winner. STREAM_PEAK
instead accumulates each valid pipeline batch into one 16-bit winner.
The three drain cycles remain, but the two final reduction cycles
disappear, and synthesis removes the batch table and its addressing.
The comparison explicitly orders by descending magnitude, then ascending
transform index; sign is not used as the tie-breaker. Reset/restart
reinitializes the winner at the next accepted decode start.

## RM results

Fresh leaf OOC synthesis: Vivado 2022.2, xc7a200tfbg484-3,
default synthesis directive, DSP prohibited, 8 ns clock constraint.
Resources include LUTRAM. These are not routed timing results.

| Option | PEAK_LANES | FOLD_FHT | STREAM_PEAK | LUT | FF | Decode cycles |
|---|---:|---:|---:|---:|---:|---:|
| Control | 16 | 1 | 0 | 1713 | 2172 | 27 |
| Streaming, folded | 16 | 1 | 1 | 1551 | 2125 | 25 |
| Streaming, unfolded | 16 | 0 | 1 | 2115 | 1537 | 18 |
| Streaming, unfolded | 32 | 0 | 1 | 2396 | 1756 | 14 |

All four use zero BRAM and DSP. The low-area option saves 162 LUT
(9.5%) and two cycles (7.4%). The fastest option saves 13 cycles
(48.1%) at +683 LUT (39.9%). Keeping these tradeoffs separate avoids
claiming an area gain from a speed-oriented unroll.

Each option passes the existing 1142-case RM suite, including a
512-case direct Walsh oracle. The suite includes C-derived vectors,
encoding/clean and boundary decoding, peak ties, reset and protocol
tests. The same vectors and oracle are used for every option.

## Standalone concatenated codec

The hqc_codec_fast wrapper forwards optional RM parameters only.
No KEM instance selects them. The codec test includes input/output
handshaking and backpressure, unlike the leaf latency above.

| Codec option | Max encode | Max decode, 200 cases |
|---|---:|---:|
| Baseline RM and RS | 378 | 3316 |
| Streaming folded RM, baseline RS | 378 | 3224 |
| Fastest RM, baseline RS | 378 | 2718 |
| Fastest RM, existing compact pair RS | 378 | 2471 |

The fastest combined option saves 845 decode cycles (25.5%).
Compact pair RS is the existing experiment, not a new algorithm in
this change. Baseline and fastest combined codec both pass 200 C
cases using actual vendor XPM RAM, as well as behavioral RAM runs.
The intermediate option passes the behavioral RAM suite.
These are standalone measurements, not KEM latency or Fmax claims.

Matched full-codec synthesis (not the sum of leaf reports):

| Option | Total LUT | FF | RAMB36 | DSP |
|---|---:|---:|---:|---:|
| Baseline | 5584 | 4093 | 4 | 0 |
| Streaming folded RM, baseline RS | 5422 | 4039 | 4 | 0 |
| Fastest RM, baseline RS | 6282 | 3663 | 4 | 0 |
| Fastest RM, compact pair RS | 6584 | 3804 | 4 | 0 |

The fastest combined codec costs 1000 additional LUT (17.9%) to save
25.5% of standalone decode cycles. It is a speed/area tradeoff, not
a simultaneous whole-codec area and latency win. These resources
must not be compared directly with a differently configured whole-KEM
hierarchy. The RS pair logic was not changed in this experiment.
The streaming folded whole-codec option saves 162 LUT (2.9%) and
92 decode cycles (2.8%). Its vendor-XPM 200-case regression passes.

## Reproduce

From the worktree root:

```powershell
./project_v1/scripts/run_modelsim_rm_fast.ps1
./project_v1/scripts/run_modelsim_rm_fast.ps1 -StreamPeak
./project_v1/scripts/run_modelsim_rm_fast.ps1 -StreamPeak -Unfold
./project_v1/scripts/run_modelsim_rm_fast.ps1 -StreamPeak -Unfold -PeakLanes 32
./project_v1/scripts/run_modelsim_codec_fast.ps1 -VendorRam
./project_v1/scripts/run_modelsim_codec_fast.ps1 -VendorRam -RmUnfold -RmStreamPeak -RmPeakLanes 32 -RsPairDen -RsCompact
E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_rm_explore.tcl
E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_explore.tcl
```

Reports: project_v1/reports/rm_explore, codec_explore and modelsim.
Leaf LUTs cannot be added to a separately synthesized RS to claim a
whole-codec area; use the matched codec synthesis reports.
Streaming maximum selection is established engineering, not a claim
of a new coding algorithm or publication-level novelty.
