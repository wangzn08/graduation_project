# A High Efficiency Hardware Design for the Post-Quantum KEM HQC

[PDF](../../../2024/2024-HOST.pdf) · SHA-256 f14c84a134959a29388de8b8fe1ad28d6fc5dffce33de35c98552b7898ad65e4

共 5 个表格区域、95 行、811 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2024-HOST-P003-T01 · PDF 第 3 页 · Table I

TABLE I: HQC parameter sets. Public ﬁxed codes are spec-

[原表](2024-HOST-P003-T01.png) · 提取方式 pdf_text

| 行号 | TABLE I: iﬁed via the the Decoding Sec. Param. level set | HQC parameter \[n, k, d\] Failure Rate Public Reed-Solomon | sets. notation. The (DFR) of concatenated code Reed-Muller | Public ﬁxed rightmost each Polynomial p | parameter w | codes are spec- column reports set. ring R DFR we=wr |
| --- | --- | --- | --- | --- | --- | --- |
| 2024-HOST-P003-T01-R001 | 1 hqc128 | \[46, 16, 31\] | \[384, 8, 192\] | 17669 | 66 | 75 2−128 |
| 2024-HOST-P003-T01-R002 | 3 hqc192 | \[56, 24, 33\] | \[640, 8, 320\] | 35851 | 100 | 114 2−192 |
| 2024-HOST-P003-T01-R003 | 5 hqc256 | \[90, 32, 59\] | \[640, 8, 320\] | 57637 | 131 | 149 2−256 |

## 2024-HOST-P009-T01 · PDF 第 9 页 · Table III

TABLE III: Performance of hqc256 polynomial multipliers.

[原表](2024-HOST-P009-T01.png) · 提取方式 pdf_text

| 行号 | TABLE III: Area-Time Block Read size ports | (AT) Shift stages | Performance product LUT | of in FF | hqc256 eSlices Resources BRAM | · ns eSlice | polynomial freq. MHz | Latency CC | μs | multipliers. AT prod. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2024-HOST-P009-T01-R001 |  | 1 | 403 | 405 | 4.5 | 677 | 248 | 236723 | 954 | 646 |
| 2024-HOST-P009-T01-R002 |  | 2 | 466 | 411 | 4.5 | 693 | 249 | 236724 | 950 | 658 |
| 2024-HOST-P009-T01-R003 |  | 3 | 483 | 448 | 4.5 | 697 | 243 | 236725 | 974 | 679 |
| 2024-HOST-P009-T01-R004 |  | 4 | 487 | 487 | 4.5 | 698 | 262 | 236726 | 903 | 630 |
| 2024-HOST-P009-T01-R005 |  | 1 | 1127 | 803 | 7.0 | 1178 | 210 | 59637 | 283 | 334 |
| 2024-HOST-P009-T01-R006 |  | 2 | 1341 | 922 | 7.0 | 1232 | 238 | 59638 | 250 | 308 |
| 2024-HOST-P009-T01-R007 |  | 3 | 1417 | 1065 | 7.0 | 1251 | 234 | 59639 | 254 | 314 |
| 2024-HOST-P009-T01-R008 |  | 4 | 1408 | 1205 | 7.0 | 1248 | 232 | 59640 | 257 | 322 |
| 2024-HOST-P009-T01-R009 |  | 1 | 696 | 655 | 4.5 | 750 | 227 | 118692 | 522 | 392 |
| 2024-HOST-P009-T01-R010 |  | 2 | 848 | 665 | 4.5 | 788 | 251 | 118693 | 472 | 372 |
| 2024-HOST-P009-T01-R011 |  | 3 | 828 | 744 | 4.5 | 783 | 267 | 118694 | 444 | 348 |
| 2024-HOST-P009-T01-R012 |  | 4 | 825 | 808 | 4.5 | 783 | 261 | 118695 | 454 | 356 |
| 2024-HOST-P009-T01-R013 |  | 1 | 2615 | 1306 | 7.0 | 1550 | 183 | 29904 | 163 | 253 |
| 2024-HOST-P009-T01-R014 |  | 2 | 2566 | 1529 | 7.0 | 1538 | 237 | 29905 | 126 | 194 |
| 2024-HOST-P009-T01-R015 |  | 3 | 2538 | 1829 | 7.0 | 1531 | 222 | 29906 | 134 | 206 |
| 2024-HOST-P009-T01-R016 |  | 4 | 2552 | 2099 | 7.0 | 1534 | 250 | 29907 | 119 | 183 |
| 2024-HOST-P009-T01-R017 |  | 1 | 963 | 1161 | 6.5 | 1073 | 173 | 59742 | 345 | 370 |
| 2024-HOST-P009-T01-R018 |  | 2 | 1435 | 1173 | 6.5 | 1191 | 211 | 59743 | 283 | 337 |
| 2024-HOST-P009-T01-R019 |  | 3 | 1442 | 1315 | 6.5 | 1193 | 254 | 59744 | 235 | 280 |
| 2024-HOST-P009-T01-R020 |  | 4 | 1572 | 1464 | 6.5 | 1225 | 258 | 59745 | 231 | 283 |
| 2024-HOST-P009-T01-R021 |  | 1 | 4962 | 2333 | 11.0 | 2649 | 155 | 15054 | 97 | 257 |
| 2024-HOST-P009-T01-R022 |  | 2 | 4779 | 2747 | 11.0 | 2603 | 194 | 15055 | 77 | 202 |
| 2024-HOST-P009-T01-R023 |  | 3 | 4544 | 3304 | 11.0 | 2544 | 214 | 15056 | 70 | 178 |
| 2024-HOST-P009-T01-R024 |  | 4 | 5101 | 3903 | 11.0 | 2684 | 233 | 15057 | 64 | 173 |

## 2024-HOST-P009-T02 · PDF 第 9 页 · Table II

