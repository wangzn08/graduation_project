# HQC RTL Area Optimization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reduce the `hqc_kem_top` LUT count from the current 64,793 post-synthesis baseline without increasing KeyGen, Encaps, or Decaps cycle counts, while preserving bit-exact C-vector behavior, 20 inferred BRAMs, and zero DSP usage.

**Architecture:** Optimize the existing unified `hqc_kem_top` hierarchy in place, one hotspot at a time. Each candidate change is accepted only after project-local ModelSim regression and Vivado hierarchical synthesis prove that functionality and all three cycle budgets are preserved and LUT count decreases; otherwise revert only that candidate change.

**Tech Stack:** SystemVerilog, ModelSim SE-64 2020.4, Vivado 2022.2, PowerShell, Tcl, Artix-7 `xc7a200tfbg484-3`, synthesis generic `P=2`.

## Global Constraints

- Work only in `E:/code/hqc_vivado/project_v1`; do not write changes back to `clean_rtl`.
- Top module remains `hqc_kem_top`; external ports, mode encoding, `start/busy/done`, vector formats, and streamed memory protocol remain unchanged.
- Synthesis generic remains `P=2`.
- Cycle ceilings are KeyGen 16,870, Encaps 27,824, and Decaps 47,222 cycles, measured by `clean_rtl/tb/tb_hqc_kem.sv` from accepted `start` to `done`.
- Every accepted RTL revision must pass all C-generated golden-vector checks without changing any `.mem` vector.
- `DSP48_COUNT` must remain zero.
- The 18 named-vector sub-banks and two accumulator banks must remain inferred as 20 `RAMB36E1` primitives or a functionally equivalent BRAM mapping using no LUTRAM for those large banks.
- The temporary area-measurement clock remains 10 MHz (`100.000 ns`) until area work is complete; 50 MHz closure is a separate final task.
- Compare post-synthesis area first. Run implementation only at milestone points, because post-route LUT count can vary with placement and is not the primary optimization metric.
- Do not accept a change merely because total LUT falls if any stage cycle count increases, BRAM mapping regresses, DSP appears, or ModelSim output differs.

## Baseline

| Metric | Accepted baseline |
| --- | ---: |
| Post-synthesis LUT | 64,793 |
| Post-route LUT | 64,061 |
| FF | 27,861 |
| BRAM tile / primitive count | 20 / 20 `RAMB36E1` |
| DSP | 0 |
| KeyGen cycles | 16,870 |
| Encaps cycles | 27,824 |
| Decaps cycles | 47,222 |

| Hierarchy | LUT | FF | BRAM |
| --- | ---: | ---: | ---: |
| `u_sponge` | 17,793 | 3,396 | 0 |
| `u_cd` | 16,549 | 4,818 | 0 |
| `u_mem` | 13,380 | 9 | 20 |
| `u_sampler` | 7,304 | 9,542 | 0 |
| `u_mul` | 3,009 | 370 | 0 |
| `u_ce` | 443 | 252 | 0 |

---

### Task 1: Make cycle and area regressions machine-checkable

**Files:**
- Create: `project_v1/scripts/check_optimization_gate.ps1`
- Modify: `project_v1/scripts/run_vivado.tcl`
- Create: `project_v1/reports/baseline/README.md`
- Copy generated evidence to: `project_v1/reports/baseline/`

**Interfaces:**
- Consumes: `reports/modelsim/simulation.log`, `reports/post_synth_utilization.rpt`, `reports/post_synth_hierarchy.rpt`, and `reports/resource_gate.txt`.
- Produces: process exit code 0 only when functional, cycle, LUT, DSP, and BRAM gates all pass; writes `reports/optimization_gate.txt`.

- [x] **Step 1: Preserve the current reports as immutable comparison evidence**

Run from `E:/code/hqc_vivado/project_v1`:

```powershell
New-Item -ItemType Directory -Force reports/baseline | Out-Null
Copy-Item reports/post_synth_utilization.rpt reports/baseline/
Copy-Item reports/post_synth_hierarchy.rpt reports/baseline/
Copy-Item reports/post_synth_ram.rpt reports/baseline/
Copy-Item reports/post_route_utilization.rpt reports/baseline/
Copy-Item reports/resource_gate.txt reports/baseline/
Copy-Item reports/modelsim/simulation.log reports/baseline/
```

Expected: six files exist under `reports/baseline/` and still show 64,793 post-synthesis LUT, 20 BRAM primitives, zero DSP, and the three baseline cycle counts.

