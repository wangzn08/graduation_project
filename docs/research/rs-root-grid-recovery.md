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

Next compare one-hot / local row selection on the GF operand
path before adding the live front end. Then feed the existing
winner coefficient port and capture H plus received systematic
bytes at the basis-consumption boundary. Keep the direct
recovery build as a matched control; verify the decoder and
FO rejection with official v5.1 KEM fixtures before promoting
the candidate.
