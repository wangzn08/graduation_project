# Direct-form narrow-bank recovery screen

2026-11-17. Checked software/port calendar, not an RTL or area result.

The accepted ranked online codec is 1278 clocks / 6044 LUT. The actual
four-GF Gao control is 1577 clocks / 5372 LUT at the common 125 MHz OOC
clock. The next candidate must meet <=1340 clocks and <=5372 routed LUT.
This experiment targets the online recovery backend rather than adding
GF units or changing the bounded decoder contract.

## Exact Recurrence

Let B=A*Q', d=deg(E), and F=(A*Q')/E. Compute all 31 B coefficients once,
then evaluate quotient coefficients in descending order:

    F[p] = (B[p+d] XOR sum(j>p, E[p+d-j]*F[j])) / E[d].

After all sixteen quotient coefficients, check the d low coefficients of
B XOR E*F and reject any nonzero B coefficient above d+15. Check all
fifteen potential low positions on a public schedule, masking only the
decision when k>=d. E=0 and oversized Q'/E remain explicit failures.
Output evaluates F at the sixteen systematic points, adds the stored
anchor values and applies the existing GRS weights. This is ordinary exact
polynomial division in a direct-form hardware organization, not a new
decoding algorithm.

## Proposed Memory Organization

- Four private 4x8 banks each for Q', E and F, with one synchronous read
  and one write per bank. No array reset or read-port replicas.
- Four tiny constant A banks with one read each; a single 32x8 SDP B RAM
  replaces the four-bank read-modify-write remainder workspace.
- Bind GF lanes to physical Q/F bank numbers. XOR reduction is commutative,
  so logical terms can be permuted without routing both operands through
  a full data crossbar. Only the corresponding narrow A/E bank rotation
  remains; no full-polynomial dynamic selector is permitted.
- Capture same-edge F writes into an explicit byte forwarding register
  when the next coefficient's first read requests the just-written byte.

The checked calendar has 76 numerator dot jobs, 36 quotient dot jobs,
16 factor jobs, 36 low-certificate dot jobs and 64 output jobs. All use
the same four GF units; one inverse is overlapped with numerator startup.
The 16-byte load, synchronous snapshots/drain and output initialization
bring the modeled recovery calendar to 249 clocks. This is NOT a measured
complete-codec cycle count or a guarantee of 125 MHz.

## Evidence

4900 exact-recurrence cases match the original recovery decisions and all
sixteen message bytes, including explicit zero failure payloads. The port
calendar also matches all 4900, always at 249 clocks and sixteen F bypasses.
It checks one read/write per physical bank, B RAM read-first collisions,
initialized reads, one inverse and at most four products per clock.

Twelve negative tests deliberately violate cache/ROM/anchor ports,
initialization, B write/read ownership, F forwarding and arithmetic budgets.
All are rejected. A positive bypass test checks the forwarded byte and
its subsequent committed RAM value. Output metadata and anchor reads
are modeled in four private banks and captured before use.

```powershell
./project_v1/scripts/run_rs_gao_model.ps1 -DirectSchedule
```

Next: implement an opt-in hqc_wb_direct_recover, compare it against all
4900 coefficient cases and the complete codec, then synthesize and route.
249 clocks and the proposed memory savings must not be reported as actual
RTL area/performance before those gates. Keep the accepted original
recovery available throughout the experiment.
