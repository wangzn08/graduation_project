# Complete four-GF Gao comparison control

2026-11-17. Independent bounded codec comparison, not production KEM.

The offline control includes interpolation, thirty-slot EEA, exact
quotient/remainder recovery and sixteen systematic output bytes. Four
GF multipliers and one inverse are shared across all phases. Two
sixteen-word synchronous copies transfer intermediates, without a
whole-polynomial bus or multiport memory replication.

hqc_gao_recover checks degree and exact division and emits zero plus
failure status on rejection, matching the online bounded experiment.
It does not emulate the old C decoder's arbitrary invalid payload.
hqc_rs_gao arbitrates stages and preserves the start/busy/output/done
protocol. Neither module is in the production KEM filelist.

## Verification

4900 EEA cases, 4900 recovery cases and 4900 complete RS cases pass the
C/Gao bounded fixtures. Complete RS tail is 830 clocks for every gap-16
word, versus 531 for the ranked online engine. Burst/irregular-gap tests,
synchronous copies, reset during processing and output stalls pass.

The same tb_codec_online and hqc_codec_online outer control select either
RS engine at compile time. RM, encoder, fixtures, input/backpressure and
timing boundary are identical. Both pass 100 encode and 100 bounded
decode cases, including the same five invalid-payload differences from C.

| Complete codec | Encode clocks | Decode clocks | Routed LUT | FF | RAMB36 / RAMB18 | DSP |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| Ranked online | 326 | 1278 | 6044 | 3571 | 0 / 1 | 0 |
| Offline Gao | 326 | 1577 | 5372 | 3392 | 1 / 1 | 0 |

At the common 8 ns OOC clock, test latency is 10.224 us versus 12.616 us.
Online is 18.96% faster but uses 12.51% more routed LUT. This does NOT
meet the combined research objective of >=15% latency reduction without
an area increase. This is not complete-HQC timing or a new-algorithm claim.

The initial Gao route missed setup by 0.058 ns. The same post-route
AggressiveExplore was then applied to both checkpoints. Gao achieved WNS
+0.109 ns, TNS 0, WHS +0.123 ns, THS 0, with all 7115 routable nets routed
and no routing errors. Online remained at WNS +0.089 ns, WHS +0.094 ns,
TNS/THS 0; Vivado skipped netlist changes because its timing was already
nonnegative. Both pass selected multi-driver/loop DRC and zero DSP/latch
checks. Board I/O timing is not constrained or signed off.

## Reproduce

```powershell
./project_v1/scripts/run_modelsim_rs_gao.ps1 -FullCorpus
./project_v1/scripts/run_modelsim_codec_online.ps1 -GaoControl
./project_v1/scripts/run_modelsim_codec_online.ps1 -RankBudget
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl -tclargs gao
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl -tclargs ranked
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/postopt_codec_controls.tcl
```

The initial Gao command fails its timing gate if initial slack is negative;
its checkpoint remains available for common post-route optimization. The
final gate must pass. The control has no artificial LUT ceiling; the online
candidate retains its <=6480 initial area gate. Reports live in
reports/codec_gao_control/postopt and
reports/codec_online_dedicated_ranked/postopt. Module-only EEA/recovery
cycle counts must not be substituted for complete latency.

## Next Threshold

Online must reach <=5372 routed LUT and <=1340 complete-codec test clocks
at the same clock and arithmetic count. This expresses the original target
against measured evidence, not a relaxed criterion. Online recovery and
shared-arithmetic steering remain the main area difference.
