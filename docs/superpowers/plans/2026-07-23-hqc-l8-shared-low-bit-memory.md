# HQC-128 L=8 Shared Low-Bit Memory Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove the materialized 278-word `A || A` operand cache and run the
L=8 sparse multiplier directly from one canonical 139-word low-bit-interleaved
copy of each lifecycle vector.

**Architecture:** Store all seven vector slots in eight physical true-dual-port
RAM banks with `bank=word_addr[2:0]` and `row=slot*18+(word_addr>>3)`. The
multiplier reads the eight banks through fixed ports and generates the
word-aligned `A || A` stream transiently while its token moves through fixed
neighbor stages; the word-138 to word-0 wrap traverses five bank stages without
a memory request.

**Tech Stack:** SystemVerilog, ModelSim SE-64 2020.4, Vivado 2022.2,
PowerShell, Tcl, official project-local HQC C model.

## Global Constraints

- Modify only `project_v1` and project documentation in the current worktree.
- Keep `hqc_kem_top`, `P=2`, HQC-128 constants, stream formats, and
  `start/busy/done` behavior unchanged.
- Store each lifecycle vector exactly once; no `hqc_mul_operand_banked8`
  instance and no 278-word transformed RAM are allowed.
- Dense words remain 128 bits; canonical vector length remains 139 words.
- Multiplier bank ports are fixed bank-to-engine connections; no 8x8
  128-bit bank-to-lane crossbar is allowed.
- `DSP48E1=0`.
- All canonical vector banks and multiplier partial-result arrays must infer
  block RAM.
- Module and complete KEM results must remain bit-exact with the official C
  model.
- Do not touch the untracked `tmp/` directory.

---

### Task 1: Structural Rejection Test

**Files:**
- Create: `project_v1/scripts/check_l8_shared_storage.ps1`
- Modify: `project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1`

**Interfaces:**
- Consumes: production setup script, KEM memory RTL, and L=8 multiplier RTL.
- Produces: a command that exits nonzero if a derived operand cache or
  extended operand address remains.

- [ ] **Step 1: Write the failing structural test**

Create a PowerShell check containing:

```powershell
$forbidden = Select-String -Path `
    $memRtl,$setupTcl,$provenance `
    -Pattern 'hqc_mul_operand_banked8|g_mul_image|278-word|EXT_WORDS'
if ($forbidden) {
    throw 'Materialized or replicated multiplier operand storage remains'
}

$extendedAddress = Select-String -Path $mulRtl `
    -Pattern 'selected_ext_addr|req_ext_addr|src_row.*\[8:3\]'
if ($extendedAddress) {
    throw 'Multiplier still addresses the materialized extended stream'
}
```

Call this script at the start of
`run_modelsim_sparse_mul_b128_l8.ps1`.

- [ ] **Step 2: Run the test and verify RED**

Run:

```powershell
.\project_v1\scripts\check_l8_shared_storage.ps1
```

Expected: FAIL naming `hqc_mul_operand_banked8` and extended-address signals.

- [ ] **Step 3: Commit the failing test**

```powershell
git add project_v1/scripts/check_l8_shared_storage.ps1 `
        project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1
git commit -m "test: reject materialized L8 operand cache"
```

---

### Task 2: Canonical Eight-Bank Vector Store

**Files:**
- Create: `project_v1/src/rtl/mem/hqc_vec128_interleaved8.sv`
- Create: `project_v1/sim/tb_vec128_interleaved8.sv`
- Create: `project_v1/scripts/run_modelsim_vec128_interleaved8.ps1`

**Interfaces:**
- Consumes: seven `vec_slot_e` values and 139-word scalar vectors.
- Produces: one scalar read/write port, one auxiliary scalar read port, and
  eight fixed multiplier read ports.

- [ ] **Step 1: Write the failing module test**

The testbench must load deterministic data into all seven slots:

```systemverilog
expected[slot][word] = {
    32'(slot), 32'(word), 32'(slot ^ word), 32'(slot + word)
};
```

It must then:

```systemverilog
// Scalar A and B reads may target different banks in the same cycle.
scalar_re = 1'b1;
scalar_slot = SLOT1;
scalar_addr = 8'd17;
aux_re = 1'b1;
aux_slot = SLOT4;
aux_addr = 8'd93;

// One multiplier cycle reads one row from every fixed bank.
mul_re = 8'hff;
mul_slot = SLOT5;
for (int bank = 0; bank < 8; bank++)
    mul_row[bank] = 6'd7;
```

