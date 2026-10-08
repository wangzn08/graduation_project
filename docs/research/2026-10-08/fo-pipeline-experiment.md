# FO segmented comparison experiment

## Implementation

This candidate adds the opt-in `HQC_FO_PIPELINE` define to the current v1
sequencer. Eight independent 16-bit XOR reductions register the mismatch
between re-encrypted and received ciphertext words. A pending-valid register
qualifies the sticky mismatch update. `EC_FO_FINALIZE` consumes the final
pending comparison directly, without adding a completion cycle.

All received ciphertext bytes, including the unused high bits of the last
u byte, remain checked. No FO formula, fallback key or C vector is changed.
The default production path retains the original direct comparison.

## Functional and synthesis results

Window + FastRange + FO passes 100 normal KEM cases (300 phases) and 100 FO
reject cases. Mutations cover u/v bodies, valid and unused u tail bits,
the u/v boundary, v final byte and both ends of salt. Maximum cycles remain
4777/8367/14608 across 100 seeds; paired first-10 maxima are 4763/8367/14604.

| Same-flow post-synthesis measurement | Baseline | Combined candidate |
| --- | ---: | ---: |
| Total LUT, including LUTRAM | 42,389 | 40,843 |
| FF | 19,906 | 17,234 |
| BRAM tile | 61 | 47 |
| DSP | 0 | 0 |

The combined candidate's post-synthesis WNS is -0.549 ns at a 6.667 ns
constraint. This is not a routed timing guarantee. There are no inferred
latches or synthesis critical warnings in this run. The C provenance audit
reports PASS.

After integration, a fresh default-configuration regression also passes
all 10 KEM cases and 10 FO reject cases, with the original paired maxima
4835/8714/15021. This checks the disabled experimental paths as well as
the enabled candidate.

Compared with the prior window + FastRange candidate (41,985 LUT), the
combined netlist drops 1,142 LUT. Cross-boundary synthesis changes mapping
in otherwise unchanged modules, so the entire difference must not be
attributed to the eight comparator registers alone.

## Remaining area

The comparison script now records baseline/candidate LUT, FF and BRAM deltas
for multiplier, codec, sponge, sampler, vector memory and sequencer.
The candidate multiplier remains 13,643 Total LUT, including 2,048 LUTRAM.
Codec remains 10,833 LUT (RS 7,518; RM 3,262). Sampler still uses 14 BRAM18
read replicas. The 20,000-LUT target is not met, and the structural research
plan is not complete.

## Reproduction and physical scope

Use the README's three-switch regression/synthesis commands, then
`route_l8_window.ps1 -Variant window_range_fo`. Reports and checkpoints are
in `project_v1/reports/l8_window/kem_window_range_fo`.

Physical implementation uses an OOC BUFGCTRL_X0Y0 reference clock root,
without board LOC, IOSTANDARD or I/O delays. A routing process that exits
successfully does not establish timing closure: `route_gate.txt` and the
timing summary must be checked. No bitstream is generated.

## Completed placement and routing

The combined candidate finishes routing with 40,512 Total LUT, 17,236 FF,
40 RAMB36 plus 14 RAMB18 (47 tiles) and zero DSP. All 52,472 routable nets
are fully routed, with zero routing errors.

At 6.667 ns, setup WNS is -0.806 ns, TNS is -936.407 ns and 3,293 setup
endpoints fail. Hold WHS is +0.071 ns with zero failing endpoints.
`route_gate.txt` explicitly reports FAIL. It improves the window-only
routed WNS of -0.873 ns slightly, but does not establish 150 MHz closure.
The synthesis and routed LUT counts are separate measurements; do not mix
the candidate's routed number with the baseline's synthesized number.

The worst path now starts at multiplier `age_q_reg[0]` and ends at vector
bank 3's BRAM address input. Data-path delay is 6.926 ns: 1.020 ns logic
and 5.906 ns routing (85.273%). It contains seven LUT levels and a
277-fanout control net. FO comparison is no longer the worst path.

DRC reports 44 warnings, including configuration voltage, report-limit,
BRAM asynchronous-control and loadless-net checks. The router emits a
timing-failure critical warning. These are open issues, not silently
waived signoff gates. Production defaults remain unchanged.

Next experiments should localize bank phase/control and pipeline address
generation consistently with payload validity. Separately test whether
the response and synthetic-tail branches can use one funnel-shift network
instead of selecting between separately shifted results. These changes
are not implemented or credited as gains in this report.
