# Offline Gao interpolation control

2026-11-17. Frontend only, not a completed comparison decoder.

hqc_gao_interpolate implements T(x)=sum_j r_j a_j G(x)/(x+a_j), using the
frozen C-checked GRS mapping. Four private 16x8 synchronous SDP banks hold
coefficients. A 552x32 synchronous constant ROM provides four matrix bytes
per clock, and exactly four GF products update the banks. Each symbol
finishes its writeback before the next is accepted; coefficient readback
is synchronous and has no wide state export.

ModelSim: 128 C-checked received words pass all 48 packed interpolation
coefficients, with deterministic irregular input gaps in half the corpus
and an abort/reset during interpolation. Clear plus processing with no
deliberate input gaps is 706 testbench clocks. This is not a complete-Gao
latency or an end-to-end codec comparison.

Vivado 2022.2 OOC synthesis on xc7a200tfbg484-3: 236 LUT including 24 LUTRAM,
101 FF, one RAMB36, zero DSP. This includes four local GF products. Later
integration must select the external arithmetic interface to avoid adding
another four units alongside the solve/recovery engine. The EEA/recovery
controller and complete-Gao physical result remain unfinished.

```powershell
./project_v1/scripts/run_modelsim_gao_interpolate.ps1
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_gao_interpolate.tcl
```

Generated constants and expected coefficients are optional C-model exports
under reports/wb_anchor_vectors, not hand-authored golden values. Exports
do not charge test-only interpolation work to measured algorithm costs.
