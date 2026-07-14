# HQC v1 Low-Area Architecture Port

This execution tracks the approved v1/v2 area plan. Project v2 is an
architecture reference only; project v1 remains bit-exact to its current C
golden model and does not compile or copy v2 RTL.

## Gates

- Top `hqc_kem_top`, HQC-128, `P=2`, `xc7a200tfbg484-3`.
- ModelSim must pass keygen, encaps and decaps C-vector checks.
- AreaFirst ceilings: 168700 / 278240 / 472220 cycles.
- Post-synthesis Slice LUTs below 20000, DSP48 count zero.
- Large vector and accumulator stores remain in block RAM.

## Ordered Work

1. Freeze a fresh simulation and synthesis baseline and add report tooling.
2. Add Keccak/Sponge equivalence tests, then replace the wide state datapath
   with a current-standard sliced implementation.
3. Merge support1/support2 sampling into one serial engine and store indices in
   synchronous narrow RAM instead of wide flat buses.
4. Remove full vector-memory mirroring by serializing concurrent readers and
   using one owner-arbitrated packed BRAM copy.
5. Stream hash messages from descriptors and banks instead of constructing wide
   top-level vectors; reduce the top controller to resource micro-operations.
6. Compress remaining RS storage/control if the integrated total is still over
   budget, then run final synthesis, implementation and documentation gates.

## Fresh Baseline (2026-07-14)

- Cycles: keygen 16870, encaps 27824, decaps 108171.
- Slice LUTs 48863; FF 20255; RAMB36 18; RAMB18 2; DSP 0.
- Hierarchy LUTs: sponge 17660, sampler 9841, memory 10296, top-local 6318,
  codec 3266, sparse multiplier 1485.
