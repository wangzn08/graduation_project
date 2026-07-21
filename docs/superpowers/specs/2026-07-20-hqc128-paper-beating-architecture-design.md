# HQC-128 Single-Parameter High-Performance Architecture Design

## 1. Objective

Redesign `project_v1` as a single-parameter HQC-128 accelerator that is both
smaller and faster than the unified HQC-128/192/256 implementation reported in
"An Efficient and Unified RTL Accelerator Design for HQC-128, HQC-192 and
HQC-256" on the same `xc7a200tfbg484-3` FPGA.

The current 9,848-LUT implementation remains the trusted area baseline. The
new implementation replaces its deeply serialized datapaths; it does not
incrementally widen the existing state machines. The `project_v2` RTL is a
read-only architectural reference and is never compiled into `project_v1`.

## 2. Algorithm and Interface Scope

- Implement only the current official HQC-128 parameter set. HQC-192 and
  HQC-256 configurability is explicitly out of scope.
- Pin the algorithm reference to the official HQC source revision
  `161cd4fdf6b4a5198cf40b3a1243f9f27f13e03d` on `next-release` and the
  2025-08-22 specification. Before RTL replacement, compare the complete local
  C model and KAT path with that revision. Any difference is resolved in favor
  of the official source and recorded.
- Keep the official HQC-128 Reed-Solomon generator polynomial beginning with
  coefficient `89`. The transitional coefficient `9` from the paper's 2024
  draft is not used.
- Preserve the module name `hqc_kem_top`, all three `mode` values, output data
  formats, and the `start/busy/done` operation protocol.
- Preserve the current 64-bit semantic key and ciphertext ready/valid streams,
  including malformed-`last` behavior. Input preload time is excluded from KEM
  operation latency; timing starts when `start` is accepted and ends at `done`.
- Preserve `P=2`, prohibit DSP primitives, and do not import v2 constants,
  state machines, bit ordering, or serialized formats.

## 3. Phased Acceptance Gates

Performance is closed before area optimization. Phase A accepts the fast
architecture only on function, cycle count, latency, clock, DSP, BRAM mapping,
and structural mux safety. Slice LUT and BRAM tile totals are reported in Phase
A but do not reject the build. Phase B then reduces area while preserving every
Phase A result; its final gates must pass in one integrated build.

| Metric | Required result |
| --- | ---: |
| Device | `xc7a200tfbg484-3` |
| Phase B post-synthesis Slice LUT | `< 20,000` |
| Phase B BRAM tile equivalent | `<= 28` |
| DSP48E1 | `0` |
| Post-route clock | `150 MHz` (`6.667 ns`) |
| Post-route WNS/TNS | `WNS >= 0 ns`, `TNS = 0 ns` |
| Keygen cycles | `< 5,850` |
| Encaps cycles | `< 12,300` |
| Decaps cycles | `< 19,200` |
| Keygen latency | `< 39 us` |
| Encaps latency | `< 82 us` |
| Decaps latency | `< 128 us` |

The cycle limits are checked from accepted `start` through `done`. Reported
latency uses the achieved post-route frequency, while the 150 MHz timing gate
ensures the cycle limits also imply the latency limits.

Large retained arrays must map to RAMB18/RAMB36. Small constant tables,
shallow FIFOs, and multi-read compare state may use registers or distributed
RAM only when the hierarchy report shows a net LUT reduction.

### 3.1 Phase A Structural Mux Gate

The performance implementation must not recreate the former approximately
10,000-LUT wide selector. These rules are hard gates during Phase A:

- Dense HQC vectors exist only in addressed 128-bit memory words. Production
  RTL must not declare a flat `N`-bit polynomial register, output, temporary,
  or module connection.
- Hash messages are descriptor streams. Production RTL must not concatenate a
  complete public key, ciphertext, `u`, `v`, or Hash-J message.
- Dynamic part-selects and variable shifts may operate on at most 128 data
  bits. The 1600-bit Keccak round state is the sole exception, and all rho
  rotations in that state are fixed wiring selected at elaboration.
- A memory client selects one of seven slot identifiers before issuing an
  address. It must not select among seven complete vector buses after reading.
- No lifecycle bank is mirrored into flip-flops. The multiplier sees one
  logical `139 x 128` dense polynomial through `l` 128-bit read ports. Any
  physical BRAM replication used to realize those ports is confined to that
  active operand and remains invisible to the algorithm and sequencer.
