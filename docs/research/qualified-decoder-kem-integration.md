# Whole-KEM integration of the compact HQC-128 decoder

The `-QualifiedDecoder` option connects the qualified RM/RS datapath
to the primed eight-lane HQC-128 KEM. The codec still supports encoding
for Encaps; only the decoder and its GF multiplier source change.
The KEM interface, C model and archived `enc5000prime10_8ns` baseline
remain unchanged. ModelSim and Vivado take decoder defines from
`project_v1/scripts/kem_qualified_decoder_defines.txt`. The option
is off by default and cannot be combined with a different GF variant.

The integrated ModelSim run used 10 C vector sets and 10 serialized
ciphertext FO reject mutations. Its 270 vector files match the archive
byte-for-byte. All ten per-engine profile CSVs match as well.
All four cycle counts match the archive for every case:

| Stage | Maximum cycles |
| --- | ---: |
| KeyGen | 2741 |
| Encaps | 4979 |
| Decaps | 7796 |
| FO reject | 7796 |

Both syntheses used Vivado 2022.2, `xc7a200tfbg484-3`, `P=2`,
8 ns OOC and the same synthesis strategy. The synthesis report
retains the encoder and shows exactly two shared schedule/RM RAMB18E1.

| Post-synthesis resource | Archived KEM | Integrated KEM |
| --- | ---: | ---: |
| KEM LUT | 28672 | 27820 |
| KEM FF | 15706 | 15651 |
| KEM BRAM36 equivalents | 30 | 26.5 |
| KEM DSP | 0 | 0 |
| Encode/decode codec LUT | 3540 | 3193 |
| Encode/decode codec BRAM36 equivalents | 6 | 2.5 |

## Routed result

The first 8 ns route (`qdecode8`) has -0.048 ns WNS. The same
post-route `AggressiveExplore` step used for the archived control
produces the accepted `qdecode8post` result:

| Routed resource | Archived KEM | Integrated KEM |
| --- | ---: | ---: |
| KEM LUT | 27560 | 26357 |
| KEM FF | 15758 | 15638 |
| KEM BRAM36 equivalents | 30 | 26.5 |
| KEM DSP | 0 | 0 |
| Encode/decode codec LUT | 3573 | 3152 |
| Setup WNS (ns) | +0.006 | 0.000 |
| Hold WHS (ns) | +0.069 | +0.072 |

The whole KEM saves 1203 routed LUT (4.4%) and 3.5 BRAM36
equivalents (11.7%) without a cycle change. The codec hierarchy
saves 421 LUT (11.8%). Cross-hierarchy placement and optimization
can influence the whole-design count. The timing report marks the
worst setup path MET, with zero failing setup and hold endpoints.
There are no route errors, no DSP or latches, and no error/critical
DRC. This is internal OOC signoff with essentially zero setup
headroom, not a board timing result.

Reports and `integration_sha256.csv` live under
`project_v1/reports/l8_window/kem_window_range_fo_shared_rsconst_vector_bitmap_resident_directres_packresults_sdp_fov_rq_hwp_ds_fde_bla_dho_qdecodekem`.
The named simulation run contains the case-wise `cycle_compare.csv`.

## Reproduce

From the worktree root, use a distinct run tag. Leave the flag off
for the original codec. Independent decoder reports predate this
adapter edit; verify those exact RTL hashes in their producing revision
`1aa2d9a`.

```powershell
$cfg = @{
  Window=$true; RangePipeline=$true; FoPipeline=$true; SharedFunnel=$true
  RsConst=$true; VectorPipeline=$true; Bitmap=$true; ResidentProduct=$true
  DirectResidual=$true; PackResults=$true; SdpVectors=$true; StreamFoV=$true
  ResidualQueue=$true; HostWritePipe=$true; DenseSupport=$true; FoldDenseError=$true
  BitmapLookahead=$true; DecHOverlap=$true; EarlyGroup=$true; FactoredQuotient=$true
  EntropyReplay=$true; QualifiedDecoder=$true; RunTag='qdecodekem'
}
& ./project_v1/scripts/run_modelsim_multikem_compact.ps1 @cfg -VendorRam -Profile -Cases 10
& ./project_v1/scripts/synth_compact_kem.ps1 @cfg
$synth = Get-ChildItem project_v1/reports/l8_window -Directory -Filter '*qdecodekem'
$env:HQC_ROUTE_FROM = ''
& ./project_v1/scripts/route_l8_window.ps1 -Variant $synth.Name.Substring(4) -PeriodNs 8 -RunTag qdecode8
$env:HQC_ROUTE_FROM = 'qdecode8'
try {
  & ./project_v1/scripts/route_l8_window.ps1 -Variant $synth.Name.Substring(4) -PeriodNs 8 -RunTag qdecode8post
} finally {
  Remove-Item Env:HQC_ROUTE_FROM
}
```
