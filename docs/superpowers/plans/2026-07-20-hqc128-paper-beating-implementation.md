# HQC-128 Paper-Beating Architecture Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a current-standard, single-parameter HQC-128 RTL accelerator that first beats the reference paper's HQC-128 latency on `xc7a200tfbg484-3` without DSPs, then reduce the frozen fast architecture below 20,000 Slice LUTs.

**Architecture:** Keep the existing 64-bit semantic top-level streams and convert data to seven lifetime-managed `139 x 128` BRAM vector slots. Replace the area-first engines with a 24-cycle Keccak permutation, streaming sponge, bounded-parallel sampler and codec, the paper's `B=128` word-wise shift-and-add multiplier with `l=4` index lanes and immediate cyclic reduction, and a static HQC-128 descriptor sequencer. Keep the validated 9,848-LUT implementation available until the fast core passes module, KEM, synthesis, and route gates.

**Tech Stack:** SystemVerilog, ModelSim at `E:\modelsim\win64`, C11/GCC official HQC reference, Vivado 2022.2 Tcl/PowerShell automation, target `xc7a200tfbg484-3`.

## Global Constraints

- Modify only `project_v1` and repository documentation; do not modify `clean_rtl` or `project_v2`.
- Pin the golden algorithm to official HQC revision `161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d` and the 2025-08-22 specification.
- Use the official HQC-128 RS generator coefficient `89`; do not reproduce the paper's transitional coefficient `9`.
- Keep `hqc_kem_top`, its ports, `mode`, formats, and `start/busy/done` protocol unchanged.
- Keep the 64-bit key and serialized `cKEM = u || v || salt` ready/valid streams and current malformed-`last` behavior unchanged.
- Fix HQC-128, `N=17669`, `P=2`, and target `xc7a200tfbg484-3`.
- Keep 64-bit bulk data only at the public stream boundary. All retained core
  memories, inter-module bulk payloads, polynomial words, and codec codeword
  transfers use 128-bit words. Native RS/RM symbols remain 8-bit values inside
  their local GF(256) and codeword logic.
- Phase A requires functional equivalence, the cycle/latency targets, 150 MHz timing, `DSP48E1=0`, block-RAM mapping for every large retained array, and the structural wide-mux gate. Slice LUT and BRAM totals are measured but do not reject Phase A.
- Phase B starts only from the frozen Phase A performance commit and requires post-synthesis Slice LUT `< 20,000` and BRAM tile equivalent `<= 28` in the same integrated build without worsening any Phase A result.
- Constrain the implementation to `6.667 ns`; require post-route `WNS >= 0 ns` and `TNS = 0 ns`.
- Require cycles `< 5,850` keygen, `< 12,300` encaps, and `< 19,200` decaps from accepted `start` through `done`.
- Require measured latency `< 39 us`, `< 82 us`, and `< 128 us` at the achieved post-route frequency.
- Never change a golden vector to accommodate an RTL mismatch.
- Keep large retained arrays in RAMB18/RAMB36 and prohibit asynchronous reset on BRAM address/control registers.
- End every task with its listed regression and a separate git commit. Do not stack a failing task onto later work.

## File Structure

New files have one responsibility each:

- `project_v1/golden/hqc_c_ref/`: vendored, pinned official HQC C oracle used only by project-local generators.
- `project_v1/golden/OFFICIAL_REVISION`: pinned commit and source hash manifest.
- `project_v1/scripts/audit_official_model.ps1`: verifies the vendored oracle and local vector generator.
- `project_v1/scripts/check_paper_beating_gate.ps1`: enforces function, cycle, LUT, BRAM, DSP, and route timing gates.
- `project_v1/tools/gen_module_vectors.c`: emits Keccak, sponge, sampler, multiplier, RM, and RS module vectors from the official C oracle.
- `project_v1/src/rtl/hash/hqc_keccak_round.sv`: one combinational Keccak-f[1600] round.
- `project_v1/src/rtl/hash/hqc_keccak_f1600_fast.sv`: 25-lane state and 24-round controller.
- `project_v1/src/rtl/hash/hqc_sponge_fast.sv`: streaming absorb, padding, permutation, and squeeze.
- `project_v1/src/rtl/sampler/hqc_sampler_fast.sv`: SUPPORT1/SUPPORT2 candidate pipeline and index compare bank.
- `project_v1/src/rtl/mem/hqc_vec128_bram.sv`: one 139x128 simple-dual-port vector slot.
- `project_v1/src/rtl/mem/hqc_kem_mem128.sv`: seven-slot ownership, paper-style 128-bit multiplier read views, and static arbitration.
- `project_v1/src/rtl/mem/hqc_stream64_pack128.sv`: semantic-stream 64-to-128 packing and field-boundary handling.
- `project_v1/src/rtl/mem/hqc_stream128_unpack64.sv`: 128-to-64 external result reads.
- `project_v1/src/rtl/core/hqc_sparse_mul_b128_l4.sv`: paper-style `B=128`, `l=4` cyclic sparse multiplier.
- `project_v1/src/rtl/codec/hqc_rm_fast.sv`: direct RM encoder and 64-butterfly decoder.
- `project_v1/src/rtl/codec/hqc_rs_fast.sv`: parallel syndrome front end and four-lane GF correction engine.
- `project_v1/src/rtl/codec/hqc_codec_fast.sv`: 128-bit packed RS/RM composition.
- `project_v1/src/rtl/top/hqc_hash_msg_stream.sv`: descriptor-to-sponge message streaming.
- `project_v1/src/rtl/top/hqc_kem_seq_fast.sv`: static HQC-128 descriptor program and dependency scoreboard.
- `project_v1/src/rtl/top/hqc_kem_fast_core.sv`: integration core with the exact production interface.
- `project_v1/src/rtl/top/hqc_kem_top.sv`: retained public wrapper, switched to the fast core only in Task 12.
- `project_v1/sim/tb_*_fast.sv`: project-local module and staged KEM tests.
- `project_v1/scripts/run_modelsim_*_fast.ps1`: explicit ModelSim compile/run/pass-signature wrappers.

---

### Task 1: Pin and Audit the Official C Oracle

**Files:**
- Create: `project_v1/golden/OFFICIAL_REVISION`
- Create: `project_v1/golden/README.md`
- Create: `project_v1/scripts/audit_official_model.ps1`
- Create: `project_v1/scripts/run_official_kat.ps1`
- Create: `project_v1/tools/gen_module_vectors.c`
- Modify: `project_v1/scripts/generate_multikem_vectors.ps1`
- Create: `project_v1/.gitignore`
- Vendor: `project_v1/golden/hqc_c_ref/src/`, `project_v1/golden/hqc_c_ref/lib/`, `project_v1/golden/hqc_c_ref/kats/ref/hqc-1/`, `project_v1/golden/hqc_c_ref/tests/kats/test_kat.c`, `project_v1/golden/hqc_c_ref/CMakeLists.txt`

**Interfaces:**
- Consumes: official Git revision `161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d`.
- Produces: immutable project-local C oracle, `official_model_audit.txt`, KEM vectors, and module vector directories used by Tasks 3-9.

- [ ] **Step 1: Write the failing oracle audit**

Create an audit script that fails unless the project-local oracle exists, its
recorded revision is exact, `RS_POLY_COEFS` begins with 89, and no generator
references `clean_rtl`:

