# Task-DAG implementation campaign

## Acceptance Target

Whole accelerator, HQC-128, unchanged C oracle and top-level interface:

- Post-route LUT <= 28,000; DSP = 0; BRAM <= 57 tiles.
- Maximum of 100 paired seeds: keygen <= 4,000 cycles, encaps <= 7,000,
  decaps and malformed-ciphertext decaps <= 11,500.
- 100 MHz OOC setup/hold pass, zero total negative setup/hold slack.
- All complete C output comparisons and FO rejection tests pass.
- OOC results exclude board I/O constraints and input/output transfer latency.

This is a campaign target, not a claim that the current implementation meets it.

## Frozen Reference

Commit `5c4df5a`, fast compact datapath, window/range/FO/shared-funnel/
RS-const/vector-pipeline/bitmap enabled, BRAM accumulator disabled:

- Routed LUT 33,884; FF 15,929; BRAM 43 tiles; DSP 0.
- Maximum cycles: 4,401 / 7,835 / 13,887 / 13,887.
- Reports: `project_v1/reports/l8_window/kem_window_range_fo_shared_rsconst_vector_bitmap_compact_rf_fast`.

## Milestones

1. Start `H*r2` while sampling and expanding E/R1. A services independent
   scalar clear/scatter; B services multiplier reads of immutable H. Retain the
   existing product RAM until the vector consumer is ready.
2. Expand H before Y in keygen, preserving the Y-then-X random stream exactly.
   Run `H*Y` concurrently with X sampling and expansion.
3. Decouple decapsulation hash scheduling from the main compute FSM. Schedule
   HH/HJ against multiplication and decoding using explicit port arbitration.
4. Fuse intermediate vector operations only where memory bandwidth and consumer
   backpressure are explicitly supported. Do not wire burst producer outputs
   directly to a slower codec without storage or a ready protocol.
5. Rebalance local arithmetic area after the global critical path is measured.

Each milestone needs independent C regression, source hashes, synthesis, and
physical evaluation before promotion. A faster simulation is not an area result.

## E1: Encapsulation First-Multiply Overlap

Implementation adds `OWN_SEQ_MUL`, using the existing eighth owner code. This
is a permission combination, not a new memory port. Sequencer accesses are
restricted to slots other than the active multiplier operand; auxiliary B-port
reads and operand preparation are forbidden. Both live and pending scalar
writes are checked by assertions.

The first multiply is issued once at E clear, after R2 has been copied into its
existing index store. Its completion is latched independently of the main FSM.
The R1 scatter completion joins with the saved product, without reissuing it.
The second multiply continues through the original issue path.

100-seed C/FO regression passed. Paired savings are exactly 1,626 cycles for
encaps, decaps, and FO rejection; keygen is unchanged. Maximum cycles are
4,401 / 6,209 / 12,261 / 12,261. The multiplier/codec busy work and transfer
counts are identical to the reference for every seed.

Post-synth LUT is 34,771 (reference 35,416); FF 15,928; 41 RAMB36 + 4 RAMB18;
DSP/latch zero. Post-route LUT is 33,301, FF 15,916, with the same 43 BRAM
tiles. 100 MHz OOC WNS +0.205 ns, WHS +0.079 ns, TNS/THS zero. No new vector copy,
funnel, or polynomial-wide combinational selector is introduced.

The memory test now exercises all eight B-port banks concurrently with A-port
read-first updates of a distinct slot, checks response latency/valids and written
data, and passes both behavioral and actual Vivado XPM simulation:

```powershell
./project_v1/scripts/run_modelsim_kem_mem128.ps1
./project_v1/scripts/run_modelsim_kem_mem128.ps1 -VendorRam
```

Machine-readable stage gate: `task-dag-e1-gate.json`. E1 is physically accepted;
the campaign target remains unmet. RTL checkpoint: `4872750`.

## E2: Keygen Dependency Reordering

The independent seed_ek XOF runs before the seed_dk XOF. The latter still emits
Y followed by X without interruption or random-stream reassignment. Once Y is
copied, the multiplier reads H concurrently with X sampling, clear, and scatter.
Completion is latched until the X vector is ready. No H/Y storage is duplicated.

Full 100-case C/FO regression passed: maximum keygen 3,232 cycles; other modes
unchanged from E1. Paired keygen savings are 1,160 to 1,172 cycles.
Post-synth LUT 35,509, FF 15,935, 43 BRAM tiles. This is a speed experiment, not
an area reduction claim; the area campaign remains outstanding. Post-route LUT
34,039, FF 15,939, WNS +0.205 ns, WHS +0.074 ns, TNS/THS zero at 100 MHz OOC.
Compared with E1, the routed netlist costs 738 additional LUT. This tradeoff is
retained as a performance checkpoint, not an area acceptance result.