- Every synthesis records hierarchical LUTs, MUXF7/MUXF8 counts, high-fanout
  nets, and the ten largest LUT hierarchies. A new top, memory, or message
  streaming hierarchy increase above 3,000 LUT triggers a blocking cone audit;
  it is accepted only after the report proves the increase is arithmetic or
  fixed Keccak logic rather than full-vector selection.

Phase A completion produces a frozen performance commit and area-hotspot
report. Phase B receives its own implementation plan based on that measured
netlist instead of applying speculative serialization during Phase A.

## 4. Selected Architecture

### 4.1 Internal Vector Format and Memory

The external streams remain 64 bits wide. A boundary packer/unpacker converts
them to 128-bit internal vector words. An HQC polynomial therefore contains
139 internal words; the final word is masked to `N=17669` bits.

The conversion boundary is the only production 64-bit bulk-data path. Inside
the KEM core, retained data memories, message/vector movement, module payloads,
and codec codeword transfers use 128-bit words. Narrow values remain narrow
where the algorithm defines them: sparse indices are 15 bits, an RS symbol and
an RM message are 8 bits, and control fields use their minimum widths. In
particular, 128-bit RS transport means sixteen GF(256) symbols per word; it does
not change the field arithmetic into GF(2^128).

Each vector slot is declared and addressed as one logical `139 x 128` block
RAM. This is the exact `B=128` word organization used by the paper. Vivado may
split one logical 128-bit word across multiple RAMB18/RAMB36 primitives because
an Artix-7 primitive has a narrower native data port; that physical packing must
not leak into RTL clients as independent 64-bit banks.

Logical vectors are assigned to physical slots by lifetime, not by permanent
algorithmic name. Seven physical vector slots cover the maximum live set in
decapsulation: public data, original ciphertext, regenerated public vector,
reencryption results, and one scratch/result slot.

Following the paper, the sparse multiplier is parameterized by the number `l`
of sparse indices processed in parallel. Phase A fixes `l=4`. It therefore
requires four independent 128-bit read ports on one logical active dense
polynomial. Because FPGA block RAM cannot provide four arbitrary read ports, a
write-broadcast or a pre-copy may create four physical read images. A pre-copy
transfers 139 words and has two fixed synchronous-BRAM pipeline cycles, so
`mul_prepare` acceptance to `mul_ready` is exactly 141 cycles. Internally
generated operands should be broadcast during production to avoid this copy.
These are read-port realizations of the same `139 x 128` operand, not four
algorithm-visible vectors and not a 512-bit memory word.

The memory budget is:

| Storage | BRAM tile budget |
| --- | ---: |
| Seven 128-bit vector slots | 14 |
| Three additional physical read-port images for `l=4` | 6 |
| codec scratch/state | 4 |
| stream FIFOs and residual scratch | 2 |
| routing/fallback margin | 2 |
| Total hard ceiling | 28 |

All clients use request/valid interfaces with fixed one-cycle BRAM read
latency. An explicit owner field controls each physical slot. Assertions flag
simultaneous owners, reads from an uninitialized lifetime, final-word mask
violations, and FIFO overflow or underflow.

### 4.2 Keccak and Sponge

Replace the bit-serial lane-RAM core with a 25 x 64-bit register state and a
single combinational Keccak-f[1600] round datapath. Theta, fixed rho rotations,
pi wiring, chi, and iota execute in one clock cycle; one permutation takes 24
cycles. Rho is wiring, never a one-bit-per-cycle rotate loop.

Absorb, domain padding, permutation dispatch, and squeeze share the same state.
The sponge accepts and emits 64-bit lanes through shallow FIFOs so message
streaming can overlap control and memory reads. SHA3-256, SHA3-512, and SHAKE256
remain selectable through rate, suffix, and output-length descriptors; there
are no separate hash datapaths.

The target hierarchy budget for the complete sponge, including state and
stream adapters, is 5,500 LUT. If a one-cycle round misses 150 MHz, the only
allowed fallback is a two-phase round split at a registered theta/rho-pi
boundary. That fallback is accepted only if the complete KEM still satisfies
all cycle and latency gates.

### 4.3 Fixed-Weight Sampler

Use one HQC-128-specific sampler engine for SUPPORT1 and SUPPORT2. It consumes
bytes directly from the shared SHAKE stream and never materializes a wide
random block.

SUPPORT1 assembles one candidate per cycle after pipeline fill. Reduction and
rejection use a fixed-constant, staged shift/subtract network specialized for
`N=17669`; no inferred multiplier or DSP is allowed. Accepted indices are
compared in parallel against up to 75 resident 15-bit entries so duplicate
testing does not become an O(w^2) BRAM scan.

