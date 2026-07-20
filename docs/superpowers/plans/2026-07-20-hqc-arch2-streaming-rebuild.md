# HQC Arch2 Streaming Rebuild Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild `project_v1` around narrow streaming interfaces and native BRAM ownership so HQC-128 remains bit-exact while reducing the current 44,308 LUT design toward 20,000 LUT.

**Architecture:** Replace wide state, index, message, and global-bank buses with command/ready-valid streams and synchronous addressed memories. Preserve the current C model, KEM protocol, HQC parameters, and top-level ports; use the existing RTL only as the functional oracle while each arch2 block is introduced behind a module-level equivalence test.

**Tech Stack:** SystemVerilog, Vivado 2022.2, ModelSim 2020.4, Xilinx XPM BRAM, PowerShell and Tcl automation, Git.

## Global Constraints

- Modify only `project_v1`; `project_v2/` and `output/` remain untracked read-only references.
- Keep `hqc_kem_top`, its ports, three `mode` values, and `start/busy/done` behavior unchanged.
- Fix HQC-128 parameters at `N=17669`, `P=2`, and target `xc7a200tfbg484-3`.
- The C generator and current passing RTL vectors are the only functional oracle; v2 output is never an oracle.
- Require `DSP48E1=0`, no latch, no unresolved module, and no large array implemented as FF/LUTRAM.
- During arch2 construction, cycle count is reported but not gated. Every accepted stage must pass module equivalence, full KEM ModelSim, and strict total-LUT reduction.
- Use additional BRAM when it removes LUT routing. Soft target is 40 BRAM tiles until the final placement audit.
- One architectural replacement per commit. Failed functional or area gates are reverted before the next task.

---

### Task 1: Freeze Arch2 Baseline and Add Structural Gates

**Files:**
- Create: `project_v1/scripts/check_arch2_structure.ps1`
- Modify: `project_v1/scripts/summarize_area.ps1`
- Modify: `project_v1/README.md`

**Interfaces:**
- Consumes: `reports/post_synth_hierarchy.rpt`, `reports/post_synth_utilization.rpt`, and project RTL.
- Produces: `reports/arch2_structure_gate.txt` with wide-interface and resource violations.

- [ ] **Step 1: Write the failing structural gate**

The script must fail while any production module declares a 1600-bit Keccak state port, sampler output wider than 64 bits, `hj_msg`, or dynamic `bank * BDEPTH` expression:

```powershell
$patterns = @(
  'input\s+logic\s+\[1599:0\]',
  'output\s+logic\s+\[1599:0\]',
  'MAX_W\*LOGN-1:0.*idx',
  '\bhj_msg\b',
  'bank.*\*.*BDEPTH'
)
```

- [ ] **Step 2: Run the gate and verify RED**

Run: `powershell -ExecutionPolicy Bypass -File scripts/check_arch2_structure.ps1`

Expected: FAIL listing `hqc_sponge.sv`, `hqc_sampler_idx.sv`, `hqc_kem_top.sv`, and `hqc_kem_mem.sv`.

- [ ] **Step 3: Record authoritative baseline**

Run `run_modelsim_project.ps1`, `run_vivado.ps1` with `HQC_SYNTH_ONLY=1`, and `summarize_area.ps1`. Record 44,308 LUT, 19,764 FF, 14 RAMB36, 2 RAMB18, DSP0, and cycles 88,319/182,225/384,826.

- [ ] **Step 4: Commit**

```powershell
git add project_v1/scripts/check_arch2_structure.ps1 project_v1/scripts/summarize_area.ps1 project_v1/README.md
git commit -m "test: freeze arch2 structural baseline"
```

### Task 2: Narrow Streaming Keccak Permutation

**Files:**
- Create: `project_v1/src/rtl/hash/hqc_keccak_stream_core.sv`
- Create: `project_v1/src/rtl/hash/hqc_keccak_state_ram.sv`
- Create: `project_v1/sim/tb_keccak_stream_equiv.sv`
- Create: `project_v1/scripts/run_modelsim_keccak_stream.ps1`

