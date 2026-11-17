# Pipelined recovery experiment

2026-11-17. Independent HQC-128 bounded decoder; production KEM unchanged.

## Structural change

The decoder still owns four GF(256) multipliers and one inverse. Recovery
uses four cycles per quotient coefficient: fifteen lower-coefficient update
slots and one next-factor slot. Explicit same-bank writeback forwarding
handles synchronous read-first collisions. Degree zero has a separate
next-leading-coefficient read. The conservative division is retained under
PIPELINED_DIVISION=0 as a functional and scheduling control.

Four remainder-bank responses are checked consecutively, with the next
row read overlapping the current response. This saves three cycles without
adding arithmetic or memory ports. No data-dependent early termination
is used for this remainder phase.

## Verified measurements

ModelSim full corpus: 4900/4900 bounded decisions and all successful message
bytes agree with the C-checked Gao corpus. Gap-16 last-input-to-valid suffix
is 851 clocks for every frame. The previous pipelined snapshot before
overlapped remainder reads measured 854 clocks. Conservative division with
the same remainder overlap measures 1040 clocks at the same boundary.

The complete experimental codec passes 100 encoding and 100 decoding
fixtures, including output backpressure and reset during RM processing:

| Configuration | Encode clocks | Decode clocks |
| --- | ---: | ---: |
| Conservative division | 378 | 1787 |
| Pipelined division | 378 | 1598 |

These counts use exactly the same testbench boundary and deterministic
backpressure. The 189-clock / 10.58% reduction is an implementation
comparison, NOT a comparison with a completed offline Gao RTL decoder.
The latter control has not yet been implemented.

## Physical snapshot provenance

The full standalone RS decoder before the three-cycle remainder overlap
was synthesized and routed on xc7a200tfbg484-3 at an 8 ns OOC clock:

| Stage | LUT including LUTRAM | FF | RAMB18 | DSP |
| --- | ---: | ---: | ---: | ---: |
| Synthesis | 2983 | 1198 | 1 | 0 |
| Route | 3029 | 1198 | 1 | 0 |

Routed WNS +0.108 ns, TNS 0, WHS +0.075 ns, THS 0. The selected
multi-driver/combinational-loop DRC checks pass. This is a standalone RS
snapshot, not a full codec/board timing signoff, and not the resource
result of the subsequent remainder-overlap revision.

## Invalid-input contract

The 100 complete-codec fixtures contain five bounded rejects. All five
produce the explicit zero invalid-payload placeholder, whereas the old C
decoder returns different bytes. Successful decode bytes match C. This
is deliberately reported, and blocks transparent production replacement.
No FO-rejection assumption is used to claim compatibility.

## Reproduction

```powershell
./project_v1/scripts/run_modelsim_rs_online.ps1 -FullCorpus
./project_v1/scripts/run_modelsim_codec_online.ps1
./project_v1/scripts/run_modelsim_codec_online.ps1 -ConservativeDivision
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl
```

The C exporter only writes fixtures when requested by environment variables.
The checked-in golden C algorithm and existing codec fixtures are unchanged.
Keep the current experiment outside all production KEM filelists.
