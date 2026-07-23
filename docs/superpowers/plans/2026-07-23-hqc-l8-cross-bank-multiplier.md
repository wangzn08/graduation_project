# HQC-128 L=8 Cross-Bank Multiplier Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the production L=4 replicated-read sparse multiplier with a deterministic L=8 multiplier using one interleaved continuous operand cache and eight local partial-result banks.

**Architecture:** Build the bit-exact `A || A` operand stream once, distribute its 278 128-bit words across eight block-RAM banks, and inject eight monotonic read streams with conflict-free phase delays. Each source bank accumulates locally; a registered XOR merge writes the existing final result RAM.

**Tech Stack:** SystemVerilog, ModelSim SE 2020.4, Vivado 2022.2, PowerShell, official HQC C `gf2x` reference.

## Global Constraints

- Modify only `project_v1` and project documentation in the current isolated worktree.
- Keep `hqc_kem_top`, its ports, KEM mode behavior, and serialized key/ciphertext streams unchanged.
- Keep the official project-local C model as the only functional oracle.
- Keep `N=17669`, 128-bit dense words, weights 66/75, and `P=2`.
- Keep `DSP48E1=0`.
- Do not add complete dense-operand copies per multiplier read port.
- Do not add an arbitrary dynamic 128-bit bank-to-lane crossbar.
- Additional BRAM is accepted for this latency-first iteration.

---

### Task 1: Continuous Banked Operand Cache

**Files:**
- Create: `project_v1/src/rtl/mem/hqc_mul_operand_banked8.sv`
- Create: `project_v1/sim/tb_mul_operand_banked8.sv`
- Create: `project_v1/scripts/run_modelsim_mul_operand_banked8.ps1`

**Interfaces:**
- Consumes: sequential `139 x 128-bit` source words through `src_re/src_addr/src_rdata/src_rvalid`.
- Produces: `prepare_done` and eight static synchronous bank read ports `bank_re[8]`, `bank_row[8]`, `bank_rdata[8]`, `bank_rvalid[8]`.

- [ ] **Step 1: Write the failing cache test**

The test loads zero, one-hot, all-one, alternating, and 100 random legal dense
vectors. It starts preparation, reconstructs all 278 extended words through
the eight bank ports, and checks:

```systemverilog
expected_bit = (extended_bit < 2*N) ?
               src_mem[(extended_bit % N)/128][(extended_bit % N)%128] :
               1'b0;
```

It also rejects any cycle with two requests to one bank and requires
`prepare_done` within 285 cycles.

- [ ] **Step 2: Run the cache test and verify RED**

Run:

```powershell
& .\project_v1\scripts\run_modelsim_mul_operand_banked8.ps1
```

Expected: compile failure because `hqc_mul_operand_banked8` does not exist.

- [ ] **Step 3: Implement the cache**

Use eight `(* ram_style = "block" *) logic [127:0] bank[0:34]` arrays. The
prepare FSM performs:

```text
pass 0: write source words 0..137 to extended addresses 0..137;
        retain source word 138[4:0]
pass 1: for r=0..138 write
        ext[138+r] = {source[r][122:0], previous_source[127:123]}
sentinel: ext[277] = 0
```

Writes use `bank=ext_addr[2:0]`, `row=ext_addr[8:3]`.

- [ ] **Step 4: Run the cache test and verify GREEN**

Expected: `MUL OPERAND BANKED8 TEST: PASSED (104 cases)`.

- [ ] **Step 5: Commit**

```powershell
git add project_v1/src/rtl/mem/hqc_mul_operand_banked8.sv `
        project_v1/sim/tb_mul_operand_banked8.sv `
        project_v1/scripts/run_modelsim_mul_operand_banked8.ps1
git commit -m "feat: add banked circular multiplier operand"
```

### Task 2: Eight-Bank Index Store

**Files:**
- Create: `project_v1/src/rtl/mem/hqc_mul_idx_store8.sv`
- Create: `project_v1/sim/tb_mul_idx_store8.sv`
- Create: `project_v1/scripts/run_modelsim_mul_idx_store8.ps1`

**Interfaces:**
- Consumes: four independent sampler-copy writes.
- Produces: eight synchronous reads, one for each `index mod 8` bank.

- [ ] **Step 1: Write and run the failing index-store test**

Write 75 unique values in four-wide batches, then read groups 0 through 9 and
verify bank `l` returns index `8*group+l`, with inactive entries returning zero.

Expected RED: missing module.

- [ ] **Step 2: Implement eight residue banks**

Use eight 10-deep distributed arrays. Decode each write address to exactly one
bank and use the quotient as the row. Assert that no two accepted writes target
the same bank in one cycle.

- [ ] **Step 3: Verify and commit**

Expected: `MUL INDEX STORE8 TEST: PASSED`.

```powershell
git add project_v1/src/rtl/mem/hqc_mul_idx_store8.sv `
        project_v1/sim/tb_mul_idx_store8.sv `
        project_v1/scripts/run_modelsim_mul_idx_store8.ps1
git commit -m "feat: add eight-bank multiplier index store"
```

### Task 3: L=8 Cross-Bank Multiplier Core

**Files:**
- Create: `project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv`
- Create: `project_v1/sim/tb_sparse_mul_b128_l8.sv`
- Create: `project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1`
- Create: `project_v1/sim/check_sparse_mul_b128_l8.c`

**Interfaces:**
- Consumes: eight static index-bank responses and eight static operand-bank responses.
- Produces: one sequential 139-word final-result write stream and `busy/done`.

- [ ] **Step 1: Port the independent oracle test and add collision cases**

Keep the existing bit-level schoolbook oracle and 118 cases. Add sets where all
indices have equal original word-bank residues and sets covering the doubled
stream sentinel.