Compare all responses against `expected[slot][8*row+bank]`. Also verify that
word 138 is masked for every slot except SLOT2.

- [ ] **Step 2: Run the module test and verify RED**

Run:

```powershell
.\project_v1\scripts\run_modelsim_vec128_interleaved8.ps1
```

Expected: compile failure because `hqc_vec128_interleaved8` does not exist.

- [ ] **Step 3: Implement the canonical store**

Use exactly eight arrays:

```systemverilog
localparam int SLOT_ROWS = 18;
localparam int PHYS_ROWS = 7*SLOT_ROWS;

for (genvar bank = 0; bank < 8; bank++) begin : g_bank
    (* ram_style = "block" *)
    logic [127:0] mem [0:PHYS_ROWS-1];

    always_ff @(posedge clk) begin
        if (scalar_we && scalar_bank == bank)
            mem[scalar_phys_row] <= scalar_masked_wdata;
        if (scalar_re && scalar_bank == bank)
            scalar_bank_rdata[bank] <= mem[scalar_phys_row];
        if (port_b_re[bank])
            port_b_rdata[bank] <= mem[port_b_phys_row[bank]];
    end
end
```

Decode addresses with:

```systemverilog
scalar_bank = scalar_addr[2:0];
scalar_phys_row = scalar_slot*SLOT_ROWS + scalar_addr[7:3];
port_b_phys_row[bank] = selected_slot*SLOT_ROWS + selected_row[bank];
```

Port B selects auxiliary scalar traffic or multiplier traffic before the
per-bank RAM address, never after RAM data.

- [ ] **Step 4: Run the test and verify GREEN**

Run:

```powershell
.\project_v1\scripts\run_modelsim_vec128_interleaved8.ps1
```

Expected: `VEC128 INTERLEAVED8 TEST: PASSED`.

- [ ] **Step 5: Commit**

```powershell
git add project_v1/src/rtl/mem/hqc_vec128_interleaved8.sv `
        project_v1/sim/tb_vec128_interleaved8.sv `
        project_v1/scripts/run_modelsim_vec128_interleaved8.ps1
git commit -m "feat: add canonical low-bit vector memory"
```

---

### Task 3: Replace the KEM Operand Cache

**Files:**
- Modify: `project_v1/src/rtl/mem/hqc_kem_mem128.sv`
- Modify: `project_v1/sim/tb_kem_mem128.sv`
- Modify: `project_v1/scripts/run_modelsim_kem_mem128.ps1`

**Interfaces:**
- Consumes: the existing KEM owner, slot, scalar, compare/result, and
  multiplier interfaces.
- Produces: the same external interface with `mul_ready` asserted without a
  vector scan.

- [ ] **Step 1: Extend the memory test and verify RED**

Add these requirements to `tb_kem_mem128.sv`:

```systemverilog
mul_slot = SLOT4;
mul_prepare = 1'b1;
@(posedge clk);
mul_prepare = 1'b0;
repeat (2) @(posedge clk);
assert (mul_ready) else $fatal("direct banked operand was not ready");
```

Read all eight banks and compare directly with the words previously written
to SLOT4. Count cycles from prepare to ready and fail above two cycles.

Run:

```powershell
.\project_v1\scripts\run_modelsim_kem_mem128.ps1
```

Expected: FAIL because the old cache needs approximately 285 cycles.

- [ ] **Step 2: Replace seven independent slot RAMs and the cache**

Instantiate one `hqc_vec128_interleaved8`. Map:

```systemverilog
scalar port A = sequencer read/write
auxiliary port B = result read or compare read
multiplier port B = mul_bank_re when owner == OWN_MUL
```

Remove `cache_busy`, `cache_src_*`, `cache_slot_q`, and
`hqc_mul_operand_banked8`. Latch `mul_slot` on `mul_prepare` and assert
`mul_ready` on the following cycle if `slot_loaded[mul_slot]` is set.

- [ ] **Step 3: Run memory regression and verify GREEN**

Run:

```powershell
.\project_v1\scripts\run_modelsim_kem_mem128.ps1
```

