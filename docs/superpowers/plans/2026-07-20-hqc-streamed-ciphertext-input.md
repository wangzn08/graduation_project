# HQC Streamed Ciphertext Input Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove the wide decapsulation ciphertext selection trees and reduce the HQC-128 post-synthesis result from 19,246 LUT to below 12,000 LUT.

**Architecture:** Keep the `hqc_kem_top` port list but preload `s`, received `u`, and received `v` through the existing 64-bit idle write interface. Store received ciphertext directly in immutable BRAM banks, capture Hash-J tail bytes during preload, and start decapsulation without copying the flat ciphertext buses.

**Tech Stack:** SystemVerilog, ModelSim 2020.4, Vivado 2022.2, PowerShell, Tcl, Git.

## Global Constraints

- Modify only `project_v1`; leave `project_v2/` and `output/` untracked.
- Keep module name `hqc_kem_top`, its complete port list, `P=2`, and target `xc7a200tfbg484-3`.
- The area build does not consume flat `u_in` or `v_in`; no compatibility mux is allowed.
- Preserve bit-exact keygen, encaps, valid decaps, and FO reject results against the current C reference.
- Require `DSP48E1=0`, no LUTRAM, and no dense vector implemented in FFs.
- Require post-synthesis Slice LUT below 12,000 and `u_mem` below 2,000 LUT.
- BRAM usage may increase to 25 tiles. Cycle count is reported but not gated.

---

### Task 1: Add RED Protocol and Structural Tests

**Files:**
- Modify: `project_v1/sim/tb_hqc_kem_area.sv`
- Modify: `project_v1/scripts/check_arch2_structure.ps1`

**Interfaces:**
- Consumes: existing `wr_word(vec, addr, data)` task and C-generated `.mem` vectors.
- Produces: a testbench that preloads decapsulation `s/u/v` and poisons flat ciphertext inputs.

- [ ] **Step 1: Make the testbench use the approved stream protocol**

Before valid decapsulation, replace flat assignments with:

```systemverilog
u_in = '1;
v_in = '0;
for(i=0;i<NWORDS;i++) wr_word(2'd0,i[9:0],dse[i]);
for(i=0;i<NWORDS;i++) wr_word(2'd1,i[9:0],due[i]);
for(i=0;i<N1N2W;i++) wr_word(2'd2,i[9:0],dve[i]);
```

Before FO reject decapsulation, retain poison values and stream `dse`, `rdue`, and `rdve` with the same `wr_vec` mapping.

- [ ] **Step 2: Add structural rules for the forbidden muxes**

Append these rules to `$rules`:

```powershell
@{ Name = 'flat_u_dynamic_select'; Pattern = '\bu_in\s*\[[^\]]*\+\s*:' },
@{ Name = 'flat_v_dynamic_select'; Pattern = '\bv_in\s*\[[^\]]*\+\s*:' }
```

- [ ] **Step 3: Run the tests and verify RED**

Run:

```powershell
cd E:\code\hqc_vivado\project_v1
.\scripts\check_arch2_structure.ps1
.\scripts\run_modelsim_project.ps1 -PVal 2
```

Expected:

- Structure gate fails at `hqc_kem_top.sv` dynamic `u_in/v_in` selections.
- ModelSim fails valid decapsulation because current RTL overwrites streamed BRAM data with poisoned flat buses.

Do not commit the RED state.

### Task 2: Remove Flat Ciphertext Consumption

**Files:**
- Modify: `project_v1/src/rtl/top/hqc_kem_top.sv`
- Test: `project_v1/sim/tb_hqc_kem_area.sv`

**Interfaces:**
- Consumes: idle writes with `wr_vec=0/1/2` for `s/u/v`.
- Produces: immutable `BANK_ORIG_U/V` contents and captured `hj_u_tail/hj_v_tail`.

- [ ] **Step 1: Route external writes to immutable ciphertext banks**

Change the idle write mapping to:

```systemverilog
seq_bank = (wr_vec == 2'd0) ? BSW'(BANK_S) :
           (wr_vec == 2'd1) ? BSW'(BANK_ORIG_U) : BSW'(BANK_ORIG_V);
```

- [ ] **Step 2: Capture serialized tail bytes from streamed words**

In the main sequential process, outside the mode-state case, add:

```systemverilog
if (!busy && wr_en && wr_vec == 2'd1 && wr_addr == NWORDS-1)
    hj_u_tail <= wr_data[7:0];
if (!busy && wr_en && wr_vec == 2'd2 && wr_addr == N1N2W-1)
    hj_v_tail <= wr_data[63:56];
```

- [ ] **Step 3: Start decapsulation directly at Hash-H**

In the `DECAPS` dispatch branch:

