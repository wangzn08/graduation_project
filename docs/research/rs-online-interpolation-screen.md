# Online RS interpolation: complete software screen

Date: 2026-11-13. No production RTL, golden C, code parameters or vectors
changed. Two independent online interpolation variants were implemented,
not merely budgeted from an operation count. This is not a new algorithm
claim and neither variant has synthesized area/frequency results.

## Baseline: receive one point, update a two-row module basis

Use the verified GRS view of the frozen systematic RS(46,16): points a_j,
nonzero column weights w_j, and ordinates y_j=received_j/w_j. Maintain
two rows (Q_r,E_r) satisfying Q_r(a_j)=y_j*E_r(a_j) for every point already
received. Start with rows (1,0),(0,1). For the next point (a,y):

    delta_r = Q_r(a) + y*E_r(a).
    pivot = lowest weighted-leading-rank row with nonzero delta.
    other <- other + (delta_other/delta_pivot)*pivot.
    pivot <- (x+a)*pivot.

Rows use weighted degree max(deg Q,deg E+15); E wins equal-degree ties.
The two leading positions are distinct, so weighted ranks have opposite
parity. Updating the pivot increases its rank by two; the other rank
is unchanged. Metadata is independently checked against actual degrees.
After all 46 points, take the lowest-rank row, require E!=0, deg E<=15,
exact division Q/E and degree<16, then evaluate only 16 message positions.
The earlier Gao algebraic acceptance certificate applies unchanged.

Every update uses only the current received byte and prior state. Test
oracles inspect only already received points. Future raw ordinates are
not assumed available for a parallel WB discrepancy table.

This straightforward coefficient-domain baseline is unattractive for
four shared GF units. Four polynomial Horner evaluations and the following
coefficient updates produce a growing service time and arrival backlog.
Simply calling the algorithm "online" does not hide that work.

## Re-encoded candidate: 16 anchors, 30 online constraints

Let the first 16 *received* ordinates define degree<16 interpolation h,
whether or not those ordinates are correct. Let

    A(x)=product_{j=0}^{15}(x+a_j).
    z_j=(received_j/w_j-h(a_j))/A(a_j), j=16,...,45.

