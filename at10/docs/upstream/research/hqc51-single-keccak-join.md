# Single-round Keccak join experiment

The fixed join is local to the H/Y window, not a bound on seed-based Decaps.
Keep the parent KEM unchanged until the shared datapath handles every main
sponge domain as well as this two-seed expansion. The prototype assumes
both seed registers remain stable through their four load beats and that
the vector store accepts one registered H word without backpressure.

| Experiment | Gate | Outcome |
| --- | --- | --- |
| Cycle and byte model | H write within 472 cycles, canonical public key, preserve secret stream | 470 modeled with no snapshot gap; 487 with one gap per public block. |
| Independent controlled RTL | Same H edge for every frame; compare 139 H words and five secret rate blocks with independent SHAKE; include backpressure, refill, reset | 102 frames pass. H valid on age 468 and written at edge 469. Secret stream resumes from block three, including after both prefix slots fill. |
| Physical check | Count core, parked state, secret FIFO, H packer and controls; check internal 175 MHz setup/hold, not board I/O | 4271 LUT, 4528 FF, zero BRAM/DSP at synthesis. Use the route reports for routed figures. |
| Integration gate | All main SHAKE/SHA3 operations on the same round path; actual sampler byte cursor and vector RAM handshakes; baseline/candidate KEM time and area at matched closed frequency | Not established by this isolated engine. No second active main sponge may be left uncharged. |

The 136-byte rate block alternates the phase of 128-bit H words: bank the
last eight bytes of an even block and pair them with the first eight of the
next block. The final five bits get their own zero-extended word. The secret
queue holds two rate blocks in independently released slots. Capture the final
round output into the shifter while writing the same permutation output back
to the active state; park the second secret state before loading the H seed.
New transactions invalidate slot ownership; this is not a physical erasure
or leakage guarantee. Secret backpressure cannot delay H in this probe.

Run from the worktree root:

    python -B project_v1/scripts/screen_hqc51_keccak_join.py
    python -B project_v1/scripts/run_join_probe.py

From project_v1:

    vivado -mode batch -source scripts/synth_join_probe.tcl -tclargs core route

Reports: reports/thesis_v51/join_core. ModelSim uses the behavioral Keccak
round; Vivado uses the vendor round implementation. Five raw rate blocks
are verified, not a complete KEM or a post-route simulation.

## Whole-KEM integration

The optional SharedJoin build shares the primary Sponge state and its
round instance. A 1600-bit parked state survives the public expansion;
the 1088-bit output buffer drains concurrently with later rounds.
The default build is unchanged. Reproduce the ModelSim check with:

    ./project_v1/scripts/run_modelsim_hqc51_keygen.ps1 -Ablation joint_early_r2_mul -PairH -DirectWord -EarlyFold -QueryFold -DirectX -S1Lookahead -CommitOverlap -PublicRelease -SharedJoin -Decaps -Cases 2

Both seed-interface cases matched for valid and rejected ciphertexts,
with public release at 8000 clocks and zero simulation errors.
This is not a bound over all seeds. The join owns the secret stream
until stop; the idle state of the normal sponge controller is not an
indication that a stop is illegal.

Initial integrated synthesis (before the final handshake correction):
34870 LUT, 22487 FF, 23 RAMB36 + 2 RAMB18, zero DSP. The Sponge accounts
for 9102 LUT: 3611 in the round, 4687 in the joiner, 804 at the parent.
The separate historical registered-replay synthesis reported 36538 LUT,
21198 FF and 24 BRAM tiles. At unchanged clocks and frequency the nominal
area proxy falls only 2.93%; the clock constraints are not matched and
neither estimate establishes a routed AT improvement. Candidate reports:
project_v1/reports/thesis_v51/vivado_shared_join/.