TABLE II: Performance of polynomial samplers (memory

[原表](2024-HOST-P009-T02.png) · 提取方式 pdf_text

| 行号 | TABLE II: block size B = ⋆Contribution of Param. Poly Work set format | Performance 128 bits). DSP LUT | of units FF | Area-Time not Resources BRAM | polynomial present DSP | product in eSlice | samplers the freq. MHz | in AT Latency CC | (memory eSlices product μs | · μs. AT prod. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2024-HOST-P009-T02-R001 | dense our | 86 | 330 | 1.0 | 0 | 150 | 359 | 592 | 1.65 | 0.25 |
| 2024-HOST-P009-T02-R002 | our | 1055 | 1189 | 2.0 | 0 | 520 | 230 | 2335 | 10.15 | 5.28 |
| 2024-HOST-P009-T02-R003 | hqc128 \[13\] | CWW 201 | 229 | 1.0 | 4 | 179 | 201 | 3062 | 15.23 | 2.73⋆ |
| 2024-HOST-P009-T02-R004 | \[13\] | FNB 316 | 124 | 2.0 | 0 | 335 | 223 | 1479 | 6.63 | 2.22 |
| 2024-HOST-P009-T02-R005 |  | \[11\] 1560 | 766 | 2.0 | 0 | 646 | 170 | 976 | 5.74 | 3.71 |
| 2024-HOST-P009-T02-R006 | dense our | 89 | 333 | 1.0 | 0 | 151 | 347 | 1160 | 3.34 | 0.50 |
| 2024-HOST-P009-T02-R007 | our | 1010 | 1178 | 2.0 | 0 | 509 | 237 | 5207 | 21.97 | 11.18 |
| 2024-HOST-P009-T02-R008 | hqc192 \[13\] | CWW 211 | 245 | 1.0 | 5 | 181 | 200 | 6817 | 34.08 | 6.17⋆ |
| 2024-HOST-P009-T02-R009 | \[13\] | FNB 295 | 125 | 2.0 | 0 | 330 | 236 | 2226 | 9.43 | 3.11 |
| 2024-HOST-P009-T02-R010 |  | \[11\] 1553 | 761 | 3.0 | 0 | 773 | 185 | 1636 | 8.84 | 6.84 |
| 2024-HOST-P009-T02-R011 | dense our | 89 | 333 | 1.0 | 0 | 151 | 357 | 1840 | 5.15 | 0.78 |
| 2024-HOST-P009-T02-R012 | our | 1027 | 1172 | 2.0 | 0 | 513 | 225 | 8834 | 39.26 | 20.14 |
| 2024-HOST-P009-T02-R013 | hqc256 \[13\] | CWW 216 | 248 | 1.0 | 5 | 182 | 204 | 11487 | 56.31 | 10.25⋆ |
| 2024-HOST-P009-T02-R014 | \[13\] | FNB 314 | 192 | 2.5 | 0 | 399 | 242 | 3248 | 13.42 | 5.36 |
| 2024-HOST-P009-T02-R015 |  | \[11\] 1569 | 779 | 3.0 | 0 | 777 | 181 | 2268 | 12.53 | 9.74 |

## 2024-HOST-P010-T01 · PDF 第 10 页 · Table IV

TABLE IV: Performance of RS-RM en- and decoder. RM dec.

[原表](2024-HOST-P010-T01.png) · 提取方式 pdf_text

| 行号 | TABLE IV: Performance compares 16 elements Param. Module Code set | of at a Design LUT | RS-RM time. FF | en- AT Resources BRAM | and product eSlice | in freq. MHz | decoder. eSlices Latency CC | RM · μs | dec. ns AT prod. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2024-HOST-P010-T01-R001 | hqc128 | 246 | 322 | 2.0 | 318 | 434 | 194 | 0.45 | 0.14 |
| 2024-HOST-P010-T01-R002 | RM hqc192 | our 247 | 329 | 2.0 | 318 | 396 | 336 | 0.85 | 0.27 |
| 2024-HOST-P010-T01-R003 | hqc256 | 255 | 329 | 2.0 | 320 | 411 | 506 | 1.23 | 0.39 |
| 2024-HOST-P010-T01-R004 | hqc128 | 299 | 299 | 0.5 | 139 | 419 | 52 | 0.12 | 0.02 |
| 2024-HOST-P010-T01-R005 | RS hqc192 | our 317 | 316 | 0.5 | 144 | 397 | 62 | 0.16 | 0.02 |
| 2024-HOST-P010-T01-R006 | hqc256 | 527 | 526 | 0.5 | 196 | 396 | 96 | 0.24 | 0.05 |
| 2024-HOST-P010-T01-R007 |  | our 532 | 620 | 2.0 | 389 | 374 | 148 | 0.40 | 0.15 |
| 2024-HOST-P010-T01-R008 | hqc128 | \[13\] 858 | 922 | 2.0 | 471 | 270 | 97 | 0.36 | 0.17 |
| 2024-HOST-P010-T01-R009 |  | \[12\] 2019 | 603 | 0.0 | 505 | - | 7244 | - | - |
| 2024-HOST-P010-T01-R010 | RS-RM | our 570 | 644 | 2.0 | 399 | 394 | 290 | 0.74 | 0.29 |
| 2024-HOST-P010-T01-R011 |  | \[13\] 1011 | 1088 | 2.0 | 509 | 298 | 131 | 0.44 | 0.22 |
| 2024-HOST-P010-T01-R012 |  | our 743 | 854 | 2.0 | 442 | 386 | 460 | 1.19 | 0.53 |
| 2024-HOST-P010-T01-R013 |  | \[13\] 1503 | 1689 | 2.0 | 632 | 293 | 189 | 0.65 | 0.41 |
| 2024-HOST-P010-T01-R014 | hqc128 | 2761 | 1642 | 1.0 | 819 | 219 | 1244 | 5.68 | 4.65 |
| 2024-HOST-P010-T01-R015 | RM hqc192 | our 3606 | 1850 | 1.0 | 1030 | 193 | 1626 | 8.42 | 8.68 |
| 2024-HOST-P010-T01-R016 | hqc256 | 3599 | 1835 | 1.0 | 1028 | 217 | 2612 | 12.04 | 12.37 |
| 2024-HOST-P010-T01-R017 | hqc128 | 3184 | 1250 | 0.5 | 860 | 273 | 97 | 0.36 | 0.31 |
| 2024-HOST-P010-T01-R018 | RS hqc192 | our 3512 | 1378 | 0.5 | 942 | 265 | 117 | 0.44 | 0.42 |
| 2024-HOST-P010-T01-R019 | hqc256 | 6009 | 2309 | 0.5 | 1567 | 249 | 185 | 0.74 | 1.16 |
| 2024-HOST-P010-T01-R020 |  | our 5896 | 3364 | 2.5 | 1794 | 212 | 1293 | 6.10 | 10.94 |
| 2024-HOST-P010-T01-R021 | hqc128 | \[13\] 2817 | 3779 | 2.5 | 1025 | 205 | 4611 | 22.49 | 23.06 |
| 2024-HOST-P010-T01-R022 |  | \[12\] 10154 | 2569 | 3.0 | 2923 | - | 68619 | - | - |
| 2024-HOST-P010-T01-R023 | RS-RM | our 7219 | 3561 | 2.5 | 2125 | 219 | 1685 | 7.69 | 16.35 |
| 2024-HOST-P010-T01-R024 |  | \[13\] 3257 | 4727 | 2.5 | 1135 | 212 | 5485 | 25.87 | 29.37 |
| 2024-HOST-P010-T01-R025 |  | our 10090 | 4472 | 2.5 | 2843 | 225 | 2705 | 12.02 | 34.18 |
| 2024-HOST-P010-T01-R026 |  | \[13\] 3679 | 5574 | 2.5 | 1240 | 206 | 9199 | 44.66 | 55.37 |

## 2024-HOST-P010-T02 · PDF 第 10 页 · Table V

TABLE V: Performance of HQC top-modules w/o SHAKE256

[原表](2024-HOST-P010-T02.png) · 提取方式 pdf_text

| 行号 | TABLE V: Performance (5520 LUTs and Param. Module Design set | of HQC 2810 FFs). LUT | AT FF | top-modules product Resources BRAM | in eSlice | w/o eSlices freq. MHz | · Latency CC | SHAKE256 ns μs | AT prod. |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2024-HOST-P010-T02-R001 | \[13\] | 2396 | 901 | 10.0 | 1879 | 179 | 15759 | 88 | 165 |
| 2024-HOST-P010-T02-R002 | hqc128 \[12\] (HLS, | perf.) 8324 | 5273 | 6.0 | 2849 | 150 | 40427 | 270 | 768 |
| 2024-HOST-P010-T02-R003 | our | 6827 | 5444 | 20.0 | 4267 | 208 | 6203 | 30 | 127 |
| 2024-HOST-P010-T02-R004 | keygen \[13\] | 2342 | 926 | 10.0 | 1866 | 189 | 42106 | 222 | 415 |
| 2024-HOST-P010-T02-R005 | our | 7150 | 5462 | 20.0 | 4348 | 207 | 14940 | 72 | 314 |
| 2024-HOST-P010-T02-R006 | \[13\] | 2342 | 942 | 10.0 | 1866 | 188 | 82331 | 437 | 817 |
| 2024-HOST-P010-T02-R007 | our | 6845 | 5457 | 20.0 | 4272 | 201 | 27825 | 138 | 591 |
| 2024-HOST-P010-T02-R008 | \[13\] | (balanced) 4145 | 2128 | 13.0 | 2701 | 179 | 33438 | 186 | 504 |
| 2024-HOST-P010-T02-R009 | \[13\] (high | speed) 5828 | 2531 | 15.0 | 3377 | 179 | 22423 | 125 | 423 |
| 2024-HOST-P010-T02-R010 | \[12\] (HLS, | perf.) 13179 | 9851 | 10.0 | 4575 | 152 | 89110 | 586 | 2682 |
| 2024-HOST-P010-T02-R011 | our | 7064 | 6378 | 20.0 | 4326 | 168 | 13314 | 79 | 343 |
| 2024-HOST-P010-T02-R012 | \[13\] | (balanced) 4278 | 2412 | 15.0 | 2990 | 182 | 90346 | 496 | 1484 |
| 2024-HOST-P010-T02-R013 | hqc192 \[13\] (high | speed) 6434 | 2821 | 17.0 | 3785 | 196 | 57314 | 292 | 1106 |
| 2024-HOST-P010-T02-R014 | our | 7629 | 6427 | 20.0 | 4468 | 175 | 31460 | 180 | 803 |
| 2024-HOST-P010-T02-R015 | \[13\] | (balanced) 4809 | 3041 | 15.0 | 3123 | 182 | 177154 | 973 | 3039 |
| 2024-HOST-P010-T02-R016 | hqc256 \[13\] (high | speed) 6898 | 3417 | 17.0 | 3901 | 196 | 108527 | 553 | 2160 |
| 2024-HOST-P010-T02-R017 | our | 7406 | 6631 | 20.0 | 4412 | 187 | 58588 | 313 | 1382 |
| 2024-HOST-P010-T02-R018 | \[13\] | (balanced) 8984 | 6596 | 20.0 | 4806 | 192 | 48212 | 251 | 1206 |
| 2024-HOST-P010-T02-R019 | \[13\] (high | speed) 10959 | 7003 | 22.0 | 5556 | 179 | 37192 | 207 | 1154 |
| 2024-HOST-P010-T02-R020 | \[12\] (HLS, | perf.) 15304 | 11704 | 18.0 | 6130 | 152 | 193082 | 1270 | 7787 |
| 2024-HOST-P010-T02-R021 | our | 13327 | 9488 | 20.5 | 5956 | 167 | 19880 | 119 | 709 |
| 2024-HOST-P010-T02-R022 | \[13\] | (balanced) 9969 | 7911 | 22.0 | 5309 | 186 | 125805 | 676 | 3590 |
| 2024-HOST-P010-T02-R023 | hqc192 \[13\] (high | speed) 11915 | 8320 | 24.0 | 6051 | 186 | 92773 | 498 | 3018 |
| 2024-HOST-P010-T02-R024 | our | 15982 | 9878 | 24.0 | 7068 | 161 | 46160 | 287 | 2026 |
| 2024-HOST-P010-T02-R025 | \[13\] | (balanced) 10931 | 9424 | 22.0 | 5549 | 186 | 248338 | 1335 | 7408 |
| 2024-HOST-P010-T02-R026 | hqc256 \[13\] (high | speed) 12868 | 9794 | 24.0 | 6289 | 186 | 179711 | 966 | 6076 |
| 2024-HOST-P010-T02-R027 | our | 18310 | 10989 | 27.5 | 8098 | 151 | 86028 | 570 | 4614 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—In this work, we present the ﬁrst high-performance yet compact RTL design of the HQC cryptographic algorithm, fully compatible with the last speciﬁcation revision of April 2023, which added implicit rejection calling. Our design improves on the state of the art of the specialized polynomial multipliers and Reed-Solomon/Reed-Muller decoder components, which take the largest share of the HQC computation time. Furthermore, we compare the efﬁciency of the sparse polynomial sampler proposed by the HQC team with different approaches proposed by the research community. We benchmarked our design employing the Xilinx Artix-7 FPGA line, selected by the US NIST as the reference benchmarking platform for post-quantum cipher implementation. We report improvements in the latency for keygen, encapsulation, and decapsulation operations between 1.58× and 2.93×, and efﬁciency improvements (in terms of execution time per hardware resources) from 1.23× to 1.62×, with respect to the current state of the art RTL implementations of HQC components. When compared with the speciﬁcation compliant HLS implementation provided by the HQC team, we achieve speedups between 7.41× and 10.67×, and improve the overall efﬁciency by a factor between 6.05× and 10.98×. 

### PDF 第 1 页

Post-quantum cryptosystems have been the subject of a signiﬁcant amount of research, both in terms of their math- ematical design and concrete realization. This interest was driven by the large amount of effort put into the engineering of large scale quantum computers which, besides providing substantial speedups in useful computations, would also break well established asymmetric cryptographic primitives relying on the hardness of the discrete logarithm problem and the integer factorization problem. To this end, the US National Institute of Standards and Technology (NIST) started the Post-Quantum Cryptography (PQC) standardization process, aiming to assess and select the most promising asymmetric cryptographic algorithms based on different classes of compu- tationally hard problems not easily solvable even by quantum computers. Through two rounds of this evaluation process, NIST selected seven ﬁnalists and eight alternate candidates, which were then thinned down to two standard candidates and four alternates for a ﬁnal round and possible standardization. Notably NTRU \[1\], \[2\], one among the said ﬁnalists, was adopted by Google to secure its internal cloud communi- cations \[3\], \[4\]. The current NIST standardization-elected 

### PDF 第 1 页

candidate Key Encapsulation Method (KEM) is Kyber \[5\], a lattice-based cryptosystem, while selected four alternates relying on different computationally hard problems to obtain resilience against potentially disruptive attacks on lattice-based cryptosystems. Nonetheless, a polynomial-time cryptanalytic attack eliminated SIKE, leaving only three KEMs that are based on the hardness of the syndrome decoding problem, i.e., Classic McEliece \[6\], BIKE \[7\] and HQC \[8\]. Among these, only HQC exhibits a security proof based on a polynomial reduction of the solution of a computationally hard problem to the breaking of the cryptosystem. In particular, any successful break of HQC implies a faster way to solve the syndrome decoding problem on a random Quasi-Cyclic (QC) code of rate 1 

### PDF 第 1 页

2. By contrast, Classic McEliece relies on an additional assumption, namely the indistinguishability of a hidden Goppa code from a random code, while BIKE relies on the indis- tinguishability of a hidden QC-MDPC code from a random QC code (no proof that link them to computationally hard problems is known). Hamming Quasi-Cyclic (HQC) \[8\] is a code-based IND-CCA secure KEM whose security relies on the syndrome decoding problem for QC codes. It is obtained by applying the Hofheinz-H¨ovelmanns-Kiltz (HHK) transform \[9\] to an IND-CPA public-key encryption scheme, which is denoted as HQC.PKE. Only in recent times HQC received some research effort on efﬁcient hardware implemen- tations, particularly to accelerate the polynomial multiplication operation \[10\] or the sample of random polynomials \[11\]. For the complete design of the algorithm updated to the speciﬁ- cation submitted for the third selection round, apart from the early designs resulting from the High Level Synthesis (HLS) provided by the HQC authors \[12\], the ﬁrst design described at Register Transfer Level (RTL) is presented in \[13\]. Moreover, the hardware/software co-design in \[14\] provides a RISC- V instruction set extension to accelerate various algorithms composing the cryptographic scheme. Contributions. We present the ﬁrst constant-time hardware design at the Register Transfer Level (RTL) of the HQC KEM, fully compliant with the latest speciﬁcation of April 30th, 2023. In doing so, our contributions are the follow- ing: i) we provide the ﬁrst, fully detailed design, of the Reed-Solomon/Reed-Muller concatenated code encoder and decoder, the most demanding operation in HQC.PKE de- 

