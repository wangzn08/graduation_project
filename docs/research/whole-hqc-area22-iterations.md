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

## AT Priority Confirmed By User

The user subsequently approved cycle increases when whole-KEM AT improves.
The earlier strict no-cycle-growth gate is therefore no longer the selection
criterion. Keep the <=22k LUT objective as an exploration target, not a reason
to select a slower configuration with worse AT. No global optimum is claimed.
Compare all three operations separately; do not invent workload weights.
The explicit BRAM-inclusive proxy is
max((LUT+848*BRAM36_tiles)/4,(FF+548*BRAM36_tiles)/8).
It is not measured silicon area. report_whole_kem_at.ps1 exports native
resource rows, maximum observed clocks, and AT only when a route gate passes.

## Completed Single-Read And Funnel Screens

| Complete KEM, AreaOptimized_high | LUT | FF | BRAM tiles | Max KG/EC/DC clocks |
|---|---:|---:|---:|---|
| Single-read retirement | 24440 | 16476 | 31 | 3142/5479/8408 |
| Raw registered retirement + post-register mask | 24133 | 16482 | 31 | 3142/5479/8408 |
| Four physical 2x-clock funnels | 24920 | 18786 | 31 | 3142/5479/8408 |

All three alternatives pass ten complete C KEM vectors and ten FO mutations.
Both retirement helpers pass 20000 vendor RAM32X1S RMW/retirement tests.
The four-funnel alternative additionally passes 16384 continuous independent
shift tests and 120 official C polynomial products, including reset/abort
and all fine offsets. It needs real same-word write/retire forwarding;
merely weakening the late-contribution assertion was not a solution.

The four-funnel alternative loses area versus the raw single-read candidate
and is not selected. Its extra phase pipelines and enable logic outweigh
the reduced number of combinational shifters. Preserve it as an explicit
negative experiment rather than claiming an architectural improvement.

The initial single-read 8 ns whole-KEM route fails: WNS -1.194 ns, WHS
+0.034 ns. This is not a 125 MHz implementation. A compact-codec post-route
optimization also still fails setup (-0.079 ns, WHS +0.071 ns).
Do not compute accepted AT from these synthesis constraints.

## Four Physical Banks, Eight Logical Lanes

The quad opt-in uses one canonical low-bit-interleaved image, not A||A.
Physical bank = word[1:0], row = slot_base + word[7:2]. Each of seven
slot bases is a multiple of 35. Four 256x128 SDP banks replace eight
128x128 banks; both dimensions map to two RAMB36 per physical bank.

Four related 4x-clock read phases service scalar, multiplier low lanes,
multiplier high lanes, and auxiliary traffic. Writes use the independent
SDP port. Multiplier and auxiliary ownership still cannot collide.
Explicit 1x phase-clock snapshot/return registers expose short transfers
to STA. There are no new false paths or multicycle timing exceptions.
The multiplier read-ahead is 3 instead of 2; existing late contribution,
ownership and retirement checks are retained.

Complete KEM synthesis: 25204 LUT, 17767 FF, 20 RAMB36 + 6 RAMB18 = 23
tiles, DSP 0, latch 0. All ten C KEM sets and ten FO mutations pass;
maximum clocks are 3151/5499/8437. A standalone vendor XPM/MMCM test
preloads all 4x256 rows, then passes 20000 continuous random read requests
with scalar and multiplier/aux traffic and exact cycle/data scoreboards.
It is not a concurrent read/write collision or post-route simulation test.

The BRAM-inclusive post-synth area proxy is 11177 versus 12605.25 for
single-read/raw: -11.33%. At a matched clock its cycle increase is below
0.4%; this is only a projected AT benefit until native routing passes.
The four-bank candidate must reach about 89% of the raw candidate's
routed core frequency to retain that projected benefit (stage-dependent).

## Four Compute Lanes, Four Physical Banks

The separate four filelist keeps the eight-channel top contract through
a small index-group adapter, but instantiates only four token/funnel/
retirement lanes. A native low-bit four-bank map stores each operand
once. It keeps the ordinary 2x SDP service clock, without a 4x clock.
Tail wrap hops and injection calendar use modulo four, including the
non-word-aligned 17669-bit wrap. Ten C KEM/FO mutation cases pass.
Ordinary clocks are 4410/8359/12556. This is an AT comparison point,
not an adopted improvement: lower LUT alone does not justify its latency.