SUPPORT2 computes `i + high32(rand * (N-i))` with a shared radix-16 LUT/adder
multiplier, consuming eight cycles per candidate and no DSP. Its mandated
reverse duplicate correction uses the same parallel compare bank, one stored
index per cycle, rather than scanning every pair serially. Index order and
SHAKE consumption remain bit-exact to the official C model.

The index state is held in registers to provide the compare bandwidth and is
also exposed as four synchronous read lanes to the sparse multiplier. The
sampler, index state, and stream adapter together have a 2,000-LUT target.

### 4.4 Sparse Polynomial Multiplier

Replace the current 64-bit, one-index-at-a-time controller with the paper's
word-wise shift-and-add organization. The dense operand and result are both
stored as exactly 139 logical 128-bit words. One lane processes one 128-bit
dense word for one sparse index; `l=4` lanes process four sparse indices in
parallel, but the architectural word size remains 128 bits. Four pipelined
128-bit funnel shifts are XOR-reduced to one 128-bit contribution and merged
through the result RAM's read/write path.

Reduction modulo `x^N - 1` is performed immediately by changing the result word
address and applying fixed non-word-aligned boundary correction as each shifted
word is accumulated. The design must never create a `2*N`-bit or 278-word
intermediate product, and it must not run a later fold/reduction sweep. The
accumulator is one `139 x 128` simple-dual-port block RAM with independent
logical read and write addresses, matching the paper's minimum-word result
storage. This permits reading result word `q+1` while writing the merged result
for word `q`.

For maximum weight 75, a multiplication uses
`139 * ceil(75/4) = 2,641` compute cycles. Load, final mask, and pipeline flush
must keep the accepted-command-to-done total at or below 2,800 cycles. A dense
vector produced internally is broadcast to the physical read-port images as
each 128-bit word is written. A preloaded or previously retained vector is
copied before the multiply, with 139 transfer cycles plus two fixed synchronous
BRAM pipeline cycles included in
the 2,800-cycle limit.

Cyclic reduction at `x^N - 1`, non-word-aligned wrap, and the final 123 unused
bits are handled in the same accumulation pass by fixed address correction,
funnel alignment, and masks, not general dividers, dynamic-width shifters, or a
post-product fold. The multiplier and its local read/shift fabric have a
3,500-LUT target.

### 4.5 Reed-Solomon and Reed-Muller Codec

Restore bounded parallelism instead of the current one-GF-operation and
one-butterfly architecture.

The HQC-128 RS codeword has 46 symbols. Each 8-bit symbol maps to three 128-bit
RM replicas, so the complete concatenated code occupies exactly `46 * 3 = 138`
128-bit words (17,664 bits). The 139th polynomial word contains the five ring
padding bits and is zero for the encoded message. Encoding writes these 128-bit
RM words directly into the destination vector BRAM; decoding reads the same
three-word grouping. No 384-bit flat codeword bus or dynamic selector is
allowed.

The RM encoder computes one 128-bit base codeword from an 8-bit symbol using
fixed 128-bit row XORs and writes it to three consecutive 128-bit words. The RM
decoder reads those three words, keeps 128 signed metrics, and executes each
Hadamard stage with 64 butterfly units. Seven stages therefore take seven
compute cycles per RM symbol, followed by a pipelined comparator tree. Encoder
and decoder may share source-level constants but execute in separate,
statically scheduled datapaths.

The RS decoder evaluates all required HQC-128 syndromes in parallel while
streaming the received symbols from 128-bit input registers. The 16-byte RS
message is one 128-bit word; the 46-byte RS codeword is stored as three 128-bit
words with a 14-byte valid mask on the last word. A local symbol selector feeds
native 8-bit GF(256) operations from the current word, and completed symbols are
packed back into 128-bit words before leaving the codec. A four-lane GF(256)
arithmetic cluster executes key-equation and error-evaluation micro-operations.
This is deliberately less parallel than the paper's all-PE unified decoder:
fixed HQC-128 bounds allow a smaller schedule while remaining far below the KEM
cycle ceilings. Encode and decode share the same GF primitive definitions but
never infer DSPs.

Bulk codec state is stored in 128-bit BRAM words with static addresses. Only
native GF(256) polynomials, counters, and local symbol state use narrow
registers. Codec hierarchy, including PKE encode/decode wrappers, has a
4,000-LUT target.

### 4.6 KEM Sequencer and Overlap

The top-level controller becomes a descriptor sequencer. Descriptors select
the hash source, destination vector slot, sampler mode, multiplier operand,
codec operation, and completion dependency. They do not construct flat
multi-kilobit messages.

