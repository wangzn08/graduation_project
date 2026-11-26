# Root-grid certificate for reduced RS recovery

This is a software feasibility experiment on the same internal GRS
mapping as the existing bounded Welch-Berlekamp decoder. It does
not change the RTL, claim a new decoding radius, or specify raw
uncorrectable-output compatibility.

Let `H` interpolate the first 16 received ordinates and `A` be the
monic vanishing polynomial of those anchor points. The solver
returns a minimal weighted-rank row `(U,E)`. Its remaining 30
constraints are `U(a)=z(a)E(a)`, where `z=(r/w-H)/A` on
those points. The current recovery constructs `A*U` and checks
exact division by `E`, with a quotient of degree below 16.

The alternative certifies that `E` has exactly `deg(E)` distinct
roots on the 46-point evaluation grid, with `deg(U)<deg(E)<=15`
and `E` nonzero. Each root divides `A*U`: an anchor root
divides `A`, and a non-anchor root divides `U` by the solver
constraint. The grid certificate therefore implies exact division
and the degree bound without either computing the numerator or
performing polynomial division.

Conversely, if exact division accepts the minimal row, the quotient
plus `H` gives a codeword that can only disagree at roots of `E`.
The product of the linear factors of precisely those disagreements
is a valid locator for the same reduced constraints: its product
with `f-H` vanishes on all anchors. If this locator had smaller
degree than `E`, its reduced row would have smaller weighted rank.
Thus the accepted minimal row's locator splits over the evaluation
grid with no repeated or extraneous roots. This argument relies on
the solver's minimality and maintained constraints, not just on a
degree bound for an arbitrary row.

The 16 systematic coordinates are non-anchors. At a nonroot, the
received symbol is already the decoded symbol. At a simple root,
evaluate `f(a)=H(a)+A(a)*U_derivative(a)/E_derivative(a)`
and multiply by the coordinate weight. In characteristic two,
`E(a)=E_even(a^2)+a*E_odd(a^2)` and
`E_derivative(a)=E_odd(a^2)`, so the root scan can produce the
derivative without another polynomial pass.

Run from the worktree:

```powershell
powershell -ExecutionPolicy Bypass -File project_v1/scripts/run_rs_gao_model.ps1 -RootGrid
```

All 4900 decisions and all 1700 bounded-success messages match
exact division and the independent bounded oracle. The observed
maximum of nine systematic roots is not a hardware budget; a
fixed deadline must cover 15, with neutral operations on other
positions. The software check intentionally skips work on
nonroots and is not a constant-cycle implementation.

## Fixed Four-Lane Issue Screen

The same command now also runs a cycle-counted schedule on all
4900 cases. It always issues 834 products through four logical
lanes and 16 inversions through one logical reciprocal port.
The product checks include rejected inputs; dummy inverse
operands at zero keep the schedule defined.

| Phase | Modeled clocks |
| --- | ---: |
| Sixteen packed coefficient reads and drain | 17 |
| Scan 23 point pairs; advance two systematic derivatives in every combine edge | 184 |
| Finish the systematic derivatives in four-point groups | 13 |
| Four correction groups, three product phases each | 12 |
| Total | 226 |

The root merge uses only two product lanes, so 46 of the 96
systematic derivative products occupy otherwise unused slots.
The single inverse runs alongside the GF products, draining
one of the two derivatives after each systematic pair.
No schedule step depends on the received word or root count.

The model stages the packed coefficient return and both public
constant tables before use. It checks one update per `j mod 4`
U state bank per edge and at most two distinct U coefficient
reads during the drain. The 7-byte odd-U coefficient store must
therefore expose two logical read ports; the two E coefficients
are a single broadcast pair. It also checks that all 16
reciprocals are ready before correction. The model assumes a
registered product per lane per cycle; it does not validate RAM
inference, physical path delay or integration with the live WB
front end. Cache the 16 required `H(a)` values
from the existing WB normalization rather than recomputing the
Horner evaluation shown in the test oracle. The existing
recovery tail is 250 measured clocks, leaving only 24 clocks
for extra hardware overhead if this is to beat it. Even that
saving would not close the front-end portion of the full
first-word latency gap. First measure mapped area after
eliminating numerator, quotient and remainder stores; then
verify v5.1 decoder/KEM vectors and FO behavior.

