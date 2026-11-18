# Whole-KEM Hybrid Codec Integration

2026-11-18. This is a whole HQC-128 synthesis measurement, not an estimate
formed by subtracting independent leaf results. Top hqc_kem_top, P=2,
xc7a200tfbg484-3, Vivado 2022.2, max_dsp=0, 8 ns OOC clock. No routing or
whole-KEM clock signoff is claimed. The independent codec's +0.001 ns WNS
does not transfer to this integrated design.

| Post-synthesis resource | Hybrid integrated | Old-codec reference |
|---|---:|---:|
| Total LUT, including LUTRAM/SRL | 26820 | 29151 |
| Logic LUT | 24440 | 26735 |
| FF | 15083 | 17017 |
| BRAM36 / BRAM18 | 28 / 26 | 26 / 4 |
| BRAM36 equivalent | 41 | 28 |
| DSP / latch | 0 / 0 | 0 / 0 |
| BUFG / MMCM | 2 / 1 | 2 / 1 |
| Codec hierarchy LUT | 3051 | 5548 |

Raw synthesis LUT difference is -2331 (-8.00%), FF -1934, BRAM +13 tiles.
The reference is NOT a newly validated functional baseline: in the current
working tree, its first decapsulation hits Sponge msg_last/msg_keep
assertions and times out. Do not claim a valid before/after speedup from
that run. These pre-existing overlap edits were preserved, not reverted.
Source SHA256 manifests describe the measured working tree, not clean HEAD.

The hybrid passes ten C-generated full-KEM cases: 30 normal stage passes
and ten FO-rejection passes. Keygen/encaps/decaps clocks are 3130/5479/8396
for these cases. Mutations cover U/V bodies, boundary bytes, valid and
unused U-tail bits, V tail, and both ends of the salt. These tests do not
prove arbitrary invalid ciphertext equivalence. The independent bounded
decoder still differs from raw C on five invalid-message payload cases;
FO comparison and fallback remain in the sequencer and are not bypassed.

Integration is opt-in via HQC_CODEC_HYBRID in hqc_kem_seq_fast. The
hqc_codec_hybrid_kem adapter supplies fixed ROM files and the unchanged
128-bit ready/valid interface to hqc_codec_aligned. The hybrid filelist
selects the explicit one-hot recovery and mixed BRAM/LUT descriptor ROM.
Default/legacy compilation still selects hqc_codec_fast.

## Reproduction

Run from the worktree root. Existing ROM constants are required; generate
them with project_v1/scripts/run_modelsim_codec_aligned_hybrid.ps1 if absent.

```powershell
$options=@{
  Window=$true; RangePipeline=$true; FoPipeline=$true; SharedFunnel=$true
  RsConst=$true; VectorPipeline=$true; Bitmap=$true; ResidentProduct=$true
  DirectResidual=$true; PackResults=$true; SdpVectors=$true; StreamFoV=$true
  ResidualQueue=$true; HostWritePipe=$true; DenseSupport=$true
  FoldDenseError=$true; BitmapLookahead=$true; DecHOverlap=$true
}
./project_v1/scripts/run_modelsim_multikem_hybrid.ps1 @options -Cases 10 -VendorRam -RunTag hybrid_codec
./project_v1/scripts/synth_hybrid_kem.ps1 @options -RunTag hybrid_codec
./project_v1/scripts/synth_l8_window_kem.ps1 @options -RunTag hybrid_control
./project_v1/scripts/run_modelsim_multikem.ps1 @options -Cases 10 -VendorRam -RunTag hybrid_control
./project_v1/scripts/summarize_hybrid_kem.ps1
```

The fourth command intentionally records the disclosed reference failure;
it is not a successful regression command. Do not use fail-fast chaining
to suppress or relabel that failure.

Native reports and comparison JSON are copied to the short path
project_v1/reports/kem_hybrid_integration/{hybrid_codec,hybrid_control}.
Original source directories and checkpoint SHA256 are in comparison.json.
Original DCPs remain under reports/l8_window/kem_*_hybrid_codec and
kem_*_hybrid_control. No bitstream or board-level constraints are produced.
