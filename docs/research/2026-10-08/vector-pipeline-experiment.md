# S3: existing-port 128-bit vector XOR pipeline

## Scope and port schedule

`HQC_VECTOR_PIPELINE` / `-VectorPipeline` enables continuous reads for two
138-word passes: encapsulation's final v merge and decapsulation's initial
u*y XOR v merge. Default production keeps the experiment disabled. The
experiment uses Window + RangePipeline + FoPipeline + SharedFunnel + RsConst.

Port B of the existing single-copy, low-bit-interleaved vector store reads
SLOT6 for encapsulation or SLOT3 for decapsulation. Port A writes SLOT6.
The independent multiplier-result RAM supplies the other XOR operand.
Both read paths have two cycles of latency (command register + BRAM).
One issue counter tracks read requests; the existing XOR counter tracks
responses and writes. After filling, each cycle handles one 128-bit word.

In-place encapsulation writes trail reads by two word addresses. The final
registered write commits on the following edge. No RAM bank, input replica,
FIFO, full-vector selector, arithmetic lane, or memory interface was added.
The payload selection is between two existing 128-bit read responses.
Simulation assertions check response alignment and same-address collisions.

During decapsulation re-encryption, Port B still supplies original-v words
for FO comparison. That final merge retains its previous serialized schedule;
the new pipeline does not invent a third read port. Hash ordering, domain
separation, ciphertext serialization and FO mismatch/fallback remain unchanged.

## Functional and cycle checks

The candidate passed 100 C-generated KEM sets (300 normal jobs + 100 FO
reject jobs). Mutation coverage includes body bytes, the u/v and v/salt
boundaries, both used and unused u tail bits, and the last salt byte.
The official C model audit returned PASS. The matched control is rerun from
the same source with only VectorPipeline disabled.

Each affected job saves exactly 274 cycles: the combined READ/WRITE schedule
changes from 414 to 140 cycles for 138 words. Key generation and algorithm
engine counters remain identical. The transfer/state counters intentionally
change because source reads move from Port A to Port B.

| 100-seed maximum | Control | Candidate | Saving |
|---|---:|---:|---:|
| KeyGen | 4777 | 4777 | 0 |
| Encaps | 8367 | 8093 | 274 |
| Decaps | 14608 | 14334 | 274 |
| FO reject | 14608 | 14334 | 274 |

These are start-to-done internal cycles, excluding external transfers and RNG.
Engine counts can overlap and must not be added as sequential latency.

## Matched synthesis

| Metric | Fresh flag-off control | Candidate |
|---|---:|---:|
| Total LUT, including LUTRAM | 35949 | 36261 |
| FF | 17087 | 17125 |
| RAMB36 / RAMB18 | 40 / 14 | 40 / 14 |
| BRAM tiles | 47 | 47 |
| DSP / latch | 0 / 0 | 0 / 0 |

Area increases by 312 LUT (0.87%) and 38 FF. This is a performance-first
tradeoff, not an area reduction. Comparing against the previous iteration's
36234 LUT would misleadingly show only +27 LUT. Use the fresh paired reports,
whose RTL SHA256 manifests match, for acceptance. Rebuilt optimization also
changes attribution in modules without source edits.

The generic area gate still requires strict LUT reduction by default. For
this latency experiment, `--vector-pipeline --max-lut-growth 512` explicitly
allows a bounded small increase and requires exact paired cycle savings,
unchanged algorithm-engine counters, zero DSP and unchanged BRAM counts.
The <20000 LUT objective remains unmet.

## Matched 100 MHz routing

| Metric | Fresh flag-off control | Candidate |
|---|---:|---:|
| Total LUT | 34545 | 34825 |
| FF | 17073 | 17111 |
| BRAM tiles / DSP | 47 / 0 | 47 / 0 |
| WNS | +0.295 ns | +0.645 ns |
| WHS | +0.077 ns | +0.049 ns |
| TNS / THS | 0 / 0 ns | 0 / 0 ns |

Both designs route completely with zero routing errors. The candidate costs
280 more routed LUT (0.81%). At the common clock, maximum internal latencies
are 47.77 / 80.93 / 143.34 us, saving 2.74 us for encapsulation and
decapsulation (3.27% / 1.88% fewer cycles). This is a small measured speedup;
the change does not establish a new maximum clock frequency or beat the paper.

The candidate retains the 44 existing DRC warnings (board voltage properties,
BRAM async-control checks and a no-routable-load warning). There is no board
LOC/IOSTANDARD/input-output-delay signoff, and no bitstream. The timing report
lists 1299 inputs and 837 outputs without IO delays; internal maximum-delay
endpoints are constrained. Async reset release still needs a system-level
integration review.

The combined gate is `project_v1/reports/architecture_s3/vector_pipeline_gate.json`;
an archived copy accompanies this note. It checks 100 paired cases, identical
source manifests, exact cycle differences and common-clock setup/hold closure.

## Reproduction

Run from the isolated `codex/hqc128-paper-beating-impl` worktree:

```powershell
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Profile -RunTag gate100
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -Profile -RunTag vector_control
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -RunTag fresh_vector_control
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector -PeriodNs 10 -RunTag 100mhz
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_fresh_vector_control -PeriodNs 10 -RunTag 100mhz
```

Reports reside under `project_v1/reports/l8_window/` in
`kem_window_range_fo_shared_rsconst_vector` and
`kem_window_range_fo_shared_rsconst_fresh_vector_control`.
Keep the older iteration's reports as history, not current results.

## Remaining performance work

Case 0 decapsulation still spends 6615 engine cycles in sponge and 4710 in
three multiplications. This iteration removes a vector-pass bubble, but does
not accelerate those engines. The next larger experiment needs an explicit
Port A/Port B ownership schedule for hash/multiply overlap, with output
backpressure and FO-original-ciphertext preservation tested before integration.
