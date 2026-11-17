# Codec 3000-LUT Iteration

Target: routed complete HQC-128 bounded codec <=3000 LUT, decode <=1300
test clocks, 8 ns Artix-7 OOC setup/hold closure, DSP=0. The accepted
starting point is commit 00e9e82: 4861 LUT and 1293 clocks. Production
KEM filesets and the official C reference are unchanged.

## Measured Bottleneck

The accepted routed hierarchy attributes 2202 LUT to RM, 2073 to RS,
527 to the encoder and 64 to the wrapper. Rebuilt hierarchy attribution
can move shared/flattened cells; total routed utilization is authoritative.
RM is the largest first target, not the coefficient-recovery controller.

## Trials

| Trial | Complete decode clocks | Routed LUT | Status |
| --- | ---: | ---: | --- |
| Accepted baseline | 1293 | 4861 | Frozen |
| Nine-bit modular load | 1248 | 4950 | Rejected: area growth, WNS -0.011 ns |
| Biased load and paired carry | 1248 | 4855 | Correct but insufficient area gain |
| Eight-point SDF pipeline | 1329 | 3773 | Rejected: cycle target failed |
| Two-level prefix plus SDF | 1300 | 3993 | Intermediate milestone, not <=3000 |

The paired-carry trial closes at WNS +0.117 / WHS +0.070 ns and passes
262144 operand pairs against official Xilinx UNISIM primitives. It does
not provide a meaningful LUT reduction; it is not the selected direction.

The prefix/SDF milestone closes at WNS +0.323 / WHS +0.031 ns, setup/hold
TNS=0. It has 2367 FF, 266 LUTRAM plus four SRL LUTs (included in the
3993 total), one RAMB18, zero RAMB36 and zero DSP. RM is 1236 routed LUT.
Complete-codec LUT falls 17.86%, RM LUT falls 43.87%, and decode grows
seven clocks (0.54%). It is useful progress, but the original <=3000 target
is still missing 993 LUT. No goal-completion claim is made.

## Streaming Architecture

The first SDF trial uses eight samples/clock, delay-feedback stages of
8/4/2/1 beats and a local eight-point transform. It sustains one 128-point
frame per sixteen clocks, with no 128-value dynamic peak selector. The
full codec needs overlapping RM frames rather than waiting for every
individual RM completion. An eight-credit FIFO covers both in-flight
frames and completed-but-not-retired RS symbols.

The selected functional candidate computes two DIF prefix levels directly
from four input quarters. It stores the three non-leading branches in
private narrow memories and emits eight values per clock. Two SDF stages
of 2/1 beats and the local transform finish each frame. Centering during
the prefix keeps the exact original correlation scale, avoiding a tenth
output bit. Coefficients, signs and first-index tie behavior are exact.

On the third input-word handshake the RM engine captures the complete
frame, removing an unnecessary wrapper bubble. A transparent empty-FIFO
path removes another bubble without dropping buffering or backpressure.
The wrapper resets only the private RM pipeline between KEM-codec frames;
no array-wide reset or golden-vector changes are used.

## Functional Evidence

- Modular and paired-carry RM each pass 100788 fixed/random/reset cases.
- Prefix/SDF RM passes 100788 cases against an independent integer FHT,
  plus 64 ordered overlapping frames with deliberate empty-frame gaps.
- Complete prefix/SDF codec passes 100 C encodes and 100 bounded decodes
  at 326 encode / 1300 decode clocks under the existing timing boundary.
- Five invalid decoded payloads differ from raw C, exactly as in the
  baseline bounded contract. This is not a production C-compatible decoder.
- RS arithmetic and recovery are unchanged; their existing 4900-case
  evidence is retained. A fresh full regression is required before final
  acceptance of the combined <=3000-LUT target.

Reproduce with run_modelsim_rm_stream8.ps1 and
run_modelsim_codec_stream8.ps1 -DirectRecovery. Physical exploration uses
synth_codec_stream8.tcl -tclargs direct. Its 6480/5372 legacy guards are
only exploratory guards, NOT the final 3000-LUT acceptance criterion.

The SDF transform is established hardware methodology, not a new decoding
algorithm. The experiment tests resource organization and frame overlap;
publication-level novelty and complete-KEM benefit are not established.

