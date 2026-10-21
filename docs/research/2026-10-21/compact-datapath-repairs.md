# Compact Datapath Repairs

## Scope

This work addresses the routed area audit, without changing the C oracle,
HQC-128 parameters, external KEM interface, 128-bit polynomial words or the
single low-bit-interleaved operand layout. DSP remains prohibited.
It is confined to the `hqc128-paper-beating` worktree. Root production RTL and
clean_rtl are untouched.

Two configurations are measured: the fast configuration retains rolling-window
accumulation and the original cycle schedule; the optional `-BramAccum`
configuration replaces that storage with bank-local block RAM and a final
merge. It trades additional BRAM and a small cycle increase for LUT reduction.
The optional configuration is not silently promoted as a no-cost speedup.
The BRAM tradeoff concerns LUT count, not a proportional reduction in total
hardware cost or a demonstrated improvement in BRAM-weighted paper area metrics.

## Fixed-Bank Index Store

`hqc_mul_idx_store8` now has an explicit single writer per physical bank.
Writer lane bank%4 owns that bank, with address bit 2 selecting between the
two banks in each writer pair. Real copy addresses are aligned groups of four.
The caller still writes four indices per cycle and reads eight per cycle.

Payload memory is not reset. Validity tags mask unwritten rows and are reset
between relevant jobs. The synchronous output retains read-first semantics.
Simulation assertions enforce fixed lane ownership, and the standalone scalar
synthesis harness routes each write to its corresponding lane.

The initial isolated synthesis reduced this module to 358 LUT (96 LUTRAM)
and 201 FF. The former flexible four-writer implementation used about 1150 LUT
and 1400 FF. This fix is independently committed as 713b895.
The extended test covers overwrite, same-row read/write, reset/reload, inactive
tail banks and invalid group addresses.

## RS Fixed Movement

The existing fifteen general GF multipliers are retained; no extra arithmetic
serialization or FSM cycles are introduced.

- BM consumes a rotating 30-byte syndrome stream and shifts a fifteen-byte
  history. It no longer performs fifteen independently addressed history reads.
- After 29 BM advances, one advance during Chien initialization restores the
  original syndrome order. Z consumes the same stream with a fresh history.
- Z reuses BM's history registers instead of a second dynamic-read structure.
- Denominator beta operands move through fixed neighboring registers once per
  iteration. `(i+1)%15` in the unrolled loop is constant wiring, not a runtime
  modulo/rotation selector driven by den_k_q.
- Syndrome and check passes use a fixed codeword endpoint and rotate 46 times,
  restoring byte order before correction and output.

The isolated RS implementation passes 200 official vector cases; the codec
passes 200 cases. An intermediate full 100-seed KEM/FO run preserves every
normal and reject cycle count. Module LUT decreases do not by themselves prove
a whole-design win: an intermediate routed RS-only combination used 34707 LUT,
above the 34418-LUT audit baseline. It is not accepted as an area improvement.

## RM Width Specialization

Input metrics are counts of three bits, in 0..3. Only the DC FHT sum can reach
384; non-DC sums/differences fit signed nine bits. Subtracting the DC bias 192
places final correlations in -192..192, so absolute magnitudes fit eight bits.

The implementation retains a ten-bit DC metric, explicitly sign-extends
nine-bit non-DC results, and uses eight-bit peak magnitudes and sixteen-bit
winner records. The butterfly parallelism, strict tie comparison, pipeline
tags and cycle schedule are unchanged. Simulation assertions check the range
bounds at each butterfly stage and peak scan.

Validation includes all 256 clean symbols, error and tie vectors, protocol and
reset tests, plus 512 arbitrary 384-bit inputs checked against a direct Walsh
correlation model. The direct model computes sums over all input positions;
it does not reuse the RTL butterfly implementation. Total: 1142 tests pass.

## Optional BRAM Accumulation

The fixed-neighbor operand-token schedule is retained. Each physical bank
accumulates into one 139-word logical partial polynomial, with one synchronous
read and one write per cycle. Partials persist across index groups. At the end,
a 139-word scan XORs all bank results. There is no operand mirror and no
three-port RAM emulation or crossbar of complete polynomials.

Consecutive writes to the same partial address require forwarding. The accepted
memory semantics are read-first, with explicit registered RAW forwarding.
Only validity/control metadata resets; the payload RAM does not.

The eight accumulator banks use xpm_memory_sdpram, common clock, block storage,
one-cycle read latency, read_first. Physical allocation is 256x128 per bank;
only addresses 0..138 are used. This is sixteen RAMB36 tiles, not copied read
ports. The optional mode is selected by HQC_BRAM_ACCUM / -BramAccum and is
default OFF. The fast mode retains the previous small distributed windows.

### Rejected Attempts

An inferred bypass-on-read version passed functional simulation but fell back
to LUTRAM: 39885 total synthesized LUT, 4128 multiplier LUTRAM, no multiplier
BRAM. It fails the mapping gate and is not retained.

A mixed-port write-first XPM attempt was rejected by both the real XPM model
and Vivado (XPM_MEMORY 40-50): that SDP block-RAM configuration requires
read-first. The final source uses the supported mode and explicit forwarding.
These failed report directories are retained as evidence, not as usable builds.

The actual Vivado XPM model is compiled for the standalone multiplier test with
`-VendorRam`. All 120 directed/random cases, including in-flight reset tests,
pass and are compared with the official C gf2x implementation.

## Reproduce

Run from the worktree root:

