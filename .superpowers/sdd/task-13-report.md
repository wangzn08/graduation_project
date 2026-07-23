# Task 13 Report: 150 MHz Timing Closure

## Result

- The public `hqc_kem_top` interface, P=2 configuration, official outputs,
  one-physical-read-address-per-slot organization, and 6.667 ns constraint are
  unchanged.
- Sequencer writes/reads and FO compare reads now cross a narrow registered
  command boundary in `hqc_kem_mem128`. Result-output and multiplier reads keep
  their existing one-cycle contracts.
- The former worst path from `enc_msg_beat_q[5]` through about 13 logic levels
  to SLOT3 `ENARDEN` is absent from all 20 post-route paths in the fresh report.
  No reported top-20 path terminates at a slot-RAM `ENARDEN`; remaining
  `enc_msg_beat_q` paths terminate at the new command registers.
- Post-route timing improves from WNS/TNS `-1.928/-2695.407 ns` with 4226
  failing endpoints to `+0.001/0.000 ns` with zero failing endpoints.
- Iteration 2 pipelines the sampler scan decision while preserving one scan
  block per cycle. Iteration 4 pipelines the sparse multiplier's 128-bit source
  word before its funnel shift. Iteration 5 registers the non-keygen hash input
  beat and removes same-cycle FIFO-pop credit from BRAM prefetch.
- The final 6.667 ns timing gate passes without false paths, multicycle paths,
  clock relaxation, or DSP use.

## TDD and Functional Debug

The memory leaf test first required sequencer and compare responses to remain
invalid after the request edge and become valid on the second edge. This RED
failed against the old direct command path and passed after registering the
command boundary. It also verifies parallel different-slot traffic,
same-slot exclusion, request-scoped valids, read-first behavior, copy traffic,
and the unchanged one-cycle result/multiplier paths.

The first full-KEM attempt registered every memory path. Sparse multiplication
failed because its four-view operand interface has a fixed one-word-per-cycle
pipeline. Keeping this internal multiplier read path direct restored its
contract without reopening the external sequencer-to-slot enable path.

The registered sequencer response exposed a one-word lag from `s[4]` onward.
The cause was address/data misalignment between slot reads and the dedicated
result RAM. All vector-combine loops were audited. `ST_XOR`, `EC_U_XOR`, and
`EC_PE_XOR` now separate issue and completion addresses and issue one command
per cycle; the result-RAM read is delayed to align with the two-cycle slot
response. `EC_V_XOR` and `DC_EM` retain their sequential protocol with the same
result alignment.

A blanket one-cycle cost then produced 5790/11673 cycles for keygen/encaps and
timed out decapsulation at state 47 before 19200 cycles. The final design keeps
the registered boundary and adds a two-entry H_H/H_J prefetch queue with an
independent issue count. It can accept one response while consuming one word,
does not issue duplicate requests, and accounts for the in-flight response
when checking queue capacity. H_H issues exactly 138 vector words; H_J issues
138 U words followed by 138 V words. Tail, boundary, salt, and domain beats keep
their original byte packing.

Iteration 2 first added a structural test requiring `scan_base_q` to advance on
every SUPPORT1/SUPPORT2 scan cycle, including the terminal/duplicate cycle.
The old feedback implementation failed this test. Merely making the update
unconditional removed the scan-base CE path but moved the full compare network
to sampler state CE, so that intermediate version was not kept.

The retained implementation registers `scan_duplicate_q` and `scan_stop_q`.
While the registered result decides whether to exit, the RAMs speculatively
read the next 14-entry block. The decision cycle directly performs the former
COMMIT action, so the added decision latency and removed COMMIT state cancel.
Sampler maxima remain exactly 1110/782 cycles and KEM cycles do not change.

## ModelSim Verification

Fresh commands and results:

```text
run_modelsim_kem_mem128.ps1                 PASS, Errors: 0
run_modelsim_sampler_fast.ps1                300/300 PASS, max 1110/782
run_modelsim_sparse_mul_b128_l4.ps1          116/116 PASS, official C PASS
run_modelsim_kem_fast_decaps.ps1            10/10 valid + 10/10 reject PASS
                                             max 18668/18668
run_modelsim_multikem.ps1 -Cases 10 -PVal 2 10 complete official-C cases PASS
                                             max 5821/11377/18669/18669
```

The ten-case regression covers all ten existing FO mutation categories and
remains below the 5850/12300/19200 cycle gates. Compared with the Task12 maxima
of 5737/11255/18705/18705, the final maxima change by
`+84/+122/-36/-36` cycles.

## Final Timing Iterations

Iteration 3 enabled the reproducible Vivado
`Performance_ExplorePostRoutePhysOpt` strategy and reduced the iteration-2
result to WNS/TNS `-0.153/-8.172 ns`. Its worst path exposed the final FO
comparison feeding the 256-bit decapsulation-key selection in the same cycle.
`EC_FO_FINALIZE` now registers that decision and adds one decapsulation cycle.

Iteration 4 registers each multiplier lane's source and low 128-bit words before
the variable funnel shift. The multiplier still accepts one dense word per
cycle; only group startup/drain gains one cycle. All 116 sparse-multiply tests
and the official C check pass. Weight 75 completes in 2813 cycles. This removes
all slot-BRAM-to-`lane_shift_q` violations.

Iteration 5 adds a one-entry ready/valid register between the non-keygen message
generator and Sponge. The prefetch queue no longer borrows capacity from a
same-cycle pop. This removes `enc_msg_beat_q` from the Sponge state enables and
slot-BRAM enables at a bounded cycle cost.

## Final Verification

Fresh report identity: `1784778279_32700`, top `hqc_kem_top`, completed stage
`route_physopt`, period 6.667 ns.

| Metric | Task12 baseline | Iteration 2 | Final |
| --- | ---: | ---: | ---: |
| Post-synth Slice LUT | 33552 | 34030 | 34370 |
| Post-synth FF | 14878 | 15207 | 16368 |
| Post-route Slice LUT | not recorded | 33647 | 34060 |
| Post-route FF | not recorded | 15221 | 16401 |
| BRAM tiles | 35.0 | 35.0 | 35.0 |
| RAMB36E1 / RAMB18E1 | 26 / 18 | 26 / 18 | 26 / 18 |
| DSP48 | 0 | 0 | 0 |
| Post-route WNS / TNS (ns) | -1.928 / -2695.407 | -0.318 / -35.420 | +0.001 / 0.000 |
| Post-route WHS / THS (ns) | not gated | not gated | +0.055 / 0.000 |
| Post-route failing endpoints | 4226 | 337 | 0 |

The final ten-case official-C regression passes keygen, encapsulation, valid
decapsulation, and all ten FO-reject mutation categories. Maxima are
5821/11377/18669/18669 cycles, below the 5850/12300/19200 gates. All 26
RAMB36E1 and 18 RAMB18E1 primitives remain block RAM. Synthesis, routing,
source provenance, DSP, BRAM, setup, and hold gates pass. The DRC gate reports
zero Error/Critical violations and zero warnings outside the explicit
`CFGBVS-1/CHECK-3/REQP-1839/REQP-1840/RTSTAT-10` allowlist. The +0.001 ns WNS
margin is real but narrow, so every later area change must rerun the full
implementation gate.