### PDF 第 1 页

2024 IEEE International Symposium on Hardware Oriented Security and Trust (HOST) | 979-8-3503-7394-3/24/$31.00 ©2024 IEEE | DOI: 10.1109/HOST55342.2024.10545409 

### PDF 第 2 页

cryption, tailored to the cryptographic-size code parameters required in HQC, ii) we design a ﬂexible architecture for the speciﬁc binary polynomial arithmetic, iii) we report a new approach implementing the critical modulo operation in the hardware design of the sampling algorithm for sparse polynomials introduced in the latest revision of the ofﬁcial HQC speciﬁcation \[8\] that does not require Digital Signal Processing (DSP) units, and compare it with other techniques proposed by the research community, and iv) we propose a simple modiﬁcation to the HQC speciﬁcation which, without any security loss, improves the latency in our designs across all primitives between 32% (hqc128) and 13% (hqc256), but software implementations would also gain some beneﬁts. 

### PDF 第 2 页

Our design is intended for deployment on an ASIC target, however, to provide a fair efﬁciency comparison to the current state of the art, we report the results of our benchmarks on the Xilinx Artix-7 FPGA series, which was chosen by NIST as the reference platform for hardware development. We achieve a speedup between 1.58× and 2.93× with respect to the fastest RTL solution in the current state of the art, and between 7.41× and 10.67× when compared with the HLS realization proposed by the HQC team. Concerning efﬁciency in terms of area-time product, we obtain gains in the 1.23× to 1.62× range against the current RTL implementations, and between 6.05× and 10.98× against the current HLS implementations. 

### PDF 第 2 页

The main characteristic of HQC is the use of two linear codes, a (quasi-cyclic) random one providing the security of the scheme, and a ﬁxed public one with an efﬁcient decoding algorithm and high correction capacity. HQC uses the public code to encode a small random string, from which the shared session key is derived, and employ the secret key to (intentionally) corrupt the resulting codeword way beyond the error-correcting capability of the public code. Only the agent who has generated the cryptographic key pair can reduce the corruption and retrieve the original message. In the following, we detail the structure of the HQC.KEM, starting from the underlying HQC.PKE primitives, and describing how the HHK transformation \[9\] is applied to it to obtain the full KEM. 

### PDF 第 2 页

Let F2 be the binary ﬁnite ﬁeld, and R be the polynomial ring F2\[x\]/⟨xp −1⟩, where p > 3 is a prime number such that ord2(p) = p −1. In this way xp −1 ∈F2\[x\] admits only two irreducible factors (mod p) and mathematical attacks based on the ring structure are thwarted. Given an element a ∈R, we denote its Hamming weight (i.e., the number of non-zero binary coefﬁcients) as ω(a). The set containing all polynomials in R with Hamming weight w ≥1, is denoted as Rw. We consider a polynomial a = a0 + a1x + . . . + ap−1xp−1 ∈R as a p-dimensional binary vector composed by its coefﬁcients listed in the little-endian format (i.e., from the constant term a0 onwards) and denote it with a lowercase bold letter: a = \[a0, a1, . . . , ap−1\] ∈Fp 

### PDF 第 2 页

2. While the addition of two polynomials a, b ∈R corresponds to a component-wise Boolean xor between their vector representations (i.e., ai⊕bi, 0 ≤i < p), it is useful to note that the vector representation 

### PDF 第 2 页

j+k≡i mod p(aj and bk), with i, j, k ∈{0, 1, . . . , p −1}. A \[n, k, d\] binary linear (forward error-correcting) code C is deﬁned as a subspace of Fn 

### PDF 第 2 页

2. HQC uses a random quasi-cyclic \[2p, p, d\] code with a public parity-check matrix H = \[Ip | rot(h)\]. Ip is the p × p identity matrix, while rot(h) is the p × p matrix obtained from the juxtaposition of the column vector h representing the binary coefﬁcients of a random polynomial h ∈R, and a sequence of columns each of which obtained through a vertical rotation of the previous one by one cell. The public ﬁxed code is generated by the concatenation of a shortened Reed- Solomon (RS) \[ne, ke, de\] (external) code with a duplicated Reed-Muller (RM) \[ni, ki, di\] (internal) code, thus its length, dimension and minimum distance are \[neni, keki, dedi\]. In the following, we denote the publicly known RS-RM generator matrix as G. We denote as CSPRNG(η, S) the procedure to pick an item from the set S applying a statistically uniform sampling strategy that makes use of a Cryptographically Secure PseudoRandom Number Generator (CSPRNG), which in turn takes as input a seed η ∈{0, 1}l , l ≥1. In particular, in HQC, the SHAKE256 algorithm, from the SHA-3 NIST standard \[15\], is used to implement the CSPRNG. 

