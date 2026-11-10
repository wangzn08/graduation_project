# R6: Consume the residual without materializing it

The retired product RAM in R5 already holds every word of `u*y`.
The RM consumer now reads that RAM and immutable ciphertext V at
the same address. The sequencer pairs the responses, XORs them into
its existing backpressure buffer, and hands the word to the codec.
There is no write of the residual to SLOT6. SLOT6 is still used by
the encoder; this change does not remove a physical bank.

During HJ/codec overlap, HJ reads the original ciphertext on port A
while the codec may read V on port B. Only immutable SLOT3 reads are
exempted from the same-slot check under OWN_HASH. A same-slot write
conflict is still rejected there. The unit test exercises the same
physical bank at both equal and unequal row addresses using XPM.
The raw ciphertext consumed by HJ and the FO comparison is unchanged.

## Paired evidence

Both runs use the same device, AreaOptimized_high synthesis recipe,
single-clock TDP vector store, and vendor RAM models. The per-case
C inputs, expected outputs, and mutation descriptors match by SHA256
for all 2,800 files. The C generator and external top are unchanged.

| Metric | R5 | R6 |
|---|---:|---:|
| C100 maximum keygen cycles | 3,124 | 3,124 |
| C100 maximum encaps cycles | 6,073 | 6,073 |
| C100 maximum decaps / reject cycles | 11,485 | 11,345 |
| Post-synth LUT | 28,514 | 28,750 |
| Post-route LUT | 27,132 | 27,337 |
| Post-route FF | 13,634 | 13,641 |
| Post-route BRAM tiles | 45 | 45 |
| Post-route DSP48E1 | 0 | 0 |
| 100 MHz OOC WNS / WHS, ns | +0.148 / +0.061 | +0.383 / +0.069 |

TNS and THS are zero at 100 MHz, with no routed net errors. No
board-level I/O timing or 125 MHz R6 closure is claimed. Each
decapsulation (valid or mutated) removes 138 sequencer writes and
140 cycles, with unchanged codec and multiplier work. This is a
latency ablation at +205 routed LUT, not an area win; it stays opt-in.
See `hqc-direct-residual-r6-gate.json` for the machine-checked result.

From the worktree root:

```powershell
./project_v1/scripts/run_modelsim_kem_mem128.ps1 -VendorRam
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -ResidentProduct -DirectResidual -Profile -VendorRam -RunTag r6
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -ResidentProduct -DirectResidual -AreaOptimized -RunTag r6
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_resident_directres_areaopt_r6 -PeriodNs 10 -RunTag 100mhz
```

## Next experiments and limits

- **Physical memory:** integrate the R4 related-clock SDP store with
  scalar/auxiliary return tags and verify read-first ordering across
  ownership transitions. Current 45 tiles minus the prototype's
  16-tile delta would be 29 tiles, still one above the target. Only
  the isolated prototype has demonstrated that delta. Reclaim the
  last tile from narrow support-index storage as a separate ablation;
  include added LUTRAM and clock resources in the comparison.
- **Encode/FO finalization:** combine E, the retired product, and
  the encoded word at the consumer instead of rewriting the product.
  For re-encryption keep a separate original-V read; no data-dependent
  early exit. On case 0 the two sequential PE and V passes take 557
  cycles in total (including issue states). Two word streams plus an
  independent E source would allow a single pipelined pass; prove the
  actual port assignment before budgeting its savings.
- **Decode:** case 0 still spends 3,498 cycles in codec feed. Separate
  input assembly, FHT and ordered peak reduction into distinct
  lifetimes. The first two words of the next RM symbol can be loaded
  after the previous triple is captured by the FHT, without a second
  transform datapath. Preserve strict lower-index tie-breaking.
  Measure stage stalls before deciding whether to pipeline FHT and
  peak reduction further; online RS syndrome alone does not remove
  the serial RM workload.

The previous optimistic deletion budget counted whole scatter and
clear state durations. Clear already overlaps sampling, and the
first encaps multiplication already overlaps E/R1 construction. A
shorter construction path can expose previously hidden multiplier
cycles. Use a max-of-branches critical-path model for the next trial,
not a sum of deleted state counters. None of these mechanisms, by
itself, establishes paper novelty or meets the absolute target.