## RTL Fixture Interface

Set `HQC_WB_EXPORT_DIR` to a dedicated existing report directory
and `HQC_WB_EXPORT_ALL=1`, then rerun `-RootGrid`. The model
exports 4900 frames in the same order as `expected_message.mem`
and `expected_status.mem`. These are internal-field fixtures,
not v5.1 KEM vectors.

| File | Layout |
| --- | --- |
| `root_grid_coefficients.mem` | 16 words per frame, one `{E[j],U[j]}` packed pair per line |
| `root_grid_h.mem` | 128 bits of cached H values per frame |
| `root_grid_received.mem` | 128 bits of received systematic symbols per frame |
| `root_grid_pairs.mem` | 23 x 32-bit public ROM, two `{x^2,x}` lanes per row |
| `root_grid_quads.mem` | 4 x 96-bit public ROM, four `{x^2,A(x)*w,w}` lanes per row |

Lane zero occupies the low bits. The export rejects a polynomial
that would be truncated by the 16-word coefficient interface.

## Standalone RTL Screen

`hqc_wb_recover_root_grid` accepts the two systematic vectors at
start and requests 16 coefficient pairs in order. A coefficient
source with one clock of latency and no bubbles gives 226 clocks
from accepted start to `out_valid`. The controller retains the
odd U coefficients, advances U derivatives during the root merge,
and writes one state word per bank per edge. The inverse slots
are fixed by the scan index. Degree and root failure select a
zero result with `uncorrectable`; they do not shorten the frame.

From the worktree root, regenerate the full fixture set before
running the standalone regression:

```powershell
$env:HQC_WB_EXPORT_DIR = Join-Path $PWD 'project_v1/reports/thesis_v51/root_grid_vectors'
$env:HQC_WB_EXPORT_ALL = '1'
New-Item -ItemType Directory -Force $env:HQC_WB_EXPORT_DIR | Out-Null
./project_v1/scripts/run_rs_gao_model.ps1 -RootGrid
./project_v1/scripts/run_modelsim_root_grid.ps1
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_root_grid_ooc.tcl
```

ModelSim checks bit-exact messages and status across 4900 frames
(1700 accepted), the exact output edge, sequential coefficient
requests, output backpressure, and reset during pending inverse
work. The OOC wrapper charges all four existing GF products and
one inverse, but excludes the WB front end, RM, and live anchor
cache. Its resource report is not the complete RS-RM area.

Vivado 2022.2 on xc7a200tfbg484-3 reports 1196 LUT, 832 FF,
zero BRAM and zero DSP after routing at the 175 MHz constraint.
Setup does not close: WNS -0.655 ns, TNS -29.976 ns over 67
endpoints. Hold slack is +0.117 ns, and routing errors are zero.
The critical path is from the recovery row selector to a
falling-edge GF product register (3.406 ns data delay, including
2.677 ns routing). These are internal OOC results without board
I/O constraints. Reports are in `vivado_root_grid_ooc`.

## Prefetch And Streamed Decoder Integration

The active derivative row now remains in per-lane registers.
The next U row and reciprocals are loaded at the previous row
boundary, and H is captured one edge before correction. All 4900
standalone tests still pass at 226 clocks. With same OOC settings
(`route_root_grid_ooc.tcl -tclargs prefetch`), the result uses
1180 LUT, 1075 FF, zero BRAM and zero DSP. WNS improves to
-0.464 ns and TNS to -14.560 ns (65 failing endpoints, hold
+0.132 ns). The limiting path moves from the binary row selector
to the pair selector in the MERGE operand path; 175 MHz remains
unqualified. The original OOC source is Git `3f0a693`.

The integrated option caches 16 H responses and corresponding
received systematic bytes at live WB basis consumption. It reads
the winning E/U coefficient pair from the original synchronous
basis port and shares the four GF lanes and inverse with the
front end. It does not alter the field conversion or the RM
decoder. Since root-grid recovery has no shared prefix/quotient
ROM, both sides of the recovery ablation use the local RM prefix
ROM. The old shared-ROM production build remains unchanged when
neither experiment flag is set.

