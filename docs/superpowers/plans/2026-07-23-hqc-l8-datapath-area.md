# HQC-128 L=8 Datapath Area Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reduce the L=8 sparse multiplier below 15,000 OOC LUTs and 12,000 full-design hierarchical LUTs without increasing multiplier or KEM cycle counts.

**Architecture:** Preserve the eight canonical operand banks and eight-lane conflict-free schedule. Remove redundant combinational and registered logic inside each lane: one 256-to-128 funnel network, first-group direct partial initialization, and one unified per-bank token payload.

**Tech Stack:** SystemVerilog, ModelSim SE 2020.4, Vivado 2022.2, PowerShell, official HQC C `gf2x` oracle.

## Global Constraints

- Work only in `project_v1`; do not modify `clean_rtl`, `project_v2`, or untracked `tmp/`.
- Keep `hqc_kem_top`, `P=2`, HQC-128 constants, streams, modes, and `start/busy/done` unchanged.
- Keep L=8, 128-bit dense words, canonical single-copy vector BRAM, and fixed-neighbor bank routing.
- Do not materialize `A || A`, add operand copies, or add an arbitrary 128-bit bank crossbar.
- Keep weight-66 at or below 1,538 cycles and weight-75 at or below 1,693 cycles.
- Keep ten-case maxima at keygen 4,835, encaps 8,714, valid decaps 15,021, and reject decaps 15,021 cycles.
- Keep canonical storage at 32 RAMB36E1, multiplier partial storage at 16 RAMB36E1, `RAM64X1D=0`, and `DSP48E1=0`.
- Commit each accepted structural change independently.

---

### Task 1: Lock Area and Funnel Equivalence Gates

**Files:**
- Modify: `project_v1/sim/tb_sparse_mul_b128_l8.sv`
- Modify: `project_v1/scripts/synth_sparse_mul_b128_l8.tcl`
- Modify: `project_v1/scripts/synth_sparse_mul_b128_l8.ps1`

**Interfaces:**
- Consumes: existing `hqc_sparse_mul_b128_l8` module and OOC harness.
- Produces: exhaustive funnel equivalence test and `L8_DUT_LUT_LIMIT` OOC gate.

- [ ] **Step 1: Add an exhaustive funnel characterization**

Add `reference_funnel` and `concatenated_funnel` functions to the testbench.
Before the multiplier cases, compare both functions for all shifts 0 through
127 over 100 randomized adjacent-word pairs. Fail with the shift and operands
on any mismatch.

- [ ] **Step 2: Run the module test**

Run:

```powershell
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
```

Expected: `FUNNEL EQUIVALENCE: PASSED`, 120 RTL cases pass, and the official C
check passes.

- [ ] **Step 3: Add a deliberately failing area gate**

In the OOC Tcl, count LUT primitives below `u_dut` separately and reject the
current baseline:

```tcl
set dut_lut_count [llength [get_cells -quiet -hierarchical \
    -filter {NAME =~ u_dut/* && REF_NAME =~ LUT*}]]
if {$dut_lut_count >= 24192} {
    error "L8 u_dut LUT primitive gate failed"
}
```

Write `DUT_LUT_PRIMITIVES` into `l8_sparse_mul_gate.txt`.

- [ ] **Step 4: Run synthesis and observe RED**

Run:

```powershell
.\project_v1\scripts\synth_sparse_mul_b128_l8.ps1
```

Expected: Vivado synthesis completes, then the new LUT gate fails on the
unchanged RTL. Record the exact fresh baseline from the Tcl error.

- [ ] **Step 5: Commit the gates**

```powershell
git add project_v1/sim/tb_sparse_mul_b128_l8.sv project_v1/scripts/synth_sparse_mul_b128_l8.tcl project_v1/scripts/synth_sparse_mul_b128_l8.ps1
git commit -m "test: gate L8 multiplier datapath area"
```

### Task 2: Replace Dual Shifts with One Funnel Network

**Files:**
- Modify: `project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv`
- Modify: `project_v1/scripts/synth_sparse_mul_b128_l8.tcl`

**Interfaces:**
- Consumes: `funnel_shift(low_word, high_word, shift)`.
- Produces: the same 128-bit result using one 256-bit concatenated shift.

- [ ] **Step 1: Implement the single funnel expression**

Use a 256-bit local value inside `funnel_shift`:

```systemverilog
logic [2*B-1:0] joined_words;
begin
    joined_words = {high_word, low_word};
    funnel_shift = (joined_words >> shift);
end
```

- [ ] **Step 2: Run functional regression**

Run:

```powershell
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
```

Expected: exhaustive funnel equivalence, 120 RTL cases, cycle limits, and
official C comparison all pass.

- [ ] **Step 3: Run OOC synthesis**

Run:

```powershell
.\project_v1\scripts\synth_sparse_mul_b128_l8.ps1
```

Expected: the RED gate turns green and `DUT_LUT_PRIMITIVES` strictly decreases.
Tighten the Tcl limit to one above the new count.

- [ ] **Step 4: Commit**

```powershell
git add project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv project_v1/scripts/synth_sparse_mul_b128_l8.tcl
git commit -m "refactor: use one L8 funnel shift network"
```

### Task 3: Prove First-Group Partial Coverage

**Files:**
- Modify: `project_v1/sim/tb_sparse_mul_b128_l8.sv`
- Create: `project_v1/scripts/check_l8_area_structure.ps1`

**Interfaces:**
- Consumes: internal `group_q`, `partial_write_event`, and per-bank staged
  write address.
- Produces: proof that group zero initializes each partial `(bank,row)` once,
  plus a structural RED check for `valid_rows_q`.