```powershell
$Expected = '161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d'
$Root = Resolve-Path (Join-Path $PSScriptRoot '..')
$Golden = Join-Path $Root 'golden\hqc_c_ref'
$Revision = Join-Path $Root 'golden\OFFICIAL_REVISION'
if (-not (Test-Path $Golden)) { throw 'Missing project-local official C oracle' }
if ((Get-Content $Revision -First 1).Trim() -ne $Expected) { throw 'Official revision mismatch' }
$Parameters = Get-Content (Join-Path $Golden 'src\ref\hqc-1\parameters.h') -Raw
if ($Parameters -notmatch 'RS_POLY_COEFS\s+89\s*,') { throw 'HQC-128 RS coefficient is not 89' }
$Generator = Get-Content (Join-Path $Root 'scripts\generate_multikem_vectors.ps1') -Raw
if ($Generator -match 'clean_rtl') { throw 'Vector generator still references clean_rtl' }
```

- [ ] **Step 2: Run the audit and verify it fails before vendoring**

Run:

```powershell
& .\project_v1\scripts\audit_official_model.ps1
```

Expected: FAIL with `Missing project-local official C oracle`.

- [ ] **Step 3: Vendor the exact official source revision**

Use a disposable ignored cache and copy only the C reference trees:

```powershell
$cache = 'project_v1\.official-cache\hqc'
git clone --filter=blob:none https://gitlab.com/pqc-hqc/hqc.git $cache
git -C $cache fetch origin 161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d --depth 1
git -C $cache checkout --detach 161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d
New-Item -ItemType Directory -Force project_v1\golden\hqc_c_ref | Out-Null
Copy-Item -Recurse $cache\src,$cache\lib project_v1\golden\hqc_c_ref
New-Item -ItemType Directory -Force project_v1\golden\hqc_c_ref\kats\ref | Out-Null
Copy-Item -Recurse $cache\kats\ref\hqc-1 project_v1\golden\hqc_c_ref\kats\ref
New-Item -ItemType Directory -Force project_v1\golden\hqc_c_ref\tests\kats | Out-Null
Copy-Item $cache\tests\kats\test_kat.c project_v1\golden\hqc_c_ref\tests\kats
Copy-Item $cache\CMakeLists.txt project_v1\golden\hqc_c_ref
```

Write the first line of `OFFICIAL_REVISION` as the exact commit, followed by
sorted `SHA256  relative/path` entries generated with `Get-FileHash`. Ignore
`.official-cache/`, `sim/*_work/`, and `sim/multikem_build/` in
`project_v1/.gitignore`.

- [ ] **Step 4: Point all project-local generators at the pinned oracle**

Change the generator root to:

```powershell
$Golden = Join-Path $Project 'golden\hqc_c_ref'
```

Implement `gen_module_vectors.c` modes with this command contract:

```text
gen_module_vectors.exe keccak OUTPUT_DIR 103
gen_module_vectors.exe sponge OUTPUT_DIR 100
gen_module_vectors.exe sampler OUTPUT_DIR 100
gen_module_vectors.exe sparse_mul OUTPUT_DIR 100
gen_module_vectors.exe codec OUTPUT_DIR 100
```

Each mode writes a `manifest.txt` containing case count, input file names,
expected output file names, and random-stream word counts where applicable.

Implement `run_official_kat.ps1` by compiling the vendored
`tests/kats/test_kat.c` with the same reference sources used by the vector
generator, running it in an ignored build directory, and byte-comparing the
generated `PQCkemKAT_2321.req/.rsp` with `golden/hqc_c_ref/kats/ref/hqc-1`.

- [ ] **Step 5: Run the oracle, KEM, and vector-generation checks**

Run:

```powershell
& .\project_v1\scripts\audit_official_model.ps1
& .\project_v1\scripts\run_official_kat.ps1
& .\project_v1\scripts\generate_multikem_vectors.ps1 -Cases 10
& .\project_v1\scripts\run_modelsim_multikem.ps1 -Cases 10
```

Expected: audit `STATUS=PASS`, official 100-case KAT files match byte-for-byte,
all five module-vector modes and ten normal plus ten FO-reject KEM-vector
generations complete from the pinned oracle. Run the existing production RTL
regression as a migration RED baseline. If it differs because the old RTL uses
the superseded rounded XOF consumption or SUPPORT1 byte ordering, record the
first mismatch and keep the pinned official vectors unchanged; this known RED
does not block committing Task 1. Tasks 4 and 5 must make the new Sponge and
Sampler pass their official module vectors, and Task 12 must make all ten KEM
and FO-reject cases pass before switching the production top. Store source
hashes and results in `project_v1/reports/official_model_audit.txt`.

- [ ] **Step 6: Commit the pinned oracle**

```powershell
git add project_v1/golden project_v1/tools/gen_module_vectors.c project_v1/scripts/audit_official_model.ps1 project_v1/scripts/run_official_kat.ps1 project_v1/scripts/generate_multikem_vectors.ps1 project_v1/.gitignore
git commit -m "test: pin official HQC-128 C oracle"
```

### Task 2: Add 150 MHz and Paper-Beating Automated Gates

**Files:**
- Create: `project_v1/scripts/check_paper_beating_gate.ps1`
- Create: `project_v1/scripts/test_paper_beating_gate.ps1`
- Modify: `project_v1/constraints/hqc_kem_top.xdc`
- Modify: `project_v1/scripts/run_vivado.ps1`
- Modify: `project_v1/scripts/run_vivado.tcl`
- Modify: `project_v1/scripts/setup_project.tcl`

**Interfaces:**
- Consumes: ModelSim cycle logs and Vivado utilization/timing reports.
- Produces: `project_v1/reports/paper_beating_gate.txt` with one PASS/FAIL line per hard gate.

- [ ] **Step 1: Write fixture tests for every gate**

Create temporary report fixtures for exactly 19,999 LUT, 28.0 BRAM tiles,
zero DSP, cycle counts 5,849/12,299/19,199, and WNS 0.000. Add failing fixtures
for one DSP, each cycle equal to its ceiling, and WNS -0.001 in both phases.
Add 20,000-LUT and 28.5-BRAM fixtures that pass with `-Phase A` while reporting
the overage, and fail with `-Phase B`.

```powershell
& $Gate -Phase A -ReportRoot $PassRoot
if ($LASTEXITCODE -ne 0) { throw 'Passing fixture was rejected' }
foreach ($root in $FailRoots) {
    & $Gate -Phase A -ReportRoot $root
    if ($LASTEXITCODE -eq 0) { throw "Failing fixture accepted: $root" }
}
```

- [ ] **Step 2: Run the gate test and verify it fails because the gate is absent**