The first four-lane screen conservatively kept the eight-lane retirement
calendar. A second screen reduces retirement lead from 16+READ_AHEAD to
8+READ_AHEAD, retaining all data/late-write checks. All ten KEM/FO cases
pass again: ordinary 4274/8055/12116 clocks, ten-case maximum
4286/8055/12128. The run tag is four_short; the older four logs are kept.
This saves 136/304/440 clocks against the initial four-lane screen.

Fresh four_short synthesis gives 20290 total LUT (including LUTRAM),
13619 FF, 20 RAMB36 + 6 RAMB18 = 23 tiles, DSP 0 and latch 0.
The multiplier hierarchy is 4772 LUT / 1841 FF / 2 RAMB36; the shared
vector memory hierarchy is 741 LUT / 2081 FF / 8 RAMB36.
Compared with raw eight-lane synthesis, total LUT is -15.92% and BRAM
tiles -25.81%, but the equal-clock worst-case latency is +36.41%,
+47.02%, +44.24%. Consequently equal-clock BRAM-inclusive AT is worse,
not better; only a sufficient routed-frequency advantage can reverse it.

The standalone four-lane multiplier passes 120 official C products with
all fine shifts, boundary patterns, partial groups, weights 1/66/75,
and reset/abort tests. Weight 66 takes 2588 clocks and weight 75 takes
2892 (READ_AHEAD=2). Maximum observed contribution/retirement displacement
is 9 and each bank uses at most 6 live window entries. The leaf watchdog
is raised from the old eight-lane 1800-clock cap to 4000; strict per-group
cycle assertions and every output comparison remain enabled. The first
1800-cap test failure is a harness timeout, not an accepted leaf run.

## Current Experiment Commands

Run from the worktree; use the same flags for simulation and synthesis:

```powershell
$flags = @('-Window','-RangePipeline','-FoPipeline','-SharedFunnel',
  '-RsConst','-VectorPipeline','-Bitmap','-ResidentProduct',
  '-DirectResidual','-PackResults','-SdpVectors','-StreamFoV',
  '-ResidualQueue','-HostWritePipe','-DenseSupport','-FoldDenseError',
  '-BitmapLookahead','-DecHOverlap')
# Choose one architecture, not a mixture of their source alternatives.
& project_v1/scripts/run_modelsim_multikem_four.ps1 @flags -VendorRam -Cases 10 -RunTag four_short
& project_v1/scripts/synth_four_kem.ps1 @flags -AreaOptimized -RunTag four_short
& project_v1/scripts/run_modelsim_sparse_mul_four.ps1 -Window -SharedFunnel -ReadAhead -FastStage -RandomCases 100
& project_v1/scripts/run_modelsim_vec128_quad.ps1
& project_v1/scripts/report_whole_kem_at.ps1
```

The four-bank/eight-lane version uses the corresponding *_quad scripts
and RunTag quad. post_synth.dcp, rtl_sha256.txt and native hierarchy/RAM
reports stay under each exact variant directory. Run clocks and route
identities must be kept distinct from post-synthesis estimates.

## Routed AT Rejection And Address Pipeline Follow-Up

The compact-codec routed netlist first passes the bounded discrete clock
sweep at 8.5 ns: 26051 LUT, 15508 FF, 31 BRAM tiles, internal timing
covered, no DSP/latch or critical/error DRC. This is not a proof of Fmax.
The raw single-read netlist needs 10.5 ns (24402 routed LUT / 16524 FF),
and four_short also needs 10.5 ns (20341 LUT / 13622 FF / 23 tiles).
Their worst-case decapsulation times are 88.284 and 127.344 us, versus
71.468 us for compact. Their BRAM-inclusive AT proxies are 1118778.99
and 1268505.42 versus 935140.913: both lose and are not selected.

The original quad route finishes with WNS -1.532 ns, WHS +0.043 ns at
8 ns. No tested period up to 12.5 ns passes both setup and hold on that
routed netlist. One critical 4x path is phase_q -> combinational read-row
mux -> RAMB address, with about 2 ns of routing alone. The whole-KEM
area/cycle screen is therefore not a 125 MHz or improved-AT result.

