# HQC-128 Paper-Beating SDD Progress

Baseline: d795a4b, ModelSim KEM PASS, cycles 472165/949650/1807422.
Minor baseline noise: 27 compile warnings and 2 existing hqc_macc_stage out-of-bounds warnings.
Task 6: complete (commits 0c9bd93..9f21f46, review clean).
Task 7: complete (commits 93dcb27..5d4578f, review clean).
Task 1: complete (commits 24845b5..c4f9fb9, review clean; production migration RED recorded).
Task 2: complete (commits c4f9fb9..d502329, review clean).
Task 3: complete (commit 46eea6a, local review clean; ModelSim 103/103, LUT 4366, DSP0, WNS +4.409 ns).
Task 4: complete (commit 61290b8, local review clean; Sponge 200/200, LUT 4555, DSP0, WNS +1.024 ns).
Task 5: complete (commit 75c30ef, review issues resolved; Sampler 300/300, cycles 1110/782, LUT 1955, 14 RAMB18, DSP0, routed WNS +0.072 ns).
Task 8: complete (review issues resolved; RM 630/630 plus protocol, decode 16 cycles, LUT 2704, FF 2059, DSP0, routed WNS/WHS +0.491/+0.126 ns).
Task 9: complete (RS and codec 200/200 each; codec cycles 378/1646, LUT 10571, FF 6442, DSP0, routed WNS/WHS +0.188/+0.080 ns).
Task 10: complete (commits 8f12aeb..f102695, two review rounds clean; keygen 10/10 official C cases, max 5736 cycles, continuous SUPPORT1 stream, 17369 LUT, 5071 FF, 23 BRAM tiles, DSP0, post-synth WNS +0.033 ns at 6.667 ns).
Task 11: complete (commits 8647521..dc536ae, review finding fixed and re-review clean; encaps 10/10 official C cases, max 11254 cycles, keygen max 5736, exact 38/76/113 SUPPORT2 raw handshakes, 31394 LUT, 13174 FF, 35 BRAM tiles, DSP0, post-synth WNS -0.974 ns at 6.667 ns).
Task 12: complete (commit 129d1b6 plus review follow-up; keygen/encaps/valid-decaps/reject maxima 5737/11255/18705/18705; ten distinct U/V/tail/boundary/salt FO mutations verified; Vivado setup-only plus exact fast-source provenance guard; 33552 LUT, 14878 FF, 35 BRAM tiles, DSP0; all large RAMs inferred as block RAM; post-synth 150 MHz WNS/TNS -1.369/-445.581 ns, timing not closed).
Task 13: complete (commits 7a64c42..209c725 plus README, independent review clean; registered memory commands, pipelined vector combine and sampler decision, two-entry H_H/H_J prefetch, registered FO final decision, pipelined 128-bit multiplier source, and registered non-keygen hash beat; 116/116 sparse multiply and ten complete official-C KEM cases pass; maxima 5821/11377/18669/18669; final 34060 routed LUT, 16401 FF, 35 BRAM tiles, DSP0; 6.667 ns post-route-physopt WNS/TNS +0.001/0.000 ns and WHS/THS +0.055/0.000 ns with zero setup/hold endpoints; blocking/unexpected DRC counts 0/0; report identity 1784778279_32700).
Task 14: complete (commit 5602f2b, independent review clean after one gate-coherence fix; sparse multiplier prefetches the next index group during S_STREAM and its low/high source words during accumulator drain; weight-66/75 cycles 2517/2813 -> 2421/2705; 118/118 RTL plus official-C sparse cases pass including weight-5/9 single-lane tails; ten-case maxima 5724/11160/18356/18356 and production case 5711/11158/18340; final 33949 routed LUT, 16444 FF, 35 BRAM tiles, DSP0; 6.667 ns post-route-physopt WNS/TNS +0.024/0.000 ns and WHS/THS +0.067/0.000 ns with zero setup/hold endpoints; Phase-A gate passes route_physopt identity 1784780969_2876).
