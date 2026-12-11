# HQC v5.1 whole-KEM ablation

All four presets share bitmapfast scheduling, the early rejection
hash, and identical local RM prefix placement. The control uses
the original multiplier data path and direct RS recovery. The
multiplier factor selects physical wrap rephasing; the decoder
factor selects root-grid recovery. No other functional macros
should differ. This controls the comparison within HQC v5.1;
it is not a cross-version or board signoff result.

From the worktree root, prepare the pinned HQC v5.1 KATs and
generate both WB fixture/ROM exports as described in the
thesis execution and root-grid recovery notes. Then:

```powershell
$sim = './project_v1/scripts/run_modelsim_hqc51_keygen.ps1'
foreach ($role in 'control','mul','decode','joint') {
    & $sim -Ablation $role
    & $sim -Ablation $role -Encaps
    & $sim -Ablation $role -Decaps
}
Push-Location project_v1
try {
    foreach ($role in 'control','mul','decode','joint') {
        $variant = "ablation_$role"
        & E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch `
            -source scripts/synth_hqc51_baseline.tcl -tclargs $variant
        if ($LASTEXITCODE) { throw "$variant synthesis failed" }
        ./scripts/route_hqc51.ps1 -Variant $variant
    }
} finally { Pop-Location }
./project_v1/scripts/report_hqc51_ablation.ps1
```

The JSON report matches each simulation receipt to its
configuration, reference receipt and log hash, then checks
the route's synthesis checkpoint hash. Its interaction
columns use joint minus each single factor plus control.
The encoder is included in the reported KEM codec hierarchy.
It does not replace the independently routed RS-RM decoder
result. No AT is credited to an incomplete corpus or failed
timing point.

## Routed And Functional Results

Experiment sources: Git `35f6b38815d726a4d7df4eb2431192285a641b53`.
Vivado 2022.2, xc7a200tfbg484-3, same 175 MHz OOC constraint.
All four implemented checkpoints pass hold, routing-integrity,
DRC, and DSP0 checks, but miss setup.

| Preset | KEM LUT | Mul LUT | FF | BRAM36 eq. | WNS / WHS (ns) | Max Decaps / FO clocks |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Control | 29692 | 11102 | 17058 | 26 | -1.783 / +0.055 | 9714 / 9714 |
| Multiply only | 28515 | 8439 | 17179 | 26 | -1.910 / +0.060 | 9714 / 9714 |
| Decode only | 29956 | 11111 | 17706 | 24 | -1.915 / +0.072 | 9690 / 9690 |
| Joint | 29094 | 8389 | 17830 | 24 | -1.334 / +0.025 | 9690 / 9690 |

All four Decaps runs pass 100 valid and 100 paired FO
reject cases from the pinned C reference pack. The same four
presets also pass 100 KeyGen and 100 Encaps cases each, all
at maxima of 2769 and 4958 clocks, respectively. The verified
table JSON is generated at `reports/thesis_v51/kem_ablation_100.json`
by redirecting/marshalling the report script output. Rephasing
saves 2663 mapped multiplier LUT in the isolated whole-KEM
comparison without changing Decaps clocks. Root grid saves two
BRAM36 equivalents and 24 Decaps clocks with the early-hash
schedule fixed. Joint LUT is 315 higher than the additive
estimate derived from the single-factor whole-KEM LUT deltas;
isolated mapping differences do not add linearly.

The joint point misses area, cycles and setup, and AT is not
reported as qualified. The synthesis receipt's original dirty
flag also counted untracked files; concurrent Vivado runs
created a transient `sim/.Xil` directory after the first
synthesis launch. Retain the emitted flags with the reports.
The simulation receipts exclude untracked files and compare
the revision and functional macro set to synthesis.

## Where The Remaining Budget Goes

The joint synthesis allocates 16 BRAM36 equivalents to the
canonical low-bit-interleaved vector store. That is
two 72-bit simple-dual-port slices per 128-bit bank, with eight
independent bank returns per multiplier phase. A simple
capacity-only packing estimate ignores this width requirement.
The other eight equivalents are the two-BRAM packed host
output, two-BRAM resident product, 2.5-BRAM sampler, and
1.5-BRAM codec.

One structural opportunity is to retire KeyGen/Encaps outputs
into dead ranges of the canonical vector store, eliminating
the separate two-BRAM host result. For the streaming multiply,
this needs independent write slot/address alongside the scalar
read command: the two physical ports already have different
roles, but the logical sequencer command currently ties their
address. A first experiment must prove per-mode slot lifetimes,
including reconstructed S and immutable U/V during FO, and
keep host output stalls from changing multiplier retirement.
Fewer BRAMs alone do not resolve the much larger LUT and
Decaps-cycle gaps.

At exactly 175 MHz, the AT target is more restrictive than
meeting the individual maxima together. At 20,000 LUT and
20 BRAM36 equivalents the area proxy is at least 9240 eSlice,
which gives a total budget of 13,257 whole clocks for AT 700.
For example, KeyGen 2769 and Encaps 4958 would leave only
5530 cycles for Decaps at that area and frequency. This is
a budget calculation, not AT measured at an unconverged point.

## Phase Ledger For The Next Architecture Screen

The separate `ablation_joint_lowpipe` preset does not change
the four-way ablation. It moves the first half of the 128-bit
bitmap lookup to the existing query edge and groups low bitmap
insertion into eight 16-bit rows. A COMMIT-time assertion compares
the staged query against the current bitmap; a second compares
the proposed write mask against the original chosen index.
An immediately preceding COMMIT is already visible before the
following query edge; the FSM does not query and commit the
same candidate on one edge.

The synthesis receipts differ by one functional macro,
`HQC_BITMAP_LOW_QUERY_PIPE`. RTL differences between the two
synthesis revisions are limited to the sampler. Run the same
synthesis/route flow documented above with variant
`ablation_joint_lowpipe` to reproduce this additional screen.

At 175 MHz OOC, low-pipe routes to 29300 LUT, 17884 FF,
24 BRAM36 equivalents, and DSP0. WNS/TNS are
-1.544/-4675.490 ns (11535 setup endpoints); WHS is +0.077 ns
with no failing hold endpoints. Internal coverage, routing
integrity, and critical/error DRC pass. Against the joint
control, this costs 206 LUT and loses 0.210 ns of worst setup
slack. The worst setup path is now from the RM winner register
to the best register, consistent with the isolated decoder
bottleneck. Keep low-pipe as a rejected experiment, not the
default. See `vivado_ablation_joint_lowpipe/route_target175`;
the input checkpoint blob is `9ca89334f8cf897533e44b1e4b8bccadc6ace39f`.

The support replay independently passes 300 support sets and
22,800 ordered indices at 459..461 clocks, identical in range to
the local-bitmap control. Six C-reference vectors per operation pass at
2761/4958/9682/9682 clocks. The two-vector phase profile, including
each paired FO reject, has these identical boundaries in both
the low-pipe preset and the unmodified joint preset:

| Phase boundary | Clock difference |
| --- | ---: |
| Start to reconstructed S copy entry | 2763 |
| S copy entry to residual codec entry, with overlap | 1391 |
| Codec entry to decoded message | 1273 |
| Decoded message to re-encryption R2 copy entry | 879 |
| R2 copy entry to U compare | 1545 |
| U compare to S multiply preparation | 143 |
| S multiply preparation to V compare | 1546 |
| V compare to ST_DONE marker | 143 |

The boundary ledger sums to the ST_DONE marker (9683); the
testbench's reported latency is 9682. The intervals include
their named handoffs, so they are not per-unit busy time.
Generate the ledger with:

```powershell
./project_v1/scripts/run_modelsim_hqc51_support.ps1 -BitmapLowPipe
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint -Decaps -Cases 2 -Profile
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_lowpipe -Decaps -Cases 2 -Profile
./project_v1/scripts/report_hqc51_decaps_profile.ps1 -LogPath project_v1/reports/thesis_v51/modelsim_ablation_joint_lowpipe/decaps_2_profile.log
```

The 1682-clock Decaps gap cannot be closed by removing the two
143-clock compare intervals alone. Rejection H_J already completes
467 clocks before the decoded message in these profiles. Keep
seed-format reconstruction and FO work in the measured interval.
With the current single-engine service measurements of 1388
and 1541 clocks at weights 67 and 76, two products of each
weight consume 5858 engine clocks if they remain separate
transactions. That alone exceeds the example 5530-clock AT
allocation above, before exposed decoder and hash work. This is
a bound for the existing engine and budget, not a lower bound
on HQC: either area must fall further, or aggregate service
time must fall as well. Removing interface handoffs alone is
not sufficient at that resource point.
The next schedule screen should account for four serial products
and test streamed last-group retirement into both residual input
and FO compare, against bank/address ownership and tail wrap.
Do not count an overlap until the consumer's first accepted word
moves and the producer's service clocks remain intact. In parallel,
the full decoder still needs lower-LUT RM reduction and earlier
RS work, with first/last-word latency and correction boundaries
measured in its own harness independently of the KEM.