quaddual restores the original dual-read retirement windows while keeping
four physical vector banks and eight lanes. It passes ten full KEM/FO
cases at unchanged quad clocks; synthesis is 25710 LUT / 16684 FF / 23
tiles. Its route was deliberately cancelled before a result when the
unregistered BRAM address issue was identified; do not report timing.

quadreg adds a bank-local read-address register one fast phase ahead,
and pipelines write address/data/mask together. Requests move from the
+5/8 to the +3/8 core-period snapshot so the address stage has a real
2 ns related-clock budget instead of a masked timing exception. Core
read latency and all quad clocks remain unchanged. The standalone
20000-request vendor-memory test and two complete ten-case KEM/FO runs
pass, including a current-active-RTL/native-synthesis SHA256 check and
an input bundle under project_v1/reports/identities/quadreg. Fresh
synthesis is 25708 LUT / 16855 FF / 23 tiles / DSP 0. There is no routed
frequency or AT result at the time of that screen; the user then requested
the three/six-lane investigation in nonpow-three-six-kem.md.

### Quadreg Routed Audit And Core-Local Readiness

The later complete route gives 24840 LUT / 17099 FF / 23 BRAM tiles,
DSP0, setup -0.945 ns and hold +0.054 ns at 8 ns. AggressiveExplore gives
24860 LUT with setup -0.824 ns and hold +0.014 ns. Neither the original
nor postoptimized routed netlist has a simultaneous setup/hold PASS in
the 8..12.5 ns bounded legal-MMCM sweep. No AT is assigned.

At 12.5 ns, both netlists still have -0.007 ns setup on the clock module's
quad_reset_q[1] -> ready path. The last 4x clock edge precedes the core
edge by only 1/8 of the core period. The postoptimized version also has
-0.010 ns hold on cache -> phased return paths; the original has positive
hold throughout the sweep. These are real constraints, not paths waived
with false-path or multicycle exceptions.

The opt-in quadready experiment replaces only clock initialization ready
generation with two settling cycles in the core domain after core reset
releases. Fast and quad reset pipes, MMCM ratios/phases, memory pipeline,
and eight compute lanes are unchanged. Readiness no longer directly reads
fast-domain status. A simulation assertion checks every ready core edge
has both faster reset pipes deasserted. The official MMCM primitive test
passes 32 asynchronous restart phases. Initial ready is deliberately later;
no change to start/busy/done or active-operation clocks is intended.

Sources: src/rtl/mem/hqc_sdp_clock_quad_ready.sv; independent wrappers
run_modelsim_multikem_quadready.ps1 and synth_quadready_kem.ps1/.tcl use
the original modelsim_filelist_kem_quadreg.f plus that clock alternative.
The readiness unit test is tb_quad_ready.sv / run_modelsim_quad_ready.ps1.
Ten complete C KEM/FO cases pass at worst-case 3151/5499/8437 active clocks,
unchanged from quadreg. Native synthesis is 25709 LUT / 16855 FF / 23
BRAM tiles / DSP0, zero latch, zero critical synthesis warnings/errors.
This is one LUT above quadreg; it is a targeted clock-readiness repair,
not a claimed area win. The new ready net is generated only by core-clock
registers, with no fast reset-status combinational input. Source/native/
simulator identity is frozen in identities/quadready. Route and AT remain
unproven. One attempted regression started before its matching native
input manifest existed and was stopped by the identity guard, before RTL
simulation; it was rerun after the native manifest was present.

Quadready's later 8 ns route is 24899 LUT / 17155 FF / 23 tiles, WNS
-1.211 ns, WHS +0.062 ns. With no new exceptions or reroute, the discrete
period sweep first passes at 12 ns, WNS +0.009 ns and WHS +0.041 ns.
Internal coverage and full error/critical DRC, DSP and latch gates pass.
KG/EC/DC are 37.812/65.988/101.244 us and DC BRAM-inclusive AT is
1123884.333 proxy*us, 23.82% worse than the eight-bank compact winner.
The readiness repair is correct but does not make this architecture an
AT winner; retain it only as an opt-in verified experiment.

The worst 8 ns path now runs from enc_msg_beat_q through 15 logic levels
to wdata_core_q's synchronous reset input (8.793 ns data delay, including
6.997 ns routing). A separate sampler BRAM-to-valid path has 9.100 ns
data delay. These new bottlenecks must not be described as fixed merely
because the readiness return was removed.
