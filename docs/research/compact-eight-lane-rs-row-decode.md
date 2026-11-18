# Eight-Lane RS Recovery Row Decode

This experiment keeps the compact eight-lane multiplier, memory system,
external interface and C reference. The acceptance target is whole-design
8.00 ns OOC setup/hold, no increase in any of the three maximum KEM cycle
counts, and lower routed area-time than the archived compact reference.

The archived limiting path starts at the quotient schedule ROM and ends
at a coefficient-cache falling-edge register. The original bank uses
binary address selection followed by a four-entry lookup. The candidate
decodes each request directly into four local row enables and ORs the
enabled row data. Writes, Q/F forwarding, the falling-edge capture,
and all issue/consume edges remain unchanged. This can trade small
register banks for a shorter path; neither area nor clock improvement
is inferred from the RTL.

The default remains unchanged. Use the compact baseline feature switches
plus `-RecoveryRowDecode -RunTag rsrow8fix` on both
`run_modelsim_multikem_compact.ps1` and `synth_compact_kem.ps1`.
The regression checks that the candidate was actually instantiated.
For every falling edge it compares the complete selector with the
original enabled address, and compares the selected data on each read.
The first active test detected a remainder E-bank address slice off by
two bits; that launch is not candidate evidence.

The current working sequencer differs in hash from the archived baseline
sequencer. Historical results remain the reference target, not proof
that any resource or timing delta came exclusively from this change.

## Result

The corrected candidate passed ten full C KEM cases, all ten FO mutations,
and all falling-edge selector/data assertions. Maximum keygen, encaps and
decaps cycles stayed at 3142 / 5479 / 8408. The active simulation and
synthesis RTL manifests match.

Synthesis: 27309 LUT, 15739 FF, 31 BRAM36 tiles, zero DSP and latches,
zero critical synthesis warnings. The recovery block uses 742 LUT / 788 FF
versus 634 / 532 in the archived baseline synthesis.

The single 8.00 ns OOC route under `route_rsrow8` finished at 26422 LUT,
15759 FF and 31 tiles. Setup failed: WNS -0.123 ns, TNS -0.204 ns across
five endpoints. Hold passed: WHS +0.060 ns, THS 0. The archived first-route
8.00 ns control had WNS -0.166 ns. The same quotient schedule ROM to
E-cache half-cycle path still limits setup; the 43 ps WNS difference does
not prove a speed or AT win. No frequency sweep or timing exceptions
were used. Keep the archived 8.25 ns compact design as the reference.

For the next candidate, investigate issuing the quotient cache request
earlier across the schedule boundary while preserving the factor
forwarding and the existing cycle count, rather than changing the
four-entry read mux again.
