# Task 11 Report: Fast HQC-128 Encapsulation Schedule

## Result

- `hqc_kem_fast_core` now implements official HQC-128 encapsulation while
  preserving the Task 10 KEYGEN path. `hqc_kem_top` is unchanged.
- The runner deletes and regenerates exactly ten vector directories,
  `case_00` through `case_09`, from the official C model before every run.
  The official C model is the sole oracle for `u`, `v`, `K`, hash outputs, and
  the 900-byte SUPPORT2 random stream.
- All ten cases pass bit-for-bit for 277 64-bit words of `u`, 276 64-bit words
  of `v`, and the 256-bit shared secret `K`.
- Maximum accepted-start-to-`done` latency is 11254 cycles at `P=2`, below the
  strict `<12300` gate by 1046 cycles. The datapath remains fixed at B=128 and
  four multiplier index lanes.
- Vivado synthesis completes with zero errors, zero critical warnings, and
  zero DSPs. Post-synthesis timing does not close at 150 MHz; the measured
  WNS/TNS are recorded below rather than treated as a passing timing result.

## TDD RED

The encapsulation bench and runner were created before ENCAPS was implemented.
The first valid RED compiled the design, regenerated all ten official C cases,
then failed on the unimplemented key interface:

```text
key_ready absent while streaming word=0
```

Production ENCAPS RTL was added only after that failure.

The Task 11 interface review found that the sequencer advertised ciphertext
acceptance even though Task 12 DECAPS data ports were not connected. Both the
encaps and keygen benches first gained this assertion:

```systemverilog
if (rst_n && ct_ready)
    $fatal(1, "ct_ready asserted before DECAPS ciphertext path is implemented");
```

Both runners then failed at 45 ns for that exact reason. The minimal RTL fix
sets `ct_ready` to zero until Task 12 implements ciphertext consumption. Both
benches subsequently passed in full.

### Independent P2 follow-up RED

The independent Task 11 review found that `key_ready` still depended on
`!ct_valid`. Because `ct_ready` is intentionally zero until Task 12, a caller
holding a ciphertext request could deadlock the independent key input. The
encaps bench first added a directed test that held `ct_valid=1` for five key
attempt cycles while requiring `ct_ready=0`. The first four beats represented
normal key data and the fifth used an early `key_last` to cleanly invalidate
the partial key after the test.

With the reviewed RTL unchanged, the runner compiled, regenerated all ten
official cases, and failed at 110 ns with the expected message:

```text
ct_valid backpressured key stream: accepted=0 expected=5
```

The production fix removed only `ct_valid` from the `key_ready` expression.
The same test then accepted all five key beats one per cycle while never
accepting ciphertext, and the complete encaps and keygen regressions passed.

## Official Operation Order

The implemented path follows the official C encapsulation order and the task
corrections:

1. Compute `hash_ek = SHA3-256(seed_ek || s[2209] || 0x01)`.
2. Compute `K || theta = SHA3-512(hash_ek || m || salt || 0x00)` and expose
   the first 32 bytes directly as `K`.
3. Generate dense `h` from `SHAKE256(seed_ek || 0x01)`.
4. Encode `m` with `hqc_codec_fast`.
5. Sample `r2`, `e`, and `r1` from one continuing
   `SHAKE256(theta || 0x01)` context.
6. Compute `u = r2*h XOR r1`.
7. Compute `v = truncate_2208(r2*s XOR e) XOR encode(m)`.

There are exactly two sparse multiplications: `r2*h` and `r2*s`. There is no
`r1*s`, H_J computation, or implicit-reject key selection in ENCAPS.

## Public Interface

The public key stream accepts exactly 2209 bytes. The bench drives deterministic
valid stalls and checks that state advances only on `key_valid && key_ready`.
An early `key_last` and a missing final `key_last` invalidate the load and make
a following ENCAPS start fail. A valid final key beat colliding with `start`
loads the key while backpressuring the start; a start colliding with a new key
beat accepts the start and backpressures the key. Busy-time starts are ignored
without changing latency or results.

