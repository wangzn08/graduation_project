# Rejected recovery experiments

2026-11-17. All trials passed bounded functional tests at unchanged 1278
complete-codec clocks. None replaces the accepted 6044-LUT ranked codec.
Experimental RTL and build switches were removed after physical gates failed.

| Trial | Synth LUT | Routed LUT | WNS at 8 ns | Decision |
| --- | ---: | ---: | ---: | --- |
| Reverse/shift-normalized divisor | 6199 | 6184 | gate passed | Reject: area grew |
| Four narrow E banks, integer addressing | 5864 | see original report | -0.317 ns | Reject: timing |
| Four narrow E banks, explicit narrow addressing | 5987 | 5940 | -0.109 ns | Reject: timing |
| Narrow banks plus registered overflow certificate | see report | 6033 | -0.152 ns | Reject: timing |

The first trial shifted the 16-byte E register during numerator generation;
the extra register-input choices outweighed smaller coefficient reads. The
next trials used four 4x8 synchronous SDP banks, one read per bank, and
one-cycle-ahead quotient prefetch. The last moved the numerator-overflow
check to registered writeback data. The critical path then moved into the
shared front/recovery arithmetic steering instead of disappearing.

The functional audit covers 4900 C/Gao words, 100 complete encoding and
100 bounded decoding fixtures; status and all successful message bytes
passed. Degree-zero division, zero masking, stalls and reset were included
through the existing regressions. This does not override a failed clock
gate, and no invalid-input compatibility claim is introduced.

Retained generated evidence is under project_v1/reports:
codec_online_dedicated_ranked_normalized, ..._banked, ..._banked_v2 and
..._banked_v3. These are rejected snapshots, not current-source results.
The accepted ranked snapshot and reproduction command are documented in
rs-rank-budget-rtl.md. Subsequent work should prioritize the complete
same-resource Gao control rather than indefinitely tuning small savings.