Run:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
```

Expected: FAIL because `check_paper_beating_gate.ps1` does not exist.

- [ ] **Step 3: Implement exact report parsing and gate output**

Parse `Slice LUTs`, `RAMB36E1`, `RAMB18E1`, `DSP48_COUNT`, cycle signatures,
WNS, TNS, and achieved clock. Calculate:

```powershell
$BramTiles = $Ramb36 + 0.5 * $Ramb18
$KeygenUs = 1e6 * $KeygenCycles / $AchievedHz
$EncapsUs = 1e6 * $EncapsCycles / $AchievedHz
$DecapsUs = 1e6 * $DecapsCycles / $AchievedHz
```

Reject equality at each strict cycle/latency ceiling. In both phases require
`$Dsp -eq 0`, `$Wns -ge 0`, and `$Tns -eq 0`. Always report LUT and BRAM totals,
but require LUT `< 20000` and `$BramTiles -le 28` only with `-Phase B`.
Before parsing reports, scan `setup_project.tcl` and every production filelist;
fail if any path contains `project_v2` or resolves outside `project_v1/src/rtl`
except for the explicitly project-local testbench path.

- [ ] **Step 4: Change the real clock and Vivado resource report**

Replace the area-estimation clock with:

```tcl
create_clock -name clk -period 6.667 [get_ports clk]
set_property HD.CLK_SRC BUFGCTRL_X0Y0 [get_ports clk]
```

In `run_vivado.tcl`, write both primitive counts and tile equivalent:

```tcl
set ram36 [get_cells -quiet -hierarchical -filter {REF_NAME =~ RAMB36*}]
set ram18 [get_cells -quiet -hierarchical -filter {REF_NAME =~ RAMB18*}]
set tiles [expr {[llength $ram36] + 0.5 * [llength $ram18]}]
puts $fp "RAMB36_COUNT=[llength $ram36]"
puts $fp "RAMB18_COUNT=[llength $ram18]"
puts $fp "BRAM_TILES=$tiles"
```

Keep `MAX_DSP=0`, out-of-context synthesis, and nonincremental runs.

Add `-SynthOnly` and `-Top` parameters to `run_vivado.ps1`, pass them through
environment variables, and consume the selected top in `setup_project.tcl`:

```powershell
param([switch]$SynthOnly, [string]$Top = 'hqc_kem_top')
$env:HQC_SYNTH_ONLY = if ($SynthOnly) { '1' } else { '0' }
$env:HQC_TOP = $Top
```

```tcl
set selected_top hqc_kem_top
if {[info exists ::env(HQC_TOP)]} { set selected_top $::env(HQC_TOP) }
set_property top $selected_top [get_filesets sources_1]
if {$selected_top eq "hqc_kem_top" || $selected_top eq "hqc_kem_fast_core"} {
    set_property generic {P=2} [get_filesets sources_1]
} else {
    set_property generic {} [get_filesets sources_1]
}
```

Remove the legacy Tcl checks that require at least ten BRAM primitives and
allow up to 64 primitives. Keep the Tcl `DSP48_COUNT != 0` failure. Leaf
scripts enforce RAM shape and mapping. The PowerShell gate reports integrated
BRAM in Phase A and enforces `BRAM_TILES <= 28` in Phase B.

- [ ] **Step 5: Verify fixture gates and prove the current architecture fails performance**

Run:

```powershell
& .\project_v1\scripts\test_paper_beating_gate.ps1
& .\project_v1\scripts\check_paper_beating_gate.ps1
```

Expected: fixture test PASS; real current reports FAIL on the three cycle
limits while reporting the current area and DSP results accurately.

- [ ] **Step 6: Commit the hard gates**

```powershell
git add project_v1/constraints/hqc_kem_top.xdc project_v1/scripts/setup_project.tcl project_v1/scripts/run_vivado.ps1 project_v1/scripts/run_vivado.tcl project_v1/scripts/check_paper_beating_gate.ps1 project_v1/scripts/test_paper_beating_gate.ps1
git commit -m "test: enforce HQC paper-beating gates"
```

### Task 3: Implement the 24-Cycle Keccak-f[1600] Core

**Files:**
- Create: `project_v1/src/rtl/hash/hqc_keccak_round.sv`
- Create: `project_v1/src/rtl/hash/hqc_keccak_f1600_fast.sv`
- Create: `project_v1/sim/tb_keccak_fast.sv`
- Create: `project_v1/scripts/run_modelsim_keccak_fast.ps1`
- Create: `project_v1/scripts/synth_keccak_fast.tcl`
- Create: `project_v1/scripts/synth_keccak_fast.ps1`

**Interfaces:**
- Consumes: 25 little-endian 64-bit lanes loaded by address.
- Produces: exact Keccak-f[1600] output after 24 round cycles and registered addressed reads.

```systemverilog
module hqc_keccak_f1600_fast (
    input  logic clk, rst_n,
    input  logic load_we,
    input  logic [4:0] load_addr,
    input  logic [63:0] load_data,
    input  logic start,
    input  logic [4:0] read_addr,
    output logic [63:0] read_data,
    output logic busy, done
);
```

- [ ] **Step 1: Write the fixed, zero, single-bit, and 100-random-state test**

Load each state, pulse `start`, count busy cycles, require `done` on cycle 24,
and compare all 25 lanes with `module_vectors/keccak`.

```systemverilog
if (perm_cycles != 24) $fatal(1, "Keccak cycles=%0d expected=24", perm_cycles);
for (int lane = 0; lane < 25; lane++) begin
    read_addr = lane;
    @(posedge clk);
    if (read_data !== expected[case_id][lane]) $fatal(1, "Keccak lane mismatch");
end
```

- [ ] **Step 2: Run the test and verify compilation fails**

Run:

```powershell
& .\project_v1\scripts\run_modelsim_keccak_fast.ps1
```

Expected: FAIL with unresolved `hqc_keccak_f1600_fast`.

- [ ] **Step 3: Implement the combinational round**

Use fixed lane indexing `lane = x + 5*y`, fixed rho rotations, pi wiring, and
the standard round equations. The round boundary is:

```systemverilog
for (int x = 0; x < 5; x++)
    c[x] = a[x] ^ a[x+5] ^ a[x+10] ^ a[x+15] ^ a[x+20];
for (int x = 0; x < 5; x++) d[x] = c[(x+4)%5] ^ rotl64(c[(x+1)%5], 1);
for (int x = 0; x < 5; x++)
    for (int y = 0; y < 5; y++) b[pi_x(x,y)+5*pi_y(x,y)] = rotl64(a[x+5*y] ^ d[x], rho(x,y));
for (int x = 0; x < 5; x++)
    for (int y = 0; y < 5; y++) q[x+5*y] = b[x+5*y] ^ ((~b[(x+1)%5+5*y]) & b[(x+2)%5+5*y]);
q[0] = q[0] ^ round_constant(round_i);
```

Apply `(* use_dsp = "no" *)` to the round state and do not use variable shifts.

- [ ] **Step 4: Implement the 24-round state controller**

Load only while idle, register one round per busy cycle, pulse `done` for one
cycle after round 23, and register addressed output reads. Reset only state
valid/control registers; do not create an array-wide asynchronous reset mux.

- [ ] **Step 5: Run functional and leaf synthesis gates**

Run:

```powershell
& .\project_v1\scripts\run_modelsim_keccak_fast.ps1
& .\project_v1\scripts\synth_keccak_fast.ps1
```

Expected: `KECCAK FAST: 103/103 PASSED`, exactly 24 cycles per permutation,
DSP count zero, and post-synthesis timing nonnegative at 6.667 ns. Record LUT
usage for the later 5,500-LUT sponge budget.

- [ ] **Step 6: Commit the fast permutation**

```powershell
git add project_v1/src/rtl/hash/hqc_keccak_round.sv project_v1/src/rtl/hash/hqc_keccak_f1600_fast.sv project_v1/sim/tb_keccak_fast.sv project_v1/scripts/run_modelsim_keccak_fast.ps1 project_v1/scripts/synth_keccak_fast.*
git commit -m "feat: add 24-cycle Keccak permutation"
```

### Task 4: Build the Streaming Fast Sponge

**Files:**
- Create: `project_v1/src/rtl/hash/hqc_sponge_fast.sv`
- Create: `project_v1/sim/tb_sponge_fast.sv`
- Create: `project_v1/scripts/run_modelsim_sponge_fast.ps1`
- Modify: `project_v1/scripts/synth_keccak_fast.tcl`

**Interfaces:**
- Consumes: a descriptor plus a backpressured 64-bit message stream.
- Produces: a backpressured 64-bit digest/XOF stream.

```systemverilog
module hqc_sponge_fast import hqc_kem_pkg::*; (
    input  logic clk, rst_n, start,
    input  hdom_e domain,
    input  logic [15:0] msg_len_bytes,
    input  logic [15:0] sq_len_bytes,
    input  logic [63:0] msg_data,
    input  logic [7:0] msg_keep,
    input  logic msg_valid, msg_last,
    output logic msg_ready,
    output logic [63:0] sq_data,
    output logic sq_valid,
    input  logic sq_ready,
    output logic busy, done
);
```

`sq_len_bytes` is required because SHAKE256 has no domain-implied fixed output
length. SHA3-256 and SHA3-512 callers pass 32 and 64 respectively; SHAKE256
callers pass the exact requested XOF byte count.

- [ ] **Step 1: Write boundary and backpressure tests**

Test SHA3-256, SHA3-512, and SHAKE256 for lengths 0, 1, 7, 8, rate-1,
rate, rate+1, two rates, and 4,433 bytes. For every case, repeat with
`msg_valid` and `sq_ready` deasserted on a deterministic 3/5-cycle pattern.
Require identical outputs and byte consumption.

- [ ] **Step 2: Run the test and verify the module is missing**

```powershell
& .\project_v1\scripts\run_modelsim_sponge_fast.ps1
```

Expected: FAIL with unresolved `hqc_sponge_fast`.

- [ ] **Step 3: Implement absorb and exact padding**

Track byte position, lane position, and block position only on
`msg_valid && msg_ready`. Mask invalid final bytes with `msg_keep`. XOR the
domain suffix at `msg_len_bytes` and XOR `8'h80` into the final rate byte.
Launch the fast permutation whenever the rate block completes. The sponge owns
its 25 lane registers and applies `hqc_keccak_round` directly for 24 cycles;
the addressed load/read wrapper from Task 3 is used by standalone tests, not
between sponge rounds.