**Interfaces:**
- Consumes: 25 addressed 64-bit input lanes and a `start` pulse.
- Produces: addressed 64-bit output lanes and `busy/done`; no port wider than 64 bits.

```systemverilog
module hqc_keccak_stream_core (
  input logic clk, rst_n, load_we, start,
  input logic [4:0] load_addr, read_addr,
  input logic [63:0] load_data,
  output logic [63:0] read_data,
  output logic busy, done
);
```

- [ ] **Step 1: Write permutation equivalence test**

Load zero, two single-bit, and 100 deterministic random 1600-bit states in 25 cycles; compare all 25 output lanes against `keccak_f1600`.

- [ ] **Step 2: Run test and verify RED**

Run: `scripts/run_modelsim_keccak_stream.ps1`

Expected: compile failure because `hqc_keccak_stream_core` is missing.

- [ ] **Step 3: Implement 16-slice round engine**

Store 25 lanes in private state RAM, process four 16-bit z-slices per lane, and implement theta/rho-pi/chi/iota with a 16-bit datapath. State never leaves the module as a 1600-bit vector.

- [ ] **Step 4: Verify GREEN and synthesize leaf**

Expected: `KECCAK STREAM EQUIV: 103/103 PASSED`, DSP0, and leaf LUT below 6,000.

- [ ] **Step 5: Commit**

```powershell
git add project_v1/src/rtl/hash project_v1/sim/tb_keccak_stream_equiv.sv project_v1/scripts/run_modelsim_keccak_stream.ps1
git commit -m "perf: add narrow streaming Keccak core"
```

### Task 3: Replace Sponge With a Command Stream

**Files:**
- Create: `project_v1/src/rtl/hash/hqc_hash_stream.sv`
- Create: `project_v1/sim/tb_hash_stream_equiv.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_top.sv`
- Modify: `project_v1/sim/modelsim_filelist_kem_project.f`

**Interfaces:**
- Input: `cmd_valid/cmd_ready`, domain, byte length, `din_valid/din_ready`, and 32-bit data.
- Output: `dout_valid/dout_ready` and 32-bit data.

```systemverilog
input  logic cmd_valid, din_valid, dout_ready;
input  logic [2:0] cmd_domain;
input  logic [15:0] cmd_len_bytes;
input  logic [31:0] din_data;
output logic cmd_ready, din_ready, dout_valid;
output logic [31:0] dout_data;
```

- [ ] **Step 1: Add SHA3-256, SHA3-512, and SHAKE256 equivalence vectors**
- [ ] **Step 2: Verify RED before module exists**
- [ ] **Step 3: Implement absorb/pad/squeeze directly over the narrow Keccak state interface**
- [ ] **Step 4: Replace `hqc_sponge`; run hash tests and full KEM**
- [ ] **Step 5: Synthesize and accept only if total LUT falls by at least 7,000**
- [ ] **Step 6: Commit as `perf: replace wide sponge with hash stream`**

### Task 4: Unified Index BRAM and Sampler Consumers

**Files:**
- Create: `project_v1/src/rtl/sampler/hqc_idx_store.sv`
- Create: `project_v1/sim/tb_idx_store.sv`
- Modify: `project_v1/src/rtl/sampler/hqc_sampler_idx.sv`
- Modify: `project_v1/src/rtl/sampler/hqc_sample2_core.sv`
- Modify: `project_v1/src/rtl/sampler/hqc_sample3_core.sv`
- Modify: `project_v1/src/rtl/core/hqc_sparse_mul_p.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_top.sv`

**Interfaces:**

```systemverilog
input logic idx_we;
input logic [2:0] idx_wbank, idx_rbank;
input logic [6:0] idx_waddr, idx_raddr;
input logic [14:0] idx_wdata;
output logic [14:0] idx_rdata;
output logic idx_rvalid;
```