`ct_ready` is held at zero in both idle and busy states. Task 11 therefore does
not claim to consume `ct_data` or `ct_last` before DECAPS exists. `key_ready`
depends only on the key channel's idle/start collision conditions; sustained
`ct_valid` cannot backpressure key loading. A directed five-cycle test checks
both properties concurrently and verifies that its early-last cleanup leaves
no partially loaded key valid.

## Hash Boundaries

The hash_h scoreboard compares every accepted message byte. The final public
key byte and domain byte share one final 64-bit beat in low-byte-first order:

```text
data[7:0]   = s[2208]
data[15:8]  = 0x01
keep        = 0x03
last        = 1
```

No padding byte is inserted between them. Hash_g is likewise checked byte for
byte as exactly 32-byte `hash_ek`, 16-byte `m`, 16-byte `salt`, then one
`0x00` domain byte.

The codec writes only 138 complete 128-bit words into the v bank. Its extra
one-byte ring tail is ignored for v, and the bench rejects any codec/v write at
address 138 or above.

## SUPPORT2 Continuity

One continuous sponge context supplies all three 300-byte SUPPORT2 windows.
The sampler accepts 38 aligned 64-bit words per support but consumes only the
low 32 bits of the final aligned word because weight 75 is odd.

The sequencer retains two explicit 32-bit carry halves. After `r2`, the unused
high half is prepended to the next raw sponge word for `e`. After `e`, the
unused aligned high half (`theta[600..603]`) is combined with the unused raw
high half (`theta[604..607]`) to form the first `r1` word without advancing the
sponge. This preserves the exact windows:

```text
r2 = theta[0..299]
e  = theta[300..599]
r1 = theta[600..899]
```

The bench compares every one of those 900 bytes against the official C XOF
stream. It also counts raw sponge handshakes independently of sampler-aligned
handshakes and asserts cumulative totals of 38 after `r2`, 76 after `e`, and
113 after `r1`. This proves that the replay word does not accidentally pop a
114th raw word or skip `theta[600..603]`.

## Shared Architecture

ENCAPS and KEYGEN share one fast sponge, sampler, codec, B128/l4 multiplier,
and KEM memory instance. Resource launch is guarded by real source-valid,
owner-idle, destination-owner, memory-image-ready, and outstanding-command
predicates. Product valid is committed only by multiplier completion.

Dense storage is narrow and BRAM-backed: seven 139x128 KEM slots, three
139x128 multiplier images, and dedicated 139x128 product, keygen-result, and u
result RAMs. Slot 6 is used as a 138x128 codec/v bank. No ring-wide flat bus or
whole-vector dynamic mux was added.

The sampler's single live support is handled explicitly. `r2` is copied into
four narrow index banks and retained unchanged across both products. `e` and
`r1` are scattered into dense banks after sampling so the sampler can be
reused. The bench records every `r2` index read by both multiplier launches and
requires exact equality.

Codec execution overlaps only the independent `r2` sampling interval. Sponge,
sampler, multiplier, and codec ownership otherwise serializes true resource
dependencies.

## Encapsulation Regression

Final command:

```powershell
& .\project_v1\scripts\run_modelsim_kem_fast_encaps.ps1
```

Measured phase decomposition:

```text
case 0: 11251 = hash 1769 + support 3188 + multiply 5735 + vector 559
case 1: 11249 = hash 1769 + support 3186 + multiply 5735 + vector 559
case 2: 11252 = hash 1769 + support 3189 + multiply 5735 + vector 559
case 3: 11254 = hash 1769 + support 3191 + multiply 5735 + vector 559
case 4: 11254 = hash 1769 + support 3191 + multiply 5735 + vector 559
case 5: 11250 = hash 1769 + support 3187 + multiply 5735 + vector 559
case 6: 11254 = hash 1769 + support 3191 + multiply 5735 + vector 559
case 7: 11254 = hash 1769 + support 3191 + multiply 5735 + vector 559
case 8: 11254 = hash 1769 + support 3191 + multiply 5735 + vector 559
case 9: 11252 = hash 1769 + support 3189 + multiply 5735 + vector 559
HQC FAST ENCAPS: 10/10 PASSED max_cycles=11254
Errors: 0
```

