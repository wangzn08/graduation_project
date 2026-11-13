# Partial RM: exact BSC bound screen

## Scope and outcome

Research only. Production C, RTL, parameters and vectors are unchanged.
Assume independent Bernoulli(q) flips on all 384 bits per repeated RM
word, and independent words across RS(46,16). These are NOT established
properties of actual HQC noise. The measured average 0.339835 from the
previous experiment is only a sensitivity point, not a noise-law proof.

The current sufficient bounds do not establish a 2^-128 failure rate at
that sensitivity point. This is an inconclusive bound, not a measured
failure rate and not proof that the candidate is insecure.

## Derivation for K=1

Let G=2^p and S=128/G for p prefix passes. Demodulate by the transmitted
RM word. Its clean signal lies in one terminal group. For any wrong
group g, the L1 bound U_g is at most the bit-error weight W. The true
frequency magnitude is |192-W|. If the largest-bound group does not
certify, some wrong group must satisfy U_g >= |192-W|, hence U_g+W>=192.
If the true group was selected, the remaining competitor prevents the
certificate; if a wrong group was selected, its bound dominates the
true group's bound. Both cases give this necessary condition. Tie
handling can only shrink the erasure event relative to this bound.

For a fixed wrong group, each of its S disjoint cells is a balanced
signed sum of errors. Let A,B be independent Binomial(3G/2,q).
The cell contributes |A-B| to U_g and A+B to W. Therefore

    U_g + W = 2 * sum_{i=1}^S max(A_i,B_i).

With b_k=Pr(A=k), F(k)=Pr(A<=k), the maximum has mass

    Pr(max(A,B)=k) = b_k * (2*F(k-1) + b_k).

Convolve S copies of this nonnegative mass function and apply a union
bound across G-1 wrong groups:

    ps <= min(1, (G-1)*Pr(sum max(A_i,B_i)>=96)).

Every certified symbol equals the complete RM decision. A union bound
over the 254 distance-192 alternatives and one distance-384 complement
therefore bounds certified wrong symbols by

    pe <= min(1, 254*Pr(Binomial(192,q)>=96)
                 + Pr(Binomial(384,q)>=192)).

Ties are conservatively counted as errors. Correct certification does
not mean correct transmission outside the unique-decoding radius.

For error indicator E and erasure indicator T, these events are
mutually exclusive. For any z>1 their moment is bounded by

    M(z) <= 1 + (z-1)*ps + (z*z-1)*pe.
    Pr(2*errors+erasures>=31) <= min(1, M(z)^46 / z^31).

This bounds the uncorrectable-radius event for a bounded-distance
error/erasure decoder; it is not an implementation correctness proof.
Independence is essential for raising the per-word moment to power 46.

## Reproducible numerical results

`tools/analyze_rm_erasure_bsc.py` evaluates tails and convolutions with
integer weights, and the final bound with rational arithmetic. Decimal
only chooses a finite rational z and formats logarithms. Thus rounded
optimization does not invalidate the bound at the selected z. The
2^-128 comparison uses exact integers, not rounded log values.

At q=0.339835:

| Prefix / K | log2 erasure bound | log2 outer bound |
|---|---:|---:|
| 1 / 1 | -1.479 | -13.191 |
| 2 / 1 | -2.867 | -47.071 |
| 3 / 1 | -5.388 | -94.601 |
| 4 / 1 | -7.765 | -110.163 |
| 5 / 1 | -9.403 | -113.140 |
| Complete RM, same error bound | no erasures | -114.607 |

The common error bound has log2(pe)=-10.127. At q=0.32, prefix 3
gives -172.065; this favorable BSC point is not an HQC security claim.
The full-RM control demonstrates that current looseness is not solely
caused by partial computation. Neither a failed upper-bound threshold
nor 10000 successful experimental frames settles cryptographic DFR.

Run from the research worktree:

    python tools/analyze_rm_erasure_bsc.py --output project_v1/reports/rm_erasure/bsc_bound.csv

The script runs normalization, convolution, small-distribution and
endpoint checks, then evaluates 40 (q,p) points. Reports are generated
and ignored; this document preserves the conclusions.

## Novelty boundary and primary sources

- Cai and Zhang, 2026: full-FHT peak reliability, erasure-only decoding
  and GMD error/erasure trials already exist. Their proposed RS(36,16)
  changes parameters; it is not a drop-in golden implementation.
  https://arxiv.org/html/2603.20156v1
- Tu, Bao and Xie, CEDAR, ISCAS 2026: the abstract explicitly covers
  optimized RM, low-complexity RS and a complete decoder. Full PDF
  access returned HTTP 403 in this investigation. Detailed overlap
  remains unresolved; absence of accessible detail is not novelty.
  https://eprint.iacr.org/2026/764
- Official resources checked 2026-11-13 link to specifications v5.1,
  dated 2026-11-09. Section 6.1 distinguishes independent Model 1
  from correlated-hypergeometric Model 2. Do not automatically apply
  the current screen to revised parameters or replace the project's
  frozen C model. The official noise analysis motivates a separate
  correlation-aware treatment, not an independence claim.
  https://pqc-hqc.org/resources.html
  https://pqc-hqc.org/doc/hqc_specifications_v5.1.pdf

The candidate contribution remains partial-transform certificates
co-designed with a fixed compute budget and outer-code correction.
Neither this elementary union bound nor using erasures is claimed new.
No priority/firstness or publishability conclusion is established.

## Next gate

Keep K=1/p=3 as an experimental candidate, not production replacement.
First derive a tighter joint certified-error/erasure law, conditioned
on word weight and transform structure. Integrate it with a validated
correlated HQC noise model, including cross-word dependence and the
project's frozen parameters. Compare against complete RM under the
same model. If that cannot establish the required failure behavior,
retain complete RM or investigate a fixed-budget completion fallback;
do not justify the change with empirical success alone. A fallback
must have its entire worst-case work and storage charged, and may
eliminate the claimed latency benefit.
