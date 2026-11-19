# Encapsulation: 5000-Cycle Campaign

Reference: qualified `l8earlyfact_8ns`, eight index lanes, eight canonical
vector banks, 128-bit words, 125 MHz OOC. Keep the external ports, the C
model and the existing compact default. The acceptance point is at most
5000 encapsulation cycles over ten full normal/reject C cases, at most
30 BRAM36-equivalent tiles, clean internal 8 ns STA, no DSP/latch, and
no stage AT regression against the qualified reference.

## Measured Cycle Ledger

The compact-codec profile now omits unsupported legacy private fields
but counts state-local sponge, sampler and multiplier handshakes. With
the existing `-EarlyGroup -FactoredQuotient` feature set, run the compact
ModelSim driver with `-VendorRam -Profile -Cases 3 -RunTag enc5000ledger`.
All three pass and reproduce the archived case-wise cycles
(keygen 3074/3086/3074, encaps 5353 each, decaps and reject 8214/8226/8214).

| Encapsulation state/region | Cycles | Observation |
| --- | ---: | --- |
| H of public key | 697 | On the critical prefix before G |
| G | 44 | R2 seed derivation |
| Generate public vector h | 694 | Serial with R2 |
| R2 sample + index copy | 541 | 521 sampler + 20 copy |
| E and R1 materialization | 277 | All 277 cycles already overlap multiply |
| U and V write-back states | 283 | 142 + 141; excludes issue/read |
| Multiplier busy | 3082 | Two independent 1541-cycle products |

Rows overlap and are not additive. SHAKE supplies 38/38/37 raw words
in R2/E/R1. The sampler accepts 38/38/38 words; the extra word is generated
by the existing half-word replay between E and R1. Capture the raw
113-word stream, not its stitched representation.

Keygen at its profiled maximum of 3086 needs 586 fewer cycles to reach
2500. Case 00 alone spends 786/754 cycles in Y/X sampling and 142 in the
separate public-key write-back; the rejection sampler, unlike Encaps CWW,
does not have a fixed prefill length. Analyze its variable consumption and
measurement boundary separately; do not apply the fixed 113-word adapter
to keygen. Its write-back can be evaluated independently once the Encaps
retirement consumer is verified.

## Candidate Schedule And Bound

1. After G, squeeze the complete raw CWW stream into 57 rows in an existing
   vector slot. SLOT5 is a candidate only in the folded-error configuration;
   inspect all port ownership and address lifetimes before using it. No new
   memory bank or context copy. Preserve the existing half-word stitching.
2. Start h and R2 together. While h writes on scalar A, read entropy on
   aux B. After the multiplier claims B, serve E/R1 entropy on scalar A
   only in sampling states, never during vector materialization. Drain
   outstanding reads before changing response ownership. Keep this scoped
   to normal Encaps initially; FO replay already overlaps h in Decaps.
3. Consume U at final-group retirement: schedule R1 reads on scalar A,
   align by word address, XOR with retired product and reuse packed host
   output writes. Validate that the first retirement follows the final
   R1 materialization, otherwise require a safe fallback. Original-u
   FO comparisons are not removed or moved to the normal Encaps path.

A raw prefill costs roughly 113 squeeze cycles, seven 24-cycle
permutations and small control setup. Even ideal overlap only recovers
roughly 230-240 cycles against the measured serial prefix. Closing part
of the U scan (~140 cycles before streaming overhead) leaves little
margin to the 353-cycle target. These are modeling bounds, not measured
candidate cycles. Do not run timing until integrated C regression and
cycle profiling justify it.

## Executable Unit Progress

`hqc_rand_replay128` packs into and replays from caller-owned 128-bit RAM.
It instantiates no array memory. ModelSim
`scripts/run_modelsim_rand_replay128.ps1` verifies eight distinct streams,
113 words and 57 ordered writes/reads per stream, a three-clock response,
backpressure, phase pauses and odd-tail padding. It does not yet prove
the live slot, KEM, area or timing behavior of the integrated candidate.

## Integrated Prototype

Select `-EntropyReplay` on the compact drivers; the default filelist
still uses the original sequencer. The experimental sequencer is kept
in a separate filelist while the original sequencer has local edits.
The multiplier preview port is left unconnected by the default top.
Normal encapsulation uses SLOT5 for the raw SHAKE stream. It reads R1
with a two-cycle preview of final-group retirement, aligns each scalar
return with the registered result, and writes U into packed host RAM.
The test asserts response alignment and all 139 output addresses. The
original U scan remains available when the first preview was missed.