## E3: HJ/Codec Overlap

During initial decapsulation decoding:

| Port | Client | Slot | Operation |
| --- | --- | --- | --- |
| A | HJ stream prefetch | Original U / original V | Read only |
| B | Decoder input prefetch | Decoded-input codeword | Read only |

The multiplier has already completed before this interval. HJ does not depend
on the decoded message. The existing two-entry hash FIFO and decoder input
register remain the only buffering between RAM and each consumer. Hash and codec
need independent completion flags, and G can start only after both complete.
HJ completion must not discard an outstanding codec read. Ciphertext boundary
packing and malformed unused U bits must remain byte-exact for FO rejection.

Implemented with a separate effective hash state and completion flag. The main
FSM remains in codec feed while the sponge consumes HJ; decoder reads switch to
the existing auxiliary B port. The old optional HJ/multiply experiment retains
its original scheduling when explicitly enabled.

100-case C/FO regression passed: maximum cycles 3,232 / 6,209 / 10,764 / 10,764.
Exactly 138 decoder reads move from A to B for each decapsulation; total vector
reads, message/random beats, multiplier work and codec busy work are unchanged.
Simulation source hashes are now recorded and checked against synthesis hashes.
Post-synth LUT 35,117, FF 15,944, 43 BRAM tiles, DSP/latch zero. Post-route LUT
33,652, FF 15,930; WNS +0.271 ns, WHS +0.072 ns, TNS/THS zero at 100 MHz OOC.
All 100 C/FO cases also pass actual Vivado XPM RAM simulation, with every
profile counter identical to behavioral simulation. E3 is a validated performance
baseline, still above the campaign area target.

## E4: Bounded Retirement Window

Reduce the partial-sum window from 32 to 16 words per bank and retire at age 16
instead of 20. The late-contribution and live-word overwrite assertions remain
enabled. A 1,020-case directed/random multiplier regression, checked by official
C gf2x, passed; observed maximum phase offset is 15 and maximum live occupancy
is 12 slots per bank. These observations supplement, not replace, the assertions.

100-case C/FO regression passed: maximum cycles 3,196 / 6,169 / 10,688 / 10,688.
Relative to E3, multiplier busy work falls exactly 36 / 80 / 116 / 116 cycles,
matching four cycles saved per nine/ten support groups. Core savings are
36 / 40 / 76 / 76 because the first re-encryption multiply is already hidden.
All data-transfer counts and codec work are unchanged.

Post-synth LUT 32,858, FF 15,823, 43 BRAM tiles, DSP/latch zero. LUTRAM remains
2,152 at this stage despite the smaller logical depth; do not claim a 50 percent
physical LUTRAM reduction. The observed whole-design saving is 2,259 logic LUT,
including mapping changes outside the window. Post-route LUT 31,710, FF 15,809;
WNS +0.593 ns, WHS +0.057 ns, zero TNS/THS at 100 MHz OOC. Routed LUTRAM is
1,466, higher than E3's 1,200 because of packing differences, despite the lower
total LUT. E4 is physically accepted, but remains 3,710 LUT above the target.

## E5: RS Lifetime Overlay Experiment

Overlay encoder parity / initial syndromes / verification syndromes, and overlay
BM shifted polynomial / Chien powers / Z. Reuse reduction products as denominator
factors, remove the duplicate rotated beta register, advance Chien powers in the
existing reduction phase, and overwrite numerators with final magnitudes only
after each numerator is consumed.

Initial experiment also reused the corrected-codeword registers for output
packing and rotation. Both RS configurations and codec pass 200-case tests;
100-case whole KEM/FO regression preserves every cycle and transfer count.
However, synth LUT rises from 32,858 to 32,998 while FF falls to 14,407.
This is a failed LUT acceptance, not a successful area iteration.

Refinement E5r2 removes those extra output writes and instead exposes bounded,
read-only 128-bit output views of the existing arrays. Commutative GF products
are oriented to share phase-array and root-array input selections. Independent
constant-network RS testing and 100-case C/FO regression pass. Synth LUT 32,869
is still above E4's 32,858, despite lower FF. Both RS implementations have been
removed from the active RTL; no failed storage overlay remains on the datapath.
Initial E5 post-route also fails area acceptance: 31,905 LUT versus E4's 31,710;
100 MHz timing passes only with WNS +0.053 ns. Reports preserve the source hashes
of the measured experiments even though those sources are no longer active.

