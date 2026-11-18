# Idempotent Bitmap Word Validity

## Dependency Removed

The old sampler sets a 64-bit bitmap word's valid flag only when the final
chosen index is a high-address accepted write. For a high target, the only
reasons not to write are SUPPORT1 rejection of an existing bit or SUPPORT2
duplicate replacement by the low index i (<128). Both require bitmap_hit,
which implies this same high target word was already valid.

Therefore, at SA_BM_COMMIT a high queried target can always set its word
valid flag. In all cases the resulting valid bitmap is identical, including
the no-write cases where setting an already-set bit is idempotent. This
removes bitmap RAM -> bit selection -> hit -> chosen index/write enable
from the valid-vector update. Actual payload writes and low-word updates
retain their old acceptance gating. For an actual high payload write,
chosen must equal target, so the physical address/mask uses target directly.

No speculative new bitmap bit, extra cycle, random word, changed ordering,
fallback rule or golden model is introduced. All payload RAM remains BRAM;
validity flags and the low 128-bit shortcut keep their original storage.

## Checks

- Assertions prove high-write chosen==target and every additional no-write
  high-word mark is already valid before the update.
- A mechanically renamed original sampler runs beside the candidate on
  the 300 module vectors. Every cycle checks handshake, busy/done, random
  bytes consumed, index read-valid/data and the entire word-valid vector.
- Both ordinary bitmap and dense-support/lookahead profiles pass all 300
  vectors with zero errors; each profile has its own log/work directory.
- The dense/lookahead boundary suite passes 15/15, including abort/restart.
- Ten complete C KEM cases and ten FO mutations pass at unchanged six-lane
  max clocks 3463/6441/9691.

## Sources

The experiment is opt-in: hqc_sampler_bitmap_eager.sv replaces only the
sampler in modelsim_filelist_kem_sixeager.f. The run_modelsim_multikem_sixeager
and synth_sixeager_kem wrappers preserve the original six-lane configuration.
Standalone checks use run_modelsim_sampler_eager.ps1 and
run_modelsim_sampler_eager_edges.ps1; sim/hqc_sampler_reference.sv is the
unchanged algorithmic reference with module names renamed to avoid clashes.

Native AreaOptimized_high synthesis uses 23599 LUT / 14468 FF / 27 tiles,
DSP0, no latch or critical synthesis warning. Sampler LUT falls 1809 ->
1750, but complete-KEM LUT rises by 754 versus original six lanes. The
unchanged sponge hierarchy maps at 5607 rather than 4720 LUT in this run;
hierarchy attribution/remapping is not an independent area saving.

The candidate fails the <=22000 LUT area target. A route is still being
measured to test its specific BRAM-to-valid timing hypothesis under the
user's AT-priority allowance. The default eight-lane RTL and dirty user
sequencer are unchanged; no frequency or AT gain is claimed yet.

## Routed Audit

The later route plus AggressiveExplore uses 23121 LUT / 14503 FF / 27
tiles, DSP0. At 8 ns the postoptimized netlist has setup -0.615 ns and
hold +0.069 ns. The discrete sweep first passes at 9.25 ns (setup +0.010
ns, hold +0.069 ns), with zero internal coverage issues, latch/DSP and
error/critical DRC. Its KG/EC/DC times are 32.03275/59.57925/89.64175 us.

DC BRAM-inclusive AT is 1031261.1024375 proxy*us, 13.62% worse than the
eight-lane compact winner. The worst original 8 ns paths now start at the
RS high-product ROM and end at recovered-message registers. Removing the
bitmap validity dependency does not close the remaining half-cycle RS
paths or demonstrate whole-system improvement. This candidate is not
promoted. Its chosen routed DCP/reports are frozen in identities/sixeager.