Independent operations overlap when they do not contend for the same engine or
physical memory owner:

- key generation overlaps expansion/sampling with preparation of the dense
  multiplier operand;
- encapsulation overlaps message encoding and error sampling with vector
  generation and schedules the two sparse products back-to-back;
- decapsulation begins hashing immutable original ciphertext while regenerated
  data is produced, then performs FO comparison as streamed words become
  available;
- sponge input FIFOs decouple BRAM reads from permutation cycles.

The sequencer is static for HQC-128. There is no runtime parameter decoder and
no dormant 192/256 logic. Top-level control, message descriptors, stream
packers, and arbitration have a combined 3,000-LUT target. The remaining
2,000 LUT of the 20,000 budget is reserved for pipeline registers, glue, and
place-and-route variation.

## 5. Data Flow

1. The key or ciphertext semantic stream is packed into lifetime-assigned
   128-bit vector slots while idle.
2. Accepted `start` launches the fixed descriptor program for KEYGEN, ENCAPS,
   or DECAPS.
3. SHAKE output feeds the sampler directly; sampled indices remain in the
   shared compare/read bank.
4. Dense-vector generation broadcasts to the sparse multiplier read images.
5. The multiplier writes one completed 128-bit result word into its destination
   vector slot.
6. Codec and hash message adapters stream from registers or vector slots using
   descriptors and one-cycle read-valid handshakes.
7. Output readers unpack vector slots to the existing 64-bit observable format;
   `done` is asserted only after all architectural writes are committed.

Backpressure pauses only the producing adapter. It must not consume SHAKE
bytes, advance a sampler candidate, or change a vector owner while `ready=0`.

## 6. Verification Strategy

The official C implementation is the algorithmic golden model. The current RTL
is used only as a differential aid and as a fallback baseline.

Verification proceeds in fail-fast stages:

1. Audit the local C source, parameters, serialization, and KAT generation
   against the pinned official revision. Record source hashes and intentional
   harness-only differences.
2. Add module tests before each replacement: 100+ Keccak permutations,
   SHA3/SHAKE boundary vectors, at least 100 sampler seeds, random sparse
   multiply operands including wrap boundaries, and codec correction limits.
3. Compare every new module with C outputs and, where interfaces permit, the
   old RTL. Tests check output values, ordering, random-stream consumption, and
   completion cycles.
4. Run the complete KEM regression after every engine integration: default
   vectors, at least ten generated KEM cases, ten FO-reject cases, malformed
   stream framing, and start/stream arbitration.
5. Run Vivado synthesis after each integrated engine. A change may proceed only
   when function passes, DSP count is zero, large arrays map to BRAM, and the
   projected final area remains inside the hierarchy budget.
6. Run full implementation at a 6.667 ns clock after Keccak, multiplier, and
   final integration. Final acceptance uses post-route timing and measured
   start-to-done cycle counts.

No golden vector may be edited to accommodate an RTL mismatch. Critical
warnings, latches, multiple drivers, unresolved modules, BRAM inference
failures, or asynchronous controls on BRAM address/control paths block the
stage.

## 7. Development and Rollback Boundaries

- Keep the trusted area-first modules available until their replacements pass
  module and full-KEM regression. Switch synthesis filelists only at an
  explicit integration commit.
- Implement in independent commits: official-model audit, test infrastructure,
  Keccak/sponge, sampler, 128-bit memory, sparse multiplier, codec, sequencer,
  and final timing closure.
- A failed experiment is reverted as its own commit or dropped before further
  work; unrelated validated changes are not rolled back.
- Parallelism may be tuned only within the selected architecture. Allowed
  tuning points are Keccak one/two phases, sampler reduction pipeline depth,
  sparse index lanes of two/four/eight, and GF cluster width. Every tuning
  decision must satisfy the integrated area, cycle, BRAM, DSP, and timing gates.

## 8. Deliverables

- Updated official HQC-128 C golden-model audit and reproducible KAT/vector
  generation.
- New high-performance RTL modules and a fixed HQC-128 descriptor schedule
  under `project_v1` only.
- Module and complete-KEM ModelSim regressions with cycle reports.
- Vivado post-synthesis and post-route hierarchy, utilization, RAM, DSP, DRC,
  timing, and clock-utilization reports.
- An automated gate summary that fails unless every requirement in Section 3
  passes in the same build.
- Updated `project_v1/README.md` describing architecture, commands, measured
  resources, measured cycles, and the exact comparison methodology.
