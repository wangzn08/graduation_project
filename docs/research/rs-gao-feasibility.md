# Direct-message RS feasibility model

Scope: software model only. No RTL, reference C, encoding constants,
module filelists or golden vectors are changed. No hardware area,
frequency, constant-time execution or KEM-equivalence result is claimed.

## Exact representation

Let a_j=alpha^j for j=0..45 in GF(256) with polynomial 0x11d.
The current C encoder emits coefficient-order words satisfying
sum_j c_j*a_j^s=0 for s=1..30, with message bytes at positions 30..45.

Set G(x)=product_j(x+a_j), Q_j(x)=G(x)/(x+a_j), and
v_j=1/(a_j*Q_j(a_j)). The same code is represented by
c_j=v_j*f(a_j), degree(f)<16. In particular, a Lagrange interpolation
of r_j/v_j simplifies to:

    T(x) = sum_j r_j * a_j * Q_j(x).

The Lagrange denominator cancels the inverse column weight, so no
per-input inverse or separate reweighting multiplier is needed.
Precompute the 46x46 coefficient matrix M[j,k]=a_j*coefficient_k(Q_j).
Recover systematic message bytes by evaluating v_j*f(a_j), j=30..45;
the coefficients of f are NOT the original message bytes.

The checker links the unchanged C encoder and verifies all 128 binary
message basis vectors: interpolated degree <16 and all 46 re-evaluated
symbols equal C. Both maps are linear over GF(2), so this basis check
establishes the representation identity for the entire message space,
not just for random examples.

## Message recovery

Run extended Euclid on G,T, carrying the multiplier D of T. Stop when
the remainder R has degree <31. Require degree(D)<=15, exact division
f=R/D and degree(f)<16. Re-evaluate all 46 weighted coordinates and
require Hamming distance <=15 before declaring success. Keep the
root-free algorithm separate from its eventual hardware scheduling.

This is based on the established Gao algorithm:
https://www.math.clemson.edu/~sgao/papers/RS.pdf
Neither Gao decoding nor this GRS identity is claimed as a new algorithm.

## Differential tests

The checker uses an independent GF implementation and polynomial
arithmetic; encoding and reference message decoding call the existing C.

| Coverage | Cases | Result |
|---|---:|---|
| All binary message basis vectors | 128 | Exact mapping |
| Random messages, injected weights 0..15 | 1600 | Original message = Gao = C |
| Injected weights 16..46, 100 per weight | 3100 | Gao rejects these samples |
| Arbitrary received words | 100 | Gao rejects these samples |
| Within 15 of an alternate codeword, beyond 15 of original | 100 | Gao = C alternate message |

Total received-word cases: 4900. For every accepted Gao candidate,
the message matches C. Every case where the C message re-encodes
within distance 15 is accepted by Gao. The distance check on the
C result is an independent classification, NOT a status returned
by the C API, which has no failure return.

For rejected cases, Gao's message payload is invalid. The program's
raw-message difference counter compares the invalid/placeholder payload
with C's always-returned bytes; it is not evidence of disagreement
between two successful decodes. It does show that this API is not a
byte-for-byte drop-in replacement of the current C internal interface.
No failure-payload contract has been relaxed or reference output changed.

Sample rejection for weight >15 is not a general theorem: some such
words are within 15 of another codeword, as the alternate-word cases
explicitly demonstrate.

## Measured arithmetic work

Counts below are actual calls in this software implementation,
including zero/constant products. They are not RTL cycle counts,
formal worst-case bounds, or necessarily optimized operation counts.

| Phase | Maximum GF products | Maximum inverses |
|---|---:|---:|
| Interpolation | 2116 | 0 |
| Extended Euclid | 1440 | 15 |
| Exact quotient recovery | 272 | 1 |
| Full weighted re-evaluation / distance check | 782 | 0 |

Largest observed joint post-interpolation product count is 2494.
At four one-product-per-cycle GF units, arithmetic alone would
need at least 624 issue cycles for this direct mapping of that case;
at eight units, at least 312. This is not an algorithmic lower bound.
Memory latency, dependency bubbles, inverses, degree bookkeeping and
constant-time padding are additional. The current Horner model also
counts the initial multiply of zero; optimizing that is separate work.
Largest observed EEA round count is 15; combined polynomial-division
step count (EEA plus final quotient) is 46.

The interpolation matrix occupies 2116 bytes. A simple eight-coefficient
fetch layout uses 6 padded 64-bit words per input symbol: 276x64 bits,
which fits the geometry of one RAMB36 in SDP mode. Four GF lanes could
consume two halves per fetch; eight lanes consume a full word. This
is a proposed layout, not a synthesis result. Nominal bit capacity
alone does not justify claiming a RAMB18 implementation.

At four/eight GF lanes, each input requires 12/6 interpolation issue
cycles, respectively, plus pipeline setup/tail. Overlap must be checked
against the actual RM symbol arrival calendar and accumulator RMW
hazards. There is no measured producer-consumer overlap result yet.

## Decision and next gate

Retain this as a research candidate, not a replacement RTL:

- Representation and bounded-distance recovery pass the initial gates.
- Direct restoration could eliminate explicit root/error-value buffers,
  but interpolation, quotient recovery and verification are not free.
- The model is deliberately variable-time. A hardware proposal needs
  a fixed-slot Euclidean schedule and public upper bounds, not
  data-dependent early completion.
- Validate failure semantics before any KEM integration. Matching
  correctable messages does not prove arbitrary-input internal C
  equivalence, final KEM equivalence, or identical decoding-failure rate.
- Build a bank/port-accurate 4/8-lane schedule model, including all
  polynomial buffers and full candidate validation. Compare it with
  the 1371-cycle compact-pair/active-prefix RS baseline. Only then
  decide whether a standalone RTL prototype is justified.

The possible hardware contribution is exploiting the RM arrival
calendar with a short-code interpolation/reconstruction engine.
Its firstness and practical benefit remain unestablished.

## Reproduce

From the research worktree:

    ./project_v1/scripts/run_rs_gao_model.ps1

The runner builds with -Wall -Wextra -Werror, links the existing
reference files, fails on any differential error, and writes the
console summary to project_v1/reports/rs_gao_model.txt.
