# S0-S2 execution record

## Status

S0 profiling and source/scope audit are implemented. S1 port exploration and
S2 microcore experiments have run. One shared-funnel change passed paired
whole-design functional and area gates. A complete replacement multiplier,
fusion, codec rewrite, and final <20,000 LUT signoff are NOT complete.
The production root worktree and project_v2 remain unchanged.

## Reproducible measurements

Device: xc7a200tfbg484-3; Vivado 2022.2; P=2 compatibility parameter.
Actual multiplier organization: eight sparse-index lanes, 128-bit words.
C model audit: PASS. No algorithm, constants, vectors or IO protocol changed.

Same current RTL manifest, shared-funnel define disabled/enabled, matched OOC
synthesis flow, WINDOW/RANGE/FO enabled in both:

| Resource | Fresh control | Shared funnel |
|---|---:|---:|
| Total LUT (including LUTRAM) | 40,843 | 36,845 |
| Logic LUT | 38,787 | 34,789 |
| LUTRAM | 2,056 | 2,056 |
| FF | 17,234 | 17,135 |
| RAMB36 / RAMB18 | 40 / 14 | 40 / 14 |
| BRAM tiles | 47 | 47 |
| DSP / latch | 0 / 0 | 0 / 0 |
| Multiplier Total LUT | 13,643 | 10,471 |

Whole-design saving: 3,998 LUT (9.79%). Multiplier saving: 3,172 LUT (23.25%).
Rebuilt hierarchy attribution also changes in untouched memory, sponge and
sequencer modules. These are whole-design optimization effects, NOT evidence
that their RTL was independently optimized. Whole-design Total LUT is the gate.

1020 multiplier cases passed both independent RTL reference and official C.
100 paired KEM seeds passed full keygen/encaps/decaps and FO rejection in each
configuration. Every recorded engine, transfer, stall and state counter is
identical between paired configurations, not only the maximum operation count.

| Core operation | Maximum cycles over paired 100 seeds |
|---|---:|
| Keygen | 4,777 |
| Encapsulation | 8,367 |
| Decapsulation | 14,608 |
| FO rejection | 14,608 |
| One weight-66 product | 1,462 |
| One weight-75 product | 1,624 |

These are start_accept-to-done core cycles, excluding input packet loading,
output drain, RNG and seed_kem expansion. Current keygen scope corresponds to
hqc_pke_keygen with supplied seed_pke, not complete crypto_kem_keypair. Do not
compare it directly with full API latency without a scope adjustment.

Matched 100 MHz post-route results:

| Resource / timing | Fresh control | Shared funnel |
|---|---:|---:|
| Total LUT | 38,948 | 35,357 |
| Multiplier Total LUT | 12,630 | 9,445 |
| FF | 17,220 | 17,121 |
| BRAM tiles / DSP | 47 / 0 | 47 / 0 |
| WNS | +0.103 ns | +0.729 ns |
| WHS | +0.073 ns | +0.053 ns |
| TNS / THS | 0 / 0 ns | 0 / 0 ns |

Both are fully routed with zero routing errors. Candidate route has 44 existing
DRC warnings: CFGBVS-1 (1), CHECK-3 (2), REQP-1839 (20), REQP-1840 (20),
RTSTAT-10 (1). Async BRAM control warnings and missing board configuration
remain unresolved; timing PASS is not a clean board DRC signoff. At this common
closed clock the core latency is 47.77/83.67/146.08 us for both designs. The
iteration improves area, NOT cycle count or proven operating frequency.

The simulation clock is not an Fmax result. Paired physical runs use an equal
10 ns reference clock in isolated route_100mhz folders. Board pin assignments,
IO delay constraints and bitstream generation remain outside this experiment.

## Profiling

The TB-only HQC_PROFILE switch counts real engine busy signals independently.
State counts partition the entire core interval; engine counts overlap and must
NOT be summed as a timing decomposition. Sponge busy includes periods waiting
for the sampler to consume SHAKE data; it is not Keccak-only compute time.

For the new 100-seed configuration, maximum multiplier busy totals are 1462,
3248 and 4710 cycles for KG/ENC/DEC. Decoder/encoder busy totals are 0,254,2082.
No-engine-busy totals are 552,1011,1434 and include vector/scatter/control work.
These counters support the later fusion/codec stages; they are not an automatic
critical-path scheduler analysis.

