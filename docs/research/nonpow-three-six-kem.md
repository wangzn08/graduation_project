# Three- And Six-Lane Complete HQC Screens

## Scope

Requested after the four/eight-lane area-time screens. Both configurations
retain HQC-128, N=17669, 128-bit words, P=2, the current C reference,
the KEM ports, all three operations and the FO comparison/fallback path.
No project_v2 algorithm or constants are imported. These are opt-in filelists,
not a replacement of the default build before area-time evaluation.

## Actual Hardware Organization

Each implementation has exactly three or six physical token/funnel/window
lanes and the same number of physical dense-vector BRAM banks. The external
eight-channel internal contract has unused outputs tied to zero; it does
not instantiate eight compute lanes with a few disabled.

Canonical word k is stored once: bank=k mod L, row=floor(k/L), L=3 or 6.
The seven named vector slots use a stride of ceil(139/L): 47 or 24 rows.
The three-bank image uses 512x128 physical banks; six banks use 256x128.
All banks are synchronous simple-dual-port, use the existing 2x clock
service, and retain read-first semantics. No 4x clock or A||A copy is used.

Index RAM still returns eight 15-bit indices per aligned request. A narrow
gather adapter makes one or two reads for each L-index group. Prefetch hides
the second read behind the current group. Only metadata is gathered; the
128-bit polynomial payload follows a fixed neighboring-bank connection.
The initial group incurs one additional adapter cycle.

Non-power-of-two word/bank maps are small fixed lookup functions. Injection
phase is explicitly three bits. Dynamic signed int modulo in lane selection
was replaced by a constant per-bank phase table; the initial synthesis
screens were cancelled before reporting area and are not benchmark results.

The 139-word tail ends in bank zero for both L values. Tail gap length is
(L-(139 mod L)) mod L: two or five hops. Retirement windows have dual
asynchronous reads, matching the eight-lane compact baseline rather than
the slower single-read/2x-phase retirement experiment.

## Functional Checks

Both configurations pass ten complete C KEM vectors and all ten FO-reject
mutations. Each also passes 120 official C polynomial products covering
weights 1/66/75, partial groups, all fine shifts, wrap boundaries, dense
patterns, randomized supports, reset/abort, and strict group-cycle checks.
These checks are rerun after narrowing the phase arithmetic.

| Configuration | Ordinary KG/EC/DC | Ten-case maximum KG/EC/DC |
|---|---|---|
| 3 compute lanes, 3 banks | 5079/9981/14847 | 5091/9981/14859 |
| 6 compute lanes, 6 banks | 3451/6441/9679 | 3463/6441/9691 |
| 8-lane compact baseline | 3130/5479/8396 | 3142/5479/8408 |

Standalone READ_AHEAD=2 multiplier clocks are 3393/3855 for weight 66/75
at L=3, and 1765/2085 at L=6. Maximum observed contribution displacement
is 9/15. Conservative retirement leads are 12/18 clocks respectively.
An initial L=3 lead of 8 failed the enabled late-contribution assertion;
it is rejected, not hidden by disabling checks or changing golden vectors.

## Fresh Synthesis

| Complete KEM, AreaOptimized_high | LUT incl. memory | FF | BRAM36 tiles | DSP |
|---|---:|---:|---:|---:|
| Three lanes | 19740 | 12613 | 21 | 0 |
| Six lanes | 22845 | 14450 | 27 | 0 |
| Eight-lane compact control | 25835 | 15446 | 31 | 0 |

No latches, unresolved instances or critical synthesis warnings are present.
The named vector banks occupy 6/12 RAMB36 at L=3/6, with no LUTRAM mirror.
The multiplier hierarchy is 4162 LUT / 1106 FF / 2 RAMB36 at L=3 and
8403 LUT / 2019 FF / 2 RAMB36 at L=6. Its small 16x128 retirement banks
still deliberately use dual-read LUTRAM: 768/1536 LUT, included in totals.
"Single-copy BRAM operands" does not mean all small memories have one read.

The complete-cycle deltas exactly equal multiplier-service deltas:

