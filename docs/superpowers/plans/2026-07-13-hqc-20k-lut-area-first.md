# HQC 20k LUT Area-First Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Reduce `hqc_kem_top` below 20,000 post-synthesis LUTs by folding the largest parallel data paths over multiple cycles.

**Architecture:** Replace the Reed-Muller FHT/argmax tree with BRAM-backed serial butterflies first, then fold Reed-Solomon field products, Keccak lanes, and sampler storage. Each replacement preserves the existing module interface and is accepted only after full C-vector regression and synthesis.

**Tech Stack:** SystemVerilog, ModelSim SE-64 2020.4, Vivado 2022.2, Artix-7 `xc7a200tfbg484-3`.

## Global Constraints

- Top remains `hqc_kem_top`; `P=2`; DSP48 count is zero.
- Golden vectors and public interface remain bit exact.
- Area is primary; stage latency may grow up to ten times its original value.
- Large retained state must infer BRAM rather than LUTRAM/FF storage.

---

### Task 1: Fold Reed-Muller decode

**Files:**
- Modify: `project_v1/src/rtl/codec/reed_muller_decode.sv`
- Test: `project_v1/scripts/run_modelsim_project.ps1`

**Interfaces:**
- Consumes the existing flat/streamed 384-bit RM block inputs.
- Produces unchanged `msg_flat`, `busy`, and `done` behavior, with longer internal latency only.

- [x] Write the serial FHT test expectation by retaining the complete KEM C-vector regression and recording its current all-pass output.
- [x] Replace 128 parallel Hadamard registers and the 255-node peak tree with mirrored BRAM banks, one serial butterfly, and one serial argmax comparator.
- [x] Run ModelSim and verify all three vector stages pass: `16870 / 27824 / 102744` cycles.
- [x] Run synthesis-only Vivado and require lower `u_rm` LUT utilization, no DSP, and BRAM inference: `u_rm=545` LUT, two `RAMB18E1`, DSP=0.
- [x] Commit the accepted replacement: `f5bd60b`.

### Task 2: Fold Reed-Solomon decode

**Files:**
- Modify: `project_v1/src/rtl/codec/reed_solomon_decode.sv`

- [ ] Replace parallel syndrome and Berlekamp GF products with a state-selected shared GF multiplier.
- [ ] Run ModelSim, synthesize, and accept only if C vectors pass and `u_rs` LUTs decline.

### Task 3: Fold Keccak permutation

**Files:**
- Modify: `project_v1/src/rtl/hash/keccak_f1600.sv`
- Modify: `project_v1/src/rtl/hash/hqc_sponge.sv` only for handshake latency alignment.

- [ ] Replace full-round 25-lane combinational logic with micro-stepped theta, rho/pi, chi, and iota stages.
- [ ] Verify all C vectors and reduce `u_sponge` LUT utilization.

### Task 4: Fold sampler scratch state

**Files:**
- Modify: `project_v1/src/rtl/sampler/hqc_sample2_core.sv`
- Modify: `project_v1/src/rtl/sampler/hqc_sample3_core.sv`

- [ ] Move serially accessed support arrays to BRAM and preserve candidate order.
- [ ] Verify all C vectors and synthesize.

### Task 5: Integrate and report

- [ ] Run full ModelSim, synthesis, and implementation.
- [ ] Record total/hierarchical LUT, FF, BRAM, DSP, and all three cycle counts in the project README.
