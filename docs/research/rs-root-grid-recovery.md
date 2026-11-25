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

The first hardware screen should cache `H(a)` when the frontend
already produces it, precompute public powers and constants, and
evaluate the root scan with two points across four GF lanes.
With two eight-stage Horner halves per point, the root scan needs
at least 184 slots in that specific paired schedule. The
systematic derivative pass needs another 24 idealized four-lane
slots before read latency, inverse scheduling and weighted
correction. The existing division/recovery tail is 250 measured
clocks; this leaves little overhead for a latency win. The first
question is whether removing numerator, quotient and remainder
storage lowers mapped area. Do not claim a speedup without a
scheduled, routed comparison and v5.1 C/FO regression.
