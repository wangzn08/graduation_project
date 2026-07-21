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

## Review Follow-Up: Identity, Provenance, and Exit Semantics

### Follow-Up RED Evidence

The reviewer findings were encoded as new fixtures before the follow-up
implementation. The first expanded run was:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

It failed with the required behavioral evidence, including:

```text
Failing fixture accepted: stale route plus fresh leaf synth
Failing fixture accepted: setup add_files outside RTL
Failing fixture accepted: setup collect_sv outside RTL
Failing fixture accepted: filelist include outside RTL
Failing fixture accepted: filelist verilog outside RTL
one DSP in Phase A threw instead of returning LASTEXITCODE=1
nonzero TNS in Phase B threw instead of returning LASTEXITCODE=1
Failing fixture accepted: failed simulation metrics before raw cycles
old DSP prefix before anchored metric threw instead of returning success
Failing fixture accepted: duplicate DSP metrics
```

The native Vivado timing-summary fixture was then added before its parser
change and failed with `REPORT_PARSE=FAIL Unable to parse WNS`. The exact
ModelSim transcript prefix was also added before its parser change and failed
as `Passing fixture was rejected: ModelSim transcript-prefixed signatures`.

### Follow-Up Implementation

- `run_vivado.tcl` deletes stale `post_synth_*`, `post_route_*`, resource,
  timing, identity, and gate outputs at the beginning of every run.
- Each selected utilization/timing report and `resource_gate.txt` is stamped
  with `HQC_REPORT_ID`, `HQC_TOP`, and `HQC_STAGE`. A separate
  `paper_beating_report_identity.txt` records `REPORT_ID`, selected top, and
  completed stage.
- The checker requires a `hqc_kem_top` identity, selects route reports only
  when `COMPLETED_STAGE=route`, otherwise uses the coherent synth set, and
  rejects stale route files after a synth-only identity.
- Gate failures now write their report and return `$LASTEXITCODE=1` without
  throwing. Parse/configuration failures also return nonzero with a
  `REPORT_PARSE=FAIL` line.
- Provenance now resolves Tcl `collect_sv`/explicit `add_files` file-join
  roots, recursively follows filelist `-f` includes, validates `-v` sources,
  and accepts only `src/rtl` or the explicit KEM area testbench.
- Simulation cycle parsing requires exactly one successful KEM signature per
  operation, accepts the ModelSim `# ` transcript prefix, and rejects raw
  failed-cycle text. Resource metrics are line-anchored and reject duplicates.

### Follow-Up GREEN Evidence

Fixture command:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

Result: exit 0.

```text
PAPER BEATING GATE FIXTURES: PASS
```

The expanded suite verifies the stale-route/fresh-leaf mix, all Tcl and
filelist escape paths, callable non-throwing failures, both DSP and TNS phase
failures, isolated strict latency equalities with passing cycle gates, failed
simulation metrics, transcript prefixes, old/duplicate resource metrics, and
the original Phase A/B resource boundaries.

Current diagnostic command:

```powershell
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly
& .\project_v1\scripts\check_paper_beating_gate.ps1
```

The synthesis command completed successfully. The gate intentionally returned
exit 1 with a coherent identity:

```text
REPORT_TOP=hqc_kem_top
REPORT_STAGE=synth
REPORT_ID=1784620537_33480
REPORT_IDENTITY=PASS top=hqc_kem_top, stage=synth, id=1784620537_33480
REPORT_COHERENCE=PASS stage=synth, id=1784620537_33480
```

No `post_route_*` reports remained after the SynthOnly run. The gate reported
the expected current failures without `REPORT_PARSE`: all three cycle and
latency gates, plus WNS/TNS at 150 MHz. It also reported `SLICE_LUTS=9966`,
`BRAM_TILES=13.5`, and `DSP48_COUNT=0` from that same synthesized top.

### Follow-Up Self-Review

- Confirmed route selection is manifest-driven and cannot fall back to stale
  route filenames after a synth-only identity.
- Confirmed every report component selected by the gate carries the same run
  ID, top, and stage as the manifest.
- Confirmed ordinary rejection is observable by `$LASTEXITCODE` and fixture
  helpers flag any exception as a test failure.
- Confirmed only Task 2 scripts and this evidence report changed; RTL and
  unrelated `tmp/` were not modified.

## Second Re-Review Follow-Up: Restricted Manifest Parsing

### RED Evidence

The second re-review cases were added before changing the provenance parser:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

The required RED run failed with:

```text
Failing fixture accepted: setup literal outside RTL
Failing fixture accepted: setup indirect outside RTL
Failing fixture accepted: setup multiline_packages outside RTL
Failing fixture accepted: filelist unknown outside RTL
```

The added tests also require a fresh `hqc_kem_top` synth identity with stale
same-top route files to keep `REPORT_IDENTITY=PASS` while failing
`REPORT_COHERENCE`, restore exact cycle equality failures at
5,850/12,300/19,200, restore WNS -0.001 failures in both phases, and assert
the Phase A LUT/BRAM overage metrics themselves.

### Implementation and GREEN Evidence

`Test-SourceProvenance` is now a restricted manifest checker rather than a
partial Tcl interpreter:

- it scans every `[file join $root ...]` expression across the complete Tcl
  text, including multiline lists;