The same run proves hash tails, exact SUPPORT2 bytes, raw handshake totals,
`r2` reuse, 2208-byte codec/v truncation, key framing, key-stream stalls,
start collision backpressure, one-cycle `done`, `ct_ready=0`, and key progress
under sustained `ct_valid`.

An additional case 0 run injects one real failing predicate at each ENCAPS
issue boundary. It forces invalid `r2` in `EC_MUL_ISSUE`, invalid product in
`EC_U_XOR_ISSUE`, an occupied e owner in `EC_PE_XOR_ISSUE`, and an occupied
codec/v owner in `EC_V_XOR_ISSUE`. Each injection holds the issue state for one
cycle with no multiplier launch or RAM read. After release, the full official
case still passes bit-for-bit in 11255 cycles. This auxiliary measurement is
not included in the official ten-case maximum.

## Regression Coverage

- KEYGEN: 10/10 official cases, maximum 5736 cycles, continuous SUPPORT1
  replay and dependency gates pass, `ct_ready=0` assertion passes.
- Fast sponge: 200/200 plus continuous squeeze stop/restart pass.
- Fast sampler: 300/300 pass; SUPPORT2 maximum is 782 cycles.
- B128/l4 sparse multiplier: 116/116 plus the official sparse-product check
  pass.
- Fast codec: 200/200 pass; encode/decode maxima are 378/1646 cycles.
- 128-bit KEM memory regression passes.

No fast leaf RTL required modification for Task 11. The keygen runner adds the
codec dependencies because the shared sequencer now elaborates that one codec
instance in both modes.

## Vivado Synthesis

Final command:

```powershell
& .\project_v1\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_fast_core
```

The `xc7a200tfbg484-3` out-of-context run completes with zero synthesis errors
and zero critical warnings.

| Resource | Count |
| --- | ---: |
| Slice LUTs | 31,394 |
| Slice registers | 13,174 |
| RAMB36 | 26 |
| RAMB18 | 18 |
| BRAM tiles | 35.0 |
| DSP48 | 0 |

Hierarchy leaders are codec 10,838 LUT / 6,449 FF, multiplier 8,921 LUT /
1,880 FF, sponge 6,295 LUT / 1,708 FF, sampler 2,300 LUT / 325 FF / 14 RAMB18,
and KEM memory 2,230 LUT / 164 FF / 20 RAMB36. The four retained `r2` index
banks account for four additional RAMB18.

At the 6.667 ns constraint, post-synthesis timing reports WNS -0.974 ns and
TNS -429.153 ns over 889 failing endpoints. The worst 7.222 ns data path runs
from `xor_addr_q` to a KEM BRAM write-enable; routing is 5.503 ns of that
delay. This is a synthesizable, DSP-free Task 11 candidate and a functional
cycle-gate pass, but it is not a 150 MHz timing-closed implementation.

Evidence files are under `project_v1/reports`, including the ModelSim logs,
`resource_gate.txt`, `post_synth_utilization.rpt`,
`post_synth_hierarchy.rpt`, `post_synth_ram.rpt`, and
`post_synth_timing.rpt`.

## Self-Review

- `git diff --check` passes.
- The official C generator is the only expected-value source, and the runner
  independently enforces exactly ten freshly generated cases.
- There are no ENCAPS references to `r1*s`, H_J, or implicit rejection.
- Assertions cover hash_h's two-byte tail, hash_g length/domain, all 900
  SUPPORT2 bytes, 38/76/113 raw handshakes, two-product `r2` reuse, the 138-word
  v boundary, key framing/stalls/collisions, key progress under sustained
  `ct_valid`, real issue gates, and `ct_ready=0`.
- `project_v2`, `hqc_kem_top`, and all old 64-bit/P-lane RTL are unchanged.
- Vivado's tracked `project_v1.xpr` churn was restored after synthesis.
- `tmp/` remains untracked and unstaged.
