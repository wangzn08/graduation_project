# RS constant-network experiment

## Change and scope

HQC_RS_CONST (script option -RsConst) replaces the thirty variable-coefficient
GF(256) blocks used by RS encoding, syndrome generation and final checking
with elaborated binary linear maps. Each output bit is a masked XOR of the
eight input bits. Encoder feedback is shared; syndrome and check use the same
fixed alpha coefficients. All coefficients, the 0x11D field, byte order,
state transitions and fifteen general multipliers remain unchanged.

This is a standard constant-datapath specialization, not a claimed thesis
innovation. No new wide dynamic mux, operand copy or DSP is introduced.
Production defaults remain unchanged; the candidate is opt-in.

The failed local-data-ring experiment was removed before this change. See
local-payload-rejected.md. The accepted multiplier RTL has no change in this
iteration; only its reset regression was extended.

## Verification

- All 65,536 operand/coefficient pairs: XOR mask result equals the independent
  carryless GF multiplier, zero simulation warnings/errors.
- Codec: 100 encodes and 100 decodes against existing reference vectors,
  including backpressure and uncorrectable cases; all 200 pass.
- Codec TB maxima remain encode 378 / decode 1646 cycles. These include the
  TB input/output scheduling gaps and are not pure core algorithm latency.
- Whole KEM: 100 seed pairs, all keygen/encaps/decaps outputs and FO rejection
  pass against the C vectors; per-state and engine/transfer/stall counters are
  identical to the control configuration.
- Multiplier: 1020 RTL/official-C comparisons pass after adding abort/reset
  delays 1,12,90 cycles. Shared-storage guard and C source audit both pass.

Core-cycle maxima remain 4777 / 8367 / 14608 / 14608 for KG/ENC/DEC/reject.
Preload, output drain and RNG are excluded, as documented in s0-s2-execution.md.

## Matched synthesis

Same current RTL manifest, WINDOW/RANGE/FO/SHARED enabled, only RS_CONST changes.
Device xc7a200tfbg484-3, Vivado 2022.2, P=2, DSP maximum zero.

| Metric | Fresh control | RS constant networks |
|---|---:|---:|
| Total LUT | 36,845 | 36,234 |
| Logic LUT | 34,789 | 34,178 |
| LUTRAM | 2,056 | 2,056 |
| FF | 17,135 | 17,121 |
| RAMB36 / RAMB18 | 40 / 14 | 40 / 14 |
| DSP / latch | 0 / 0 | 0 / 0 |
| Codec Total LUT | 10,863 | 10,466 |
| RS Total LUT | 7,548 | 7,163 |

Whole saving is 611 LUT (1.66%), not a large architecture gain. Rebuilt hierarchy
optimization also shifts numbers in unchanged modules; do not treat every
hierarchy delta as an independent RTL improvement. Total whole-design LUT is
the acceptance gate. The <20,000 LUT objective is still unmet.

## Matched 100 MHz routing

| Metric | Fresh control | RS constant networks |
|---|---:|---:|
| Total LUT | 35,357 | 34,772 |
| FF | 17,121 | 17,115 |
| BRAM tiles / DSP | 47 / 0 | 47 / 0 |
| WNS | +0.729 ns | +0.630 ns |
| WHS | +0.053 ns | +0.063 ns |
| TNS / THS | 0 / 0 ns | 0 / 0 ns |

Both route completely with no routing errors. Routed area saving is 585 LUT
(1.65%). Timing meets the common clock but setup margin did not improve; no
speedup or Fmax claim is made. Internal latency at this clock remains
47.77/83.67/146.08 us, excluding external transfers and RNG. Existing OOC
board/async-RAM DRC limitations remain as documented in the previous iteration.

Rebuilt routed hierarchy assigns 10,543 LUT to u_mul and 10,318 to u_codec in
this candidate. The multiplier RTL itself did not change. Do not reuse the
previous candidate's 9445 multiplier number as the resource value of this
new netlist; report whole-design and hierarchy figures from the same run.

## Reproduction

From the isolated worktree root:

```powershell
powershell -File project_v1/scripts/run_modelsim_rs_const_matrix.ps1
powershell -File project_v1/scripts/run_modelsim_codec_fast.ps1 -RsConst
powershell -File project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -Profile
powershell -File project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -Profile -RunTag rs_control
powershell -File project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst
powershell -File project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RunTag fresh_rs_control
powershell -File project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst -PeriodNs 10 -RunTag 100mhz
powershell -File project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_fresh_rs_control -PeriodNs 10 -RunTag 100mhz
```

Reports:

- project_v1/reports/l8_window/kem_window_range_fo_shared_rsconst/
- project_v1/reports/l8_window/kem_window_range_fo_shared_fresh_rs_control/
- project_v1/reports/architecture_s2/rs_const_gate.json
- project_v1/reports/modelsim/l8_window_range/fo_pipeline/shared_funnel/rs_const/profile/
- project_v1/reports/modelsim/l8_window_range/fo_pipeline/shared_funnel/profile/run_rs_control/

The next meaningful performance change must remove serialized vector passes
or overlap independent operations with a verified port schedule. Repeating
constant folding alone will not satisfy the architecture/performance goal.