### PDF 第 2 页

The key generation procedure of HQC.PKE (Algorithm 1) starts by sampling two random seeds σ and ϕ of 320 bits each. ϕ is used to sample the parity-check matrix of the random QC code H = \[Ip, rot(h)\], using a random polynomial h sampled from R. The seed σ is used to sample the secret polynomials x and y, both with ﬁxed Hamming weight ω(x) = ω(y) = 

### PDF 第 3 页

The HQC.PKE encryption procedure (Algorithm 2) receives as input the public key (ϕ, s), the random message m to be transmitted, encoded with k ∈{128, 192, 256} bits, and a 512- bit public salt θ employed to randomize the ciphertext and achieve the IND-CPA property. Three random polynomials e, ra, rb ∈R, are randomly sampled using the seed θ such that ω(e) = we and ω(ra) = ω(rb) = wr. The parity-check matrix H is regenerated from the public seed ϕ and used to compute the syndrome polynomial u of the bit vector \[ra | rb\] as u ←ra+h·rb ⇔u = H\[ra | rb\]⊤. The codeword resulting from the encoding of the message m with the public RS-RM code with generator matrix G is then corrupted adding the ﬁrst neni bits of the p bits obtained from the s · rb + e operation (p > neni). The resulting vector v ∈Fneni 

### PDF 第 3 页

2 from the secret key sk = σ and subtracts from the polynomial de- rived from the second component v of the ciphertext, v, the product of the ﬁrst one u, by the second element of the secret vector y. The resulting quantity, v −u · y can be shown to be close to a codeword of the RS-RM public code G as v −u · y = mG + (s · rb + e −h · rb · y −ra · y), and, since h · y = s −x from the keygen algorithm, we have: mG + (s · rb + e −s · rb + x · rb −ra · y) = mG + (e + x · rb −ra · y). Subsequently, the errors added to the codeword mG are removed by applying the RS-RM decoding algorithm for the given generation matrix G, and the original message is derived. The HQC.PKE parameters (i.e., p, w, we, wr, ni, ne, ki, ke, di, de, with k = kike) are tuned so that this decoding action has a negligible failure rate. In the call for post-quantum cryptographic schemes, NIST provided a security level classiﬁcation to categorize each cipher. Speciﬁcally, security levels 1, 3, and 5 correspond to the lowest computational efforts needed to derive the secret key of AES-128, AES-192, AES-256 via the best classical and quantum cryptanalytic attacks, respectively. The designers of HQC provided parameters for the cryptosystem, reported in table Table I, so that the decryption failures take place with a probability of 2−λ, where λ is the bit-length of the key of the AES cipher considered at the corresponding security level. 

### PDF 第 3 页

The HQC.KEM is obtained wrapping the HQC.PKE with the HHK transformation \[9\] which, from a functional stand- point, feeds the HQC.PKE with a random message, from which the secret to be employed as a session key K is derived, and adds to the ciphertext additional information which allows to check if a decryption error took place. In this case, to avoid information leakage, the construction emits a random string, deterministically derived with a CSPRNG from the ciphertext and a secret seed stored with the private key. As a consequence, the key generation of HQC.KEM matches the one of HQC.PKE, save for the generation of an additional seed, denoted as δ, of 128, 192, or 256 bits (depending on the security level), stored together with the private key seed σ. 

### PDF 第 3 页

The HQC.KEM encapsulation algorithm (Algorithm 4) starts by picking a uniformly distributed random message m encoded with 128, 192, or 256 bits, depending on the security level, and a 128-bit public salt. The two quantities are concatenated with the seed value ϕ of the HQC public key and hashed via the HASH-G function to get a digest θ, which is subsequently employed as the ephemeral value required as an input by the HQC.PKE encryption algorithm. After calling the routine HQC.PKE-ENCRYPT, the shared secret session key K is derived through a different hash function, HASH-K, fed with the concatenation of the message m and the ciphertext. 

### PDF 第 4 页

HQC.PKE-DECRYPT fed with the secret key and the received ciphertext, retrieving the original conﬁdential message m unless a decryption failure occurs. To distinguish between the two possible scenarios and also provide security against active attackers, which may have mangled the received ciphertext ctx, the HHK transformation followed by the decapsulation procedure mandates to compare the ctx value with the output obtained from the (re-)computation of the routine HQC.PKE- ENCRYPT, which in turn requires also the re-computation of the ephemeral value θ fed to it as last input parameter. If the retrieved secret message m′ matches the one that was actually encrypted, the outcome of such process (lines 2 and 3 of Algorithm 5) will yield a value ctx′ matching the actual ciphertext ctx (check performed at line 4). In case the recom- puted ciphertext ctx′ does not match the received one, the last version of the ofﬁcial HQC speciﬁcation (Apr. 2023) forces the so-called implicit rejection, that is computation of the HASH-K function fed with the concatenation of the received ciphertext and the binary string δ included in the secret key, instead of the conﬁdential message chosen randomly by the party which performed the HQC.KEM encapsulation procedure. 

### PDF 第 4 页

In this section, we describe our design to realize the full HQC KEM hardware module. Our RTL design is organized with a Finite State Machine (FSM) orchestrat- ing accesses to memories as well as computations of arithmetic functional units, RS-RM encoders and decoders, Hash functions and CSPRNG modules. We ﬁrst describe the design of each computational unit/module (see Sub- sections III-A, III-B, III-C), and subsequently provide a de- scription of the optimized schedule followed by our FSM- based controllers (see Sub-section III-D) to compute the HQC.KEM-KEYGEN, -ENCAPSULATE, and -DECAPSULATE primitives, which in turn use the HQC.PKE-KEYGEN, - ENCRYPT, and -DECRYPT primitives (that include the execu- tion of speciﬁc CSPRNG algorithms), as well as the HASH-G and HASH-K hash functions. HQC.PKE primitives use poly- nomial multiplications between elements in R=F2\[x\]/(xp − 1). In particular, the algorithm executed by the HQC.PKE- KEYGEN requires one multiplication between elements in R, where the polynomial employed as a second factor has only w non-null coefﬁcients, with w ≪p. Thus, we realize the ﬁrst factor as a dense polynomial, i.e., a sequence of p binary coef- ﬁcients in little-endian format organized as a list of ⌈p 

### PDF 第 4 页

B ⌉words with a conﬁgurable bit-length B (e.g., B ∈{32, 64, 128}), and the second one as a sparse polynomial, i.e., a sequence of 16- bit unsigned integers each of which is the exponent of the non- null monomial term xi, 0 ≤i ≤p−1. The algorithm executed by the HQC.PKE-ENCRYPT requires two multiplications in R to compute the ciphertext. Each multiplication exhibits the ﬁrst factor as a dense polynomial, while the second one is a sparse polynomial with a number of coefﬁcients wr ≪p. Finally, the algorithm executed by the HQC.PKE-DECRYPT requires one multiplication in R, where the ﬁrst factor is a 

### PDF 第 4 页

HQC.KEM requires only additions and multiplications be- tween polynomials in R, as the single required subtraction is realized as an addition due to the arithmetic in F2\[x\]. 

### PDF 第 4 页

1) Polynomial Adder.: We add/subtract two dense poly- nomials xor-ing them coefﬁcient-wise. As the operands are stored in memories as sequences of B-bit wide words, ⌈p 

### PDF 第 4 页

B ⌉ word-wise xors are carried out. HQC.PKE-ENCRYPT requires two additions between a sparse and a dense polynomial, producing a dense result, while HQC.PKE-keygen performs one such operation. We realize such an addition by ﬂipping the bits of the dense operand in the positions indicated by the sparse one. Each index of the sparse polynomial is stored as 16-bits unsigned integer: we thus split it determining the dense operand word address (as the highest 16−log2(B) bits of the index encoding), and the position of the bit to be ﬂipped within the word (as the lowest log2(B) bits of the index encoding). Since two consecutive indexes may ﬂip bits in the same result word, creating a read-after-write data dependency, pipelining the adder circuit would not improve its performance, when memory access latencies are taken into account. We therefore employ a sequential architecture, also motivated by the low weight of the sparse polynomials (see Table I). 

### PDF 第 4 页

2) Polynomial Multiplier.: The HQC.KEM primitives re- quire only multiplications where one operand is a sparse polynomial and the other is dense one. While sub-quadratic approaches for generic polynomial multiplication exist, we note that, in the HQC case, where the amount of non-null coefﬁcients of one of the factors is w ≈O(√p) out of p, the schoolbook approach has an asymptotic complexity of O(p1.5), which is already better than the one of the Karatsuba approach. Furthermore, the schoolbook method does not hide large constants within the asymptotic notation, and allows for a resource-sparing implementation. In particular, we adopt a shift-and-add approach for our multiplier, where the dense operand is shifted by an amount speciﬁed by each index of the sparse operand, and added to the result. We reduce the memory requirements to the minimum possible by im- mediately reducing modulo xp −1 the shifted polynomial to be added. This is possible through a simple change in the location where the coefﬁcients of the dense polynomial are added, as the polynomial modular reduction modulo xp −1 amounts to a bit-wise xor of the coefﬁcients of degrees greater or equal than p onto the coefﬁcients of the monomials of the result having a degree lower by exactly p units. Our word-wise shift-and-add approach rotates and accumulates a B-bit word at a time, in turn taking w · ⌈p 

