# HQC-1 Fixed-Cycle Architecture Goal

## Release Gates

Use the pinned HQC v5.1 C and vectors, Artix-7 xc7a200tfbg484-3,
and the existing seed-format KEM. An 8-lane implementation is a
comparison, not an architecture requirement. Require one routed
point with <=20000 LUT, <=13000 FF, <=20 BRAM36 equivalents,
DSP0, clean 175 MHz OOC setup and hold, and AT <=700 eSlice-ms.
The RS-RM decoder keeps its separate correction, resource and
1100/450 first/last accepted word to message goals. Confirm the
same-board and same-spec comparison boundary before claiming a gain.

Use a single public latency per mode from accepted start to first
done after input loading. Count seed expansion and regeneration
for seed-format decapsulation. Document tentative allocations of
2400/4100/6700 clocks for KeyGen/Encaps/Decaps, the latter also for
FO rejection. These sum to 13200 clocks and would give 696.96
eSlice-ms when the LUT/BRAM gate is saturated (9240 eSlice),
not measured AT. The independent caps remain 3000/5100/8000 and
neither test latency ranges nor a sample maximum are acceptance.

## Timing And Leakage Contract

Compare traces under the same public inputs, reset and handshake
schedule and different secrets. Require an exact done edge and
audit busy, ready, rd_valid, output publication, and any timeout or
error behavior. Do not count precomputation as free or use a
data-dependent completion, reset or retry. Treat clocked memory
address/enable dependence as a distinct concern: public cycle count
does not establish constant address traces, and neither proves
power/EM resistance.