Expected: `KEM MEM128 TEST: PASSED`, with prepare latency at most two cycles.

- [ ] **Step 4: Commit**

```powershell
git add project_v1/src/rtl/mem/hqc_kem_mem128.sv `
        project_v1/sim/tb_kem_mem128.sv `
        project_v1/scripts/run_modelsim_kem_mem128.ps1
git commit -m "refactor: use canonical banked KEM vectors"
```

---

### Task 4: Direct Original-Word Token Stream

**Files:**
- Modify: `project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv`
- Modify: `project_v1/sim/tb_sparse_mul_b128_l8.sv`

**Interfaces:**
- Consumes: eight original-word bank responses from
  `hqc_vec128_interleaved8`.
- Produces: the unchanged merged 139-word multiplication result.

- [ ] **Step 1: Change the test source to canonical words and verify RED**

Remove `hqc_mul_operand_banked8` from the testbench. Store only 139 source
words using:

```systemverilog
source_bank[word[2:0]][word >> 3] = source_word[word];
```

For every request, assert:

```systemverilog
assert (requested_word <= 8'd138);
assert (requested_word[2:0] == requested_bank);
```

Keep all 120 bit-level and official-C comparisons.

Run:

```powershell
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
```

Expected: FAIL because the current core requests rows from the 278-word
extended stream.

- [ ] **Step 2: Implement transient logical-word generation**

Replace extended-cache addresses with token fields:

```systemverilog
logic [7:0] source_word;
logic [8:0] logical_word;
logic [2:0] wrap_hops;
logic [4:0] tail5;
logic [4:0] previous_top5;
logic [127:0] previous_logical_word;
```

Generate logical words as follows:

```systemverilog
if (logical_word < 138)
    logical_data = source_data;
else if (logical_word == 138)
    logical_data = {source_data[122:0], tail5};
else if (logical_word < 276)
    logical_data = {source_data[122:0], previous_top5};
else if (logical_word == 276)
    logical_data = {118'b0, source_data[4:0], previous_top5};
else
    logical_data = '0;
```

At source word 138, capture `tail5`, then forward the token through banks
3, 4, 5, 6, and 7 without `src_re`. Resume with source word 0 in bank 0.
All token state moves only to `(bank+1) mod 8`.

- [ ] **Step 3: Verify the multiplier**

Run:

```powershell
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
```

Expected:

```text
SPARSE MUL B128 L8 TEST: PASSED (120 cases)
OFFICIAL C SPARSE MUL L8 CHECK: PASSED (120 cases)
```

Weight-75 maximum must remain below 1,700 cycles.

- [ ] **Step 4: Commit**

```powershell
git add project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv `
        project_v1/sim/tb_sparse_mul_b128_l8.sv
git commit -m "refactor: stream L8 multiply from original words"
```

---

### Task 5: Production Source Integration

**Files:**
- Modify: `project_v1/sim/modelsim_filelist_kem_project.f`
- Modify: `project_v1/scripts/setup_project.tcl`
- Modify: `project_v1/scripts/check_vivado_source_provenance.ps1`
- Modify: `project_v1/scripts/synth_sparse_mul_b128_l8.tcl`
- Delete: `project_v1/src/rtl/mem/hqc_mul_operand_banked8.sv`
- Delete: `project_v1/sim/tb_mul_operand_banked8.sv`
- Delete: `project_v1/scripts/run_modelsim_mul_operand_banked8.ps1`

**Interfaces:**
- Consumes: canonical interleaved vector memory and direct-word L=8 core.
- Produces: production ModelSim and Vivado source lists with no derived cache.

- [ ] **Step 1: Update source lists**

Replace:

```text
src/rtl/mem/hqc_mul_operand_banked8.sv
```

with:

```text
src/rtl/mem/hqc_vec128_interleaved8.sv
```

Keep the explicit package-first compile order.

- [ ] **Step 2: Tighten OOC structural checks**

The synthesis Tcl must fail if:

```tcl
[llength [get_cells -quiet -hierarchical -filter {NAME =~ *u_mul_operand*}]] != 0
[llength [get_cells -quiet -hierarchical -filter {NAME =~ *g_mul_image*}]] != 0
[llength [get_cells -quiet -hierarchical -filter {REF_NAME =~ DSP48*}]] != 0
```

It must find BRAM descendants under all eight canonical `g_bank[*]`
instances and all eight `g_partial_bank[*]` instances.

- [ ] **Step 3: Run structural and provenance gates**

Run:

```powershell
.\project_v1\scripts\check_l8_shared_storage.ps1
.\project_v1\scripts\check_vivado_source_provenance.ps1 -ExpectedTop hqc_kem_top
```

Expected: both PASS; production fast-source count remains explicit in the
provenance manifest.

- [ ] **Step 4: Commit**

```powershell
git add project_v1/sim/modelsim_filelist_kem_project.f `
        project_v1/scripts/setup_project.tcl `
        project_v1/scripts/check_vivado_source_provenance.ps1 `
        project_v1/scripts/synth_sparse_mul_b128_l8.tcl `
        project_v1/src/rtl/mem/hqc_vec128_interleaved8.sv