```systemverilog
wire msg_fire = msg_valid && msg_ready;
wire sq_fire  = sq_valid && sq_ready;
always_ff @(posedge clk) begin
    if (msg_fire) lane_q[absorb_lane_q] <= lane_q[absorb_lane_q] ^ (msg_data & msg_byte_mask);
end
```

- [ ] **Step 4: Implement squeeze and pause semantics**

Hold `sq_data` and `sq_valid` stable while `sq_ready=0`. Start another
permutation after the final rate lane only when more XOF output is requested.
Pulse `done` after the final output transfer, not when it is merely presented.

- [ ] **Step 5: Run module regression and hierarchy synthesis**

```powershell
& .\project_v1\scripts\run_modelsim_sponge_fast.ps1
& .\project_v1\scripts\synth_keccak_fast.ps1 -Top hqc_sponge_fast
```

Expected: all deterministic and backpressured cases pass, DSP=0,
post-synthesis LUT `<= 5,500`, and timing nonnegative at 6.667 ns. If the
one-round path is negative, implement the design-spec two-phase
theta/rho-pi-to-chi split and rerun the same tests; accept it only with the
same integrated cycle ceilings reserved in Tasks 10-12.

- [ ] **Step 6: Commit the sponge**

```powershell
git add project_v1/src/rtl/hash/hqc_sponge_fast.sv project_v1/sim/tb_sponge_fast.sv project_v1/scripts/run_modelsim_sponge_fast.ps1 project_v1/scripts/synth_keccak_fast.tcl
git commit -m "feat: add streaming fast HQC sponge"
```

### Task 5: Implement the Bounded-Parallel Fixed-Weight Sampler

**Files:**
- Create: `project_v1/src/rtl/sampler/hqc_sampler_fast.sv`
- Create: `project_v1/sim/tb_sampler_fast.sv`
- Create: `project_v1/scripts/run_modelsim_sampler_fast.ps1`
- Create: `project_v1/scripts/synth_sampler_fast.tcl`
- Create: `project_v1/scripts/synth_sampler_fast.ps1`

**Interfaces:**
- Consumes: sampler type, weight, and the exact SHAKE byte stream.
- Produces: ordered accepted indices, random-byte count, and four one-cycle index read lanes.

```systemverilog
module hqc_sampler_fast import hqc_kem_pkg::*; #(
    parameter int N=17669, LOGN=15, MAX_W=75
) (
    input logic clk, rst_n, start,
    input samp_e stype,
    input logic [6:0] weight,
    input logic [63:0] rand_data,
    input logic rand_valid, rand_last,
    output logic rand_ready,
    input logic [3:0] idx_re,
    input logic [4*7-1:0] idx_raddr_flat,
    output logic [4*LOGN-1:0] idx_rdata_flat,
    output logic [3:0] idx_rvalid,
    output logic [15:0] rand_bytes_used,
    output logic busy, done
);
```

- [ ] **Step 1: Write 100-seed ordering and consumption tests**

For SUPPORT1 weights 66 and 75 and SUPPORT2 weight 75, compare every index,
its order, `rand_bytes_used`, rejection count, and corrected duplicates with
official C vectors. Require SUPPORT1 completion below 1,200 cycles and
SUPPORT2 below 800 cycles for each supplied vector.

- [ ] **Step 2: Run the sampler test and verify compilation fails**

```powershell
& .\project_v1\scripts\run_modelsim_sampler_fast.ps1
```

Expected: FAIL with unresolved `hqc_sampler_fast`.

- [ ] **Step 3: Implement SUPPORT1 candidate reduction and compare bank**

Assemble consecutive 24-bit little-endian candidates. Use twelve radix-4
shift/subtract stages specialized for 17669, then apply the official rejection
bound. Compare a valid candidate against all resident entries in one cycle:

```systemverilog
always_comb begin
    duplicate = 1'b0;
    for (int i = 0; i < MAX_W; i++)
        duplicate |= (i < accepted_count_q) && (idx_q[i] == reduced_candidate);
end
```

Advance the random cursor only when the full candidate is accepted by the
pipeline input. Do not consume bytes while `rand_valid=0`.

- [ ] **Step 4: Implement SUPPORT2 multiply and reverse correction**

Use eight radix-16 cycles for `rand * (N-i)`, retain bits 46:32, add `i`, and
store the result. After all candidates are stored, walk `i=weight-1..0`; in
one cycle compare `idx_q[i]` against every entry with a larger address and
replace a duplicate with `i` exactly as the C algorithm specifies.

- [ ] **Step 5: Add four registered read lanes and run gates**

Register each requested address and return all four entries on the next cycle.
Run:

```powershell
& .\project_v1\scripts\run_modelsim_sampler_fast.ps1
& .\project_v1\scripts\synth_sampler_fast.ps1
```

Expected: all 300 seed/type/weight combinations pass, four read lanes return in
one cycle, LUT `<= 2,000`, DSP=0, and timing nonnegative at 6.667 ns.

- [ ] **Step 6: Commit the sampler**

```powershell
git add project_v1/src/rtl/sampler/hqc_sampler_fast.sv project_v1/sim/tb_sampler_fast.sv project_v1/scripts/run_modelsim_sampler_fast.ps1 project_v1/scripts/synth_sampler_fast.*
git commit -m "feat: add bounded-parallel HQC sampler"
```

### Task 6: Implement Seven-Slot 128-Bit BRAM Memory

**Files:**
- Create: `project_v1/src/rtl/mem/hqc_vec128_bram.sv`
- Create: `project_v1/src/rtl/mem/hqc_kem_mem128.sv`
- Create: `project_v1/src/rtl/mem/hqc_stream64_pack128.sv`
- Create: `project_v1/src/rtl/mem/hqc_stream128_unpack64.sv`
- Create: `project_v1/sim/tb_kem_mem128.sv`
- Create: `project_v1/scripts/run_modelsim_kem_mem128.ps1`
- Modify: `project_v1/src/rtl/common/hqc_kem_pkg.sv`

**Interfaces:**
- Consumes: one sequencer port, one result-read port, and `l=4` multiplier read addresses for one logical dense operand.
- Produces: one-cycle read-valid data, slot ownership checks, and exact stream packing/unpacking.

Add exact types:

```systemverilog
typedef enum logic [2:0] { SLOT0, SLOT1, SLOT2, SLOT3, SLOT4, SLOT5, SLOT6 } vec_slot_e;
typedef enum logic [2:0] { OWN_IDLE, OWN_LOAD, OWN_SEQ, OWN_MUL, OWN_HASH, OWN_READ } mem_owner_e;
localparam int VEC128_WORDS = 139;
localparam int VEC128_LAST_BITS = 5;
```

- [ ] **Step 1: Write stream, owner, and 128-bit word tests**

Test all 139 addresses in all seven slots, read-first behavior, one-cycle
valid, owner exclusion, four independent 128-bit read views of the same logical
dense operand, final 5-bit mask,
2,209-byte key packing, and 4,433-byte ciphertext packing across the unaligned
`u/v/salt` boundary. Drive random backpressure on each semantic stream.

- [ ] **Step 2: Run the memory test and verify compilation fails**

```powershell
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
```

Expected: FAIL with unresolved `hqc_kem_mem128`.

- [ ] **Step 3: Implement one physical vector slot**

Declare one logical 139-word by 128-bit simple-dual-port block RAM. Use
synchronous read-first behavior and synchronous control reset only. Vivado may
pack the 128-bit data port into multiple physical RAMB18/RAMB36 primitives, but
the RTL interface and address space remain one 128-bit word:

```systemverilog
(* ram_style = "block" *) logic [127:0] mem [0:138];
always_ff @(posedge clk) begin
    if (we) mem[waddr] <= wdata;
    if (re) begin rdata_q <= mem[raddr]; rvalid_q <= 1'b1; end
    else rvalid_q <= 1'b0;
end
```

- [ ] **Step 4: Implement seven slots and the paper's `l` read ports**

Map seven logical `139 x 128` slots to 14 BRAM tile equivalents. Present the
active multiplier operand as one logical polynomial with four independent
128-bit read ports. Realize the additional FPGA read ports with three physical
read images, broadcasting each internally generated 128-bit word in one cycle
or performing a 139-word copy for a preloaded vector. The synchronous source
read and image-write drain add two fixed pipeline cycles, making accepted
`mul_prepare` to `mul_ready` exactly 141 cycles. These images are
not separate vector slots and must never be exposed as a 512-bit word.

- [ ] **Step 5: Implement semantic pack/unpack and assertions**

Pack two accepted 64-bit beats into one 128-bit word. Preserve the existing
2,209-byte key and 4,433-byte ciphertext framing rules. Abort an object on
early or missing `last`, leave its loaded flag clear, and give ciphertext
priority when both streams are valid. Assert on owner conflict or address 139+.

- [ ] **Step 6: Run simulation and BRAM inference checks**

```powershell
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_mem128
```

Expected: memory test PASS; every dense/result memory reports width 128 and
depth 139; no LUTRAM for vector slots; slots plus physical read-port images use
20 BRAM tile equivalents; DSP=0; no REQP-1839/1840 asynchronous
BRAM-control warnings from the new hierarchy.

- [ ] **Step 7: Commit the memory architecture**

```powershell
git add project_v1/src/rtl/common/hqc_kem_pkg.sv project_v1/src/rtl/mem/hqc_vec128_bram.sv project_v1/src/rtl/mem/hqc_kem_mem128.sv project_v1/src/rtl/mem/hqc_stream64_pack128.sv project_v1/src/rtl/mem/hqc_stream128_unpack64.sv project_v1/sim/tb_kem_mem128.sv project_v1/scripts/run_modelsim_kem_mem128.ps1
git commit -m "feat: add lifetime-managed 128-bit KEM memory"
```

### Task 7: Implement the Paper-Style `B=128`, `l=4` Sparse Multiplier

**Files:**
- Create: `project_v1/src/rtl/core/hqc_sparse_mul_b128_l4.sv`
- Create: `project_v1/sim/tb_sparse_mul_b128_l4.sv`
- Create: `project_v1/scripts/run_modelsim_sparse_mul_b128_l4.ps1`
- Create: `project_v1/scripts/synth_sparse_mul_b128_l4.tcl`
- Create: `project_v1/scripts/synth_sparse_mul_b128_l4.ps1`

**Interfaces:**
- Consumes: four sampled indices, four 128-bit read ports on one logical dense polynomial, and one `139 x 128` result RAM read/write port.
- Produces: a masked 139-word cyclic product in at most 2,800 cycles.

```systemverilog
module hqc_sparse_mul_b128_l4 #(
    parameter int N=17669, B=128, WORDS=139, LOGN=15,
    parameter int MAX_W=75, INDEX_LANES=4
) (
    input logic clk, rst_n, start,
    input logic [6:0] weight,
    output logic idx_re [INDEX_LANES],
    output logic [6:0] idx_addr [INDEX_LANES],
    input logic [LOGN-1:0] idx_rdata [INDEX_LANES],
    input logic idx_rvalid [INDEX_LANES],
    output logic src_re [INDEX_LANES],
    output logic [7:0] src_addr [INDEX_LANES],
    input logic [B-1:0] src_rdata [INDEX_LANES],
    input logic src_rvalid [INDEX_LANES],
    output logic acc_re, acc_we,
    output logic [7:0] acc_raddr, acc_waddr,
    output logic [B-1:0] acc_wdata,
    input logic [B-1:0] acc_rdata,
    input logic acc_rvalid,
    output logic busy, done
);
```

- [ ] **Step 1: Write cyclic-wrap and random equivalence tests**

Test weights 1, 66, and 75; indices 0, 1, 127, 128, `N-1`; all-zero,
single-bit, all-one, alternating, and 100 random dense operands. Compare all
17669 meaningful bits with the official C result and require `cycles <= 2800`.

- [ ] **Step 2: Run the test and verify the module is missing**

```powershell
& .\project_v1\scripts\run_modelsim_sparse_mul_b128_l4.ps1
```

Expected: FAIL with unresolved `hqc_sparse_mul_b128_l4`.

- [ ] **Step 3: Implement group-outer, word-inner traversal**

For each group of four indices, sweep result words 0 through 138. Each lane reads
one 128-bit dense word per cycle from its read port; a cached adjacent word forms
that lane's fixed 256-bit funnel input. The four 128-bit lane contributions are
XOR-reduced to one 128-bit value. Read the matching 128-bit accumulator word and
write the merged value one pipeline stage later. Use independent `acc_raddr` and
`acc_waddr` signals so the simple-dual-port BRAM can read word `q+1` while
writing word `q`; the surrounding RAM must not reinterpret a shared delayed
address. For group zero, ignore old RAM contents instead of clearing the full
result memory.

```systemverilog
group_count = (weight + 3) >> 2;
contribution = lane0_shifted ^ lane1_shifted ^ lane2_shifted ^ lane3_shifted;
acc_wdata = (group_q == 0) ? contribution : (acc_rdata ^ contribution);
```

- [ ] **Step 4: Implement immediate cyclic reduction and final mask**

Split each 15-bit sparse index into a 128-bit word displacement and a seven-bit
intra-word shift. Change the source/result address and funnel alignment so every
contribution is reduced modulo `x^17669-1` before the 128-bit accumulator write.
Handle the five valid bits in result word 138 with fixed wrap XOR and mask logic.
Do not allocate a 278-word or `2*N` intermediate and do not add a later fold
state. Pipeline the 128-bit barrel stages and apply `(* use_dsp = "no" *)`.

- [ ] **Step 5: Run function, cycle, synthesis, and timing gates**

```powershell
& .\project_v1\scripts\run_modelsim_sparse_mul_b128_l4.ps1
& .\project_v1\scripts\synth_sparse_mul_b128_l4.ps1
```

