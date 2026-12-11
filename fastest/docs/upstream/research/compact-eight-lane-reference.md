# Compact Eight-Lane Reference

The eight-lane `compact_codec` design is the selected reference. Keep eight
compute lanes, eight canonical vector banks and 128-bit words in follow-up
experiments. Three, six and folded variants do not replace the reference.

## Preserved Evidence

`project_v1/reports/identities/compact8_reference` contains separate synthesis,
route and simulation snapshots and `sha256.csv`. Both checkpoint copies
match their originals byte for byte. The ten-case maxima are 3142 / 5479 /
8408 cycles for keygen / encaps / decaps. At the selected 8.25 ns OOC STA
point, the routed result is 26053 LUT, 15508 FF, 31 BRAM36-equivalent tiles,
zero DSP and zero latches. Setup/hold slacks are +0.046/+0.071 ns. This is
not board timing signoff or a 125 MHz pass.

The original synthesis and regression manifests agree. The current RTL copy
under `current_rtl` is kept separately: `hqc_kem_seq_fast.sv` is the only
active source whose hash differs from the historical manifests. Its current
hash starts with `4652EE58`, versus historical `BE326F6D`. The historical
routed checkpoint is preserved, but the current source snapshot is not a
byte-exact regeneration bundle for it. Do not restore or overwrite the
working sequencer to make the hashes appear to agree.

## Optimization Order

1. For frequency, audit the RS recovery schedule ROM to coefficient-cache
   read path first. The reference's leading setup path has only 4.125 ns
   from rising edge to falling edge. Check the adjacent controller-to-cache
   and GF-ROM-to-basis paths too, so a fix does not just expose the next
   half-cycle limiter. Explore issuing recovery addresses ahead of their
   use; prove data/valid alignment and dependency distance before any RTL
   change. Do not add a false path or multicycle exception.
2. For area, the original multiplier costs 9956 synthesis LUT, including
   2048 LUTRAM in the dual-read retirement windows. Analyze the actual
   update/retire address schedule before changing the storage; keep eight
   lanes and the current memory service. Six-lane packing results are not
   a prediction of whole-design eight-lane savings.
3. Compare each chosen change by `(new_area / old_area) * (new_cycles /
   old_cycles) * (new_period / old_period)`. For example, at unchanged area
   and cycles, moving from 8.25 ns to 8.00 ns improves AT by 3.03%.
   Validate one analytically justified candidate at a time rather than
   sweeping lane counts. Keep the default RTL and historical evidence intact.