### PDF 第 5 页

to l = B/16 coefﬁcients of the sparse polynomial, exploiting the fact that more than one 16-bit value describing it can be stored in a B-bit word of our design. To this end, we employ l read ports accessing the dense binary polynomial operand, a read and write port for the accumulated result, and a read port for the sparse polynomial. We use a pipelined Barrel module to perform the shift operation, and we parametrized it in the size of the memory blocks B and the number of pipeline stages to break the possibly long critical path at our will. 

### PDF 第 5 页

HQC uses a public concatenated code composed by a shortened Reed-Solomon (RS) as the external code, and a duplicated Reed-Muller (RM) as the internal one. The RS-RM encoding procedure expands each byte, taken as a message symbol of the Reed-Solomon code, into a 384-bit or 640- bit codeword of the Reed-Muller code. While the RM and RS encoders can work in a pipelined fashion, processing the original input message byte-wise, this is not the case for the concatenated RS-RM decoder, since the RS decoder requires all the codeword symbols for a correct processing. 

### PDF 第 5 页

1) Reed-Solomon Encoder and Decoder: The HQC of- ﬁcial speciﬁcation reports an instantiation of a \[ne, ke, de\] RS code for each NIST security level, all able to correct t = de−1 

### PDF 第 5 页

2 erroneous codeword symbols: RS-1=\[255, 225, 31\], RS-2=\[255, 223, 33\], and RS-3=\[255, 197, 59\]. The short- ened versions of these codes that are actually used in the HQC.KEM primitives are obtained by ﬁxing 209, 199, or 165 symbols of the message, respectively, thus not transmitting them in the codeword and exhibiting RS-S1=\[46, 16, 31\], RS-S2=\[56, 24, 33\], and RS-S3=\[90, 32, 59\]. Each code treats a block of data as a set of F28 elements called symbols, represented employing the irreducible polynomial y8 + y4 + y3 + y2 + 1 ∈F2\[y\]. In particular, the mes- sage to be encoded is used to build a message polynomial u(x) ∈F28\[x\], with degree ke −1. An ne-symbol codeword c(x) = u(x)g(x) ∈F28\[x\] is obtained multiplying the input message polynomial u(x) ∈F28\[x\] by the code generator polynomial g(x) ∈F28\[x\], which has degree de = ne−ke+1. 

### PDF 第 5 页

The RS code generator polynomial is deﬁned1 as g(x) = (x−α)·(x−α2)·(x−α3) · · · (x−αde−1), where α is the prim- itive element in F28 having representation α = x. As a conse- quence, the ﬁrst de powers of α are roots of both g(x) and any error-free codeword c(x). A systematic encoding procedure, in which each codeword is still a multiple of g(x) and contains the sequence of symbols of the message polynomial u(x) as a preﬁx and the error correcting symbols as a sufﬁx, is obtained computing c(x) = xne−keu(x) − 

### PDF 第 5 页

in exactly ke clock cycles \[16\]. The RS codeword in systematic form is obtained as the sequence of the ﬁrst ke symbols produced in output (which coincide with the original message) followed by the symbols read out 

### PDF 第 5 页

from the memory elements just after the ke-th input symbol is consumed. We note that, in the HQC case, the ne −ke F28 multipliers along the feedback network have a ﬁxed operand value gi, 0 ≤i ≤ne−ke−1. Furthermore, each of these ﬁxed operands lies in a small subset of all possible values in F28. Since the fully combinatorial network of a generic multiplier for F28 would include both and and xor gates and exhibit the worst critical path for the execution of any multiplication, the previous observations allow us to improve the overall performance of the encoder specializing the Mastrovito bit- parallel design of binary ﬁnite ﬁelds multipliers \[17\] for a constant operand and for each distinct value gi. Indeed, a net advantage in terms of critical path will be in place as there will be no need to employ and gates. As multiple F28 specialized multipliers will be used simultaneously for the realization of the RS encoder, the absence of and gates will reduce the encoder cost in terms of gate count with respect to a generic, yet optimized, F28 multiplier. More reﬁned bit- parallel designs, as the ones in \[18\], have lower performance gains in the case of HQC due to the small size of F28. 

### PDF 第 5 页

b) Reed-Solomon Decoder: The typical algebraic RS decoder takes as input an error-affected codeword and con- siders it as a polynomial r(x) ∈F28\[x\], with degree ne, obtained from the addition of an error-free codeword c(x) ∈ F28\[x\], with degree ne, to an unknown error polynomial e(x) ∈F28\[x\], with up to t terms. The decoder computes the polynomial associated to the syndrome of the received word r(x) and derives both positions and values of the coefﬁcients of e(x). Finally, the error-free codeword is derived as c(x)=r(x)−e(x). The coefﬁcients of the syndrome poly- nomial S(x) = S0 + S1x + . . . + S2tx2t ∈F28\[x\], with 2t = de −1, associated to the received message r(x) are derived by evaluating the latter at each root of the generator polynomial g(x) of the code, i.e., Sj = r(αj) = c(αj)+e(αj) = e(αj) for each j ∈{1, . . . , de−1}. The corresponding evaluation circuit, shown in Fig. 2, applies Horner’s method for polynomial evaluation \[19\], processing a symbol of the input polynomial r(x) at each clock cycle, from rne−1 to r0. Each multiplier is fed with a ﬁxed operand thus we applied the multiplier design optimizations discussed before. At the end of process- ing all ne symbols of r(x), the j-th memory element, with 1 ≤j ≤ne −ke = de −1, will store the j-th syndrome value, i.e., r0 + r1αj + . . . + rne−1(αj)(ne−1) = r(αj) = Sj. If all 2t syndrome values are zero, then c(x) = r(x) and no errors have occurred. Otherwise, the decoding algorithm attempts to solve the following set of simultaneous equations: 

### PDF 第 6 页

(1 −Xix) = 1 + Λ1x + . . . + Λne and error 

### PDF 第 6 页

Ω0 +Ω1x+. . .+Ωne−1xne−1: Ω(x) = Λ(x)S(x) mod x2t. It is well-known that the coefﬁcients of both Λ(x) and Ω(x) can be computed in O(t2) F28 operations through the so called Berlekamp–Massey algorithm \[20\]. We employed the design of the Enhanced Parallel Inversionless Berlekamp–Massey Algorithm (ePIBMA) introduced in \[21\] to derive Λ(x) and beneﬁted from the small size of the ﬁnite ﬁeld required for the RS code employed by HQC to realize the ﬁnite ﬁeld inversions necessary to compute Ω(x), via a 2 KiB read-only memory. The ePIBMA architecture achieves a high clock frequency, since its critical path contains only one multiplication and one addition, and requires only 4t + 2 multipliers and registers. 

### PDF 第 6 页

2) Reed-Muller Encoder and Decoder: The HQC speciﬁca- tion describes a binary 1-st order Reed-Muller (RM) code with parameters \[ni= 2l, ki=l, di=2l−1\] = \[128, 8, 64\], with l=7, extended with a repetition code having each codeword com- posed by m replicas of the same RM original codeword. For the NIST security level 1, the extended RM code \[384, 8, 192\] is obtained with m=3; for the security levels 3 and 5, the extended RM code \[640, 8, 320\] is obtained with m=5. 

### PDF 第 6 页

a) Reed-Muller Encoder: To derive the codewords cor- responding to each 8-bit input message, our design considers the RM generation matrix speciﬁed by the authors of HQC and follows the traditional vector-matrix multiplication strategy. A straightforward realization would employ ki = 8 multiplexers with 128 input bits, and ki −1 = 7 xor gates 128-bits wide. A simple, yet effective optimization, we applied in our design of the RM encoder considers each row in the (ﬁxed) generation matrix as a sequence of 32-bits words and observes the presence during the multiplication computations yielding the same intermediate values. As a consequence, we realize the vector-matrix multiplication with only 9 multiplexers, with 32 input bits, and 9, 32-bits, banks of xor gates. 

### PDF 第 6 页

