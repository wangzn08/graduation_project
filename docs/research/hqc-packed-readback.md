# R8: Pack host readback without changing its latency

The three host-visible logical vectors stay at distinct addresses.
The new 417 x 128-bit SDP packs `s`, `u`, and `v` at bases 0, 139,
and 278. The phase controller already makes their writes mutually
exclusive; an assertion checks that. `s` and `u` write the same XOR
word they did before. For `v`, the output store follows SLOT6 writes
and applies the same final-word mask. Internal use of SLOT6 remains
unchanged in this ablation. The host keeps `rd_vec/rd_addr` and the
one-edge `rd_valid`/data response for every vector, including half
selection and a different logical vector on the next clock.

This moves host reads off the shared interleaved memory before the
SDP bridge migration. It is not a claim of three simultaneous read
ports, and the shared TDP store still uses 32 RAMB36 in this variant.
The output store packs all three in two RAMB36, replacing the four
used by the two dedicated S/U stores. The combined architecture's
arithmetic budget is now 43 - 16 = 27 tiles, not a measured KEM
result with the SDP bridge active.

## Paired result against R6

The 100 C KEM/FO cases pass with identical profile CSVs. All 2,800
per-case vector and mutation files match by SHA256. The strengthened
readback test requires `rd_valid` after one edge and switches S/U/V
consecutively at the region starts and tails. It also passes the
split-memory control case. Maximum cycles remain 3,124 / 6,073 /
11,345 (the same maximum for the FO reject path).

| Metric | R6 | R8 |
|---|---:|---:|
| Post-synth LUT | 28,750 | 28,411 |
| Post-route LUT | 27,337 | 27,148 |
| Post-route FF | 13,641 | 13,626 |
| BRAM tiles | 45 | 43 |
| DSP48E1 | 0 | 0 |
| 100 MHz OOC WNS / WHS (ns) | +0.383 / +0.069 | +0.255 / +0.082 |

Both runs have zero TNS/THS and routing errors. The archived
`hqc-packed-readback-r8-gate.json` checks matched RTL manifests,
unchanged cycle traces, resource mapping and the physical comparison.
The source manifest includes the R7 bridge, but that bridge is not in
this synthesis filelist or netlist. No 125 MHz KEM or board timing
claim is made here.

From the worktree root:

```powershell
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -ResidentProduct -DirectResidual -PackResults -Profile -VendorRam -RunTag r8
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -ResidentProduct -DirectResidual -PackResults -AreaOptimized -RunTag r8
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_resident_directres_packresults_areaopt_r8 -PeriodNs 10 -RunTag 100mhz
```
