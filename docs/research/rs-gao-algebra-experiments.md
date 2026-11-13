# Gao algebra exploration: certificates, truncation and public windows

## Disposition

Independent software/model work only. No production RTL, C reference,
parameters or vectors changed. Two useful simplifications were found,
but neither is established as a new decoding algorithm. One plausible
truncation proposal was rejected after charging reconstruction cost.

## 1. Exact quotient is already a bounded-distance certificate

Let G(x)=product_j(x+a_j) for the 46 distinct evaluation points. Let
T(a_j)=received_j/weight_j be the existing verified GRS mapping.
The Euclidean recurrence maintains

    R = D*T (mod G).

If D is nonzero with degree <=15, R divides exactly by D, and
f=R/D has degree <16, then at every evaluation point

    D(a_j) * (T(a_j)-f(a_j)) = 0.

Whenever the reconstructed codeword differs from the input, a_j must
be a root of D. A nonzero degree-at-most-15 polynomial has at most
15 distinct roots. Therefore the candidate is within the unique
decoding radius, without evaluating all 46 points to count mismatches.
Repeated roots of D do not invalidate this argument. Division must
be exact; degree checks alone are insufficient. Nonzero GRS weights
are also essential.

Only the 16 systematic output positions now need evaluating. The
model still checks the congruence by an independent full-polynomial
inspector, excluded from candidate cost. Such an inspector is a
debugging oracle, not a proposed hardware datapath. The certificate
does not detect physical faults that break the assumed recurrence.

This is standard Gao reasoning, not a new theorem claimed here.
The earlier local model's full-coordinate check was conservative
redundant work. Compare against this corrected baseline before making
future novelty/performance claims. Gao division-based recovery and
its relationship to Welch-Berlekamp are already described in:

https://arxiv.org/pdf/cs/0501011

The original Gao PDF endpoint timed out during this investigation:
https://www.math.clemson.edu/~sgao/papers/RS.pdf

## 2. Truncate-16 then reconstruct: reject this implementation

Split G=x^16*Gh+Gl and T=x^16*Th+Tl. Apply partial EEA to Gh,Th,
stopping below degree 15 rather than the full-path threshold 31.
Track both cofactors E,D, so that Rh=E*Gh+D*Th. Recover

    R = x^16*Rh + E*Gl + D*Tl.

The congruence above is then available for full exact division and
the same algebraic acceptance certificate. This candidate preserves
the original Gao success status/messages on the tested corpus, but
requires a second cofactor and two reconstruction products. Discarding
Gl,Tl without accounting for these terms is not justified.

Measured maxima of GF multiplication calls on the same 4900 inputs:

| Phase | Old full check | Exact certificate | Truncate + reconstruct |
|---|---:|---:|---:|
| Interpolation | 2116 | 2116 | 2116 |
| Partial EEA | 1440 | 1440 | 1170 |
| Reconstruction + exact division | 272 | 272 | 768 |
| Output evaluation / full check | 782 | 272 | 272 |
| Joint post-interpolation maximum | 2494 | 1984 | 2210 |

Joint maxima are measured per input, not sums of independent phase
maxima. Counts include calls with zero operands and do not imply equal
hardware costs for fixed vs variable GF multipliers. They are not
constant-time cycle counts. Truncation saves 18.75% in EEA but costs
11.39% more post-interpolation work than the corrected certificate
baseline. Reject this concrete variant; do not generalize the result
to all truncated/half-GCD algorithms.

## 3. Public source-degree envelope

For the monomial-cancellation schedule, sort the remainder degrees
a>=b before each active slot. Initially their sum is at most 46+45=91.
Every active cancellation strictly decreases one degree; swaps preserve
the sum. After s active slots:

    a+b <= 91-s,
    b <= floor((91-s)/2) = 45-floor(s/2).

Only the smaller remainder is multiplied as the source. Thus at public
slot s its source sweep needs at most 46-floor(s/2) coefficients,
instead of a fixed 47. This bound is independent of received data.
The shift, unchanged low prefix and writeback degree witness are still
handled by the existing port model. This is NOT arbitrary low-part
truncation: all live coefficients are preserved, only provable high
zeros are omitted.

