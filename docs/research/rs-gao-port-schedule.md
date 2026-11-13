# Bank-accurate Gao schedule exploration

This is an executable software datapath/scheduling model. It is not
RTL, an FPGA cycle measurement, a clock-frequency result, an area
estimate or evidence of unchanged KEM failure behavior.

## Scope and assumptions

- 4 or 8 shared byte-wide GF multipliers. A registered inversion takes
  one modeled cycle and the ratio multiply another. Vector GF feedback
  takes one cycle. Feasibility at a particular clock must be synthesized.
- Two physical polynomial sets, each striped into L simple-dual-port
  byte banks. Each bank allows one read and one write per cycle.
  Each set has 64 logical bytes: R at 0..46, D at 48..63, one padding byte.
  The two sets together hold 128 bytes, not multi-read mirrors.
- Synchronous read latency is 1, vector RMW writes commit at issue+2.
  Address-level pending writes and read-first collisions are checked.
  Inactive polynomial slots execute dummy work at the same deadline.
- A single 64-bit coefficient ROM port with one-cycle latency, cached
  halves for the 4-lane mode. The interpolation matrix has 276 padded
  words; eight initialization words for G make 284x64 bits. This is a
  proposed RAMB36-compatible layout, not a measured primitive count.
- A separate 46-byte received-symbol buffer, banked by symbol index,
  supplies verification. It can also retain symbols pending interpolation.
  A separate 16-byte quotient register file has one broadcast read
  or one scalar write per cycle, in disjoint phases. Small banked
  constant tables supply point/weight pairs at verification group load.
  These resources must all be charged to future RTL.
- RAM degree scans use actual modeled read ports. No free full-array
  maximum detector feeds the baseline scheduling algorithm.

The model checks physical bank use, ROM fetch readiness, initialization,
pending-write dependencies and write conflicts. A software-only shadow
inspector validates degree witnesses but never supplies controller state.
The model does not estimate bank-permutation routing or clock delay.

## Fixed slots

EEA uses 30 scalar-cancellation slots regardless of input. If outer
divisor degrees are d1>...>dh>=31, total quotient cancellation steps
are at most 46-dh+h <=30, since there are at most 15 such divisions.
The inactive remainder is frozen via masked work, not an early return.
The Bezout coefficient bound is 15 while the divisor degree is >=31;
discarded nonzero coefficients are fatal model errors.

Before exact quotient recovery, copy D to the other physical set.
Without that copy the quotient loop would require two reads from
one SDP bank. Invalid degree differences >=16 are masked invalid,
then still run all 16 quotient slots and full verification.
All valid quotient degrees are <=15, so 16 cancellation slots suffice.
Verification always covers all 46 coordinates with a degree-15 padded
Horner schedule and the Hamming-distance threshold, including failures.
The CPU program itself is not a constant-time implementation.

## Removing degree rescans

The scan control reads the entire remainder after every cancellation
to determine its new degree/leading coefficient. The second mode:

1. Pre-read the unchanged low prefix [0,shift) during scalar setup.
2. Merge that witness with nonzero updated remainder coefficients as
   their writes retire, keeping the highest index and its byte value.
3. Use the resulting witness directly for the next cancellation.

For EEA shift<=15 because numerator degree<=46 and divisor degree>=31.
For exact recovery shift<=15 follows from the quotient degree guard.
Eight banks pre-read the entire maximum prefix in two cycles, which
fits the inverse/ratio setup window. Four banks reserve four cycles.
R updates cover the whole shifted high portion; quotient updates
cover every possibly nonzero coefficient above the prefix. Inactive
slots preserve the cached degree. This handles the unchanged prefix,
which would be lost by tracking only newly written coefficients.
Every witness is checked against an independent full-memory inspector.
It is an architecture hypothesis, not a verified novelty claim.

## Results

4900 received words from the existing Gao/C-reference differential
suite are replayed through 24 calendars: two metadata methods, two
lane counts and six arrival gaps (8,13,16,18,19,20). All 117600
scheduled decodes agree in success status and successful messages.
The same inputs retain the existing C-reference comparison.
Five injected negative tests exercise uninitialized reads, duplicate
bank reads, RAW hazards, duplicate ROM requests and duplicate bank writes.

For arrival gaps >=13, no interpolation input queue accumulates:

| Mode | GF lanes | Clocks from last symbol arrival to valid result |
|---|---:|---:|
| Scan degree | 4 | 1559 |
| Scan degree | 8 | 921 |
| Retire degree witness | 4 | 1071 |
| Retire degree witness | 8 | 585 |

All tested inputs have the same modeled completion latency for a given
calendar, not just the same maximum. At gap=8, four lanes accumulate
18 waiting symbols and add 225 clocks after the last arrival; eight
lanes do not accumulate a queue. Four-lane interpolation services one
symbol in 13 issue/setup clocks, eight lanes in 7.

Phase breakdown for the retirement mode:

| Phase | 4 lanes | 8 lanes |
|---|---:|---:|
| Final interpolation drain and initial degree scan | 29 | 17 |
| 30 EEA slots | 660 | 360 |
| Divisor copy | 6 | 4 |
| 16 exact quotient slots | 160 | 96 |
| All-coordinate verification | 216 | 108 |
| Total after final input | 1071 | 585 |

The checks do not equate these counts with MHz or hardware runtimes.

## Matched baseline boundary

Added nonfunctional timing monitors to tb_codec_fast. Fresh vendor-XPM
regression of RM-unfold/32-lane/stream plus RS compact-pair/active-span:

- 200/200 encode/decode C cases pass, as before.
- Existing codec encode/decode maxima remain 378/2310 cycles.
- Observed RM symbol completion gap is 20 clocks in this testbench.
- Last RM symbol completion to first valid decoded output is 1384 clocks.

The scheduled retirement candidate needs 1071/585 clocks after that
semantic boundary under gap=20. The differences are 313/799 clocks
(22.6%/57.7% of the existing post-RM tail). One side is RTL simulation,
the other is a scheduling hypothesis; this is NOT a measured speedup.
Do not substitute the leaf 1371-cycle RS transaction directly into
this boundary or advertise the counts as a KEM result.

## Decision

Retain the 8-lane retirement model for a standalone RTL prototype.
The four-lane control remains useful to measure resource scaling.
The original scan-based four-lane design is unattractive.

Next gates: actual single-cycle GF timing; bank selection/degree
priority logic; independent RTL equivalence; fixed deadlines including
failure inputs; complete LUT/FF/RAM area; and explicit failure-payload
contract. The current C always-returned failure bytes are not reproduced
by this new success/invalid interface. No existing module is replaced.

## Reproduce

    ./project_v1/scripts/run_rs_gao_model.ps1 -Schedule
    ./project_v1/scripts/run_modelsim_codec_fast.ps1 -VendorRam -RsActiveSpan -RmUnfold -RmStreamPeak -RmPeakLanes 32 -RsPairDen -RsCompact

Results are saved in project_v1/reports/rs_gao_schedule.txt and the
codec_explore model-simulation log. Compilation uses -Werror.