```powershell
./project_v1/scripts/run_modelsim_mul_idx_store8.ps1
./project_v1/scripts/run_modelsim_rs_fast.ps1
./project_v1/scripts/run_modelsim_rm_fast.ps1
./project_v1/scripts/run_modelsim_codec_fast.ps1 -RsConst
./project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1 -Window -SharedFunnel -BramAccum -VendorRam -RandomCases 100
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -Profile -RunTag compact_rf_fast
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -BramAccum -Profile -RunTag compact_rf
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -RunTag compact_rf_fast
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -BramAccum -RunTag compact_rf
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_compact_rf_fast -PeriodNs 10 -RunTag 100mhz
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_bramacc_compact_rf -PeriodNs 10 -RunTag 100mhz
```

## Final Functional and Synthesis Results

Both final configurations pass 100 complete C KEM/FO seed cases. Four hundred
jobs per configuration compare keygen seed_ek/seed_dk/s, encaps u/v/K, valid
decaps K and FO-reject K. Transferred word counts and codec busy work are
unchanged. The official model audit also passes.

| Maximum cycles, 100 paired seeds | Audit baseline | Fast repairs | Optional BRAM |
|---|---:|---:|---:|
| Keygen | 4401 | 4401 | 4470 |
| Encaps | 7835 | 7835 | 7975 |
| Decaps | 13887 | 13887 | 14094 |
| FO reject | 13887 | 13887 | 14094 |

Fast cycles match the baseline for every individual seed, not just the maxima.
The optional mode increases maxima by about 1.6%, 1.8%, 1.5% respectively;
maximum-of-population deltas differ from paired per-seed deltas.

| Post-synth | Audit baseline | Fast repairs | Optional BRAM |
|---|---:|---:|---:|
| Total LUT | 35945 | 35416 | 33173 |
| Logic LUT | 33889 | 33264 | 33069 |
| LUTRAM | 2056 | 2152 | 104 |
| FF | 17510 | 15943 | 18784 |
| RAMB36 | 41 | 41 | 55 |
| RAMB18 | 4 | 4 | 4 |
| BRAM tiles | 43 | 43 | 57 |
| DSP / latch | 0 / 0 | 0 / 0 | 0 / 0 |

Final candidate RTL SHA256 manifests are identical; only BRAM_ACCUM differs in
the synthesis configuration. Relative to the audited source, exactly four RTL
files change: the index store, RS, RM and multiplier. Synthesis reports have
zero errors and zero critical warnings; expected metric-width trimming warnings
are present. Report directories are under `project_v1/reports/l8_window/`:

- `kem_window_range_fo_shared_rsconst_vector_bitmap/`: audit baseline.
- `kem_window_range_fo_shared_rsconst_vector_bitmap_compact_rf_fast/`: fast.
- `kem_window_range_fo_shared_rsconst_vector_bitmap_bramacc_compact_rf/`: optional.

Each final directory is routed separately into `route_100mhz/`.
All routing is OOC internal timing with no board pin or I/O timing signoff.
## Final Routed Results and Acceptance

| 100 MHz routed | Audit baseline | Fast repairs | Optional BRAM |
|---|---:|---:|---:|
| Total LUT | 34418 | 33884 | 32744 |
| Logic LUT | 33278 | 32684 | 32642 |
| LUTRAM | 1140 | 1200 | 102 |
| FF | 17502 | 15929 | 18770 |
| BRAM tiles | 43 | 43 | 57 |
| DSP | 0 | 0 | 0 |
| WNS (ns) | +0.254 | +0.520 | +0.403 |
| WHS (ns) | +0.050 | +0.025 | +0.069 |
| TNS / THS | 0 / 0 | 0 / 0 | 0 / 0 |

All nets are routed without routing errors. The fast build decreases total LUT
by 534 (1.55%) and FF by 1573 (8.99%) without any cycle increase. The optional
build decreases LUT by 1674 (4.86%) versus the audit baseline, adding 14 BRAM
tiles and 1268 FF, with the cycle tradeoff above. Relative to the fast build,
its extra 14 tiles save 1140 LUT and add 2841 FF.

The routed RS block falls from 7217 to 5318 LUT in the fast build, RM from
3160 to 2801, and index store from 1154 to 356. However, the fast multiplier
maps to 11648 LUT versus 10553 in the baseline, despite retaining the same
algorithmic datapath; other mapping also changes. Do not sum isolated module
savings or present them as a guaranteed whole-design reduction.
The optional multiplier maps to 10869 logic LUT and sixteen RAMB36, with zero
LUTRAM. It removes distributed partial storage, not the eight variable funnels.
These remaining shifters, payload transport and accumulator controls still need
architectural work. Neither configuration achieves the 20000-LUT objective.

Both final DRC reports contain 44 warnings in the same categories as the audit:
CFGBVS-1 (1), CHECK-3 (2), REQP-1839 (20), REQP-1840 (20), RTSTAT-10 (1).
The BRAM async-control warnings remain unresolved. Counts are capped and equal
totals do not establish identical underlying violation instances. No claim of
complete board/reset signoff is made.

The automated provenance/function/timing/mapping and both total-LUT acceptance
gates pass. The archived output is `compact-datapath-gate.json` next to this
report, generated by `tools/check_compact_datapath_gate.py`.

The fast configuration remains the recommended no-cycle-regression baseline.
BRAM_ACCUM stays default OFF and is an explicit LUT/BRAM/latency tradeoff.
Git changes are separated as index store 713b895, RS e22c08d, RM 79c26aa and
optional accumulator 7ef7690. The first RS-only integrated trial was not
promoted as an area result; acceptance uses the final combined routed builds.