design. Therefore, in designing the RM decoder we prioritized performance over resource reuse. The extended RM codeword is initially de-duplicated accumulating in a ﬂip-ﬂop-based buffer the bitwise sum of the m-fold 128-bit replicas, via 128 independent adders, to the end of dealing with the plain 1st order RM code \[ni= 2l, ki=l, di=2l−1\]=\[128, 8, 64\]. Our design of the RM decoder follows the implementation of the Maximum Likelihood (ML) decoder computing a fast Hadamard transform, ﬁrstly introduced by \[22\], which requires only O(ni log(ni)) binary operations and log(ni) clock cycles in contrast with the O(n2 

### PDF 第 6 页

In the ofﬁcial speciﬁcation of HQC.KEM, the Cryptographi- cally Secure Pseudo Random Number Generators (CSPRNGs) and the cryptographic hash functions (HASH-G and HASH-K) that appear in the deﬁnition of KEYGEN, ENCAPSULATE and DECAPSULATE algorithms must be based on building blocks that are compliant with the ones detailed in the SHA-3 NIST standard speciﬁcation \[15\]. We employ a high perfor- mance design for the the Keccak \[23\] sponge function \[15\], computing a mapping between any variable-length bitstring taken as input and a conﬁgurable(variable)-length bitstring yielded as output. Our design realizes Keccak\[r, c\](. . .), with r=1088, c=512, which has a b-bit wide inner state, with b=r+c=1600 bits, and an r-bit auxiliary buffer, both realized as ﬂip-ﬂops. The r parameter deﬁnes the size of the blocks into which input and output data streams are partitioned to be processed or yielded, while the c parameter denotes the additional portion of the Keccak state which is never output, providing its security margin. The input data stream is padded so it is segmented into blocks of the same size, while the sequential processing of every input block, a.k.a. absorption operation, is carried out computing for each of them a bitwise xor with the ﬁrst r bits of the internal state, followed by the application of a ﬁxed transformation, denoted as Keccak- f\[b\], built with xor, and and not Boolean operations, iterated 24 times. The output data stream is obtained one r bit block at a time, copying the ﬁrst r-bits of the internal state of the sponge function, and applying the Keccak-f transformation on the entire state after its emission if more output is needed. If the length of the output stream is not a multiple of r, the last output block is truncated. The SHA- 3 standard deﬁnes four hash functions, named as SHA3- 224, SHA3-256, SHA3-384, and SHA3-512, depending on 

### PDF 第 7 页

the length of the digest, and two eXtensible Output Functions (XOFs) named as Secure Hash Algorithm Keccak (SHAKE) with either a 128-bit or a 256-bit security level (against all attacks), with conﬁgurable output length d. In particular, SHAKE128 and SHAKE256 take a variable-length bitstring m as input and concatenate it with a ﬁxed string, while yielding a d-bit string as output using the said sponge function as follows: SHAKE128(m, d)=Keccak\[1344, 256\](m||1111) and SHAKE256(m, d)=Keccak\[1088, 512\](m||1111). The HQC.KEM speciﬁcation employs only SHAKE256: we de- signed a hardware component with 64-bit wide input and output data ports, computing the Keccak-f transformation in 24 clock cycles, as the SHAKE module is in the critical scheduling path of all HQC.KEM primitives. Realizing the Keccak-f\[1600\] transformation acting on the whole internal state memory with a latency of 24 clock cycles provides a design that exhibits the minimum latency with the maximum possible working frequency. Indeed, in \[24\] the authors realize the Keccak-f function in less than 24 clock cycles, at the cost of reducing the working frequency, while \[13\] saves hardware resources via sequential processing of the internal state, also resulting in a reduction of the working frequency (in addition to requiring more than 24 clock cycles per Keccak- f computation). The size of the input/ouput (I/O) ports of the SHAKE256 module is computed considering that an r-bit I/O block must be accessed via a shared buffer in 24 cycles at most (while the Keccak-f is computed) to avoid stalls. 

### PDF 第 7 页

We follow the HQC speciﬁcation building all CSPRNG(η, S) CSPRNGs expanding a seed with a SHAKE256 module, and employing the output stream as the pseudorandomness source. This fulﬁlls the requirements of drawing pseudorandom bitstrings, such as the dense polynomials. We provide domain separation between the two hash functions HASH-G and HASH-K (realized as SHA-3), from the realization of the CSPRNG as a seed expander, appending one-byte constants 0x02, 0x03, 0x04, respectively, to the original input message to each primitive. 

### PDF 第 7 页

a) Sparse Polynomial Sampler: Besides sampling polynomials uniformly from R, HQC require to sample two or more (p−1)-degree polynomials from R, each with a ﬁxed number of non-null coefﬁcients (i.e., CSPRNG({0, 1}320, Rw × Rw), and CSPRNG({0, 1}512, Rwe × Rwr × Rwr)). To this end, the constant-time algorithm appeared in \[25\], has been included in the ofﬁcial speciﬁcation of HQC starting from fourth revision. We note that changing this sampling approach will lead to non interoperable HQC implementations, as the pseudorandom sampling is repeated by both the encapsulation and decapsulation module. Furthermore, in \[26\] the authors proved that the a straightforward, non-constant time rejection sampling approach allows to observe timing variations dependent on the secret key in the deterministic re-encryption executed in the HQC.KEM-DECAPSULATE primitive, leading to a successful key recovery attack based on such a side channel. Thus, previous HQC implementations adopting a rejection-sampling based approach for the generation of sparse 

### PDF 第 7 页

polynomials, as the HLS HQC implementation presented in \[12\], do not provide timing-side channel immunity. From an hardware design perspective, the notable aspects of the sampling algorithm for sparse polynomials with Hamming weight w, described in \[25\], are the use of an exact amount of randomness, 32 · w bits, and the requirement to perform modulo operations between a 32-bit dividend and a 16-bit divisor, for which we used a shift-and-subtract algorithm. In our design, we realized a pipelined divisor, aiming at reducing the 16 clock cycles latency a straightforward design, by realizing a sequence of stages, where each of them can be conﬁgured to merge multiple iterations of the shift-and-subtract algorithm. We evaluated the maximum working frequency of the design, while varying the number of merged iterations, and obtained that, for the divisor not to be the element lowering the working frequency of the overall design, we need to have each stage compute a single iteration of the shift-and-subtract algorithm. 

### PDF 第 7 页

To provide a hardware design aimed at a ﬁnal ASIC deployment, we limited the number of memories to an indus- trially reasonable quantity of 5 trading-off some performance advantages coming from the concurrent execution of some op- erations (e.g., polynomial multiplications). Furthermore, each memory port is exclusively bound to a single memory module during the execution of a speciﬁc state of the global FSA, using the simplest arbitration logic. We opted for a ﬂattened HDL module hierarchy, including the components of the HQC.PKE modules in the ones implementing the HQC.KEM, beneﬁting from the reduced latency provided by the manually routed crossbar interconnecting the computing modules to both mem- ories and the SHAKE256 component. Given the constraints noted above, the schedule of the operations executed by each top-level module resulted to be the same, regardless of the distinct parameters reported in the ofﬁcial documentation of HQC for the NIST security levels 1, 3, and 5, denoted as hqc128, hqc192, hqc256, respectively. 

### PDF 第 7 页

1) HQC.KEM Key Generation Module: The HQC.KEM- KEYGEN schedule, reported in Figure 3c, starts by expanding the seed ϕ into the dense public polynomial h (step K0 and K1), and expanding the seed σ into the two private polynomi- als x and y (step K2 and K3). Devising the scheduling of the HQC.KEM-KEYGEN, allowed us to propose a variation to the HQC speciﬁcation to speed up the algorithm, at no resource cost or security loss. Since the sparse polynomial y can be em- ployed before the polynomial x, and may need to be stored by the decapsulation module, if present, it makes sense to sample it as the ﬁrst element without taking time discarding the ﬁrst w · 32-bits linked to x squeezed from the SHAKE module, as per the HQC speciﬁcation. The HQC.KEM-KEYGEN schedule goes on by sampling the sparse polynomial y in step K3, and multiplying it by h in step K4, while x is being sampled. Finally in step K5 we construct the syndrome s adding the sparse polynomial x to the result of the multiplication. The sparse polynomials x and y are sampled sequentially with 

### PDF 第 8 页

2) HQC.KEM Encapsulation Module: The module starts by absorbing with SHAKE the message m, the salt and the public key seed ϕ (step E0), squeezing out the intermediate seed θ (step E1). Subsequently, while the parity-check polynomial h is expanded from ϕ, the message m is encoded by the RS-RM encoder (steps E2 and E3). After absorbing the encryption salt θ in the seed-expander SHAKE domain, the sparse polynomials ra, rb, and e are sampled. Scheduling these operations, we propose a further optimization of the HQC speciﬁcation, in the same line of thought as the one in HQC.KEM-KEYGEN. We sample the values rb, e, and ra in this order, allowing the parallel execution of two sparse- to-dense multiplications during the ﬁrst two sampling actions (steps E5 to E7). The sparse polynomial e is added to result of the multiplication of s by rb in step E8 by ﬂipping the binary coefﬁcients at the index locations speciﬁed by e, and the result is added to the codeword obtaining v. Finally, the addition of the sparse polynomial ra to the result of the multiplication of h by rb is carried out producing the polynomial u (step E10). After absorbing the message m and the ciphertext u∥v in the K domain (step E11), the ﬁrst 512-bits of SHAKE’s internal state will contain the session key K, stored then in memory. 

### PDF 第 8 页

