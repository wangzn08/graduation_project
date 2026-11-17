# Complete independent online RS functional baseline

2026-11-17. This is a bounded-decoder experiment, not a production replacement.

Implemented hqc_rs_online: anchor conversion, 16-byte elastic FIFO, online
two-row solve, selected-row load, A*Q' reconstruction, exact quotient,
remainder check and systematic output. There are exactly four shared GF
products and one inverse in the top-level RTL; all sub-stages use external
arithmetic interfaces. No golden C or production KEM filelist is modified.

The first recovery version uses a deliberately conservative fixed division
schedule (read, factor, clear, grouped update and write drain). It establishes
an end-to-end correctness control before implementing the checked pipelined
quotient. ModelSim: 128 selected received words from the 4900-case C/Gao
corpus pass all 16 output bytes and bounded status. This includes high-weight,
arbitrary and near-alternate-codeword cases. Invalid output is the explicitly
specified bounded-model zero placeholder; it is NOT the C decoder's arbitrary
failure payload, and cannot be used in production without resolving that gap.

Measured last-input-to-output-valid suffix: 1043 clocks at input gap 16,
identical over the first 64 data cases. The maximum under the separate burst/
random-gap stimulus is 1233 and is not a core deadline comparison. Seven
output-stall clocks preserve the complete output/status. Reset/abort is
tested during anchor processing and during recovery. No full-KEM regression
or DFR claim is made.

Intermediate frontend checks compare every coefficient of both basis rows,
the selected row and all anchor values against independent C exports over
128 frames. Its gap-16 tail is 614 clocks (model 612). The 16-entry FIFO
also passes burst backpressure; the burst trace reaches capacity 16 without
overflow. Standalone anchor conversion is 11 clocks per input over 2048
symbols; all 3840 rotated reads and padding checks pass.

The frontend's 18:11 synthesis snapshot uses 997 LUT (64 LUTRAM), 447 FF,
one RAMB18 and zero DSP, including four GF products. It predates the extra
external-arithmetic top-level ports and is not a synthesis result for the
complete decoder. Unifying anchor RAM/ROM read expressions changed its
earlier 1218-LUT/735-FF result into this inferred-memory result. Its arrays
are intentionally tiny distributed RAM and a single block constant ROM.

Reproduce:

    ./project_v1/scripts/run_modelsim_rs_online.ps1

The runner regenerates constants and 128 selected vectors from the checked
C/Gao corpus, runs anchor and frontend checks, then the complete RS test.
Expected output/status and intermediate basis files are generated, not
manually edited. The default no-export C runs remain unchanged. ROM/vector
outputs live under reports/wb_anchor_vectors and are ignored by Git.

Next iteration: replace conservative quotient with the four-cycle padded
slots and explicit per-bank writeback bypass, retaining this implementation
as the functional control. Compare all degree cases 0..15 and fail behavior.