```text
KG = one weight-66 product + 1698 other clocks (ten-case worst seed)
EC = two weight-75 products + 2271 other clocks
DC = one weight-66 + two weight-75 products + 3756 other clocks
```

For example, six versus eight adds 1765-1444=321 KG clocks,
2*(2085-1604)=962 EC clocks, and 321+962=1283 DC clocks.
Three versus eight adds 1949/4502/6451. Thus the extra cycles are fully
accounted for; there is no unexplained KEM-controller stall in these runs.

At a matched clock, three versus six saves only 13.59% of whole-KEM LUT
while increasing worst-case DC clocks by 53.32%. It needs roughly 32.5%
higher frequency just to tie LUT*latency, or 25.9% higher frequency for the
explicit BRAM-inclusive proxy. Synthesis alone cannot establish either.

## Measurement Rules

Use native total Slice LUT (including LUTRAM), FF, BRAM36-equivalent tiles,
DSP and hierarchical resources. There is no frequency or AT claim from
synthesis alone. report_whole_kem_at.ps1 requires at least ten complete
normal/FO cases and a routed setup/hold/DSP pass to populate AT columns.
It reports both total LUT*us and the explicit BRAM-inclusive area proxy.

The compact baseline's routed netlist passes the discrete period sweep
at 8.5 ns: 26051 LUT, 15508 FF, 31 tiles, and 26.707/46.5715/71.468 us
using the ten-case maxima. The four-lane *single-read* screen is not a
clean lane-count ablation: its phase-retirement critical paths require
10.5 ns and its decapsulation AT is worse. Keep that distinction visible.
All timing results are OOC internal timing, without board I/O delays or pins.

Both current-active RTL manifests match their independent ModelSim and
native synthesis SHA256 manifests. archive_nonpow_kem.ps1 freezes active
sources (including the dirty sequencer), C model, vectors, logs and DCP
under project_v1/reports/identities/{three,six}. The script checks the
three-lane define in both compiler and synthesis configuration.

## Routed Comparison And Decision

All three rows below receive post-route AggressiveExplore, then a discrete
clock sweep on the routed netlist. These are the selected tested PASS points,
not a mathematical Fmax or a board measurement. No new path exceptions.

| Configuration | Routed LUT | FF | BRAM tiles | Period ns | KG/EC/DC us |
|---|---:|---:|---:|---:|---|
| Eight-lane compact control | 26053 | 15508 | 31 | 8.25 | 25.9215/45.20175/69.366 |
| Three lanes | 19398 | 12626 | 21 | 9.00 | 45.819/89.829/133.731 |
| Six lanes | 22426 | 14492 | 27 | 8.75 | 30.30125/56.35875/84.79625 |

BRAM-inclusive KG/EC/DC AT versus eight lanes is +25.65%/+41.26%/+37.04%
for three and +1.22%/+7.96%/+5.85% for six (positive is worse). Therefore
neither replaces the eight-lane default under the user's AT priority.
Three does meet the sub-20k LUT area point, but does not win area-time.

Initial 8 ns routes fail setup (-0.641 ns at three, -0.662 ns at six).
The three-lane critical path crosses the RS GF-ROM/coefficients half-cycle
boundary. The initial six-lane critical path goes from codec launched_q
through packing control to packed_output.write_data_q. Shrinking the
multiplier does not remove either shared timing bottleneck.

The selected timing reports have setup/hold PASS, zero unconstrained
internal endpoints, zero DSP/latch and no error/critical DRC. Missing
board pin and I/O delay constraints remain explicitly outside the scope.
The archive includes the selected routed DCP and native timing/clock/DRC
reports as well as the source/C/vector identity bundle.

## Retirement Memory Follow-Ups

Both follow-ups are opt-in six-lane filelists, not changes to the default.
They pass ten complete C KEM cases, ten FO reject mutations and 120 C sparse
products, with the same 3463/6441/9691 worst-case KEM clocks as six lanes.

