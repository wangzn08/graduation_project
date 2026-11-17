# Online RS: bank-checked retirement schedule and first RTL kernel

Date: 2026-11-13. Independent experiment; no production KEM filelist,
golden C or algorithm parameters changed. This follows the two functional
online models in rs-online-interpolation-screen.md.

## What changed

1. When updated polynomial coefficients retire, evaluate their four
   polynomials at the *next public point*. Cache four bytes, not a full
   future-discrepancy table. The next received ordinate is not needed
   until that next input arrives. Four GF units alternate update and
   Horner clocks; there are not eight hidden products per clock.
2. Prefetch the two highest old coefficient levels during normalization
   and scalar setup. Stream the rest in descending order. A one-read,
   one-write bank serves each polynomial without duplication.
3. The final input needs no next-point evaluation. Its updates stream
   on consecutive clocks, with the appropriate synchronous-read lookahead.
4. Store only the anchor polynomial's 30 future values. Its 16 monomial
   coefficients are unnecessary: add the cached h(a) during final output
   evaluation instead. This removes 256 anchor-transform products and
   256 constant bytes relative to the earlier reduced model.
5. Exact division uses four-clock quotient slots. The inferred zero
   leading coefficient is written through the fourth bank in the last
   group, while its GF unit computes the next quotient factor. A small
   four-byte writeback bypass handles read-first collisions explicitly.

The first full schedule failed a genuine quotient RAW collision. It
was not bypassed by changing RAM semantics. The corrected design has
one committing-byte register/address/valid per numerator bank and an
8-bit bypass mux on each bank read. Forwarding never reads a future
pending result. Up to 46 forwarded requests occur in the tested corpus.
This cost and the additional control must be present in a future RTL.

## Full fixed-calendar model

rs_wb_retire_schedule.h models four polynomial banks, four numerator
banks and four anchor-value banks. Each has one independent write and
one synchronous read. Reads are captured by the model API and consumed
after explicit clock advances; this is a software schedule, not formal
RTL timing proof. A shared packed-constant ROM accepts one request per
clock. Small scalar constant tables and one inverse unit are separate
resources, not free multiport accesses to that packed ROM.

Limits checked: bank read/write multiplicity, initialization, pending
write collisions, read-first RAWs, four GF products per clock, one
inverse request per clock and one packed ROM read per clock. Scheduled
RMW writes commit at +2. The quotient bypass is the only explicit
same-clock write/read exception. The received byte is never consumed
before its scheduled arrival, with inputs 16 clocks apart.

All 4900 original Gao/C corpus cases pass status and successful-message
comparison; 1700 accept and 3200 reject. All stage boundaries are equal
across these inputs, not just their maxima. Every polynomial update
is also inspected against the independent full-polynomial recurrence.
Next-point cached values are compared against independent evaluations.
The final exact remainder is inspected independently on accepted words.

Seven negative tests cover an uninitialized read, duplicate read,
unforwarded RAW, duplicate write, fifth GF request, second ROM request
and attempted premature forwarding. A positive test checks forwarding
the actual committing byte. All pass.

| From last RM symbol arrival | Model clocks |
|---|---:|
| Remaining online solve | 612 |
| Load selected Q/E and determine degree | 18 |
| Reconstruct A*Q' | 77 |
| Exact quotient and remainder check | 67 |
| Evaluate 16 outputs and add cached anchors | 68 |
| Total | **842** |

The deterministic queue trace peaks at 11 waiting symbols. Interface
elasticity/FIFO implementation is not synthesized by this model.
It counts 5014 GF product requests, including dummy work in padded
public slots. That is MORE than the earlier variable-work model's
3806 maximum. Do not advertise a total-arithmetic complexity reduction
from the shorter exposed suffix. This is a scheduling/state proposal.
Observed maxima are 2884 bank reads and 3007 bank writes per decode.

The earlier 954-clock figure was an unverified stage envelope. The
842-clock result is a different, explicitly checked schedule, with
more conservative load/reconstruction costs and a pipelined quotient.
It is not a subtraction of two directly measured RTL implementations.
The existing four-lane Gao model is 867 clocks: this improves its modeled
suffix by only 25 clocks (2.9%), not a large algorithmic breakthrough.

As orientation only, replacing the matched fused codec's 1326-clock
suffix while retaining its 747-clock prefix projects 1589 complete
clocks. That is 31.2% below the old 2310-clock standalone codec and
28 clocks below the <=1617 target. Full RTL and interface overhead
can consume this margin. Neither the full codec target nor LUT<=6480
is passed by a model.