Expected: every vector bit passes, every multiplication is at most 2,800
cycles, the RAM report contains one `139 x 128` dense operand and one `139 x
128` result, there is no double-length product/fold state, DSP=0, and timing is
nonnegative at 6.667 ns. LUT is reported during Phase A and gated in Phase B.

- [ ] **Step 6: Commit the multiplier**

```powershell
git add project_v1/src/rtl/core/hqc_sparse_mul_b128_l4.sv project_v1/sim/tb_sparse_mul_b128_l4.sv project_v1/scripts/run_modelsim_sparse_mul_b128_l4.ps1 project_v1/scripts/synth_sparse_mul_b128_l4.*
git commit -m "feat: add paper-style B128 sparse multiplier"
```

### Task 8: Implement the Fast Reed-Muller Engine

**Files:**
- Create: `project_v1/src/rtl/codec/hqc_rm_fast.sv`
- Create: `project_v1/sim/tb_rm_fast.sv`
- Create: `project_v1/scripts/run_modelsim_rm_fast.ps1`
- Create: `project_v1/scripts/synth_rm_fast.tcl`
- Create: `project_v1/scripts/synth_rm_fast.ps1`

**Interfaces:**
- Consumes: one 8-bit RS symbol for encode or three 128-bit RM replica words for decode.
- Produces: three 128-bit RM replica words or one corrected 8-bit RS symbol.

```systemverilog
module hqc_rm_fast (
    input logic clk, rst_n, start, decode,
    input logic [7:0] symbol_in,
    input logic [127:0] rm_word_in [0:2],
    output logic [127:0] rm_word_out [0:2],
    output logic [7:0] symbol_out,
    output logic busy, done
);
```

- [ ] **Step 1: Write encode, correction-limit, and tie tests**

Test all 256 input symbols for encoding, error-free decoding, official maximum
RM error patterns, random correctable patterns, and metric ties. Compare the
decoded symbol and all three exact 128-bit output words with official C vectors.
Reject any implementation that flattens the three words into a dynamic 384-bit
selector. Require decode completion in at most 12 cycles.

- [ ] **Step 2: Run the test and verify compilation fails**

```powershell
& .\project_v1\scripts\run_modelsim_rm_fast.ps1
```

Expected: FAIL with unresolved `hqc_rm_fast`.

- [ ] **Step 3: Implement 128-bit direct encoding and 64 parallel butterflies**

Compute the base RM codeword with fixed 128-bit generator-row XORs selected by
the eight symbol bits, then emit that same 128-bit word on three consecutive
word positions. For decode, combine the three 128-bit repetitions into 128
signed metrics, execute 64 butterfly pairs for each of seven FHT stages, and
register each stage. Use a seven-level
maximum-magnitude comparator tree with registers after comparator levels 3, 5,
and 7, using the official sign/tie rule. The seven FHT cycles plus three
comparison stages and command/done boundaries must remain within 12 cycles.

```systemverilog
for (int b = 0; b < 64; b++) begin
    next_metric[2*b]   = metric[src_a(b,stage)] + metric[src_b(b,stage)];
    next_metric[2*b+1] = metric[src_a(b,stage)] - metric[src_b(b,stage)];
end
```

- [ ] **Step 4: Run module and leaf area gates**

```powershell
& .\project_v1\scripts\run_modelsim_rm_fast.ps1
& .\project_v1\scripts\synth_rm_fast.ps1
```

Expected: all vectors pass, decode `<= 12` cycles, LUT `<= 1,800`, DSP=0,
and timing nonnegative at 6.667 ns.

- [ ] **Step 5: Commit the RM engine**

```powershell
git add project_v1/src/rtl/codec/hqc_rm_fast.sv project_v1/sim/tb_rm_fast.sv project_v1/scripts/run_modelsim_rm_fast.ps1 project_v1/scripts/synth_rm_fast.*
git commit -m "feat: add parallel HQC Reed-Muller engine"
```

### Task 9: Implement the Fast Reed-Solomon and Combined Codec

**Files:**
- Create: `project_v1/src/rtl/codec/hqc_rs_fast.sv`
- Create: `project_v1/src/rtl/codec/hqc_codec_fast.sv`
- Create: `project_v1/sim/tb_rs_fast.sv`
- Create: `project_v1/sim/tb_codec_fast.sv`
- Create: `project_v1/scripts/run_modelsim_codec_fast.ps1`
- Create: `project_v1/scripts/synth_codec_fast.tcl`
- Create: `project_v1/scripts/synth_codec_fast.ps1`

**Interfaces:**
- Consumes: one 128-bit message word for encode or three 128-bit packed RS words for decode.
- Produces: 138 consecutive 128-bit RS/RM words for vector BRAM, or one corrected 128-bit message word.

```systemverilog
module hqc_rs_fast (
    input logic clk, rst_n, start, decode,
    input logic [127:0] in_word,
    input logic [15:0] in_keep,
    input logic in_valid, in_last,
    output logic in_ready,
    output logic [127:0] out_word,
    output logic [15:0] out_keep,
    output logic out_valid, out_last,
    input logic out_ready,
    output logic uncorrectable, busy, done
);
```

- [ ] **Step 1: Write RS and RS/RM composition tests**

Test zero errors, 1 through 15 RS symbol errors, 16 symbol errors marked
uncorrectable, first/last positions, nonzero error values, and 100 random
correctable codewords. Transfer the 16-byte message as one 128-bit word and the
46-byte RS codeword as three 128-bit words with `out_keep=16'h3fff` on the last
word. Add output backpressure and require the full 128-bit payload and keep mask
to remain stable. Compare all 46 encoded bytes and 16 decoded bytes with
official C vectors.

- [ ] **Step 2: Run the codec test and verify modules are missing**

```powershell
& .\project_v1\scripts\run_modelsim_codec_fast.ps1
```

Expected: FAIL with unresolved `hqc_rs_fast` and `hqc_codec_fast`.

- [ ] **Step 3: Implement 30 parallel constant syndrome updates**

Latch each accepted 128-bit word, select its valid 8-bit symbols locally, and
update all `2*t=30` syndromes using fixed GF(256) constant XOR networks. Keep
coefficient 89 in the encoder polynomial. Do not expose a byte-wide external
codec stream and do not instantiate a general multiplier for constant powers.

```systemverilog
for (int s = 0; s < 30; s++)
    syndrome_next[s] = gf_mul_const(syndrome_q[s], alpha_power[s]) ^ symbol_q;
```

- [ ] **Step 4: Implement the four-lane correction cluster**

Schedule key-equation, Chien search, and error evaluation over four shared
general GF multipliers/inverters. Store bulk received/output symbols as three
statically addressed 128-bit words; only GF polynomial state remains narrow.
Complete a 46-byte decode in at most 600 cycles and hold the 128-bit output
stream under backpressure.

- [ ] **Step 5: Compose RS with the fast RM engine and run gates**

For encoding, select each RS symbol from the current packed 128-bit word and
write the RM result directly as three 128-bit vector words; 46 symbols therefore
produce exactly 138 words, followed by a zero 139th ring word. For decoding,
read each three-word RM group from vector BRAM, pack the 46 corrected RS symbols
into three 128-bit words, and feed those words to `hqc_rs_fast`. Run:

```powershell
& .\project_v1\scripts\run_modelsim_codec_fast.ps1
& .\project_v1\scripts\synth_codec_fast.ps1
```

Expected: all codec tests pass, RS decode `<= 600` cycles, complete codec LUT
`<= 4,000`, BRAM scratch `<= 4` tiles, DSP=0, and 6.667 ns timing passes.

- [ ] **Step 6: Commit the codec**