| Build / run tag | Cases | Keygen max | Encaps max | Decaps max |
| --- | ---: | ---: | ---: | ---: |
| Qualified reference | 10 | 3086 | 5353 | 8226 |
| Replay only / `enc5000replay` | 3 | 3086 | 5123 | 8226 |
| Replay + retirement / `enc5000u10` | 10 | 3086 | 4979 | 8226 |

All normal and FO reject cases in each run passed with vendor RAM and
the C vectors. The two incremental savings are 230 and 144 cycles.
This proves the cycle target, not the 125 MHz or three-stage AT target.

| Post-synth instance | Reference LUT | Prototype LUT | Delta |
| --- | ---: | ---: | ---: |
| Total | 26721 | 28747 | +2026 |
| Sparse multiplier | 9300 | 10631 | +1331 |
| Sponge | 4596 | 5472 | +876 |
| Sequencer (exclusive) | 4486 | 3829 | -657 |
| Replay adapter | 0 | 298 | +298 |

The candidate has 15830 FF, 30 BRAM tiles, no DSP or latch, and no
synthesis errors or critical warnings. At the same clock and BRAM
count, the unchanged KeyGen/Decaps cycle counts leave no routed LUT
headroom over 25750. This prototype is not the new default.
The first area experiments should test the two changed boundaries:
the newly live multiplier result bus and the additional finite
squeeze length. A direct output from the resident result stage and
continuous SHAKE with an exact adapter-controlled stop are the
respective controls. The hierarchy deltas alone do not attribute all
of the area to individual RTL edits.

The registered-result prototype routed at 8 ns with 27941 LUT,
15868 FF and 30 tiles. Setup failed (WNS -0.319 ns, TNS -14.897 ns);
hold passed (WHS +0.069 ns). There are no route errors. Even at the
requested period the larger area would regress KeyGen and Decaps AT
by 4.28%. The reported Encaps AT arithmetic is 3.01% lower at that
period, but is not a timing-qualified result. The SHA-bound evidence
is `reports/identities/enc5000u10_8ns`.

The shared consumer-bus version (`enc5000shared10`) removes the extra
registered observer from the live data path. It advances the narrow
address preview by one clock and exposes the existing final RMW stage
on the resident product port. The SHAKE stream now stops through the
existing continuous-mode control. All ten full C cases and ten reject
mutations pass, still at 3086 / 4979 / 8226 maximum cycles. Synthesis:
27823 LUT, 15713 FF, 30 tiles, DSP0. The multiplier is back to 9331 LUT
(+31 versus the reference), with 924 fewer total LUTs than the first
prototype. This is an area recovery, not yet three-stage AT signoff.

`check_enc5000_gate.ps1` checks the frozen SHA manifest and equality of
all 270 C vector files with the reference. It then checks all ten case
logs, 8 ns setup/hold, routing errors and all three AT values using
`max((LUT + 848*tiles)/4, (FF + 548*tiles)/8)`. It rejects the
registered-result prototype for both timing and AT as expected.

The shared consumer version routed at 26940 LUT, 15777 FF and 30 tiles.
It failed setup at -0.590 ns (TNS -129.134 ns), with hold +0.060 ns.
The new worst paths terminate at the packed host output's data-register
reset pins through the last-word mask. KeyGen and Decaps AT projections
at 8 ns are 2.32% over the reference. Its evidence is frozen in
`reports/identities/enc5000shared10_8ns`.

A scalar-only replay control (`enc5000scalar`) uses idle A-port slots
between H writes. It removes aux/scalar response selection and gives
the priority order H write, entropy read, codec write. The adapter
unit passes with issue backpressure; three C cases and three FO rejects
pass at the same cycles. Synthesis screens at 27680 LUT, 15699 FF and
30 tiles, 143 LUT lower than the dual-port replay. No routed claims.

The 8226-cycle Decaps case shows 694 cycles in public-vector generation
before a separate 521-cycle R2 sample. The attempted codec overlap did
not generate H in that case: H_J finishes after the codec. Reusing the
prefill only when H is not yet ready can therefore target about 230
Decaps cycles without touching the FO U/V comparisons. KeyGen has a
separate 144-cycle S scan that can share the retirement consumer.

## Three-Stage Candidate

The `enc5000stages10` candidate uses the existing first-product
retirement consumer for both KeyGen S and normal Encaps U. It selects
the CWW prefill in FO re-encryption only when the public vector H was
not produced by the earlier codec overlap. The ciphertext U/V compare
paths are unchanged. The existing packed-output tail stage holds its
word mask separately from the 128-bit data register to cut the routed
mode/counter-to-reset path without inserting a clock in the data stream.

