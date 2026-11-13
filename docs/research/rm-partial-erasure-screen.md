# Partial RM with certified erasures: initial screen

No RTL, reference C, standard parameters or production filelists are
changed. This is an algorithm research branch, not a drop-in compatible
implementation or a claim of publication-level novelty.

## Certificate

Apply p Stockham passes to the 128 expanded vote counts. There are
G=2^p terminal groups of size S=128/G. Center the first group by
subtracting 192/S. For each group compute U_g=sum(abs(group inputs)).
Each uncomputed terminal coefficient has magnitude at most U_g.

Select the group with largest U_g, resolve it completely, and retain
the best magnitude/sign/global index. Repeat to the fixed budget K.
The top-two selector scans all groups on each step. If the best
resolved coefficient beats every remaining upper bound, it is exactly
the full FHT/ML decision. Equality is accepted only if the candidate's
index is lower than the minimum possible remaining tied index.
Otherwise output an erasure, not a guessed symbol.

Tie ordering is by descending bound and ascending group index.
The global coefficient index within a terminal group is g+k*G.
Certification means agreement with full ML, NOT correctness relative
to the transmitted message. A certified symbol can still be wrong.

## Deterministic observations

For any hypothesized transmitted RM codeword with received bit-error
weight w, every wrong group's upper bound is <=w: its clean contribution
is zero and each flipped bit contributes at most one to that group's
L1 norm. The transmitted coefficient magnitude is abs(192-w).

Therefore, erasure implies U_wrong_max+w>=192. In particular, w<=95
guarantees that budget K=1 selects the correct group and certifies
the transmitted symbol. This preserves the elementary unique-decoding
radius of the duplicated RM code; it does NOT preserve the full ML
success region outside that radius or establish HQC's DFR.

The executable checks both inequalities and the <=95 guarantee.
These are elementary bounds, not claimed as original theorems.

## Samples and oracles

Each case uses fresh deterministic research seed/message/salt bytes.
The unchanged C performs HQC-128 key generation, H/G derivation of theta,
PKE encryption, secret-y generation and the actual v+truncate(u*y)
residual. Thus the main dataset is not synthetic BSC noise.

A control adds independent bit flips to the same clean codeword with
probability equal to that case's observed HQC noise fraction. This
matched-p IID control is a diagnostic, not an interchangeable HQC model.

Every partial certificate is compared with C's full RM output. A
separate software punctured-GRS Gao oracle recovers messages from only
certified symbols and their erasure positions. Erased values are zeroed
before that oracle and never enter interpolation or distance checking.
Its output is compared with the original transmitted message.
It is not the proposed final error/erasure hardware implementation.

Self-tests cover all (e,s) pairs satisfying 2e+s<=30, four samples each:
1024 cases. Certificate tests also cover 32 batches of exact-distance
ties, 32 arbitrary/constant batches and 32 batches with exactly 95
errors per RM word; each batch contains 46 symbols.

## Results: 10000 cases per dataset

HQC residual average noise fraction: 0.339835. Each main row below
contains 460000 RM symbols. All budgets shown resolve one group.

| Prefix passes | Resolved groups | Certified | Erasures | Certified wrong symbols | Max erasures/frame | Software RS recovery |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 1/2 | 64.2352% | 164518 | 0 | 29 | 10000/10000 |
| 2 | 1/4 | 90.7730% | 42444 | 0 | 12 | 10000/10000 |
| 3 | 1/8 | 98.5072% | 6867 | 18 | 5 | 10000/10000 |
| 4 | 1/16 | 99.7309% | 1238 | 80 | 3 | 10000/10000 |
| Full RM | all | 100% | 0 | 213 | 0 | C baseline: 10000/10000 |

Prefix-5 certificates and all power-of-two budgets are also in the CSV.
Prefix-5 partial RS recovery is not run; rs_trials=0 means untested,
not failure. For the four partial rows, every sampled frame meets
2e+s<=30 and the actual software oracle recovers the original message.
No false certificate was observed; the analytical bound explains
certificate validity, whereas samples alone cannot prove it.

Important counterexample: prefix=1, K=1 on the IID control recovers
9999/10000, with one frame containing 34 erasures. Full C decoding
recovers all 10000 IID messages. The partial algorithm is consequently
NOT equivalent to full decoding, even in this sampled input set.
The realistic-noise prefix-1 row passing does not make it a safe choice.

## Computation accounting

Counts describe a single fixed-budget candidate, excluding common
3-copy input expansion, data movement and RS processing. The research
program computes extra groups only to test all budgets and compare
with the full oracle; its CPU runtime is not a candidate cycle count.

| Method | Add/subtract | Absolute value | Key comparisons |
|---|---:|---:|---:|
| Full 7-pass FHT and peak | 897 | 128 | 128 |
| Prefix 2, K=1 | 572 | 160 | 41 |
| Prefix 3, K=1 | 584 | 144 | 33 |
| Prefix 4, K=1 | 656 | 136 | 41 |

Partial add/subtract count includes p*128 prefix operations,
(7-p)*S*K terminal operations, 128-G bound summations, and S
centering operations. Absolute count includes 128 bounds and S*K
terminal magnitudes. Selection is charged 2*G*K comparisons plus
S*K candidate comparisons and one certificate check.
Full-budget rows model bypassing bound/selection logic altogether.

Prefix 3 reduces these add/subtract operations by 34.9%, but needs
12.5% more absolute-value operations. Including the common 256
input-expansion additions reduces the additive saving to 27.1%.
Operation widths differ; do not add these columns and call the result
LUT savings. Sorting, bounds and erasure decoding are not free.
No area, cycles, frequency or net whole-codec benefit is measured.

## Decision and unresolved gates

Retain prefix 3/K=1 as the main research candidate; prefix 2 is a
more aggressive control and prefix 4 a lower-erasure control.
There is evidence of less computation without adding GF units,
but this does not establish a complete low-area/low-latency design.

Before RTL claims:

1. Derive a joint error/erasure tail bound for actual HQC noise.
   Ten thousand successful frames cannot establish a cryptographic DFR.
   Do not substitute the matched-p IID law for the real correlated law.
2. Account for error/erasure RS work and compare complete decoder cost.
3. Establish a fixed-cycle, bank-accurate partial-RM schedule; adaptive
   group choice must not expose variable completion time. Power/address
   side channels are not analyzed in this software screen.
4. Resolve changed failure behavior; preserve current production C/RTL.
5. Compare with existing soft-decision/GMD and compact RS/RM work.
   Partial-transform erasure generation is a research hypothesis, not
   a verified first contribution.

## Reproduce

    ./project_v1/scripts/run_rm_erasure_budget.ps1 -Cases 10000

Outputs are project_v1/reports/rm_erasure/budget_10000.csv,
joint_10000.csv (actual joint e,s counts), and summary_10000.txt.
The runner uses -Werror and checks matrix/histogram accounting.