Once the smaller degree is <31, slots become identity updates and
remain inactive. Cached degrees are retained; the active bound is
not incorrectly applied to the unused frozen large remainder. All
30 slots still execute their public calendar, including inactive ones.
No secret-dependent completion reduction is claimed. Data/address/power
side channels are not analyzed by a fixed-cycle model.

An exhaustive integer-degree transition checker covers every active
degree trajectory under strict leading cancellation (9640 transitions),
and confirms no active pair remains after 30 slots. A per-slot assertion
checks the actual source degree, in addition to the existing full-memory
degree-witness inspector. Neither the sum inequality nor degree-aware
loop bounds are claimed first or novel.

## 4. Fixed bank/port scheduling results

Same SDP bank assumptions as rs-gao-port-schedule.md: one read/one write
per bank, synchronous read, RMW write at +2; scalar setup, bank conflicts,
pipeline draining and output evaluation charged. Retire-degree mode:

| Calendar | 4 GF lanes | 8 GF lanes |
|---|---:|---:|
| Original full-coordinate check | 1071 | 585 |
| Exact certificate, output points only | 923 | 511 |
| Certificate + public source window | 867 | 491 |

These are clocks FROM LAST SYMBOL ARRIVAL, not a full codec measurement.
Arrival gaps 13,16,18,19,20 have no interpolation backlog. Gap 8 queues
18 symbols for four lanes and yields 1092 post-last clocks in the new
calendar; eight lanes remain queue-free. No clock-frequency claim.

The new four-lane breakdown is 29 tail/initial scan, 604 EEA, 6 divisor
copy, 160 quotient, 68 output evaluation =867. GF lane count and bank
count are unchanged from the previous four-lane schedule. A separate
46-byte post-interpolation verification buffer is no longer required
by this candidate, but no synthesized memory/LUT saving is measured.

For orientation only, the last measured fused RTL codec has total 2073
and post-last-RM suffix 1326, leaving 747 clocks outside that suffix.
Substituting the new modeled suffix gives 747+867=1614, compared with
the original matched RTL's 2310. This projects a 30.13% reduction but
has ONLY THREE clocks of margin against the <=1617 target. Interface
alignment or implementation overhead can consume this margin. This
is not a passed performance gate, and LUT<=6480 is entirely untested.

## Verification scope and limits

Both algebra variants: 4900 comparisons against the existing full-check
Gao model, with zero success/status or successful-message discrepancies.
1700 accept and 3200 reject. The existing differential still compares
successful messages with the unmodified HQC C model, includes 1600
injected-weight-<=15 cases, near-alternate-codeword cases, high-weight
and arbitrary inputs, and checks all 128 encoder basis mappings.

Three schedule calendars each replay 4900 inputs across 24 configurations
(scan/retire, 4/8 lanes, six arrival gaps): 117600 comparisons per
calendar. All complete with constant latency within each calendar.
Five negative port-check tests still pass. Repeated corpora are not
independent statistical trials or proof of cryptographic DFR.

Uncorrectable C payload compatibility remains unresolved: the C decoder
returns bytes even when no bounded-distance solution exists. Gao's
invalid status does not reproduce those bytes. Do not replace production
RS or claim all-input C equivalence until this contract is resolved.

## Reproduce

    ./project_v1/scripts/run_rs_gao_model.ps1 -Algebra
    ./project_v1/scripts/run_rs_gao_model.ps1 -Schedule
    ./project_v1/scripts/run_rs_gao_model.ps1 -CertificateSchedule
    ./project_v1/scripts/run_rs_gao_model.ps1 -PublicWindow

All builds use -Wall -Wextra -Werror. Generated reports are respectively
rs_gao_algebra.txt, rs_gao_schedule.txt, rs_gao_certificate_schedule.txt
and rs_gao_public_window.txt under project_v1/reports.

Next: retain the corrected certificate baseline and public-window
schedule for independent four-lane RTL feasibility, while explicitly
auditing prior art. Do not market baseline cleanup as a new algorithm.
The extra-cofactor truncation candidate is not worth implementing as
RTL in its current form.
