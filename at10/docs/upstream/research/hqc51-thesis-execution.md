# HQC-1 Thesis Execution And Evidence Gates

The frozen v5.0 engineering control is Git `4e2ab7b`, route
`pkanc/r8p`, in the original worktree. It is an 8-lane, 128-bit,
125 MHz OOC result. Preserve its C source, vectors, configurations,
and reports. It is not evidence of v5.1 conformance.

## Milestone 1: Specification And Reference

The [HQC team resources](https://pqc-hqc.org/resources.html) list
[v5.1, revised 2026-11-09](https://pqc-hqc.org/doc/hqc_specifications_v5.1.pdf).
The [official C repository](https://gitlab.com/pqc-hqc/hqc) tag
`v5.1.0` resolves to `06567ccbad10580d78dd7863b15d23f41076d57f`.
Keep the official source unmodified; put deterministic RTL stimulus
and any test-only hooks outside it.

The pinned portable HQC-1 drivers pass 100 published KEM KAT cases
and the official intermediate-value transcript, both byte for byte.
SHA-256:

| File | SHA-256 |
| --- | --- |
| PQCkemKAT_32.rsp | c3f6ce304a00685e3aa356ef7cd81dbb35d985a1ff7123610bed9582e3638c1e |
| intermediates_values | 03be64cc6b556347b982ba6f3e52aebb694a2b12def4c8856ac86d9b433b449c |

On a POSIX host with a C11 compiler, Git and OpenSSL development
files, reproduce from the worktree root:

```sh
git clone --depth 1 --branch v5.1.0 https://gitlab.com/pqc-hqc/hqc.git project_v1/reports/thesis_v51/upstream
sh project_v1/scripts/verify_hqc51_reference.sh \
  project_v1/reports/thesis_v51/upstream project_v1/reports/thesis_v51/kat_ref
```

The current run used Alpine WSL, GCC, Alpine OpenSSL headers and
`libcrypto.so.3`. The script supports `CC`, `OPENSSL_INCLUDE_DIR`,
`OPENSSL_CRYPTO_LIB`, and Windows Git under WSL via `GIT` and
`HQC_GIT_CHECKOUT`. The run receipt is `kat_ref/reference_gate.txt`.

## Milestone 2: Conforming RTL Baseline

The old C uses weights 66/75/75 and GF polynomial `0x11d`;
v5.1 uses 67/76/76 and `0x11b`. The dimensions n=17669, n1=46,
n2=384 stay unchanged. The upstream release also changes the
sampling flow, XOF domain separation and RM generator mapping.
The KEM API sizes are ek=2241, dk=32, ct=4433, K=32 bytes.

1. Reproduce official intermediate checkpoints in a separate vector
   adapter: seed derivation, support outputs/order, RM/RS words,
   ciphertext, success key and distinct rejection key. Use the
   official C calls as the expected side, not an RTL transcription.
2. Audit storage depths, weight termination, sampler order and
   multiplier group handling for the new weights. Regenerate field
   constants and coefficient/schedule tables under the pinned
   representation; never change only the GF reduction polynomial.
3. Define the public v5.1 operation boundary. The old RTL accepts
   expanded inputs (including `seed_dk_in` and `sigma_in`). The
   v5.1 32-byte dk requires re-deriving those values and regenerating
   the PKE public key. A diagnostic expanded-key mode, if retained,
   is reported separately and cannot be used for thesis KEM timing.
4. Run KAT-derived RTL tests and FO mutations, then build the v5.1
   control without new experimental architecture changes. Record
   full core latency (including seed-based reconstruction), public
   input/output load time separately, timing and hierarchy resources.

### RTL Stimulus Corpus

The reference command also compiles the out-of-tree test adapter
`project_v1/sim/export_hqc51_vectors.c` against the same pinned C
source. It consumes the official KAT response and checks KeyGen,
Encaps and valid Decaps byte for byte before export. The test
randomness (`m` and `salt`) is replayed with the official NIST RNG;
the decapsulation input is the official 32-byte KEM seed.

Under `kat_ref/rtl_vectors`, each `case_NNN_FIELD.mem` is one
hex byte per address in serialization order, first byte at zero.
The fields are `dk`, `m`, `salt`, `ek`, `ct`, `key`,
`reject_ct`, `reject_key`, `seed_pke`, `sigma`, `seed_dk`, `seed_ek`,
`hash_ek`, `theta`, `support_stream`, `r2`, `e`, `r1`, `em`, `residual`,
`rm_symbols`, `reject_residual`, `reject_rm_symbols`, and
`rs15_` / `rs16_` versions of the residual and RM symbol records. Only the
seed-format `dk` and ciphertext are external decapsulation inputs;
`seed_pke` and `sigma` serve as internal checkpoints.

Each of the 100 cases has one ciphertext mutation across the
U body/tail, V start/end, and salt start/end. The adapter confirms
the public decapsulation output equals upstream `hash_j` computed
via its own parsing, seed expansion and hashing calls, and differs
from the valid key. The mutation ledger and all vector file hashes
are in `fo_mutations.csv` and `vectors_sha256.txt`.

The 2208-byte residual and 46-byte ordered RM output are computed
with upstream vector, key parsing and RM functions for the valid
and mutated ciphertexts. All 100 valid residuals also decode back
to the original message with upstream `code_decode`. Mutated RM
outputs are diagnostic; the rejection key remains the KEM oracle.

### Seed Expansion RTL Gate

`hqc51_seed_expand` is a client for the existing shared 64-bit
`hqc_sponge_fast`, not another Keccak datapath. It sends two
33-byte messages, `seed_kem || 0x10` to SHAKE256 and
`seed_pke || 0x02` to SHA3-512. Byte zero travels in the low
eight bits. The 48-byte SHAKE result is split into the 32-byte
PKE seed and the 16-byte rejection seed; SHA3-512 supplies
`seed_dk` and `seed_ek` in that order. The surrounding sequencer
must grant an idle sponge and retain ownership through `done`.

Run `project_v1/scripts/run_modelsim_hqc51_seed.ps1` after the
software/vector gate. The actual packed-update sponge and UNISIM
LUT models pass 100 official C cases, including patterned input
and output stalls, reset during an operation, a changed input
after latching, and completion pulse checks. All fixture bytes are
checked for X before use. The reported window is 80 clocks from
the accepted start to done without stalls, up to 97 in this test's
stall pattern. See `reports/thesis_v51/modelsim_seed/seed.log`.

### KeyGen, Encaps And Component RTL Gates

Run the following from the repository root after generating the
pinned reference vectors:

```powershell
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_keygen.ps1
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Encaps
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Decaps
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_support.ps1
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_encode.ps1
```

The experimental sequencer configuration (build switch
`HQC51_KEYGEN`) uses the shared sponge for seed expansion and the
v5.1 KeyGen XOF flow. Both top-level tests use weights 67/76/76.
ModelSim passes all 100 fixtures: the entire 2241-byte encapsulation
key (`seed_ek` and `s`) and the internal `seed_dk` match the official
C reference. Accepted start to done is 2761..2769 clocks; readout
is excluded. The test does not exercise a public dk serialization
interface or validate a routed clock frequency.

The same build passes 100 Encaps cases: all 2209 U bytes, 2208 V
bytes, 32 key bytes, internal `hash_ek` and `theta`, all 114
replayed words and all 76 ordered r2 indices per case match the
upstream corpus. Salt is supplied by the test as encapsulation
randomness; the fixture confirms it is the serialized ciphertext
suffix. The top uses separate U/V result ports, not a contiguous
ciphertext serializer. Each case takes 5215 clocks from accepted
start to done, excluding key load and output readback. This is
115 clocks above the 5100-clock goal. See
`reports/thesis_v51/modelsim_keygen/encaps_100.log`.

Enable dense error folding in this build: the packed entropy replay
shares SLOT5 with the standalone E vector, and writing E there
before r1 is sampled corrupts the unread entropy. Folding E into
the encoded vector in SLOT6 keeps SLOT5 immutable until the last
replay word; the simulator checks this configuration dependency.

The standalone support replay test matches 300 ordered sets
(`r2`, `e`, `r1` across 100 cases; 22800 indices). Each set consumes
38 64-bit words from the official random stream, with 459..461
clocks per set in this bench. The test checks ordered indices and
word count, not the integrated Encaps stream or hash schedule.
Logs are `reports/thesis_v51/modelsim_keygen/keygen_100.log` and
the support replay log under `reports/thesis_v51/modelsim_support`.

The `HQC51=1` streaming encoder uses the pinned `0x11b` field and
generator, and maps RM coordinate `j` to `j xor 7`. It matches all
220800 bytes emitted by upstream `code_encode` for the 100 KAT
messages under input delays and output stalls. The internal stream
has 138 codeword beats followed by a separate zero padding beat;
the latter is not part of the codeword. See
`reports/thesis_v51/modelsim_encode/encode.log`.

### Streaming Decoder Migration Gate

`hqc_codec_aligned.HQC51=1` permutes the incoming RM positions by
`j xor 7`, then maps the decoded RS symbols into the old polynomial
basis. The substitution `x -> x+1` takes `0x11d` to `0x11b`, sends
the old primitive element `0x02` to `0x03`, maps all 31 generator
coefficients, and is its own inverse on byte coefficients. Thus the
internal arithmetic and ROMs are unchanged; messages are converted
back to the official basis. This is a compatibility mechanism, not
the architectural contribution or a claim beyond bounded decoding.

After generating the pinned reference vectors, run from the root:

```powershell
$env:HQC_WB_EXPORT_DIR = Join-Path (Get-Location).Path 'project_v1/reports/wb_anchor_vectors'
New-Item -ItemType Directory -Force $env:HQC_WB_EXPORT_DIR | Out-Null
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_rs_gao_model.ps1 -Online
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_decode.ps1
```

The Gao script generates the frozen internal tables, not the v5.1
expected outputs. The fixture generator uses upstream C to inject
15 or 16 distinct RS symbol substitutions before RM encoding. The
400-frame RTL run matches all 18400 RM symbols. All 100 valid and
100 fifteen-error messages match; all 100 tested sixteen-error
frames report uncorrectable. The 100 mutated ciphertext residuals
do not report uncorrectable, which does not imply FO acceptance:
the decoder does not authenticate ciphertexts. Simulation reports
1290/568 clocks from first/last accepted input to output valid with
continuous offered input. The tail is 318 clocks to RS front
completion and 250 more to message valid; the targets (1100/450)
remain unmet. See `reports/thesis_v51/modelsim_decode/decode_100.log`.

### Seed-Format Decaps RTL Gate

The experimental v5.1 top accepts the official 32-byte KEM secret
key on `seed` for Decaps, after ingesting the 4433-byte ciphertext.
It does not read the expanded-key input ports or require a host
public-key load. The shared KeyGen engine reconstructs `seed_ek`,
`seed_dk`, H, Y and S, holding received U/V in immutable slots 2/3.
The regenerated S streams from the existing packed result store
to slot 4. The decrypt multiplier reuses the Y index buffer;
FO re-encryption reuses H from slot 0. No vector RAM is added in
this change. The internal seed output ports remain legacy debug
ports, not a standardized KEM serialization interface.

The Decaps check compares the reconstructed seeds and public-key
hash, all residual beats for canonical U, the FO compare result,
and all 32 bytes of the valid or rejected key. A noncanonical U
tail is unconditionally marked as a mismatch, but its untouched
serialized tail byte is still absorbed by hash J. The arithmetic
path ignores the three out-of-ring bits, so its residual does not
necessarily match upstream C for that malformed input. This does
not bypass re-encryption or shorten the schedule.

ModelSim passes 100 valid and 100 rejected Decaps operations,
including the six mutation locations. Both classes take 11298..11306
cycles from accepted start to observed done, including compressed-key
reconstruction; ciphertext input transport is excluded. Logs are in
`reports/thesis_v51/modelsim_keygen/decaps_100.log`. KeyGen and Encaps
also pass three-case post-integration smoke reruns at 2761 and 5215
clocks. The earlier 100-case KeyGen and Encaps results are retained.

`-Decaps -Cases 1 -Profile` records phase-entry edges. For case 000,
reconstruction (including S copy) takes about 2902 clocks, the
decrypt multiplication/H phase 1534, residual/decoder/J 1797, and
FO re-encryption and selection about 5066. The serialized V compare
alone takes 691 clocks in this control. Retaining H removes an XOF
operation but saves only one clock in this configuration because its
previous execution overlapped r2 sampling. The 8000-cycle target
requires changes beyond the V compare and residual handoff.

### First v5.1 Synthesis Snapshot

From `project_v1`, after generating the internal codec tables:

```powershell
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source scripts/synth_hqc51_baseline.tcl
```

The script consumes the same two define manifests as ModelSim and
fixes P=2 and weights 67/76/76. The first 8 ns OOC synthesis
produced 29424 LUT, 16720 FF, 26 BRAM36-equivalent tiles, zero DSP
and zero latches. Hierarchically the multiplier uses 11788 LUT,
the encode/decode pair 3397, the sponge 4807, and the shared vector
memory 1187. Reports and the revision/dirty receipt are in
`reports/thesis_v51/vivado_baseline`. This is a pre-commit synthesis
snapshot, not a routed timing result or the final four-way ablation.

### Decaps Schedule Experiments

The control above remains available with no extra switches. `-Stream`
keeps the decrypt product resident, streams the residual into a
four-credit decoder queue while hash J uses the other vector port,
and pipelines the FO comparisons. `-Overlap` adds an independent
schedule change: the U multiplier starts as soon as reconstruction
has finished producing S. The scalar port copies S to slot 4 while
the multiplier reads immutable U through the bank port. H(public
key) starts only after the last S copy response. U and V are never
written and no multiplier or BRAM is replicated.

```powershell
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Stream -Decaps
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Overlap -Decaps
powershell -ExecutionPolicy Bypass -File project_v1/scripts/route_hqc51.ps1 -Variant overlap
```

Before the route command, run the Vivado synthesis command above
from `project_v1` with `-tclargs overlap` at the end. Use `stream`
instead to reproduce the stream-only synthesis. Simulations save
independent logs under `modelsim_stream` and `modelsim_overlap`.

| Schedule | Decaps and FO clocks (100 cases each) | Synth LUT | Synth FF | BRAM36 eq. | DSP |
| --- | ---: | ---: | ---: | ---: | ---: |
| Control | 11298..11306 | 29424 | 16720 | 26 | 0 |
| Stream | 10171..10179 | 29743 | 16623 | 26 | 0 |
| Overlap | 10031..10039 | 29456 | 16595 | 26 | 0 |

Case 000 decomposition: direct residual removes 142 clocks from the
pre-codec phase, the queued feed/join removes another 437, and the
V compare falls from 691 to 143 clocks, for 1127 clocks total.
The copy overlap removes 140 more clocks in case 000. The full
valid and reject corpora pass in both candidates, with a 1267-clock
reduction in the maximum versus the control (11.2%). The small area
differences are tool mapping effects on
full designs, not a proven multiplier or decoder area reduction.

For the fixed eight-lane schedule, Decaps makes four ring products
with weights 67, 67, 76 and 76. An idealized fixed-group issue count
is `139 * (9 + 9 + 10 + 10) = 5282` clocks before boundary, setup
and drain costs. This leaves only 2718 clocks at the target for
those costs plus all non-overlapped hashing, sampling and decoding.
Optimizing the V compare alone cannot make the 8000-clock gate.

The first 175 MHz OOC route of `overlap` completes with zero routing
errors and zero error/critical DRC violations, but fails setup:
WNS -2.016 ns, TNS -6888.683 ns and 12282 failing endpoints. Hold
passes at +0.048 ns with no failing endpoints; internal timing
coverage passes. Routed resources are 29876 LUT, 16659 FF, 26 BRAM36
equivalents and DSP0; multiplier hierarchy is 11838 LUT. The worst
path is sequencer state to a packed-output write register (7.512 ns
data delay, 5.619 ns routing); the next is into the scalar vector
write payload. This points to write-source decode/fanout as a first
timing target. It does not explain the full multiplier area gap.
See `vivado_overlap/route_target175/{route_gate.txt,timing_route.rpt}`
under `reports/thesis_v51`. These are schedule comparisons, not the
four architectural ablations or a 175 MHz latency/AT result.

### Write-Path And Multiplier Resource Screens

Both screens are isolated changes on `overlap`, not a joint build.
`writelocal` separates the host result payload selector from the
scalar vector write selector. Slot 6 contributions have only three
sources (encoder, folded error, XOR); those are selected locally
alongside the direct S/U/FO result, with the scalar port using the
one-hot source decode. No packet stage is added. Assertions compare
the local data and region with the original write expressions on
every accepted write. Ten cases per operation and ten FO mutants
pass, with unchanged cycle counts on the tested cases.

`mulretire` moves tail masking from each update to the one shared
retirement stage. Masking is linear under GF(2) XOR; padded bits in
the last row cannot contribute to a different output word. Write
enable, instead of a wide data mask, guards invalid payload cycles.
Both builds pass 122 standalone products, including weights 67/76,
and the case files and per-case cycle ledgers are identical. The
case files were also checked against pinned v5.1 `vect_mul`.
Weight 67/76 directed service times are 1388/1541 clocks in that
testbench. Ten KeyGen, ten Encaps, and six each of valid and rejected
Decaps match the official outputs. Decaps remains at 10031 cycles
on those cases. No route has qualified this multiplier candidate.

| Synthesis screen | KEM LUT | Multiplier LUT | FF | BRAM36 eq. | DSP |
| --- | ---: | ---: | ---: | ---: | ---: |
| Overlap control | 29456 | 11709 | 16595 | 26 | 0 |
| Write local | 29241 | 11608 | 16624 | 26 | 0 |
| Multiplier retirement mask | 28216 | 11044 | 16605 | 26 | 0 |

Select `-WriteLocal` or `-MulRetire` in the KEM runner, and
`-tclargs writelocal` or `-tclargs mulretire` in synthesis. For the
standalone test, run `run_modelsim_sparse_mul_b128_l8.ps1` with
`-Window -SharedFunnel -VendorRam -ReadAhead -SdpOperand -FastStage
-EarlyGroup -PackedWindowRam`, then repeat with `-RetireMask`.
Compare both logs' `CASE PASS` lines in order and the case file
hashes. The 122-case data file SHA-256 is
`328ee5674f0c2b854836f54642f8ce12975de9a76e724ce4aabc5f47956e34e6`.

The `writelocal` 175 MHz OOC route uses 29756 LUT, 16668 FF,
26 BRAM36 equivalents and DSP0. WNS improves from -2.016 to
-1.800 ns, but TNS worsens to -9676.792 ns (16827 failing setup
endpoints). Hold WNS is +0.073 ns and there are zero routing errors.
The new limiting path is multiplier response metadata into the
next-group lane-active enable. It crosses three CARRY4 cells; the
path is 7.267 ns (5.026 ns routing). Thus localized writes alone
do not qualify a timing improvement. For the next candidate,
isolate the group-handoff dependence on same-cycle contribution
popcount and sum comparison. Check any fixed-phase replacement
against the counted handoff on every boundary before routing.
See `vivado_writelocal/route_target175` under `reports/thesis_v51`.

### Fixed-Phase Multiplier Handoff

`handoff` changes only group completion on top of `writelocal`.
Intermediate groups still issue at the 153-clock stride, including
the old four-word retirement tail; the final window changes state
after the existing drain phase. The counted decision remains a
simulation shadow and must equal the new decision on every active
clock. Separate assertions retain the old-tail write count,
prefetch, tagged row retirement and collision checks. The generic
non-early branch still uses counted completion. Vivado confirms
that the three runtime contribution counters are removed in the
fixed-phase build.

Use `-FixedHandoff` in the KEM runner, `-tclargs handoff` for
synthesis and `-Variant handoff` for route. Standalone use
the packed shared-funnel switches above plus `-AllWeights`, and
repeat with `-FixedHandoff` to compare all weights from 1 to 76
under the same random and boundary cases. Both standalone runs
pass 198 products; their ordered cycle lines match, and both
case files match pinned v5.1 `vect_mul` and have SHA-256
`b3484be6dd5fa4fdd4132f6ee26557c003c30a3f6230b67389db752be7055480`.
The integrated check
passes ten KeyGen, ten Encaps, ten valid and ten rejected Decaps;
the sampled operation clocks are 2761/5215/10031/10031, identical
to `writelocal` on the same fixtures.

The separate `handoffretire` option adds the earlier shared tail
mask with `-FixedHandoff -MulRetire` and `-tclargs handoffretire`.
It passes three KeyGen and Encaps cases and six each of valid and
rejected Decaps, with unchanged measured cycles. This joint
option should not be used to attribute an effect to handoff alone.

| Synthesis screen | KEM LUT | Multiplier LUT | FF | BRAM36 eq. | DSP |
| --- | ---: | ---: | ---: | ---: | ---: |
| Write-local control | 29241 | 11608 | 16624 | 26 | 0 |
| Fixed handoff | 29163 | 11523 | 16597 | 26 | 0 |
| Fixed handoff plus shared tail mask | 27709 | 10936 | 16574 | 26 | 0 |

At the same 175 MHz OOC route point, `handoff` improves WNS from
-1.800 to -1.335 ns and TNS from -9676.792 to -5352.361 ns
(12589 failing setup endpoints). Hold passes at +0.058 ns, timing
coverage passes, and there are no routing errors or error/critical
DRC violations. Routed area is 29594 LUT, 16662 FF, 26 BRAM36
equivalents and DSP0; the multiplier hierarchy is 11673 LUT.
The worst path has moved to the RM peak reduction from `winner_q`
to `best_q`: three serial carry comparators and 4.543 ns of routing
in a 6.957 ns data path. The new path suggests retiming the peak
tournament and checking tie order and final-symbol latency against
the existing decoder corpus. 175 MHz remains unqualified, and
`handoffretire` has not been routed. Results are under
`reports/thesis_v51/vivado_handoff/route_target175`.

### RM Peak Reduction Pipeline

`rmpeak` adds one register between the four-winner batch tournament
and the comparison against the running maximum. The batch carries
its phase in the existing winner index, and initialization flushes
the valid bit. Comparisons remain strict on magnitude: ties retain
the earlier coefficient, even when the signs differ. The launch
interval is still 16 clocks and first-result latency is 24 instead
of 23. This stage is a timing experiment, not a decode speedup.

Run `run_modelsim_hqc51_decode.ps1 -PeakPipe` for the official
400-frame RS-RM corpus and the independent RM gate. The latter
passes 100804 cases including four explicit ties, 24 reset positions,
and a 64-frame burst with gaps. The decoder's maximum first/last
accepted input to output-valid times are 1291/569 clocks (both
increase by one), still above the 1100/450 targets.

Run `run_modelsim_hqc51_keygen.ps1 -PeakPipe -Decaps -Cases 10` for
the integration screen. The physical comparison is `handoff` versus
`rmpeak` (synthesis `-tclargs rmpeak`, route `-Variant rmpeak`), so
the multiplier tail-mask experiment is excluded from this comparison.

All ten valid and ten rejected integration cases pass at 10031
clocks, equal to the `handoff` run on the same cases. Post-synthesis
whole-KEM utilization is 29250 LUT, 16617 FF, 26 BRAM36 equivalents
and DSP0; the RM hierarchy rises from 756 to 937 LUT. The standalone
decoder profile places 319 clocks before RS front completion and
250 after. At the observed 722-clock first-to-last input span,
the 1100-clock first-word bound actually limits the tail to 378,
tighter than the independent 450-clock bound. Both the streaming
schedule and recovery require attention; fixing setup alone cannot
close that cycle gap.

The 175 MHz OOC route is a negative result. Relative to `handoff`,
WNS worsens from -1.335 to -1.603 ns and TNS from -5352.361 to
-6645.927 ns (12596 failing endpoints). Hold passes at +0.073 ns,
with no routing errors or error/critical DRC. Routed utilization
is 29688 LUT, 16696 FF, 26 BRAM36 equivalents and DSP0. The worst
path moves from the RM tournament to the multiplier's logical-word
metadata driving the bank-local LUTRAM update (6.910 ns data delay,
5.696 ns routing). Keep `handoff` as the timing control; do not adopt
`rmpeak` into the main candidate. Reports are under
`reports/thesis_v51/vivado_rmpeak/route_target175`.

### Multiplier Wrap Predecode

`wrapdecode` adds one isolated change to `handoff`: classify the
logical word during the first existing read-metadata stage, then
carry five bits alongside the token. The response still gates the
classification with its original data-valid condition. There is
no extra pipeline stage, new port, or change to request/retire timing.
The RTL assertion checks bit-for-bit equivalence on each valid
token, including first wrap (138) and end of wrapped body (276).

Use `-WrapDecode` on the standalone packed shared-funnel regression
with `-FixedHandoff -AllWeights`. All 198 products pass the pinned
v5.1 C check; the ordered cycle ledger and case file SHA-256 match
the handoff control. Use the KEM runner with `-WrapDecode -Cases 6`
for KeyGen, `-Encaps`, and `-Decaps` (which also tests FO). All four
six-case screens pass at 2761/5215/10031/10031 cycles, respectively.
Synthesis `-tclargs wrapdecode` reports 28946 LUT, 16536 FF, 26
BRAM36 equivalents and DSP0. The multiplier subtotal falls from
11523 to 10622 LUT in the matched synthesis comparison.

At the matched 175 MHz OOC point, route with `-Variant wrapdecode`.
The multiplier falls from 11673 to 10992 routed LUT, a 681 LUT
reduction (5.8%). Whole-KEM area is 29491 LUT, 16623 FF, 26 BRAM36
equivalents and DSP0. The WNS/TNS are -2.041/-5873.230 ns (11668
failing setup endpoints), worse than `handoff` at -1.335/-5352.361.
Hold passes at +0.062 ns, with zero routing errors and no critical
or error DRC violations. The worst path starts in the sequencer
and ends at the packed output write-data capture; it has 15 logic
levels and 5.889 ns of routing out of 7.685 ns total data delay.
Retain the candidate for multiplier area experiments, but do not
promote it over `handoff` for timing. Reports are under
`reports/thesis_v51/vivado_wrapdecode/route_target175`.

### Packed Output Split Capture

`splitcapture` isolates one change on `wrapdecode`: capture the
four producer payloads and their one-hot tag in the existing
write-packet stage, then mux at RAM writeback. The valid, address
and tail registers keep their original edges. A simulation shadow
compares the effective RAM payload on each enabled write. No extra
write stage or BRAM port is introduced.

Use `-SplitCapture -Cases 6` for KeyGen, `-Encaps` and `-Decaps`.
All six-case screens pass, including rejected Decaps, at
2761/5215/10031/10031 cycles. Synthesis (`-tclargs splitcapture`)
reports 28751 LUT, 16933 FF, 26 BRAM36 equivalents and DSP0
(195 fewer LUT and 397 more FF than `wrapdecode` before routing).
This is a timing experiment, not evidence of lower switching power.

`-Encaps -Profile -Cases 2` produces a matched phase ledger for
both variants. Of the 5215 cycles, controller states attribute
1434 to hash, 1657 to support, 1545 to multiply and 578 to other
work; the remaining clock is at the transaction boundary. The
miscellaneous states include 291 prefill, 142 U-write and 141
V-write clocks. The multiplier and sampler are busy for 3082 and
2062 clocks respectively, overlapping for 1371; those activity
counters are not additive with the state counts. The prefill and
writeback windows are large enough to investigate for the
115-clock gap to the Encaps target.

Route with `-Variant splitcapture` at the same 175 MHz OOC point.
WNS improves from -2.041 to -1.463 ns versus `wrapdecode`, and TNS
from -5873.230 to -3304.392 ns. There are 9309 failing setup
endpoints, +0.044 ns hold slack, zero routing errors, and no
critical or error DRC violations. Routed utilization is 29290 LUT,
16964 FF, 26 BRAM36 equivalents, DSP0, and 11068 multiplier LUT.
The worst path is now between the two sampler bitmap BRAM halves,
not the packed output register. `handoff` still has better WNS
(-1.335 ns), although `splitcapture` has better TNS. Neither
closes 175 MHz; retain both as distinct comparison points. Reports
are in `reports/thesis_v51/vivado_splitcapture/route_target175`.

### Sampler Local Write And Index Lookahead

`bitmaplocal` isolates the two bitmap BRAM writeback cones on
`splitcapture`. A committed high-row write can only set a
previously clear bit in the queried half. A Support1 duplicate is
discarded, and a Support2 duplicate is replaced with the seven-bit
`fix_i`, which always belongs to the low register bitmap. Hence
each high bank can update its own read word without the global
cross-bank mux. Assertions compare both local enables, addresses
and payloads against the original logic at each commit.

`bitmapfast` adds the existing index lookahead path to
`bitmaplocal`; the two changes can be measured separately.
The standalone `run_modelsim_hqc51_support.ps1 -BitmapLocal` run
passes 300 reference supports, 22800 indices, and all 41700
dense readback rows including padding. This auxiliary harness
uses the existing range CSA and is not a KEM cycle measurement.

Use `-BitmapLocal` or `-BitmapFast` in the KEM runner and
`-tclargs bitmaplocal` or `-tclargs bitmapfast` in synthesis.
Six matched KeyGen/Encaps/valid Decaps/FO cases pass. The local
write alone remains at 2761/5215/10031/10031 clocks; the faster
lookahead schedule measures 2761/4958/9767/9767 clocks. The
Encaps profile shows that U can now be emitted during the first
multiply rather than in a separate 142-clock write phase. The
second multiply still runs, and the 291-clock prefill is unchanged.

The 100-case official Encaps regression passes at exactly 4958
clocks for every case, including ciphertext, shared key and
random-stream checks. This clears the cycle target by 142 clocks,
not the 175 MHz timing target. The Decaps/FO cycle result remains
a six-case screen and is 1767 clocks above its target.

| Variant | Synth KEM LUT | Synth sampler LUT | FF | BRAM36 eq. | DSP |
| --- | ---: | ---: | ---: | ---: | ---: |
| Split capture | 28751 | 2313 | 16933 | 26 | 0 |
| Bitmap local | 29001 | 2351 | 16936 | 26 | 0 |
| Bitmap lookahead plus local | 28657 | 2622 | 16917 | 26 | 0 |

At 175 MHz OOC, `bitmapfast` routes to 29381 LUT, 16995 FF, 26
BRAM36 equivalents and DSP0. The multiplier/sampler hierarchies
use 10924/2767 LUT. WNS/TNS are -1.532/-5963.885 ns, compared
with -1.463/-3304.392 ns for `splitcapture`; 13984 setup endpoints
fail. Hold slack is +0.052 ns, internal coverage passes, and there
are no routing errors or error/critical DRC violations. The new
worst path goes from the high bitmap BRAM to the low repair
bitmap register instead of to the other high BRAM. Predecoding
the normal and repair masks before the duplicate decision is the
next timing hypothesis. The local-only variant was synthesized,
not routed. Retain `bitmapfast` as a cycle candidate; it is not
an improvement to the timing control or a joint target pass.
Reports are in `reports/thesis_v51/vivado_bitmapfast/route_target175`.

### Low Bitmap Mask: Timing Experiment And Full-Corpus Gate

`bitmapmask` decodes the low target and repair bit masks separately
before the high bitmap hit is available. At commit, two enable bits
select the mask to OR into the low register bitmap. A simulation
assertion checks bit-for-bit equality with the old committed mask,
including commits for which the low bitmap must stay unchanged. The
change adds no sampler state, cycle, or memory port.

Use `-BitmapMask` in the KEM and support runners, `-tclargs bitmapmask`
in synthesis and `-Variant bitmapmask` in the route wrapper. The
support replay checks 300 sets, 22800 ordered indices and 41700
dense rows; it exercises 116 low inserts, one low duplicate repair
and 55 high-to-low repairs. The full KAT-derived KeyGen and Encaps
corpora pass at 2761 to 2769 and exactly 4958 clocks, respectively,
over 100 cases each. The 100 valid and 100 mutated Decaps
cases pass, including C-derived rejection keys and the FO result.
Both observed Decaps cycle ranges are 9767 to 9775. The earlier
six-case screen missed the upper end; use 9775 when computing
the gap to the 8000-cycle gate. Equal observed ranges do not prove
constant time or equal valid/reject latency per case.
The matching 8-clock spread is already present in KeyGen, so the
Decaps spread cannot be attributed to FO from these aggregate
ranges. The full run logs are under `modelsim_bitmapmask`:
`keygen_100.log`, `encaps_100_profile.log`, and `decaps_100.log`.

| 175 MHz OOC comparison | KEM LUT | Sampler LUT | FF | BRAM36 eq. | DSP | WNS / TNS (ns) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| bitmapfast | 29381 | 2767 | 16995 | 26 | 0 | -1.532 / -5963.885 |
| bitmapmask | 29671 | 2556 | 16989 | 26 | 0 | -1.302 / -3138.651 |

Before routing, the new design uses 29013 KEM LUT and 2517 sampler
LUT. After routing, the sampler saves 211 LUT but total LUT use
increases by 290. Hold slack is +0.075 ns, with no hold violations,
routing errors, latches or critical/error DRC; 10061 setup endpoints
fail. The new worst path goes from the sequencer state register to
vector RAM write-data capture, with 5.543 ns routing in 6.854 ns.
Keep the experiment separate: it improves measured setup slack at
this route point, but passes neither the KEM area nor the timing gate.
See `vivado_bitmapmask/route_target175` (input checkpoint blob
`4bb0a33a29bc47f0a09eeeaef9fe3a3dc1cd96f4`).

The `-BitmapMask -Decaps -Profile -Cases 2` screen gives the same
phase markers for both valid and rejected cases: cycle 2762 at
public-key reconstruction handoff, 4154 at decoder start, 5514 at
the post-decode hash start, and 9768 at the done state (9767 measured
transaction clocks). The decoder gate alone cannot remove the
1775-clock worst-case gap. Compare multiplication service time plus
FO stream/copy time separately from decoder first/last-word latency.
In particular, don't add the savings from a standalone decoder
schedule and overlapped integration phases without measuring the
actual KEM critical schedule.

## Milestone 3: Two Independent Contributions

### Packed Funnel Mapping Experiment

`pairfunnel` replaces only the bank-local shared funnel on
`bitmapfast`. Each of seven binary stages discards unused upper
bits and maps two 2:1 muxes with a common select to one LUT6_2
where possible. No memory or schedule changes are enabled. The
shadow compares every valid funnel contribution to the original
256-bit shift before the final sparse word mask.

Use `-PairFunnel` in the KEM runner or the standalone packed
shared-funnel runner. For the standalone test also select
`-FixedHandoff -WrapDecode -AllWeights`. Against the same control,
all 198 products and three reset test lines match, including
weights 67 and 76 at 1388 and 1541 clocks. The case file SHA-256
matches the fixed-handoff control above and checks against pinned
v5.1 C. Six valid and six rejected KEM decapsulations pass at
9767 clocks. This is an integration screen, not another 100-case KAT.

Vivado `-tclargs pairfunnel` on the same part and configuration
uses 28306 LUT, 16921 FF, 26 BRAM36 equivalents and DSP0, versus
28657 LUT and 16917 FF for `bitmapfast`. The multiplier itself
uses **10703 LUT** rather than **10652 LUT**, with both at 1024
LUTRAM sites. Manual packing did not improve the target hierarchy.
Do not promote this build or claim routed savings; no route was run.

### Physical Rephasing Model

For origin `b` and output word `j`, the physical bit address is
`(b + 128*j) mod 17669`. Before wrap, the alignment is
`b mod 128`. After wrap, it is `(b - 5) mod 128`, because the
last physical word has five valid bits. This replaces the current
whole wrapped segment's 128-bit logical-word rebuild with a
change of alignment, plus special handling at the tail itself.

Run `python project_v1/scripts/check_l8_physical_rephase.py` from
the worktree root. It checks 2455991 output windows, all possible
origins, against a circular rotation of one deterministic polynomial.
There are 17530 crossing windows, of which 16836 require three
physical words. Every non-crossing window needs at most two words.
The script also checks the available physical rows on the existing
read calendar. For fine shifts below five, 49340 windows can use
an earlier response; the first eligible word can issue on the
physical tail event and subsequent words on their earlier raw
response. No new bank read is assumed.

Including all possible injection skews and the existing response
latency, modeled contribution phase minus output word is 4 to 17.
Thus a modeled write follows the previous occupant of the same
16-entry slot (retired at offset 2) and precedes its own retirement
(offset 18). A new group's earliest write is at phase 4; the
previous group retires its last four words at phases 0 through 3.
Validate these bounds against the integrated RTL alongside the raw
carry across no-read hops, then compare routed area and service
clocks. The model alone does not prove RTL behavior or mapped savings.

### Physical Rephasing RTL

`rephase` leaves the 8-bank read calendar unchanged. The carry
register retains the raw previous physical word. The alignment
phase is corrected once in the response metadata, and the head
response uses the five cached tail bits to form its low operand.
For fine shifts 0 through 4, the physical tail can supply the
first crossing-adjacent output before the head arrives. Subsequent
wrapped outputs on that token use the earlier aligned physical
word. The default schedule, memory depth, and product protocol
are unchanged. `tailcarry` moves the one exceptional splice
from the head response to the tail carry register; it changes
no addresses or service cycles relative to `rephase`.
`rawhigh` instead drops the wide zero selection on the high
operand: all real contributions fit before or on the last
physical read. It uses the unmodified head splice, with no
tailcarry changes. The model checks this response availability
for every origin and RTL asserts that a synthetic response
never owns a contribution.

In the standalone packed shared-funnel runner, add either
`-Rephase`, `-TailCarry` or `-RawHigh` together with
`-FixedHandoff -WrapDecode`.
The 198-case `-AllWeights` rephase run matches the control's
198 products and three reset test lines, with the same case file
SHA-256 and a successful pinned v5.1 C check. `-SeamSweep` covers
all 128 starts in the penultimate physical word and all five
starts in the last physical word. Both tailcarry and rawhigh
pass 331 cases, with identical case file SHA-256
`84b1e342a7742b79767707b8d37cb86973acfe28c5daa74ee1efc5c38fe9e3bf`.
No read collision, slot alias, late write, bad retirement tag,
or early-group drain assertion fires.

Use the same switches in the KEM runner and `-tclargs rephase`,
`-tclargs tailcarry` or `-tclargs rawhigh` in synthesis.
Six-case integration screens pass for all three variants
at 2761/4958/9767/9767 clocks. Module service clocks
remain 1388 and 1541 at weights 67 and 76.

| Matched synth variant | KEM LUT | Multiplier LUT | FF | BRAM36 eq. | DSP |
| --- | ---: | ---: | ---: | ---: | ---: |
| bitmapfast | 28657 | 10652 | 16917 | 26 | 0 |
| rephase | 28434 | 8393 | 17078 | 26 | 0 |
| tailcarry | 27510 | 8511 | 16994 | 26 | 0 |
| rawhigh | 27267 | 8183 | 17037 | 26 | 0 |

The largest isolated LUT saving is 2469 (23.2%) in the
multiplier. This is not a 2469-LUT whole-KEM saving: Vivado's
reconstructed hierarchy attributes more logic to the sequencer
and its memory boundary in these runs. Compare checkpoints at
equal clock constraints using `route_hqc51.ps1 -Variant rephase`,
`-Variant tailcarry` and `-Variant rawhigh`.

Only `rephase` also has the 100-case integration run per operation.
All comparisons pass at 2761..2769, 4958, 9767..9775 and
9767..9775 clocks for KeyGen, Encaps, Decaps and FO respectively.
The maxima are unchanged against the bitmapmask full-corpus logs;
the synthesis and route controls remain `bitmapfast` because its
sampler flags match the rephase family.

| 175 MHz OOC | KEM LUT | Multiplier LUT | FF | WNS / TNS (ns) | WHS (ns) |
| --- | ---: | ---: | ---: | ---: | ---: |
| bitmapfast | 29381 | 10924 | 16995 | -1.532 / -5963.885 | +0.052 |
| rephase | 28808 | 8466 | 17099 | -1.688 / -4685.847 | +0.037 |
| tailcarry | 28267 | 8861 | 17096 | -1.685 / -5096.556 | +0.077 |
| rawhigh | 28043 | 8770 | 17146 | -2.081 / -9734.388 | +0.070 |

Rephase saves 2458 routed multiplier LUT (22.5%) and 573 KEM LUT
without a service-cycle regression. Its setup limit moves to the
sequencer-to-vector write-data path. The tailcarry bottleneck is
instead a rising-to-falling-edge path from the RS basis controller
to a shared GF product register (2.857 ns requirement). Neither
path is evidence of qualified 175 MHz operation. Rawhigh has the
lowest total LUT at this route point but worsens WNS by 0.549 ns
against bitmapfast, with the same vector-write bottleneck as
rephase. All three candidates retain 26 BRAM36 equivalents and
DSP0; hold, routing completeness and critical/error DRC checks
pass. Keep rephase as the matched multiplier area candidate
(1466 LUT above its gate), and rawhigh as a separate area-only
comparison, not a timing or AT winner.

### Rephase With Shared Last-Word Mask

`rephaseretire` changes only the mask placement relative to
`rephase`: apply the five-bit tail mask once at retirement
after the bank XOR, instead of once per contributing bank.
The same write enable, address and group timing are used.
For any contributions to the final word, bitwise masking
distributes over their XOR, including across group accumulation.

Run the KEM smoke test with `-RephaseRetire -Cases 6` for all
operations, and synthesize with `-tclargs rephaseretire`.
For the standalone 331-case run, use the rephase switches above
with `-RetireMask -AllWeights -SeamSweep -PinnedV51 -RandomCases 100`.
The 331 products pass pinned v5.1 C, match the tailcarry/rawhigh
fixture SHA-256 above, and retain 1388/1541 clocks at weights
67/76. Six KEM vectors per operation pass at
2761/4958/9767/9767 clocks; this is not a 100-case integration run.

The matched synthesis uses 26892 KEM LUT, 9127 multiplier LUT,
17037 FF, 26 BRAM36 equivalents and DSP0. Relative to rephase,
whole-KEM LUT decreases by 1542 but multiplier LUT increases
by 734. At 175 MHz OOC (`route_hqc51.ps1 -Variant rephaseretire`),
whole-KEM LUT is 27636, multiplier LUT 9670, FF 17084, BRAM36
equivalents 26 and DSP0. Compared with rephase, the routed KEM
saves 1172 LUT but the multiplier uses 1204 more. WNS/TNS are
-1.670/-6125.451 ns (13755 setup endpoints); WHS is +0.077 ns.
Routing errors and critical/error DRC are both zero.
The longest setup violation runs from the sequencer into the
RS recovery cache on the falling edge. Keep this as an area-only
comparison, not a 175 MHz or multiplier-area winner. The main
multiplier candidate remains rephase.

### Contribution Gates

| Line | Candidate requirement |
| --- | --- |
| Eight-lane sparse multiply | One canonical dense polynomial with low-bit bank interleaving. Prove request/write ownership, tail wrap and safe accumulation retirement. <=7000 routed multiplier LUT, no same-version service-cycle regression. Compare 1/2/4/8 lanes and isolate alignment, accumulation and bank costs. |
| Streaming RS-RM decode | Quantify RM pair-peak reduction and RS bounded-row updates/direct recovery separately, with shared GF resources counted. <=2200 routed LUT, <=2.5 BRAM36 equivalents, DSP0, 175 MHz with nonnegative setup/hold, first-/last-accepted word to message <=1100/450 cycles at matched input cadence. |

Run directed wrap/reset and randomized multiplier tests, and
RM tie, RS bounded correction, beyond-bound diagnostics and KEM
FO regression. Record intermediate invalid outputs separately from
end-to-end FO behavior. Cycle regularity is not a power/EM claim.

## Milestone 4: Complete KEM And Thesis Evidence

The matched early-hash four-way ablation, full-corpus receipts
and same-device routed comparison are documented in
[HQC v5.1 whole-KEM ablation](hqc51-kem-ablation.md).

Run four matched v5.1 implementations: control, multiplier only,
decoder only, and combined. Use one common part, interface,
clock definitions, Vivado version and measurement boundary.
On one complete Artix-7 `xc7a200tfbg484-3` checkpoint require:

- <=20000 LUT, <=13000 FF, <=20 BRAM36 equivalents, and DSP0.
- 175 MHz OOC, nonnegative setup and hold slack, zero violating
  endpoints, no internal timing coverage gaps or routing errors.
- KeyGen/Encaps/Decaps/FO rejection <=3000/5100/8000/8000 cycles.
- <=700 eSlice-ms for the sum of the three successful operations;
  report eSlice weights and all raw resources as well.

Run `project_v1/scripts/check_hqc51_thesis_point.ps1 -Variant rephase`
from the worktree to summarize these whole-KEM gates as JSON. It requires
all four 100-case operations, verifies the route's input
checkpoint blob, and uses routed utilization, actual setup and
hold endpoint counts, and worst observed cycles. It leaves AT
null for a non-timing-closed point. The script does not replace
independent contribution checks, matching source manifests or
board signoff.
The proxy is `max((LUT+848*BRAM36)/4,(FF+548*BRAM36)/8)`.
At 175 MHz, 20000 LUT and 20 BRAM36 already consume 9240 proxy
slices, allowing only 13257 total successful-operation clocks
at AT 700. The separate cycle caps sum to 16100; simply reaching
all resource and cycle caps independently does not pass AT.

Each experiment must retain Git provenance, input/output hashes,
cycle profiles and utilization/timing reports. The thesis should
include architecture diagrams, schedule and storage invariants,
ablation tables and discrepancy/limitation analysis. Compare
complete KEMs with complete KEMs; standalone tables are separate.
Label different specification revisions, compression modes, FPGA
parts, transport overhead and unverified clock claims explicitly.
These are technical evidence gates, not a guarantee of institutional
graduation approval.