From the worktree root:

```powershell
./project_v1/scripts/run_modelsim_hqc51_decode.ps1 -LocalPrefix
./project_v1/scripts/run_modelsim_hqc51_decode.ps1 -RootGrid
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_decoder_recovery_ooc.tcl -tclargs local_prefix
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_decoder_recovery_ooc.tcl -tclargs root_grid
```

Each decode run passes 100 frames in each of the valid, mutated
ciphertext residual, 15-symbol-error, and 16-symbol-error
classes of the pinned C fixture pack. First/last-word to message
changes from 1290/568 to 1266/544 clocks. Last word to basis
completion is 318 clocks in both cases; recovery changes from
250 to 226. Neither result passes the 1100/450 latency caps.

The matched complete-decoder OOC routes use the same
xc7a200tfbg484-3 and 175 MHz constraint:

| Recovery | LUT | FF | BRAM36 eq. | DSP | WNS / TNS (ns) | WHS (ns) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Direct, local prefix | 2803 | 2182 | 3.5 | 0 | -0.965 / -118.159 | +0.073 |
| Root grid, local prefix | 2996 | 2892 | 1.5 | 0 | -1.189 / -69.868 | +0.060 |

Both routes have zero routing errors. Root grid saves two
BRAM36 equivalents but adds 193 LUT and 710 FF. The root-grid
worst path is now in the RM winner-to-best comparator. The
complete root-grid decoder passes the BRAM/DSP targets but
misses the LUT, timing and latency targets. In particular, the
standalone recovery's 1180 LUT is not the full decoder area.

The joint rephase/root-grid KEM smoke check
(`run_modelsim_hqc51_keygen.ps1 -Rephase -RootGrid -Decaps -Cases 6`)
passes six valid cases and six FO rejects at 9767 clocks. This
is not the complete KEM gate. The one-case profile sees message
acceptance move from cycle 5451 to 5427; the re-encryption
`DC_G_START` remains at 5514 and total latency does not change.
Both traces wait in `DC_HJ_RUN` until that edge (from 5453
with direct recovery and 5429 with root grid). On this vector,
the rejection hash, not the decoder, limits this part of the
KEM schedule. These event traces cover one valid/mutated pair,
not a maximum over the full corpus.

## Early Rejection Hash Screen

`-EarlyRejectHash` starts H_J after the last hash_ek beat
instead of at codec start. H_J reads immutable U/V on the
scalar port while the residual multiply finishes on the bank
ports. The existing product-ready gate, residual queue and
FO key selection are unchanged. This variant requires the
v5.1 direct-residual and copy-overlap schedule.

Run `run_modelsim_hqc51_keygen.ps1 -Rephase -Decaps -Cases 6
-EarlyRejectHash` with and without `-RootGrid`. Each run passes
six valid plus six FO rejected instances:

| Recovery and hash schedule | Decaps / FO clocks |
| --- | ---: |
| Direct, original hash launch | 9767 |
| Root grid, original hash launch | 9767 |
| Direct, early hash launch | 9706 |
| Root grid, early hash launch | 9682 |

On the first joint profile, H_J completes at clock 4960,
the decoder message arrives at 5427, and re-encryption
starts at 5429. The launch change recovers 61 clocks on
its own and exposes the decoder's 24-clock improvement.
This opt-in schedule has not had full-corpus KEM or routed
qualification. The 8000-clock Decaps/FO gate remains unmet.

## RM Rank And RS Edge Retiming

`root_grid_peak_rank` finds the two four-lane winners in the
existing winner stage. In the following stage three parallel
magnitude comparisons select the incumbent or one of the half
winners. The select is one-hot; strict comparisons prioritize the
incumbent, lower half, then upper half on a tie. The index and sign
travel with the magnitude. There is no new register stage and both
the 23-clock RM response boundary and 16-clock launch interval hold.
The full-C decoder regression passes 100 vectors in each of the
four existing classes. The RM harness passes 100803 cases, including
four directed ties and 23 reset-abort positions, and a separately
checked burst of 64 ordered frames including idle gaps.

