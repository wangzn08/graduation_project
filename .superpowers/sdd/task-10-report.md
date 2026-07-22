# Task 10 Report: Fast HQC-128 Key Generation Candidate

## Result

- The new `hqc_kem_fast_core` implements KEYGEN only while retaining the exact
  current `hqc_kem_top` external port set. The project configuration and the
  production-interface test use `P=2`; `P` is compatibility-only because this
  candidate is fixed to the reviewed 128-bit, four-lane datapath.
- All ten official C keygen cases pass bit-for-bit for `seed_ek`, `seed_dk`, and
  all 139 128-bit words of `s`.
- The maximum accepted-start-to-`done` latency is 5736 cycles, below the strict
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

### Independent-review follow-up RED

The follow-up fixes also began from observed failures:

- With `project_v1/sim/multikem_vectors` temporarily absent, the old runner
  compiled but failed at time 55 ns opening `case_00/kgseed.mem`.
- The continuous-squeeze test initially failed elaboration with missing
  `sq_continuous` and `sq_stop` ports on `hqc_sponge_fast`.
- The dependency-gating bench initially failed elaboration with unresolved
  `ST_MUL_ISSUE`, `ST_XOR_ISSUE`, and `product_valid_q` references.

After the fixes, the vector directory was again moved aside. The runner
compiled the pinned official C generator, regenerated exactly cases 00 through
09, and completed the full regression: `CLEAN_CHECKOUT_VECTOR_REPRO=PASS`.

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

Descriptor issue is now functional control rather than bookkeeping. The
multiplier waits in `ST_MUL_ISSUE` until `h` and `x` are valid, their owners and
the product owner are idle, the four-view memory image is ready, and no
multiplier command is outstanding. Multiplier completion explicitly commits
`product_valid_q`. XOR remains in `ST_XOR_ISSUE` until the product and `x` are
valid and all source/destination owners are available. Only then are reads
enabled and ownership transferred.

## Continuous XOF Sampling

The official order is two SUPPORT1 calls on one continuing
`SHAKE256(seed_dk || 0x01)` context. Starting `hqc_sampler_fast` a second time
clears that leaf's local byte position, so the sequencer retains the final raw
64-bit word consumed by `y` and records `y_bytes mod 8`. The `x` input bridge
replays the unused high bytes and appends bytes from the next sponge word. The
sponge is not restarted between `y` and `x`.

The sampling sponge is started in continuous-squeeze mode. It can permute and
produce further SHAKE blocks without a byte limit. Once the `x` sampler
completes, the sequencer asserts synchronous `sq_stop` while the sponge is
busy, waits for its registered `done`, and only then starts dense `h`
generation. `sq_stop` suppresses `sq_valid` in the stop cycle, so stopping
cannot create an extra apparent transfer.

The bench checks the independently derived byte counts:

```text
y = 198,201,198,198,198,198,201,198,198,198
x = 198,198,198,201,198,201,198,198,198,198
```

Every `y` count is non-word-aligned. Each case asserts that the replay path was
used, and all ten complete `s` vectors are compared. A naive word-boundary
restart therefore fails this gate.

Directed sponge coverage compares finite and continuous SHAKE output for 424
bytes, crossing the former 416-byte boundary, then stops the continuous stream
and verifies one-cycle `done`, idle recovery, and the following 200 normal
cases. Directed keygen coverage invokes the actual `align_random_word`
implementation for offsets 0 through 7.

## Keygen Regression

Final command:

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_keygen.ps1
```

Result:

```text
case 0  5722 cycles, y=198 bytes
case 1  5736 cycles, y=201 bytes
case 2  5722 cycles, y=198 bytes
case 3  5726 cycles, y=198 bytes
case 4  5722 cycles, y=198 bytes
case 5  5736 cycles, y=198 bytes
case 6  5736 cycles, y=201 bytes
case 7  5722 cycles, y=198 bytes
case 8  5722 cycles, y=198 bytes
case 9  5722 cycles, y=198 bytes
HQC FAST KEYGEN: 10/10 PASSED max_cycles=5736 non_aligned_y=10
align_offsets=8 scoreboard_gates=PASS busy_start=PASS
Errors: 0
```

The bench instantiates `P=2`. It runs case 0 once without a busy-time start and
again with the pulse; both complete in exactly 5722 cycles and both compare all
outputs. Every official case receives the active busy-time pulse. The bench
also checks one-cycle `done` and retains the strict `cycles < 5850` comparison.

A separate case 0 run force-stalls each real issue predicate in turn: invalid
`h`, occupied `h`, unready multiplier image, invalid product, invalid `x`, and
occupied XOR destination. Each forced condition holds the corresponding issue
state with no launch/read. Releasing it completes the same official vector in
5728 cycles. Continuous stop replaces the old 27-cycle fixed-window drain; the
new issue states and seed-dependent squeeze-boundary position produce the
5722--5736 measured range above.

## Leaf Coverage

The integration leaves were rerun independently:

- fast sponge: 200/200 passed plus continuous output beyond 416 bytes,
  synchronous stop, and restart recovery;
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
| Slice LUTs | 17,369 |
| Slice registers | 5,071 |
| RAMB36 | 14 |
| RAMB18 | 18 |
| BRAM tiles | 23.0 |
| DSP48 | 0 |

Hierarchy LUT leaders are multiplier 8,957, sponge 4,634, sampler 2,139, and
memory 1,048. The large `h`, `x`, product, and `s` stores all infer RAMB36. Each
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

## Unbounded Rejection Stream

SUPPORT1 rejection sampling has no deterministic finite byte bound for an
arbitrary seed. The candidate therefore no longer imposes one: continuous
squeeze supplies as many SHAKE blocks as the sampler requests, while preserving
the same context and byte alignment across `y` and `x`. The sampler determines
completion; the sequencer then stops the sponge synchronously. This removes the
former Phase-A 416-byte functional limitation rather than introducing an
unsignaled abort behavior.

## Self-Review

- `git diff --check` passes.
- Only Task 10 RTL, runner, benches, and this requested report are selected for
  the follow-up commit.
- `tmp/` remains untracked and unstaged.
- `project_v2` is neither referenced nor modified.
- `hqc_kem_top` and all old 64-bit/P-lane RTL remain unchanged.
- Assertions cover double issue, completion without outstanding work, legal
  completion state/ownership, memory-owner collision, continuous-stop legality,
  replay carry, and real multiplier/XOR source-valid and owner dependencies.
- Busy-time start is covered behaviorally by complete baseline/pulsed case0
  equivalence rather than the removed tautological internal assertion.
