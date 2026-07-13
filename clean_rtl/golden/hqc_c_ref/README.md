# HQC C Reference

This directory is the copied HQC C reference implementation. The main KEM
entry points are in `src/common/kem.c` and `src/ref/hqc.c`:

- `crypto_kem_keypair`
- `crypto_kem_enc`
- `crypto_kem_dec`

The reference is used as an algorithm golden model and as the source for
future vector generation. It is not a DPI checker and is not compiled by the
ModelSim runner in `../sim/`.
