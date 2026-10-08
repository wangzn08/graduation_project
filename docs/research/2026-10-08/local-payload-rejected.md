# Rejected local payload experiment

The eight-bank window multiplier was tested with a separate unreset 128-bit
fixed-neighbor data ring. The first response (stream_count=0) initializes each
valid stream before its low word is consumed. Narrow metadata remained in the
original token registers. This removed explicit reset/CE from the proposed
wide data registers but did NOT reduce mapped area.

Same source manifest, paired whole-design OOC synthesis:

| Metric | Shared-funnel control | Local data ring |
|---|---:|---:|
| Total LUT | 36,845 | 37,929 |
| Multiplier Total LUT | 10,471 | 11,802 |
| FF | 17,135 | 17,160 |
| RAMB36 / RAMB18 | 40 / 14 | 40 / 14 |
| DSP / latch | 0 / 0 | 0 / 0 |

1020 multiplier cases passed the independent RTL reference and official C.
Mid-job reset was exercised after 1,12,90 cycles; restarted operations passed.
100 complete KEM/FO-reject seeds passed with unchanged operation cycle maxima.
The failure is the area gate: +1084 whole LUT, +1331 multiplier LUT. No route
run was justified and no frequency benefit is claimed. The mapping increase
cannot be diagnosed as one specific cause from utilization alone.

The candidate RTL and LocalPayload script switch were removed before the next
structural experiment. Only the broader reset regression and this failure
record are retained. The accepted shared-funnel implementation is unchanged.
Synthesis and simulation provenance remain under:

- project_v1/reports/l8_window/kem_window_range_fo_shared_local/
- project_v1/reports/l8_window/kem_window_range_fo_shared_fresh_local_control/
- project_v1/reports/modelsim/l8_window_range/fo_pipeline/shared_funnel/local_payload/profile/

The reset regression observed up to 16 live window entries in aborted jobs.
The prior 15-entry observation is not a proof that a 16-entry physical ring
would be safe; retain the existing 32-entry window until an address-age proof
and collision regression support a smaller structure.
