# Task 6 Report: 128-Bit KEM Memory

## Scope

Implemented the first paper-aligned 128-bit RTL memory slice:

- `hqc_kem_pkg`: Task 6 slot/owner types and vector constants.
- `hqc_vec128_bram`: a synchronous, read-first logical `139 x 128` block RAM with a five-bit final word.
- `hqc_kem_mem128`: seven logical slots, a sequencer read/write face, a result-read face, and four one-cycle multiplier views. Three physical read images are loaded for the selected multiplier operand.
- `hqc_stream64_pack128` and `hqc_stream128_unpack64`: backpressured semantic 64/128-bit codecs.
- `tb_kem_mem128`: all slots and addresses, read-first, one-cycle valid, owner exclusion, four independent multiplier addresses, final-word masking, key/ciphertext framing, simultaneous-stream ciphertext priority, and randomized output backpressure.

All logical vector memories remain declared and addressed as `139 x 128` words. Vivado is left to split each logical word store into physical BRAM primitives.

## TDD RED

The ModelSim testbench and runner were created before any Task 6 production RTL. The first run used this exact command:

```powershell
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
```

Result: `FAIL` (exit 1), as required. The testbench compiled, then elaboration failed with:

```text
** Error: ...tb_kem_mem128.sv(41): Module 'hqc_kem_mem128' is not defined.
```

An initial bench-only syntax correction was needed before the required unresolved-module RED was captured; no production Task 6 RTL existed at that point.

## TDD GREEN

After implementing the RTL, the same command was re-run:

```powershell
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
```

Result: `PASS` (exit 0). ModelSim completed with `Errors: 0, Warnings: 0` and printed:

```text
KEM MEM128 TEST: PASSED
```

The bench covers all 973 logical slot/address locations, synchronous one-cycle read validity, read-first behavior, ownership exclusion, `l=4` independent 128-bit reads after an exact 141-cycle image prepare, the five-bit final vector word, and randomized-backpressure round trips for 2,209-byte key and 4,433-byte ciphertext objects. The image prepare consists of 139 data-word transfers plus two fixed synchronous-BRAM pipeline cycles. The ciphertext stream wins simultaneous arbitration. Packers reject early or missing `last` by holding `object_loaded` low and asserting `object_abort`.

## Vivado BRAM Check

The requested existing-wrapper invocation was attempted exactly:

```powershell
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_mem128
```

Result: it did not provide a Task 6 result. The checked-in wrapper declares no parameters and ignores `-SynthOnly`/`-Top`; it launched the pre-existing project-wide `hqc_kem_top` flow. The shell invocation timed out after 124 seconds, leaving child Vivado processes, which were stopped. Its generated `.xpr` edits were reverted and are not part of this task.

To verify the requested RTL hierarchy without modifying the non-Task-6 wrapper, an isolated batch synthesis ran the five Task 6 RTL sources with `synth_design -top hqc_kem_mem128 -part xc7a200tfbg484-3`. It completed successfully (exit 0) using this command:

```powershell
$env:PROCESSOR_ARCHITECTURE='AMD64'
$cmd = 'call "E:\vivado\Vivado\2022.2\bin\vivado.bat" -mode batch -source "C:\Users\Lenovo\AppData\Local\Temp\hqc_task6_synth.tcl" -log "E:\code\hqc_vivado\.worktrees\hqc128-paper-beating\project_v1\reports\task6_mem128_synth.log" -journal "E:\code\hqc_vivado\.worktrees\hqc128-paper-beating\project_v1\reports\task6_mem128_synth.jou"'
& cmd.exe /d /s /c $cmd
```

Vivado's final block-RAM table reported ten logical memories, each `139 x 128`, with two `RAMB36E1` primitives per memory:

- seven `g_slot[*].u_vec` stores;
- three `g_mul_image[*].u_image` read images;
- `RAMB36E1 = 20`, `DSP48 = 0`, and no LUTRAM vector slots;
- no `REQP-1839` or `REQP-1840` messages in the isolated synthesis log.

The synthesis report is `project_v1/reports/task6_mem128_synth.log`; its generated outputs are not committed.

## Commit Contents

Only Task 6 source/test/runner files and this report are staged for commit. User-owned untracked paths and the prohibited files were not edited or staged.

## Review Remediation (Task 6 Follow-up)

The review identified four correctness defects in the original Task 6 slice. The multiplier interface now has unpacked four-element ports:

```systemverilog
input  wire [7:0]   mul_addr  [0:3],
output wire [127:0] mul_rdata [0:3],
```

There is no remaining flattened 512-bit address/data multiplier interface.

### Regression RED

The testbench was changed first to use the unpacked interface and to add regressions for image word 138, copy-pipeline draining, request-scoped response valids, and prepare-owner conflict reporting. Before changing production RTL, this exact command failed as intended:

```powershell
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
```

Result: `FAIL` (exit 1). ModelSim elaboration reported:

```text
Port 'mul_addr' not found in module 'hqc_kem_mem128'
Port 'mul_rdata' not found in module 'hqc_kem_mem128'
```

### Regression GREEN

After changing the RTL ports and separating logical response valids from physical RAM read traffic, the same command was re-run:

```powershell
& .\project_v1\scripts\run_modelsim_kem_mem128.ps1
```

Result: `PASS` (exit 0), printing `KEM MEM128 TEST: PASSED` with `Errors: 0`.

The expanded test verifies all of the following:

- multiplier image port 3 reads copied address 138 and receives the five-bit masked final word;
- `mul_ready` is raised exactly 141 cycles after an accepted `mul_prepare`, only when the final image write drains;
- `seq_rvalid`, `result_rvalid`, and each `mul_rvalid` describe the accepted request, remain asserted after request deassertion, and clear on the next response cycle;
- copy traffic cannot assert sequencer or result response validity;
- `mul_prepare` outside `OWN_LOAD`/`OWN_SEQ`/`OWN_HASH` sets `owner_conflict`, and the RTL now asserts `!(mul_prepare && !seq_allowed)`.

ModelSim SE 2020.4 has an optimizer backend crash for this unpacked-port connection (`vgenexpr.c(3948)`). The Task 6 runner therefore compiles with `-svinputport=compat` and runs with `-novopt -suppress 12110`; the functional simulation completes normally. This is a simulator-version workaround, not synthesizable RTL behavior.

### Follow-up Vivado Evidence

The isolated `hqc_kem_mem128` synthesis was re-run after the review fixes with the existing batch command recorded above. Result: `PASS` (exit 0). Vivado's final RAM mapping reports ten `139 x 128` block RAMs: seven slots and three images. Each maps to two `RAMB36E1` primitives, for `RAMB36E1 = 20`; the resource gate reports `DSP48_COUNT=0` and `BRAM_PRIMITIVE_COUNT=20`. No vector slot maps to LUTRAM.
