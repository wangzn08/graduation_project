# Task 7 Report: Paper-Style B=128, l=4 Sparse Multiplier

## Scope

Implemented `hqc_sparse_mul_b128_l4` with the reviewed independent
`acc_raddr`/`acc_waddr` interface. The production datapath keeps all dense data
as unpacked 128-bit lane words. It does not declare a flat N-bit, 2N-bit, or
algorithm-visible 512-bit value.

Each group fetches up to four sparse indices, primes each source lane with the
ring word zero and the two words around its starting bit, and sweeps all 139
result words. A registered lookahead supplies one source word per lane per
steady-state cycle. Four registered 128-bit funnel results are XOR-reduced and
merged through the independently addressed result-RAM read/write pipeline.
Group zero ignores old result contents, so there is no clear sweep.

Modulo `x^17669-1` reduction occurs during that sweep. Windows crossing the
five-bit final word compact its meaningful bits next to word zero before the
funnel shift. Result word 138 is masked to five bits on every write. There is no
double-length product RAM and no later fold/reduction state.

## TDD RED

The testbench and ModelSim runner existed before production RTL. The first
bench-only run found and corrected multiple procedural drivers in the RAM
model. With that bench issue fixed and no Task 7 RTL present, this command was
run:

```powershell
& .\project_v1\scripts\run_modelsim_sparse_mul_b128_l4.ps1
```

It failed at elaboration with the required missing-module RED:

```text
** Error: (vsim-3033) Instantiation of 'hqc_sparse_mul_b128_l4' failed.
The design unit was not found.
```

The testbench compiled with `Errors: 0, Warnings: 0` before that elaboration
failure.

## Functional and Cycle Evidence

The final ModelSim command was:

```powershell
& .\project_v1\scripts\run_modelsim_sparse_mul_b128_l4.ps1
```

Result: PASS, exit 0. ModelSim reported `Errors: 0` and:

```text
SPARSE MUL B128 L4 TEST: PASSED (116 cases)
```

The 116 cases comprise 16 directed cases and 100 deterministic random dense
operands. Directed coverage includes weights 1, 66, and 75; sparse indices 0,
1, 127, 128, and 17668; and zero, single-bit, all-one, and alternating dense
patterns. The bench compares every one of the 17,669 meaningful result bits and
checks that result word 138 bits 127:5 are zero.

The in-bench oracle is a bit-by-bit schoolbook cyclic multiply. It does not
share source-word addressing, lookahead, boundary compaction, or funnel shifts
with the RTL. After simulation, the runner compiles the vendored official C
snapshot at `golden/hqc_c_ref/src/ref/gf2x.c` and replays every dumped
operand/result pair through `vect_mul`. Its revision pin audit belongs to Task
1 and is not asserted by Task 7. The independent replay reported:

```text
OFFICIAL C SPARSE MUL CHECK: PASSED (116 cases)
```

Accepted start-to-done cycles were 148 at weight 1, 2,500 at weight 66, and
2,794 at weight 75. The maximum is six cycles below the 2,800-cycle gate. The
141-cycle retained-operand preparation is outside this module interface and is
not included.

## Synthesis and Timing Evidence

The final isolated Vivado 2022.2 command was:

```powershell
& .\project_v1\scripts\synth_sparse_mul_b128_l4.ps1
```

Result: PASS, exit 0. The generated out-of-context harness contains one logical
`75 x 15` sparse-index store realized as four independently addressed,
synchronous, loadable distributed-RAM read images, one logical `139 x 128`
dense operand realized as four physical read images, and one logical `139 x
128` simple-dual-port result. Vivado's RAM report lists 40 `RAM64M` macros (160
LUTM sites) for the four index images and five inferred `139 x 128` memories.
Each dense/result memory maps to two `RAMB36E1` primitives:

```text
RAMB36E1_COUNT=10
RAMB18E1_COUNT=0
INDEX_RAM64M_MACRO_COUNT=40
DSP48_COUNT=0
```

The synthesis runner also rejects flat 17,669/35,338-bit declarations,
278-word intermediates, and fold/reduce state names in production Task 7 RTL.
Vivado completed synthesis, placement, physical optimization, and routing for
`xc7a200tfbg484-3` with a 6.667 ns clock. Final timing was:

```text
ROUTED_WNS_NS=0.241
CLOCK_PERIOD_NS=6.667
```

The final run had zero critical warnings and zero errors. Expected synthesis
warnings note that response-valid inputs are used by simulation assertions but
are optimized from the fixed-one-cycle production datapath. Generated reports
are under `project_v1/reports/task7_sparse_mul_*` and remain ignored build
artifacts.

## Self-Review

Reviewed the complete Task 7 source, bench, official-C checker, runners, and
synthesis harness. Confirmed the independent accumulator addresses remain
aligned across both pipeline stages, the last write commits before `done`, tail
groups suppress inactive lanes, every source/result address remains in 0:138,
and no Task 6 RTL or unrelated Task 1 path changed. The bench also changes the
live `weight` input immediately after `start`; the accepted command remains
stable because the RTL latches its weight.

