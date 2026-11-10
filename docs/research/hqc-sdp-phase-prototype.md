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
