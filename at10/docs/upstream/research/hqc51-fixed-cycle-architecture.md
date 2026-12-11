# HQC-1 Fixed-Cycle Architecture Goal

## Release Gates

Use the pinned HQC v5.1 C and vectors, Artix-7 xc7a200tfbg484-3,
and the existing seed-format KEM. An 8-lane implementation is a
comparison, not an architecture requirement. Require one routed
point with <=20000 LUT, <=13000 FF, <=20 BRAM36 equivalents,
DSP0, clean 175 MHz OOC setup and hold, and AT <=700 eSlice-ms.
The RS-RM decoder keeps its separate correction, resource and
1100/450 first/last accepted word to message goals. Confirm the
same-board and same-spec comparison boundary before claiming a gain.

Use a single public latency per mode from accepted start to first
done after input loading. Count seed expansion and regeneration
for seed-format decapsulation. Document tentative allocations of
2400/4100/6700 clocks for KeyGen/Encaps/Decaps, the latter also for
FO rejection. These sum to 13200 clocks and would give 696.96
eSlice-ms when the LUT/BRAM gate is saturated (9240 eSlice),
not measured AT. The independent caps remain 3000/5100/8000 and
neither test latency ranges nor a sample maximum are acceptance.

## Timing And Leakage Contract

Compare traces under the same public inputs, reset and handshake
schedule and different secrets. Require an exact done edge and
audit busy, ready, rd_valid, output publication, and any timeout or
error behavior. Do not count precomputation as free or use a
data-dependent completion, reset or retry. Treat clocked memory
address/enable dependence as a distinct concern: public cycle count
does not establish constant address traces, and neither proves
power/EM resistance.

