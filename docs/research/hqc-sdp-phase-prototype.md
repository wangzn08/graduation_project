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

Run `./project_v1/scripts/run_vec128_sdp_phase.ps1 -Route` from the
worktree root. Reports are in `project_v1/reports/sdp_phase`.

This proves the physical width and internal memory path, not the complete
125/250 MHz crossing or integrated throughput. The test drives request
ports synchronously to the fast clock and has no artificial I/O delays.
The original multiplier routes its previous response into the next read
address; replacing its memory requires an explicit response/issue timing
schedule. The current auxiliary reader also needs a slot when scalar reads
are present. Reuse the multiplier phase for auxiliary reads only when the
multiplier is inactive, and test ownership transitions before integration.