- [x] **Step 2: Add a synthesis-only mode to the Vivado flow**

At the beginning of `scripts/run_vivado.tcl`, add:

```tcl
set synth_only 0
if {[info exists ::env(HQC_SYNTH_ONLY)] && $::env(HQC_SYNTH_ONLY) eq "1"} {
    set synth_only 1
}
```

Immediately after writing the post-synthesis reports and `resource_gate.txt`, add:

```tcl
if {$synth_only} {
    puts "HQC_SYNTH_ONLY=1: stopping after post-synthesis reports"
    close_project
    exit 0
}
```

- [x] **Step 3: Create the optimization gate script**

Create `scripts/check_optimization_gate.ps1` with these fixed limits and parsing rules:

```powershell
param(
    [int]$MaxLut = 64793,
    [switch]$RequireStrictLutReduction
)

$ErrorActionPreference = 'Stop'
$simLog = Join-Path $PSScriptRoot '..\reports\modelsim\simulation.log'
$util = Join-Path $PSScriptRoot '..\reports\post_synth_utilization.rpt'
$resource = Join-Path $PSScriptRoot '..\reports\resource_gate.txt'

$sim = Get-Content $simLog -Raw
$kg = [int]([regex]::Match($sim, 'keygen cycles=(\d+)').Groups[1].Value)
$en = [int]([regex]::Match($sim, 'encaps cycles=(\d+)').Groups[1].Value)
$de = [int]([regex]::Match($sim, 'decaps cycles=(\d+)').Groups[1].Value)
$passes = ([regex]::Matches($sim, 'SIM RESULT: ALL TESTS PASSED')).Count

$utilText = Get-Content $util -Raw
$lutMatch = [regex]::Match($utilText, '(?m)^\| Slice LUTs\s+\|\s+(\d+)')
if (-not $lutMatch.Success) { throw 'Unable to parse Slice LUTs' }
$lut = [int]$lutMatch.Groups[1].Value

$resourceText = Get-Content $resource -Raw
$dsp = [int]([regex]::Match($resourceText, 'DSP48_COUNT=(\d+)').Groups[1].Value)
$bram = [int]([regex]::Match($resourceText, 'BRAM_PRIMITIVE_COUNT=(\d+)').Groups[1].Value)

$errors = @()
if ($passes -ne 3) { $errors += "PASS signatures=$passes, expected 3" }
if ($kg -gt 16870) { $errors += "KeyGen cycles=$kg, ceiling 16870" }
if ($en -gt 27824) { $errors += "Encaps cycles=$en, ceiling 27824" }
if ($de -gt 47222) { $errors += "Decaps cycles=$de, ceiling 47222" }
if ($dsp -ne 0) { $errors += "DSP48_COUNT=$dsp, expected 0" }
if ($bram -lt 20) { $errors += "BRAM_PRIMITIVE_COUNT=$bram, expected at least 20" }
if ($RequireStrictLutReduction -and $lut -ge $MaxLut) {
    $errors += "Slice LUTs=$lut, must be below $MaxLut"
}

$summary = @(
    "KEYGEN_CYCLES=$kg"
    "ENCAPS_CYCLES=$en"
    "DECAPS_CYCLES=$de"
    "SLICE_LUTS=$lut"
    "DSP48_COUNT=$dsp"
    "BRAM_PRIMITIVE_COUNT=$bram"
    "STATUS=$(if ($errors.Count) { 'FAIL' } else { 'PASS' })"
)
$summary | Set-Content (Join-Path $PSScriptRoot '..\reports\optimization_gate.txt')
if ($errors.Count) { throw ($errors -join '; ') }
$summary
```

- [x] **Step 4: Verify the gate against the unchanged baseline**

Run:

```powershell
.\scripts\run_modelsim_project.ps1 -PVal 2
$env:HQC_SYNTH_ONLY='1'; .\scripts\run_vivado.ps1
.\scripts\check_optimization_gate.ps1
```

Expected: `STATUS=PASS`, cycles exactly 16,870 / 27,824 / 47,222, LUT 64,793 or the currently reproduced equivalent, DSP 0, BRAM count at least 20.

- [x] **Step 5: Record the baseline commit/checkpoint**

If the workspace is a Git repository:

```powershell
git add project_v1/scripts project_v1/reports/baseline
git commit -m "test: add HQC RTL area regression gates"
```