The first routed implementation missed timing by 0.449 ns. Registering the four
lane shifts moved the accumulator XOR behind a pipeline boundary at a cost of
one cycle per group. A stricter clock-source run then exposed a 0.043 ns path
from source lookahead to BRAM enable. Registering the lookahead address removed
that path without adding cycles. Both fixes were rechecked by the complete
ModelSim and official-C suite before final routing.

## Concern

Phase A area is above the architecture target. Post-synthesis hierarchy reports
7,913 Total LUTs for `u_dut` and 9,282 Total LUTs for the complete isolated
harness,
versus the multiplier's 3,500-LUT target. Task 7's binding brief makes LUT a
report-only Phase A metric and defers its hard gate to Phase B, so this does not
fail the present task, but it is a significant optimization obligation for
Phase B. Function, cycle count, BRAM structure, DSP count, and routed timing all
meet their Task 7 gates.

## Review Follow-Up Evidence

The review regression was added before changing the random generators. It
compares each random dense operand against all earlier random operands and
checks every active sparse-index set pairwise for uniqueness. Running the
covering command against the re-seeding implementation produced the expected
RED:

```powershell
& .\project_v1\scripts\run_modelsim_sparse_mul_b128_l4.ps1
```

```text
generated sparse index set is not unique at weight 66/75
random dense operand N duplicates operand 0
SPARSE MUL B128 L4 TEST: FAILED (173 failures)
Errors: 174
```

The bench now seeds `$urandom` exactly once, advances the generator without a
seed argument, rejects duplicate random sparse indices while retaining the
directed indices 0, 1, 127, 128, and 17668, and requires exactly 100 distinct
random dense operands. The wait condition is now `cycles < MAX_CYCLES`, so a
completion observed at cycle 2800 is accepted and cycle 2801 is not. The final
covering run was:

```powershell
& .\project_v1\scripts\run_modelsim_sparse_mul_b128_l4.ps1
```

```text
vlog: Errors: 0, Warnings: 0
vsim: Errors: 0, Warnings: 1 (expected -novopt deprecation)
SPARSE MUL B128 L4 TEST: PASSED (116 cases)
weight 1: 148 cycles; weight 66: 2500 cycles; weight 75: 2794 cycles
OFFICIAL C SPARSE MUL CHECK: PASSED (116 cases)
exit 0
```

The synthesis harness replaced its constant lane values with four physical
`75 x 15` stores. Host writes load all four replicas, and each synchronous read
uses that lane's DUT-driven `idx_addr`. The script gates the expected 40
`RAM64M` macros so the address-to-store path cannot disappear unnoticed. The
final covering run was:

```powershell
& .\project_v1\scripts\synth_sparse_mul_b128_l4.ps1
```

```text
VIVADO_HIER_TOTAL_LUTS_HARNESS=9282
VIVADO_HIER_TOTAL_LUTS_DUT=7913
RAW_LUT_PRIMITIVE_COUNT_HARNESS=9956
RAW_LUT_PRIMITIVE_COUNT_DUT=8615
RAMB36E1_COUNT=10
RAMB18E1_COUNT=0
INDEX_RAM64M_MACRO_COUNT=40
DSP48_COUNT=0
ROUTED_WNS_NS=0.241
CLOCK_PERIOD_NS=6.667
exit 0; 0 critical warnings; 0 errors
```

The generated synthesis harness and ModelSim case/checker files were removed
after verification. The unrelated Task 1 paths were neither edited nor staged.

## LUT Reporting Correction

The earlier `HARNESS_LUT_COUNT` and `DUT_LUT_COUNT` fields came from raw
`get_cells` queries whose `REF_NAME` begins with `LUT`. Those values count LUT
primitive cells and are not Vivado's hierarchical `Total LUTs`; using them as
the area headline was incorrect. The synthesis script now parses the `Total
LUTs` column from its generated `report_utilization -hierarchical` table and
publishes the raw cell counts only under explicitly diagnostic names.

The corrected covering run was:

```powershell
& .\project_v1\scripts\synth_sparse_mul_b128_l4.ps1
```

Result: PASS, exit 0. An independent extraction from
`task7_sparse_mul_utilization.rpt` was compared with the regenerated gate file:

```text
REPORT_TOP_TOTAL_LUTS=9282
GATE_TOP_TOTAL_LUTS=9282
REPORT_DUT_TOTAL_LUTS=7913
GATE_DUT_TOTAL_LUTS=7913
GATE_REPORT_LUT_MATCH=PASS
```

The complete corrected gate evidence is:

```text
VIVADO_HIER_TOTAL_LUTS_HARNESS=9282
VIVADO_HIER_TOTAL_LUTS_DUT=7913
RAW_LUT_PRIMITIVE_COUNT_HARNESS=9956
RAW_LUT_PRIMITIVE_COUNT_DUT=8615
RAMB36E1_COUNT=10
RAMB18E1_COUNT=0
INDEX_RAM64M_MACRO_COUNT=40
DSP48_COUNT=0
ROUTED_WNS_NS=0.241
CLOCK_PERIOD_NS=6.667
```

No RTL, testbench behavior, or unrelated Task 1 path changed in this reporting
correction.