## Implemented RTL scope

hqc_wb_basis_retire.sv implements the online basis-update kernel only:
four GF products, scalar inverse, private coefficient banks, weighted
rank metadata, input normalization, descending update, next-point
evaluation and synchronous debug readback. It consumes the caller's
received symbol, anchor value, public inverse constants and point pair.
It does NOT implement anchor generation, input FIFO, numerator rebuild,
quotient/remainder, final output or the codec wrapper.

init writes only coefficient zero in each bank and initializes metadata.
At point t, coefficients through t+1 have been written before use;
the array is not globally reset. Each bank has one explicit write
address/data mux. The initial two-write-form coding style inferred
1024 coefficient FFs despite ram_style; correcting the single-write
template reduced synthesis from 876 LUT/1354 FF to 593 LUT/330 FF.
This correction is included in the delivered RTL.

The 32x8 banks intentionally use distributed memory, not forced BRAM.
Synthesis reports 24 LUTRAM cells. The scalar inverse was merged with
its register into one RAMB18 by Vivado; no extra algorithm cycle is
inserted because the inverse already occupies a scheduled clock.

The independent SV oracle uses bit-serial GF multiplication and exponent
inversion, full-array Horner evaluation for current discrepancies and
full polynomial updates. It never uses the DUT's cached values or pivot
choice. 128 frames/3840 point updates pass, including constant/zero and
randomly normalized data, two reset/abort sequences, per-point coefficient
and rank comparisons, and rejection of a 31st point. The measured point
service matches 2*t+7 clocks and final-point t+7 clocks in the C calendar.
Readback gaps in the testbench are not complete-codec throughput results.

Synthesis, Vivado 2022.2 / xc7a200tfbg484-3 / 8 ns OOC reporting clock:

| Kernel only | Result |
|---|---:|
| Total LUT | 593 |
| Logic LUT / LUTRAM | 569 / 24 |
| FF | 330 |
| RAMB36 / RAMB18 | 0 / 1 |
| DSP / latch | 0 / 0 |

This is not a complete RS decoder area, and cannot be compared directly
with the existing 3048-LUT integrated RS hierarchy or a complete codec.
The 2026-11-13 routed local-arithmetic snapshot uses 579 LUT (22 LUTRAM),
330 FF, one RAMB18 and zero DSP; at 8 ns WNS is +1.496 ns, WHS +0.136 ns,
TNS/THS zero, and all 805 routable nets are routed without routing errors.
MDRV-1/LUTLP-1 checks pass. This is internal OOC timing, not board timing.
These resources predate the external-arithmetic interface added 2026-11-17;
they must not be presented as a fresh synthesis of that interface revision.

On 2026-11-17, EXTERNAL_ARITH was added, default off. In external mode the
kernel instantiates no GF products/inverse; it exposes four 8-bit product
requests and one inverse request for a top-level shared arithmetic owner.
Both local and external modes pass the same 128-frame/3840-update RTL
regression with unchanged cycle checks. This enables, but does not yet
implement, complete-decoder arbitration across conversion/solve/recovery.

## Limits and next gate

The recurrence, re-encoding and next-point evaluation are related to
existing WB/PWB work; no Gao-level new-algorithm or firstness claim is
established. Future comparison must account for unknown future ordinates
in this input protocol and compare against complete established designs.

The software's bounded reject contract still differs from the current C
decoder's returned invalid-input bytes. No KEM/FO regression, DFR/security
change or all-input C-payload equivalence is claimed. Fixed completion
does not establish address/power side-channel resistance.

Next engineering work: implement the anchor/FIFO and recovery stages,
including the explicit numerator bypass, under the same four-GF budget.
Then compare complete codec simulation, area and routed delay. A small
kernel alone does not close that gate.

## Reproduce

    ./project_v1/scripts/run_rs_gao_model.ps1 -OnlineSchedule
    ./project_v1/scripts/run_modelsim_wb_basis.ps1
    E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_wb_basis.tcl
    E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/route_wb_basis.tcl

Model report: project_v1/reports/rs_wb_retire_schedule.txt.
Simulation: project_v1/reports/modelsim/wb_basis_retire.log.
Synthesis/route: project_v1/reports/wb_basis/.
Scripts compile models with -Wall -Wextra -Werror and enforce pass markers.
