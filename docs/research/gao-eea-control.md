# Four-GF Gao EEA control

2026-11-17. EEA only; no complete offline-codec performance claim.

hqc_gao_eea takes sixteen packed interpolation words and initializes two
physical 64-byte R/D workspaces. Each workspace has four private 16x8
synchronous SDP banks. R occupies positions 0..46; D occupies 48..63.
An initial constant ROM supplies G. Each of thirty public elementary
cancellation slots selects the larger remainder, scans the unaffected
prefix, updates the public shrinking R source span, updates sixteen D
positions and drains writeback. The degree/leading coefficient witness
is updated from the prefix responses and computed retiring R values;
there is no full degree rescan after each cancellation.

The RTL owns four GF multipliers and one inverse by default. External
arithmetic mode exposes exactly the same requests for future sharing with
interpolation and recovery. Selected-row readback is a synchronous 32-bit
port, not a whole-polynomial export or replicated read memory.

## Evidence

- 128 local-arithmetic rows pass all sixteen selected-row words.
- 4900 external-arithmetic rows pass all selected R and D coefficients.
- The C exporter independently preserves and checks R=D*T mod G for both
  rows; capacity and thirty-slot bounds are checked before fixture export.
- Hardware assertions check the public degree/shift envelope, discarded
  out-of-range zero products, read/write ownership and SDP collisions.
- Reset during a partially executed solve is followed by full regressions.
- Post-load-to-done is exactly 636 test clocks for every tested word.

Vivado 2022.2 synthesis on xc7a200tfbg484-3: 1236 LUT including 64 LUTRAM,
251 FF, one RAMB18 and zero DSP. This includes four local GF products and
one inverse; resources must not be naively added to other local-arithmetic
modules when describing the eventual shared engine. No physical timing
signoff is claimed for this isolated EEA kernel.

```powershell
./project_v1/scripts/run_modelsim_gao_eea.ps1
./project_v1/scripts/run_modelsim_gao_eea.ps1 -FullCorpus -ExternalArithmetic
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_gao_eea.tcl
```

Remaining work: complete quotient/remainder/message recovery, share all
four GF units across stages, join the RM stream, compare end-to-end clocks
and routed latency/area with the same framing and invalid-input contract.
Do not treat 636 clocks as a complete RS or RS/RM decode result.