Find two-row basis solutions Q'(a_j)=z_j*E(a_j) for the remaining 30
points, using shift -1 rather than +15. The final bounds are deg Q'<15,
deg E<=15. Recover

    f = h + (A*Q')/E,

requiring exact division and degree<16. The numerator A*Q' must actually
be computed and its cost is charged. There is no need to form h*E.

Correctness of the transformation does not assume clean anchors:
at an anchor, E*(f-h)=A*Q'=0, while h equals the received ordinate.
At a non-anchor, the reduced interpolation equation implies
E*(f-received/w)=0. Thus all mismatches must be roots of nonzero E,
and there are at most 15. Conversely, if a codeword is within radius 15,
its true locator makes E*(f-h) vanish at all anchors, so A divides that
polynomial and the reduced numerator has degree<15. This explains why
the transformed constraints preserve the bounded decoding problem.

Anchor processing is implemented as a fixed linear transform: each
of the 16 inputs accumulates 16 h coefficients and 30 future h values.
No future received byte is used. Costs include all 46 products per
anchor, input scaling, reduced ordinate scaling, all basis operations,
numerator reconstruction, exact division and message extraction.

## Verified results

Run: ./project_v1/scripts/run_rs_gao_model.ps1 -Online

Both models pass the existing 4900-input differential corpus: 1700
bounded accepts, 3200 rejects, zero status/successful-message mismatches.
The enclosing test still checks the unmodified C encoder's 128 basis
mappings and successful C decoder messages. The corpus includes every
injected error weight 0..46, arbitrary words and near-alternate codewords.

Every step checks weighted-rank metadata against explicit polynomials.
Determinants and all processed interpolation constraints are checked at
every prefix for the first 32 and every 97th case, and at the final
prefix for all other cases: 8590 prefix checks for the full model and
7278 for the reduced model. The determinant equals the monic product
of processed linear factors; these inspectors do not feed the candidate.
The tests are not a formal all-input RTL equivalence proof.

| Observed corpus maximum | Full online basis | Re-encoded basis |
|---|---:|---:|
| GF products for a single input point | 241 | 178 |
| Joint total products, including recovery | 5487 | 3806 |
| Recovery products | 528 | 783 |
| Coefficients in either Q row | 47 | 31 |
| Coefficients in either E row | 30 | 30 |

The reduced variant cuts measured worst total products 30.6% relative
to the naive online baseline. However, the earlier *corrected* offline
Gao model totals 2116+1984=4100 products, so the improvement against
that baseline is only about 7.2%. Operation accounting differs slightly
in Horner initialization, and GF constant/variable products are not
equal hardware costs. Do not advertise a 30% arithmetic advance over Gao.
The intended latency opportunity is overlapping work with RM arrivals.

For the reduced model, independent phase maxima are 841 evaluation and
2478 coefficient-update products (including 736 anchor-transform products).
Phase maxima need not come from the same input. Four GF units do not
remove the sequential depth of the four Horner chains.

## Calendars: optimistic is not signed-off

Input points arrive 16 clocks apart. Shared arithmetic includes products
by public constants; they are not a free parallel linear-transform array.
The stage-separated optimistic calendars include scalar normalization,
Horner dependency depth, discrepancy/ratio setup, coefficient products
and recovery. They omit bank/read/writeback/routing and degree-scan
overhead, and use actual per-input polynomial lengths. They are not a
globally optimal lower bound (PWB may overlap/reformulate operations),
not constant-time schedules and not measured hardware cycles.

| Model | GF units | Maximum service | Waiting symbols | Post-last-input |
|---|---:|---:|---:|---:|
| Full | 4 | 85 | 18 | 1363 |
| Full | 8 | 67 | 16 | 978 |
| Full | 16 | 58 | 15 | 787 |
| Reduced | 4 | 62 | 10 | 670 |
| Reduced | 8 | 48 | 8 | 436 |
| Reduced | 16 | 41 | 7 | 322 |

Waiting symbols are sampled after each completed point update, capped
by the 46-point frame; they are not a complete FIFO port verification.
Even reduced four-lane processing does not sustain a 16-clock interval
for every point. Earlier slack and a queue absorb part of the work.

A second, public stage-count envelope exposes the optimism:

- Anchor service: 15 clocks each = normalization + ceil(46/4) issues
  + two writeback/drain clocks.
- Before reduced point t (0..29), all four polynomial degrees are <=t,
  from the opposite-parity rank recurrence. Pad evaluation to t+2 and
  update to t+4 clocks, with two input scales, one discrepancy and two
  inverse/ratio clocks: total 2*t+11.
- Padded reconstruction/division/output estimate: 209 clocks. This
  includes 255 reconstruction products, 16 quotient slots and output.

That projection gives 745 clocks before recovery and 954 afterward,
with 13 waiting symbols. It is independent of input values, but is
NOT port-checked and reconstruction hazards/control are still unpriced.
It is not a proven upper bound for an implemented architecture.

The matched fused RTL prefix was 2073-1326=747 clocks. Merely substituting
954 would project 1701 complete clocks, missing the <=1617 target by 84.
Substituting 670 would give 1417 but ignores the fixed-schedule gap above;
do not claim that as a working 38.7% codec improvement.

## Physical state and next gate

Reduced four-row coefficient storage can conservatively allocate 31
bytes per polynomial (124 bytes total), not the smaller observed E
maximum. Anchor state adds 16+30 bytes. Conversion matrices plus inverse
A values use 766 constant bytes, with 17 A coefficients and 46 shared
inverse column weights counted separately. FIFO, metadata and coefficient
read/shift staging are additional. None is a synthesis LUT/BRAM estimate.

Retain the reduced model as the functional oracle, reject the naive
four-lane implementation. Before a large RTL, build a bank-checked fixed
calendar and test whether evaluation/update can share data without
expanding GF count or dynamic selection. Target the additional >=84
clocks plus real interface overhead; do not erase bubbles on paper.
The older four-lane Gao retire/public-window model has a port-checked
867-clock suffix, so the new route must beat that control as well.

Uncorrectable C return bytes remain a separate unresolved contract.
Agreement with bounded Gao rejection is not agreement with all bytes
returned by C on invalid inputs. No KEM integration, FO/security change,
RTL simulation, synthesis or timing signoff is claimed here.

## Prior art and novelty boundary

- Parallel WB, coefficient/evaluation-domain updates and overlapping
  discrepancy/update are established; full paper inspected:
  https://i4ai.org/hanyunghsiang/IT2025.pdf
- Re-encoding and equivalent reduced interpolation are established:
  https://arxiv.org/abs/1005.5734

The code is an independent small-case implementation, not copied RTL.
This screen does not reproduce the complete PWB/FPWB architectures and
must not claim superiority over them. In particular, their discrepancy
arrays may use future ordinates; the RM-arrival constraint needs an
explicit comparison, not an unsupported difference/firstness claim.
Neither the online two-row recurrence nor the re-encoding reduction is
our algorithmic invention. Any future contribution must identify a new
update/storage method and show its benefit against these baselines.

Implementation files: rs_wb_online_screen.h is the full-point oracle;
rs_wb_reencoded_screen.h implements anchor conversion and reduced solve;
check_rs_gao.c supplies the frozen mapping, corpus and C comparisons;
run_rs_gao_model.ps1 -Online builds with -Wall -Wextra -Werror and writes
project_v1/reports/rs_wb_online.txt. Existing experiment modes remain.