If it is not a Git repository, preserve the baseline directory and record file hashes in `reports/baseline/README.md` with `Get-FileHash`.

### Task 2: Audit synthesis structure before changing algorithms

**Files:**
- Create: `project_v1/scripts/report_lut_hotspots.tcl`
- Create: `project_v1/reports/optimization/hotspots-baseline.rpt`
- Create: `project_v1/reports/optimization/rtl-memory-audit.md`

**Interfaces:**
- Consumes: opened post-synthesis design and current RTL hierarchy.
- Produces: ranked LUT cells by reference type and hierarchy, plus an explicit list of arrays that cannot infer BRAM due to access semantics.

- [x] **Step 1: Add cell-level LUT reporting**

Create `scripts/report_lut_hotspots.tcl`:

```tcl
open_project [file normalize [file join [file dirname [info script]] .. project_v1.xpr]]
open_run synth_1
set out [open [file normalize [file join [file dirname [info script]] .. reports optimization hotspots-baseline.rpt]] w]
foreach h [lsort [get_cells -hierarchical -filter {IS_PRIMITIVE == 0}]] {
    set luts [llength [get_cells -quiet -hierarchical -filter {PRIMITIVE_GROUP == LUT} -of_objects $h]]
    if {$luts > 100} { puts $out "$luts $h" }
}
close $out
close_project
```

- [x] **Step 2: Run the hotspot report**

Run:

```powershell
New-Item -ItemType Directory -Force reports/optimization | Out-Null
& 'E:\vivado\Vivado\2022.2\bin\vivado.bat' -mode batch -source scripts/report_lut_hotspots.tcl
```

Expected: the report ranks the same major blocks seen in `post_synth_hierarchy.rpt` and exposes whether LUTs sit in muxes, arithmetic, or replicated control.

- [x] **Step 3: Classify every RTL array**

Document these current classes in `rtl-memory-audit.md`:

```text
hqc_kem_mem.mem / acc_ps: synchronous SDP, accepted BRAM target.
reed_muller_decode.had/tkey/tsgn: many simultaneous reads or whole-array transforms, not a direct BRAM target without latency changes.
reed_solomon_decode arrays: small arrays with state-dependent parallel access, not a large-memory LUT source.
hqc_sample2_core.cur: duplicate-search storage; BRAM conversion would serialize reads already handled by S_CHECK and must be evaluated against cycle ceilings.
hqc_sample3_core.support/r2s/es/r1s: support construction and packed outputs; current multi-element use prevents direct BRAM inference.
keccak_f1600 A/B/Ath/nextA: 25-lane round state and combinational intermediates, logic rather than retained memory.
```

Expected: no large unaccounted array is labeled as an immediate BRAM conversion candidate.

### Task 3: Reduce sampler area without changing accepted-index timing

**Checkpoint result:** The first accepted candidate registers the packed
`r2/e/r1` outputs in `hqc_sample3_core.sv` during the existing `S_STORE` state.
At `P=2`, this reduced post-synthesis LUT from 64,783 to 63,947 while keeping
KeyGen 16,870, Encaps 27,824, Decaps 47,222, BRAM 20, and DSP 0. Further
sampler changes remain subject to the same gate.

**Files:**
- Modify: `project_v1/src/rtl/sampler/hqc_sample2_core.sv`
- Modify: `project_v1/src/rtl/sampler/hqc_sample3_core.sv`
- Modify only if arbitration duplicates logic: `project_v1/src/rtl/sampler/hqc_sampler_idx.sv`
- Test: `clean_rtl/tb/tb_hqc_kem.sv` through project-local filelist

**Interfaces:**
- Consumes: XOF request/response handshake and seed/domain inputs already exposed by `hqc_sampler_idx`.
- Produces: exactly the same packed index vectors and completion timing visible to `hqc_kem_top`.

- [ ] **Step 1: Record sampler-only cycle traces**

