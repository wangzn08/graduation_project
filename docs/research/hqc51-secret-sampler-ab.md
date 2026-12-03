# HQC-1 Fixed-Work Secret Sampler Experiment

This is an out-of-context experiment for the two weight-67 secret supports.
The KEM still uses its existing official-compatible sampler. In particular,
the experiment neither changes the SHAKE seed derivation nor supplies an
integrated implementation of a new KEM variant.

## Mapping And Proof Boundary

A uses the official Support2 multiply-high mapping at weight 67. B uses
eight groups of eight digits and one group of three, with a fresh little
endian 256-bit block per group. The RTL maps by repeatedly multiplying the
block remainder by `N-i` and retaining the low 256 bits for the next digit.
The software model instead computes the integer rank of the full group
and unpacks it with `divmod`. Both feed the same descending Support2
retirement logic. A collision is resolved to `i`, which is strictly below
every already retired index's minimum possible value.

With uniform independent digits and a uniform size-k tail set, each
size-(k+1) target set has k+1 equally likely predecessors: choose any new
element if the target excludes i, or choose i or one of the k tail
elements if it includes i. This yields uniform subsets by induction.

For a block with M possible inputs and group radix product D, the mixed
rank is floor(R*D/M). Its bin counts differ by at most one. Writing
r=M mod D, the exact group total variation is r*(D-r)/(M*D) and the
maximum likelihood ratio is ceil(M/D)*D/M. Sum distances or multiply
ratios across independent input blocks, then apply deterministic repair.
The model computes with exact integers and fractions; only the printed
base-two logarithms are rounded.

| Variant | Pair log2(TV upper bound) | Pair log2(max ratio minus one upper bound) |
| --- | ---: | ---: |
| A | -13.417071 | -11.804810 |
| B | -141.915891 | -139.988199 |

These bounds assume ideal independent input blocks. They neither give
the concrete seeded SHAKE distribution an information-theoretic guarantee
nor establish IND-CCA security or power/EM resistance.

## Matched Measurements

ModelSim SE 2020.4, 132 vectors per variant per source schedule, including
all-zero and all-one inputs. The directed public gap pattern withholds
the input at cycles 0 and 1 of each 11-clock period. The test checks all
67 returned indices, uniqueness, descending write addresses, input word
count, identical output control traces across data under each schedule,
and one additional clock per stalled input handshake. The default shared
retirement path also passes its pre-existing 300 pinned C support vectors
and three directed vectors (157 clocks at weight 76).
Two pinned C Decaps transactions and their paired FO rejections also
continue to commit at 7981 and publish at 8000 in the unchanged KEM.

Vivado 2022.2, xc7a200tfbg484-3. The setup numbers below are internal
register-to-register estimates after synthesis, queried at 175 MHz;
neither input nor output board timing is specified.

| Variant | Input bytes | Continuous clocks | Gapped clocks | LUT | FF | BRAM tiles | DSP | Synth setup WNS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A (32-bit Support2) | 268 | 139 | 155 | 1276 | 1415 | 0 | 0 | +1.166 ns |
| B (32-bit limb) | 288 | 678 | 692 | 1270 | 1285 | 0 | 0 | -4.027 ns |
| B (64-bit limb) | 288 | 410 | 426 | 1770 | 1448 | 0 | 0 | -4.845 ns |

A also passed standalone placement and routing at 175 MHz: 1271 LUT,
1415 FF, 0 BRAM and DSP, setup WNS +0.693 ns, hold slack +0.120 ns,
zero setup/hold total violations and zero routing errors. This checks
internal paths only. B was not routed.

B-64's worst synthesized path goes from the digit index through radix
arithmetic and the wide product/carry to the candidate register. It has
22 CARRY4 levels. The 410-clock standalone result does not certify the
Decaps deadline: fixed-rate SHAKE delivery, multiplier handoff, and
reconstruction must be checked in an integrated experiment. A is the
engineering candidate for that experiment; B retains the stronger
distribution bound but both B datapaths miss the current frequency target.

## Reproduce

From the project root:

```powershell
& project_v1/scripts/run_modelsim_hqc51_secret_sampler.ps1
& project_v1/scripts/run_modelsim_hqc51_support2_public.ps1 -SinglePrefetch
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_hqc51_secret_sampler.tcl -tclargs 0
```

Use `32` or `64` instead of `0` for B. Append a clock period in
nanoseconds to also run OOC placement and routing. Outputs are under
`project_v1/reports/thesis_v51/secret_sampler`.
