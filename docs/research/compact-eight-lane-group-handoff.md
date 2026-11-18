# Compact Eight-Lane Group Handoff

This opt-in candidate retains the eight logical lanes, eight physical
operand banks, 128-bit words, 16-entry retirement windows, two-cycle operand
read-ahead and resident-product RAM. It neither changes the default mode
nor duplicates a bank or widens a data mux.

## Issue Bound

A circulating token reserves its diagonal even during tail-wrap bubbles.
At global cycle t it occupies bank (diagonal+t) mod 8. Two tokens on the
same diagonal collide if their lifetimes overlap. The old group can occupy
its last diagonal through local cycle 152 inclusive. A candidate launch
at cycle 144 has 103864 overlapping adjacent base/diagonal pairs in the
abstract model (not a frequency or probability estimate). Each fixed
launch from 144 through 152 has at least one counterexample; 153 has none.
The model is scoped to the current fixed injection rule, not every
possible reordering or ring architecture.

| Event, relative to previous issue | Cycle |
| --- | ---: |
| Last old token in bank ring, at worst | 152 |
| New issue starts | 153 |
| Last old accumulator contribution, at worst | 155 |
| Last old window retirement | 156 |
| First new accumulator contribution, at earliest | 157 |
| First new window retirement | 171 |

The first four new issue cycles retire the old tail addresses 135..138.
Old and new contributions never write the windows on the same cycle.
The result stage carries the old-tail bit so these final writes are not
reported as output from the final group. BRAM writes from the old result
group and reads for the new group remain separated.

## AT Decision

The fixed period is 153 cycles instead of 160 at each group boundary.
The final group still drains normally. Weight 66/75 costs 1388/1541
cycles instead of 1444/1604. All ten complete C KEM cases and ten FO
rejection mutations pass. Each case independently saves 56/126/182
cycles in keygen/encaps/decaps versus the matching archived case.
The new ten-case maxima are 3086/5353/8226 cycles. The test manifests and
logs are under the ModelSim report directory tagged `run_l8earlygrp`.

For the selected 8.25 ns reference, the BRAM-inclusive area proxy is
LUT dominated with a numerator of 52341 (26053 LUT + 848*31 tiles).
Going from 8408 to 8226 cycles is a 2.16% cycle reduction. At the same
clock, a 7% AT improvement still requires about 4.94% lower area proxy,
or 2587 LUT-equivalent units: more than the window's entire 2048 LUTRAM.
Thus the overlap is a latency building block, not a full AT solution.
Next compare a broader area reduction, such as fewer codec ROM tiles
plus a smaller retirement window, without compromising the current
clock. No routed AT is claimed without an implementation.

## Reproduction

- Run `node project_v1/sim/check_l8_group_handoff.mjs` for the issue and
  retirement bound model.
- Add `-EarlyGroup` to the vendor SDP two-cycle multiplier regression.
  The unchanged official C checker passed all 120 products and the
  RTL checked the exact shortened service time.
- Add `-EarlyGroup -RunTag l8earlygrp` to the compact KEM simulation or
  synthesis driver with the usual eight-lane vendor SDP feature set.
