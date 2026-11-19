# Share the GF(256) Nibble Table

The `l8earlygf` candidate changes just the shared RS GF product block
relative to `l8earlyfact`. Keep the 153-cycle handoff, factored quotient,
eight single-copy vector banks, codec schedule and external interface.

For polynomial basis modulo 0x11d, if T(a,n) is a product by a
four-bit value, the full product is:

`T(a,b[3:0]) XOR (x^4 * T(a,b[7:4]))`.

Use two read ports on the same 4096x8 table. Neither port needs an
input basis transform, unlike the pre-scaled address architecture.
Each output parity combines one low bit and at most four high bits
with constant coefficients, so it is expressible in one 6-input LUT.
This is a logical depth bound, not a timing or placement guarantee.
The lookup remains on the falling edge; the positive-edge interface,
rate of GF product issue, and all stages remain unchanged.

## Evidence

- ModelSim checked all 65536 products against independent carry-less
  multiply/reduce arithmetic, including the shared output immediately
  after the falling edge. The inverse and three older architectures
  also pass the existing check.
- The production candidate passes ten full C KEM cases and all ten
  FO mutations. Maximum cycles stay at 3086 / 5353 / 8226.
- Reproduce using the compact early-group and factored schedule flags
  plus `-SharedNibbleRom -RunTag l8earlygf`. The exhaustive command is
  `scripts/run_modelsim_gf_rom_final.ps1`.

At 8.25 ns and 8226 decapsulation cycles, the 7% AT goal permits up to
26010 total LUT with 28 BRAM tiles, but only 24314 with 30 tiles
(assuming the LUT/BRAM term dominates the documented FPGA proxy).
Therefore one block saved per active GF lane can be enough, but the
complete routed LUT count and valid clock determine acceptance.

## Observed Mapping And Alternative

The 4096-row sharing-only candidate retains four RAMB36 in the GF block:
Vivado already paired same-content ROMs across multipliers into TDP in
the original build. Thus this candidate has 30 whole-design tiles, not
28. It synthesizes to 26848 LUT / 15453 FF. At 8.00 ns it routes to
25662 LUT but fails setup at -0.240 ns (hold +0.059 ns). Reject it.

The `l8earlysplit` variant removes the top bit of operand A from the ROM
address. By bilinearity, the omitted term is A[7] times the product of
0x80 and B. Compute this linear correction into a falling-edge register
in parallel with the two ROM reads, then fold it into the same output
parity. Each final bit depends on at most six inputs. There is no new
cycle, clock domain or reduction in read-port count.

The 2048-row variant passes all 65536 products and all ten KEM/FO pairs.
It maps each of the four GF lanes to one RAMB18 instead of a RAMB36.
Whole synthesis is 27214 LUT / 15506 FF / 28 tiles, DSP0. Run with
`-SplitGfMsb -RunTag l8earlysplit` instead of the sharing-only switch.

The 8.25 ns OOC route has 26022 LUT / 15507 FF / 28 tiles, WNS/WHS
-0.152/+0.062 ns. The high ROM output to coefficient-cache write
half-cycle remains limiting, so reject it for AT despite genuine BRAM
savings. Both alternatives and their negative timing results are frozen
independently under `reports/identities/l8earlygf` and
`reports/identities/l8earlysplit`. Neither is enabled in the qualified
8.00 ns factored configuration or the default compact configuration.