- source `.sv`/`.v` paths and `collect_sv` roots must remain in `src/rtl`;
- only the known `constraints/hqc_kem_top.xdc` expression is accepted outside
  RTL;
- only `add_files -norecurse -fileset sources_1 $ordered` and the known
  `constrs_1 $xdc` form are accepted;
- filelists recursively accept only `-f` and `-v`; all other `-` or `+`
  options are violations.

The fixture suite was rerun after the implementation:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

Result: exit 0.

```text
PAPER BEATING GATE FIXTURES: PASS
```

No Vivado rerun was needed because this follow-up changed only the PowerShell
provenance parser and fixtures. The existing coherent `hqc_kem_top` SynthOnly
reports were checked directly:

```powershell
& .\project_v1\scripts\check_paper_beating_gate.ps1
```

The focused check returned its expected diagnostic exit 1, with:

```text
PROVENANCE=PASS project_v1 sources only
REPORT_STAGE=synth
REPORT_COHERENCE=PASS stage=synth, id=1784620537_33480
CURRENT_GATE_FOCUSED_CHECK=PASS
```

It still reports the intentional current performance and timing failures, not
a parse or provenance failure.

### Second Re-Review Self-Review

- Confirmed the checked-in `setup_project.tcl` exactly matches the two allowed
  `add_files` forms and its source roots resolve inside `src/rtl`.
- Confirmed stale same-top route artifacts are tested as coherence failures,
  not top-identity failures.
- Confirmed every restored strict boundary asserts its named gate and Phase A
  resource overages assert their reported metric lines.
- Confirmed `project_v1/project_v1.xpr` remains unchanged and `tmp/` remains
  unstaged; no RTL files changed.

## Final Provenance Follow-Up: Executed Source Manifest

### RED Evidence

Before the manifest check was implemented, the new manifest fixtures were
added and run first:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

The RED run exited 1 and reported all four missing checks:

```text
Failing fixture accepted: manifest root redirection
manifest root redirection did not name PROVENANCE as FAIL
Failing fixture accepted: manifest external XDC
manifest external XDC did not name PROVENANCE as FAIL
Failing fixture accepted: manifest external VHD and VH
manifest external VHD and VH did not name PROVENANCE as FAIL
Failing fixture accepted: manifest stale setup hash
manifest stale setup hash did not name PROVENANCE as FAIL
```

### Implementation and GREEN Evidence

`run_vivado.ps1` now calculates the SHA256 of `setup_project.tcl` and exports
it as `HQC_SETUP_SHA256`. After source and constraint registration,
`setup_project.tcl` writes `reports/source_provenance_manifest.txt` with the
setup hash, normalized project root, selected top, each actual `sources_1`
file, and each actual `constrs_1` file.

The gate now requires that manifest before report parsing. It compares the
manifest hash with the current setup script, requires its root to equal
`ProjectRoot`, permits only `hqc_kem_top`, requires every registered source to
be under `src/rtl`, and requires exactly
`constraints/hqc_kem_top.xdc`. It retains static `project_v2` and unsupported
filelist-option rejection, but no longer tries to infer arbitrary Tcl source
paths.

The full fixture suite was rerun:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

Result: exit 0.

```text
PAPER BEATING GATE FIXTURES: PASS
```

A focused real setup run, using the same environment contract as the wrapper,
completed successfully:

```powershell
$env:PROCESSOR_ARCHITECTURE = 'AMD64'
$env:HQC_SETUP_SHA256 = (Get-FileHash .\project_v1\scripts\setup_project.tcl -Algorithm SHA256).Hash
$env:HQC_TOP = 'hqc_kem_top'
# Vivado batch: scripts/setup_project.tcl
```

It emitted a manifest with `TOP=hqc_kem_top`, the normalized worktree
`PROJECT_ROOT`, 46 actual `SOURCE=` records under `src/rtl`, and exactly one
local `CONSTRAINT=` record. The current-report check then returned its expected
exit 1 without `REPORT_PARSE` or `PROVENANCE` failure:

```text
PROVENANCE=PASS project_v1 sources only
REPORT_STAGE=synth
REPORT_COHERENCE=PASS stage=synth, id=1784620537_33480
KEYGEN_CYCLES=FAIL cycles=472165, required <5850
ENCAPS_CYCLES=FAIL cycles=949650, required <12300
DECAPS_CYCLES=FAIL cycles=1807422, required <19200
WNS=FAIL ns=-8.900, required >=0.000
TNS=FAIL ns=-2138.576, required 0.000
```

### Final Self-Review

- Confirmed manifest tampering for root redirection, external XDC, external
  `.vhd`/`.vh`, and a stale setup hash is rejected as `PROVENANCE=FAIL`.
- Confirmed a setup-script edit after manifest creation cannot pass because
  the gate hashes the checked-in current script at evaluation time.
- Confirmed the real evidence is a coherent `hqc_kem_top` synth report set;
  no stale route files are selected or combined.
- Confirmed the fixture harness resets `$LASTEXITCODE` to 0 after all expected
  rejecting fixtures have been asserted, so its PASS result is callable.
- Confirmed setup still enforces `MAX_DSP=0`, OOC mode, and disabled
  incremental checkpoints. No RTL or `tmp/` file was modified.
