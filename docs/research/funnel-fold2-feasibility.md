# Two Physical Funnels For Eight Logical Lanes

## Scope

This is an isolated largest-datapath feasibility experiment, not a KEM
replacement or a claimed complete multiplier area. It does not replicate
any polynomial RAM. Two fixed quartets serialize eight 256-bit operand
pairs across four related 4x-clock slots, then narrow the selected window
through 144/132/128-bit pipeline stages. Every core beat can accept eight
independent 7-bit shifts. Tags remain fixed to their quartet and time slot.

The interface deliberately returns inputs sampled on core edge k for
consumption at core edge k+3. It has no backpressure. Integrating this
into the multiplier will require matching address/valid delay, retirement
lead and drain checks, then C sparse products and full KEM/FO testing.
That integration has not happened. No complete-KEM cycle or area gain is
inferred from this leaf result, and novelty is not established.

## First Physical Screen

Clock plan at 8 ns core: 4x first edge +1.25 ns, return edge +6.75 ns.
The output cache for a core beat completes in the next period at +5.25 ns;
return sampling follows at +6.75 ns and precedes next cache overwrite by
0.5 ns. A core falling-edge output register provides data to the next
rising-edge consumer. All clocks are related and fully timed, no exceptions.

The official MMCM ModelSim test passes 10400 core beats, all 128 shifts,
continuous/random lane-valid masks and eight asynchronous restarts, with
49829 checked lane outputs including matching address tags. This is a
mathematical funnel reference, not C KEM or C polynomial multiplication.

Native synthesis is 1695 LUT / 6434 FF / BRAM0 / DSP0. Routed isolated
resources are 1671 LUT / 6442 FF / BRAM0 / DSP0. At 125 MHz core / 500 MHz
pipeline, setup is -0.337 ns and hold +0.092 ns, so the feasibility gate
fails. Source and output boundary timing is not board I/O signoff.

The worst paths are middle fine control -> cache D and coarse fine
control -> coarse D. The former has one LUT level but 1.759 ns of route
delay. This is control fanout/locality, not evidence that more arithmetic
is needed. A follow-up will add a result FF before demultiplexing and
replicate stage select bits per output slice. The return phase can move
two fast cycles later while still presenting data at core edge k+3.

Sources: hqc_funnel8_fold2.sv, hqc_funnel_clock.sv;
tb_funnel8_fold2.sv, hqc_funnel8_fold2_ooc.sv;
run_modelsim_funnel_fold2.ps1 and synth_funnel_fold2.tcl.
Reports: reports/funnel_fold2 and reports/modelsim/funnel_fold2.log.

## Matched Parallel Reference And Pipeline Follow-Up

The parallel reference captures the same input beat and returns it at the
same k+3 consumer edge, using eight independent funnels and delay registers.
An initial AreaOptimized_high run extracted its 1024-bit two-deep delay as
29 RAMB18. That 14.5-tile artifact is not the KEM's actual funnel and must
not be used to inflate the reference area. The corrected hqc_funnel8_parallel_ff
explicitly disables shift-register extraction for this synthetic delay.

| Isolated routed harness | LUT | FF | BRAM | Setup ns | Hold ns |
|---|---:|---:|---:|---:|---:|
| Eight parallel, matched FF delay | 4171 | 5333 | 0 | +1.918 | +0.090 |
| Two folded, result stage + replicated control | 1669 | 6738 | 0 | -0.184 | +0.093 |
| Same, 270-degree fast phase + postopt | 1669 | 6738 | 0 | -0.128 | +0.093 |
| Same, balanced 270/45-degree phases + postopt | 1669 | 6738 | 0 | -0.036 | +0.093 |

All rows use 8 ns core; the folded rows require a real related 2 ns internal
clock. All have DSP/latch zero. The folded rows still fail 500 MHz setup;
the 2502-LUT reduction cannot be called a timing-qualified AT improvement.
The extra 1405 FF and related-clock control must remain charged to the design.

Both the piped and balanced versions pass the 10400-beat/49829-output test,
now also compared cycle-for-cycle with the parallel reference. The result
register is before the four-slot output-cache demux. Moving the return clock
from +6.75 ns to +0.75 ns preserves the complete-frame sampling window and
k+3 interface. Balancing the fast phase at +1.5 ns and return at +1.0 ns also
passes the official MMCM reset/restart test; no path exceptions are added.
Phase experiments change actual MMCM parameters in the routed checkpoint,
verify the derived clock waveforms, and rerun physical optimization, DRC and
internal timing coverage. They are not fictitious clock exceptions.

Remaining failures involve coarse select fanout, input phase selection, and
cache write enables. A separate local-control variant subdivides coarse
selection into 18-bit groups, duplicates phase registers per 32-bit input
slice, and predecodes registered cache enables per 32-bit output slice.
It retains the same mathematical operation, clocks and interface latency.
Its functional test passes; native timing is pending. This remains isolated
and is not in any KEM filelist.
