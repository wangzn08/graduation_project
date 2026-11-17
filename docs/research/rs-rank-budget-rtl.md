# Rank-budget RTL experiment

2026-11-17. Opt-in experiment; production KEM and the original kernel unchanged.

## Structure

hqc_wb_basis_ranked replaces the common t-long coefficient scan with
private row-local SDP addresses and degree bounds derived from weighted
ranks. There are still four coefficient banks, four shared GF multipliers
and one inverse, with no coefficient-memory replicas or full-state bus.
Reads above a row's initialized degree bound return a registered zero mask,
not stale memory. Peek/readback observes the same masking rule.

When both discrepancies are nonzero, the lower-rank pivot has dp<=do. Only
dp+1 coefficient positions need a cross-row update; the rows then use
independent Horner read addresses. When the other discrepancy is zero,
the ratio is zero and its row is unchanged. Two GF units update the pivot,
while two evaluate the previous retiring coefficient, followed by the
unchanged row's evaluation. A public counter pads either case to t+10.

The body bound follows d0+d1=t, as described in rs-rank-budget-screen.md.
This is an architectural use of known WB degree properties, not a claim
that WB/re-encoding itself is a new algorithm. Fixed completion timing
does not imply fixed addresses or resistance to power/EM leakage.

## Verified Results

- 128 random/edge frames, 3840 updates: every initialized coefficient,
  selected row/rank and exact t+10 service count pass the independent
  bit-level SV polynomial oracle, with local and external arithmetic.
- Abort/reset tests include early states and two later processing points
  after twenty accepted symbols. A new frame runs correctly afterward.
- 4900/4900 complete bounded RS cases pass C/Gao expected decisions and
  successful output bytes. Gap-16 tail is 531 clocks for every case,
  versus 851 with the original kernel.
- 100 complete encode plus 100 bounded decode fixtures pass. Encode is
  unchanged at 326 test clocks; decode is 1278 versus 1598, saving 320
  clocks / 20.03% with the same arithmetic units and test boundary.
- Fresh original-kernel control regressions still pass at 1598 clocks.

Synthesis of the complete codec: 6066 LUT including 96 LUTRAM, 3571 FF,
one RAMB18 and zero DSP. The original-kernel complete codec synthesized
to 5921 LUT, so this candidate has a 145-LUT / 2.45% synthesis area cost.
Do not report this as an area-neutral result. Completed 8 ns OOC route:
6044 LUT including 78 LUTRAM, 3571 FF, one RAMB18, zero DSP. WNS +0.089 ns,
TNS 0, WHS +0.094 ns, THS 0; selected multi-driver/loop DRC and DSP/latch
gates pass. At the same 125 MHz constraint, test latency is 10.224 us versus
12.784 us. Routed area increases 3.65% versus 5831 LUT; the test-boundary
area-time product decreases 17.11%. This is not board-level timing signoff.

The five invalid complete-codec payload differences from C remain unchanged;
this is still a bounded-decoder experiment, not a transparent production
replacement. A same-resource complete offline Gao RTL control is not yet
available, so the external comparison milestone remains open.

## Reproduce

```powershell
./project_v1/scripts/run_modelsim_wb_basis.ps1 -RankBudget
./project_v1/scripts/run_modelsim_wb_basis.ps1 -RankBudget -ExternalArithmetic
./project_v1/scripts/run_modelsim_rs_online.ps1 -FullCorpus -RankBudget
./project_v1/scripts/run_modelsim_codec_online.ps1 -RankBudget
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl -tclargs ranked
```

The switch defines HQC_RANK_BUDGET only for the experimental build. Without
it, the original kernel is selected. Reports are kept separately under
reports/codec_online_dedicated_ranked. Simulation gates <=1300 clocks for
the ranked pipelined build, while the old <=1600 gate remains in force.