- [ ] **Step 1: Test three-bank synchronous read/write and read-first behavior**
- [ ] **Step 2: Verify RED**
- [ ] **Step 3: Store support1/support2 indices directly into BRAM**
- [ ] **Step 4: Add multiplier `S_IDX_REQ/S_IDX_WAIT` states and addressed reads**
- [ ] **Step 5: Add scatter request/wait states and remove all flat index buses**
- [ ] **Step 6: Run 100-seed sampler equivalence and full KEM**
- [ ] **Step 7: Accept only if sampler plus index store is below 2,000 LUT**
- [ ] **Step 8: Commit as `perf: move sparse indices into shared BRAM`**

### Task 5: Native Local Vector BRAM Pool

**Files:**
- Create: `project_v1/src/rtl/mem/hqc_vector_ram.sv`
- Create: `project_v1/src/rtl/mem/hqc_vector_pool.sv`
- Create: `project_v1/sim/tb_vector_pool.sv`
- Modify: `project_v1/src/rtl/mem/hqc_kem_mem.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_top.sv`

**Interfaces:**
- Each physical RAM has one fixed-width write port and one synchronous read port.
- Logical ownership changes only between operations; no runtime `bank*depth` address calculation.

- [ ] **Step 1: Test owner handoff and read-first behavior**
- [ ] **Step 2: Verify RED**
- [ ] **Step 3: Instantiate native-depth XPM RAMs with compile-time role mapping**
- [ ] **Step 4: Move accumulator to dedicated native P-bank RAMs**
- [ ] **Step 5: Remove packed memory and dynamic crossbars**
- [ ] **Step 6: Run full KEM and inspect `report_ram_utilization`**
- [ ] **Step 7: Accept only if memory hierarchy is below 3,000 LUT and all large arrays are BRAM**
- [ ] **Step 8: Commit as `perf: replace packed banks with native vector pool`**

### Task 6: Hash Descriptor Sequencer and Narrow Top

**Files:**
- Create: `project_v1/src/rtl/top/hqc_hash_msg_stream.sv`
- Create: `project_v1/src/rtl/top/hqc_kem_seq.sv`
- Create: `project_v1/sim/tb_hash_msg_stream.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_top.sv`

**Interfaces:**
- Descriptor fields: source kind, byte length, vector role, register selector, and terminal domain byte.
- Output: 32-bit ready/valid stream to `hqc_hash_stream`.

- [ ] **Step 1: Test Hash-I/G/H/J byte streams against current messages**
- [ ] **Step 2: Verify RED**
- [ ] **Step 3: Implement segmented register/vector streaming with cross-word byte carry**
- [ ] **Step 4: Move mode sequencing into `hqc_kem_seq` and delete `hj_msg`/wide dynamic selects**
- [ ] **Step 5: Run full KEM and structural gate**
- [ ] **Step 6: Accept only if top-local hierarchy is below 3,000 LUT**
- [ ] **Step 7: Commit as `perf: stream hash descriptors through narrow sequencer`**

### Task 7: Final Integration and Physical Verification

**Files:**
- Modify: `project_v1/scripts/check_optimization_gate.ps1`
- Modify: `project_v1/scripts/run_vivado.tcl`
- Modify: `project_v1/README.md`

**Interfaces:**
- Produces final ModelSim, synthesis, implementation, timing, DRC, RAM, and hierarchy reports.

- [ ] **Step 1: Run all module equivalence suites**
- [ ] **Step 2: Run at least ten C-generated KEM vector sets including FO reject**
- [ ] **Step 3: Run non-incremental synthesis and require LUT below 20,000, DSP0, and structural gate PASS**
- [ ] **Step 4: Run 10 MHz place-and-route and require WNS at least 0 and TNS 0**
- [ ] **Step 5: Generate a separate 50 MHz report without making it an area acceptance gate**
- [ ] **Step 6: Update README with final architecture, commands, resources, cycles, and constraints**
- [ ] **Step 7: Commit as `perf: finalize HQC arch2 low-area implementation`**