sparse polynomial is multiplied by the ﬁrst portion of the ciphertext u (step D2) and added to the second portion v (step D3). After step D3, the result is a decodable message m′, fed to the concatenated RS-RM decoder in step D4, concluding the HQC.PKE decryption. Due to the Hofheinz-H¨ovelmanns-Kiltz framework, the steps from E0 to E10 repeat the encapsulation procedure using the decoded message m′, obtaining u′∥v′: if these values do not match received ciphertext u∥v, or the decoding of the message was not successful, the secret value δ from HQC’s private key is employed to derive a fake session key through SHAKE, instead of m′. The session key is generated absorbing the ciphertext u∥v (step D6), and storing the ﬁrst 512-bits of SHAKE’s internal state (step D7). 

### PDF 第 8 页

We realized our designs as register transfer level (RTL) descriptions using the SystemVerilog language (sources avail- able at DOI:10.5281/zenodo.10135379), parametrizing our code to explore different values for the memory word size B. All modules were validated via a behavioral simula- tion using the Python language with the cocotb frame- work \[27\] and following the IEEE 1800.2 Universal Veriﬁ- cation Methodology (UVM) \[28\]. During the development, we targeted the Artix-7 FPGA line; in particular, we em- ployed the xc7a200tfbg484-3 target. We validated it on a physical board (Digilent’s Arty A7-100T), with the smaller xc7a100tcsg324-1 chip, as our designs still ﬁt it, employing the Known Answer Tests (KAT) distributed with the latest HQC speciﬁcation, and communicating via a UART module. Willing to compare fairly our results with other 

### PDF 第 9 页

TABLE II: Performance of polynomial samplers (memory block size B = 128 bits). Area-Time product in eSlices · μs. ⋆Contribution of DSP units not present in the AT product 

### PDF 第 9 页

works, we introduce an equivalent slices (eSlice) synthetic indicator to summarize the use of lookup tables (LUT), ﬂip- ﬂops (FF), and block memories (BRAM) speciﬁc to a chosen target. Considering that a slice in a Xilinx 7-Series FPGA includes four 6-input LUTs and eight FFs, and that each BRAM36 contains up to 32 Kib of data, we derive the number of eSlices as max{⌈LUT/4⌉+BRAM×128, ⌈FF/8⌉}. The conversion of BRAMs in LUTs is achieved considering only the data storage without the extra logic incurred for each read or write port, since each LUT can contain 26 bits. While we acknowledge that this metric does not match exactly the number of slices the design occupies after the implementation phase, we believe that it allows a fair comparison of different FPGA-tailored designs considering the heterogeneous resources present in modern devices. As for the efﬁciency metric, we employ the usual Area-Time (AT) product, computed as the number of eSlices times the latency in either microseconds or nanoseconds for readability’s sake. 

### PDF 第 9 页

a) Polynomial Samplers: In Table II, we report the area and performance results for our polynomial samplers, and compared with other works. The dense polynomial sampler performance is bounded by the one of the SHAKE256 module, which limits the sampling of polynomials for values of B greater than 64. The 16-stage fully-pipelined modulo operator does not limit the working frequency, while taking 848 LUTs and 808 FFs, which is roughly 80% of the resources of the sparse polynomial sampler. Our design compares favourably to the Constant Weight Word (CWW) solution of \[13\], which implements the same sampling algorithm but performs the modulo operation with a generic Barrett reduction requiring 4 to 5 Digital Signal Processing (DSP) units. Despite employing dedicated resources, their realization achieves a lower working frequency, and is 50% slower than our design. Comparing our solution with other constant-time implementations based on different algorithms from the one in the ofﬁcial HQC speciﬁcation, the Fast and Non-Biased (FNB) variant in \[13\] achieves comparable frequencies with less hardware resources; the implementation in \[11\] achieves failure-free constant time execution, although with better performance than ours. 

### PDF 第 9 页

TABLE III: Performance of hqc256 polynomial multipliers. Area-Time (AT) product in eSlices · ns 

### PDF 第 9 页

b) Polynomial Adders: Our design space exploration for the polynomial adders conﬁrmed the expectation that dense adders increase their efﬁciency when the value of B grows; by contrast, sparse adders yield a constant efﬁciency. We also note that, with B=128, the dense polynomial adder requires less cycles than the sparse one. Our approach yields polynomial adders taking ≤164 LUTs and ≤313 FFs for all HQC security parameters, attaining frequencies ≥499 MHz. Comparing our approach with the one of \[13\], we employ a higher number of FFs, as this allows us to boost the maximum achievable frequency by 1.5× to 2×. We note that the latencies in \[13\] suggest the use of pipelining in the sparse polynomial adder, leading to results affected by rare computation errors due to read-after-write dependencies. 

### PDF 第 9 页

c) Polynomial Multipliers: Table III reports for hqc256 the results of our parameter exploration for the polynomial multipliers varying: the memory word size B∈{32, 64, 128}, the number of read ports to the memories containing the dense operand (1 or 4), and the number of pipeline stages for each Barrel shifter (1 to 4) – results for hqc128, hqc192 follow similar trends. The demands on the logic resources scale linearly with the number of read ports, due to the replication of the independent logic rotating the received data. 

### PDF 第 9 页

The number of FFs required by the input buffers (each realized as a FIFO queue with depth 3) ranges between 1/2 and 5/6 of the total number of FFs employed for the whole multiplier. Using four read ports improves the latency by ≈4× and substantially increases the efﬁciency, at the cost of a small frequency drop. An extra pipeline stage would further reduce the penalty in frequency, although analyzing the overall 

### PDF 第 10 页

TABLE IV: Performance of RS-RM en- and decoder. RM dec. compares 16 elements at a time. AT product in eSlices · ns 

### PDF 第 10 页

d) RM-RS Encoder and Decoder: The RM-RS encoders proved remarkably compact, fast, and efﬁcient. As depicted in Table IV, their concatenation produced a slower design with respect to \[13\]. However, we did not apply any further optimizations since the latency of the module is fully hidden by the dense polynomial sampler, which is run in parallel in the operation schedule. For the Reed-Muller decoder, we explored the speed/area trade-off given by the parallel comparison of multiple elements. As the comparison tree is fully pipelined, the number of FFs used quickly rises with the size of compar- ison block: we obtain the best efﬁciency with 16 parallel com- parisons, with a comparatively small resource increment. For the Reed-Solomon decoder, the ePIBMA module contributes for the vast majority to the logic resource usage (≈75% of LUTs) due to the large amount of general F(28) multipliers required. Comparing the concatenated decoder with \[13\], our design uses more (2× to 2.74×) LUTs, while requiring less FFs; however, our solution from 3.36× to 3.71× faster and about twice more efﬁcient in the AT metric. 

### PDF 第 10 页

e) Full HQC.KEM: The HQC.KEM modules interact with true dual-port RAMs, mapped to Block RAMs (BRAMs), providing two 128-bits wide ports conﬁgurable to perform either a read or a write operation per port. For modules accessing the memory with a smaller word size, we used a bus adapter translating addresses and performing the sub-word selection. We recall that we limited the number of memories used to 5 in any top-level design, to provide plausible ﬁgures for a ﬁnal ASIC deployment. The maximum memory space is required by the decapsulation procedure, which uses 22.28, 44.73, and 71.48 KiB when targeting the hqc128, hqc192, and hqc256 parameters set, respectively. Table V provides a comparison of our design with the current ones in the state of 

### PDF 第 10 页

TABLE V: Performance of HQC top-modules w/o SHAKE256 (5520 LUTs and 2810 FFs). AT product in eSlices · ns 

### PDF 第 10 页

the art; we use the same convention of \[13\], and extract the resources required by the SHAKE module. While our high ef- ﬁciency design for HQC.KEM keygen employs more hardware resources than \[13\], we are able to improve the efﬁciency, as shown by the AT product, thanks to a 2.93× improvement in the computation time. When compared with the ofﬁcial HLS implementation \[12\] we use ≈20% less LUTs and a similar number of FFs. The considerable savings on the block RAMs in \[12\] are likely due to the high count of distributed memories they used. The maximum frequency attained in \[12\] is 1.4× lower in turn giving our solution a 6.05× better area efﬁciency. For the encapsulation and decapsulation modules, the difference in the resource usage decreases when compared with the fastest RTL implementation of \[13\]. At the same time, our performance improvements remain in the 1.58× to 1.76× range. Similar results are obtained for the efﬁciency gain, which ranges from 1.23× to 1.62×. Comparing with the HLS implementation of \[12\], we used less eSlices, and completed the encapsulation and decapsulation 7.41× and 10.67× faster, respectively. Our solution improves the efﬁciency of \[12\] by 7.82× for the encapsulation, and 10.98× for the decapsulation. Changing the sequence of sparse polynomial sampling (i.e., y before x during the key generation, or only x during the decapsulation, and rb, e before ra during the encapsulation) made us save from 13% (hqc256) to 32% (hqc128) of latency w.r.t. an implementation abiding to the HQC speciﬁcation. 

### PDF 第 10 页

We presented a full HQC.KEM RTL design, improving on the current state of the art in both latency and efﬁciency. Our design achieves encapsulation and decapsulation each in less then 120μs for hqc128 on a budget Xilinx Artix A7-100T FPGA. 

### PDF 第 11 页