```systemverilog
seq_sp_start <= 1'b1;
state        <= DS_HH_RUN;
```

Remove assignments to `hj_u_tail/hj_v_tail` from flat inputs.

- [ ] **Step 4: Delete copy states and dynamic selections**

Remove `DS_LOADU`, `DS_LOADOU`, and `DS_LOADOV` from `ks_t`, delete their
sequencer cases, and delete their main-FSM cases. Update comments to state that
all three decapsulation vectors are preloaded.

- [ ] **Step 5: Verify GREEN**

Run:

```powershell
.\scripts\check_arch2_structure.ps1
.\scripts\run_modelsim_project.ps1 -PVal 2
```

Expected: structural gate PASS and exactly three `SIM RESULT: ALL TESTS PASSED` signatures.

- [ ] **Step 6: Commit the protocol implementation**

```powershell
git add project_v1/sim/tb_hqc_kem_area.sv project_v1/scripts/check_arch2_structure.ps1 project_v1/src/rtl/top/hqc_kem_top.sv
git commit -m "perf: stream decapsulation ciphertext into BRAM"
```

### Task 3: Run Complete Functional Regression

**Files:**
- Test: `project_v1/scripts/run_modelsim_multikem.ps1`
- Test: `project_v1/scripts/run_modelsim_keccak_stream.ps1`
- Test: `project_v1/scripts/run_modelsim_idx_store.ps1`

**Interfaces:**
- Consumes: project-local C reference and streamed ciphertext testbench.
- Produces: ten valid KEM and ten FO reject pass records.

- [ ] **Step 1: Run module tests**

```powershell
.\scripts\run_modelsim_keccak_stream.ps1
.\scripts\run_modelsim_idx_store.ps1
```

Expected: `KECCAK STREAM EQUIV: 103/103 PASSED` and `IDX STORE: ALL TESTS PASSED`.

- [ ] **Step 2: Run ten C-generated KEM sets**

```powershell
.\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2
```

Expected: every case reports three normal passes and one FO reject pass; summary contains `STATUS=PASS` and `FO_REJECT_CASES=10`.

- [ ] **Step 3: Inspect poison coverage**

Confirm `u_in/v_in` stay poisoned through both valid and reject decapsulation and no test assigns golden ciphertext to them.

### Task 4: Synthesize and Enforce the 12k LUT Gate

**Files:**
- Modify: `project_v1/README.md`

**Interfaces:**
- Consumes: fresh non-incremental Vivado synthesis and implementation reports.
- Produces: LUT, BRAM, DSP, hierarchy, timing, and DRC evidence.

- [ ] **Step 1: Run Vivado synthesis and implementation**

```powershell
.\scripts\run_vivado.ps1
```

Expected: synthesis and implementation complete without unresolved modules, latches, or multiple drivers.

- [ ] **Step 2: Run strict resource gates**

```powershell
.\scripts\check_arch2_structure.ps1
.\scripts\check_optimization_gate.ps1 -IgnoreCycles `
    -RequireStrictLutReduction -MaxLut 12000
```

Expected: `STATUS=PASS`, `SLICE_LUTS < 12000`, and `DSP48_COUNT=0`.

- [ ] **Step 3: Verify hierarchy and RAM mapping**

Read `reports/post_synth_hierarchy.rpt` and `reports/post_synth_ram.rpt` and require:

- `u_mem < 2000 LUT`.
- No LUTRAM.
- Dense named banks and accumulators remain RAMB18E1/RAMB36E1.
- Total BRAM no greater than 25 tiles.

If the LUT threshold fails, do not relax it or update README. Use the fresh
hierarchy report to identify the next dominant logic and return to root-cause
analysis.

- [ ] **Step 4: Update documentation and commit evidence**

Update `project_v1/README.md` with the preload protocol, new resources, cycles,
10/50 MHz timing, and compatibility-only status of `u_in/v_in`.

```powershell
git add project_v1/README.md
git commit -m "docs: record streamed ciphertext area result"
```

### Task 5: Final Verification

**Files:**
- Verify: all files changed by Tasks 1-4.

- [ ] **Step 1: Re-run the complete acceptance set**

```powershell
.\scripts\run_modelsim_project.ps1 -PVal 2
.\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2
.\scripts\check_arch2_structure.ps1
.\scripts\check_optimization_gate.ps1 -IgnoreCycles `
    -RequireStrictLutReduction -MaxLut 12000
```

- [ ] **Step 2: Audit Git scope**

Require only intended `project_v1` and documentation changes; `project_v2/`
and `output/` remain untracked and unstaged.

- [ ] **Step 3: Commit any final documentation-only correction**

Do not amend functional commits. If no correction is needed, create no empty commit.
