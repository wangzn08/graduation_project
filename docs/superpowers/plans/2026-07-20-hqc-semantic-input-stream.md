# HQC Semantic Input Stream Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace unused wide ciphertext ports and the raw BRAM write interface with semantic key and serialized-ciphertext streams.

**Architecture:** Stream the public-key vector `s` directly into `BANK_S`. Parse the exact 4,433-byte HQC-128 `cKEM = u || v || salt` stream with a fixed 56-bit carry, storing aligned `u/v` words in immutable BRAM banks and latching salt for decapsulation.

**Tech Stack:** SystemVerilog, ModelSim 2020.4, Vivado 2022.2, PowerShell, Tcl, Git.

## Global Constraints

- Modify only tracked `project_v1` RTL, tests, scripts, README, and this documentation; do not stage `project_v2/` or `output/`.
- Keep module name `hqc_kem_top`, `P=2`, device `xc7a200tfbg484-3`, and `start/busy/done` operation semantics.
- Remove production `u_in/v_in` and `wr_vec/wr_addr/wr_data/wr_en` ports.
- Preserve the BRAM-resident original ciphertext and exact C-reference behavior.
- Require post-synthesis Slice LUT below 12,000, `DSP48E1=0`, and LUTRAM=0.

---

### Task 1: Add RED Interface and Protocol Tests

**Files:**
- Modify: `project_v1/sim/tb_hqc_kem_area.sv`
- Modify: `project_v1/scripts/check_arch2_structure.ps1`

**Interfaces:**
- Consumes: existing C-generated `s/u/v/salt` word arrays.
- Produces: `send_key_word` and `send_ct_word` ready/valid tasks and exact `cKEM` packing.

- [ ] Replace testbench signals and DUT connections with `key_*` and `ct_*`.
- [ ] Add a key loader that sends 277 beats and asserts `key_last` on beat 276.
- [ ] Add a ciphertext loader that packs bytes from `u`, `v`, and `salt` into 555 beats and asserts `ct_last` on beat 554.
- [ ] Add structural rules rejecting production declarations of `u_in`, `v_in`, `wr_vec`, and `wr_addr`.
- [ ] Run `scripts/run_modelsim_project.ps1 -PVal 2` and verify compilation fails specifically because `hqc_kem_top` lacks the new stream ports.

### Task 2: Implement Semantic Stream Parsing

**Files:**
- Modify: `project_v1/src/rtl/top/hqc_kem_top.sv`

**Interfaces:**
- Consumes: `key_data/key_valid/key_ready/key_last` and `ct_data/ct_valid/ct_ready/ct_last`.
- Produces: sequential writes to `BANK_S`, `BANK_ORIG_U`, and `BANK_ORIG_V`, plus parsed salt.

- [ ] Remove the six obsolete input ports and add the eight stream handshake ports.
- [ ] Add key and ciphertext counters, `key_loaded/ct_loaded`, a 56-bit carry, and a 128-bit parsed-salt register.
- [ ] Give accepted ciphertext beats priority on the idle memory sequencer port.
- [ ] Store ciphertext beats 0..275 directly as `u`, store byte 2,208 as the final `u` word, then assemble 276 aligned `v` words from carry plus the next beat byte.
- [ ] Assemble the two salt words after the final `v` word and validate `last` positions.
- [ ] Gate ENCAPS and DECAPS dispatch on complete objects; use parsed salt for DECAPS and `salt_in` for ENCAPS.
- [ ] Run the structural gate and default ModelSim KEM regression; require both PASS.
- [ ] Commit RTL, testbench, structural gate, design, and plan as one interface change.

### Task 3: Run Full Functional and Synthesis Regression

**Files:**
- Verify: `project_v1/scripts/run_modelsim_keccak_stream.ps1`
- Verify: `project_v1/scripts/run_modelsim_idx_store.ps1`
- Verify: `project_v1/scripts/run_modelsim_multikem.ps1`
- Verify: `project_v1/scripts/run_vivado.ps1`

**Interfaces:**
- Consumes: the semantic stream implementation.
- Produces: module, KEM, FO-reject, synthesis, implementation, and resource evidence.

- [ ] Run Keccak and index-store module tests.
- [ ] Run ten C-generated KEM sets with ten FO-reject cases.
- [ ] Run fresh Vivado synthesis and implementation.
- [ ] Run `check_optimization_gate.ps1 -IgnoreCycles -RequireStrictLutReduction -MaxLut 12000`.
- [ ] Confirm DSP=0, LUTRAM=0, dense memory in BRAM, and no new critical warnings.

### Task 4: Document and Audit the Production Interface

**Files:**
- Modify: `project_v1/README.md`

**Interfaces:**
- Consumes: final stream protocol and fresh reports.
- Produces: user-facing integration instructions and final Git history.

- [ ] Replace the raw preload table with key-stream and exact serialized-ciphertext formats.
- [ ] Remove all claims that `u_in/v_in` remain compatible.
- [ ] Record fresh resource, timing, and cycle results.
- [ ] Re-run default ModelSim, structural, and optimization gates after documentation edits.
- [ ] Audit `git diff --check` and ensure `project_v2/` and `output/` remain unstaged.
- [ ] Commit the README and any report-gate updates without amending the functional commit.