An optional BRAM-accumulator configuration is also being measured against the
absolute campaign cycle and 57-tile limits. It is a separate configuration, not
evidence of a same-cycle or same-BRAM improvement.

## E6: Fused Keccak Mapping and Capacity-Lane Specialization

The original theta value `a ^ d` fans out to three chi expressions. A chi output
is nevertheless a function of only six signals: three original state bits and
three column-delta bits. Instantiate one LUT6 with truth table
`6666966996696666` per chi bit, implementing `(a0^d0) ^ (~(a1^d1) & (a2^d2))`.
Rho/pi remain fixed wires; iota remains the existing round-constant XOR.
The generic round remains available as the reference parameter setting.

The sponge clears all lanes together in its existing clear state and returns
after one cycle rather than 25. Only lanes 0..16 can absorb message/padding;
capacity lanes 17..24 have no absorb feedback/data selector.

Actual Xilinx LUT6 model equivalence passes 2,640 round comparisons covering
all 24 constants, zero/all-one/single-bit states and 100 random states. All 64
truth-table rows pass independently. Sponge 200-case FIPS-mode and continuous
stop regression passes in both generic and actual LUT6 configurations.
Vendor-primitive whole KEM C100 passes, with maxima 3,124 / 6,073 / 10,568 /
10,568. The cycle savings over E4 are exactly 72 / 96 / 120 / 120. All transfer
counts, multiplier work and codec work are unchanged.

Post-synth LUT 32,162, FF 15,799, 43 BRAM tiles. The Sponge hierarchy reports
5,304 LUT, versus E4's 6,305, but name inventory shows top-level control/data
selectors moved into rebuilt hierarchy. This is not exclusive cone attribution;
the reliable current result is the 696-LUT whole-design synth saving. Routing
completed with 30,984 LUT, 15,785 FF, 43 BRAM tiles, DSP zero. WNS +0.415 ns,
WHS +0.073 ns, TNS/THS zero at 100 MHz OOC. The 28,000 routed-LUT campaign goal
remains unmet. E6 is the accepted source baseline (`2fa989a`).

## E7: Rejected Token Data/Validity Separation

An experiment removed invalid-cycle data gating and split the wide token carry
out of the resettable metadata. Multiplier C1020, three alternate configurations,
and whole KEM C100 passed, with all cycles unchanged. However, synth LUT rose to
34,143 versus E6's 32,162. The modified multiplier has been restored to E6; this
experiment is not part of the active design. Physical reporting is for audit only.

## E8: Public-Key Hash / Initial Decapsulation Multiply

Default decapsulation now samples Y first, then starts `received_U*Y` on RAM B
while hashing the immutable public key through A. The complete digest is ready
before HJ is launched alongside decoding. Completion/ownership are joined before
forming the decoder input. No additional sponge context or vector copy is added.
The old optional hash/multiply trial retains its original path when enabled.

C100 passes with maximum 3,124 / 6,073 / 9,815 / 9,815 cycles. Decapsulation
savings are exactly 753 cycles, with transfers and multiplier/codec work unchanged.
The legacy optional overlap configuration also passes three-seed regression.
Synth LUT rises to 33,207, FF 15,828, BRAM 43 tiles, DSP/latch zero. This is a
performance checkpoint, not an area acceptance. Post-route LUT 32,151, FF 15,814,
WNS +0.212 ns, WHS +0.082 ns, zero TNS/THS at 100 MHz OOC. The extra
time margin is reserved for the following folded RS datapath.

## E9: Two-Lane Folded RS

Use two general GF(256) multipliers instead of fifteen. Eight vector arithmetic
states process descending coefficient groups, preserving old-value dependencies
in BM's simultaneous polynomial update. There are 208 such state visits per
decode; eight groups add exactly `208 * 7 = 1,456` cycles. Encoding and the
30 fixed-coefficient syndrome/encoder maps retain their current behavior.
Expected whole decapsulation maximum is 9,815 + 1,456 = 11,271, below the original
11,500-cycle campaign limit. Values and all error checks remain C-derived.

Implemented. Both constant/variable network RS tests pass 200 cases. The same
parameterized RTL with 15 lanes retains the original 577 cycles, while two lanes
take 2,033. Codec 200 cases pass, with maximum decode 3,102 cycles.
Actual LUT6/XPM whole-KEM C100 passes: 3,124 / 6,073 / 11,271 / 11,271 cycles.
All transfer counts and multiplier work are unchanged, codec work increases by
exactly 1,456 cycles per decapsulation. Synth LUT 32,538, FF 15,829, 43 BRAM
tiles, DSP/latch zero; RS hierarchy 4,748 LUT. Post-route LUT 31,380, FF 15,815;
WNS +0.211 ns, WHS +0.061 ns, zero TNS/THS at 100 MHz OOC. E9 meets functional,
cycle and timing gates but still exceeds the 28,000-LUT campaign target.

