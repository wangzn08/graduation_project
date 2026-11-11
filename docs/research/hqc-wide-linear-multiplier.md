# HQC-128 Wide Linear Multiplier

This is an isolated architecture experiment, not a replacement in the KEM
filelist. It uses the same HQC-128 cyclic product, 128-bit vector format,
and index values as the existing multiplier.

## Datapath and port budget

The prior L8 window architecture processes eight sparse terms in parallel.
This variant instead scans eight adjacent 128-bit words for **one** sparse
term per beat. Its single fine shift controls all eight lanes; its coarse
shift rotates the destination banks and adjusts the row at the bank wrap.
It drops the per-term migrating accumulators and accumulates a linear
product in a shared banked address space.

There are eight physical 128-bit simple-dual-port banks. Source word `k`
resides in bank `k mod 8`, row `floor(k/8)`. Each bank has one copy of the
source and uses separate rows for its share of the linear accumulator.
The two 250 MHz phases provide one source read and one accumulator read
per bank per 125 MHz cycle. The direct configuration commits its
read-modify-write result in the accumulator phase (read-first); registered
capture moves this write into the preceding phase to compensate for the
extra response cycle. There is no behavioral third read port.

In the packed configuration, rows 0..125 store seven vector slots with
18 rows per slot; accumulator rows are 128..163. The second write phase
accepts one scalar write to a slot other than the active source. This
overlap is exercised by the testbench. The scalar write port is not a
scalar read port: both read phases are occupied during multiply, and the
existing decapsulation schedule overlaps its first multiply with hash
reads. The area and latency below cannot be substituted into the KEM
total without resolving and measuring this conflict.

## Cycle bound

The core issues 18 bursts per term, including the padded carry burst.
Within a term the bursts write disjoint groups of eight words. The two
latest in-flight groups can intersect the next term's first group only
if its coarse offset has advanced by at least 121 words: the earlier
of those groups starts at offset +128, and intersection spans at most
seven words on either side. Two consecutive such advances are impossible
in the legal range 0..138, so at most `floor(weight/2)` boundaries can
incur stalls, at most two per boundary. The bound in the testbench's
start-to-done convention is `180 + 18*weight + 2*floor(weight/2)`.

After MAC, output word `p` is the XOR of linear word `p` and the shifted
concatenation from words `p+138` and `p+139`, because
`17669 = 138*128 + 5`. These three words always map to distinct banks.
The fold emits one word per cycle and masks the unused tail bits.

## Verification and comparison scope

ModelSim with vendor XPM and the unchanged C `gf2x` reference checked
169 products for each configuration, including all fine shifts, word
and polynomial boundaries, adversarial consecutive-term conflicts, and
reset/restart. In packed mode a long multiply overlaps a 139-cycle
write to a different slot. A subsequent multiply by 1 verifies all 139
words written to that slot. This is a multiplier comparison, not C100
KEM or FO reject verification.

Both the old and new out-of-context harnesses include the operand memory
and serialized result. The old harness receives indices through an
external grouped port; the new one includes the index table (40 LUTRAM).
Use total LUT, including LUTRAM. Clocks are related: 8 ns core, 4 ns
fast with waveform `{2 4}`, with no false paths between them. Device:
`xc7a200tfbg484-3`; Vivado 2022.2.

| OOC configuration | Routed LUT | FF | RAMB36 | DSP | WNS / WHS (ns) | Observed max cycles, w66 / w75 |
|---|---:|---:|---:|---:|---:|---:|
| Prior fast-stage L8 | 9753 | 5071 | 18 | 0 | +0.050 / +0.058 | 1444 / 1604 |
| Prior narrow funnel L8 | 9391 | 5063 | 18 | 0 | +0.026 / +0.096 | 1444 / 1604 |
| Wide, direct | 8294 | 4556 | 16 | 0 | -0.712 / +0.105 | 1434 / 1604 |
| Wide, registered | 8369 | 6639 | 16 | 0 | -0.260 / +0.037 | 1434 / 1604 |
| Wide, registered, seven packed slots | 8002 | 6912 | 16 | 0 | -0.338 / +0.102 | 1434 / 1604 |

The registered variant saves 1022 LUT (10.9%) against the narrow
control, but spends 1576 additional FF and fails the 125 MHz target.
Direct capture had 1024 failing fast-to-core endpoints; registered
capture removes that group of failures. Its worst path now starts at
a core-domain address register and ends at a fast-domain BRAM address
pin through the phase select. Fast-domain BRAM-to-register and
core-domain datapath setup also have violations. The packed variant
saves 1389 LUT (14.8%) against the narrow control but spends 1849 more
FF. Its worst path goes from the scalar write-enable register through
phase selection to the BRAM write-enable pin. TNS is -464.102,
-4.623 and -75.474 ns respectively. All three have zero THS and zero
routing errors; none meets setup timing.