## Rejected Follow-Up Screens

The four-bank shared coefficient store packs {E,Q} per word and uses both
BRAM ports under phase ownership. The losing Q row becomes F storage;
there is no duplicated read memory. Four coefficients are scanned per
clock before recovery, reducing the RS tail from 546 to 534 clocks.
It passes all 4900 RS cases, every numerator/quotient/residual byte, degree
coverage ffff and the 100-frame complete codec at 1288 decode clocks.
However, complete routed utilization is 4272 LUT / 2386 FF / 5 RAMB18,
WNS +0.112 / WHS +0.059 ns. Additional arbitration and read selection
outweigh the memory savings. It is NOT adopted over the 3993-LUT milestone.
Its isolated files use *_store4 names; they are not on the accepted source
path or the production source path.

An independent eight-product ROM encoder passes 100 complete C encoding
frames and closes 8 ns leaf timing. It uses 597 routed LUT / 425 FF /
4 RAMB18, compared with 527 encoder LUT attributed in the accepted codec.
The leaf measurement is not substituted for a matched complete-codec
measurement; the result is simply screened out as insufficient to justify
integration. No encoder or complete-codec speedup is claimed from its
different standalone stimulus timing boundary. Its files use encode_rom.

## Half-Cycle GF ROM Screen

Four GF(256) products use four dual-port 4096x8 nibble-product ROMs.
Each falling edge reads the low/high nibble products; fixed x^4 reduction
and XOR feed the original rising-edge consumer. No clock exception or
multi-cycle path is introduced. Exhaustive 65536-product testing, all
4900 complete RS cases and all 100 complete codec frames pass; the full
codec remains 326 encode / 1300 decode clocks.

First routing is 3701 LUT / 2372 FF / 4 RAMB36 / 1 RAMB18, but fails
125 MHz: WNS -0.381 ns, TNS -16.493 ns, 116 failing setup endpoints.
Hold passes at +0.066 ns. The worst path is the recovery degree-dependent
E-bank rotation through GF operand selection to the falling-edge ROM
address. This is NOT an accepted milestone; the actual 4 ns half-cycle
must be fixed without a false path, period change or clock waiver.

## Area/Timing Co-Design Screens (2026-11-18)

All rows below are complete-codec routed results at the same 8 ns clock,
not leaf synthesis estimates. None is accepted because setup fails.

| Report variant | LUT | FF | RAMB36 / RAMB18 | WNS ns | TNS ns |
|---|---:|---:|---:|---:|---:|
| codec_romphase_v2 | 3673 | 2369 | 4 / 1 | -0.317 | -12.700 |
| codec_phasecompact_v1 | 3584 | 2179 | 5 / 4 | -0.573 | -47.022 |
| codec_onehot_v1 | 3468 | 2174 | 5 / 4 | -0.782 | -72.753 |
| codec_bramphase_v1 | 3526 | 2052 | 5 / 14 | -1.241 | -236.255 |
| codec_balanced_v1 | 3464 | 2088 | 5 / 14 | -0.992 | -94.313 |
| codec_prefetch_v1 | 3387 | 2083 | 5 / 15 | -0.555 | -26.252 |
| codec_registered_v1 | 3376 | 2120 | 5 / 15 | -0.449 | -13.161 |
| codec_scheduled_v1 | 3232 | 2114 | 6 / 18 | -0.581 | -21.921 |
| codec_scheduled_pair_v1 | 3217 | 2117 | 6 / 18 | -0.391 | -11.725 |
| codec_table_v1 | 2882 | 2116 | 6 / 22 | -0.263 | -2.622 |
| codec_final_v1 | 2921 | 2127 | 6 / 22 | -0.279 | -4.013 |

Public recovery address arithmetic is replaced by synchronous descriptor
ROMs. Phase lookahead prefetches Q/E coefficient banks; Q storage is reused
as F after numerator production. Eight private narrow coefficient banks
are not read-port copies of the same dense vector. Four-point exact RM
prefix ROMs replace integer adder/subtractor networks; the remaining
transform uses the existing exact SDF operations. Product ROMs incorporate
the high-nibble x^4 reduction in their contents.

