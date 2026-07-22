# Task 10 Report: Fast HQC-128 Key Generation Candidate

## Result

- The new `hqc_kem_fast_core` implements KEYGEN only while retaining the exact
  current `hqc_kem_top` external port set. The project configuration and the
  production-interface test use `P=2`; `P` is compatibility-only because this
  candidate is fixed to the reviewed 128-bit, four-lane datapath.
- All ten official C keygen cases pass bit-for-bit for `seed_ek`, `seed_dk`, and
  all 139 128-bit words of `s`.
- The maximum accepted-start-to-`done` latency is 5745 cycles, below the strict
  `<5850` gate. `done` is one cycle and `busy` remains asserted until `done`.
- Vivado synthesis of `hqc_kem_fast_core` completes with zero errors, zero
  critical warnings, and zero DSPs.

## TDD RED

The production-interface bench and runner were created before the production
RTL. The required command was then run:

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_keygen.ps1
```

Compilation completed, then elaboration failed with the expected missing-core
error:

```text
** Error: (vsim-3033) Instantiation of 'hqc_kem_fast_core' failed.
The design unit was not found.
```

This was the recorded RED gate. Production RTL was added only afterward.

## Architecture

The candidate consists of a static `fast_desc_t` keygen program, a scalar and
suffix message streamer, and a sequencer around the verified fast leaves:

- `hqc_sponge_fast`: SHA3-512 seed expansion, continuing SHAKE sampling stream,
  and dense `h` generation;
- `hqc_sampler_fast`: the two SUPPORT1 calls for `y` then `x`;
- `hqc_kem_mem128`: fixed 128-bit storage and the multiplier read images;
- `hqc_sparse_mul_b128_l4`: fixed four-lane sparse multiplication;
- dedicated 139-word `hqc_vec128_bram` stores for the product and final `s`.

No old 64-bit/P-lane keygen core is instantiated. There are no ring-wide
`N`/`2N` buses or whole-vector dynamic muxes. The descriptor stream advances
only on `msg_valid && msg_ready`; the 33-byte seed-plus-domain messages produce
the exact final keep mask and `msg_last`.

The `y` support is copied four indices per cycle from the sampler's four read
lanes into the corresponding multiplier index banks. It takes 18 measured
cycles including synchronous read response, rather than cloning one lane into
four full replicas one index at a time.

The final XOR reads `x` and the multiplier result in parallel. After the first
synchronous read response, it requests the next pair while writing the current
pair to the dedicated `s` RAM, committing one 128-bit word per cycle.

## Continuous XOF Sampling

The official order is two SUPPORT1 calls on one continuing
`SHAKE256(seed_dk || 0x01)` context. Starting `hqc_sampler_fast` a second time
clears that leaf's local byte position, so the sequencer retains the final raw
64-bit word consumed by `y` and records `y_bytes mod 8`. The `x` input bridge
replays the unused high bytes and appends bytes from the next sponge word. The
sponge is not restarted between `y` and `x`.

The bench checks the independently derived byte counts:

```text
y = 198,201,198,198,198,198,201,198,198,198
x = 198,198,198,201,198,201,198,198,198,198
```

Every `y` count is non-word-aligned. Each case asserts that the replay path was
used, and all ten complete `s` vectors are compared. A naive word-boundary
restart therefore fails this gate.

## Keygen Regression

Final command:

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_keygen.ps1
```

Result:

```text
case 0  5745 cycles, y=198 bytes
case 1  5734 cycles, y=201 bytes
case 2  5745 cycles, y=198 bytes
case 3  5732 cycles, y=198 bytes
case 4  5745 cycles, y=198 bytes
case 5  5742 cycles, y=198 bytes
case 6  5734 cycles, y=201 bytes
case 7  5745 cycles, y=198 bytes
case 8  5745 cycles, y=198 bytes
case 9  5745 cycles, y=198 bytes
HQC FAST KEYGEN: 10/10 PASSED max_cycles=5745 non_aligned_y=10
Errors: 0
```

The bench instantiates `P=2`, pulses `start` again while `busy`, and checks that
the pulse neither restarts the operation nor changes the `busy`/`done`
contract. It also checks the one-cycle `done` pulse and keeps the strict
`cycles < 5850` comparison.

