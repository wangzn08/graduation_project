# C-exact FastRange sampling experiment

## Scope

This candidate changes SUPPORT2 candidate arithmetic only. It preserves
`i + ((uint64_t)random_word * (17669 - i) >> 32)`, candidate order,
reverse duplicate repair and SHAKE consumption. SUPPORT1 is unchanged.
The production default remains `RANGE_PIPELINE=0`; v2 is not a golden model.

`hqc_fast_range_const.sv` uses three registered stages with initiation
interval one. Constant multiplication uses
`17669 = 2^14 + 2^10 + 2^8 + 2^2 + 1`; the index product is split into
4-bit and 3-bit terms. A full-width subtraction retains the low-word borrow.
This algebraic identity is not claimed as a new sampling algorithm.

## Results

All synthesis comparisons below use Vivado 2022.2, xc7a200tfbg484-3,
out-of-context synthesis and the same 6.667 ns clock constraint. These are
not routed frequency guarantees.

| Measurement | Original | Candidate |
| --- | ---: | ---: |
| Sampler standalone Total LUT | 1,945 | 1,509 |
| Sampler standalone FF | 343 | 498 |
| Sampler standalone RAMB18 | 14 | 14 |
| Sampler SUPPORT2 maximum cycles, 300 seeds | 782 | 726 |
| SUPPORT1 maximum cycles, 300 seeds | 1,110 | 1,110 |
| Whole KEM Total LUT, window variant | 41,571 | 41,985 |

The whole-design candidate includes a sampler hierarchy-preservation trial.
Before that trial it used 41,907 LUT. Neither beats the window-only design
in whole-design LUT. Therefore the module-level 22.4% reduction must not be
reported as a whole-chip reduction, and this stage is not promoted by the
strict whole-design area gate. It remains an explicit experimental option.

The arithmetic module alone uses 401 LUT / 263 FF / zero DSP, with
post-synthesis WNS +2.980 ns. The 14 BRAM18 support-list replicas remain;
this experiment does not implement the planned bitmap or metadata scheduler.

## Verification

- 10,000 official-parameter C arithmetic cases pass, including all indices
  0..74 with boundary random words, random cases, bubbles and reset cancellation.
- 300 sampler seeds pass index-order and byte-consumption comparison.
- Window plus FastRange passes 100 complete KEM cases and 100 FO reject cases.
- Paired first-10-seed maximum cycles change from window-only
  4763/8580/14817 to 4763/8367/14604 (keygen/encaps/decaps).
- Candidate 100-seed maxima are 4777/8367/14608; they are not a paired
  comparison against the baseline's 10-seed maxima.
- DSP remains zero. The frozen official C algorithm has not been modified.

## Reproduction

Run scripts from the isolated worktree, not the main project directory:

```powershell
./project_v1/scripts/run_modelsim_fast_range_const.ps1
./project_v1/scripts/run_modelsim_sampler_fast.ps1 -RangePipeline
./project_v1/scripts/run_modelsim_multikem.ps1 -Window -RangePipeline -Cases 100
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline
```

Reports are under `project_v1/reports/l8_window/kem_window_range` and
`project_v1/reports/modelsim/l8_window_range`. Later FO-pipeline experiments
have their own suffix and must not be mixed with these measurements.
