# Complete experimental codec physical baseline

2026-11-17. Initial milestone passed, research goal still open.

## Scope

HQC-128 RS(46,16), repeated RM(1,7), 128-bit stream, xc7a200tfbg484-3.
This independent codec is not referenced by the production KEM filelist.
The decoder owns four shared GF multipliers and one inverse. Encoding
uses fixed-generator XOR maps, not additional variable GF multipliers.
No golden algorithm, RS constants or existing C vector files are changed.

## Results

| Measurement | Value |
| --- | ---: |
| Synthesis LUT, including LUTRAM | 5921 |
| Routed LUT, including LUTRAM | 5831 |
| Routed FF | 3609 |
| RAMB36 / RAMB18 / DSP | 0 / 1 / 0 |
| OOC clock | 8 ns / 125 MHz |
| Routed WNS / TNS | +0.018 ns / 0 |
| Routed WHS / THS | +0.074 ns / 0 |
| Encode test clocks | 326 |
| Decode test clocks | 1598 |

The clock margin is small. This is register-path OOC timing, not board-level
I/O timing or a guarantee of any higher clock. Multi-driver and combinational
loop DRC checks pass; no latch or DSP primitive is present.

Routed hierarchy: encoder 528 LUT, RM decoder 2205 LUT, online RS decoder
3045 LUT, codec glue 56 LUT. Cross-hierarchy LUT combining means these
entries are not a strictly additive accounting partition.

## Avoided duplicate hardware

The first complete experiment instantiated hqc_codec_fast with decode tied
low. Synthesis still retained its internal decoder: that encoding branch
alone used 6241 LUT, and the complete experiment used 11459 LUT.
The dedicated hqc_codec_encode_only implements the same RS generator and
RM affine map, with no decoder state machine, decoder RAM or FHT. The new
complete synthesis total is 5921 LUT. This is removal of duplicate hardware
in the experimental wrapper, not a 48% improvement over production KEM.

## Correctness and comparison boundary

100 C encoding fixtures pass every output word, keep and last field.
100 bounded decoding fixtures pass output bytes and status; successful
outputs additionally match the original C decoder. Five invalid payloads
differ from C as documented in rs-online-pipelined-recovery.md. Reset and
output backpressure are tested. The RS kernel separately passes all 4900
bounded C/Gao cases. This is not a complete-KEM or DFR signoff.

The cycle measurements use the same testbench start/done boundary and
deterministic backpressure. With dedicated encoding in both configurations,
conservative division gives 326 encode / 1787 decode clocks, versus 326 /
1598 with pipelined division. Do not compare these counts with a paper's
no-stall kernel timing without normalizing the boundary. The 15% research
target against a same-resource offline Gao RTL control remains unproven.

## Reproduction and reports

```powershell
./project_v1/scripts/run_modelsim_codec_online.ps1
./project_v1/scripts/run_modelsim_codec_online.ps1 -ConservativeDivision
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl
```

Reports: project_v1/reports/codec_online_dedicated/{hierarchy_synth,
hierarchy_route,timing_route,ram_synth,route_status,drc_route}.rpt.
The Tcl gates routed LUT <=6480, nonnegative setup/hold, zero DSP/latches
and the selected DRC checks. The simulation gates <=1600 decode clocks.

Next: complete the independent four-GF Gao control, compare real routed
latency/area, resolve the invalid-input payload contract before considering
production integration. Known WB/re-encoding mathematics is not claimed as
a new algorithm.