```powershell
git add project_v1/src/rtl/codec/hqc_rs_fast.sv project_v1/src/rtl/codec/hqc_codec_fast.sv project_v1/sim/tb_rs_fast.sv project_v1/sim/tb_codec_fast.sv project_v1/scripts/run_modelsim_codec_fast.ps1 project_v1/scripts/synth_codec_fast.*
git commit -m "feat: add bounded-parallel HQC codec"
```

### Task 10: Integrate the Fast Core and Key Generation Program

**Files:**
- Create: `project_v1/src/rtl/top/hqc_hash_msg_stream.sv`
- Create: `project_v1/src/rtl/top/hqc_kem_seq_fast.sv`
- Create: `project_v1/src/rtl/top/hqc_kem_fast_core.sv`
- Create: `project_v1/sim/tb_hqc_kem_fast_keygen.sv`
- Create: `project_v1/scripts/run_modelsim_kem_fast_keygen.ps1`
- Modify: `project_v1/src/rtl/common/hqc_kem_pkg.sv`

**Interfaces:**
- Consumes: the exact current `hqc_kem_top` port set and all fast engines from Tasks 3-9.
- Produces: bit-exact keygen with the production handshake and cycle count below 5,850.

Add a descriptor with static-width fields:

```systemverilog
typedef struct packed {
    uop_e op;
    vec_slot_e dst;
    vec_slot_e src0;
    vec_slot_e src1;
    hdom_e hash_domain;
    samp_e sampler_type;
    logic [15:0] length;
    logic [6:0] weight;
} fast_desc_t;
```

- [ ] **Step 1: Write a production-interface keygen test**

Instantiate `hqc_kem_fast_core`, pulse KEYGEN start, compare `seed_ek`,
`seed_dk`, and every streamed `s` word with ten C cases, and require
`busy` from accepted start until one-cycle `done`. Fail at 5,850 cycles.

- [ ] **Step 2: Run the keygen test and verify the integration core is missing**

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_keygen.ps1
```

Expected: FAIL with unresolved `hqc_kem_fast_core`.

- [ ] **Step 3: Implement descriptor message streaming**

Map descriptor sources to scalar registers, vector slots, and fixed suffixes.
Advance a source segment only on sponge `msg_valid && msg_ready`. Do not build a
flat message register. Emit exact `msg_keep` and `msg_last` for unaligned
segments.

- [ ] **Step 4: Implement the static keygen schedule**

Encode the official HQC-128 sequence as a constant descriptor ROM: seed
expansion, SUPPORT1 sampling of `x/y`, dense `h` generation with broadcast to
the multiplier's four 128-bit read views, one sparse multiply, XOR with `x`, and
public/secret seed completion. Launch independent sampler/hash preparation when
their engines and memory owners do not conflict.

- [ ] **Step 5: Connect all fast units with a dependency scoreboard**

Use one busy/done bit per engine and one owner per slot. A descriptor issues
only when all source-valid and owner predicates are true. `done` is generated
after the final vector write commits. Add assertions for double issue, owner
collision, completion without an outstanding command, and start while busy.

- [ ] **Step 6: Run keygen regression and candidate-top synthesis**

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_keygen.ps1
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_fast_core
```

Expected: ten keygen cases pass, cycles `< 5,850`, DSP=0, all vector/result RAMs
map as `139 x 128` block RAM, and LUT/BRAM totals are recorded for Phase B.

- [ ] **Step 7: Commit fast keygen integration**

```powershell
git add project_v1/src/rtl/common/hqc_kem_pkg.sv project_v1/src/rtl/top/hqc_hash_msg_stream.sv project_v1/src/rtl/top/hqc_kem_seq_fast.sv project_v1/src/rtl/top/hqc_kem_fast_core.sv project_v1/sim/tb_hqc_kem_fast_keygen.sv project_v1/scripts/run_modelsim_kem_fast_keygen.ps1
git commit -m "feat: integrate fast HQC key generation"
```

### Task 11: Add the Encapsulation Descriptor Program

**Files:**
- Create: `project_v1/sim/tb_hqc_kem_fast_encaps.sv`
- Create: `project_v1/scripts/run_modelsim_kem_fast_encaps.ps1`
- Modify: `project_v1/src/rtl/top/hqc_kem_seq_fast.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_fast_core.sv`

**Interfaces:**
- Consumes: the current semantic key stream, `seed_ek_in`, `m_in`, and `salt_in`.
- Produces: exact `u`, `v`, and `K` with encaps cycles below 12,300.

- [ ] **Step 1: Write ten-case encapsulation and framing tests**

Stream all 2,209 public-key bytes, verify early/missing `key_last` rejection,
launch ENCAPS, compare all 277 64-bit `u` words, all 276 `v` words, and 256-bit
`K`, and fail at 12,300 cycles. Repeat with deterministic key-stream stalls.

- [ ] **Step 2: Run the test and verify encapsulation is not implemented**

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_encaps.ps1
```

Expected: compile succeeds but simulation fails because ENCAPS never completes
or produces the first C vector.

- [ ] **Step 3: Implement the fixed encapsulation descriptors**

Schedule public-key hash, `G`, SUPPORT2 samples `r1/r2/e`, RS/RM encoding,
`r2*h`, `r1*s`, vector XORs, and final `H_J`/key selection in official order.
Broadcast each active dense operand into the multiplier's physical 128-bit read
views during production or perform the exact 141-cycle synchronous copy before
multiply (139 transfer cycles plus two pipeline cycles).

- [ ] **Step 4: Add safe overlap**

Overlap message encoding with SUPPORT2 sampling and permit sponge input
preparation while the multiplier owns only its read views and result RAM.
Serialize the two sparse products through the single multiplier. Verify through
assertions that no overlap changes SHAKE byte order or physical slot ownership.

- [ ] **Step 5: Run encapsulation regression and synthesis**

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_encaps.ps1
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_fast_core
```

Expected: ten cases pass bit-for-bit, encaps cycles `< 12,300`, DSP=0, all large
retained arrays map to BRAM, and LUT/BRAM totals are recorded for Phase B.

- [ ] **Step 6: Commit encapsulation**

```powershell
git add project_v1/src/rtl/top/hqc_kem_seq_fast.sv project_v1/src/rtl/top/hqc_kem_fast_core.sv project_v1/sim/tb_hqc_kem_fast_encaps.sv project_v1/scripts/run_modelsim_kem_fast_encaps.ps1
git commit -m "feat: add fast HQC encapsulation schedule"
```

### Task 12: Add Decapsulation, FO Rejection, and Switch the Production Top

**Files:**
- Create: `project_v1/sim/tb_hqc_kem_fast_decaps.sv`
- Create: `project_v1/scripts/run_modelsim_kem_fast_decaps.ps1`
- Modify: `project_v1/src/rtl/top/hqc_kem_seq_fast.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_fast_core.sv`
- Modify: `project_v1/src/rtl/top/hqc_kem_top.sv`
- Modify: `project_v1/sim/modelsim_filelist_kem_project.f`
- Modify: `project_v1/sim/tb_hqc_kem_area.sv`

**Interfaces:**
- Consumes: current semantic key/ciphertext streams, `seed_dk_in`, and `sigma_in`.
- Produces: valid or implicit-rejection `K`, decaps cycles below 19,200, and the unchanged public top.

- [ ] **Step 1: Write valid, reject, and malformed-ciphertext tests**

For ten C cases, stream exact 4,433-byte serialized ciphertext, compare valid
`K`, flip the oracle-selected ciphertext bit, and compare implicit-rejection
`K`. Test early `ct_last`, missing `ct_last`, simultaneous key/ciphertext valid,
and accepted-start collision. Fail valid or rejected decaps at 19,200 cycles.