## S1 layout exploration

The Python model implements C[k] ^= A[(k-p) mod 17669], with canonical source
bank = word modulo 8. It checks 10,005 independent big-integer rotate cases,
enumerates every 17,669 single index and samples 10,008 groups per multi-index
layout. Source word 0, the five-bit tail and one halo word per stream are the
only assumed caches. Bank conflicts consume extra read beats.

For aligned 1-index x 8-word output blocks, 300/5257/12112 indices need
18/19/20 source beats respectively. With explicit clear, cache prefetch,
descriptor, pipeline and single-lane output drain assumptions, modeled worst
latencies are 1620/1818 cycles for weights 66/75. These are model estimates,
not verified RTL upper bounds or Fmax claims.

The direct aligned 2-index x 4-word schedule has a sampled worst read demand
of 72 beats per index pair (modeled weight-75 total 2980 cycles). It is rejected
for this port organization. The aligned 8-index x 1-word gather also conflicts
severely; it is NOT a model of the existing conflict-avoiding phase-window RTL.
Changing bank scheduling or caches would require a new model, not a throughput
claim based on the same 1024 bits/beat arithmetic count.

## S2 microcores

20,000 transactions including all shift values and rotations, bubbles and a
mid-stream reset: 18,180 checked shift outputs per variant and 18,179 rotations.
All pass. Eight-lane standalone primitive counts:

| Microcore | LUT primitives | FF |
|---|---:|---:|
| Duplicate real/synthetic funnel branches | 7,242 | 2,050 |
| Shared-input funnel | 4,754 | 2,050 |
| Coarse/fine two-stage funnel | 5,682 | 2,130 |
| Three-stage bounded cyclic bank shuffle | 3,073 | 3,078 |

All use zero DSP. Microcore timing reports assume ideal zero-delay IO boundaries
and are unrouted estimates. They are not whole-design achievable frequencies.
The coarse/fine split trades more area for shorter logic; do not promote it
without a demonstrated whole-design latency benefit. Simply adding the shuffle
and eight funnels leaves too little room in the 6000-LUT multiplier budget for
storage, seam handling and RMW control. Joint optimization is possible, so this
sum is an experiment-selection warning, not a mathematical area lower bound.

Shared funnel is opt-in via HQC_SHARED_FUNNEL / -SharedFunnel. No cycle or
pipeline change is involved. The default production configuration is unchanged.

## Commands and artifacts

Run from the isolated worktree root:

```powershell
powershell -File project_v1/scripts/audit_official_model.ps1
powershell -File project_v1/scripts/freeze_architecture_baseline.ps1
powershell -File project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Profile
powershell -File project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -Profile
powershell -File project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -Profile
powershell -File project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1 -Window -SharedFunnel -RandomCases 1000
powershell -File project_v1/scripts/run_modelsim_s2_pipeline.ps1
python tools/explore_parallel_layout.py --output project_v1/reports/architecture_s1/parallel_layout.json
powershell -File project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -RunTag fresh_control
powershell -File project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel
powershell -File project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared -PeriodNs 10 -RunTag 100mhz
powershell -File project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_fresh_control -PeriodNs 10 -RunTag 100mhz
```

- Source/vector SHA256 manifest: reports/architecture_s0/manifest.json.
- Layout model: reports/architecture_s1/parallel_layout.json.
- Microcore synth: reports/architecture_s2/microcores.csv and per-core reports.
- Gate: reports/architecture_s2/shared_funnel_gate.json.
- Fresh control: reports/l8_window/kem_window_range_fo_fresh_control/.
- Candidate: reports/l8_window/kem_window_range_fo_shared/.
- Detailed profiles: reports/modelsim/l8_window_range/fo_pipeline/profile/ and
  reports/modelsim/l8_window_range/fo_pipeline/shared_funnel/profile/.

The next architectural work must address the remaining multiplier control and
window cost or the codec. Do not introduce a generic 1024-bit bank crossbar, do
not claim innovation for simple funnel sharing, and do not claim the final area
or performance objective has been achieved by this iteration.
