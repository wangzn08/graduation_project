# Task 2 Evidence Report: 150 MHz Paper-Beating Gates

## Status

`DONE_WITH_CONCERNS`

Task 2 adds automated Phase A/Phase B paper-beating gates and makes the
standard Vivado wrapper select a requested synthesis leaf. The checker itself
is verified to reject the current architecture on performance, while accurately
reporting its synthesized resource and timing values.

## Scope and Preserved Properties

- Worktree: `E:\code\hqc_vivado\.worktrees\hqc128-paper-beating`
- Branch: `codex/hqc128-paper-beating-impl`
- `MAX_DSP=0` remains configured in `setup_project.tcl`.
- Out-of-context synthesis (`-mode out_of_context`) remains configured.
- Incremental checkpoints remain disabled in both Tcl scripts.
- No Task 1, Task 6, or Task 7 source/test files were changed.
- `tmp/` remains unrelated and unstaged.

## TDD Evidence

### Initial RED: Missing Gate

The fixture runner was created before the checker. Its first execution was:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

It failed as required because the implementation did not exist:

```text
Missing gate implementation: ...\project_v1\scripts\check_paper_beating_gate.ps1
```

### Parser Regression RED

After the initial checker implementation, live synthesis exposed a real
Vivado clock-summary row that is whitespace-delimited:

```text
clk    {0.000 3.333}        6.667           149.992
```

The fixture suite was extended with that exact row before the parser changed.
It failed with:

```text
REPORT_PARSE=FAIL Unable to parse clock period
```

The checker now accepts both pipe-delimited and whitespace-delimited Vivado
clock rows, retaining the existing explicit `ACHIEVED_CLOCK_HZ` and
`CLOCK_PERIOD_NS` fixture formats.

### Fixture GREEN

Command:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

Result: exit 0, ending with:

```text
PAPER BEATING GATE FIXTURES: PASS
```

Coverage includes:

- pass values: 19,999 LUTs, 28.0 BRAM tiles, zero DSP, 5,849/12,299/19,199
  cycles, WNS/TNS 0.000;
- strict cycle and latency equality rejection at 5,850/12,300/19,200;
- one-DSP rejection;
- WNS -0.001 in both Phase A and Phase B, plus nonzero TNS rejection;
- 20,000 LUT and 28.5 BRAM reporting-only PASS in Phase A and rejection in
  Phase B;
- both post-route and SynthOnly post-synthesis report inputs;
- pipe-delimited and whitespace-delimited Vivado clock summaries;
- `project_v2` and outside-`src/rtl` production-filelist rejection, while
  allowing the explicit project-local KEM area testbench.

## 150 MHz and Resource Flow

`hqc_kem_top.xdc` now applies the required 6.667 ns clock and retains
`HD.CLK_SRC BUFGCTRL_X0Y0`. `run_vivado.tcl` emits primitive and tile-equivalent
BRAM totals:

```text
RAMB36_COUNT=20
RAMB18_COUNT=0
BRAM_TILES=20.0
DSP48_COUNT=0
```

Legacy Tcl BRAM primitive range checks were removed; the new PowerShell gate
reports BRAM in Phase A and enforces `<= 28.0` tiles in Phase B.

## Leaf-Top Proof

Command:

```powershell
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_mem128
```

Result: exit 0 after 72 seconds. The Vivado synthesis command selected
`hqc_kem_mem128`, and the wrapper printed:

```text
HQC_SYNTH_ONLY=1: stopping after post-synthesis reports
```

The legacy `hqc_kem_top` was not launched. `run_vivado.ps1` supplies
`HQC_SYNTH_ONLY` and `HQC_TOP`; `setup_project.tcl` clears `P=2` for leaf tops
and preserves it for `hqc_kem_top` and `hqc_kem_fast_core`.

## Current-Report Gate

Command:

```powershell
& .\project_v1\scripts\check_paper_beating_gate.ps1
```

The command correctly exits nonzero because of the current performance
limits, not a parse failure. Its generated
`project_v1/reports/paper_beating_gate.txt` reports:

```text
KEYGEN_CYCLES=472165
ENCAPS_CYCLES=949650
DECAPS_CYCLES=1807422
ACHIEVED_CLOCK_HZ=149992500.375
SLICE_LUTS=9966
BRAM_TILES=13.5
DSP48_COUNT=0
WNS_NS=-8.900
TNS_NS=-2138.576
KEYGEN_CYCLES=FAIL cycles=472165, required <5850
ENCAPS_CYCLES=FAIL cycles=949650, required <12300
DECAPS_CYCLES=FAIL cycles=1807422, required <19200
STATUS=FAIL
```

The three corresponding strict latency gates also fail. Provenance and DSP
gates pass; the integrated 150 MHz timing gates correctly fail with the WNS
and TNS values shown above. The 6.667 ns source clock converts to 149.9925 MHz
for the reported latency calculations.

## Self-Review

- Confirmed every gate writes an explicit `PASS` or `FAIL` result and the
  report always carries measured LUT/BRAM/DSP/timing values.
- Confirmed Phase A omits LUT/BRAM rejection while Phase B applies strict LUT
  `< 20000` and BRAM tile `<= 28` limits.
- Confirmed source provenance is checked before report parsing.
- Confirmed `project_v1/project_v1.xpr` was reverted after leaf synthesis;
  generated reports remain ignored and are not committed.
- Confirmed the only intended tracked files are the six binding Task 2 files.

## Concern

The current functional architecture remains far above all three performance
limits. This is intentional Task 2 evidence: the checker accurately exposes
the deferred optimization work instead of masking it.