Add temporary simulation-only counters under `` `ifndef SYNTHESIS `` in `hqc_sampler_idx.sv` for `c2_start` to `c2_done` and `c3_start` to `c3_done`, write their values to the ModelSim log, then run the existing KEM regression. Keep these counters out of synthesis.

- [ ] **Step 2: Inspect duplicate hardware using the hotspot report**

Identify LUT cell groups below `u_sampler/u_s1` and `u_sampler/u_s2`. Proceed only with transformations that preserve one accepted/rejected candidate decision at the same cycle boundary.

- [ ] **Step 3: Normalize candidate reduction arithmetic once per core**

In both sampler cores, ensure the constant modulus reduction is computed in one named combinational block and consumed by the FSM, rather than repeated in output packing or comparison expressions. Keep `(* use_dsp = "no" *)` on the arithmetic result that Vivado could otherwise map to a DSP.

- [ ] **Step 4: Remove output-vector replication, if shown by synthesis**

Where packed outputs are rebuilt from every array element in multiple branches, maintain one packed result register written only in the existing accept/store state. Do not clear or rewrite the full vector in ordinary candidate cycles.

- [ ] **Step 5: Run functional and cycle gates**

Run:

```powershell
.\scripts\run_modelsim_project.ps1 -PVal 2
```

Expected: all three C-vector comparisons pass and KEM cycle counts are no greater than 16,870 / 27,824 / 47,222. Sampler-local traces must not increase relative to Step 1.

- [ ] **Step 6: Run synthesis-only comparison**

Run:

```powershell
$env:HQC_SYNTH_ONLY='1'; .\scripts\run_vivado.ps1
.\scripts\check_optimization_gate.ps1 -MaxLut 64793 -RequireStrictLutReduction
```

Expected: total LUT is below 64,793, `u_sampler` is below 7,304 LUT, DSP remains zero, and BRAM primitive count remains at least 20. If `u_sampler` does not fall, revert this task's RTL changes.

### Task 4: Reduce Sponge wrapper muxing while keeping one-round-per-cycle Keccak

**Files:**
- Modify: `project_v1/src/rtl/hash/hqc_sponge.sv`
- Modify only after separate equivalence evidence: `project_v1/src/rtl/hash/keccak_f1600.sv`
- Test: `clean_rtl/tb/tb_hqc_kem.sv` through project-local filelist

**Interfaces:**
- Consumes: `start`, domain, message length, message lane read interface, and squeeze count.
- Produces: identical XOF/hash words with identical `msg_rd_addr`, `out_valid`, and `done` schedule.

- [ ] **Step 1: Split the 17,793 LUT count into wrapper and round-function cell classes**

Use `hotspots-baseline.rpt` and Vivado schematic/cell properties to confirm the current split: approximately 12,726 LUT in `hqc_sponge` wrapper logic and 5,067 LUT in `u_kec`.

- [ ] **Step 2: Replace variable 1600-bit state slicing with explicit lane writes**

In `hqc_sponge.sv`, retain the 1600-bit state register but update only the selected 64-bit lane in the absorb/squeeze state using a 25-way indexed lane assignment. Ensure the index is registered before data use, matching the documented one-cycle message-memory read latency.

- [ ] **Step 3: Register domain/rate decode once at start**

Latch `lpb`, `fips_pad`, message length, and squeeze length only on accepted `start`. Remove repeated domain-dependent decode from absorb and squeeze data paths when synthesis shows it replicated.

- [ ] **Step 4: Keep Keccak round architecture unchanged initially**

Do not fold rounds, serialize lanes, or alter `rnd`. The accepted architecture remains one complete Keccak round per `S_RUN` cycle so hash latency cannot increase.

- [ ] **Step 5: Verify exact output and cycles**

Run ModelSim and the optimization gate. Accept only if all KEM cycle counts stay within baseline and `u_sponge` LUT count falls below 17,793.

- [ ] **Step 6: Evaluate one Keccak-only structural candidate**

Only if wrapper cleanup is insufficient, replace duplicated `Ath`/`B`/`nextA` temporary arrays with named wires generated from the same round equations. Preserve the registered `A` array and one-round-per-cycle state transition. Run the same gates and retain the change only when `u_kec` falls below 5,067 LUT without cycle change.

### Task 5: Reduce BRAM peripheral decode and mux area

**Files:**
- Modify: `project_v1/src/rtl/mem/hqc_kem_mem.sv`
- Modify only for address ownership changes: `project_v1/src/rtl/top/hqc_kem_top.sv`
- Test: `clean_rtl/tb/tb_hqc_kem.sv` through project-local filelist

**Interfaces:**
- Consumes: existing named-vector and accumulator address/write controls.
- Produces: same one-cycle synchronous read behavior and exact external memory-visible values.

- [ ] **Step 1: Locate the source of the 13,380 LUT peripheral cost**

Use cell-level reporting to separate bank-select muxes, address-range comparisons, write-data fanout, and top-level flattening. Confirm BRAM primitives themselves are not included in the LUT figure.

- [ ] **Step 2: Register decoded bank and lane selections once**

Where the same division/modulo or range comparison drives multiple banks, compute `bank`, `subbank`, and offset once at the request boundary and use registered one-hot enables for the BRAM generate loops. Preserve read-first behavior and the existing one-cycle read contract.

- [ ] **Step 3: Replace wide read OR/mux trees with selected registered data**

Select the active BRAM output using the registered bank/subbank ID corresponding to the prior-cycle address. Do not combine all 20 BRAM outputs through independent repeated address comparisons.

- [ ] **Step 4: Verify memory protocol before full KEM regression**

Run ModelSim KEM regression. A failure at the first word after an address change indicates a selection-pipeline alignment error; fix selection delay rather than modifying vectors or adding external wait cycles.

- [ ] **Step 5: Verify BRAM and cycle gates**

Run synthesis and require `u_mem < 13,380 LUT`, 20 BRAM primitives, zero LUTRAM for the large banks, zero DSP, and unchanged KEM cycles.

### Task 6: Simplify sparse multiplier control at fixed parallelism `P=2`

**Files:**
- Modify: `project_v1/src/rtl/core/hqc_sparse_mul_p.sv`
- Modify: `project_v1/src/rtl/core/hqc_macc_stage.sv`
- Modify only if cell report proves duplication: `project_v1/src/rtl/core/hqc_funnel_shifter.sv`
- Test: `clean_rtl/tb/tb_hqc_kem.sv` through project-local filelist

**Interfaces:**
- Consumes: same sparse index stream, source-vector read port, and accumulator ports.
- Produces: identical product words and unchanged `start/busy/done` latency for each multiply invocation.

- [ ] **Step 1: Capture per-multiply latency**

Add simulation-only counters around `mul_start` and `mul_done` in `hqc_kem_top.sv`. Record every invocation during all three KEM modes and preserve the trace as the multiplier cycle baseline.

- [ ] **Step 2: Remove duplicated coarse/fine decode**

Compute sparse index coarse word and fine bit shift once when `idx_k` is accepted. Register both values for all `P=2` lanes rather than allowing each funnel-shifter path to decode the index independently.

- [ ] **Step 3: Simplify boundary-word construction**

Ensure `t0`, `t1`, and `prev_boundary` represent only the two words required by the current lane pair. Remove generalized branches for inactive lane counts only if elaboration with fixed project generic `P=2` proves they remain in the synthesized netlist.

- [ ] **Step 4: Preserve streaming schedule**

Do not reduce `P`, add read cycles, or change `S_CLR`, `S_LOAD`, `S_STREAM`, reduction, and writeback state counts. Per-invocation latency from Step 1 must remain identical.

- [ ] **Step 5: Verify area**

Accept only if `u_mul < 3,009 LUT`, every multiplier trace is unchanged, full KEM cycles remain within baseline, and DSP stays zero.

### Task 7: Reduce Reed-Muller decoder logic without adding FHT passes

**Files:**
- Modify: `project_v1/src/rtl/codec/reed_muller_decode.sv`
- Test: `clean_rtl/tb/tb_hqc_kem.sv` through project-local filelist

**Interfaces:**
- Consumes: the encoded block stream from `hqc_code_decode`.
- Produces: the same decoded Reed-Muller byte stream and same `done` cycle.

- [ ] **Step 1: Capture decoder state-cycle counts**

Add simulation-only counters for `R_LOAD`, `R_INIT`, `R_HAD`, and `R_PEAK`. Record counts during Encaps/Decaps regression and keep them as hard ceilings.

- [ ] **Step 2: Inspect the 255-entry peak-selection key network**

Use cell-level reports to determine how much of the 11,465 LUT count belongs to `tkey[1:255]`, `tsgn[1:255]`, and the peak comparison tree versus the 128-point Hadamard butterfly network.

- [ ] **Step 3: Replace stored comparison keys with direct tree wires**

If `tkey` and `tsgn` are only temporary combinational arrays, express the same balanced reduction as generated pairwise compare wires with one final registered winner. Preserve the number of `R_PEAK` cycles and tie-breaking order exactly.

- [ ] **Step 4: Share sign/absolute-value expressions within each butterfly stage**

Compute each `had[a] + had[b]` and `had[a] - had[b]` exactly once per stage. Do not serialize butterflies or add FHT passes.

- [ ] **Step 5: Verify decoder and KEM gates**

Accept only if `u_rm < 11,465 LUT`, state-cycle counts do not increase, decoded output remains bit exact, and overall Decaps remains at or below 47,222 cycles.

### Task 8: Reduce Reed-Solomon duplicated GF networks without serialization

**Files:**
- Modify: `project_v1/src/rtl/codec/reed_solomon_decode.sv`
- Modify only if a shared combinational implementation is needed: `project_v1/src/rtl/core/gf256_mul.sv`
- Test: `clean_rtl/tb/tb_hqc_kem.sv` through project-local filelist

**Interfaces:**
- Consumes: Reed-Muller decoded bytes.
- Produces: the same corrected message bytes, error decisions, and `done` timing.

- [ ] **Step 1: Report GF multiplier replication by FSM state**

Map every `gf256_mul` expression or instance to the RS FSM state that consumes it. Group only operations whose states are mutually exclusive and whose result is required in the same cycle.

- [ ] **Step 2: Consolidate mutually exclusive GF operands**

Drive a common combinational GF multiplier from a state-selected operand pair only where the existing schedule already performs one multiplication in that cycle. Do not combine simultaneous products or add states.

- [ ] **Step 3: Remove duplicated constant-field products**

For products by fixed field elements, use one canonical XOR network per required result and fan it out. Preserve exact polynomial basis and reduction polynomial used by current `gf256_mul`.

- [ ] **Step 4: Verify state timing and area**

Accept only if `u_rs < 5,037 LUT`, RS state counts and Decaps cycles do not increase, and all golden-vector checks pass.

### Task 9: Consolidate accepted changes and perform full implementation

**Files:**
- Modify: `project_v1/README.md`
- Create: `project_v1/reports/optimization/final-comparison.md`
- Update generated reports under: `project_v1/reports/`

**Interfaces:**
- Consumes: all individually accepted task revisions.
- Produces: final reproducible ModelSim, post-synthesis, and post-route evidence.

- [ ] **Step 1: Run the complete ModelSim regression**

Run:

```powershell
.\scripts\run_modelsim_project.ps1 -PVal 2
.\scripts\check_optimization_gate.ps1 -MaxLut 64793 -RequireStrictLutReduction
```

Expected: three pass signatures, no stage over its cycle ceiling, DSP 0, BRAM count at least 20, and LUT below baseline.

- [ ] **Step 2: Run full Vivado synthesis and implementation**

Run:

```powershell
Remove-Item Env:HQC_SYNTH_ONLY -ErrorAction SilentlyContinue
.\scripts\run_vivado.ps1
```

Expected at the temporary 10 MHz area clock: implementation completes, WNS is non-negative, setup failing paths are zero, DSP is zero, and all 20 large-memory BRAM primitives remain.

- [ ] **Step 3: Write the final comparison table**

Record baseline and final values for total LUT, FF, BRAM, DSP, each hotspot hierarchy, all three KEM cycles, and percentage LUT reduction. State explicitly which candidate changes were rejected and why.

- [ ] **Step 4: Update the project README**

Document the accepted RTL architecture changes, exact run commands, current 10 MHz constraint, cycle ceilings, final area, and the fact that 50 MHz closure and board-level I/O constraints remain separate work.

- [ ] **Step 5: Final checkpoint**

If Git is available:

```powershell
git add project_v1 docs/superpowers/plans/2026-07-13-hqc-rtl-area-optimization.md
git commit -m "perf: reduce HQC RTL LUT area without cycle regression"
```

Otherwise generate SHA-256 hashes for modified RTL, scripts, README, and final reports and save them in `reports/optimization/final-hashes.txt`.

## Acceptance Summary

The optimization series is complete only when all of the following are simultaneously true:

- ModelSim reports exactly three `SIM RESULT: ALL TESTS PASSED` signatures.
- KeyGen is at most 16,870 cycles, Encaps at most 27,824 cycles, and Decaps at most 47,222 cycles.
- Post-synthesis LUT is strictly below 64,793.
- `DSP48_COUNT=0`.
- The large shared memories map to at least 20 BRAM primitives and do not regress to FF/LUTRAM.
- `hqc_kem_top` ports, mode behavior, data formats, and handshake semantics are unchanged.
- Full 10 MHz out-of-context implementation completes with non-negative WNS and zero failing setup paths.
- Final reports and README reproduce the result without relying on modified golden vectors.