## E10 Coefficient-Collocated RS Workspace (Design)

The remaining RS coefficient arrays are small individually but collectively
expensive register files. Prototype two simple-dual-port BRAM banks, indexed by
the low coefficient bit. Each row is 128 bits, with byte fields SIG, XSIG, Z,
ROOT, BETA, NUM, DEN, FACTOR, MAG and POS. Logical coefficients 0..14 correspond
to locator coefficients 1..15; SIG0 and XSIG0 are separate constants. A reads one
row per bank each cycle; B commits older results with byte write enables. No RAM
array reset or read-port replication is allowed. Clear rows through B at start.

Two pipelined GF multipliers process descending coefficient pairs. BM retains
the current pair until the next lower pair arrives, so its predecessor-dependent
XSIG updates use old values. Other vector phases read both operands from the
same coefficient row. BM/Z dot products accumulate into a scalar rather than
keeping fifteen product registers. Retain the small syndrome-history shift
register to avoid an extra RAM read port.

Chien search will maintain scaled terms `SIG_i * alpha^(-i*position)` using
constant linear maps and an XOR reduction. This is algebraically identical for
all locator polynomials, including uncorrectable words, and avoids variable GF
multiplication at every Chien position. Root metadata is written to workspace
bytes. The denominator product will broadcast one beta at a time and skip its
matching root index; dummy roots retain zero beta. This preserves the exact
product over found roots even when the locator fails to split.

Keep streaming encoder, syndrome formation/check and external codec interfaces.
Test the prototype independently against all existing C codec cases before
integration. Area/cycle/resource targets remain the original campaign limits.

Prototype implemented and passes all 200 RS C cases in both behavioral and
actual XPM RAM simulation, including uncorrectable outputs and backpressure.
Maximum decode is 1,779 cycles, faster than E9's 2,033. Standalone synth reports
2,853 LUT, 1,257 FF, four RAMB36, DSP/latch zero. This standalone figure is not
yet a whole-design or post-route claim.

Integration is now validated against E9. Actual Xilinx LUT6/XPM whole-KEM C100
passes, including FO rejection, with maximum cycles 3,124 / 6,073 / 11,025 /
11,025. Decoder work and total decapsulation latency both decrease by exactly
246 cycles. Transfer counts and multiplier work are unchanged. The standalone
RAM test also passes four mid-operation reset/restart cases.

Whole-design synth reports 31,222 LUT, 13,616 FF, 45 RAMB36 and four RAMB18
(47 tiles), DSP/latch zero. The rebuilt RS hierarchy reports 3,325 LUT and
1,252 FF with four RAMB36 and no LUTRAM; hierarchy counts are not exclusive
logic-cone attribution. Post-route reports 29,991 LUT, 13,602 FF, WNS +0.726 ns,
WHS +0.066 ns, zero TNS/THS at 100 MHz OOC. Compared with E9 this saves 1,389
routed LUT and 2,213 FF, using four additional BRAM tiles. The archived
`task-dag-e10-gate.json` records the passing functional, mapping and timing
checks. The campaign remains active: routed area is still 1,991 LUT above
28,000. This does not constitute board-level timing signoff.

### E10 Hierarchy Mapping Trial (Rejected)

On 2026-10-26 the interrupted hierarchy-only experiment was rerun with identical
E10 RTL hashes and `flatten_hierarchy=none`. Synth area rose from 31,222 to
31,459 LUT; FF 13,611, BRAM 47 tiles, DSP/latch zero. The paired source/work
gate passes but the area gate fails. No route was run and the production policy
remains `rebuilt`. The opt-in switch and failed JSON are retained for reproducibility.

## E11: Folded RM Peak Search

Search the 128 FHT bins in eight 16-bin batches instead of four 32-bin
batches. The transform and first-index tie rule are unchanged. Both lane
configurations pass 1,142 RM cases and the protocol check. The 16-lane codec
passes 200 cases; its 46 symbols add exactly 184 cycles to each decapsulation.

Vendor-primitive C100 KEM/FO passes at 3,124 / 6,073 / 11,209 / 11,209 maximum
cycles. The 100 MHz OOC implementation uses 29,576 LUT (415 fewer than E10),
13,349 FF, 47 BRAM tiles and no DSP. WNS/WHS are +0.239/+0.054 ns and TNS/THS
are zero. See `task-dag-e11-gate.json` for the paired checks.

