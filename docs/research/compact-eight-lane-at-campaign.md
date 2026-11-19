# Compact Eight-Lane Area-Time Campaign

Keep eight index lanes, eight single-copy vector banks and 128-bit words.
Use the archived compact implementation, not a synthesis-only version,
as the comparison point: 26053 routed LUT / 15508 FF / 31 BRAM36 tiles
at 8.25 ns and 3142 / 5479 / 8408 maximum KEM cycles.

Acceptance: at least 7% lower decapsulation AT, no keygen or encapsulation
AT regression, at most 31 BRAM36 tiles, no DSP or latch, internal OOC
setup/hold and coverage clean, and ten C KEM/FO pairs. AT uses the existing
explicit BRAM-inclusive FPGA proxy, not physical silicon area.

## Two Controlled Variants

- `l8earlygrp`: the 153-cycle group handoff alone, with the original
  quotient schedule.
- `l8earlyfact`: identical handoff and codec datapath but factor the public
  quotient schedule. F select depends on power and group, E select depends
  on degree and group, so two 64-entry distributed tables replace the
  1024-entry BRAM. Recombine the paired lane masks after the registered
  lookups. E/F addresses and valid bits do not traverse that recombination
  on their way to the falling-edge coefficient cache.

All 1024 quotient schedule addresses match the reference, including
back-to-back address changes and output retention between clock edges.
Both whole variants pass ten complete C KEM cases and ten distinct FO
mutations with maximum cycles 3086 / 5353 / 8226.

| Whole KEM synthesis | LUT | FF | BRAM tiles | DSP |
| --- | ---: | ---: | ---: | ---: |
| Handoff only | 27307 | 15467 | 31 | 0 |
| Handoff + factored quotient | 26721 | 15465 | 30 | 0 |

The factored leaf costs 51 synthesis LUT and no BRAM. The 586-LUT
whole-design difference includes mapping outside the leaf and is not
an isolated module savings claim. Both simulator/synthesizer RTL manifests
match within their respective builds.

## Routed Checkpoints At 8.25 ns

The handoff-only build passes at WNS/WHS +0.002/+0.061 ns and TNS/THS 0,
with 26189 LUT, 15468 FF, 31 tiles and DSP0. No unconstrained internal
endpoints or error/critical DRC entries are reported. Latency is
25.4595 / 44.16225 / 67.8645 us, with respective AT improvements of
1.527% / 2.046% / 1.910% versus the archived reference.
This does not replace the default or meet the 7% target. As noted in
the reference audit, the historical sequencer source digest differs
from the working sequencer; this is a comparison of complete points,
not an assertion that every physical delta is from the handoff alone.

The factored quotient build passes at WNS/WHS +0.003/+0.071 ns with clean
internal coverage and zero error/critical DRC, DSP or latches.
Routed resources are 25604 LUT, 15464 FF and 30 tiles. Cycle and latency
results match the handoff-only build. Relative to the archived reference
the keygen/encaps/decaps AT improvements are 4.216% / 4.721% / 4.589%.
The original default is retained; the factored build is the best measured
candidate in this round, not the end of the campaign.

The limiting paths now enter and leave the falling-edge GF product ROM:
numerator pending to high-table address (+0.003 ns), and high-table
output to the Q/F coefficient-cache write port (+0.033 ns). A sampler
range path follows at +0.037 ns. At unchanged routed area and cycles,
about 8.04 ns would hit the 7% decapsulation AT threshold. Prioritize both
halves of the GF product path; changing only one half or changing the
clock without routed evidence is insufficient.

## Qualified 8.00 ns Point

A single 8.00 ns route of the frozen factored-quotient synthesis DCP
initially fails setup at -0.027 ns. One post-route AggressiveExplore pass
on that exact checkpoint, without changing the clock or adding timing
exceptions, passes. `POSTOPT_INPUT_BLOB` binds the physical pass to its
input checkpoint, and the reports show zero routed net errors.

| Metric | Archived compact | Qualified factored |
| --- | ---: | ---: |
| OOC period, ns | 8.25 | 8.00 |
| Routed LUT / FF | 26053 / 15508 | 25750 / 15472 |
| BRAM36 tiles / DSP | 31 / 0 | 30 / 0 |
| Keygen / encaps / decaps, us | 25.9215 / 45.20175 / 69.366 | 24.688 / 42.824 / 65.808 |
| AT improvement, keygen / encaps / decaps | Reference | 6.8530% / 7.3437% / 7.2156% |

Setup/hold WNS/WHS are +0.012/+0.063 ns and TNS/THS are zero.
Internal timing coverage, latch, DSP and error/critical DRC checks pass.
The vector bridge still uses eight canonical banks (16 RAMB36 total);
the multiplier is the eight-lane implementation. This is an OOC
qualification point, not a board-level or higher-frequency claim.

`reports/identities/l8earlyfact_8ns` contains the frozen simulation,
vectors, synthesis and route evidence. Verified 334 artifact SHA-256
records and 200 exact RTL files; the one RTL file changed during the
later GF experiments was recovered from `a12851a` and hash-checked.
All 281 vector/metadata files match the original compact run byte for
byte. The default compact configuration remains unchanged.

## Break-Even Budget

At 8226 maximum decapsulation cycles, the 7% AT threshold permits the
following routed total-LUT budgets while the LUT/BRAM term dominates
the proxy. These are limits, not predicted synthesis values.

| OOC period | 30 tiles | 29 tiles |
| --- | ---: | ---: |
| 8.25 ns | 24314 | 25162 |
| 8.00 ns | 25868 | 26716 |

This separates a feasible additional BRAM/timing experiment from a small
logic tweak with no path to the campaign target.

## Reproduction

Use the compact reference feature set plus `-EarlyGroup` and distinct
`-RunTag l8earlygrp`. For the second variant also pass
`-FactoredQuotient` and use `-RunTag l8earlyfact`. The leaf check is
`scripts/run_modelsim_quotient_schedule_factored.ps1`.
The archive script binds reports, checkpoints and regression vectors
to their historical RTL digests; it does not substitute newer working
copies for the old source identities.
