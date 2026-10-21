# Preserved opt-in overlap experiment

This checkpoint preserves the previously interrupted `HQC_HASH_MUL_OVERLAP`
experiment without selecting it as the accepted physical baseline. The working
tree already contained these changes when the bitmap stage began. The macro
defaults off. The combined read-only owner serves hash requests on Port A and
multiplier requests on Port B; it does not add vector copies.

The old candidate has 100-seed functional PASS logs with maximum decapsulation
12871 cycles. The matched rerun and route reports did not finish before the
interruption. No routed clock, area reduction, or completed acceptance gate is
claimed for this enabled configuration. It still needs both join-order coverage
and final matched implementation reports.

The E1 bitmap experiment explicitly uses HASH_MUL_OVERLAP=0 for reference and
candidate. Its complete paired regressions therefore do not qualify the enabled
overlap branch. Preserve this distinction when combining future experiments.