standardization effort,” 2022. \[Online\]. Available: https://ntru.org/ \[2\] F. Antognazza, A. Barenghi, G. Pelosi, and R. Susella, “A Flexible ASIC-Oriented Design for a Full NTRU Accelerator,” in Proceedings of the 28th Asia and South Paciﬁc Design Automation Conference, ASPDAC 2023, Tokyo, Japan, January 16-19, 2023, A. Takahashi, Ed. ACM, 2023, pp. 591–597. \[Online\]. Available: https://doi.org/10.1145/3566097.3567916 \[3\] S. Schmieg, “PQC at Google,” Invited talk at The 14th International 

### PDF 第 11 页

G. Seiler, D. Stehle, and S. Bai, “Kyber Supporting Doc- umentation,” \[Online\]. Available: https://pq-crystals.org/kyber/data/ kyber-speciﬁcation-round3-20210804.pdf, (Last accessed on 4 Sept. 2023), 2021. \[6\] D. J. Bernstein, T. Chou, C. Cid, J. Gilcher, T. Lange, V. Maram, 

### PDF 第 11 页

I. von Maurich, R. Misoczki, R. Niederhagen, E. Persichetti, C. Peters, N. Sendrier, J. Szefer, C. J. Tjhai, M. Tomlinson, and W. Wang, “Classic McEliece Supporting Documentation,” \[Online\]. Available: https://classic.mceliece.org/mceliece-spec-20221023.pdf, (Last accessed on 4 Sept. 2023), 2022. \[7\] N. Aragon, P. Barreto, S. Bettaieb, L. Bidoux, O. Blazy, J.-C. Deneuville, 

### PDF 第 11 页

P. Gaborit, S. Gueron, T. Guneysu, C. A. Melchor, R. Misoczki, E. Persichetti, N. Sendrier, J.-P. Tillich, G. Zemor, V. Vasseur, S. Ghosh, and J. Richter-Brokmann, “BIKE Supporting Documentation,” \[On- line\]. Available: https://bikesuite.org/ﬁles/v5.0/BIKE Spec.2022.10.10. 1.pdf, (Last accessed on 4 Sept. 2023), 2022. \[8\] C. A. Melchor, N. Aragon, S. Bettaieb, L. Bidoux, O. Blazy, J.-C. 

### PDF 第 11 页

Deneuville, P. Gaborit, E. Persichetti, G. Z´emor, J. Bos, A. Dion, J. Lacan, J.-M. Robert, and P. V. and, “HQC Supporting Documen- tation,” \[Online\]. Available: http://pqc-hqc.org/doc/hqc-speciﬁcation 2023-04-30.pdf, (Last accessed on 4 Sept. 2023), 2023. \[9\] D. Hofheinz, K. H¨ovelmanns, and E. Kiltz, “A Modular Analysis 

### PDF 第 11 页

of the Fujisaki-Okamoto Transformation,” in Theory of Cryptography - 15th International Conference, TCC 2017, Baltimore, MD, USA, November 12-15, 2017, Proceedings, Part I, ser. Lecture Notes in Computer Science, Y. Kalai and L. Reyzin, Eds., vol. 10677. Springer, 2017, pp. 341–371. \[Online\]. Available: https://doi.org/10. 1007/978-3-319-70500-2 12 \[10\] Y. Tu, P. He, C¸ . K. Koc¸, and J. Xie, “LEAP: Lightweight and 

### PDF 第 11 页

Efﬁcient Accelerator for Sparse Polynomial Multiplication of HQC,” IEEE Trans. Very Large Scale Integr. Syst., vol. 31, no. 6, pp. 892–896, 2023. \[Online\]. Available: https://doi.org/10.1109/TVLSI.2023.3246923 \[11\] P. He, Y. Tu, and J. Xie, “LOCS: LOw-Latency and ConStant-Timing 

### PDF 第 11 页

Implementation of Fixed-Weight Sampler for HQC,” 2023 IEEE International Symposium on Circuits and Systems (ISCAS), pp. 1– 5, 2023. \[Online\]. Available: https://api.semanticscholar.org/CorpusID: 260004183 \[12\] C. A. Melchor, J. Deneuville, A. Dion, J. Howe, R. Malmain, 

### PDF 第 11 页

V. Migliore, M. Nawan, and K. Nawaz, “Towards Automating Cryptographic Hardware Implementations: A Case Study of HQC,” in Code-Based Cryptography - 10th International Workshop, CBCrypto 2022, Trondheim, Norway, May 29-30, 2022, Revised Selected Papers, ser. Lecture Notes in Computer Science, J. Deneuville, 

### PDF 第 11 页

Ed., vol. 13839. Springer, 2022, pp. 62–76. \[Online\]. Available: https://doi.org/10.1007/978-3-031-29689-5 4 \[13\] S. Deshpande, M. Nawan, K. Nawaz, J. Szefer, and C. Xu, “Fast and 

### PDF 第 11 页

Efﬁcient Hardware Implementation of HQC,” IACR Cryptol. ePrint Arch., 2023. \[Online\]. Available: https://eprint.iacr.org/2022/1183 \[14\] M. Sch¨offel, J. Feldmann, and N. Wehn, “Code-based Cryptography 

### PDF 第 11 页

in IoT: A HW/SW Co-Design of HQC,” CoRR, vol. abs/2301.04888, 2023. \[Online\]. Available: https://doi.org/10.48550/arXiv.2301.04888 \[15\] M. Dworkin, “SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions,” Federal Inf. Process. Stds. (NIST FIPS), National Institute of Standards and Technology, Gaithersburg, MD, United States, \[Online\]. Available: https://doi.org/10.6028/NIST.FIPS. 202, (Last accessed on 4 Sept. 2023), 2015. \[16\] S. Lin and D. J. Costello Jr., Error control coding - fundamentals 

### PDF 第 11 页

and applications, ser. Prentice Hall computer applications in electrical engineering series. Prentice Hall, 1983. \[17\] E. D. Mastrovito, “VLSI Designs for Multiplication over Finite Fields 

### PDF 第 11 页

GF (2m),” in Applied Algebra, Algebraic Algorithms and Error- Correcting Codes, 6th International Conference, AAECC-6, Rome, Italy, July 4-8, 1988, Proceedings, ser. Lecture Notes in Computer Science, T. Mora, Ed., vol. 357. Springer, 1988, pp. 297–309. \[Online\]. Available: https://doi.org/10.1007/3-540-51083-4 67 \[18\] H. Fan and M. A. Hasan, “A survey of some recent bit-parallel 

### PDF 第 11 页

GF(2n) multipliers,” Finite Fields Their Appl., vol. 32, pp. 5–43, 2015. \[Online\]. Available: https://doi.org/10.1016/j.ffa.2014.10.008 \[19\] V. Y. Pan, “Methods of Computing Values of Polynomilas,” Russian 

### PDF 第 11 页

Mathematical Surveys, vol. 21, pp. 105 – 136, 1966. \[Online\]. Available: https://api.semanticscholar.org/CorpusID:250869179 \[20\] J. Massey, “Shift-register synthesis and BCH decoding,” IEEE Transac- 

### PDF 第 11 页

Codes,” IEEE Trans. Commun., vol. 63, no. 8, pp. 2741–2761, 2015. \[Online\]. Available: https://doi.org/10.1109/TCOMM.2015.2445759 \[22\] Y. Be’ery and J. Snyders, “Optimal soft decision block decoders 

### PDF 第 11 页

based on fast Hadamard transform,” IEEE Trans. Inf. Theory, vol. 32, no. 3, pp. 355–364, 1986. \[Online\]. Available: https: //doi.org/10.1109/TIT.1986.1057189 \[23\] G. Bertorni, J. Daemen, M. Peeters, and G. V. Assche, “The 

### PDF 第 11 页

Keccak reference,” \[Online\]. Available: https://keccak.team/ﬁles/ Keccak-reference-3.0.pdf, (Last accessed on 4 Sept. 2023), 2011. \[24\] G. Bertorni, J. Daemen, M. Peeters, G. V. Assche, and R. V. Keer, 

### PDF 第 11 页

to BIKE,” IACR Cryptol. ePrint Arch., p. 1631, 2021. \[Online\]. Available: https://eprint.iacr.org/2021/1631 \[26\] Q. Guo, C. Hlauschek, T. Johansson, N. Lahr, A. Nilsson, and R. L. 

### PDF 第 11 页

Schr¨oder, “Don’t Reject This: Key-Recovery Timing Attacks Due to Rejection-Sampling in HQC and BIKE,” IACR Trans. Cryptogr. Hardw. Embed. Syst., vol. 2022, no. 3, pp. 223–263, 2022. \[Online\]. Available: https://doi.org/10.46586/tches.v2022.i3.223-263 \[27\] FOSSi Foundation, “cocotb - coroutine-based cosimulation testbench en- 

### PDF 第 11 页

vironment for verifying VHDL and SystemVerilog RTL using Python,” \[Online\]. Available: https://www.cocotb.org, (Last accessed on 4 Sept. 2023), 2019. \[28\] R. Salemi and Siemens EDA, “PyUVM - Universal Veriﬁcation Method- 

