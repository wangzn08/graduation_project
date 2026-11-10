# R1: Two-phase SDP vector memory

Baseline: `ca33780`, with eight 128-bit vector banks at 32 RAMB36.
R1 is a separate leaf and is not used by the production KEM filelist.
Every 8 ns service slot issues eight multiplier reads on the first
4 ns phase and one scalar read on the second. The independent write
port also accepts a scalar write on the second phase. The design keeps
one data copy and explicitly selects read-first on same-address collisions.

The scalar bank selector is split across two fast-clock stages; the
multiplier results latch before the next read can overwrite BRAM output.
The XPM-model scoreboard passes 2,000 consecutive slots after initializing
all 1,024 rows, with all-bank reads, bubbles, simultaneous scalar
read/write and forced same-row collisions.

| xc7a200tfbg484-3, Vivado 2022.2 OOC post-route | R1 |
|---|---:|
| RAMB36 / RAMB18 / DSP | 16 / 0 / 0 |
| LUT / FF | 360 / 1,432 |
| Period | 4.000 ns |
| WNS / WHS | +0.648 / +0.187 ns |
| TNS / THS | 0 / 0 ns |

At commit `a3e9aa5`, run `./project_v1/scripts/run_vec128_sdp_phase.ps1 -Route`
from the worktree root. R1 reports are in `project_v1/reports/sdp_phase`.

This proves the physical width and internal memory path, not the complete
125/250 MHz crossing or integrated throughput. The test drives request
ports synchronously to the fast clock and has no artificial I/O delays.
The original multiplier routes its previous response into the next read
address; replacing its memory requires an explicit response/issue timing
schedule. The current auxiliary reader also needs a slot when scalar reads
are present. Reuse the multiplier phase for auxiliary reads only when the
multiplier is inactive, and test ownership transitions before integration.

## R2: Shared scalar and auxiliary select

Phase 0 now issues multiplier reads or one auxiliary read, mutually
exclusive as in the existing vector store. Phase 1 still issues scalar
read/write. The read-kind tag steers the shared two-stage select to the
correct output register. The scoreboard alternates pairs of auxiliary
and multiplier slots with consecutive scalar traffic, tests bubbles and
read-first writes, and passes all 2,000 slots with the XPM model.

R2 uses 390 LUT, 1,563 FF, 16 RAMB36, zero RAMB18/DSP. At 4 ns
post-route WNS/WHS are +0.239/+0.224 ns, TNS/THS are zero, and no
nets have routing errors. The same command now writes `reports/sdp_phase_aux`.

## Address lookahead

`python -B tools/hqc_l8_address_calendar.py` checks 1,112 calendars
and 141,352 bit alignments against direct cyclic rotation. For a request
at tick t on bank b, `(b - t) mod 8` equals its lane at every real read.
Distinct lanes therefore cannot request the same bank at the same tick.
The calendar is data-independent, including the tail read, five wrap
hops and synthetic final beat. This is a schedule model, not an RTL
equivalence proof. Contribution request offsets are 1..14 ticks;
response and commit latency must be added before sizing the retirement
window. A registered read-ahead implementation must carry matching
tags and prove no loss under reset or ownership changes.

## R3: Multiplier read-ahead and SDP operand bridge

`READ_AHEAD` is opt-in and requires the window accumulator. The issue
token advances independently of RAM response data. The response side
consumes one delayed metadata token and carries only the previous word
and wrap fragments along the fixed neighbor ring. A read must return in
its exact reserved slot. Retirement moves from tick 16 to 17, retaining
the same 16-entry partial windows. The observed maximum contribution
offset is 16 and the maximum occupied slots per bank is 12.

The behavioral delayed-read model passes C1020. The related-clock XPM
operand bridge passes C120, including three abort/restart cases.
The direct-read reference passes C120. The asserted service cost
is `4 + ceil(weight/8) * (158 + READ_AHEAD)` cycles, excluding operand
and index load: weight 66 is 1,435 vs. 1,426, and weight 75 is 1,594
vs. 1,584. Thus only group retirement costs an extra cycle; reads are
not stretched by one core cycle per word.

```powershell
./project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1 -Window -SharedFunnel -ReadAhead -RandomCases 1000
./project_v1/scripts/run_modelsim_sparse_mul_b128_l8.ps1 -Window -SharedFunnel -ReadAhead -VendorRam -SdpOperand
```

The bridge registers requests on the core edge, issues the operand read
at +2 ns and captures the fast result at +6 ns. The next core edge
captures the response for the delayed token. The testbench establishes
phase zero after reset; real generated clocks and reset alignment are
still an integration requirement. The bridge currently exercises
operand reads and writes only. Scalar and auxiliary reads were qualified
in R2, but are not yet returned through this core-clock bridge.

The 8 ns / 4 ns related-clock harness is routed, but **fails setup**.
No clock crossing was disabled or marked asynchronous. Post-route:
9,789 LUT, 4,702 FF, 18 RAMB36 (16 operand + 2 product), zero DSP.
Core-only WNS is +0.010 ns and fast-only WNS is +0.150 ns.
Core-to-fast WNS/TNS are -0.183/-7.227 ns (87 endpoints);
fast-to-core are -0.012/-0.012 ns (one endpoint). Overall WHS/THS
are +0.123/0 ns. The worst path is the registered operand read row
to the BRAM read address, with a 2 ns crossing requirement.
Do not attribute the failure solely to write-port fanout or assume
that moving clock phase alone can fix two violating directions.