Require:

```systemverilog
assert ($onehot0(bank_re));
assert (weight75_cycles < 1650);
```

The one-hot check applies independently to each bank request; all eight banks
may be active together.

- [ ] **Step 2: Run and verify RED**

Expected: missing `hqc_sparse_mul_b128_l8`.

- [ ] **Step 3: Implement group injection and local accumulation**

For group lane `l`:

```systemverilog
bit_pos   = (idx == 0) ? 0 : N-idx;
base_word = bit_pos >> 7;
fine      = bit_pos[6:0];
delay     = (base_word[2:0] - l) & 3'b111;
```

Inject at `delay`, issue 140 monotonic reads, form each 128-bit window from the
previous and current words, and write the contribution into the local
partial-result RAM for the physical source bank. The first group writes
directly; later groups use synchronous RMW plus same-address forwarding.

- [ ] **Step 4: Implement the merge**

Read address 0 through 138 from all eight partial banks. Register the XOR tree
in two stages and write the masked final word through the existing accumulator
write interface.

- [ ] **Step 5: Run ModelSim and official C checks**

Expected:

```text
SPARSE MUL B128 L8 TEST: PASSED
OFFICIAL C SPARSE MUL L8 CHECK: PASSED
weight=75 cycles<1650
```

- [ ] **Step 6: Commit**

```powershell
git add project_v1/src/rtl/core/hqc_sparse_mul_b128_l8.sv `
        project_v1/sim/tb_sparse_mul_b128_l8.sv `
        project_v1/sim/check_sparse_mul_b128_l8.c `
        project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1
git commit -m "feat: add L8 cross-bank sparse multiplier"
```

### Task 4: Production Integration

**Files:**
- Modify: `project_v1/src/rtl/mem/hqc_kem_mem128.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_seq_fast.sv`
- Modify: `project_v1/sim/modelsim_filelist_kem_project.f`
- Modify: `project_v1/sim/tb_kem_mem128.sv`
- Modify: `project_v1/scripts/run_modelsim_kem_mem128.ps1`

**Interfaces:**
- Replaces: four arbitrary multiplier source ports and three operand images.
- Produces: eight fixed cache-bank ports and the unchanged `mul_prepare/mul_ready` handshake.

- [ ] **Step 1: Change the memory test first**

Require one continuous banked cache, no `g_mul_image` hierarchy, preparation
within 285 cycles, and bit-exact reconstruction of `A || A`.

- [ ] **Step 2: Run and verify RED**

Expected: old memory still exposes four read images.

- [ ] **Step 3: Integrate cache, index store, and L8 core**

Remove `g_mul_image`, route selected slot reads into the cache prepare FSM,
replace four index RAMs with `hqc_mul_idx_store8`, and instantiate
`hqc_sparse_mul_b128_l8`.

- [ ] **Step 4: Run focused KEM tests**

```powershell
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
& .\project_v1\scripts\run_modelsim_kem_fast_keygen.ps1
& .\project_v1\scripts\run_modelsim_kem_fast_encaps.ps1
& .\project_v1\scripts\run_modelsim_kem_fast_decaps.ps1
```

All outputs must match C vectors and all three cycle counts must decrease.

- [ ] **Step 5: Run the ten-case KEM regression**

```powershell
& .\project_v1\scripts\run_modelsim_multikem.ps1
```

Expected: ten normal and ten FO-reject cases pass.

- [ ] **Step 6: Commit**

```powershell
git add project_v1/src/rtl/mem/hqc_kem_mem128.sv `
        project_v1/src/rtl/top/hqc_kem_seq_fast.sv `
        project_v1/sim/modelsim_filelist_kem_project.f `
        project_v1/sim/tb_kem_mem128.sv
git commit -m "perf: integrate L8 cross-bank multiplier"
```

### Task 5: Vivado Structural and Timing Gate

**Files:**
- Create: `project_v1/scripts/synth_sparse_mul_b128_l8.tcl`
- Create: `project_v1/scripts/synth_sparse_mul_b128_l8.ps1`
- Modify: `project_v1/scripts/check_paper_beating_gate.ps1`
- Modify: `project_v1/README.md`

**Interfaces:**
- Consumes: integrated project RTL and simulation cycle summary.
- Produces: multiplier OOC reports and full post-route resource/timing reports.

- [ ] **Step 1: Add structural assertions**

Fail synthesis when:

- any DSP exists;
- a complete operand is replicated per lane;
- any large operand/partial array maps to LUTRAM or FF;
- the expected eight operand banks or eight partial-result banks are absent.

- [ ] **Step 2: Run OOC synthesis**

```powershell
& .\project_v1\scripts\synth_sparse_mul_b128_l8.ps1
```

Record LUT, FF, RAMB18, RAMB36, and 150 MHz WNS.

- [ ] **Step 3: Run full synthesis and implementation**

```powershell
& .\project_v1\scripts\run_vivado.ps1
```

Record post-route resources and timing. A timing miss is reported honestly and
becomes the input to the next pipelining iteration; it does not permit changing
golden vectors or restoring operand replication.

- [ ] **Step 4: Update documentation and commit**

Document old/new prepare cycles, multiply cycles, KEM cycles, LUT, FF, BRAM,
DSP, WNS, and the reason for the BRAM increase.

```powershell
git add project_v1/scripts/synth_sparse_mul_b128_l8.tcl `
        project_v1/scripts/synth_sparse_mul_b128_l8.ps1 `
        project_v1/scripts/check_paper_beating_gate.ps1 `
        project_v1/README.md
git commit -m "docs: report L8 cross-bank multiplier results"
```
