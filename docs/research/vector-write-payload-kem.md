# Shared Vector Write Payload Experiments

These opt-in six-lane experiments target the long write-data qualification
path observed in quadready. Neither changes algorithms, C vectors, public
ports, valid arbitration or active-operation clocks. They are independent
of sixgf and the earlier host-output-only producer-local experiment.

## Producer-Selected Shared Payload

sixpayload uses hqc_kem_seq_payload.sv instead of the original sequencer.
The original priority chain still determines memory owner, slot, address,
write/read enables and prepare signals. A separate producer-state selector
forms the 128-bit write payload without hash-read credit/ready conditions.
It handles ciphertext/key preload, hash output, dense/scattered support,
encoder output and vector XOR. The original payload expression is retained
only as a simulation reference and asserts equality on every valid write.
This is a shared-vector-write change, not just the packed host result mux.

Ten complete C KEM cases and ten FO mutations pass with the payload
assertion enabled. Max KG/EC/DC clocks remain 3463/6441/9691. Whole native
synthesis is 23674 LUT / 14464 FF / 27 BRAM tiles / DSP0, 829 LUT above
the original six-lane 22845. It fails the area-reduction screen and is not
promoted. There is no routed frequency or AT claim for this variant.

Reproduction uses modelsim_filelist_kem_sixpayload.f and the independent
run_modelsim_multikem_sixpayload.ps1 / synth_sixpayload_kem.ps1/.tcl wrappers.
Identity is frozen under reports/identities/sixpayload.

## Unconditional Payload Pipeline Sampling

sixuncond uses the original sequencer and nonpower-of-two filelist, replacing
only hqc_vec128_sdp_bridge_nonpow with the *_uncond source alternative.
The core and fast payload flops capture every eligible clock/phase rather
than checking scalar_we / we_core_q. Aligned write-valid still exclusively
controls RAM commits, and invalid payload values remain unobservable.

Ten complete C KEM/FO cases pass at unchanged six-lane cycles. Native
synthesis is exactly 22845 LUT / 14450 FF / 27 tiles / DSP0, equal to the
original six-lane resource totals and matching the main hierarchy counts.
Native design checksums differ, so matching resource counts are not proof
of an identical mapped netlist. It provides no measured area gain and is
not promoted or routed in this screen; no frequency/AT gain is claimed.

Reproduction uses run_modelsim_multikem_sixuncond.ps1 and
synth_sixuncond_kem.ps1/.tcl. The wrappers load the uncond memory alternative
alongside modelsim_filelist_kem_nonpow.f. Identity is frozen under
reports/identities/sixuncond. The original dirty sequencer remains untouched.