`root_grid_live` changes only recovery operand retention from the
root-grid control. The front end owns both 128-bit banks until the
output handshake. Recovery may read those frozen banks without
capturing them a second time; an assertion checks stability throughout
the entire recovery transaction. The independent recovery harness
keeps its original capture contract (the option defaults off).

`root_grid_rank_full_gf` changes the shared GF product from the peak
rank point. The same reduced bilinear terms are XORed combinationally
and sampled by the existing rising-edge consumers. The anchor matrix
ROM updates at the next rising edge, so each MAC still sees its own
row. Point metadata prefetch follows the accepted symbol pop, including
reinitialization to point zero. Removing only the product registers
without retiming those ROMs failed the first valid fixture. The
coordinated version passes the independent oracle's 65536 field
products, the RM harness, and the 400-frame decoder regression.

| Routed preset, 175 MHz OOC | LUT | FF | BRAM36 eq. | WNS / TNS (ns) | WHS (ns) |
| --- | ---: | ---: | ---: | ---: | ---: |
| Root-grid control | 2996 | 2892 | 1.5 | -1.189 / -69.868 | +0.060 |
| Peak rank | 2989 | 2893 | 1.5 | -1.026 / -52.861 | +0.072 |
| Live recovery inputs | 2999 | 2637 | 1.5 | -1.231 / -67.370 | +0.069 |
| Peak rank + full-cycle GF | 3256 | 2749 | 1.5 | -0.341 / -4.758 | +0.074 |

All four have DSP0 and zero routing errors. Peak rank shifts the
worst path from RM to the recovery-control-to-GF half-cycle path.
Full-cycle GF improves worst setup slack by another 0.685 ns, but
costs 267 LUT relative to peak rank and still has 66 failing setup
endpoints. Its worst path now ends in the root counter at a rising
edge. Keep it as timing evidence, not as the area candidate. None
passes the joint decoder area, timing and cycle gates.

All three screens retain 1266/544 clocks (first/last input to message).
The added testbench probes measure 24 clocks from the last input
word to the final RM-to-RS transfer, 254 from that transfer to the
RS front-end pop, 40 from the pop to basis completion, and 226 for
recovery. These are maxima for the current full-speed input driver.
The significant queue wait makes basis throughput the next latency
target. With the current 722-clock first-to-last boundary, the 1100
first-word limit requires a tail of <=378, not merely <=450.
The two limits must be checked on the same input schedule and point.
Reducing queue capacity alone merely changes the last acceptance
edge and is not a latency improvement. Compare the basis per-step
service calendar and total first-word latency before crediting any
tail reduction.

From the worktree root, run:

```powershell
./project_v1/scripts/run_modelsim_hqc51_decode.ps1 -PeakRank
./project_v1/scripts/run_modelsim_hqc51_decode.ps1 -LiveRecovery
./project_v1/scripts/run_modelsim_hqc51_decode.ps1 -FullCycleGF
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_decoder_recovery_ooc.tcl -tclargs root_grid_peak_rank
```

For the other routes substitute `root_grid_live` or
`root_grid_rank_full_gf`. Reports are retained under
`project_v1/reports/thesis_v51/vivado_decode_ooc_<variant>`.
These are independent complete-decode OOC screens, not whole-KEM
integration or board signoff.

An isolated basis drain-prefetch variant (`-DrainPrefetch`) issues
the leading Horner read on the last writeback cycle. A same-address
nonpivot constant at step zero bypasses the RAM read; a simulation
assertion checks the bypass condition against the actual ports.
The 400-frame C regression passes at 1243/521 first/last clocks,
down 23 each. The optional `root_grid_drain_prefetch` route at
175 MHz OOC uses 3052 LUT, 2882 FF, 1.5 BRAM36 equivalents and DSP0,
with WNS/TNS -1.103/-57.896 ns and WHS +0.033 ns. It has 144
violating setup endpoints, zero hold violations and zero routing
errors. Relative to root grid this gains 23 cycles and 0.086 ns WNS
at the cost of 56 LUT. It is not the joint-gate point.
