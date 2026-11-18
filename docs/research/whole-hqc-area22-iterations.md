# Whole HQC Area22 Iterations

2026-11-18. Goal: complete HQC-128 <=22000 total LUT, <=32 BRAM36-equivalent
tiles, no DSP/latch, bit-exact KEM and FO rejection, followed by real 8 ns
whole-KEM OOC route validation. No golden C edits or waveform exceptions.
All resource rows below are whole-KEM measurements, not summed leaf costs.

## Correct Baseline Timing Boundary

The earlier 3130/5479/8396 values describe ordinary cases, not the ten-case
maximum. Re-reading every hybrid_codec log gives 3142/5479/8408 maxima.
The compact candidate has exactly the same per-case clocks and outputs.
Keep both the no-regression comparison and the more aggressive original
3130/5479/8396 target visible; do not call a target met by hiding seed costs.

## Compact Codec Memory Mapping

The seven *_compact source alternatives preserve module interfaces and
read latency, and are selected only by modelsim_filelist_kem_compact.f.
They map tiny Q/E caches, paired basis state, metadata, anchor matrix,
RM prefix ROM, RM partial banks and the small remainder descriptor ROM
to distributed logic. The large NUM/QUOT descriptor fields, GF product
ROMs and the registered RM SDF ring remain BRAM.

| Same complete KEM, post synthesis | LUT | FF | BRAM36 / BRAM18 | Tiles |
|---|---:|---:|---:|---:|
| Hybrid baseline, default synthesis | 26820 | 15083 | 28 / 26 | 41 |
| Compact codec, default synthesis | 26982 | 15469 | 28 / 6 | 31 |
| Compact codec, AreaOptimized_high | 25835 | 15446 | 28 / 6 | 31 |

The compact mapping frees ten BRAM tiles for only +162 total LUT under
the matched default synthesis, and passes ten complete C KEM/FO mutation
cases with unchanged per-case clocks. AreaOptimized_high is a tool
configuration ablation, not a new architecture or a demonstrated speedup.

The compact default first 8 ns route fails setup: WNS -0.166 ns, TNS
-0.917 ns, 15 failing setup endpoints. Hold is +0.071 ns / THS 0. The
worst path goes from the QUOT descriptor BRAM to a negative-edge small
coefficient-bank read FF. No completed timing result is inferred from
the synthesis period. Post-route optimization is recorded separately.

## Multiplier Audit and Single-Read Screen

The existing window intentionally has two asynchronous reads, one for RMW
and one for retirement; its 2048 LUTRAM usage is not failed BRAM inference.
Mapped cell names assign much of the shifter/feedback cone to the window
write-data scope. Name buckets are not exclusive architectural cone costs.
Also, reopened DCPs expand LUT6_2 into logical LUT5/LUT6 children; their
primitive count must not be summed as physical LUT area. Native hierarchical
utilization reports remain the area authority.

A direct core-clock-to-address-mux single-port screen fails functional
comparison at random trial 22 and is rejected. No artificial simulation
delay is used to hide the race. The replacement uses a registered related
2x-clock phase calendar: a low half-cycle supplies the RMW address at core
write, the high half-cycle supplies retirement data captured before the
next core edge. It passes 20000 vendor RAM32X1S random RMW/retirement tests.
This is a candidate, not an accepted multiplier or timing result. Its
separate oneport filelist and scripts exercise actual whole-KEM operation.
All phase transfers must be present in native setup/hold analysis.

## Reproduction Configuration

Use the same flags as kem-hybrid-integration.md, with -RunTag compact_codec
and the run_modelsim_multikem_compact / synth_compact_kem scripts. Add
-AreaOptimized and change the run tag to compact_area for the synthesis
directive ablation. No RAMB primitive, LUTRAM or FF is excluded from totals.
The oneport scripts/filelist select the experimental multiplier and its
single-read helper; the previous KEM compile path is preserved.

Working-tree source SHA256 manifests and native reports are under
project_v1/reports/l8_window/kem_*_{compact_codec,compact_area,oneport}.
Pre-existing unrelated sequencer/driver edits are not reverted or silently
committed as part of these architecture experiments.