[HQC v5.1 sections 3.3, 3.4 and 3.7](https://pqc-hqc.org/doc/hqc_specifications_v5.1.pdf)
specify uncapped rejection in SampleSupport1 and reconstruction in
seed-format Decaps. For any finite budget there are abstract XOF
streams whose entire prefix rejects; the algorithm supplies no
worst-case bound. This is a stream-level argument, not a proof that
a particular finite SHAKE seed reaches such a prefix. An all-seed
bound would require evidence about the actual deterministic
instantiation. A capped sampler changes semantics on exhaustion
and needs an explicit failure contract and reviewed probability
model before it can be considered. Prepared-key timing is a
separate metric including an explicit setup stage, not a substitute
for seed-format timing. Neither change is enabled here.

The existing matched joint corpus shows KeyGen 2761..2769,
Encaps 4958, and valid/FO Decaps both 9682..9690. Identical min/max
across two classes is not an exact completion cycle. The thesis
checker now fails closed: it shows observed equality separately
from the missing design-level guarantee. `EmpiricalPointPass`
is diagnostic; `WholeKemPointPass` cannot pass until a design-level
deadline/noninterference evidence gate is integrated.

### Result Publication Screen

An optional `joint_output_isolation` preset prevents the raw result
ports from reflecting partial writes while busy and before done.
It also clamps the vector read data when not valid. Test assertions
check both ready signals and the result/read ports during execution.
Six official-vector cases per mode, including paired FO rejections,
pass at unchanged issue-to-done cycles and unchanged final bytes.
`-Cases 1 -Encaps -Profile` compares the port trace from the same
vector across `joint` and `joint_output_isolation`. The original
key bus is already nonzero at cycle 734 while done is at 4958.
The isolated key remains zero until that same 4958 edge.

The guard only enforces a cycle-level publication boundary; the
completion edge itself still varies with secret inputs. The legacy
`seed_dk` debug port remains available to a trusted host after done
for current test compatibility. It is not a public standard KEM
output and must not be routed to an untrusted interface. No glitch,
power/EM or internal address noninterference claim follows from the
port clamp. This preset has only simulation evidence.

### Finite SHAKE Proof Obligation

For the Decaps commit-overlap preset, the modeled rectangular
budget of 202 Y attempts and 552 X attempts gives a sufficient
prefix predicate over the actual seeded SHAKE stream. For each
legal seed, decode the first 2262 bytes (`3 * (202 + 552)`) as
official Support1 candidates. Starting with an empty set, Y must
reach weight 67 within 202 candidates; let `t` be its first
completion index. Restart the accepted-position set for X, but
start at candidate `t + 1`, not at candidate 203. X must reach
weight 67 within its next 552 candidates. This reads at most 17
SHAKE256 rate blocks; those blocks are a verification horizon,
not a limit imposed on the running sampler.

The model reports `X_BUDGET_MIN=552 X_BUDGET_MAX=552` across
all modeled first Y completions from 67 through 202. Using Y's
actual completion index to choose an X budget does not reduce the
17-block proof horizon under this calendar.

The exact seed domain is the 256-bit KEM master seed, not the
256-bit SHAKE input already derived for Support1. In the pinned
C, `src/common/hqc-kem.c` rederives `seed_pke` by squeezing the
first 32 bytes of SHAKE256 on the master seed followed by the
one-byte `PARAM_K`. `src/ref/hqc.c` then calls `hash_i` and
initializes the Support1 XOF on the resulting `seed_dk` alone.
The SHAKE stream is not reinitialized between Y and X.

A solver can first allow arbitrary `seed_dk` to avoid encoding
the two derivation hashes. UNSAT on that larger input set implies
UNSAT on the reachable subset. SAT on that larger set does not
give a legal Decaps input: lift the failing predicate back through
the actual derivation or supply a KEM master-seed witness before
classifying it as a legal counterexample. This is an abstraction
for verification only; it does not change the RTL key format.

The exact derived-seed query script is
`project_v1/scripts/prove_hqc51_support1_y.py` (Z3 Python bindings).
Use `--self-test` to cross-check concrete SHAKE and set predicates.
The default query tests a miss on Y; `--x-after t` tests an X
miss when Y's 67th distinct accepted candidate occurs exactly
at position `t`. Covering this abstraction requires UNSAT for Y
and for all 136 X partitions (`67 <= t <= 202`). SAT returns 1
and replays the concrete derived seed; UNKNOWN returns 2. The
initial full-round five-second checks of Y and X-after-67 both
timed out. They do not establish any SHAKE bound.

Use `--master` to include both official seed-derivation hashes in
the query. The self-test compares the resulting seed and sponge
bytes against `hashlib`. The initial master-seed Y query timed out
at ten seconds and returned exit code 2, not a proof or witness.
On the same 606-byte master-seed Y query with Z3 5.4.1 and a
12-second limit, both the default and `--bitblast` pipelines
returned UNKNOWN. With `--stats`, the explicit pipeline reported
2,829,493 SAT variables and over 10.9 million clauses, with peak
memory 3,576.89 in Z3's reported memory units versus 323.19 for the
default. Neither run reported a search conclusion. Do not treat
this one time-boxed comparison as a complexity lower bound.

`--master --barrett --export-smt2 PATH` writes the exact Y query
without solving. The shared 34,745,548-byte export parsed in both
Z3 and cvc5 1.4.2, with 11,964 assertions. cvc5's parse took 2.38
seconds. Its check did not return even after over 60 seconds of
observed wall time with `tlimit-per=12000`, so the process was
interrupted externally. This is not a solver-reported UNKNOWN,
SAT, or UNSAT result.

An UNSAT result for the negation with exact SHAKE initialization,
domain separation, byte order and candidate filtering would prove
this sufficient predicate. A satisfying seed would first be a
counterexample to the rectangular budget only; replay it in the
pinned C and RTL, because the real calendar can have extra slack
outside that rectangle. A successful prefix proof would still
need an independent RTL guarantee that this budget suffices under
all legal downstream schedules. Neither the predicate nor the
current witness tests establishes either universal guarantee.

### Shared-Ciphertext Deadline Counterexample

The pinned C exporter now mutates one V byte of KAT 0, keeping U
canonical, and uses that same ciphertext with all 100 official
secret seeds. Each output is checked against upstream Decaps and
explicit `H_J`. To choose two test keys it replays portable
SHAKE in three-byte steps until the complete C state matches
the state left by the real Support1 call. No acceptance logic is
reimplemented and the diagnostic search limit is not an RTL cap.
The resulting pair is KAT secret seeds 0 and 21.

ModelSim resets before each secret, applies the same ciphertext,
and checks the C residual, key reconstruction and FO fallback.
On `joint_fo_retire`, `y` consumption is 201 vs 204 bytes,
`x` is 201 for both, and Decaps takes 9395 vs 9403 clocks.
The eight-clock gap is already present at `ST_X_SAMPLE`
(1373 vs 1381), before either product or the codec starts.
Two functional passes therefore yield one deadline failure.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_fo_retire -Decaps -Cases 2 -Profile -SameCiphertext -RequireSameCycles
```

The command is expected to fail on this preset. Omit
`-RequireSameCycles` for a functional run that retains the
counterexample in its log and records the fixture hashes.
Equality on this pair alone would not prove deadline
noninterference for all inputs or address behavior.

### Encaps Release Slot and Support1 Bound

`joint_enc_deadline` separates public release from internal
completion for Encaps. On the accepted start edge the age is
zero, and increments to 5000 regardless of internal progress.
The sequencer retains its completed state through the release
edge. `done` and host reads require both the public slot and a
committed result. The output guard holds read data, valid and
the key at zero while busy. On a late result the hardware keeps
computing and releases it late; simulation flags a contract
failure. No wrong key, timeout signal, or false completion
is substituted. Only conditional release is guaranteed by
construction: the datapath must still be shown to finish by
the slot for every allowed input and reset/handshake contract.
Internal address/enable traces are a separate audit.

A fixed count can be assigned to the Support2 random draws
used in Encaps. It cannot be imported into the Support1
calls used by KeyGen and seed-format Decaps while preserving
the official seed-to-key mapping. On an abstract Support1
input stream any all-zero prefix leaves the sampler at one
accepted index. Thus no finite prefix guarantees completion on
all abstract streams. This does not exhibit a finite SHAKE seed
with that prefix or prove a deadline on the actual seed space.

The deadline model counts incomplete independent uniform
24-bit prefixes exactly. At k accepted indices in the current
67-index job, there are `floor(2^24 / 17669) * (17669-k)`
progressing words. Across the two jobs, resets of the accepted
count occur at the original stream boundary. For a 192-candidate
combined prefix, log2 of the modeled miss probability is
-342.793. A nonzero ideal-model tail is not an all-seed
guarantee or evidence that the real SHAKE instantiation fails at
that budget; translating candidate limits to clocks also
requires verified service bounds. No cap is added to RTL.

ModelSim passed all 100 original Encaps KATs at exactly cycle
5000, with the key sealed until that edge. A follow-up regression
drives valid U/V read addresses while busy and monitors the
internal commit edge separately from publication: six cases
commit at 4958 and release at 5000 with no early read response. Holding the
write-pending flag high across the deadline is an intentional
negative test: it must hit the missed-release assertion, not
produce a PASS marker. KeyGen and the shared-ciphertext Decaps
pair still execute; the latter still falsifies a fixed deadline.

Vivado 2022.2 synthesized the release preset to 28801 LUT,
17814 FF, 24 BRAM36 equivalents, DSP0 and no latches.
This is a synthesis result, not a routed point.

The same-key Encaps test generates a second ciphertext with the
pinned C implementation, reuses exactly the same loaded public
key, and changes the message and salt draws. Both transactions
commit at 4958 and release at 5000. The selected sequencer state,
sponge/sampler/multiplier/codec done flags and host write-pending
flag match cycle by cycle. Active multiplier source addresses
or read enables first differ at cycle 1730. These are separate
observations on a pair of fixtures: equal control is not proof
of identical addresses, and neither test establishes all-input
noninterference.

```powershell
python project_v1/scripts/model_hqc51_support1_deadline.py
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_enc_deadline -Encaps -Cases 100 -Profile
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_enc_deadline -Encaps -Cases 1 -InjectLateCommit
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_enc_deadline -Encaps -Cases 2 -SameEncapsKey -Profile
```

## Replacement Multiplier Screen

Secret support-indexed accesses of the sparse engine are not made
public by padding done. Screen dense arithmetic with a public
calendar before implementing memory, ring reduction and integration.
For four sequential products and 2000 other clocks under the
8000-clock cap, `report_hqc51_dense_work_budget.ps1` shows that a
139-word, 128-bit uneven Karatsuba recursion uses 3307 leaf products
per multiply (recurrence 2*T(ceil(n/2))+T(floor(n/2))). At least
three unit-II 128-bit leaves are required in this idealized schedule.
The leaf probe tests actual area/frequency before adding operand
movement, transforms and reduction; these costs are not included
in the arithmetic estimate.

```powershell
./project_v1/scripts/report_hqc51_dense_work_budget.ps1
./project_v1/scripts/run_modelsim_hqc51_dense_leaf_probe.ps1
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_hqc51_dense_leaf_probe.tcl
```

The fixed four-stage leaf passed all 16384 basis pairs and 1024
random pairs at one input per clock. The OOC wrapper adds a test
launch register so the first arithmetic stage is timed as an
internal path. It is not a complete multiplier or KEM.

Vivado 2022.2 measured one leaf at 4266 LUT, 2298 FF, no BRAM
or DSP, WNS +0.974 ns and WHS +0.066 ns at 175 MHz OOC, with
zero setup/hold violations and zero routing errors. Three
copies extrapolate to 12798 LUT before memory, transforms or
reduction; this is not a synthesis of the complete multiplier.
Do not replicate this leaf as the main direction. Compare a
lower-work multiplication decomposition with measured operand
bandwidth, or explicitly separate a sparse timing-only baseline
from an address-independent candidate. Neither policy resolves
the SampleSupport1 deadline on its own.

### Width And Decomposition Sweep

All rows below are isolated lanes in the same registered OOC
harness, not complete multipliers. All pass timing and route
integrity at 175 MHz without DSP or BRAM.

| Word/base bits | Pipeline stages (without launch) | LUT | FF | WNS (ns) |
| --- | ---: | ---: | ---: | ---: |
| 32/16 | 2 | 404 | 223 | +2.203 |
| 64/16 | 3 | 1307 | 725 | +1.512 |
| 128/4 | 6 | 4285 | 5214 | +1.131 |
| 128/8 | 5 | 3954 | 3513 | +1.207 |
| 128/16 | 4 | 4266 | 2298 | +0.974 |
| 128/32 | 3 | 4833 | 1461 | +1.113 |
| 256/16 | 5 | 13382 | 7145 | +0.281 |

Query `report_hqc51_dense_work_budget.ps1 -IncludeRoutedLeaf`
to recompute projected arithmetic for any nonmultiply reserve.
Changing the base width alone does not reduce the recursive
ring workload. With two thousand other clocks, the baseline
32-bit schedule needs 20 issue lanes and projects 8080 LUT
before coefficient storage and XOR movement.

For three binary chunks, a GF(4) evaluation at omega determines
the conjugate value at omega squared. Together with 0, 1 and
infinity, there are three binary products and one extension
product (three binary products), six instead of seven. The
96-bit fixed pipeline passes all 9216 basis pairs and 1024 random
pairs at one input per clock. The dynamic program chooses fixed
splits from public word counts only. For 553 words it lowers
leaf products from 29443 to 25173 (14.5%), and for 139 words
from 3307 to 2817 (14.8%). The six-product probe validates
arithmetic, not the cost of a complete tree schedule. The
17-lane 32-bit projection is 6868 LUT before state, bandwidth,
transforms and reduction; it is not a measured ring multiplier.
At the tighter 6700-clock design allocation, with the same 2000
other clocks, the 128-bit hybrid still needs three lanes.

The two 96-bit OOC probes include the same launch registers:

| 96-bit architecture | Stages after launch | LUT | FF | WNS (ns) |
| --- | ---: | ---: | ---: | ---: |
| Padded binary Karatsuba | 4 | 2801 | 1606 | +1.451 |
| GF(4) three-way | 3 | 2936 | 1321 | +1.290 |

Both pass 10240 tests, have WHS +0.066 ns, no setup/hold
violations, no routing errors and no DSP/BRAM. A naive fully
parallel three-way leaf therefore trades 135 extra LUT for 285
fewer FF and one fewer stage. Retain the six-product identity
for screening a **shared** engine with scheduled transforms,
not as evidence of LUT savings from a replicated implementation.
For reproducibility use simulation switches `-Toom3` and
`-Padded96`, and route arguments `16 96 toom3` and
`16 96 binary`. The next schedule needs explicit scratchpad
ports and live ranges before its issue-rate projection can be
credited to the ring multiplier.

### Complete Ring Model And Shared Tile

The executable memory schedule computes the full
`GF(2)[X]/(X^17669-1)` product. It allocates input, output and
recursive scratch spans in a public order, visits one subtree at
a time, and reuses dead spans. The root writes directly to its
unreduced output; the final fold handles the five-bit partial word.
Results are checked against a direct polynomial calculation and
the pinned official C `vect_mul`. The byte contents of the
operands are not part of the address decisions. Each configuration
records a hash of every scratchpad read/write address and direction,
and compares the hash across its corner and randomized vectors.
This is evidence about the *modeled memory path*, not noninterference
of physical switching, C checker execution or the KEM.

With no tile fusion, each recursive XOR evaluation uses its own
workspace. The resident variant reads a small subtree's operands
once and retains its intermediate data locally. Fusing those
inputs avoids writing terminal XOR operands to scratch. First-touch
then removes the zero-fill write and the first read for each
accumulator word. The first-touch tag is determined by planned
addresses, never by whether the data bits happen to be zero.

| Hybrid word size / optimization | Peak scratch bits | 8-bank port floor | 16-bank port floor |
| --- | ---: | ---: | ---: |
| 128, one word resident | 140544 | 6654 | 3431 |
| 128, four words resident | 139520 | 3121 | 1567 |
| 128, four words + fused input | 138752 | 2898 | 1474 |
| 128, four words + fusion + first-touch | 138752 | 2435 | 1243 |
| 256, four words + fusion + first-touch | 135168 | 779 | 404 |

Each floor is for one ring multiply: the worst per-bank
read/write count with word addresses striped by bank, 1R+1W per
bank per clock, and arbitrary service order. The table excludes
initial operand placement (including it gives the same numbers),
as well as arithmetic issue, crossbar stalls, response
distance, dependency ordering, and local tile storage. 16
independent 128-bit banks do not fit a 20-BRAM36 KEM if each bank
uses the existing two-tile width mapping. Hypothetical two-phase
service on eight banks gives ceil(2435/2)=1218 core clocks for
one 128-bit multiply before other costs. This floor alone is
above the example 1175-clock per-product allocation from 6700
minus 2000 nonmultiply clocks, divided over four products.
Neither bank-count multiplication nor two-phase service is an
implemented clock or storage proof.

The shared ternary tile separates the arithmetic question from
that port question. It issues the six GF(4) interpolation products
using two physical leaf lanes over three deterministic phases.
One accepted 3-word pair yields one full polynomial product with
no data-dependent early completion. The 32-bit and 128-bit chunk
variants each pass 1024 directed/random products with periodic
input gaps, an exact initiation interval of three in a burst,
and five/seven stages respectively. The module does not implement
the four-word tile branch, scratchpad arbitration, or a ring
reduction. Local state is not included in the table of scratch bits.

| Chunk bits (3 chunks/input) | II | LUT | FF | WNS (ns) | WHS (ns) |
| --- | ---: | ---: | ---: | ---: | ---: |
| 32 | 3 | 1049 | 1149 | +0.522 | +0.088 |
| 128 | 3 | 8823 | 7423 | +0.142 | +0.079 |

The two 175 MHz routes include a one-entry launch register,
DSP0/BRAM0, no setup/hold violations and zero routing errors.
Tests also reset in flight at each pre-result offset and check
that the aborted tile never publishes a result. At 32 bits
the lower area per tile comes with lower throughput: three shared
tiles would use an extrapolated 3147 LUT at the full 2936-LUT tile's
issue rate, even before an inter-tile scheduler. At 128 bits the
whole ring has not been routed; the 8823 LUT is just the arithmetic
tile and launch interface.

At 128 bits the four-word resident model issues 420 three-word
and 33 four-word tiles per ring product. The total is 2817
128-bit leaf products, so even two one-issue-per-cycle leaves
cannot do that work in fewer than 1409 clocks. With four ring
products and the illustrative 2000 nonmultiply clocks, the
arithmetic floor for the modeled engine is 7636 clocks. That
leaves only 364 clocks under the hard 8000 cap, before proving
the overlap of memory, transforms and leaf issue. This screen
does not justify building the full tree unchanged.

```powershell
./project_v1/scripts/run_hqc51_dense_calendar.ps1 -Width 128 -FuseTileInput -FirstTouch
./project_v1/scripts/run_hqc51_dense_calendar.ps1 -Width 256 -FuseTileInput -FirstTouch
./project_v1/scripts/run_modelsim_hqc51_dense_shared_tile.ps1 -Width 128
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_hqc51_dense_shared_tile.tcl -tclargs 128
```

## Public-Address Support2

This independent HQC-1 index engine implements the same range map
and reverse duplicate repair as the pinned C. It replaces
secret-position bitmap probes with a broadcast comparison against
the stationary raw candidates. Receive and retire addresses are
input-count and reverse-index counters; equality changes only stored
data. A tagged valid bit is not an index-dependent address lookup.

For each pending slot i, its flag equals the OR of comparisons of
raw[i] with all retired corrected outputs. Processing i selects raw[i]
if the flag is clear, and i otherwise. This exactly follows the
reverse correction; every later corrected output j is >=j, so
i cannot conflict with a later element. In the one-cycle retirement
schedule the current commit is not yet reflected in the flag for
i-1. A comparison with the prefetched raw[i-1] explicitly forwards
that missing term. The remaining read addresses advance by public
one/two-index lookahead. Retired flags may still update; they are
never consulted again.

All variants match 300 pinned Support2 sets and three directed
sets, including a replacement chain, all distinct low positions
and many repeats of the top position. The test also aborts during
range mapping and restarts, and compares the control/address
trace of twin instances receiving different words at identical
public valid edges, including a fixed seven-cycle gap test.

| Architecture | Retire interval | Clocks | Routed LUT | FF | WNS / WHS (ns) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Staged decode, select, commit | 3 | 307 | 1373 | 1593 | +0.699 / +0.153 |
| Combined decode/select | 2 | 231 | 1347 | 1576 | +0.631 / +0.126 |
| Prefetch + current-commit forwarding | 1 | 157 | 2146 | 1605 | +0.463 / +0.037 |
| Single prefetch port + current-commit forwarding | 1 | 157 | 1371 | 1596 | +0.536 / +0.104 |

Clocks are accepted start to done at continuous 32-bit valid.
All four Vivado 2022.2 Artix-7 OOC routes pass setup and hold at
175 MHz with zero routing errors, DSP0 and BRAM0. They include
the same registered source wrapper. The single read port saves
775 routed LUT relative to the multiple-read streaming variant,
without changing its functional or timing boundaries.

The single-port variant carries a separate public descending
prefetch counter, verified against the expected current, next
or following index at each read. All states now use one raw
array read expression; there is no data-dependent address
arbitration. The first candidate has no prior corrected outputs,
so it needs no separate duplicate flag read.

These are sampler-local cycles, not KEM cycles. The existing
replay/bitmap test has a different input boundary, 64-bit replay
and optional dense-vector readback. The new engine does not
perform dense scatter or replace the sampler in the baseline.
Integration must handle all three public jobs r2/e/r1, the source
cadence and the dense consumers under the same leakage contract.
The result does not change the uncapped Support1 issue or provide
power/EM protection.

```powershell
./project_v1/scripts/run_modelsim_hqc51_support2_public.ps1 -SinglePrefetch
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_hqc51_support2_public.tcl -tclargs 3
```

### KEM R2 Integration

The opt-in `joint_public_r2` variant at `f23709e` sends exactly
38 replay words through a low-half/high-half adapter to the
public-address engine. The existing grouped index store receives
the descending commits. The legacy sampler continues to handle
Support1, e and r1. One hundred pinned cases per operation pass:
KeyGen 2761..2769, Encaps 4958, Decaps and matched FO rejection
9358..9366 clocks. Decaps saves 324 clocks at both range endpoints
against the archived joint control; Encaps retains its H overlap.
The spread is still eight clocks and is not an exact deadline.

Synthesis (not routing) reports 29866 LUT, 19378 FF, 24 BRAM36
equivalents, DSP0 and no latches. The instance uses 1051 LUT;
the archived joint synthesis at a different revision has 28547 LUT.
The +1319 LUT comparison is against that archived result, not a
same-revision physical A/B. Do not promote the additional sampler
as the area-qualified configuration.

### Public Dense Support Conversion

Scan the 553 output 32-bit rows in public order. Stationary slot
comparators match the upper bits to the row; a factored 4x8 one-hot
decode sets the bits, rather than a scatter RAM at a secret address.
The independent converter takes 630 clocks from start with
continuous index valid and routes to 1564 LUT, 2054 FF and WNS
+0.907 ns at 175 MHz. The packer is tested separately in simulation:
it returns 139 words, including the final zero-padded five-bit
tail, at public addresses. It is not included in the OOC counts.

Each chain passes 200 pinned e/r1 sets and the twin control/address
check. The copied version stores the final index projections in
the converter. Retained writeback replaces each raw index with its
corrected value. The repair-flag variant instead freezes a slot's
duplicate flag when the slot retires. For a repaired slot g the
converter emits bit g at a public row; otherwise it emits the
original raw position. A retire-time assertion checks the retained
raw/flag pair decodes to the actual output. No data-conditioned
RAM address is introduced by the dense expansion.

| Chain OOC, 175 MHz | 32-bit completion clocks | LUT | FF | WNS / WHS (ns) |
| --- | ---: | ---: | ---: | ---: |
| Copied projections | 711 | 2883 | 3636 | +0.230 / +0.147 |
| Retained with writeback | 712 | 4022 | 1952 | +0.523 / +0.153 |
| Retained repair flags | 712 | 3456 | 1952 | +0.440 / +0.098 |
| Retained flags, explicit LUT6 reduction | 712 | 3185 | 1952 | +0.221 / +0.150 |

All routes have zero setup/hold violations and routing errors,
BRAM0 and DSP0. Repair flags save 566 LUT against retained
writeback; against copied indices they save 1684 FF but add
573 LUT. These OOC routes do not prove the complete KEM gate.
The explicit Artix-7 LUT6 groups three gated slot contributions
per primitive and saves a further 271 LUT without a cycle or FF
change. The 200-case ModelSim run uses the UNISIM LUT6 model and
checks dense and packed output, not an inferred simulation clone.
Use `-Packed` in the dense support runner and `-tclargs packed`
in the OOC driver.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_public_r2 -Cases 100 -Decaps
./project_v1/scripts/run_modelsim_hqc51_dense_support_public.ps1 -RepairFlags
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_hqc51_dense_support_public.tcl -tclargs flags
```

### Shared Support2 KEM Screen

The opt-in `joint_public_support2` configuration extends the
public sampler from r2 to all three Support2 jobs. The legacy
sampler is tied to Support1. E and r1 retain raw candidates
and repair flags, and scan those registers in public order.
During e folding, each packed 128-bit packet issues the encoded-word
read, and the packet is registered alongside its synchronous return.
The fold-response and packed-address assertions check the handoff.
The final packed row is consumed for r1 but not for truncated e.

Six C-reference cases per mode pass, including six paired FO
rejects, at 2761/5102/9358/9358 clocks. These are smoke results,
not full-corpus maxima. Relative to the sampled joint public-r2
point this adds 144 Encaps clocks and does not change Decaps.
5102 exceeds the Encaps cap. This experiment neither proves
a fixed KEM deadline nor changes the Support1 rejection process.

Exploratory synthesis reports 32014 LUT, 20086 FF, 24 BRAM36
equivalents, DSP0 and no latches. The synthesis receipt marks
the experiment worktree dirty. The sampler and dense hierarchy
still cost substantially more than the area budget allows even
after forcing the legacy sampler's type. Retain the configuration
for functional comparison; no whole-KEM route or area win is
claimed. The synthesis numbers are not a matched physical A/B.

The `joint_public_support2_trim` preset explicitly specializes the
legacy sampler for Support1. Fixing its mode internally allows
pruning range-mapping and Support2 write logic; a tied top-level
mode input alone did not remove that logic reliably. Six cases
per operation plus paired FO preserve 2761/5102/9358/9358.
The exploratory synthesis (dirty receipt) reports 31133 LUT,
20001 FF, 24 BRAM36 equivalents, DSP0 and no latches. The sampler
hierarchy is 1400 LUT versus 2596 in the earlier screen, and the
whole-design difference is -881 LUT. No route or gate pass is
claimed. This preset does not enable the explicit LUT6 dense
reduction; the two measured deltas must not be summed as if
they came from a joint implementation.

### Hybrid Vector Bank

`joint_split_bram` applies one storage change to the archived
joint architecture, not to the public Support2 presets. Each
128x128 bank becomes 72-bit SDP BRAM36, 36-bit SDP BRAM18 and
20-bit synchronous-read distributed RAM. The three slices share
the original fast-clock address and write enables; the existing
multiplier, scalar and auxiliary response registers are unchanged.
The standalone phase scoreboard passes 2000 slots, including
same-address read-first writes. Six official fixtures per mode
and paired FO reject pass at 2761/4958/9682/9682, unchanged
relative to the archived joint case subset.

Whole-KEM synthesis (dirty receipt; not a same-revision A/B)
reports 29134 LUT, 17952 FF, 15 RAMB36 plus 10 RAMB18, DSP0
and no latches. The eight vector banks use 8 RAMB36 plus
8 RAMB18 rather than 16 RAMB36. The whole KEM drops from 24 to
20 BRAM36 equivalents; LUT increases by 587 versus the archived
joint synthesis, including 448 added RAM64M LUTs. No post-route
KEM metrics or fixed-latency claim follows from this screen.

The standalone vector-bank route at 350 MHz reports setup WNS
-0.229 ns and hold WHS +0.091 ns. The timing gate fails; retain
this preset as a BRAM trade-off control, not as the default or
as a candidate for the 175 MHz KEM with this 2x memory clock.

```powershell
./project_v1/scripts/run_vec128_sdp_phase.ps1 -SplitBram -Route
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_split_bram -Cases 6 -Decaps
```

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_public_support2 -Cases 6
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_public_support2 -Cases 6 -Encaps
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_public_support2 -Cases 6 -Decaps
```

### Explicit Radix-4 Funnel

`joint_radix4` keeps the eight-lane schedule and replaces each
physical-rephase funnel with three truncated 4:1 stages and one
paired 2:1 stage. The input/wrap logic and accumulator are
unchanged. The LUT truth tables and bit selection passed all
32768 single-bit input and shift combinations in an independent
structural check. ModelSim asserts the result of each live funnel
against a behavioral shift and passes six official fixtures per
mode plus six paired FO rejections at 2761/4958/9682/9682 clocks.

Matched Vivado 2022.2 OOC synthesis on the same source snapshot,
the same part and 8.0 ns constraints (dirty experiment receipts):

| Preset | KEM LUT | KEM FF | Mul LUT | BRAM36 eq. | Setup WNS (ns) |
| --- | ---: | ---: | ---: | ---: | ---: |
| joint | 28682 | 17784 | 8392 | 24 | -0.571 |
| joint_radix4 | 28150 | 17730 | 9686 | 24 | -0.574 |

Both use zero DSPs and latches. Whole-design LUTs drop 532
(1.85%), but the hierarchical multiplier count rises 1294 and
timing does not improve. Hierarchy attribution is not an
independent multiplier synthesis. The candidate is an opt-in
control and is not routed or promoted.

```powershell
$env:HQC51_SYNTH_REPORT_ROOT = Join-Path $PWD 'project_v1/reports/thesis_v51/radix4_comparison'
foreach ($variant in 'ablation_joint','ablation_joint_radix4') {
    & E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs $variant
}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_radix4 -Cases 6 -Decaps
```

### Decaps Critical-Path Budget

The joint profile has 9682 clocks for each of two valid/reject
pairs. The required saving is 1682 clocks. Even granting complete
overlap of the observed codec-start-to-message interval (1273)
and of both FO comparison intervals (286 including overhead),
the remaining serial calendar is 8123 clocks. This optimistic
subtraction is only a screen of these intervals on these traces,
not a lower bound on all architectures or a feasible schedule.
In particular, moving `u*y` before `g*y` could overlap decoding
with key reconstruction, but it moves hash_ek later and requires
the decoder's residual to survive reuse of the product store.
Do not credit either saving before scheduling those dependencies.
To close the gap, the redesign must also shorten the remaining
product, reconstruction or sampling path; a codec-only change
cannot meet this observed calendar target.

```powershell
./project_v1/scripts/report_hqc51_decaps_profile.ps1 -OverlapScreen -LogPath project_v1/reports/thesis_v51/modelsim_ablation_joint/decaps_2_profile.log
```

### FO Comparison During Product Retirement

`joint_fo_retire` uses the idle host U region for dense `r1`; the
host V region already contains the folded `encode(m) XOR e`.
For each final-group result preview, the scalar vector port
requests the original ciphertext word. The independent host
RAM port requests the corresponding addend two clocks later;
one data register aligns it with the scalar response and product.
The same 128-bit XOR drives result writeback and the pipelined
comparison. Each addend is overwritten only after consumption.
Neither the multiplier calendar nor the host BRAM capacity changes.
The host data port is held at zero when no external read is valid,
so the new internal RAM requests do not expose temporary values.

The Decaps scoreboard checks all 139 U and 138 V comparison
events in order against the serialized original, including the
unused high bits of the last U byte. The canonical and mutated
fixtures also check the final FO decision and returned key.
There is no early exit on a mismatching word. This change removes
two sequential comparison passes, not the loop in Support1 or
the multiplier's secret-indexed addresses.

The final preset passed 6 KeyGen, 6 Encaps, 18 valid Decaps and
18 matched FO rejects at 2761/4958/9395/9395 clocks. Mutation
positions cover U, V, salt and the noncanonical U padding bits.
The two same-snapshot control pairs both took 9682 clocks;
retirement saves 287 clocks (2.96%) on those pairs. The remaining
observed gap to 8000 is 1395 clocks. Even ideal overlap of the
1273-clock decoder interval still leaves 122 clocks to remove.
Consider placing the residual in the same host U region earlier
in Decaps to free the sole product store for `g*y` while the
decoder reads that residual. Price the delayed public-key hash
and its contention with the fallback hash before crediting it.

Matched post-synthesis comparison at an 8.0 ns clock:

| Preset | KEM LUT | KEM FF | BRAM36 eq. | Setup WNS (ns) |
| --- | ---: | ---: | ---: | ---: |
| joint | 28726 | 17791 | 24 | -0.273 |
| joint_fo_retire | 28676 | 17948 | 24 | -0.750 |

Both runs have zero DSPs, latches and synthesis critical warnings.
The new worst path ends at the host write-address register.
Keep the preset opt-in: the cycle gain is real, but estimated
setup is worse and no routed frequency or AT is claimed.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_fo_retire -Cases 18 -Decaps -Profile
$env:HQC51_SYNTH_REPORT_ROOT = Join-Path $PWD 'project_v1/reports/thesis_v51/fo_retire_final'
foreach ($variant in 'ablation_joint','ablation_joint_fo_retire') {
    & E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs $variant
}
```

### FO Retirement Plus Public R2

`joint_fo_retire_r2` composes the two existing RTL paths
without changing the multiplier calendar. Six official cases
per mode and six paired rejects pass at 2761/4958/9071/9071.
In the shared-ciphertext check the two Decaps results are
9071 and 9079 clocks: the R2 change saves 324 clocks on both
secrets and leaves the Support1 gap intact.

Vivado 2022.2 exploratory OOC synthesis reports 29927 LUT,
19497 FF, 24 BRAM36 equivalents, DSP0 and no latches.
Relative to the prior FO-only synthesis screen that is
+1251 LUT and +1549 FF. The RTL sources did not change between
screens, but the reports are from different dirty receipts.
At equal clock, using synthesis area and the sample sum of
three mode latencies, the projected AT changes by +0.61%.
Neither that projection nor the 8 ns post-synth WNS of
-0.728 ns establishes routed AT. Retain as a speed ablation,
not the thesis point.

The shared-ciphertext profile measures 697 clocks for
`H(ek)` (entry to `DC_HH_RUN` through entry to `DC_MUL_RUN`).
The current schedule hides it under `u*y`. A simple reversal
of `u*y` and `g*y` that exposes the whole hash interval would
spend 697 of the at most 1273 clocks available from hiding
the measured codec interval. This leaves a gap even from 9071.
The redesigned schedule must also overlap public-key hashing
or shorten another major stage, rather than simply reverse
the products.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_fo_retire_r2 -Decaps -Cases 6
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_fo_retire_r2 -Decaps -Cases 2 -Profile -SameCiphertext
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs ablation_joint_fo_retire_r2
```

### Stream R2 During Entropy Capture

`joint_fo_tap` feeds the first 38 64-bit SHAKE words directly
to the public-address R2 sampler while Decaps captures the same
fixed-length entropy stream. The low/high adapter backpressures
SHAKE until both halves have a destination. The replay store
counts the prefix but suppresses its writes and starts replay
at row 19, preserving the byte offset for e and r1. Encaps
still uses the full replay path. R2 commits continue to use
public positions; this does not change secret-indexed accesses
in other units.

The replay scoreboard alternates full and prefix-bypassed
transactions with stalls and an odd final word. Six C-reference
cases per KEM mode and six paired FO rejects pass at
2761/4958/8890/8890. The shared-ciphertext contrast remains
8890 vs 8898, 181 cycles faster at both endpoints than the
untapped R2 preset. The observed prefill-to-R2-copy interval
shrinks from 508 to 327 clocks; later intervals match.
This is not a worst-case bound.

Matched 8.0 ns Vivado 2022.2 synthesis, with only the tap
define changed:

| Preset | LUT | FF | BRAM36 eq. | Setup WNS (ns) |
| --- | ---: | ---: | ---: | ---: |
| joint_fo_retire_r2 | 29927 | 19497 | 24 | -0.728 |
| joint_fo_tap | 29828 | 19515 | 24 | -0.423 |

Both runs have no DSP or latch cells. The aggregate eSlice-times-
cycles proxy improves 1.27%, using the same clock and the six-case
latencies. No routed AT is claimed. Retain this as an opt-in
performance experiment: the remaining area, 175 MHz route and
exact deadline gates are not met.

```powershell
./project_v1/scripts/run_modelsim_rand_replay128.ps1
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_fo_tap -Decaps -Cases 6 -Profile
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_fo_tap -Decaps -Cases 2 -Profile -SameCiphertext
$env:HQC51_SYNTH_REPORT_ROOT = Join-Path $PWD 'project_v1/reports/thesis_v51/r2_capture_tap'
foreach ($variant in 'ablation_joint_fo_retire_r2','ablation_joint_fo_tap') {
    & E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs $variant
}
```

### Wordwise Support1 Candidate Assembly

`joint_s1_word` keeps the exact candidate, rejection test,
reduction and duplicate check. It consumes up to three bytes
per GET edge and retains the low prefix when a candidate spans
two 64-bit words. It never reads past the completed candidate
in the sampler's byte count; the unchanged top-level alignment
continues the next job immediately after the accepted index.
Support2 is unchanged.

For M > 0 candidates on a job aligned to a word boundary,
the assembly count is M + floor((3M-1)/8) - floor((3M-1)/24):
an interior word boundary adds an edge unless it coincides
with a candidate boundary. This is 84 rather than 201 GET
edges for 67 candidates. The model checks this count against a
per-candidate enumeration. It excludes source stalls and word
handshakes. The active bitmap and radix-16 configuration adds
at most three reduction and two bitmap edges per candidate
that reaches reduction. Bounding this service does not bound
the total number of attempts.

Six official cases per operation and six paired FO rejects
pass at 2648/4958/8777/8777 clocks. With the same ciphertext
and two distinct seeds the sampler retains the C contrast
(201 vs 204 y bytes; 201 x bytes in both), and Decaps is
8777 vs 8783 clocks. Against the untuned R2-tap measurements
of 8890/8898 this saves 113/115 clocks but still falsifies the
fixed deadline. No rejection cap or seed restriction is added.

Exploratory Vivado 2022.2 synthesis (unrouted, dirty receipt)
reports 29653 LUT, 19487 FF, 24 BRAM36 equivalents, DSP0 and
zero latches. At an 8 ns constraint the estimated setup WNS
is -0.890 ns. No routed frequency or AT is inferred.

The standalone stream regression feeds two consecutive jobs
without resetting the sampler. Each admits one index, sees
22016 forced threshold/duplicate rejections, and then completes
with 66 fresh indices. It checks all 22083 assembled candidates
and all 67 index commits per job. Both jobs use 27604 assembly
edges and peak at seven local service edges per candidate;
the observed inter-candidate gap, including this driver's
source delays, is eight clocks. Low and high bitmap paths are
covered. The total absolute consumption (66249 bytes) exceeds
the 16-bit telemetry count; the monitor checks the modulo count
and the full independent attempt/index counts. This test
does not model a particular SHAKE seed, and the observed gap
is not a sponge-backpressure bound.

### Equal Local Service for Support1

`joint_s1_fixed` runs threshold-rejected candidates through
the same local schedule as valid and duplicate candidates.
The threshold result accompanies the candidate through three
reduction clocks. The query selects dummy index zero when the
flag is set, and the flag suppresses both bitmap insertion
and index commit. The state machine spends one query and one
commit clock in both cases. The original acceptance order,
byte consumption and uncapped continuation are unchanged.

For M > 0 candidates in one aligned job, the exact local
service is 6M + floor((3M-1)/8) - floor((3M-1)/24) clocks,
excluding word handshakes/waiting, start and finish. This
follows from the three reduction, query and commit clocks
plus the word assembly count above. The two 22083-attempt
stress runs test this per candidate, including threshold-1
and threshold. This does not make the bitmap address or the
commit enable independent of input, and does not bound M.

Six golden cases per KEM operation and paired FO rejects pass
at 2648/4958/8777/8777. The fixed-ciphertext comparison still
reports 8777 vs 8783, because candidate counts differ.
Exploratory synthesis (dirty receipt, no route) reports 29543
LUT, 19489 FF, 24 BRAM36 equivalents, DSP0 and no latches;
the estimated setup WNS at 8 ns is -0.891 ns.

```powershell
./project_v1/scripts/run_modelsim_hqc51_support1_stream.ps1 -FixedService
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_s1_fixed -Decaps -Cases 2 -SameCiphertext -Profile
```

### Two-Cycle Support1 Residue Folding

`joint_s1_fold` evaluates a 24-bit candidate written as
`a*2^18 + b*2^12 + c` with six, six and twelve bits respectively.
Two 64-entry constant tables hold the first two terms modulo
17669. Their sum with c is at most 39431, below 3*17669 and
within 16 bits. A second clock applies zero, one or two
subtractions. This replaces the three radix-16 reduction
clocks with two. Threshold rejection, dummy query, commit
guard, stream position and uncapped continuation are unchanged.
The resulting local schedule has four post-assembly clocks
per candidate, independent of the rejection class.

ModelSim checks all 16777216 inputs of the instantiated reducer
against modulo, and verifies register hold when load is low.
The two 22083-candidate stream tests also pass with six local
service clocks at the longest candidate, including assembly.
Six official cases per KEM operation and six paired FO rejects
pass at 2584/4958/8713/8713 clocks.
The same-ciphertext pair now takes 8713/8718 clocks (previously
8777/8783), with unchanged 201/204 y bytes and 201 x bytes
in both cases. Neither exhaustive test of the reducer nor
bounded per-candidate service supplies an all-seed attempt
bound for Support1.

Exploratory 8 ns synthesis reports 29526 LUT, 19502 FF, 24
BRAM36 equivalents, DSP0 and no latches; the reducer hierarchy
itself uses 77 LUT and 16 FF. Setup WNS is -1.184 ns, with the
reported worst path from sequencer state to packed host write
address, not through the reducer. These are unrouted estimates.

```powershell
./project_v1/scripts/run_modelsim_hqc51_support1_stream.ps1 -FoldReduce
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_s1_fold -Decaps -Cases 2 -SameCiphertext -Profile
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs ablation_joint_s1_fold
```

### Concrete Seed Counterexamples to Small Attempt Caps

The standalone scan runs the pinned portable C Support1 twice
after standard KEM seed expansion and hash I. It wraps
`xof_get_bytes` only at link time and counts the real
three-byte squeezes. For each new witness it independently
replays the counted squeezes and matches the complete before/
after XOF context. Seed ID is written little-endian into the
first eight bytes of the 32-byte KEM seed; the rest is zero.
The scan visits seed IDs 0 through 1048575 inclusive.

| Witness ID | y candidates | x candidates | Combined |
| ---: | ---: | ---: | ---: |
| 19680 | 71 | 67 | 138 |
| 370035 | 69 | 71 | 140 |

These seeds disprove universal caps of 70 y attempts or 139
combined attempts. The observed scan extremes are not upper
bounds: this is a tiny, structured slice of the seed space.
The reference gate also exports both witnesses against the
same canonical ciphertext, with official FO fallback and
decoder residual checked by the existing Decaps test.

The two verified transactions take 8735 and 8723 clocks,
with 213/201 and 207/213 y/x bytes respectively. The seed
with fewer combined candidates finishes 12 clocks later
because it has two more y candidates. The 12-clock difference
is already present at `ST_X_SAMPLE` and persists through
codec start and done. In this schedule a combined cap alone
is not a tight timing model: x can be hidden by the first
multiply, while y gates its launch.

```sh
sh project_v1/scripts/search_hqc51_support1.sh project_v1/reports/thesis_v51/upstream project_v1/reports/thesis_v51/support1_seed_scan 0 1048576
```

After regenerating the pinned reference vectors:

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_s1_fold -Decaps -Cases 2 -SameCiphertext -SeedWitness -Profile
```

### Parallel Public H Expansion and Support1 Y

`joint_parallel_h` runs the fixed-length 2209-byte public
polynomial expansion on an auxiliary SHAKE while the main
sponge generates the unmodified Support1 stream. The direct
index handoff waits for both y and H, including the vector
store's multiply-ready signal. X continues from the same
main sponge position as before and overlaps the first product.
There is no Pad-then-release condition or deadline rejection.

For the two harder seed witnesses, y retires into the copy
state at 524 and 512 clocks, while the first multiply starts
at 776 in both. Decaps finishes at 8293 in both, versus
8735/8723 in the serial control; the earlier shared-ciphertext
pair also takes 8293 in both. Six official KeyGen and Encaps
cases and eight official Decaps/FO pairs pass at
2164/4958/8293/8293. The Decaps latency is still over budget.

Injecting 400 cycles of test-only backpressure on the first
transaction's Y stream retains the golden key and residual
but gives 8410/8293 clocks. The join masks only the variation
that fits under H expansion. For full fixed latency one must
prove that every permitted seed meets this join and later
joins, not just check the observed margin (252/264 clocks
from copy-state entry to multiplication on these witnesses).
Secret-indexed address and enable behavior remains distinct.

Exploratory Vivado synthesis at 8 ns reports 33339 LUT,
21182 FF, 24 BRAM36 equivalents, DSP0 and no latches.
The auxiliary sponge accounts for 3502 LUT and 1672 FF.
Setup WNS is -0.889 ns before routing; neither a routed
frequency nor an AT gain is established. This is a schedule
ablation, not an area-qualified or fixed-cycle implementation.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_parallel_h -Decaps -Cases 2 -SameCiphertext -SeedWitness -RequireSameCycles -Profile
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_parallel_h -Decaps -Cases 2 -SameCiphertext -SeedWitness -DelayY -Profile
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs ablation_joint_parallel_h
```

### Two-Lane Squeeze for Public H

`joint_wide_h` enables two consecutive 64-bit lanes per
auxiliary SHAKE beat when both lanes lie in the current rate
block and at least 16 output bytes remain. The main sponge
keeps its narrow interface behavior. The 17-lane SHAKE rate
ends each full block with a singleton. The KEM packer carries
the low half across a rate boundary and consumes at most one
128-bit vector write per core clock, including the five-bit
final vector word. It does not change HQC data or byte order.
Sixteen full rate blocks take nine beats apiece and the
final 33 bytes take three beats, for 147 rather than 277
squeeze clocks at continuous acceptance. Round count and
absorb schedule are unchanged.

The packed vendor-logic wide/narrow scoreboard compares every
byte at 12 lengths from 1 to 2209, with independent output
backpressure. The narrow sponge separately passes 200 C vectors
and the continuous-stop checks. Six official cases per KEM mode
and six paired rejects pass at 2034/4958/8163/8163. Both
same-ciphertext witnesses launch the first product at 646
instead of 776 and finish at 8163, 130 clocks faster.
The faster H path narrows the observed y overlap window.
The injected late-y test finishes at 8410/8163 and still exposes a timing difference
while preserving the C outputs. Neither test provides a
seed-wide Support1 bound or establishes the 8000-clock gate.

Two independent wide lane selectors initially mapped to 5211
auxiliary-sponge LUT. Sharing an odd-lane selector and narrowing
the even-lane selector preserves every test and maps the auxiliary
sponge to 3615 LUT (versus 3502 in the earlier narrow-H synthesis).
The final exploratory 8 ns synthesis reports 32941 LUT, 21168 FF,
24 BRAM36 equivalents, DSP0, zero latches and -0.191 ns setup
WNS. These are unrouted estimates, not a 175 MHz or AT result.

```powershell
./project_v1/scripts/run_modelsim_sponge_fast.ps1 -WideSqueeze -VendorLogic
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_wide_h -Decaps -Cases 2 -SameCiphertext -SeedWitness -RequireSameCycles -Profile
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_wide_h -Decaps -Cases 2 -SameCiphertext -SeedWitness -DelayY -Profile
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs ablation_joint_wide_h
```

```powershell
python project_v1/scripts/model_hqc51_support1_deadline.py
./project_v1/scripts/run_modelsim_hqc51_support1_stream.ps1
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_s1_word -Decaps -Cases 2 -SameCiphertext -Profile
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_baseline.tcl -tclargs ablation_joint_s1_word
```

### Early R2 multiplication and direct R1 retirement

`joint_early_r2_mul` starts `h*r2` after the R2 capture handoff while
the sequencer is still capturing the remaining Support2 words. Directly
reading the R1 bitmap by product word address avoids spilling all of R1
into host RAM before the U retirement pass. The bitmap and host use the
same registered C3 retirement stage. Simulation asserts that R1 is
ready at the first U preview and that bitmap response timing matches
the product and original ciphertext. This changes storage traffic, not
the sampled values or FO comparison.

Six official cases plus six paired rejects finish at 8071 cycles,
92 faster than `joint_wide_h` and still 71 above the target. This is
not a seed-wide bound: Support1 still uses exact rejection sampling.
The R1 retirement read addresses follow the public word sequence; this
does not remove secret-dependent sampler accesses elsewhere. No routed
timing or area result is claimed for this variant.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -Decaps -Cases 6 -Profile
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -Decaps -Cases 2 -SameCiphertext -SeedWitness -RequireSameCycles
```

### Experimental Paired H Rounds and Public Join

The `-PairH` variant executes two Keccak rounds per permutation
clock only in the auxiliary public H sponge. Its Y/H join cannot
launch until the public age reaches 472 clocks and still waits for
actual Y, H and multiply-memory readiness. There is no timeout,
fallback key or Support1 candidate cap. The original eight-lane
configuration and single-round H variant remain available.

The paired sponge compared byte-for-byte with the single-round
variant at all 12 squeeze lengths with independent backpressure.
ModelSim reproduced KeyGen 1944 (6 cases), Encaps 4958 (6 cases),
and Decaps/FO 7981 (10 valid plus 10 rejects). The two different
seed witnesses with the same ciphertext reach the public launch
edge at profile cycle 556 and both finish at 7981. Injecting 400
clocks of backpressure on the first Y stream gives 8318/7981,
with both reference outputs intact. Passing the empirical 8000
gate therefore does not prove a fixed deadline. The probe does
not establish a violating seed under the normal source protocol.

Exploratory 8 ns synthesis: 35,890 LUT, 21,176 FF, 24 BRAM tiles,
zero DSP and latches, WNS -0.374 ns. The worst estimated setup path
is from the sequencer state to vector-memory tail control. The
paired H instance uses 6,337 LUT; the single-round H in the older
wide-H run used 3,615 LUT. No routed Fmax, 175 MHz or AT claim.

```powershell
./project_v1/scripts/run_modelsim_sponge_fast.ps1 -WideSqueeze -VendorLogic -PairRounds
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -Decaps -Cases 10
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -Decaps -Cases 2 -SameCiphertext -SeedWitness -DelayY -Profile
```

### Paired H External Publication and Address Audit

The paired-H preset now enables the existing output-isolation wrapper.
With an in-range read address held throughout Decaps, the bench checks
busy stays high and ready, read-valid, read data, both seeds and the key
stay zero until done. It checks the release handshake and one-cycle
done pulse separately from the C result and FO checks. Six valid and
six rejected transactions all pass at 7981; six KeyGen and six Encaps
transactions pass at 1944 and 4958 with isolation enabled. These are
clock-sampled checks, not asynchronous glitch or physical leakage tests.
The earlier synthesis figures predate enabling this wrapper in PairH.

The two seed witnesses with one identical ciphertext both pass the
external checks at 7981, but their masked multiplier bank read enable
and row tuples first differ at cycle 559 in the testbench's cycle
convention. Only active rows are compared. Independently of that trace,
sampler bitmap lookup selects a half bank and row from the candidate;
local write enables depend on the selected half and duplicate hit, and
direct Support1 index writes depend on acceptance. The R1 retirement
bitmap reads use the public output-word order, but do not remove those
other differences. No constant-address or power/EM claim follows.

With injected Y lateness, the port guard still passes until the actual
release, but the two done edges remain 8318 and 7981. Isolation hides
intermediate output values; it cannot enforce a deadline. The remaining
proof must bound both Support1 launches/commit times for every permitted
seed and prove downstream readiness and a common release edge. Neither
the output check nor address counterexample settles that proof.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -Decaps -Cases 2 -SameCiphertext -SeedWitness -RequireSameCycles
```

### Conditional Y Service Boundary

For the folded aligned Y path, each candidate consumes one GET edge
per word fragment, then two reduction edges, one query and one commit.
An empty buffer requires a transfer edge before GET can resume. After
each 17th transfer, the next SHAKE word cannot transfer earlier than 25
edges later; this can overlap buffered computation. The service model
accounts for that overlap and the final FLUSH edge.

Given first transfer at profile edge 114 and no extra source stalls,
Y done must be observable by edge 554 to enter Y_COPY in time for the
public launch at 555 (ST_X_SAMPLE is then observed at 556). The model
matches both official same-ciphertext witnesses and the two synthetic
boundary probes. With 76 attempts Y done is 551 and ST_X_SAMPLE is 556.
With 77 attempts Y done is 556 and ST_X_SAMPLE slips to 558. The probes
replace only the testbench's candidate words, retain the actual SHAKE
valid/ready schedule, and stop at the join. They are neither C golden
transactions nor witnesses that any legal seed reaches 77 attempts.

Thus 76 is an attempt budget at this join, not an algorithmic or
seed-wide bound. Fixed done still needs a justified seed-wide bound
for both samplings and a downstream schedule proof. No cap is applied.

```powershell
foreach ($n in 76,77) {
    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -Decaps -Profile -Cases 1 -ProbeYAttempts $n
}
python project_v1/scripts/model_hqc51_support1_deadline.py --y-profile project_v1/reports/thesis_v51/modelsim_ablation_joint_early_r2_mul_pair_h/decaps_1_profile_y_attempts_77.log
```

### Direct Support1 Word Consumption

`-DirectWord` lets Support1 consume the low candidate fragment on
the empty buffer's transfer edge and initializes the stored byte
offset to the consumed length. This does not request an extra word,
change the request predicate, consume bytes out of order, or shorten
the equalized reduction/query/commit path. Support2 is unchanged.

The unchanged paired-H launch slot now accommodates 82 rather than
76 Y attempts. Synthetic probes observe Y done at 554/560 and
ST_X_SAMPLE at 556/562 for 82/83 attempts respectively. The actual
SHAKE first transfer stays at 114. On the two golden witnesses, Y
done improves from 523/511 to 497/486 and both Decaps releases remain
7981. The cycle recurrence agrees with all four traces. The standalone
stress runs compare 22,083 candidates per stream, including excess
rejection and byte-count wrap; all 2^24 residue values pass separately.
These checks supply scheduling margin, not a seed-wide bound. No cap,
golden model change, or physical timing claim is introduced.

```powershell
./project_v1/scripts/run_modelsim_hqc51_support1_stream.ps1 -FoldReduce -DirectWord
foreach ($n in 82,83) {
    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -Decaps -Profile -Cases 1 -ProbeYAttempts $n
}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -Decaps -Cases 2 -SameCiphertext -SeedWitness -RequireSameCycles -Profile
```

### Fold on Candidate Assembly

`-EarlyFold` moves the first registered residue fold to the edge
that assembles the full 24-bit candidate. The second reduction,
bitmap query and commit remain sequential. Threshold and duplicate
rejections keep the same local service as accepted candidates, now
one clock shorter. No speculative SHAKE word is requested.

With direct-word consumption the same public launch can serve 96
attempts instead of 82. Synthetic probes observe Y done at 551/555
for 96/97 attempts, and ST_X_SAMPLE at 556/557. Two official witnesses
observe Y done at 429/420 rather than 497/486 and still finish at
7981. All four service traces agree with the cycle recurrence. Local
stress checks 22,083 attempts per stream and the independent folded
remainder test checks all 2^24 candidates.

For scale only, the independent 24-bit word model gives a miss
probability of about 2^-176.65 at 96 attempts for Y alone. Over a
256-bit seed domain its union bound is vacuous; in that model the
bound first becomes smaller than one at 108 attempts. Neither number
proves any property of the actual deterministic SHAKE seed domain.
No candidate cap or area/frequency claim is introduced.

```powershell
./project_v1/scripts/run_modelsim_hqc51_support1_stream.ps1 -FoldReduce -DirectWord -EarlyFold
foreach ($n in 96,97) {
    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -EarlyFold -Decaps -Profile -Cases 1 -ProbeYAttempts $n
}
python project_v1/scripts/model_hqc51_support1_deadline.py --jobs 1 --direct-word --early-fold 96 107 108
```

### Issue the Bitmap Read During Final Reduction

`-QueryFold` uses the current residue as the synchronous bitmap read
address and registers the same target for commit on the next clock.
It retains the `reduce -> commit` ordering and does not issue a query
for a second candidate before the first candidate commits. Threshold
rejections retain the dummy zero target and no index write. Support2
lookup and repair are unchanged.

With the same public launch slot, 125 attempts fit instead of 96.
Synthetic probes observe Y done at 554/558 and ST_X_SAMPLE at 556/560
for 125/126 attempts, respectively. Two official witnesses observe Y
done at 361/354, down from 429/420; both complete Decaps at 7981. The
cycle model matches the four profiles, and the standalone stream
stress and exhaustive folded arithmetic checks pass. Eight official
cases per mode and eight paired FO rejects preserve
1944/4958/7981/7981. No Vivado run was made for this variant.

The independent-candidate model gives approximately 2^-385.63 for
a single Y stream missing the slot, and a union bound of 2^-129.63
over 2^256 seeds in that idealized model. That is not a theorem about
the actual SHAKE function or about X and the rest of the KEM schedule.
Neither an attempt cap nor any change to the C semantics is implemented.

```powershell
./project_v1/scripts/run_modelsim_hqc51_support1_stream.ps1 -FoldReduce -DirectWord -EarlyFold -QueryFold
foreach ($n in 125,126) {
    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -EarlyFold -QueryFold -Decaps -Profile -Cases 1 -ProbeYAttempts $n
}
python project_v1/scripts/model_hqc51_support1_deadline.py --jobs 1 --direct-word --early-fold --query-fold 125
```

### Continued SHAKE Phase and the X Join

X reads realigned bytes but continues the same physical SHAKE stream.
The cycle model starts it after the physical words consumed by Y, not
at the beginning of a new rate block. Its predicted first transfer and
completion match both official same-ciphertext traces (557/810 and
557/822). The last Y transfer is checked as well. These checks cover
timing and leave the existing golden byte/result checks unchanged.

The `h*y` first preview is at profile edge 1798 after the on-time
launch. The traced X stop, dense write and transition to MUL_RUN take
144 edges from visible sampler done, so the latest usable done edge
is 1654, not the end of multiplication. Sweeping all Y attempt counts
67 through 125 in the model gives a worst-phase X budget of 301
attempts. In that phase (70 Y attempts), 301 X attempts finish sampling
at 1652 and reach MUL_RUN before preview, while 302 finish at 1656 and
are still in dense writeback at preview. Both cases were exercised via
synthetic testbench inputs with unmodified SHAKE handshakes. The probes
stop at preview and are not claimed as complete KEM transactions.

The current conditional Decaps schedule therefore requires Y at most
125 attempts, X at most 301 for all those Y phases, and the subsequent
product/codec/memory handoffs to follow their fixed calendars. None of
these budgets is an all-seed guarantee; missing preview can move the
sequencer onto the separate XOR path. No timeout or cap was added.

```powershell
foreach ($n in 301,302) {
    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -EarlyFold -QueryFold -Decaps -Profile -Cases 1 -ProbeXAttempts $n
}
python project_v1/scripts/model_hqc51_support1_deadline.py --direct-word --early-fold --query-fold --x-profile project_v1/reports/thesis_v51/modelsim_ablation_joint_early_r2_mul_pair_h_direct_word_early_fold_query_fold/decaps_1_profile_x_attempts_302.log
```

### Direct X Bitmap Retirement

The initial `-DirectX` implementation (`96abe83`) removed the
dense X spill on the on-time branch. When
the sampler has completed and the sponge has stopped before the
first product preview, the sequencer reads the X bitmap at the
product word address, using the same C3 alignment as direct R1.
No additional copy of X is stored. A preview seen before readiness
is sticky for the job; that branch retains the original dense spill
and reads the completed product through the existing serial XOR.

Preparation from visible X sampler done to MUL_RUN drops from 144
to 3 clocks on the direct branch. The continued SHAKE model moves
the latest usable X done edge from 1654 to 1795. Under the same Y
budget the worst-phase X budget grows from 301 to 340 attempts.
The synthetic 340/341 probes see done at 1794/1797 respectively;
the 340 case is in MUL_RUN at preview, the 341 case is still in
X_STOP. These probes do not assert existence of those seed streams.

Six golden cases per mode and six FO rejects pass at
1944/4958/7981/7981. Injecting 1100 clocks of backpressure on X in
the first same-ciphertext witness selects the serial XOR path and
preserves the C result and residual, but yields 8233 versus 7981.
No fixed-cycle or side-channel claim follows for late jobs. This
variant was not synthesized or routed in the simulation study.

```powershell
foreach ($n in 340,341) {
    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -EarlyFold -QueryFold -DirectX -Decaps -Profile -Cases 1 -ProbeXAttempts $n
}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -EarlyFold -QueryFold -DirectX -Decaps -Profile -Cases 2 -SameCiphertext -SeedWitness -DelayX
```

### Shared Public Release Slots

`-PublicRelease` extends the existing Encaps hold-and-release guard
to all three modes on the DirectX candidate. The selected slot is
2000 for KeyGen, 5000 for Encaps, and 8000 for Decaps regardless of
FO result. Accepting start clears the age to zero and latches the
mode. With no intervening reset or accepted start, age increments
once each edge and saturates at that public limit. Before that limit
`done` cannot assert; at the limit, `done` requires `ST_DONE` and no
pending host write. With those conditions true at the limit, the
sequencer returns to idle at the following edge, giving one done
pulse. This proves the release rule conditional on timely commit,
not the bound on the commit itself.

The testbenches request readable addresses while busy, track commit
separately, and compare released results to pinned C. In the measured
cases, commit remains at 1944/4958/7981 and publication takes place
at 2000/5000/8000. The corresponding measured commit margins are
56/42/19 clocks. Eight cases per mode and eight FO rejects pass.
The same-key Encaps and same-ciphertext Decaps pairs also release in
lockstep, while their active multiplier read traces diverge at 1730
and 559 respectively. Each negative test holds write-pending high across
the slot and must hit exactly that mode's missed-release assertion.
The hardware does not substitute a result or signal a successful
timeout; a late commit can still publish late. Prior injected sampler
lateness tests run without the public slot to check computed output.

The guard does not turn the 125/340 Support1 scheduling budgets into
seed-wide bounds, nor establish the rest of the datapath deadline
on all inputs. There is no new synthesis, routed clock or AT result.

```powershell
$cfg = @{Ablation='joint_early_r2_mul'; PairH=$true; DirectWord=$true; EarlyFold=$true; QueryFold=$true; DirectX=$true; PublicRelease=$true}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Cases 8
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Encaps -Cases 1 -InjectLateCommit
```

### Encaps Support2 Timing Under Duplicate Repair

The Support2 paths do not retry on duplicates. The R2 scanner
accepts 76 words and retires positions 75 through 0 in fixed order.
The E and R1 bitmap path likewise uses a fixed forward mapping loop
and descending repair loop; the hit selects replacement data and
changes bitmap enables, not the next repair position. This establishes
control independence of the duplicate-repair loops given their
input and memory handshakes, not a bound on every component of KEM.

The `-StressSupport2` bench holds the public key, message and salt
constant and substitutes zero or all-one words only at RNG capture.
Zero produces distinct mapped indices `i`; all-one maps every raw
index to 17668 so all but the last slot are repaired. The bench
checks all 228 final indices per transaction, replay length/content,
the key/hash, pre-release quietness, result read validity and
cycle-by-cycle equality of selected control signals. The synthetic
ciphertext payload is not compared to the unchanged C ciphertext.

Both stresses and all 16 unmodified C cases show Support2
start/done at 1033/1254, 1727/2263 and 2403/2939, overall commit at
4958 and release at 5000. The synthetic active multiplier access
traces differ first at edge 3112. This does not establish all-input
timing for the replay, codec, shared memories or multiplier, and
does not bound the Support1 loops in the other two modes.

```powershell
$cfg = @{Ablation='joint_early_r2_mul'; PairH=$true; DirectWord=$true; EarlyFold=$true; QueryFold=$true; DirectX=$true; PublicRelease=$true}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Encaps -Profile -Cases 2 -StressSupport2
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Encaps -Profile -Cases 16
```

### L8 Multiplier Control Calendar

For the release preset, the eight-bank index store's valid is
the registered broadcast of read-enable, including for unused
lanes. Index values and valid-row tags affect data, not return
time. With multiplier start sampled at age zero, ages one and
two request and receive group zero; age three enters RUN. In
each non-final group the next-index request is at phase zero,
and prefetch is set by the registered response at phase one.
It therefore precedes the fixed handoff at phase 152. Induction
gives the last group start at `F = 3 + 153 * (ceil(weight/8)-1)`.
The first preview is `F + (18-3)` and all 139 previews follow in
word order. Done is `F + (139+18+2+2)`; the final two edges enter
the merge drain state and then expose done.

This gives first preview/done ages of 1242/1388 for weight 67
and 1395/1541 for weight 76. The release-preset simulation checks
every index request, its response, each preview and done across
each of the operations, including the two extreme Support2 inputs.
The existing modeled group-handoff and physical-rephase checks
also pass; the latter covers 17,669 origins and 2,455,991 logical
windows. The calendar proof is about the RTL control, conditional
on accepted starts and the index-store contract. It does not claim
the datapath is equivalent for all operands, nor bound the time
at which the sequencer can launch a product or commit its result.
No synthesizable logic or published cycles change in this check.

```powershell
node project_v1/sim/check_l8_group_handoff.mjs
python project_v1/scripts/check_l8_physical_rephase.py
```

### Decaps Decoder Status And FO Timing

The root-grid recovery state machine advances using response, step,
pair and row counters. Its `uncorrectable` expression chooses the
message data, not when the output state is reached. The integrated
decode calendar also depends on feeding all 138 residual words and
returning 46 RM symbols, so the root-grid argument alone does not
establish the decoder or Decaps deadline for every input.

The pinned portable C exporter makes six canonical ciphertexts
with zero U and distinct V: zero, all ones, alternating bits, RM
encoding of RS words with 15 and 16 symbol errors, and a mixed-byte
pattern. It confirms implicit rejection using C Decaps and hash J
separately. The fixture directory is distinct from normal KATs and
its 49 `.mem` hashes are checked before simulation.

No DUT input is forced. ModelSim verifies all 138 C residual words,
the 46 RM symbols, the corrected 15-error message, and the C FO key.
Two outputs are correctable and four are uncorrectable (including
the 16-error case). All six take 1273 clocks from decoder start to
message handshake, commit Decaps at 7981 and release at 8000. The
normal ciphertext and FO vectors remain a separate regression.
This covers observed timing on both decoder statuses; it neither
changes the datapath nor discharges the Support1 deadline proof.

```sh
sh project_v1/scripts/export_hqc51_decaps_stress.sh \
  project_v1/reports/thesis_v51/upstream project_v1/reports/thesis_v51/kat_ref/decoder_stress_vectors
```

```powershell
$cfg = @{Ablation='joint_early_r2_mul'; PairH=$true; DirectWord=$true; EarlyFold=$true; QueryFold=$true; DirectX=$true; PublicRelease=$true}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Profile -Cases 6 -DecoderStress
```

### Composed Support1 Boundary Through Full Decaps

At `d215cd4`, the same-ciphertext witness test can delay both entropy phases
to their last safe observed completion edges, without replacing the
SHAKE words, indices, ciphertext or C oracle. For the first witness,
Y preserves 213 consumed bytes and completes at 554. X preserves
201 bytes and completes at 1795. Direct X is selected at preview
1798. All residual words, FO comparison and output-key checks pass;
both witnesses commit at 7981 and release at 8000. This tests the
composition of the two joins, rather than stopping at the first
preview as the synthetic attempt-count probes do.

Delaying X by one additional clock (done at 1796) while holding the same
Y boundary takes the original dense/serial XOR path. With the release
guard disabled to allow observing the late result, that transaction
matches the C oracle but finishes at 8125 rather than 7981. This is
a measured discontinuity at the pre-preview X readiness condition,
not a claim that a legal seed induces that delay without injection.

```powershell
$cfg = @{Ablation='joint_early_r2_mul'; PairH=$true; DirectWord=$true; EarlyFold=$true; QueryFold=$true; DirectX=$true}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Cases 2 -SameCiphertext -SeedWitness -Profile -PublicRelease -SupportJoinProbe OnTime -RequireSameCycles
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Cases 2 -SameCiphertext -SeedWitness -Profile -SupportJoinProbe MissX
```

### Accept The First X Preview On Sampler Done

The X bitmap has committed by observable sampler done. The direct
path now arms on that edge, concurrently issuing the stop for the
continuous sponge. The address pipe issues the first synchronous
bitmap read two edges after preview, by which time the sampler is
idle. Simulation checks that the sponge stop acknowledges and that
the existing aligned operand/product retirement consumes every word.

At `9a84f54`, the `OnTime` joint probe keeps Y done at 554 and puts X done
on the preview edge 1798. The first word still takes the direct path;
both C witnesses commit at 7981 and release at 8000. The `MissX` probe
now uses X done at 1799. Its preserved serial fallback still matches C
and finishes at 8125 with the release guard disabled.

The worst-phase X attempt budget in the calendar rises from 340 to
341. Synthetic 341/342 probes observe sampler done at 1797/1801 and
confirm that only the first joins preview. The Y budget is unchanged
at 125, and these remain conditional budgets, not all-seed bounds.

```powershell
foreach ($n in 341,342) {
    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Profile -Cases 1 -ProbeXAttempts $n
}
python project_v1/scripts/model_hqc51_support1_deadline.py --direct-word --early-fold --query-fold --direct-x
```

### Admit X At The Physical Bitmap Read Edge

The existing two-edge address pipe now retains the first two X
preview commands if sampling is still active. A command carries
address and bitmap selection, not product data. At the physical
read edge it is issued only if X has committed. This includes
SA_DONE, which follows the final commit and performs no write.
If X is still incomplete, the speculative commands drain without
either a host read or a bitmap read and without a result-valid bit.
The existing serial fallback computes the result. There is no copy
of the product RAM and the on-time schedule does not move.

With Y done at 554, the latest X done edge moves from preview 1798
to bitmap read 1800. The `OnTime` witness completes at 8000 with C
identical output. The `MissX` witness moves to 1801, suppresses the
speculative read and still computes the correct result at 8125
without the public release guard. The honest worst-phase attempt
budget remains 341; its next attempt ends at 1801. No candidate cap,
golden-model change, or all-seed timing guarantee is introduced.

### Decaps Release Margin At The Y And X Joins

The Y sampler done edge 554 is the last edge for the original
multiplier launch, but not the last edge for publication at 8000.
The conditional calendar shifts the launch and first X bitmap read
by `max(0, Y_done - 554)`. With the observed downstream schedule
and X ready for its shifted bitmap edge, the normal commit at 7981
has 19 clocks of release margin. Applying this model to the normal
SHAKE service schedule gives a rectangular budget of 130 Y and 341 X
attempts. The synthetic Y 130/131 probes observe done at 570/574;
their projected commits are 7997/8001, respectively.

Full-transaction tests use the unchanged C witness bytes, delaying
handshakes only. `YAtRelease` places Y done at 573 and commits and
publishes at 8000. `YAfterRelease` observes Y at 574 and checks the
correct C output at 8001 with the guard disabled. `BothAtRelease`
places Y at 573 and X at the shifted physical read edge 1819; the
output is also correct, with commit and release together at 8000.
The second witness remains the unstalled control in each test.

These tests distinguish the original launch edge from the public
deadline and check simultaneous use of both joins. They neither
prove a bound on actual Support1 attempts nor a data-independent
downstream schedule on the entire permitted domain. No synthesis
or RTL change is needed for this added evidence.

```powershell
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Cases 2 -SameCiphertext -SeedWitness -Profile -PublicRelease -SupportJoinProbe BothAtRelease
python project_v1/scripts/model_hqc51_support1_deadline.py --direct-word --early-fold --query-fold --direct-x --decaps-release-model
```

### Four-Word Support1 Lookahead

`-S1Lookahead` buffers four raw SHAKE words. Whenever space is
available, the sponge may advance before the sampler needs the
next word, overlapping rate-block permutations with candidate
work. The FIFO is retained across Y_COPY. `previous_raw_q` now
tracks the last *consumed* physical word, not the last fetched
word. X uses it for the same byte-offset alignment as before and
consumes the remaining queued words in order. Unused lookahead
is discarded only after X ends the continuous squeeze.

The FIFO has 256 payload bits before synthesis and no additional
sponge instance. The first Y word arrives to the sampler at
115 rather than 114, but block stalls no longer serialize with
candidate work in the modeled release interval. The conditional
release budgets increase from Y/X 130/341 to 140/382 attempts.
Synthetic Y 140/141 probes see done at 571/574; X 382/383 probes
see done at 1800/1803 and verify which one can issue the physical
bitmap read. The recurrence accounts for FIFO credit, the
continued physical rate phase and the Y-to-X pause.

Both same-ciphertext official C witnesses retain their original
Y and X byte counts and still release at 8000. Four normal cases
per mode and four FO rejects preserve 2000/5000/8000/8000.
The FIFO has not been synthesized in this study, and no all-seed
bound, new standard behavior or physical side-channel claim is made.

```powershell
$cfg = @{Ablation='joint_early_r2_mul'; PairH=$true; DirectWord=$true; EarlyFold=$true; QueryFold=$true; DirectX=$true; S1Lookahead=$true}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Cases 2 -SameCiphertext -SeedWitness -Profile -PublicRelease -RequireSameCycles
python project_v1/scripts/model_hqc51_support1_deadline.py --direct-word --early-fold --query-fold --direct-x --lookahead --decaps-release-model
```

### Overlap Support1 Commit And Assembly

The opt-in `-CommitOverlap` sampler assembles the next fragment on
a nonterminal commit edge. The last accepted index blocks both the
transfer and fragment update, even with extra source data available.
The standalone regression checks 22,083 attempts per stream, exact
word transfers and byte consumption, and all 2^24 reducer inputs.
Both official same-ciphertext witnesses retain their original byte
counts and release at 8000. The extended cycle model matches both
Y/X profiles and projects budgets of 202/551 attempts under the
DirectX release calendar. Integrated synthetic probes confirm that
Y 202/203 launches at 573/576 and X 551/552 respectively meets/misses
the physical bitmap read at 1800. These synthetic probes stop at the
joins. The separate full C witness tests `YAtRelease` and `YAfterRelease`
also pass with CommitOverlap: stalling only delivery retains all bytes
and the C fallback result. A Y done edge of 573 commits and releases
at 8000, while 574 finishes at 8001 with the release guard disabled.
This is a timing injection, not a naturally late seed or a seed-wide
bound. The full C `BothAtRelease` witness also passes in this preset:
Y completes at 573 and X at its shifted bitmap read at 1819. The
stalled transaction commits and releases at 8000, and the unstalled
transaction releases at the same edge. The `MissX` negative probe
on the same overlap datapath (release guard disabled) holds Y at 554
and delays X to 1801. It observes no bitmap read at 1800, uses the
serial XOR fallback, and returns the C key at 8125 rather than 7981.

For budgets 202/551, the model sums the two ideal IID prefix miss
probabilities with a common integer denominator. X's continuation
after Y's stopping point remains IID in that model. Summing again
over the 256-bit seed domain gives an ideal-source upper bound of
approximately 2^-717.204 for any seed missing the sampler budget
(per-seed bound approximately 2^-973.204). The domain union does not
assume independence across seeds. It does assume IID bytes for each
modeled stream, and does not cover downstream handshakes. These
numbers cannot establish anything about the existence of a late seed
for the fixed SHAKE implementation. The verifier explicitly reports
that the deterministic deadline remains unproven.

The combined RTL at `adf8f94` was synthesized once in Vivado 2022.2
for xc7a200tfbg484-3 at P=2. It uses 37,147 LUT, 21,227 FF, 24 BRAM
tiles, no DSP and no latches. The 5.714286 ns post-synthesis clock
check reports WNS -5.416 ns and TNS -6586.106 ns. The worst setup
path is from sampler bitmap BRAM to the packed-host write-address
register, with 21 logic levels. The clock override applies to report
analysis after synthesis; it is not a clock-driven implementation
run. Neither 175 MHz nor routed AT is established.

The path passed through shared sampler readiness into the R2
entropy tap. Under PUBLIC_R2, only the R2 scanner consumes that
tap, so the sequencer now drives capture directly from its ready
and pending-half flags. This removes the sampler bitmap from that
capture dependency in RTL. Four official Decaps cases and their
FO rejects pass at 8000. An isolated report root
(`reports/thesis_v51/r2_ready_isolated`) preserves the matched
5.714286 ns post-synthesis check at clean revision `f4b20e7`.
LUT/FF fall from 37,147/21,227 to 36,541/21,199, with BRAM
unchanged at 24 tiles and DSP/latches still zero. WNS improves
from -5.416 to -5.271 ns, but TNS worsens from -6586.106 to
-8838.587 ns. The new worst path still begins at the bitmap
BRAM and ends at the packed-host address; it now traverses
the replay read request, not the capture write request.
There is no routed 175 MHz or AT result.

Replay now issues RAM reads from registered empty-buffer state,
not from the combinational last-word acceptance. This can delay
the next replay row by a clock, but four official Encaps and
Decaps cases plus four FO rejects preserve commit/release at
4958/5000 and 7981/8000 respectively. The simultaneous Y/X
boundary witness still commits and releases at 8000.
The matched 5.714286 ns post-synthesis report at clean revision
`a704ee0` is under `reports/thesis_v51/replay_registered`. WNS
improves from -5.271 to -3.869 ns and TNS from -8838.587 to
-8166.641 ns. LUT/FF are 36,538/21,198, BRAM remains 24 tiles,
and DSP/latches remain zero. The worst setup path still starts
at the sampler bitmap BRAM but now ends at a vector-memory
write-data register, with 16 logic levels. This is not a
routed 175 MHz or AT result.

In the unstalled commit-overlap same-ciphertext pair both jobs
publish at 8000, yet the active Support1 bitmap BRAM read and
write tuples first differ at testbench cycles 115 and 116,
respectively. The multiplier read tuples first differ at 559.
Bitmap tuples include the enable and bank/row only when active
(zero address otherwise); the check excludes low register bits,
data values and physical leakage. It does not claim the two
traces isolate a single secret variable.
No synthesis was run.

Splitting those differences by signal on the current preset, the
Support1 high bitmap first shows differing jointly active read/write
addresses at 115/116 and differing read/write enables at 271/141.
The multiplier bank read-enable vector differs at 559; a row differs
within a jointly enabled bank at 561. The same ciphertext and public
handshake complete at 8000 for both keys. These are clock-sampled
internal trace differences, not an exploit or a physical leakage test.

On the combined commit-overlap release preset at `71a363a`,
eight ordinary cases per mode plus eight FO rejects again release
at 2000/5000/8000/8000. Six canonical decoder stresses cover both
decoder statuses (2 correctable, 4 uncorrectable) and all take
1273 clocks to message, commit at 7981 and release at 8000.
The two Support2 stresses check 228 indices each and release at
5000 after commit at 4958; multiplier read traces still differ.
An injected pending write hits the Decaps missed-release assertion
without a success marker. These are checks on the combined
configuration, not an all-input proof.

The `BothLateX` probe misses the direct bitmap read by one clock
with Y already at its release boundary. With the release guard
disabled, the official C rejection result is correct at cycle 8144.
An experimental direct bitmap/retained-product replay removed the
dense X materialization (the trace entered `ST_MUL_RUN` at 1823
instead of `ST_SCAT_MEM_WAIT` at 1825), but `ST_XOR_ISSUE` still
started at profile cycle 1964 and the job still completed at 8144.
Dense materialization overlapped the multiplication tail; the
extra post-product pass is the critical cost in this probe. The
experiment was not retained. A useful next architecture must avoid
or overlap that pass, not just remove the dense buffer write.

The commit-overlap schedule now arms X's first direct read in
`SA_FLUSH`, after the bitmap write has committed but before sampler
`done`. It preserves the existing `done` transition and the sampler
byte count. `BothLateX` now reads row zero at 1819 with sampler done
at 1820, commits and publishes at 8000, and matches the official C
rejection key. With Y at 554, sampler done at 1802 still falls back.
The synthetic 552-attempt case exercises the newly usable edge.
The earlier 551-attempt rectangle remains conservative; these tests
do not establish a universal SHAKE bound.

```powershell
$cfg = @{Ablation='joint_early_r2_mul'; PairH=$true; DirectWord=$true; EarlyFold=$true; QueryFold=$true; DirectX=$true; S1Lookahead=$true; CommitOverlap=$true; PublicRelease=$true}
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Profile -Cases 6 -DecoderStress
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Encaps -Profile -Cases 2 -StressSupport2
./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 @cfg -Decaps -Cases 1 -InjectLateCommit
```