From the worktree root, set `PROCESSOR_ARCHITECTURE=AMD64` and run
Vivado 2022.2 in batch with `-source project_v1/scripts/route_l8_sdp_operand.tcl`.
The reports are under `project_v1/reports/l8_sdp_operand`. The runner
retains them even on the setup failure. R3 is retained as a functional
checkpoint, not integrated into the KEM top. Next test a bank-local
fast address stage and response alignment with enough real timed
cycles, then recheck the 16-entry window and group cost.

## R4: Fast-domain staging

Keep the R2 phase order. At phase 0 accept the next request into
fast-domain registers while BRAM consumes the previous request.
The registered scalar write uses phase 1. The response token is now
two core edges behind issue, and retirement moves to tick 18.
There is still one read per bank per core period; one extra drain
cycle per index group is necessary. The 16-slot window is unchanged.

Vendor C120, including three abort/restart cases, passes with 1,444 /
1,604 cycles for weight 66 / 75, vs. R3's 1,435 / 1,594. Max observed
contribution offset 17 and max live slots 12. Use the R3 ModelSim
command with `-FastStage`. Set `HQC_SDP_FAST_STAGE=1` for the same
Vivado Tcl to retain separate reports in `reports/l8_sdp_operand_faststage`.

The same 8/4 ns related-clock route passes: 9,753 LUT, 5,071 FF,
18 RAMB36 (16 operand + 2 product), 0 DSP, no routing errors.
Overall WNS/WHS +0.050/+0.058 ns, TNS/THS 0.
Core-to-fast WNS +0.270 ns; fast-to-core +0.050 ns.
There are no crossing exceptions. This is the multiplier and memory
harness, not an integrated KEM result; a clock generator/reset
contract and scalar/auxiliary return paths remain to be integrated.

## R7: Complete vector-port bridge

`hqc_vec128_sdp_bridge` accepts core-clock A (scalar read/write) and
B (eight multiplier reads or one auxiliary read) in parallel. Each
fast phase advances its own request registers. Staging both commands
at phase 0 was incorrect: B would read the previous command while A
could write the next one. With independent staging, B reads at +10 ns
and A reads/writes at +14 ns relative to the captured core request.
Both reads see the pre-write value for a same-address transaction.
The next core request sees the committed write. Multiplier outputs
are registered two core edges after capture, matching R4 read-ahead;
scalar and aux are registered together three core edges after capture.
The earlier auxiliary tag is held across the final fast phase.

`./project_v1/scripts/run_vec128_sdp_phase.ps1 -Bridge -Route` passes
the vendor XPM scoreboard for 4,000 consecutive mixed core slots,
including same-row read/write collisions and reset with reads in
flight. Vivado 2022.2, `xc7a200tfbg484-3`, reports 395 LUT, 3,284 FF,
16 RAMB36, 0 RAMB18 and 0 DSP. At 125/250 MHz the isolated bridge
has WNS/WHS +0.134/+0.124 ns, zero TNS/THS and no routing errors.
Core-to-fast WNS is +0.134 ns and fast-to-core WNS is +0.340 ns.
No cross-clock false paths or multicycle exceptions are used.

Reports are under `project_v1/reports/sdp_bridge`. This is not a KEM
implementation measurement and excludes the clock generator. The
full KEM must align product responses with the longer scalar/aux
latency and retag port ownership on return. In particular, the host
currently samples `s/u/v` one cycle after setting its read address;
placing `v` behind the bridge would break that contract. Pack host
output storage separately before switching the shared vector store.

## R9: Generate the phase from the existing clock

`hqc_sdp_clock` uses the [Artix-7 MMCME2_BASE](https://docs.amd.com/r/2022.1-English/ug953-vivado-7series-libraries/MMCME2_BASE)
with 1 GHz VCO and divide-by-four, 180-degree CLKOUT0. The core
continues to use the incoming 125 MHz reference. The output rising
edges are at +2 and +6 ns. Lock loss asserts reset; lock and reset
release traverse two core edges and then two fast edges. The first
active fast edge is phase 0. The bridge must not accept work until
`ready` is sampled high. A future KEM wrapper must withhold input
ready/start acceptance until that point; no new top-level port is needed.

`./project_v1/scripts/run_vec128_sdp_phase.ps1 -Bridge -GeneratedClock -Route`
passes the 4,000-slot scoreboard with the vendor MMCM, BUFG and XPM
models, including reset and relock with live read tags. Vivado derives
the 4 ns clock from the 8 ns primary input without a second independent
clock constraint. The clocked bridge routes with 409 LUT, 3,289 FF,
16 RAMB36, 0 DSP, one MMCM and two internal BUFGs. WNS/WHS are
+0.184/+0.085 ns, TNS/THS zero, no routing errors. Reports are under
`project_v1/reports/sdp_bridge_clocked`. This still excludes the KEM
datapath and is not a board clock or I/O signoff.

When connecting the sequencer, capture scalar/compare requests in the
bridge in place of the old command registers, and align product reads
by delaying their narrow request, not by adding a wide data FIFO. The
hash stream needs credits for both outstanding and buffered words. Its
original single-in-flight fetch would expose the longer RAM latency to
Keccak. A four-word queue can reserve capacity at issue and release it
on consumption, without changing HJ byte order or FO work.
