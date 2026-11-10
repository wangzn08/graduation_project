# R5: Reuse the retired product RAM

The window multiplier already commits every final word to its partial
result RAM. The original sequencer also writes the same stream to
`u_mul_result`, a separate two-RAMB36 memory. R5 exposes an idle-time
consumer port on the multiplier's existing RAM. Internal retire writes
and consumer writes share one write port; retirement reads and consumer
reads share one synchronous read port. The sequencer's port enables,
read latency, and read-first semantics are unchanged. An assertion
rejects overlap with multiplier retirement and out-of-range accesses.

This ablation uses the original TDP operand storage and does not enable
R4 read-ahead. Synthesis uses 43 RAMB36 and four RAMB18 (45 tiles) vs.
45 RAMB36 and four RAMB18 (47 tiles). The multiplier retains two RAMB36;
`u_mul_result` no longer appears in the hierarchy. LUT is 28,514 vs.
28,757 post-synthesis, DSP/latch count is zero.

From the worktree root:

```powershell
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -ResidentProduct -Profile -VendorRam -RunTag r5
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -ResidentProduct -AreaOptimized -RunTag r5
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_resident_areaopt_r5 -PeriodNs 10 -RunTag 100mhz
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_resident_areaopt_r5 -PeriodNs 8 -RunTag 125mhz
```

The 100 MHz result is for a paired comparison against `ca33780`.
The 125 MHz run measures the new clock target separately. An arithmetic
budget of 29 tiles after a future SDP integration is not an implementation
result, and says nothing about the final LUT or timing.

The reference and R5 C inputs match byte-for-byte (2,800 vector files).
The vendor XPM KEM regression passes all 100 cases, including FO rejection.
Maximum cycles are 3,124 / 6,073 / 11,485 / 11,485, identical for each
paired case. The C model and top-level interface were not modified.

The 100 MHz route passes with 27,132 LUT, 13,634 FF, 45 BRAM tiles,
zero DSP and WNS/WHS +0.148/+0.061 ns, TNS/THS zero. Relative to
`ca33780` under the same flow this removes 263 routed LUT and two
RAMB36. The paired gate verifies mapping, per-case cycles, source hashes
and routing. It does not certify the new campaign's absolute target.

The 125 MHz route is fully routed but fails setup: 27,571 LUT,
WNS/TNS -0.215/-2.476 ns; WHS +0.044 ns and THS 0. The worst path
is multiplier stream metadata to vector BRAM port-B read enable.
This is distinct from the successful R4 multiplier/SDP harness.
See `hqc-resident-product-r5-gate.json` for both clock points.

The next consumer to migrate is residual decode. When RM requests a
word, read the retired product and immutable received V together,
XOR on arrival, and feed the existing backpressure buffer. This avoids
the independent DC_EM write/read traversal without adding a full FIFO
between a one-word-per-cycle producer and the slower RM decoder.
During concurrent HJ, the scalar port may read V while the auxiliary
port also reads V. The current same-slot ownership guard rejects
that combination. A candidate must explicitly allow immutable dual
reads, keep write conflicts rejected, and test same-bank/same-row
reads under XPM before removing the SLOT6 residual copy.