| Six-lane synthesis | Total LUT | FF | BRAM tiles | DSP | Decision |
|---|---:|---:|---:|---:|---|
| Original dual-read window | 22845 | 14450 | 27 | 0 | Routed reference |
| Early-address single-read | 22907 | 15257 | 27 | 0 | Reject: whole LUT increases |
| Explicit RAM32M dual-read packing | 22604 | 14463 | 27 | 0 | Reject: routed AT regresses |

The early-address version reduces multiplier LUT from 8403 to 7570 but
does not reduce complete-KEM area. It also enables the existing host tail
pipeline and bounds the index-gather selection; it is not a pure RAM-only
ablation. Initial integration failed due to coincident MMCM/core edges;
the corrected version registers the next retirement address at the core
falling edge. The corrected 20000-operation primitive test and full KEM
pass do not erase that rejected integration attempt or area result.

The packed version preserves the original asynchronous two-read interface
and adds no clock domain or cycle. RAM32M pairs two-bit slices, duplicating
four data bits per primitive between write-address and retirement reads.
In an isolated identical-interface 16x128 window, native total LUT falls
from 512 to 320, including LUT-memory from 256 to 128. Its 20000-operation
primitive test passes. Whole-KEM synthesis saves only 241 LUT (1.05%);
isolated savings must not be extrapolated into a claimed whole-KEM gain.
The complete route plus AggressiveExplore has 22731 LUT / 14489 FF / 27
tiles. The smallest tested setup/hold passing period is 9.25 ns (WNS
0.021 ns, WHS 0.055 ns), giving KG/EC/DC 32.03275/59.57925/89.64175 us.
Its BRAM-inclusive DC AT is 1022521.0318125 proxy*us, 12.65% worse than
eight lanes and 6.43% worse than the original six-lane point. Total-LUT
DC AT is also worse, at 2037646.61925 LUT*us. No default change is made.

The selected packed-window netlist passes internal timing coverage, full
error/critical DRC and DSP/latch gates. Its leading critical path is the
RS GF-ROM falling-edge output to the recovered-message register at the
next rising edge, a half-cycle path. Neither the LUT savings of a leaf
nor fewer multiplier lanes remove this shared codec timing constraint.
The exact RTL/C/vectors/native reports and selected routed DCP are frozen
under reports/identities/sixpacked. These are OOC results, not board I/O
signoff, measured frequency or a proof of a global AT optimum.

## Commands

```powershell
$flags=@('-Window','-RangePipeline','-FoPipeline','-SharedFunnel',
 '-RsConst','-VectorPipeline','-Bitmap','-ResidentProduct',
 '-DirectResidual','-PackResults','-SdpVectors','-StreamFoV',
 '-ResidualQueue','-HostWritePipe','-DenseSupport','-FoldDenseError',
 '-BitmapLookahead','-DecHOverlap')
& project_v1/scripts/run_modelsim_multikem_three.ps1 @flags -VendorRam -Cases 10 -RunTag three
& project_v1/scripts/run_modelsim_multikem_six.ps1 @flags -VendorRam -Cases 10 -RunTag six
& project_v1/scripts/run_modelsim_sparse_mul_nonpow.ps1 -Lanes 3 -Window -SharedFunnel -ReadAhead -FastStage -RandomCases 100
& project_v1/scripts/run_modelsim_sparse_mul_nonpow.ps1 -Lanes 6 -Window -SharedFunnel -ReadAhead -FastStage -RandomCases 100
& project_v1/scripts/synth_three_kem.ps1 @flags -AreaOptimized -RunTag three
& project_v1/scripts/synth_six_kem.ps1 @flags -AreaOptimized -RunTag six
& project_v1/scripts/report_whole_kem_at.ps1
```

Source alternatives: hqc_sparse_mul_b128_nonpow (engine plus index gather),
hqc_kem_mem128_nonpow (canonical slot mapper), hqc_vec128_sdp_bridge_nonpow
(core/2x request and return bridge), hqc_vec128_sdp_phase_nonpow (actual SDP
banks). HQC_MUL_LANES3 selects L=3; the six script omits it and selects L=6.
