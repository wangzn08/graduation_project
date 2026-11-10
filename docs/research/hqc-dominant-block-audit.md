# Dominant-block audit: multiplier and decoder

This audit is deliberately scoped to the two biggest opportunities
in the whole-KEM trace. The routed module harnesses are not whole-KEM
measurements and do not establish the campaign targets.

## Measured decode bottleneck

With the R16 flags and the 125 MHz simulation clock, case 00 returns
the C shared keys at 3,130 / 5,479 / 10,261 cycles. This is one case,
not a C100 maximum. The valid and reject decaps profiles agree.
The 3,224-cycle `DC_CODEC_FEED` partition is:

| Codec state | Cycles |
|---|---:|
| RM input collection | 143 |
| RM wait | 1,288 |
| RS start and send | 12 |
| RS output wait | 1,780 |
| Codec done | 1 |

Only five cycles have codec input ready with no residual available.
The RM wait consists of 644 FHT cycles and 644 peak/search/reduction
and completion cycles. The RS vector traversal consumes 1,190 cycles:
BM update/dot 300/290, Z copy/dot 10/140, numerator 150, and
denominator factor/accumulate 150/150. Denominator setup and outer
loop states cost another 68 cycles. Optimizing the input handshake
cannot materially close the decaps gap.

## Fixed pair schedule for error magnitudes

For a real locator beta_i, the original denominator is the product
of (1 XOR beta_j / beta_i) over the other 14 slots. Missing roots are
represented by zero beta_j. In characteristic two this equals
the product of (beta_i XOR beta_j), divided by beta_i^14. Generate
each unordered pair difference once and update both products with
the existing two GF multipliers. During Chien traversal, carry
alpha^(14*position) by a constant linear transform. At magnitude
evaluation multiply the numerator by the stored beta_i^14 before
the existing inversion and multiply. Zero-padded slots still run
the same fixed schedule; their corrections are masked as before.

The factor/accumulate and outer loop schedule (368 cycles) is
replaced by one initialization, 105 unordered pairs, and 15
numerator scaling cycles. The XPM RS test passes 200 C cases,
including uncorrectable inputs and four reset/restart points.
Maximum decode falls from 1,779 to 1,532 cycles (247, or 13.9%).
This changes how the HQC error-value products are scheduled, not
the code or correction rule. The underlying error-value formulation
is described in the [HQC specification](https://pqc-hqc.org/doc/hqc-specification_2020-05-29.pdf);
no novelty claim is made from the algebra alone.

The compact variant uses a two-read LUTRAM root table. Read indices
past the actual root count are masked to zero, so the payload RAM
needs no clear. The stored Chien position addresses eight six-input
truth tables for the normalization; there is no per-root scale
register. It passes the same 200 cases, with the fourth reset
specifically interrupting the unordered-pair accumulation.

| RS module, 8 ns OOC | Routed LUT | FF | RAMB36 | Max decode | WNS / WHS (ns) |
|---|---:|---:|---:|---:|---:|
| Baseline | 2,800 | 1,253 | 4 | 1,779 | +0.729 / +0.112 |
| Pair, initial register table | 3,228 | 1,641 | 4 | 1,532 | +0.388 / +0.118 |
| Pair, compact LUTRAM/ROM | 3,147 | 1,395 | 4 | 1,532 | +0.334 / +0.075 |

All three have zero DSP, TNS and THS. The compact candidate saves
cycles but costs 347 LUT over baseline; the module LUT-cycle product
improves by only about 3.2%. Keep it opt-in. A useful follow-up is to
schedule pairs against the two existing coefficient banks and retire
denominators there instead of using a dynamic two-write register file.
Opposite-parity pairs can update both banks; same-parity pairs require
serialization or a different bank assignment. The current measurements
do not establish that this next schedule will fit the port budget.

## Progressively narrowed operand funnel

Each bank's 256-to-128-bit logical window is shifted in high-to-low
groups, retaining only 160, 136, 130 and finally 128 bits. After
consuming the coarse offset, discarded positions cannot reach any
of the 128 outputs under the remaining shift. This is a local
datapath ablation of the largest block, not an alternative
multiplication algorithm or a change to bank service.

The XPM SDP fast-stage test passes all 128 shift values, 120
official C multiplier cases, and abort/restart coverage. At weights
66/75 it still takes 1,444/1,604 cycles in that module harness.

| SDP multiplier harness, 8/4 ns OOC | Baseline | Narrow funnel |
|---|---:|---:|
| Routed total LUT, including source store | 9,753 | 9,391 |
| Routed multiplier instance LUT | 9,516 | 9,243 |
| Routed total FF | 5,071 | 5,063 |
| RAMB36 / DSP | 18 / 0 | 18 / 0 |
| WNS / WHS (ns) | +0.050 / +0.058 | +0.026 / +0.096 |

Both runs have zero TNS/THS and zero routing errors. The whole
harness saves 362 LUT (3.7%); it preserves cycle count but has only
26 ps of setup margin at this constraint. This is not enough to
close the whole-KEM area gap. Keep the original shift as the
control. The next multiplier comparison should keep the same
eight physical read banks but regroup their bandwidth into a wide
word for fewer concurrent indices. In that variant the bank
permutation, wrap at 17,669 bits, output address mapping and
accumulator must all be charged to the measured architecture.

Artifacts: `project_v1/reports/l8_sdp_operand_faststage_audit`,
`l8_sdp_operand_faststage_narrow_audit`, `rs_bram_audit`,
`rs_bram_pair_audit`, and `rs_bram_pair_compact_audit` under the
same reports directory. No new whole-KEM C100 or implementation
result is claimed for either change.

## Reproduction

From the research worktree:

```powershell
./project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1 -Window -SharedFunnel -NarrowFunnel -ReadAhead -FastStage -SdpOperand -VendorRam -RandomCases 100
./project_v1/scripts/run_modelsim_rs_bram.ps1 -VendorRam -PairDen
./project_v1/scripts/run_modelsim_rs_bram.ps1 -VendorRam -PairDen -Compact

$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$env:HQC_SDP_FAST_STAGE = '1'
$env:HQC_SDP_FUNNEL_AUDIT = '1'
$env:HQC_RS_PAIR_AUDIT = '1'
$env:HQC_RS_PAIR_COMPACT = '0'
foreach ($enabled in '0','1') {
    $env:HQC_NARROW_FUNNEL = $enabled
    $env:HQC_RS_PAIR_DEN = $enabled
    & 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch -source project_v1/scripts/route_l8_sdp_operand.tcl
    & 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch -source project_v1/scripts/synth_rs_bram.tcl
}
$env:HQC_RS_PAIR_DEN = '1'
$env:HQC_RS_PAIR_COMPACT = '1'
& 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch -source project_v1/scripts/synth_rs_bram.tcl
```
