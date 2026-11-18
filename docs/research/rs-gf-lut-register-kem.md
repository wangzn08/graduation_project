# Falling-Edge LUT GF Product Experiment

The opt-in sixgf filelist uses the original six-lane KEM and replaces only
gf256_mul_rom_pair with gf256_mul_pair_lut_ff.sv. The existing gf256_mul
combinational field circuit computes before the falling edge; an 8-bit
register publishes the product at that edge. The old implementation uses
two 4096x8 low/high nibble ROMs and XORs their falling-edge read outputs.
No new GF parallelism, polynomial, decoder algorithm or cycle is introduced.

## Verification

- tb_gf256_pair_lut_ff.sv checks all 65536 input pairs against an independent
  shift/reduce reference with field polynomial 0x11d, after the falling edge.
- Ten complete unchanged C KEM cases and ten FO mutations pass.
- Worst-case keygen/encaps/decaps clocks remain 3463/6441/9691.
- Native and simulator active RTL hashes match, with inputs/C/vectors/logs
  frozen by archive_nonpow_kem.ps1 -Tag sixgf.

## Whole-KEM Synthesis

| AreaOptimized_high | LUT incl. LUTRAM | FF | BRAM36 tiles | DSP |
|---|---:|---:|---:|---:|
| Original six-lane ROM products | 22845 | 14450 | 27 | 0 |
| sixgf LUT products and FF output | 23516 | 14498 | 23 | 0 |

The codec alone changes from 3192 to 3418 LUT. Whole-KEM total, including
boundary-remapping differences, rises by 671 LUT and drops four BRAM tiles.
The explicit resource proxy decreases from 11435.25 to 10755 (-5.95%).
This is not a LUT-area win and does not meet the <=22000 LUT goal. It is
being routed under the user's AT-priority allowance because both BRAM and
the old half-cycle BRAM-output path change. No frequency/AT win is proven
by synthesis. The original eight-lane compact configuration remains default.

## Commands

Use run_modelsim_gf_pair_lut_ff.ps1 for the exhaustive leaf test, then
run_modelsim_multikem_sixgf.ps1 / synth_sixgf_kem.ps1 with the same full
feature flags as six lanes, RunTag sixgf. The mutually exclusive filelist
is modelsim_filelist_kem_sixgf.f; no clean_rtl or golden C is changed.