Vendor ModelSim passes ten complete cases and ten distinct FO rejects.
Maximum cycles are 2941 / 4979 / 7996, down 145 / 374 / 230. At 8 ns
with 30 tiles these cycles allow at most 27222 routed LUT before any
stage's weighted AT exceeds the reference. Decaps sets that ceiling.
KeyGen is still 441 cycles away from the separate 2500-cycle study
target. The public-key scan has been eliminated; the Y/X sampler and
their SHAKE supply dominate the remaining non-overlapped work.

In case 01, Y alone costs 798 cycles and feeds the first multiply.
This sampler currently assembles three bytes serially, performs six
radix-16 modulo steps, then queries and commits the bitmap. X's 754
cycles already overlap multiply, so optimizing X alone would not
remove the remaining 441 cycles. A leaf experiment for Y is a 24-bit
candidate assembler with a two-word reservoir and a split-residue
reducer. Compute
`t = x[14:0] + ((x[19:15]<<15) % N) + ((x[23:20]<<20) % N)`.
The two upper terms use fixed 32- and 16-entry LUT tables (720 bits
combined, no required BRAM). All 16,777,216 inputs were checked against
`x % 17669`: the maximum sum was 64909 and at most three N must be
subtracted. Perform the original range rejection first and issue the
bitmap read from the final reduction stage. Target at most 357 Y
cycles on case 01 and reproduce the exact C byte consumption and
support order before attempting integration. This is a model check,
not a measured KeyGen speedup.

`enc5000stages10` routed at 26478 LUT, 15743 FF, and 30 BRAM tiles.
The three 8 ns AT projections now meet the budget, but setup remains
negative (WNS -0.376 ns, WHS +0.073 ns). The worst routed endpoints
are the scalar vector bridge's data-register reset pins: the tail mask
was still applied to all 123 upper bits before the core data register.

`enc5000packet10` derives the host write address, data and region from
its own producer phase instead of decoding the broad vector-port mux.
Ten C cases and ten rejects pass, with assertions comparing every
written packet to the previous address/data/enable expressions.
Post-synth area increases to 28268 LUT (15704 FF, 30 tiles), and the
synthesis timing report points to the vector bridge's tail mask
instead of the host write-address register. The next isolated retiming
therefore starts from the smaller three-stage candidate.

`enc5000vectail10` keeps the smaller three-stage host mux and enables
`HQC_VECTOR_TAIL_PIPE`. The canonical vector bridge carries a one-bit
tail qualifier beside each scalar write through the existing core
and fast clock registers. It masks only at the BRAM write input.
The SLOT2 original-ciphertext exception is unchanged, including the
noncanonical upper bits tested by FO rejection. Ten valid and ten
reject cases pass without changing any stage cycle count. The default
bridge build still applies the tail mask before the core register.

`enc5000hostrow10` removes base-plus-index adders from the two ports
of packed host result RAM. Each S/U/V result has an aligned 128-word
prefix; its worst-case 11-word tail occupies a separate 16-word
slice in prefix 3. All 417 logical addresses were checked for
collisions (maximum physical address 426). The physical depth is
512, preserving the intended two RAMB36 width split. The host and
internal folded-error reads both use the same map.
Ten C cases and ten FO rejects pass with the same cycle maxima.

`enc5000pages10` uses the same no-adder layout principle for the
canonical vector rows. Seven 16-row pages hold the bulk storage and
rows 112 through 125 hold the two tail rows for each slot. Exhaustive
address enumeration covers 126 unique rows per bank. The scalar,
auxiliary and eight multiplier readers share this mapping, and
simulation asserts that all issued accesses are in range. The bank
ID is unchanged (low three word bits). Ten full KEM cases and ten
FO rejects pass; no cycle changes or extra vector copies.

The three-stage post-route AggressiveExplore pass improves setup from
-0.376 to -0.175 ns at the same 8 ns period (26497 LUT, 15743 FF,
30 tiles). All three AT projections pass; setup does not. The exact
pre/post checkpoints and source are in `enc5000stages10_8ns_post`.
The separated host packet trial also fails setup at -0.562 ns
with 27080 LUT; its archived point is `enc5000packet10_8ns`.
The scalar-tail-only retiming moves the top reported path from
the vector data register reset to the RS coefficient cache, and
routes initially at -0.174 ns setup, +0.075 ns hold with 26602 LUT
and 30 tiles.

The scalar-tail post-optimization point is archived at
`enc5000vectail10_8ns/route_vectail8post` (RTL commit `d881b22`).
It uses 26607 LUT / 15724 FF / 30 tiles, with WNS -0.094 ns,
TNS -1.469 ns and WHS +0.075 ns. At the requested 8 ns the
three AT projections improve by 3.10%, 5.43% and 1.17%, but this
does not qualify as a timing pass. Its Decaps AT breaks even at
8.095 ns, so lowering the clock is not a substitute for closing
the surviving half-cycle paths.

