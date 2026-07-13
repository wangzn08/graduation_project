# HQC 20k LUT Area-First Design

## Goal

Reduce `project_v1` post-synthesis utilization of `hqc_kem_top` below 20,000
Slice LUTs for `P=2`, keeping the public KEM interface, C-vector bit accuracy,
BRAM inference, and zero DSP usage. Area has priority over latency.

## Constraints

- Keep `hqc_kem_top`, its ports, modes, and vector formats unchanged.
- Keep the target device `xc7a200tfbg484-3` and prohibit DSP48 inference.
- Preserve C-generated KEM vector checks for keygen, encaps, and decaps.
- Use BRAM for retained vector/state storage where serial access permits it.
- Until the user supplies a tighter budget, each stage may grow to at most ten
  times its current cycle count: 168,700 keygen, 278,240 encaps, 472,220
  decaps cycles.

## Architecture

1. Replace the 128-way Reed-Muller Hadamard and peak tree with a single
   butterfly/compare datapath backed by BRAM or register state. One RM block
   is processed over multiple cycles, preserving output bytes exactly.
2. Replace the parallel Reed-Solomon syndrome/Berlekamp products with one
   state-selected GF(256) multiplier and a compact microcoded controller.
3. Fold Keccak from a full 25-lane round datapath into a 5-lane row engine.
   The state remains in BRAM/register lanes; theta, rho/pi, and chi execute
   across several micro-steps per permutation round.
4. Serialize sampler duplicate checks and support storage through BRAM-backed
   scratch arrays. Candidate acceptance order remains exact.
5. Retain the mirrored shared-vector BRAM implementation because it already
   removes bank mux logic without adding latency.

## Verification

For every module replacement, run the full ModelSim C-vector regression before
area synthesis. Record stage cycles, DSP primitive count, inferred BRAM/LUTRAM
usage, and hierarchical LUTs. Reject a change that changes output vectors,
infers DSP, or moves a retained large memory into LUTRAM/FFs.

The 20k target is accepted only after all module replacements are integrated
and post-synthesis reports confirm total LUTs below 20,000.
