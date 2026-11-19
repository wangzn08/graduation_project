# HQC-128 Decode-Only Area and Speed

Target: xc7a200tfbg484-3, 125 MHz OOC, at most 2500 routed LUT,
2.5 BRAM36-equivalent tiles and 1300 benchmark clocks, zero DSP.
Do not replace the qualified complete-KEM checkpoint or C model.

The first tied-mode wrapper retained hundreds of LUTs in the
encoder because the mode register resets to encode. Its
`*_baseline` reports are invalid as decode-only measurements.
The `*_v1` builds explicitly omit the encoder at elaboration
and reject any surviving encoder hierarchy in the synthesis DCP.
The default dual-mode build passes 100 encode and 100 bounded
decode cases at unchanged 326/1300 clocks.

| Decode-only variant | Routed LUT | BRAM tiles | WNS ns | WHS ns |
| --- | ---: | ---: | ---: | ---: |
| compact (integrated codec source selection) | 2731 | 6 | +0.013 | +0.075 |
| compact_lut (registered logic GF product) | 2941 | 2 | -0.423 | +0.072 |
| hybrid (table-heavy independent codec) | 2373 | 17 | -0.120 | +0.073 |
| compact_lut_pair (arithmetic RM prefix) | 2984 | 2 | -0.452 | +0.061 |

All four have zero DSP/latches and pass the same 100 bounded C
fixtures. Maxima: legacy bench boundary to done 1300, first
accepted word to first valid 1293, last accepted word to first
valid 569 clocks, under identical 128-bit ready/valid stimulus.
Five bounded rejection payloads differ from raw C, as before;
successful payloads match. Each run preserves input and report
SHA-256 manifests. The arithmetic-prefix experiment passes
2048 lane cases and hold checks but increases LUT; do not adopt.

Deshpande et al., PQC 2022 Table 8, report 2817 LUT, 2.5 BRAM,
4611 clocks and 205 MHz for their HQC-128 decode module, based on
synthesis. The public input cadence and cycle endpoints have not
been independently matched. Our results are routed and the
internal OOC clock excludes board I/O. Do not report a matched
external speedup ratio until the measurement boundaries agree.