The aligned host-row trial finishes at 27053 LUT, 15775 FF and 30
tiles, with WNS -0.517 ns; it is archived at `enc5000hostrow10_8ns`.
The changed arithmetic mapping does not improve the routed design
on its own. The best scalar-tail route instead identifies remainder
and quotient pending flags driving GF ROM addresses, and
coefficient-cache read registers. A narrow next timing experiment
is to register each lane's GF term-valid at the original request edge
and drive the ROM operand mux directly from that mask; keep the old
operand expression as an assertion at all consume edges. This removes
pending/state qualification from the moving half-cycle path without
inserting a KEM cycle. Treat timing and area as unmeasured until
re-synthesis and routing.

The canonical page route finishes with just two failing setup
endpoints (-0.039 ns WNS, -0.073 ns TNS). AggressiveExplore takes
that exact checkpoint to +0.002 ns WNS, 0 TNS, +0.058 ns WHS
and 0 THS at 8 ns. Resources are 27509 LUT / 15737 FF / 30
tiles. The 125 MHz internal timing gate passes, while Decaps AT
is 0.54% above the reference. This is a timing success, not a
full gate pass; see `enc5000pages10_8ns/route_pages8post`.

`enc5000prime10` starts S_SUPPORT1 radix-16 reduction with the
candidate's 12-bit prefix. That prefix is always below 17669,
so the first three steps would only shift those digits into the
remainder. The other three steps, rejection threshold, duplicate
handling and SHAKE byte consumption are unchanged. An exhaustive
software check covers every 24-bit candidate. All ten complete C
KEM cases and ten FO rejects pass at maxima 2741 / 4979 / 7796
cycles, and the 8 ns / 30-tile AT budget now permits 28573 routed
LUT. Case 01's critical Y phase falls from 798 to 598 cycles.
The separate KeyGen 2500-cycle study remains 241 cycles away;
the byte reservoir, shorter residual reduction and bitmap
request lookahead are the remaining leaf experiments.

The existing fast-sampler regression run with
`-RangePipeline -Bitmap -PrimeResidue` passes 300/300 tests;
the bitmap edge suite with `-DenseSupport -BitmapLookahead
-PrimeResidue` passes all 15 tests. Both logs are included in
the prime-candidate identity. Whole-KEM synthesis is 28672 LUT,
15706 FF, 30 tiles, and DSP0, versus 28654 LUT for the page
control before physical optimization.

## Qualified 125 MHz Point

`enc5000prime10_8ns/route_prime8post` is the joint timing and AT
pass. The first `prime8` route fails setup at -0.085 ns; one
post-route AggressiveExplore pass on that exact checkpoint passes
at +0.006 ns WNS and +0.069 ns WHS, with zero TNS/THS, route
errors, DSP, latches and error/critical DRC. The 8 ns clock and
internal coverage are unchanged. The eight canonical vector banks
still use two RAMB36 each and the sparse multiplier is eight-lane.

| Measure | Qualified reference | Primed candidate | Change |
| --- | ---: | ---: | ---: |
| Routed LUT / FF / tiles | 25750 / 15472 / 30 | 27560 / 15758 / 30 | +1810 LUT |
| KeyGen cycles / us | 3086 / 24.688 | 2741 / 21.928 | AT -8.04% |
| Encaps cycles / us | 5353 / 42.824 | 4979 / 39.832 | AT -3.70% |
| Decaps cycles / us | 8226 / 65.808 | 7796 / 62.368 | AT -1.88% |

The 541 SHA-256 entries include 202 exact RTL sources, the
270 unchanged C vector files, all ten normal/reject simulations,
both sampler checks, synthesis and both routed checkpoints/reports.
This is internal OOC signoff only, with no board I/O timing claim.
The compact default remains unchanged.

To reproduce in a fresh worktree on the same Vivado/ModelSim
versions, use the established compact SDP feature set plus
`-EarlyGroup -FactoredQuotient -EntropyReplay` with the compact
simulation and synthesis scripts. The archived run uses
`-RunTag enc5000prime10`; simulation additionally uses
`-VendorRam -Cases 10 -Profile`. Route the resulting variant with
`route_l8_window.ps1 -PeriodNs 8 -RunTag prime8`. Then set
`HQC_ROUTE_FROM=prime8` for a separate `-RunTag prime8post` route
using the same period and variant. The standalone sampler flags
are listed above. Verify frozen evidence with:

```powershell
& ./project_v1/scripts/check_enc5000_gate.ps1 -Identity enc5000prime10_8ns -RouteTag prime8post
```