- [ ] **Step 2: Run the test and verify decapsulation is not implemented**

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_decaps.ps1
```

Expected: simulation fails on the first DECAPS completion or key comparison.

- [ ] **Step 3: Implement decrypt, reencryption, and streamed FO compare**

Schedule secret support regeneration, `x*u`, codec decode, `G`, reencryption
samples, two reencryption sparse products, and `H_J`. Compare regenerated
`u/v` against immutable original ciphertext words as each regenerated word is
committed; accumulate one mismatch bit. Hash the received ciphertext for the
reject path without creating a flat ciphertext bus.

```systemverilog
if (fo_word_valid) fo_mismatch_q <= fo_mismatch_q | (regen_word != original_word);
selected_secret = fo_mismatch_q ? sigma_q : recovered_message_q;
```

- [ ] **Step 4: Implement exact semantic-stream lifecycle**

Keep ciphertext priority, one-cycle output reads, loaded-flag consumption, and
start-vs-stream exclusion identical to the current wrapper tests. Parsed salt
comes from ciphertext during DECAPS; `salt_in` remains ENCAPS-only.

- [ ] **Step 5: Switch `hqc_kem_top` to the validated fast core**

Reduce `hqc_kem_top.sv` to the unchanged port declaration plus one
`hqc_kem_fast_core` instance. Keep old area-first source files in the tree but
remove them from `modelsim_filelist_kem_project.f` and from the production
Vivado source manifest if they are no longer dependencies.

- [ ] **Step 6: Run all module and complete KEM regressions**

```powershell
& .\project_v1\scripts\run_modelsim_keccak_fast.ps1
& .\project_v1\scripts\run_modelsim_sponge_fast.ps1
& .\project_v1\scripts\run_modelsim_sampler_fast.ps1
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
& .\project_v1\scripts\run_modelsim_sparse_mul_b128_l4.ps1
& .\project_v1\scripts\run_modelsim_rm_fast.ps1
& .\project_v1\scripts\run_modelsim_codec_fast.ps1
& .\project_v1\scripts\run_modelsim_project.ps1 -PVal 2
& .\project_v1\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2
```

Expected: every module pass signature, three `SIM RESULT: ALL TESTS PASSED` per
KEM case, ten `SIM RESULT: FO REJECT PASSED`, and cycles under all three hard
ceilings.

- [ ] **Step 7: Commit decapsulation and production switch**

```powershell
git add project_v1/src/rtl/top/hqc_kem_seq_fast.sv project_v1/src/rtl/top/hqc_kem_fast_core.sv project_v1/src/rtl/top/hqc_kem_top.sv project_v1/sim/modelsim_filelist_kem_project.f project_v1/sim/tb_hqc_kem_area.sv project_v1/sim/tb_hqc_kem_fast_decaps.sv project_v1/scripts/run_modelsim_kem_fast_decaps.ps1
git commit -m "feat: switch production top to fast HQC KEM"
```

### Task 13: Close Phase A Performance, Audit Area, and Document Results

**Files:**
- Modify: `project_v1/scripts/setup_project.tcl`
- Modify: `project_v1/scripts/run_vivado.tcl`
- Modify: `project_v1/scripts/check_paper_beating_gate.ps1`
- Modify: `project_v1/scripts/summarize_area.ps1`
- Modify: `project_v1/README.md`
- Create: `project_v1/reports/paper_comparison.txt`

**Interfaces:**
- Consumes: the integrated production RTL and final ModelSim/Vivado reports.
- Produces: one reproducible PASS summary and a paper-comparison table.

- [ ] **Step 1: Run a clean synthesis and inspect hierarchy before routing**

```powershell
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly
& .\project_v1\scripts\summarize_area.ps1
```

Expected: synthesis completes, DSP=0, every large dense/result array maps to a
`139 x 128` block RAM, no large array lands in LUTRAM/FF, and there is no
latch/multiple-driver/unresolved-module warning. Record Slice LUT, BRAM tile,
MUXF7/MUXF8, high-fanout, and top-ten hierarchy totals without rejecting Phase A
on aggregate LUT/BRAM.

- [ ] **Step 2: Route at 6.667 ns and inspect the worst paths**

```powershell
& .\project_v1\scripts\run_vivado.ps1
```

Expected: route completes with `WNS >= 0 ns`, `TNS = 0 ns`, no failing
register-to-register path, and no DRC error or critical warning. Board-level
LOC, IOSTANDARD, and I/O delay gaps remain explicitly listed as external
constraints, not core timing failures.

- [ ] **Step 3: Run the combined hard gate**

```powershell
& .\project_v1\scripts\check_paper_beating_gate.ps1 -Phase A
```

Expected `project_v1/reports/paper_beating_gate.txt`:

```text
FUNCTION=PASS
SLICE_LUTS=REPORT_ONLY
BRAM_TILES=REPORT_ONLY
DSP48E1=PASS
KEYGEN_CYCLES=PASS
ENCAPS_CYCLES=PASS
DECAPS_CYCLES=PASS
KEYGEN_LATENCY_US=PASS
ENCAPS_LATENCY_US=PASS
DECAPS_LATENCY_US=PASS
POST_ROUTE_TIMING=PASS
STATUS=PASS
```

- [ ] **Step 4: Run one final fresh functional regression**

Delete only generated ModelSim work libraries through the existing runner
scripts, regenerate ten C cases from the pinned oracle, and run:

```powershell
& .\project_v1\scripts\audit_official_model.ps1
& .\project_v1\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2
```

Expected: oracle audit PASS, ten valid KEM cases PASS, ten reject cases PASS,
and cycle counts identical to the reports consumed by the hard gate.

- [ ] **Step 5: Document every source file and measured comparison**

Update `project_v1/README.md` with one line for every RTL, test, tool, and
script; exact stream formats; official revision; architecture; run commands;
post-synth and post-route resources; BRAM slot distribution; cycles; achieved
frequency; latency; and comparison with paper values 26,561 LUT, 28 BRAM,
0 DSP, 143 MHz, and 39/82/128 us.

- [ ] **Step 6: Verify documentation and commit final reports**

```powershell
git diff --check
git status --short
git add project_v1/README.md project_v1/scripts/setup_project.tcl project_v1/scripts/run_vivado.tcl project_v1/scripts/check_paper_beating_gate.ps1 project_v1/scripts/summarize_area.ps1
git add -f project_v1/reports/paper_comparison.txt
git commit -m "docs: record paper-beating HQC-128 implementation"
```

Expected: only the intended files are staged; `output/`, `project_v2/`, and
`tmp/` remain untracked and are not committed.

## Final Review Checklist

- [ ] Official C audit is pinned to the exact revision and coefficient 89.
- [ ] All new module tests pass against official C vectors.
- [ ] Ten keygen/encaps/decaps cases and ten FO-reject cases pass.
- [ ] Public `hqc_kem_top` interface and semantic stream behavior are unchanged.
- [ ] Keygen, encaps, and decaps cycles are below 5,850/12,300/19,200.
- [ ] Post-synthesis Slice LUT, BRAM tiles, MUXF7/MUXF8, high-fanout nets, and
      top-ten hierarchies are recorded as the Phase B starting point.
- [ ] All large storage is block RAM and every dense/result polynomial uses a
      logical `139 x 128` organization.
- [ ] DSP48E1 count is zero.
- [ ] Post-route WNS is nonnegative and TNS is zero at 6.667 ns.
- [ ] Measured latencies beat 39/82/128 us.
- [ ] No latch, multiple driver, unresolved module, DRC error, or critical warning remains.
- [ ] README identifies every source/test/script and records reproducible commands and reports.
- [ ] A follow-on Phase B area plan is based on the measured Phase A netlist and
      retains the final `<20,000` LUT and `<=28` BRAM hard gates.