[HQC v5.1 sections 3.3, 3.4 and 3.7](https://pqc-hqc.org/doc/hqc_specifications_v5.1.pdf)
specify uncapped rejection in SampleSupport1 and reconstruction in
seed-format Decaps. For any finite budget there are abstract XOF
streams whose entire prefix rejects; the algorithm supplies no
worst-case bound. This is a stream-level argument, not a proof that
a particular finite SHAKE seed reaches such a prefix. An all-seed
bound would require evidence about the actual deterministic
instantiation. A capped sampler changes semantics on exhaustion
and needs an explicit failure contract and reviewed probability
model before it can be considered. Prepared-key timing is a
separate metric including an explicit setup stage, not a substitute
for seed-format timing. Neither change is enabled here.

The existing matched joint corpus shows KeyGen 2761..2769,
Encaps 4958, and valid/FO Decaps both 9682..9690. Identical min/max
across two classes is not an exact completion cycle. The thesis
checker now fails closed: it shows observed equality separately
from the missing design-level guarantee. `EmpiricalPointPass`
is diagnostic; `WholeKemPointPass` cannot pass until a design-level
deadline/noninterference evidence gate is integrated.

### Result Publication Screen

An optional `joint_output_isolation` preset prevents the raw result
ports from reflecting partial writes while busy and before done.
It also clamps the vector read data when not valid. Test assertions
check both ready signals and the result/read ports during execution.
Six official-vector cases per mode, including paired FO rejections,
pass at unchanged issue-to-done cycles and unchanged final bytes.
`-Cases 1 -Encaps -Profile` compares the port trace from the same
vector across `joint` and `joint_output_isolation`. The original
key bus is already nonzero at cycle 734 while done is at 4958.
The isolated key remains zero until that same 4958 edge.

The guard only enforces a cycle-level publication boundary; the
completion edge itself still varies with secret inputs. The legacy
`seed_dk` debug port remains available to a trusted host after done
for current test compatibility. It is not a public standard KEM
output and must not be routed to an untrusted interface. No glitch,
power/EM or internal address noninterference claim follows from the
port clamp. This preset has only simulation evidence.

## Replacement Multiplier Screen

Secret support-indexed accesses of the sparse engine are not made
public by padding done. Screen dense arithmetic with a public
calendar before implementing memory, ring reduction and integration.
For four sequential products and 2000 other clocks under the
8000-clock cap, `report_hqc51_dense_work_budget.ps1` shows that a
139-word, 128-bit uneven Karatsuba recursion uses 3307 leaf products
per multiply (recurrence 2*T(ceil(n/2))+T(floor(n/2))). At least
three unit-II 128-bit leaves are required in this idealized schedule.
The leaf probe tests actual area/frequency before adding operand
movement, transforms and reduction; these costs are not included
in the arithmetic estimate.

```powershell
./project_v1/scripts/report_hqc51_dense_work_budget.ps1
./project_v1/scripts/run_modelsim_hqc51_dense_leaf_probe.ps1
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_hqc51_dense_leaf_probe.tcl
```

The fixed four-stage leaf passed all 16384 basis pairs and 1024
random pairs at one input per clock. The OOC wrapper adds a test
launch register so the first arithmetic stage is timed as an
internal path. It is not a complete multiplier or KEM.

Vivado 2022.2 measured one leaf at 4266 LUT, 2298 FF, no BRAM
or DSP, WNS +0.974 ns and WHS +0.066 ns at 175 MHz OOC, with
zero setup/hold violations and zero routing errors. Three
copies extrapolate to 12798 LUT before memory, transforms or
reduction; this is not a synthesis of the complete multiplier.
Do not replicate this leaf as the main direction. Compare a
lower-work multiplication decomposition with measured operand
bandwidth, or explicitly separate a sparse timing-only baseline
from an address-independent candidate. Neither policy resolves
the SampleSupport1 deadline on its own.

### Width And Decomposition Sweep

All rows below are isolated lanes in the same registered OOC
harness, not complete multipliers. All pass timing and route
integrity at 175 MHz without DSP or BRAM.

| Word/base bits | Pipeline stages (without launch) | LUT | FF | WNS (ns) |
| --- | ---: | ---: | ---: | ---: |
| 32/16 | 2 | 404 | 223 | +2.203 |
| 64/16 | 3 | 1307 | 725 | +1.512 |
| 128/4 | 6 | 4285 | 5214 | +1.131 |
| 128/8 | 5 | 3954 | 3513 | +1.207 |
| 128/16 | 4 | 4266 | 2298 | +0.974 |
| 128/32 | 3 | 4833 | 1461 | +1.113 |
| 256/16 | 5 | 13382 | 7145 | +0.281 |

Query `report_hqc51_dense_work_budget.ps1 -IncludeRoutedLeaf`
to recompute projected arithmetic for any nonmultiply reserve.
Changing the base width alone does not reduce the recursive
ring workload. With two thousand other clocks, the baseline
32-bit schedule needs 20 issue lanes and projects 8080 LUT
before coefficient storage and XOR movement.

For three binary chunks, a GF(4) evaluation at omega determines
the conjugate value at omega squared. Together with 0, 1 and
infinity, there are three binary products and one extension
product (three binary products), six instead of seven. The
96-bit fixed pipeline passes all 9216 basis pairs and 1024 random
pairs at one input per clock. The dynamic program chooses fixed
splits from public word counts only. For 553 words it lowers
leaf products from 29443 to 25173 (14.5%), and for 139 words
from 3307 to 2817 (14.8%). The six-product probe validates
arithmetic, not the cost of a complete tree schedule. The
17-lane 32-bit projection is 6868 LUT before state, bandwidth,
transforms and reduction; it is not a measured ring multiplier.
At the tighter 6700-clock design allocation, with the same 2000
other clocks, the 128-bit hybrid still needs three lanes.

The two 96-bit OOC probes include the same launch registers:

| 96-bit architecture | Stages after launch | LUT | FF | WNS (ns) |
| --- | ---: | ---: | ---: | ---: |
| Padded binary Karatsuba | 4 | 2801 | 1606 | +1.451 |
| GF(4) three-way | 3 | 2936 | 1321 | +1.290 |

Both pass 10240 tests, have WHS +0.066 ns, no setup/hold
violations, no routing errors and no DSP/BRAM. A naive fully
parallel three-way leaf therefore trades 135 extra LUT for 285
fewer FF and one fewer stage. Retain the six-product identity
for screening a **shared** engine with scheduled transforms,
not as evidence of LUT savings from a replicated implementation.
For reproducibility use simulation switches `-Toom3` and
`-Padded96`, and route arguments `16 96 toom3` and
`16 96 binary`. The next schedule needs explicit scratchpad
ports and live ranges before its issue-rate projection can be
credited to the ring multiplier.