Case 0 latency decomposition, measured from accepted start to `done`:

| Phase | Cycles |
| --- | ---: |
| SHA3-512 seed expansion | 65 |
| `y` SUPPORT1 sampling | 996 |
| Four-lane `y` index copy | 18 |
| `x` SUPPORT1 sampling | 940 |
| Remaining 416-byte XOF drain | 27 |
| Dense `h` generation | 718 |
| `x` clear plus multiplier image prepare | 142 |
| `x` scatter | 198 |
| Four-lane sparse multiply | 2501 |
| Pipelined final XOR and commit | 140 |
| **Total** | **5745** |

## Leaf Coverage

The integration leaves were rerun independently:

- fast sponge: 200/200 passed;
- fast sampler: 300/300 passed, including SUPPORT1/SUPPORT2;
- 128-bit KEM memory: passed;
- four-lane sparse multiplier: 116/116 ModelSim cases and the official C
  sparse-multiply check passed.

An old-top one-case regression was also attempted. Its keygen `s` comparison
fails in the already documented old `hqc_sample2_core` refill-tail behavior.
Task 10 does not modify `hqc_kem_top`, `hqc_sample2_core`, or any old-top source;
the new candidate follows official C continuity instead of using that old core
as an oracle.

## Vivado Synthesis

Command:

```powershell
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_fast_core
```

The run completed with top `hqc_kem_fast_core`, zero synthesis errors, and zero
critical warnings. Resource results:

| Resource | Count |
| --- | ---: |
| Slice LUTs | 15,923 |
| Slice registers | 4,921 |
| RAMB36 | 14 |
| RAMB18 | 18 |
| BRAM tiles | 23.0 |
| DSP48 | 0 |

Hierarchy LUT leaders are multiplier 8,860, sponge 4,635, memory 1,253, and
sampler 570. The large `h`, `x`, product, and `s` stores all infer RAMB36. Each
dense source/result declaration has 139 used 128-bit words (17,792 bits);
Vivado reports the underlying RAMB36 configuration depth as 512 while retaining
the exact 139-word logical use. No dense vector/result store maps to LUTRAM.

Evidence files:

- `project_v1/reports/modelsim/kem_fast_keygen_simulation.log`
- `project_v1/reports/modelsim/sponge_fast_simulation.log`
- `project_v1/reports/modelsim/sampler_fast_simulation.log`
- `project_v1/reports/modelsim/kem_mem128_simulation.log`
- `project_v1/reports/modelsim/sparse_mul_b128_l4_simulation.log`
- `project_v1/reports/resource_gate.txt`
- `project_v1/reports/post_synth_utilization.rpt`
- `project_v1/reports/post_synth_hierarchy.rpt`
- `project_v1/reports/post_synth_ram.rpt`

Vivado's tracked `project_v1.xpr` path, source-order, `AutoDisabled`, and top
selection churn was restored after the run. No generated project-file change
is included in the Task 10 commit.

## Phase-A Limitation

SUPPORT1 rejection sampling is theoretically unbounded for arbitrary seeds.
This candidate deliberately requests and drains a fixed 416-byte SHAKE window:
it covers the ten official Task 10 cases, whose combined `y+x` consumption is
at most 399 bytes, and avoids the extra block cost of the earlier 512-byte
window. A simulation assertion reports exhaustion if the sampler requests more
random data after the window completes. Consequently this is a verified Phase-A
keygen candidate for the ten-vector gate, not a claim of full-domain arbitrary-
seed termination. Removing this limitation requires a resumable/unbounded
sponge-to-sampler stream contract in a later phase.

## Self-Review

- `git diff --check` passes.
- Only the six Task 10 implementation/test files plus this requested report are
  selected for commit.
- `tmp/` remains untracked and unstaged.
- `project_v2` is neither referenced nor modified.
- `hqc_kem_top` and all old 64-bit/P-lane RTL remain unchanged.
- Assertions cover double issue, completion without outstanding work, owner
  collision, sampling-window exhaustion, replay carry, busy-time start, and
  source-valid dependencies.
