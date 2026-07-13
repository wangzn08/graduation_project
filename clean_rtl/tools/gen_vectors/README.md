# Vector Generation

`generate_vectors.ps1` builds the HQC-1 C reference and emits `.mem` vectors
directly into `tb/vectors/`. Generated executables live briefly in the ignored
`build/` directory.

Run unified KEM vector generation and a ModelSim regression:

```powershell
cd E:\code\hqc_vivado\clean_rtl
.\tools\gen_vectors\generate_vectors.ps1 -Target kem -RunModelSim
```

Other targets include `sparse_mul`, `pke`, `code`, `hash`, `keccak`, `sha3`,
`xof`, `sampler`, `sample2`, `sample3`, `rs`, `rs_decode`, `rm`,
`pke_decrypt`, and `all`.

`kgs.mem` belongs to unified KEM keygen. The standalone PKE keygen generator
writes `kgs_pke.mem`, preventing an all-vector generation run from overwriting
the KEM golden result.
