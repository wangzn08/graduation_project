# Integrated phase-scheduled vector store (R10)

R10 connects the previously tested bridge and MMCM to the whole KEM.
The scalar and auxiliary streams return together at C3, so the
resident product read address is delayed two core cycles. The
multiplier returns at C2 and uses its existing read-ahead option.
The hash prefetch queue reserves four credits across in-flight reads
and buffered words. A credit is returned after the last half of a
word is consumed. The packed host RAM remains on the core clock and
keeps the one-edge readback. The interface stalls start and stream
acceptance while the MMCM is acquiring lock; cycle comparisons start
at acceptance, not at reset. An operating clock failure is outside
the functional test contract and requires a reset.

The TDP path remains buildable. The research question here is the
effect of changing the bank service schedule without duplicating the
vector store, not whether dual-pumping itself is new. The first paired
case increased keygen / encaps / decaps from 3109 / 6073 / 11330 to
3129 / 6343 / 12134 cycles. In decaps, the two scatter wait states
added 300 cycles, the serialized final V response state added 276,
and codec feed added 186. Other states also changed, partly due to
different overlap. These counts identify scheduling costs, not
algorithmic work changes.

## Paired whole-KEM results

Both variants use the same part and 8 ns OOC route constraint.
All 100 C cases and all 100 FO mutations pass under XPM/MMCM
simulation. The 2,800 per-case vector files are byte-identical by
SHA-256, and every monitored transfer count matches. The paired
cycle penalties are exactly 20 / 270 / 804 for all cases. The cycle
boundary is accepted start to done; preload, host readback and
board timing are not included.

| Metric | R8 TDP | R10 SDP |
|---|---:|---:|
| Routed LUT | 27,614 | 26,314 |
| Routed FF | 13,741 | 17,037 |
| BRAM tiles | 43 | 27 |
| DSP48E1 | 0 | 0 |
| WNS / WHS (ns) | -0.637 / +0.053 | -0.855 / +0.058 |
| Keygen max | 3,124 | 3,144 |
| Encaps max | 6,073 | 6,343 |
| Decaps / reject max | 11,345 | 12,149 |

R10 meets the BRAM and DSP limits. It does not meet the LUT, timing
or cycle targets. Its TNS/THS are -175.817/0 ns. Both clock crossings
have positive setup slack (core-to-fast +0.159 ns, fast-to-core
+0.035 ns). The worst path is entirely in the core: sequencer state
to packed readback BRAM write data, with 6.495 ns of routing in the
8.582 ns data path. Prioritize registering the host write packet
and draining that register before done, preserving one-edge host
reads. The R8 worst path is also in the packed host store, but ends
at its read enable. The paired checks and failure are retained in
`hqc-integrated-sdp-r10-gate.json`.

## Reproduction

From the research worktree:

```powershell
$common = @('Window','RangePipeline','FoPipeline','SharedFunnel','RsConst',
            'VectorPipeline','Bitmap','ResidentProduct','DirectResidual','PackResults','SdpVectors')
$options = @{}
foreach ($name in $common) { $options[$name] = $true }
./project_v1/scripts/run_modelsim_multikem.ps1 @options -Cases 100 -Profile -VendorRam -RunTag r10
./project_v1/scripts/synth_l8_window_kem.ps1 @options -AreaOptimized -RunTag r10
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_resident_directres_packresults_sdp_areaopt_r10 -PeriodNs 8 -RunTag 125mhz
```

The R10 synthesis configuration text has a stale 6.667 ns field.
The synthesis Tcl constrains the SDP variant to 8 ns, and the
implementation reasserts that period. The routed timing report and
route gate, not the stale text field, are authoritative.

## Streamed FO V (R11)

Add `-StreamFoV` to the SDP options. The recomputed V is produced
from two matched vector reads and the resident product, with a
separate issue and retirement address. Instead of overwriting the
internal encoded V, the final word is written only to the packed
readback RAM. The comparator still covers every word and the final
sticky mismatch reduction is unchanged.

The three-case XPM/MMCM smoke run passes the valid and reject paths
and explicitly reads back all regenerated V words on valid decaps.
Each case saves 548 cycles in decaps/reject against R10. Keygen and
encaps cycles are unchanged. This is a separate experiment, not the
configuration covered by the R10 100-case run.

R11 synthesized to 28,529 LUT, 27 BRAM tiles and zero DSP. This is
1,192 LUT more than R10 at synthesis. Rebuilt hierarchy attribution
moved substantially even in unchanged blocks, so the delta cannot be
assigned solely to the FO control mux. No R11 timing closure is claimed.

## Residual credits (R12)

Add `-ResidualQueue` to the R11 options. The credit counter covers both
issued vector/product pairs and received XOR words until the codec
accepts them. Requests increment the issue address, while consumption
increments a separate index for the last-word marker. Assertions
check queue bounds and that all 138 words have retired at codec done.

The same three XPM/MMCM cases save another 460 cycles each in decaps
and reject, for 1,008 fewer than R10. The largest smoke counts are
3,141 / 6,343 / 11,138; these are not C100 maxima. The TDP control
also passes its single-case smoke with both switches disabled.

R12 synthesized to 27,692 LUT, 16,868 FF, 27 BRAM tiles and zero DSP.
Its synthesized LUT count is 355 above R10 and 837 below R11. R12 is
not yet a routed or C100 result.

## Next scheduling target

The two RMW scatter loops account for 300 of R10's extra decaps cycles.
The sampler already builds exact support membership in its duplicate
bitmap. A candidate can drain that bitmap as 128-bit rows after each
sample, instead of clearing a vector and replaying every sparse index.
The existing 64-bit bitmap and low-index side register must preserve
support2 duplicate fallback and read-as-zero for invalid rows. Compare
a two-bank dense drain with the serial RMW trace and count the extra
BRAM explicitly. This has no bearing on the separately required
timing repair, which should be guided by the routed path reports.