The table variant is 40.71% below the 4861-LUT control, but uses 17 BRAM
tiles rather than 0.5. This is an FPGA LUT/BRAM exchange, not a demonstrated
ASIC-area reduction. Its decode remains 1300 clocks, versus 1293 for the
control; no latency improvement is claimed. Moving FIFO next-head fetch
before its register in final_v1 passes 4900 RS and 100 complete-codec
frames, but default routing still fails setup. Accordingly neither result
is labeled final acceptance.

Aligned default routing is 2940 LUT / 2132 FF / 6 RAMB36 / 22 RAMB18,
WNS -0.469 ns and TNS -7.045 ns. The same AggressiveExplore post-route
optimization used for the controls yields 2944 LUT, WNS -0.321 ns and
WHS +0.070 ns; the native audit finds DSP=0, latch=0 and no selected DRC
violations, but the acceptance script correctly fails the timing gate.
The worst path has moved from anchor bank rotation to recovery state
decode and GF operand ownership. This motivates a separate explicit
one-hot experiment, not a claim that alignment alone closes timing.

The explicit one-hot controller uses state-bit predicates and reverse-case
transitions, rather than relying on automatic FSM recoding. It passes the
same 4900/100/128 regressions at unchanged clocks. Default routed area is
2883 LUT / 2130 FF / 6 RAMB36 / 22 RAMB18; setup is -0.291 ns with ten
failing endpoints and TNS -1.065 ns. Post-route AggressiveExplore reaches
-0.271 ns and TNS -1.044 ns, WHS +0.078 ns, still NOT accepted. Remaining
paths include the synchronous public NUM/QUOT descriptor ROM outputs to
the falling-edge coefficient-bank addresses. These motivate selectively
registering only their twelve-bit row/mask fields in small distributed
ROMs; large descriptor payloads and coefficient storage stay in BRAM.

## Hybrid Descriptor Physical Result

codec_aligned_hybrid_v1 retains the explicit state-bit controller and
registers only twelve-bit NUM row/mask and QUOT F-row/mask fields in small
distributed ROMs. The large descriptor fields stay in BRAM, with no added
read port or pipeline clock. Default routing is 2905 LUT and WNS -0.129 ns,
TNS -0.264 ns (six endpoints), WHS +0.073 ns. It is not accepted by itself.

The same post-route AggressiveExplore step used for the baseline controls
closes setup at +0.001 ns / TNS 0 and hold at +0.073 ns / THS 0. Routed
resources are 2909 LUT (2863 logic +42 LUTRAM +4 SRL), 2154 FF, 6 RAMB36,
22 RAMB18 and zero DSP. The complete codec uses 326 encode / 1300 decode
clocks under unchanged stimulus/backpressure. Relative to the fixed 4861
LUT / 1293-clock control, LUT drops 40.16% while decode increases seven
clocks (0.54%); this is not a latency improvement. BRAM grows from 0.5 to
17 tiles, and the one-picosecond setup margin is fragile to reintegration.

run_codec_aligned_regression.ps1 -Hybrid binds the 22 synthesis inputs,
test scripts/benches, tracked C/Python model inputs and five logs to one
unmodified-source regression. It covers 65536 GF products for three ROM
variants and 256 inverses, 100799 RM cases and 64 overlapping frames,
4900 RS cases with every N/F/R byte, 128 variable-gap RS frames and 100
complete encode/decode cases. The bounded rejection and five raw-C invalid
payload differences remain explicit. Native DCP auditing and
verify_codec_aligned.ps1 -Hybrid -Postopt provide the final acceptance;
passing synthesis or simulation alone is insufficient.

The aligned follow-up moves anchor bank rotation before the existing read
registers. It retains four single-read distributed banks and the original
read latency. It passes 4900 RS frames (all N/F/R intermediates), 128
variable-gap/burst RS frames, and 100 complete-codec frames at 326 encode /
1300 decode clocks. Physical acceptance is checked independently using
verify_codec_aligned.ps1, not inferred from functional simulation.

No candidate changes the official C model, production KEM source list or
the explicit bounded-decoder invalid-output contract. The five raw-C
invalid payload differences remain an integration limitation. These are
hardware scheduling/storage experiments, not a newly proved RS algorithm.