- [ ] **Step 1: Add the first-group coverage monitor**

Maintain `bit first_group_seen[0:7][0:138]`. Clear it on `start`. For every
group-zero `partial_write_event[bank]`, assert the address was not previously
seen and mark it. When group zero drains, assert all 1,112 pairs were seen.

- [ ] **Step 2: Run the module test**

Run:

```powershell
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
```

Expected: `FIRST GROUP COVERAGE: PASSED` for every case with weight at least
eight. If coverage is not exact, stop this task and retain the bitmap.

- [ ] **Step 3: Add and observe the structural RED check**

The PowerShell check must reject production RTL containing:

```text
valid_rows_q
valid_rows_q[contribution_addr
```

Run:

```powershell
.\project_v1\scripts\check_l8_area_structure.ps1
```

Expected: FAIL because the current implementation still contains the bitmap.

- [ ] **Step 4: Commit the proof and RED gate**

```powershell
git add project_v1/sim/tb_sparse_mul_b128_l8.sv project_v1/scripts/check_l8_area_structure.ps1
git commit -m "test: prove L8 first-group partial coverage"
```

### Task 4: Remove the Partial Validity Bitmap

**Files:**
- Modify: `project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv`
- Modify: `project_v1/scripts/synth_sparse_mul_b128_l8.tcl`

**Interfaces:**
- Consumes: proved first-group full coverage and current `group_q`.
- Produces: direct first-group writes and later-group RMW without
  `valid_rows_q`.

- [ ] **Step 1: Pipeline the first-group flag**

Capture `group_q == 0` beside every staged contribution. For first-group
writes set:

```systemverilog
stage_write_data = stage_contribution_q;
```

For later groups retain:

```systemverilog
stage_write_data = stage_contribution_q ^
                   (stage_forward_q ? stage_forward_data_q :
                                      bank_raw_rdata_q);
```

- [ ] **Step 2: Delete bitmap logic**

Remove `valid_rows_q`, its reset/start clear, dynamic read, and
`stage_base_valid_q`. Keep same-address forwarding.

- [ ] **Step 3: Run structure and functional tests**

Run:

```powershell
.\project_v1\scripts\check_l8_area_structure.ps1
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
```

Expected: both pass with unchanged maximum cycles.

- [ ] **Step 4: Run OOC synthesis and tighten the gate**

Run:

```powershell
.\project_v1\scripts\synth_sparse_mul_b128_l8.ps1
```

Expected: strict LUT and FF reduction, unchanged 50 RAMB36E1 total, and zero
DSP/LUTRAM. Tighten the LUT limit to one above the new count.

- [ ] **Step 5: Commit**

```powershell
git add project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv project_v1/scripts/synth_sparse_mul_b128_l8.tcl
git commit -m "refactor: initialize L8 partial banks directly"
```

### Task 5: Unify Per-Bank Token Payload

**Files:**
- Modify: `project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv`
- Modify: `project_v1/scripts/check_l8_area_structure.ps1`
- Modify: `project_v1/scripts/synth_sparse_mul_b128_l8.tcl`

**Interfaces:**
- Consumes: fixed-neighbor selected next-state values.
- Produces: one registered payload record per bank plus narrow response
  metadata.

- [ ] **Step 1: Extend the structural RED gate**

Reject simultaneous declarations of both:

```text
req_low_logical_q
token_low_logical_q
```

Run the check and observe failure.

- [ ] **Step 2: Introduce one payload type**

Create a packed `token_payload_t` containing source/logical addresses, stream
count, fine shift, previous word, tail bits, and hop count. Store one
`payload_q[0:7]`. Keep separate valid/read-response bits but no second 128-bit
payload array.

- [ ] **Step 3: Reconnect read and no-read paths**

On a read issue, copy only the payload metadata required for the synchronous
response. On a no-read hop, advance `payload_q` to the fixed neighboring bank.
Use the same previous-word field for both response funneling and synthetic
tail contributions.

- [ ] **Step 4: Run all multiplier gates**

Run:

```powershell
.\project_v1\scripts\check_l8_area_structure.ps1
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
.\project_v1\scripts\synth_sparse_mul_b128_l8.ps1
```

Expected: structure and function pass, cycle maxima do not increase, and OOC
`u_dut` is below 15,000 adjusted LUTs or shows a strict reduction sufficient
to justify retaining the change.

- [ ] **Step 5: Commit**

```powershell
git add project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv project_v1/scripts/check_l8_area_structure.ps1 project_v1/scripts/synth_sparse_mul_b128_l8.tcl
git commit -m "refactor: unify L8 bank token payload"
```

### Task 6: Complete KEM and Formal Synthesis Gates

**Files:**
- Modify: `project_v1/README.md`

**Interfaces:**
- Consumes: accepted optimized multiplier.
- Produces: complete functional, cycle, resource, and documentation result.

- [ ] **Step 1: Run ten-case KEM regression**

```powershell
.\project_v1\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2
```

Expected: all normal and FO-reject cases pass without exceeding frozen maxima.

- [ ] **Step 2: Run formal top synthesis**

```powershell
.\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_top
```

Expected: `DSP48E1=0`, canonical vectors use 32 RAMB36E1, multiplier partials
use 16 RAMB36E1, and no large memory regresses to LUTRAM.

- [ ] **Step 3: Update README**

Record the final multiplier cycles, OOC and full-design multiplier LUT/FF/BRAM,
complete KEM cycles, commands, and the remaining area hot spots.

- [ ] **Step 4: Commit final integration**

```powershell
git add project_v1/README.md
git commit -m "docs: record L8 datapath area results"
```
