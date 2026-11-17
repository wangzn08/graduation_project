# Rank-budget scheduling screen

2026-11-17. Candidate hardware schedule, NOT implemented or port-checked.

The current basis kernel scans four coefficient banks over t+1 positions
and then evaluates both rows over the same positions. This conservatively
treats both rows as degree t, although their weighted ranks provide a
stronger aggregate bound.

Using unshifted ranks rho0 (even) and rho1 (odd), define d0=rho0/2 and
d1=(rho1+1)/2. Both Q/E components in row r have degree <=dr, and before
point t, d0+d1=t. A pivot increases only its own bound by one.

There are two scheduling cases:

1. Both discrepancies nonzero: the lower-rank row pivots, hence dp<=do.
   Update only dp+1 positions. Then evaluate the two rows at independently
   addressed coefficient positions, up to max(dp+1,do). The arithmetic body
   length is dp+1+max(dp+1,do)<=t+2.
2. The other discrepancy is zero: the cross-row ratio is zero. Leave the
   other row unchanged. Use two GF units to update the pivot and two to
   Horner-evaluate the previous retiring coefficient. After a drain,
   evaluate the unchanged row. Body length dp+2+do=t+2.

The second case is essential: simply truncating both rows at t/2 is wrong.
The checked corpus contains pivot degree 29, not just balanced rows.

The screen checks the degree bounds, rank sum and two-case body inequality
on all 147000 point updates in the 4900-word corpus: 29286 zero ratios and
117714 nonzero ratios. Original bounded decisions and successful messages
still pass. It hypothesizes a padded public service of t+10 including eight
control/read/drain clocks, yielding a 292-clock solve tail and eight queued
symbols at input gap 16. These are NOT RTL measurements. The independent
address generators, synchronous read masks, writeback, zero-ratio Horner
feedback and fixed deadline must be implemented and verified before using
that calendar in any performance comparison.

Required memory structure: four private SDP coefficient banks, row-local
read addresses, masked zeros above rank bounds, no bank copies and no
wide coefficient bus. Preserve exactly four shared GF products and one
inverse. Retain the verified original kernel and 5831-LUT / 1598-clock
complete-codec snapshot until the candidate passes coefficient-by-
coefficient and complete-codec regressions plus physical gates.

This uses known WB/weak-Popov degree properties. Possible research value
would be in a proved fixed-deadline, bank-realizable schedule and measured
complete-codec improvement; neither algorithm novelty nor a strong final
performance claim has been established.