## E12: Packed Keccak State Update

Pair independent theta XORs in LUT6_2 and pair adjacent capacity Chi
outputs where the input sets overlap. Each rate bit uses one LUT6 to
select between the computed round bit and the absorb XOR; lane clock
enables still hold unselected state. No permutation or stream cycle changes.

Vendor primitive tests pass 2,640 rounds and absorbs, and 200 sponge cases
plus continuous stop. All 100 C KEM/FO cases pass with cycle counts
identical to E11. The 100 MHz OOC route uses 28,967 LUT (-609), 13,343 FF,
47 BRAM tiles and zero DSP. WNS/WHS +0.528/+0.069 ns, TNS/THS zero.
See `task-dag-e12-gate.json`. Routed area remains 967 LUT above the target.

## E13: Output-Only Multiplier Tail Mask (Rejected)

Moved the last-word mask out of the eight contribution lanes and applied
it once after the XOR reduction. The algebra is equivalent and all 1,020
standalone multiplier cases match C. Nevertheless whole-design synthesis
rose from 30,350 to 32,106 LUT. The trial was rejected at the synthesis
area gate, no route was run, and the original RTL was restored.
The rejected variant also passed vendor C100 with identical cycle counts
(`task-dag-e13-gate.json`).

## E14: Two-Phase RM Butterfly and Direct Third-Word Start

Time-share each FHT butterfly's arithmetic over sum and difference cycles.
Keep the original operand pair until both results are ready. Start RM when
the third 128-bit word handshakes, so the codec stores only the first two.
This removes one cycle per symbol from the seven-cycle butterfly overhead.

The first add/sub expression inferred excess logic and increased synthesis
to 30,677 LUT despite passing C100. Injecting subtract through the low bit
of one addition yields a single carry chain and 29,962 synth LUT. The revised
version passes 1,142 RM cases and the protocol test. Its 200-case codec
regression passes at 378 / 3,316 maximum encode/decode cycles.

Vendor C100 on the single-chain source passes at 3,124 / 6,073 / 11,485 /
11,485 maximum cycles, with exactly 276 extra cycles per decapsulation
and unchanged multiplier work and transfers. The 100 MHz OOC route uses
28,670 LUT (-297), 13,801 FF, 47 BRAM tiles, zero DSP, WNS/WHS
+0.344/+0.078 ns and zero TNS/THS. See `task-dag-e14-gate.json` and the
rejected inference report `task-dag-e14-inference-gate.json`. The remaining
area gap is 670 LUT; the decapsulation cycle margin is 15.

## E15/E16: Wrap Decode and Area Mapping Acceptance

Decode the circular stream's direct word, shifted body, and five-bit wrap
fragments before selecting data. The response and accumulation addresses,
valid schedule, tail mask and BRAM storage are unchanged. The wrap-only
trial passes 1,020 multiplier/C cases and vendor C100, but default synthesis
increases from 29,962 to 30,846 LUT. This default mapping is rejected.

Compare both sources with Vivado 2022.2's `AreaOptimized_high` directive,
selected by `-AreaOptimized` with DSP still disabled. E16 changes mapping
only on E14 source: identical RTL/profile manifests, 29,252 synth and 27,884
routed LUT, WNS/WHS +0.265/+0.080 ns. The wrap RTL under the same directive
uses 28,757 synth and 27,395 routed LUT, a further 489 routed LUT reduction.
The separate mapping and RTL commits keep the higher-slack option available.

The selected RTL matches all 64 entries of the synthesis manifest and the
vendor simulation manifest. The C golden code, vector generator, and top
module are unchanged from the pre-campaign baseline. C100 compares complete
keygen seeds and s, encaps u/v/K, decaps K and the FO rejection key.
Maxima 3,124 / 6,073 / 11,485 / 11,485 are identical to E14 per case.
Related tests include multiplier C1020, RM 1142, codec C200, XPM RS C200
with reset/restart, Keccak round/absorb equivalence and sponge 200. Those
previously qualified modules are unchanged by the final wrap edit.

The selected route has 13,794 FF, 45 RAMB36 plus four RAMB18 (47 tiles),
zero DSP/latch, +0.087/+0.059 ns WNS/WHS, zero TNS/THS, and zero routing
errors. Vector and RS workspaces remain 32 and four RAMB36 respectively.
The 44 DRC warnings include board configuration and BRAM async-control
checks; none are errors. OOC is internal timing, not board I/O signoff.
The absolute LUT, cycle, resource, timing, and regression targets pass
in `task-dag-e15-final-gate.json`; reproduction commands are in project_v1 README.
