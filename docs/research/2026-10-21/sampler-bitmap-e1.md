# E1: Exact Bitmap Membership in the HQC-128 Sampler

## Scope

This experiment implements the E1 step from the architecture review. It changes
membership lookup, not the sampling algorithm. The current C model remains the
algorithm oracle. No v2 RTL or constants are imported.

The change is opt-in through `HQC_SAMPLER_BITMAP` / `-Bitmap`, default off.
The paired configuration enables Window, RangePipeline, FoPipeline,
SharedFunnel, RsConst and VectorPipeline, with P=2. HashMulOverlap is OFF in
both runs. The interrupted overlap experiment is archived separately in
commit aff6022 and is not a routed accepted baseline.

## Architecture

- Replace 14 replicated index scan memories with exact bitmap lookup.
- Retain four 128x15-bit index memories for the existing four-way synchronous
  index read interface. Ordered indices and bitmap membership coexist.
- Keep positions 0..127 in a 128-bit register mask. Store higher positions in
  a synchronous 277x64-bit block RAM with per-word validity tags.
- Reset validity tags, not the RAM payload. Capture validity with the RAM query;
  invalid words return logical zero. Query and commit are separate states.
- SUPPORT1 preserves its 24-bit assembler, rejection threshold, reduction,
  rejection sequence and index order. Only duplicate membership lookup changes.
- SUPPORT2 preserves FastRange mapping and reverse duplicate correction. A
  duplicate falls back to its index i, below 75, covered by the low register mask.
  Registered index writes drain before reverse scanning and before done.

The bitmap is retained after completion and verified against the final ordered
support. It is not yet exposed to the vector sequencer. No clear/scatter pass
has been removed, and no output/multiply fusion benefit is counted here.
There is no new full-polynomial mux, data replica or DSP.

## Verification

- C sampler vectors: 300 cases (100 seeds each for SUPPORT1 weight 66,
  SUPPORT1 weight 75 and SUPPORT2 weight 75), all ordered indices and exact
  random byte consumption checked. Both pipelined and serial range modes pass.
- Fresh flag-off pipelined control: the same 300 cases pass.
- Directed bitmap test: 15 cases pass. Covers repeated candidates, threshold
  rejection, 0/63/64/127/128/129/N-1 boundaries, all-zero/all-one random words,
  weights 1 and 2 in both modes, back-to-back jobs and mid-operation reset.
  Checks the complete logical bitmap, including unused tail bits.
- Full KEM: 100 paired C seed cases in each configuration. Each case checks
  keygen, encaps, valid decaps and FO rejection. All pass with zero errors.
- Transfer counts and multiplier/codec busy work counts are unchanged.
- Official C model audit: PASS. No golden model/vector edits.

Normal module maximum cycles with pipelined range mapping:

| Operation | Scan control | Bitmap |
|---|---:|---:|
| SUPPORT1 | 1110 | 872 |
| SUPPORT2 | 726 | 640 |

KEM maximum cycles over the paired 100 cases:

| Job | Before | After | Per-case savings range |
|---|---:|---:|---:|
| Keygen | 4777 | 4401 | 372..376 |
| Encaps | 8093 | 7835 | 252..258 |
| Decaps | 14334 | 13887 | 438..448 |
| FO reject | 14334 | 13887 | 437..448 |

At the tested 100 MHz clock these maxima correspond to
44.01 / 78.35 / 138.87 us for keygen / encaps / decaps.

## Matched Resource Results

Vivado 2022.2, xc7a200tfbg484-3. Full RTL SHA256 manifests match between runs;
only SAMPLER_BITMAP differs in the synthesis configuration.

| Metric | Post-synth before | Post-synth after | Post-route before | Post-route after |
|---|---:|---:|---:|---:|
| Total LUT | 36255 | 35945 | 34827 | 34418 |
| LUTRAM | 2056 | 2056 | 1140 | 1140 |
| FF | 17125 | 17510 | 17111 | 17502 |
| RAMB36 | 40 | 41 | 40 | 41 |
| RAMB18 | 14 | 4 | 14 | 4 |
| BRAM tiles | 47 | 43 | 47 | 43 |
| DSP | 0 | 0 | 0 | 0 |

Sampler post-synth LUT grows from 1512 to 1639, and FF from 499 to 905.
Its memory changes from 14 RAMB18 to 1 RAMB36 + 4 RAMB18. The register mask,
validity tags and bitmap controller cost logic. Whole-design optimization also
changes surrounding mapping, so the whole-design LUT delta must not be
attributed directly to a smaller sampler LUT count.

The accepted benefits are lower latency and four fewer BRAM tiles. The total
post-route LUT decrease is 409 (1.17%), not a breakthrough area result.
The 20000-LUT objective is NOT met.

## Timing and Remaining Warnings

Both runs use a 10 ns OOC clock with reference root BUFGCTRL_X0Y0.

| Metric | Before | After |
|---|---:|---:|
| WNS (ns) | +0.367 | +0.254 |
| WHS (ns) | +0.022 | +0.050 |
| TNS / THS | 0 / 0 | 0 / 0 |
| Unrouted / partially routed / overlapping nets | 0 / 0 / 0 | 0 / 0 / 0 |

Both DRC reports contain 44 warnings: CFGBVS-1 (1), CHECK-3 (2),
REQP-1839 (20), REQP-1840 (20), RTSTAT-10 (1). The async-reset-driven BRAM
control warnings remain a reset-safety limitation; equal report totals do not
prove all underlying instances identical because report limits are reached.
No board LOC, IOSTANDARD, I/O delays or bitstream are provided. These results
are internal timing evidence, not complete board/reset signoff or an Fmax claim.

## Reproduce

Run from the worktree root. Append `-Bitmap` for the candidate; omit it for
the matched control. Use distinct RunTag names for independent runs.

```powershell
./project_v1/scripts/run_modelsim_sampler_fast.ps1 -RangePipeline -Bitmap
./project_v1/scripts/run_modelsim_sampler_fast.ps1 -Bitmap
./project_v1/scripts/run_modelsim_sampler_bitmap_edges.ps1
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -Profile -RunTag gate100
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap -PeriodNs 10 -RunTag 100mhz
```

Candidate synthesis and route reports:
`project_v1/reports/l8_window/kem_window_range_fo_shared_rsconst_vector_bitmap/`.
Fresh control:
`project_v1/reports/l8_window/kem_window_range_fo_shared_rsconst_vector_fresh_bitmap_control/`.
Each includes a `route_100mhz` directory with timing, utilization, DRC and DCP.
Candidate KEM logs:
`project_v1/reports/modelsim/l8_window_range/fo_pipeline/shared_funnel/rs_const/vector_pipeline/bitmap/profile/run_gate100/`.
Control KEM logs use `vector_pipeline/profile/run_bitmap_control/`.

`tools/check_sampler_bitmap_gate.py` checks matching provenance, paired cases,
strict per-job cycle improvement, transfer/work invariants, BRAM mapping,
whole-design LUT decrease, zero DSP and optional routed timing. Its archived
result is `sampler-bitmap-e1-gate.json` alongside this report.

## Next Experiment

E2 should consume retained bitmap words directly in vector initialization and
merge, removing separate clear/scatter traffic. It requires its own interface,
correctness and port-ownership proof and paired area/timing measurements.
Exact bitmap membership alone is not claimed as a novel publication contribution.
Fusion and demonstrably conflict-free memory scheduling remain hypotheses to test.
