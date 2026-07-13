# Golden Models

`hqc_c_ref/` contains the C reference implementation for HQC. It is the
algorithm-level reference for checking RTL behavior and regenerating test
vectors. It is not part of the ModelSim RTL compile flow.

The current RTL testbenches consume the checked-in `.mem` files in
`../tb/vectors/`.
