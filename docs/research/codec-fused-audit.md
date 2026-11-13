# Complete RS/RM codec fusion audit and prototype

## Decision

The first complete-codec fusion prototype is functionally promising but
FAILS the research target. Keep FUSED_DECODE=0 by default. It is not
integrated into production KEM and is not a paper contribution claim.
This experiment changes neither partial decoding nor erasure decisions:
all RM transform results and all existing RS correction steps remain.

## Matched experiment, 2026-11-13

Vivado 2022.2, xc7a200tfbg484-3, OOC synthesis, 8 ns reporting clock,
MAX_DSP=0. Same fast32/full-FHT/stream-peak RM and pair-denominator,
compact, active-span RS configuration on both sides. Actual XPM RAM
models are used in simulation, not a combinational memory shortcut.

| Metric | Existing sequence | Fused experiment |
|---|---:|---:|
| Maximum complete codec decode cycles, test suite | 2310 | 2073 |
| Encode cycles, same suite | 378 | 378 |
| Consecutive RM-result interval, supplied input | 20 | 16 |
| Last RM result to first decoded output valid | 1384 | 1326 |
| Total synthesized LUT (including LUTRAM) | 6480 | 6476 |
| FF | 3797 | 3933 |
| RAMB36 / RAMB18 | 4 / 0 | 4 / 0 |
| DSP | 0 | 0 |
| LUTRAM | 16 | 16 |
| Post-synthesis WNS at 8 ns | +0.777 ns | +0.777 ns |

Latency improves 10.26%, not 30%. LUT differences of four cells are
effectively neutral, not an area improvement claim. LUT-cycle product
improves about 10.3%, far below the intended architectural advance.
There is no post-route frequency signoff or full-KEM speedup claim.
Timing is only synthesis estimation without physical clock placement
or board I/O constraints. Both syntheses have 312 warnings, zero
critical warnings/errors; DSP and latch primitive gates pass. Existing
width-trimming warnings are not a clean-warning claim.

Hierarchical synthesis is flattened/rebuilt: unchanged RM source maps
to 2743 vs 2631 LUT; RS maps to 3704 vs 3829. Do not attribute this
cross-boundary mapping variation to a new RM arithmetic algorithm.

## Actual sequence and memory audit

Existing path:

1. Accept three 128-bit copies of one RM codeword.
2. Stop accepting input, run the complete RM transform and decision.
3. Write one byte into the 3x128-bit RS assembly buffer.
4. Repeat for all 46 symbols.
5. Start RS, clear its workspace, load three packed words.
6. Scan 46 codeword symbols to construct the 30 syndromes.
7. Run BM, Chien, error evaluator, magnitudes, correction and checking.

Fused path:

1. Start/clear RS at decode entry, hiding initialization under RM work.
2. Use one 3x128-bit staging buffer. Once RM has sampled a block, refill
   the same buffer with the next block while the transform is running.
   No second full-codeword buffer or multi-read memory copy is added.
3. On each completed RM decision, send its byte directly to RS and
   update 30 syndromes using constant linear maps.
4. After byte 46, scale the syndromes once and enter unchanged BM.
5. Keep the existing complete correction/check/output sequence.

The codec's external 128-bit protocol remains unchanged. The optional
RS internal SYMBOL_STREAM mode uses low byte/keep=1, exactly 46
ascending symbols; its encode interface is unchanged. The parameter
defaults off, so existing direct RS users retain their packed protocol.
Prefetching uses only three word slots with a 2-bit selector. No
thousands-bit vector selector or new global mux is introduced.

For alpha_j=alpha^(j+1), ascending symbols c_0,...,c_45 update

    T_{i+1} = alpha_j^-1 * T_i + c_i,  T_0=0.
    alpha_j^45 * T_46 = sum_{i=0}^45 c_i * alpha_j^i.