The alternating low/high index tests reach the proven bounds at both
weights. Without this stress case, the measured w66 maxima were
1371/1371/1370 cycles. Worst-case gains against the narrow control
are only 10 cycles at w66 and zero at w75. These are cycle
measurements, not a latency improvement signed off at a common
frequency.

The architectural experiment tests combined linear accumulation and
physical row reuse. It does not establish novelty for wide word lanes
or deferred modular reduction. A KEM candidate must provide the
immutable ciphertext stream to the hash while the multiplier owns
both read phases. One option is to tap the ascending U rows during
the repeated MAC scans, and source V from a separate single-copy
slot, without mirroring U for a third port. Another is a separately
costed ciphertext stream buffer. Either needs a throughput and
whole-KEM test against the existing overlap. Simply running hash
and multiply serially may consume more cycles than the multiplier saves.

## Reproduce

### 2026-11-11 performance experiment

The new, opt-in `LANES=16` experiment targets at most 900 cycles for
both weights. The eight-lane default is unchanged. The new design
scans 16 consecutive 128-bit words per core beat, or 2048 bits;
there are nine bursts per term. It requires 16 physical source/accumulator
banks, not a replicated source operand. This deliberately explores
performance outside the earlier 28-tile whole-KEM budget.

Per-bank row-valid masks replace the initial RAM clearing traversal.
The mask resets at each start or reset, not the RAM payload. A request
captures the row-valid bit before setting it; the response uses the
matching pipelined bit to substitute zero on the first RMW of a row.
The existing two-request overlap scoreboard prevents later reads from
overtaking the first physical write. Fold reads use the same validity
mask. No cycle depends on the initial BRAM contents.

The fast-capture XPM simulation and unchanged C reference pass all
169 products, including reset/restart and alternating low/high
indices. Observed stress maxima are 804/893 cycles, against
1444/1604 for the old narrow L8 harness: reductions of 44.3%/44.3%.
Before lazy initialization the same experiment took 822/911 cycles.
The eight-lane packed control was rerun and still passes all 169
products and the 139-word concurrent-write readback.

This is not yet whole-KEM acceleration, nor 125 MHz timing closure.
The 16-bank arrangement consumes approximately twice the physical
BRAM width; LUT/FF need fresh synthesis rather than scaling the
eight-lane report. The next integration gate is to preserve hash
overlap and reduce complete decapsulation cycles by at least 25%
against a freshly rerun control. That is a target, not a measured
result. The old 28-tile whole-KEM budget is not waived for a final
area-performance claim.

Synthesis completed for the unpacked fast-capture 16-lane harness:
20154 total LUT (including 40 LUTRAM and 16 shift-register LUT),
13369 FF, 32 RAMB36, zero DSP, zero critical warnings/errors.
These are post-synthesis resources, not routed resources or timing.
The `u_mul/u_banks` hierarchy accounts for 10255/9899 LUT, but
flattening moves logic across those boundaries; use the harness total.
The 16-lane packed simulation also passes all 169 C products and
the concurrent-write readback.

Decision: reject direct widening as an integrated candidate. Cycle
reduction alone does not justify a multiplier harness exceeding
20000 LUT. The next ablations must separate the 16-way word
rotation from validity and fast-domain staging costs, then evaluate
an accumulation order/data layout that avoids the global rotation.
No whole-KEM files or defaults were changed by this experiment.

```powershell
& ./project_v1/scripts/run_modelsim_mul_wide_linear.ps1 -FastCapture -Lanes 16
$env:HQC_WIDE_FAST_CAPTURE = '1'
$env:HQC_WIDE_PACKED_ROWS = '0'
$env:HQC_WIDE_LANES = '16'
$env:HQC_WIDE_SYNTH_ONLY = '1'
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_mul_wide_linear.tcl
```

Use `HQC_WIDE_SYNTH_ONLY=0` to route the selected variant.
Reset `HQC_WIDE_LANES=8` to reproduce the old comparisons.

From the worktree root:

```powershell
& ./project_v1/scripts/run_modelsim_mul_wide_linear.ps1
& ./project_v1/scripts/run_modelsim_mul_wide_linear.ps1 -FastCapture
& ./project_v1/scripts/run_modelsim_mul_wide_linear.ps1 -FastCapture -PackedRows

$env:HQC_WIDE_FAST_CAPTURE = '1'
$env:HQC_WIDE_PACKED_ROWS = '1'
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_mul_wide_linear.tcl
```

Set both variables to `0` for direct capture, or only
`HQC_WIDE_PACKED_ROWS` to `0` for the unpacked fast-capture control.
Reports are under `project_v1/reports/wide_linear{,_fast,_fast_packed}`.
Inspect setup/hold slack as well as the exit code: the route script
retains failed-timing checkpoints for diagnosis.
