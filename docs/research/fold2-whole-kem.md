# Two Physical Funnels In The Complete Eight-Lane KEM

## Scope

This opt-in experiment retains eight logical multiplier lanes and eight
canonical vector BRAM banks. It does not implement a three/six-lane design,
change HQC parameters, replace the C reference or duplicate the polynomial.
The default source list remains unchanged.

The committed local-control folded funnel is integrated into the existing
eight-lane multiplier. Two physical pipelines each process four fixed
logical slots at 4x the core clock. A shared MMCM provides the existing
2x memory clock, the new 4x funnel clock and a phased 1x return clock.
No asynchronous-clock false paths or multicycle exceptions are introduced.

## Functional Evidence

The multiplier retirement lead increases by three core clocks per index
group. The small retirement windows remain sixteen entries deep; all
ownership, late-contribution and retirement-tag assertions remain enabled.
Simulation also compares every valid folded address/data contribution
against the original funnel result delayed exactly three clocks.

The official unchanged C polynomial checker passes all 120 products.
Reset/abort, all fine shifts, tail/wrap, partial groups and random products
are included. Exact weight-66/75 service times are 1471/1634 clocks,
versus 1444/1604 for the original eight-lane implementation.

Ten full C KEM cases and ten distinct FO mutations pass. Ten-case maxima:

| Configuration | Keygen | Encaps | Decaps |
|---|---:|---:|---:|
| Original eight-lane compact | 3142 | 5479 | 8408 |
| Fold2 integration | 3169 | 5539 | 8495 |
| Increase | 27 | 60 | 87 |

These deltas match one weight-66 product, two weight-75 products and
their combined services respectively. Golden vectors are not modified.

## Native Whole-Design Synthesis

Both rows use AreaOptimized_high and the same complete HQC feature set.

| Configuration | Total LUT | FF | BRAM36 tiles | DSP |
|---|---:|---:|---:|---:|
| Original eight-lane compact | 25835 | 15446 | 31 | 0 |
| Fold2 integration | 24081 | 22171 | 31 | 0 |

The decrease is 1754 total LUT (6.79%), with 6725 additional FF (43.54%).
This does not meet the 22000-LUT goal. There are zero synthesis critical
warnings, DSP primitives or latches. Counts include LUTRAM and SRLs.

The multiplier hierarchy is 8143 LUT / 9206 FF / two RAMB36. Its folded
helper is attributed 4074 LUT / 6741 FF, unlike the 1699-LUT isolated
routed leaf. Cross-boundary synthesis effects must be examined before
attributing this difference to any particular hardware structure.
The isolated 59.27% helper LUT reduction is NOT a whole-KEM reduction.

## Physical Status

The first whole-design 8ns OOC route is in progress. There is no whole-KEM
125MHz or area-time improvement claim until setup and hold pass on the
actual integrated checkpoint. The previously selected routed eight-lane
compact point remains the accepted AT baseline.

Source hashes, full synthesis reports/checkpoint, ten-case logs/vectors,
official C inputs and the multiplier evidence are bound by
`scripts/archive_nonpow_kem.ps1 -Tag fold2` under
`project_v1/reports/identities/fold2`. This archive explicitly records
post-synthesis-only status until a legal routed point is selected.

## Reproduction

Use `run_modelsim_sparse_mul_fold2.ps1` with Window, SharedFunnel,
ReadAhead, FastStage, SdpOperand, VendorRam and RandomCases=100.

Use `run_modelsim_multikem_fold2.ps1` / `synth_fold2_kem.ps1` with the
same full feature switches as the compact baseline: Window, RangePipeline,
FoPipeline, SharedFunnel, RsConst, VectorPipeline, Bitmap, ResidentProduct,
DirectResidual, PackResults, SdpVectors, StreamFoV, ResidualQueue,
HostWritePipe, DenseSupport, FoldDenseError, BitmapLookahead, DecHOverlap.
Simulation additionally uses VendorRam, Cases=10, RunTag=fold2;
synthesis uses AreaOptimized, RunTag=fold2.