Thus the final syndrome equals the original reverse Horner scan for
every 46-byte input, not only valid codewords. Codeword shift loading
restores c_0,...,c_45 in the same order. Subsequent RS arithmetic is
unchanged, including its existing uncorrectable-payload behavior.
This algebra supports equivalence; tests are not a formal all-input
certificate for the RTL implementation.

The 237-cycle saving in the matched run decomposes into 45*4=180
cycles of smaller RM gaps, 58 cycles after the last RM result, minus
one initial extra staging cycle. RM butterfly arithmetic is unchanged.

## Remaining bottleneck: measured, not inferred from module names

Over the 100 measured decode cases, VECTOR_RUN occupies 72900 cycles,
or 729 per case. Its exact operation breakdown is:

| Operation | Cycles per case |
|---|---:|
| BM coefficient update | 251 |
| BM discrepancy dot products | 234 |
| Error-evaluator copy | 10 |
| Error-evaluator dot products | 84 |
| Numerator evaluation | 150 |

Other notable fixed state occupancies: BM ratio/control 30, discrepancy
load/store 29+29; Chien eval/reduce/store 46+46+46; denominator pairs
105; magnitude scale 15; final syndrome scan 46. VECTOR_RUN includes
pipeline fill/drain, not just useful GF operations. It is shared across
several algorithms, so calling all 729 cycles "BM" would be incorrect.

Last-RM-to-valid latency is 1326/2073=64.0% of the measured fused total.
This ratio is an exposed suffix, not proof that every RS cycle is
unoverlappable. BM update+dot vector states alone take 485 cycles.
RS workspace control still costs about 820 LUT under u_coeff, despite
only 2x8x128 bits of logical workspace mapped to four RAMB36. Its byte
write/field steering warrants a separate structural audit; forcing
more tiny arrays into BRAM is not automatically a LUT optimization.

The wrapper-only optimization is rejected as the main research route.
A further 30%-from-original target requires <=1617 complete cycles;
at least 456 more cycles must disappear from this 2073-cycle version.
Use this constraint before choosing another RS architecture. Do not
assume module-boundary overlap alone can deliver it. Existing Gao
models are only models and do not yet reproduce failure payloads;
they cannot replace the RS RTL without closing that compatibility gap.

## Verification

Matched baseline and fused fast32 configurations each pass 100 encode
and 100 C-vector decode cases. Both also pass randomized 0..25-cycle
input gaps with output backpressure: maximum decode cycles 3773 vs
3568 under that stimulus. These stimulus-inclusive maxima are not
core latency figures. A fused folded-RM configuration also passes.
These are repeat runs on the same vector set, not 500 independent
random sets or a cryptographic failure-rate experiment.

Each run additionally aborts/reset-recovers during RM work and after
the final input block, followed by a known successful decode. Direct
independent GF multiplication checks all 30 syndromes at BM entry,
and all 46 loaded bytes against the observed RM result stream. The
test asserts that RS is ready for every forwarded RM result. Existing
full decoded payload/uncorrectable/output-stability checks remain.
No production KEM or FO regression was performed in this experiment.

## Reproduce and files

From the research worktree:

    ./project_v1/scripts/run_modelsim_codec_fast.ps1 -RmUnfold -RmStreamPeak -RmPeakLanes 32 -RsPairDen -RsCompact -VendorRam -RsActiveSpan
    ./project_v1/scripts/run_modelsim_codec_fast.ps1 -RmUnfold -RmStreamPeak -RmPeakLanes 32 -RsPairDen -RsCompact -VendorRam -RsActiveSpan -FusedDecode

Append -InputStalls for the protocol stress test. Remove the three RM
options for the folded-RM experiment. Abort/recovery and syndrome
checks run automatically.

    E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_fused.tcl
    python tools/report_codec_fused.py

The new Tcl runs both configurations with identical settings and
generates hierarchy/RAM/timing reports plus checkpoints under
project_v1/reports/codec_fused/fused_0 and fused_1. The Python script
combines matched logs/reports into comparison.json and explicitly
records target_pass=false. Neither tool silently promotes defaults.
