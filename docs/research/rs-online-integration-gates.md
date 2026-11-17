# Complete online RS/codec execution gates

Updated 2026-11-17. Scope: independent HQC-128 decoder, not production KEM.

## Completed

- [x] Full and re-encoded software models, checked against bounded Gao/C.
- [x] Four-GF fixed bank calendar, 4900 cases, 842 post-last-input clocks.
- [x] Basis RTL kernel, 128 frames / 3840 point updates and abort/restart.
- [x] Initial kernel OOC synthesis/route; not a complete-decoder resource claim.
- [x] External arithmetic interface; local and external regressions both pass.

## Implementation order

1. Put exactly four GF products and one inverse in the independent RS wrapper.
   Select the owner by public phase: anchor conversion, basis solve, numerator,
   quotient, output. No per-stage multiplier duplication. The basis external
   mode is the attachment point; its combinational response timing is unchanged.
2. Implement sixteen-anchor conversion with the 16x30 constant matrix, four
   private anchor banks and a 16-entry symbol FIFO. Do not construct unused
   monomial h coefficients. Validate FIFO overflow under the 16-clock arrival
   trace, arbitrary input gaps, reset, frame isolation and output backpressure.
3. Implement selected-row load, A*Q' reconstruction and exact quotient. Keep
   the explicit four-byte numerator writeback bypass from the checked model.
   Verify each intermediate coefficient and all degree/remainder guards.
4. Implement output evaluation plus cached anchor values. Compare all 16
   output bytes and bounded status with the independent C model before RM.
5. Attach existing RM, then evaluate the complete codec against matched old
   codec and a complete four-GF offline-Gao RTL, same storage/timing boundary.
6. Integrate production KEM only after functional-contract review, then run
   valid/reject C vectors and matched whole-system timing/resource reports.

Each stage gets a standalone regression before it becomes the next baseline.
Do not add generic placeholder output values on failed division, suppress
golden mismatches, or use an uncharged old decoder as an invalid-input fallback.

## Functional-contract gate

Bounded Gao/WB agreement does not reproduce C invalid-input return bytes.
Keep the production decoder unchanged. Resolve either exact C behavior or
prove the relevant full-KEM observable equivalence with the actual FO flow;
changing the verification oracle or saying "FO rejects anyway" is insufficient.
Record a counterexample suite and every claimed observable explicitly.

## Measurements and stop criteria

Basic complete-codec gate: <=1600 clocks, <=6480 total LUT including LUTRAM,
DSP=0. At 125 MHz this is <=12.8 us only if complete routed timing closes.
Include ROM, GF owner muxes, FIFOs, coefficient RAM, numerator, recovery,
controller and output interface in the resource total. Report FF and BRAM too.

Research gate: compare complete implementations against the stronger offline
Gao control, not just the old 2310-cycle codec. Target >=15% lower routed
latency without area growth, or >=20% lower area without latency growth.
This is an internal investment criterion, not proof of novelty or publication.

Current *models*: old fused prefix 747 + offline tail 867 =1614; online
747+842=1589. This is only 1.5% different in projected complete cycles.
For a 15% complete-cycle reduction at equal frequency, the provisional
online target is <=1371 clocks, i.e. <=624 for the suffix if prefix stays
747. The present 842 tail still needs >=218 clocks removed. None of these
projections is a completed RTL result or a promised achievable target.

If the complete design only beats the weak old baseline, or wins by adding
resources, retain it as an engineering control and do not claim a major
algorithmic contribution. Whole-KEM benefit is a later independent gate.