git add -u project_v1/src/rtl/mem project_v1/sim project_v1/scripts
git commit -m "build: enforce shared low-bit multiplier storage"
```

---

### Task 6: Complete Functional Regression

**Files:**
- Modify only if a genuine RTL defect is exposed by the tests.

**Interfaces:**
- Consumes: project-local official C vectors.
- Produces: module, KeyGen, Encaps, Decaps, and FO-reject evidence.

- [ ] **Step 1: Run leaf tests**

Run:

```powershell
.\project_v1\scripts\run_modelsim_vec128_interleaved8.ps1
.\project_v1\scripts\run_modelsim_kem_mem128.ps1
.\project_v1\scripts\run_modelsim_sparse_mul_b128_l8.ps1
```

Expected: all three PASS.

- [ ] **Step 2: Run ten complete KEM vector sets**

Run:

```powershell
.\project_v1\scripts\run_modelsim_multikem.ps1
```

Expected: ten cases pass KeyGen, Encaps, valid Decaps, and the ten distinct
FO-reject mutations. Record the maximum cycle count for each flow.

- [ ] **Step 3: Commit any isolated regression fix**

Stage only files changed to fix a reproduced failure, then commit:

```powershell
git commit -m "fix: preserve KEM behavior with shared banked memory"
```

Skip this commit if no defect is found.

---

### Task 7: Vivado BRAM and Timing Acceptance

**Files:**
- Modify: `project_v1/scripts/synth_sparse_mul_b128_l8.tcl`
- Modify: `project_v1/README.md`

**Interfaces:**
- Consumes: the final production source set.
- Produces: OOC structural report and full post-route resource/timing reports.

- [ ] **Step 1: Run L=8 OOC synthesis**

Run:

```powershell
.\project_v1\scripts\synth_sparse_mul_b128_l8.ps1
```

Expected:

- `LOGICAL_OPERAND_COPIES=1`
- `MATERIALIZED_A_CONCAT_A=0`
- `CANONICAL_VECTOR_BANKS=8`
- `PARTIAL_RESULT_BANKS=8`
- `DSP48_COUNT=0`

- [ ] **Step 2: Run full Vivado implementation**

Run:

```powershell
.\project_v1\scripts\run_vivado.ps1
```

Expected: synthesis and implementation complete with zero blocking DRC,
zero DSP, and every canonical/partial bank mapped to RAMB primitives.

- [ ] **Step 3: Update the README with measured results**

Record:

- exact KeyGen, Encaps, valid Decaps, and FO-reject maximum cycles;
- Slice LUT and Slice Registers;
- RAMB36E1, RAMB18E1, and BRAM tile count;
- `DSP48E1=0`;
- 150 MHz WNS/TNS/WHS;
- the removal of prepare scanning and materialized `A || A`.

- [ ] **Step 4: Run final verification**

Run:

```powershell
git diff --check
.\project_v1\scripts\check_l8_shared_storage.ps1
.\project_v1\scripts\run_modelsim_multikem.ps1
.\project_v1\scripts\synth_sparse_mul_b128_l8.ps1
```

Expected: every command exits zero.

- [ ] **Step 5: Commit**

```powershell
git add project_v1/README.md `
        project_v1/scripts/synth_sparse_mul_b128_l8.tcl
git commit -m "docs: report shared low-bit L8 results"
```

