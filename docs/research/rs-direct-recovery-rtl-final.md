# Direct-Form RS/RM Codec Acceptance

2026-11-17. Worktree: E:/code/hqc_vivado/.worktrees/hqc128-paper-beating,
branch codex/hqc-consumer-resident. Independent HQC-128 bounded codec;
not a production KEM replacement or a new decoding-algorithm claim.

## Accepted Results

Both configurations use the same RM decoder, dedicated encoder, 128-bit
streaming wrapper, fixtures, deterministic backpressure and start/done
measurement boundary. Each owns exactly four shared GF(256) multipliers
and one inverse. Device: xc7a200tfbg484-3; Vivado 2022.2; 8 ns OOC clock.

| Complete codec | Offline Gao control | Ranked + direct recovery |
| --- | ---: | ---: |
| Encode test clocks | 326 | 326 |
| Decode test clocks | 1577 | 1293 |
| Decode test latency at 125 MHz | 12.616 us | 10.344 us |
| Routed LUT including LUTRAM | 5372 | 4861 |
| LUTRAM subset | 94 | 132 |
| FF | 3392 | 3312 |
| RAMB36 / RAMB18 | 1 / 1 | 0 / 1 |
| DSP / latch primitives | 0 / 0 | 0 / 0 |
| WNS / TNS | +0.109 ns / 0 | +0.401 ns / 0 |
| WHS / THS | +0.123 ns / 0 | +0.062 ns / 0 |
| Fully routed nets / routing errors | 7115 / 0 | 6633 / 0 |

Latency decreases 18.01%, LUT decreases 9.51%, and the LUT-time product
decreases 25.81%. BRAM usage is 0.5 versus 1.5 tiles. This satisfies the
combined target of >=15% lower measured latency without increased LUT,
as well as the initial <=1600-clock / <=6480-LUT / zero-DSP milestone.

The previous ranked recovery measured 1278 clocks / 6044 LUT. Direct
recovery adds 15 clocks but removes 1183 routed LUT, a 19.57% area saving
against that version. No full-HQC keygen/encaps/decaps speedup is claimed.

## Hardware Changes

1. Keep the previously verified rank-budget online solve and anchor FIFO.
2. Store Q', E and F in twelve private 4x8 synchronous SDP banks. Store
   the 31 numerator coefficients in one 32x8 sequential SDP memory.
3. Form A*Q' as 76 dot jobs. Recover sixteen quotient coefficients with
   36 feedback dot jobs and sixteen single-product factor jobs. Check
   fifteen low-certificate positions with 36 public dot jobs.
4. Bind GF lanes to physical Q/F bank numbers. Commutative XOR reduction
   permits term permutation, removing unnecessary operand/result routing.
   Remaining A/E selection is byte-wide four-bank rotation, not a wide
   polynomial selector or replicated read memory.
5. Prefetch the next coefficient while writing F. Every F write has one
   same-address read, protected by an explicit byte forwarding register.
   Q/E banks are read-only after load and have no forwarding hardware.
6. Compute E top-row/valid metadata once after loading its degree. Quotient
   accesses use narrow bank/row arithmetic instead of a general modular
   address expression involving both polynomial position and degree.

All arrays are initialized by valid writes before read, not whole-array
reset. Small caches infer distributed RAM; the anchor constant matrix
continues to infer one RAMB18. External ports and production KEM filesets
are unchanged. HQC_DIRECT_RECOVERY is opt-in; the old recovery remains
available when the macro is absent.

## Verification

- 4900 complete RS cases match bounded C/Gao decisions and all message
  bytes. Gap-16 last-input-to-valid is 546 clocks in every case.
- Compare 151900 numerator bytes, 78400 quotient bytes and 73500 residual
  bytes against independently generated C fixtures, including rejected
  inputs. All E degrees 0..15 occur; coverage mask is ffff.
- 100 complete C encode and 100 bounded decode fixtures pass, including
  keep/last fields, output backpressure and mode changes. Encoder clocks
  are identical to the Gao control.
- Abort/reset tests cover input processing, numerator generation, quotient
  feedback, certificate evaluation and output evaluation. F prefetch and
  Q/E collision invariants are checked in RTL simulation.
- The four-GF synchronous port calendar passes 4900 cases, twelve negative
  checker tests and a positive forwarding test. Its 249-clock count is a
  software-calendar figure, not the complete-codec result above.
- Re-run the original ranked codec: it still passes at 1278 clocks.
- Both physical builds receive the same post-route AggressiveExplore
  command. Gao needs it to recover initial -0.058 ns setup slack; Vivado
  skips netlist changes for the already-positive direct build.
- Final verifier checks all timing endpoints, route completeness, selected
  multi-driver/loop DRC, primitive counts, resource/latency inequalities,
  source/ROM/script hashes and checkpoint freshness. Official golden C
  has no local edits.

## Reproduction

Run from the worktree root.
The codec simulation scripts regenerate their 100 deterministic fixtures
with generate_module_vectors.ps1 and the unmodified official C reference.
They do not require pre-existing ignored module_vectors files.

Initial Gao route can return a timing-gate
failure while retaining its checkpoint; compilation errors are not waived.
The common post-route and final verification commands must pass.

```powershell
./project_v1/scripts/run_modelsim_codec_online.ps1 -GaoControl
./project_v1/scripts/run_modelsim_codec_online.ps1 -DirectRecovery
./project_v1/scripts/run_modelsim_rs_gao.ps1 -FullCorpus
./project_v1/scripts/run_rs_gao_model.ps1 -DirectSchedule
./project_v1/scripts/run_modelsim_rs_online.ps1 -FullCorpus -DirectRecovery
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl -tclargs gao
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl -tclargs direct
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/postopt_codec_controls.tcl -tclargs codec_gao_control codec_online_direct_v3
./project_v1/scripts/verify_codec_comparison.ps1 -RequireIdentity
```

Physical reports: project_v1/reports/codec_online_direct_v3/postopt and
project_v1/reports/codec_gao_control/postopt. Final generated audit:
project_v1/reports/codec_comparison/verification.json. Each synthesis has
source_identity.tsv and source_configuration.txt; the verifier rejects
changed sources, stale checkpoints and incomplete functional evidence.

## Boundaries

Five invalid payloads in the 100-case codec corpus differ from raw C; both
experimental decoders deliberately return zero plus failure. This contract
is audited, not silently claimed bit-compatible. Production integration
requires a separate decision and FO/DFR review. Constant completion timing
does not establish constant addresses or power/EM resistance. Known WB,
re-encoding and exact-division mathematics is not presented as new.
OOC register timing excludes board LOC/IOSTANDARD/I/O delay constraints;
no bitstream, board timing signoff or complete-KEM regression is delivered
by this independent experiment.
