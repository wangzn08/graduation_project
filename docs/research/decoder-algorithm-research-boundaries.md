# Algorithm-level decoder research: problem definition before architecture

Date: 2026-11-13. Research audit, not a proposed new decoder or implementation.
The goal is to distinguish a new mathematical solution method from tighter
implementation of a known method. No production C/RTL/parameter changes.

## Frozen mathematical problem

The checked-in C encoder is systematic RS(46,16), with 30 parity bytes,
15-symbol unique-correction radius and GF(256) modulus 0x11d. Each byte
is encoded by RM(1,7) and repeated three times. The resulting binary
concatenated code has length 17664 and dimension 128. Its minimum distance
is at least 31*(3*64)=5952, from the component distance product bound.
This is a bound on the code, not a claim that the existing decoder attains
the full binary-code unique-decoding radius.

The C inner decoder forms 128 integer counts in {0,1,2,3}, applies seven
Hadamard passes, subtracts 192 from the DC coordinate, and selects the
largest magnitude, with the checked-in smallest-index/sign convention.
The outer decoder computes 30 syndromes, runs Berlekamp's recurrence,
finds roots, evaluates errors, corrects the word and returns the high
16 bytes. It also returns bytes on uncorrectable inputs: its total input
function is not identical to a mathematical decoder that merely says FAIL.

Existing Gao feasibility maps this code to GRS evaluation coordinates:

    G(x) = product_{j=0}^{45} (x+a_j), a_j=alpha^j.
    T(a_j) = received_j / weight_j.
    D*T = R (mod G), deg D<=15, deg R<31.
    R=D*f exactly, deg f<16.

These are different representations of the existing algebraic problem,
not evidence of a new problem or a new decoding algorithm.

## Three constraints that rule out tempting shortcuts

### RM does not restrict the set of possible hard RS input words

For any y in GF(256)^46, take each RM block to be the clean repeated
encoding of y_j. Inner decoding returns y_j. Thus the map from all binary
received blocks to the hard RS word is surjective. This is a direct
consequence of the component encoder/decoder identity, not a new theorem.

Consequently, an all-input equivalent RS replacement cannot assume that
only a restricted subset of 46-byte words is reachable. Typical low error
counts can motivate average-case work reduction, not a smaller worst-case
problem. This does not prove a lower bound against all faster algorithms.

### Binary input bits do not imply binary RS symbol error values

Write S_j=sum_i e_i*X_i^j in GF(256). Then

    S_j^2 = sum_i e_i^2*X_i^(2*j),
    S_(2*j) = sum_i e_i*X_i^(2*j).

They need not coincide because e_i is an arbitrary GF(256) symbol. The
binary-error shortcut from BCH cannot simply halve these RS syndromes.
Any such proposed reduction must retain the missing error-value information.

### Partial decisions and exact functional equivalence differ

Let y_j be the reference inner argmax decisions. A different joint rule
can select a different message from the same received bits, even if it
corrects more transmitted messages on average. Using RM candidate lists,
erasures or secret-key noise correlations is a new decoding-decision
contract, not automatically an equivalent implementation.

An exact lazy evaluation method could in principle certify that every
completion of unresolved inner decisions produces the same outer result.
But that needs a sound certificate and a charged completion path when the
certificate fails. No worst-case improvement follows from easy-frame
certification alone. The previous partial-RM erasure experiment is not
silently reclassified as an exact decoder.

## Prior-art audit: concepts already occupied

1. Fedorenko, 2005, "A simple algorithm for decoding Reed-Solomon codes
   and its relation to the Welch-Berlekamp algorithm": relates Gao,
   Euclidean and Welch-Berlekamp methods. Section IV already introduces
   a message-part error locator and message-part error correction.
   "Only recover the message" is not a new contribution on its own.
   https://arxiv.org/pdf/cs/0501011
2. Yu and Loeliger, "Partial Inverses mod m(x) and Reverse
   Berlekamp-Massey Decoding": the partial-inverse problem unifies
   several key-equation forms and provides BM/Euclidean-related solvers,
   including shortened RS. Changing key-equation representation alone
   must be checked against this framework.
   https://www.isiweb.ee.ethz.ch/papers/docu/jiyu-aloe-IT-2016.pdf
3. Liu et al., "Reformulated Partial-Inverse Algorithms for Time-Domain
   Reed-Solomon Codes With Hardware Considerations", IEEE SPS September
   2026 summary: rPI/RPI/ERPI hardware reformulations and early stopping
   are existing work. The reported high-rate RS(255,239) results do not
   establish gains for low-rate RS(46,16). Full implementation details
   were not reviewed here; the publisher summary alone rules out a broad
   novelty claim for "hardware-friendly PI".
   https://signalprocessingsociety.org/index.php/publications-resources/ieee-transactions-signal-processing/2026/09/reformulated-partial-inverse-algorithms-time-domain-reed-solomon-codes-hardware-considerations
4. Cai and Zhang, 2026, GMD RS decoding for HQC: using inner reliability
   with outer error/erasure trials is existing work. Its shorter RS code
   changes parameters. Do not import that gain into the frozen setup.
   https://arxiv.org/html/2603.20156v1
5. Baldi et al., 2025, "HQC Beyond the BSC": secret-key-dependent noise
   structure and LDPC/MDPC-assisted decoding are already investigated.
   The authors explicitly leave reliable DFR modelling unresolved.
   Merely proposing structure-aware HQC decoding is not firstness.
   https://eprint.iacr.org/2025/648

The publisher abstract/full-text distinction matters. None of these reads
establishes that every possible refinement is known, or that a hypothetical
new method is impossible. They do rule out claiming broad ideas as ours.

## Research branches, not preselected solutions

Branch A: exact equivalent algebraic recovery. A substantive contribution
would be a new recurrence, elimination or representation with a proof of
equivalence and a lower complete cost. Compare with BM, Gao, PI and direct
message-locator formulations, counting representation conversion,
interpolation, recovery and fixed-deadline work. Our existing degree window
and redundant-check removal do not meet this novelty threshold themselves.

Branch B: a different concatenated-code decoding rule. Formulate the inner
symbol metrics and outer constraints as one mathematical problem; compare
against GMD, list/soft algebraic decoding and noise-structure work. Preserve
encoded formats unless explicitly changing parameters. Any altered decision
rule needs its own failure analysis and KEM security/compatibility audit.
Do not claim C bit-exactness, use FO as an unexplained safety argument, or
substitute 10000 successful samples for a cryptographic failure bound.

No branch is selected as a claimed new algorithm in this audit. In particular,
there is no justified promise of a Gao-scale discovery or top-tier publication.
The next mathematical deliverable must contain an explicit problem, a proposed
identity/recurrence, an equivalence or correctness argument, a counterexample
search and a complete cost comparison. Another architecture name or a few
percent model improvement does not satisfy that deliverable.
