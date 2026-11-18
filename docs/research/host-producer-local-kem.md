# Producer-Local Packed Output Experiment

## Hypothesis

The original six-lane routed netlist includes a path from codec decoder
credits (launched_q) through the general sequencer-memory arbitration to
the packed host-output data register. Encoder output, dense error folding,
and vector XOR are mutually exclusive producers, but that fact was not
expressed at their 128-bit output payload selector.

The experiment uses the original six-lane dual-read retirement engine,
not the area-rejected early-address or routed-AT-rejected RAM32M variant.
Its only datapath change is the packed-output producer selection:

- Folded error: dense_support_data XOR the encoded host word.
- Encoder: a dedicated encoder-word wire, bypassing the decode output mux.
- Non-streamed v / decoded residual: vector_read_data XOR result_ram_rdata.
- Keygen s, encaps u, and streamed v: mem_seq_rdata XOR result_ram_rdata.

Word addresses and result bases depend on producer states, not the shared
memory write-valid/slot arbitration. The existing valid arbitration and
the one-stage host write pipeline remain unchanged. No algorithm, public
port, BRAM width, vector format, C model, cycle or clock change is intended.

## Verification Boundary

Every valid host write asserts the new address, data and base against the
old shared-arbiter expressions in simulation. These assertions are in
addition to complete C KEM / FO comparisons, one-hot producer and address
bounds checks. They are excluded from synthesis, not relaxed on failure.

Alternative files preserve the dirty original sequencer unchanged:

- src/rtl/top/hqc_kem_seq_hostlocal.sv: producer-local output payload.
- src/rtl/codec/hqc_codec_aligned_hostlocal.sv: separate encoder payload.
- src/rtl/codec/hqc_codec_hybrid_kem_hostlocal.sv: internal adapter wire.
- sim/modelsim_filelist_kem_sixhostlocal.f: mutually exclusive source set.
- scripts/run_modelsim_multikem_sixhostlocal.ps1: C KEM / FO regression.
- scripts/synth_sixhostlocal_kem.ps1 and .tcl: independent native synthesis.

This filelist targets the hybrid codec configuration. The standard top
interface and the default eight-lane filelist are not changed.

## Results

Ten complete C KEM cases and ten FO mutations pass, including every valid
write's legacy-expression assertions. Worst-case clocks remain
3463/6441/9691. Native AreaOptimized_high synthesis is 23777 total LUT,
14474 FF, 27 BRAM36-equivalent tiles, zero DSP/latch, zero critical
warnings/errors. It exceeds the original six-lane 22845 LUT by 932 and is
rejected by the area gate. No route or AT improvement is claimed.

Some unchanged modules also map differently: sponge 5288 versus 4720 LUT,
vector memory 1263 versus 825 LUT. The multiplier falls from 8403 to 8209.
These are observed whole-netlist mapping differences, not proof that the
new payload mux alone requires 932 more LUT. The preserved-hierarchy native
comparison below tests this boundary. The candidate remains opt-in, and its
exact inputs/native reports/C regression are bound in identities/sixhostlocal.

## Preserved-Hierarchy Diagnostic

Fresh `-PreserveHierarchy -AreaOptimized` native runs use the unmodified
six-lane and packed-six filelists, not the producer-local variant:

| Native synthesis | LUT | FF | BRAM tiles | DSP |
|---|---:|---:|---:|---:|
| sixkeep | 23006 | 14458 | 31 | 0 |
| sixpackedkeep | 23389 | 14462 | 31 | 0 |

These are both worse area points than their rebuilt-hierarchy originals.
Preserving hierarchy keeps four GF product ROM instances (eight RAMB18)
which the rebuilt runs merge down to two product instances. Sponge LUT
is 3361/3360 versus about 4.7k--5.3k in rebuilt reports, while own-sequencer
LUT is 5428/5867. Hierarchical attribution and boundary optimization both
change; a smaller number under an unchanged module is not by itself an
independent resource saving. Total whole-KEM LUT/BRAM is the gate.

No clock or AT gain is claimed for either diagnostic. The separate
sixpackedkeep ten-case C regression tests the same packed RTL at unchanged
cycles; preserving hierarchy is a native implementation setting only.
