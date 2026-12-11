# Performance Analysis of Parameterizable HQC Hardware Architecture

[PDF](../../../2026/2026-SAC.pdf) · SHA-256 381f9596a91ce7c49dbfac0a0c448e0836b69b4e4d607030cd8f28397621058f

共 12 个表格区域、99 行、695 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2026-SAC-P003-F01 · PDF 第 3 页 · Table 1

Table 1 presents the HQC parameters that we will use in the rest of the

[原表](2026-SAC-P003-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 6. To support reproducibility, we make source at https://github.com/dbroy-iitk/HQC_SAC. 1.1 Paper Organization This paper is organized as follows. HQC primitives. Section 3 presents a | our implementation available as open Section 2 gives a brief background on the summary of the works related to HQC. |
| --- | --- | --- | --- |
| 2026-SAC-P003-F01-R001 |  | Section 4 gives a detailed description of | our hardware designs. Section 5 presents |

## 2026-SAC-P008-T01 · PDF 第 8 页 · Table 1

Table 1: Parameter sets for HQC. n is the length of the polynomial. n1 is the length

[原表](2026-SAC-P008-T01.png) · 提取方式 pdf_text

| 行号 | of vectors x, y. wr the encapsulation (compressed format) K is a shared key Instance Security | is the key.  / dkKEM /  is the with size n | weight 32 n1 | of = decapsulation bytes. Parameters n2 |  / ekKEM /  ω | vectors key. ωr | r1, r2, +  / cKEM /  k | e.  / seed /  + = Key  / ekKEM /  |  / ekKEM /  ⌈k/8⌉or ⌈n/8⌉+ and  / dkKEM /  | =  / seed /  Ciphertext | +  / dkKEM /  ⌈(n1n2)/8⌉+  / cKEM /  | ⌈n/8⌉is =  / seed /   / salt / . size†  / K /  |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SAC-P008-T01-R001 | HQC-1 NIST-1 | 17,669 | 46 | 384 | 66 | 75 | 128 | 2,241 | 2,321 | 32 | 4,433 | 32 |
| 2026-SAC-P008-T01-R002 | HQC-3 NIST-3 | 35,851 | 56 | 640 | 100 | 114 | 192 | 4,514 | 4,602 | 32 | 8,978 | 32 |
| 2026-SAC-P008-T01-R003 | HQC-5 NIST-5 | 57,637 | 90 | 640 | 131 | 149 | 256 | 7,237 | 7,333 | 32 | 14,421 | 32 |

## 2026-SAC-P010-T01 · PDF 第 10 页 · Table 2

Table 2: A brief comparison of key architectural features for our proposed de-

[原表](2026-SAC-P010-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| 2026-SAC-P010-T01-R001 | Table 2: A brief comparison of key architectural features for our proposed de- |
| 2026-SAC-P010-T01-R002 | signs against the related works. HW: Hardware; HW-SW: Hardware-Software |
| 2026-SAC-P010-T01-R003 | Codesign, HLS: High-Level Synthesis. |
| 2026-SAC-P010-T01-R004 | Multiplier BRAM- Max Data Width |
| 2026-SAC-P010-T01-R005 | Design Method Parametric |
| 2026-SAC-P010-T01-R006 | Type optimised Supported |
| 2026-SAC-P010-T01-R007 | \[4\] HLS HLS-generated No No 64 |
| 2026-SAC-P010-T01-R008 | \[12\] HW Sparse-Dense No No 128 |
| 2026-SAC-P010-T01-R009 | \[24\] HW-SW Sparse-Dense No No 64 |
| 2026-SAC-P010-T01-R010 | \[7\] SW Sparse-Dense No No 128 |
| 2026-SAC-P010-T01-R011 | \[23\] HW-SW FAFFT/NTT No No 32 |
| 2026-SAC-P010-T01-R012 | Ours HW Sparse-Dense Yes Yes Flexible |

## 2026-SAC-P012-T01 · PDF 第 12 页 · Table 3

Table 3: A comparison of area utilization with different types of memories.

[原表](2026-SAC-P012-T01.png) · 提取方式 pdf_text

| 行号 | Table 3: A comparison Instance | of area utilization W | with different types BRAM | of memories. LUTRAM |
| --- | --- | --- | --- | --- |
| 2026-SAC-P012-T01-R001 | HQC-1 | 128 | 4 | 1032 |
| 2026-SAC-P012-T01-R002 | HQC-1 | 512 | 14.5 | 1368 |
| 2026-SAC-P012-T01-R003 | HQC-1 | 1024 | 28.5 | 1368 |
| 2026-SAC-P012-T01-R004 | HQC-3 | 128 | 4 | 1720 |
| 2026-SAC-P012-T01-R005 | HQC-3 | 512 | 14.5 | 2732 |
| 2026-SAC-P012-T01-R006 | HQC-3 | 1024 | 28.5 | 2736 |
| 2026-SAC-P012-T01-R007 | HQC-5 | 128 | 4 | 2732 |
| 2026-SAC-P012-T01-R008 | HQC-5 | 512 | 14.5 | 2732 |
| 2026-SAC-P012-T01-R009 | HQC-5 | 1024 | 28.5 | 2736 |

## 2026-SAC-P015-T01 · PDF 第 15 页 · Table 4

Table 4: Comparison of Area and Timing for the poly_mult module for

[原表](2026-SAC-P015-T01.png) · 提取方式 pdf_text

| 行号 | HQC-1. All xc7a200tfbv484-3 eSlices = Design W | our experiments FPGA max{LUT/4 LUT | are chip. + 128 Area FF | performed Note for ∗BRAM + BRAM | targeting calculating 100 ∗DSP, eSlices | the Artix area overhead, FF/8} Time Fmax(MHz) | 7 board we have Cycles | with used AT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SAC-P015-T01-R001 | \[12\] | 1,439 | 496 | 4 | 760 | 238 | 9,374 | 29 |
| 2026-SAC-P015-T01-R002 | Ours 128 | 1,865 | 482 | 0 | 467 | 211 | 9,579 | 21 |
| 2026-SAC-P015-T01-R003 | \[12\] | 5,234 | 628 | 7.5 | 2,058 | 192 | 4,855 | 52 |
| 2026-SAC-P015-T01-R004 | Ours | 2,316 | 861 | 0 | 579 | 210 | 4,956 | 13 |
| 2026-SAC-P015-T01-R005 | \[12\] | 11,457 | 894 | 14.5 | 4,314 | 179 | 2,527 | 61 |
| 2026-SAC-P015-T01-R006 | Ours | 3,052 | 1618 | 0 | 763 | 211 | 2,611 | 9 |
| 2026-SAC-P015-T01-R007 | \[12\] | 25,235 | 1,936 | 28.5 | 9,158 | 150 | 1,397 | 85 |
| 2026-SAC-P015-T01-R008 | Ours | 4,579 | 3,146 | 0 | 1,145 | 206 | 1,472 | 8 |

## 2026-SAC-P016-T01 · PDF 第 16 页 · Table 5

Table 5: Comparison of Area and Timing for the poly_mult module for

[原表](2026-SAC-P016-T01.png) · 提取方式 pdf_text

| 行号 | HQC-5. All xc7a200tfbv484-3 eSlices = Design W | our experiments FPGA max{LUT/4 LUT | are chip. + 128 Area FF | performed Note for ∗BRAM + BRAM | targeting calculating 100 ∗DSP, eSlices | the Artix area overhead, FF/8} Time Fmax(MHz) | 7 board we have Cycles | with used AT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SAC-P016-T01-R001 | \[12\] | 1,448 | 474 | 4 | 874 | 245 | 59,476 | 212 |
| 2026-SAC-P016-T01-R002 | \[7\] 128 | 5,101 | 3,903 | 11 | 2,684 | 233 | 15,057 | 173 |
| 2026-SAC-P016-T01-R003 | Ours | 3,913 | 491 | 0 | 978 | 218 | 60,058 | 269 |
| 2026-SAC-P016-T01-R004 | \[12\] | 5,201 | 606 | 7.5 | 2,260 | 202 | 30,114 | 336 |
| 2026-SAC-P016-T01-R005 | Ours | 4,268 | 867 | 0 | 1,067 | 226 | 30,358 | 143 |
| 2026-SAC-P016-T01-R006 | \[12\] | 11,573 | 866 | 14.5 | 4,749 | 179 | 15,254 | 404 |
| 2026-SAC-P016-T01-R007 | Ours | 4,495 | 1627 | 0 | 1,124 | 232 | 15,442 | 75 |
| 2026-SAC-P016-T01-R008 | \[12\] | 30,126 | 1,889 | 28.5 | 11,179 | 150 | 7,890 | 588 |
| 2026-SAC-P016-T01-R009 | Ours | 5,972 | 3,155 | 0 | 1,493 | 213 | 8,070 | 56 |

## 2026-SAC-P019-T01 · PDF 第 19 页 · Table 7

Table 7: Comparison of Area and Timing for the keygen module for

[原表](2026-SAC-P019-T01.png) · 提取方式 pdf_text

| 行号 | HQC-1. All with max{LUT/4 Design W | our experiments xc7a200tfbv484-3 + 128 ∗BRAM Logic† LUT DSP | are FPGA chip. + 100 Memory† FF | performed Note ∗DSP, BRAM | that FF/8}. eSlices | targeting we have Fmax (MHz) | the Artix used Timing Cycles | 7 eSlices Time (ms) | board = AT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SAC-P019-T01-R001 | HLS∗\[4\] | 11,484 | 8,798 | 6.0 | 3,639 | 150 | 40,427 | 0.269 | 980 |
| 2026-SAC-P019-T01-R002 | HLS \[4\] | 4,676 | 9,544 | 6.0 | 1,937 | 130 | 626,589 | 4.819 | 9,336 |
| 2026-SAC-P019-T01-R003 | HW \[12\] | 4,145 | 2,128 | 13.5 | 2,765 | 179 | 33,438 | 0.186 | 584 |
| 2026-SAC-P019-T01-R004 | HW \[7\] | 6,827 | 5,444 | 20.0 | 4,267 | 208 | 6,203 | 0.029 | 127 |
| 2026-SAC-P019-T01-R005 | HW \[19\] | 2,813 | 1,318 | 10.0 | 1,984 | 172 | 16,188 | 0.094 | 186 |
| 2026-SAC-P019-T01-R006 | Ours | 2,754 | 1,243 | 10.5 | 2,433 | 186 | 11,922 | 0.064 | 156 |
| 2026-SAC-P019-T01-R007 | Ours 256 | 3,717 | 4 1,878 | 14 | 3122 | 193 | 7,299 | 0.037 | 118 |
| 2026-SAC-P019-T01-R008 | Ours 512 | 5,400 | 4 3,424 | 21 | 4438 | 190 | 4,954 | 0.026 | 115 |
| 2026-SAC-P019-T01-R009 | Ours 1024 | 6,946 | 4 5,987 | 35 | 6,217 | 184 | 3,815 | 0.020 | 137 |

## 2026-SAC-P020-F01 · PDF 第 20 页 · Table 8

Table 8 summarizes the implementation results for our encapsulation mod-

[原表](2026-SAC-P020-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | uration. As exploits the tion, namely Table 8 ule alongside the standard better | shown h resource | in Algorithm 2 and discussed in Section 4.3, this parallelism independent polynomial multiplications within the encrypt opera- · r2 and s · r2, which can be computed concurrently. summarizes the implementation results for our encapsulation mod- comparisons with prior implementations. Both design variants, configuration and the parallel multiplication configuration achieve utilization and timing compared to existing work, with our |
| --- | --- | --- | --- | --- |
| 2026-SAC-P020-F01-R001 |  | W = 256, | 512, | 1024 designs representing the fastest reported implementation |

## 2026-SAC-P021-F01 · PDF 第 21 页 · Table 8

Table 8 ： Comparison 0f Area and Timing for the mo dule for

[原表](2026-SAC-P021-F01.png) · 提取方式 pdf_text

| 行号 | with Design | xc7a200tfbv484-3 max{LUT/4 + 128 W Logic† LUT Designs | ∗BRAM DSP with | FPGA + 100 Memory† FF no | chip. Note ∗DSP, BRAM Key | that FF/8}. eSlices Compression | we have Fmax (MHz) Support | used Timing Cycles | eSlices Time (ms) | = AT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SAC-P021-F01-R001 | HLS∗\[4\] | 16,487 | - | 13,390 | 10 | 5,402 | 152 | 89,110 | 0.586 | 3,166 |
| 2026-SAC-P021-F01-R002 | HLS \[4\] | 9,544 | - | 9,544 | - | 2,122 | 129 | 1,482,332 | 11.49 | - |
| 2026-SAC-P021-F01-R003 | HW \[12\] | 4,145 | 4 | 2128 | 13.5 | 2,765 | 179 | 33438 | 0.286 | 591 |
| 2026-SAC-P021-F01-R004 | HW \[7\] | 7,064 | - | 6,378 | 20 | 4,326 | 168 | 13,314 | 0.079 | 343 |
| 2026-SAC-P021-F01-R005 | Ours | (S) 4,316 | 4 | 2,611 | 13.5 | 3,207 | 189 | 27,371 | 0.144 | 464 |
| 2026-SAC-P021-F01-R006 | Ours | (P) 6,323 | 4 | 3,109 | 11.5 | 3,053 | 187 | 16,212 | 0.086 | 299 |
| 2026-SAC-P021-F01-R007 | Ours | (S) 8,921 | 4 | 9,648 | 15.5 | 4,215 | 180 | 16,745 | 0.093 | 429 |
| 2026-SAC-P021-F01-R008 | Ours | (P) 11,501 | 4 | 10,526 | 11.5 | 4,348 | 180 | 10,899 | 0.060 | 287 |
| 2026-SAC-P021-F01-R009 | Ours | (S) 12,250 | 4 | 11,693 | 19 | 5,495 | 188 | 11,356 | 0.060 | 356 |
| 2026-SAC-P021-F01-R010 | Ours | (P) 15,721 | 4 | 13,316 | 11.5 | 5,403 | 166 | 8,205 | 0.049 | 287 |
| 2026-SAC-P021-F01-R011 | Ours | (S) 18,209 | 4 | 15,782 | 26 | 7,881 | 185 | 8,738 | 0.047 | 391 |
| 2026-SAC-P021-F01-R012 | Ours | (P) 24,007 | 4 | 18,962 | 11.5 | 7,474 | 172 | 6,896 | 0.040 | 315 |

## 2026-SAC-P022-F01 · PDF 第 22 页 · Table 9

Table 9 ： Comparison 0f Area and Timing for the decap mo dule for

[原表](2026-SAC-P022-F01.png) · 提取方式 pdf_text

| 行号 | with Design | xc7a200tfbv484-3 max{LUT/4 + 128 W Logic† LUT Designs | ∗BRAM DSP | FPGA + 100 Memory† FF with no | chip. Note ∗DSP, BRAM Key | that FF/8}. eSlices Compression | we Fmax (MHz) Support | have used Timing Cycles | eSlices Time (ms) | = AT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SAC-P022-F01-R001 | HLS∗\[4\] | 18,739 | - | 15,243 | 18 | 6,989 | 152 | 193,082 | 1.270 | 8,877 |
| 2026-SAC-P022-F01-R002 | HLS§ | \[4\] 9,544 | - | 9,544 | 21 | 5,074 | 130 | 2,152,313 | 16.55 | 84,006 |
| 2026-SAC-P022-F01-R003 | HW | \[12\] 8,984 | 4 | 6,596 | 20.5 | 5,270 | 172 | 48,212 | 0.280 | 1,586 |
| 2026-SAC-P022-F01-R004 | HW \[7\] | 13,327 | - | 9,488 | 20.5 | 5,956 | 167 | 19,880 | 0.119 | 738 |
| 2026-SAC-P022-F01-R005 | Ours | (S) 128 9,182 | 4 | 7,477 | 16.5 | 4,808 | 186 | 42,282 | 0.227 | 1,075 |
| 2026-SAC-P022-F01-R006 | Ours | (P) 10,991 | 4 | 7,675 | 14.5 | 5,004 | 186 | 31,123 | 0.167 | 837 |
| 2026-SAC-P022-F01-R007 | Ours | (S) 14,392 | 4 | 14,745 | 18.5 | 5,966 | 185 | 26,668 | 0.144 | 917 |
| 2026-SAC-P022-F01-R008 | Ours | (P) 16,906 | 4 | 15,596 | 14.5 | 6,083 | 187 | 20,842 | 0.111 | 722 |
| 2026-SAC-P022-F01-R009 | Ours | (S) 18,986 | 4 | 17,776 | 22 | 7,563 | 186 | 18,879 | 0.105 | 808 |
| 2026-SAC-P022-F01-R010 | Ours | (P) 22,265 | 4 | 19,403 | 14.5 | 7,822 | 176 | 15,628 | 0.089 | 694 |
| 2026-SAC-P022-F01-R011 | Ours | (S) 26,605 | 4 | 23,903 | 29 | 10,364 | 186 | 14,937 | 0.080 | 864 |
| 2026-SAC-P022-F01-R012 | Ours | (P) 32,578 | 4 | 27,068 | 14.5 | 10,001 | 160 | 13,095 | 0.081 | 851 |

## 2026-SAC-P023-F01 · PDF 第 23 页 · Table 9

Table 9 summarizes the implementation results for our decapsulation mod-

[原表](2026-SAC-P023-F01.png) · 提取方式 pdf_text

| 行号 | parallel, to be Table 9 ule alongside capsulation attributable to parallel multipliers. with increasing | utilized within summarizes the comparisons with results, BRAM the elimination Furthermore, W, while clock | decapsulation as well. implementation results for our decapsulation mod- prior implementations. Consistent with the en- utilization remains constant as W increases, again of W dependent BRAMs through the use of resource utilization exhibits sublinear growth cycle counts decrease substantially. Overall, the |
| --- | --- | --- | --- |
| 2026-SAC-P023-F01-R001 | configurations | with W = 256, | 512 deliver optimal Area-Time Products, repre- |

## 2026-SAC-P024-T01 · PDF 第 24 页 · Table 10

Table 10: Comparison of Area and Timing for the Unified Design for

[原表](2026-SAC-P024-T01.png) · 提取方式 pdf_text

| 行号 | HQC-1. All with the max{LUT/4 + Design W | our xc7a200tfbv484-3 128 ∗BRAM Logic LUT Designs | experiments + DSP with | are FPGA 100 Memory FF no | chip. ∗DSP, BR Key | performed Note FF/8}. eSlices Compression | targeting that we Fmax (MHz) | the have used Timing KCycles KG/E/D Support | Artix 7 eSlices Time (ms) | board = AT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SAC-P024-T01-R001 | HS-HLS \[4\] | 20,169 | - | 9,544 | 25 | 8,243 | 148 | 40/90/190 | 1.756 | 14,474 |
| 2026-SAC-P024-T01-R002 | Bal-HW \[12\] | 13,865 | 8 | 6,897 | 22 | 6,283 | 164 | 20/30/50 | 0.609 | 3,286 |
| 2026-SAC-P024-T01-R003 | HS-HW \[12\] | 15,214 | 8 | 7,293 | 24 | 6876 | 178 | 20/20/40 | 0.449 | 3,087 |
| 2026-SAC-P024-T01-R004 | HW \[6\] | 26,561 | 0 | 13,636 | 28 | 12,471 | 143 | - | 0.249 | 3,105 |
| 2026-SAC-P024-T01-R005 | HW \[19\] | 19,794 | 0 | 11,079 | 68 | 13,653 | 178 | 70/20/40 | 0.730 | 9,966 |
| 2026-SAC-P024-T01-R006 | HW-SW \[25\] | 8,000 |  | 2,400 | 3 | 2,384 | 100 | 56/131/557 | 7.440 | 17,736 |
| 2026-SAC-P024-T01-R007 | Ours (S) | 12,619 | 8 | 4,739 | 24 | 7,027 | 166 | 12/27/42 | 0.487 | 3,422 |
| 2026-SAC-P024-T01-R008 | Ours (P) | 14,403 | 8 | 4,975 | 22 | 7,217 | 166 | 12/16/31 | 0.355 | 2,562 |
| 2026-SAC-P024-T01-R009 | Ours (S) | 17,706 | 8 | 12,192 | 29.5 | 9,003 | 166 | 7/17/ 27 | 0.307 | 2,763 |
| 2026-SAC-P024-T01-R010 | Ours (P) | 20,316 | 8 | 13,051 | 25.5 | 9,143 | 166 | 7/11/21 | 0.234 | 2,139 |
| 2026-SAC-P024-T01-R011 | Ours (S) | 22,848 | 8 | 15,804 | 40 | 11,632 | 166 | 5/11/19 | 0.210 | 2,442 |
| 2026-SAC-P024-T01-R012 | Ours (P) | 26,802 | 8 | 17,430 | 32.5 | 11,661 | 162 | 5/8/16 | 0.179 | 1,997 |
| 2026-SAC-P024-T01-R013 | Ours (S) | 30,384 | 8 | 22,451 | 61 | 16,204 | 167 | 4/9/15 | 0.167 | 2,706 |
| 2026-SAC-P024-T01-R014 | Ours (P) | 36,193 | 8 | 25,623 | 46.5 | 15,801 | 161 | 4/7/13 | 0.149 | 2,354 |
| 2026-SAC-P024-T01-R015 | Ours (S) | 12,619 | 8 | 4,739 | 24.0 | 7,027 | 166 | 12/29/44 | 0.513 | 3,601 |
| 2026-SAC-P024-T01-R016 | Ours (P) | 14,403 | 8 | 4,975 | 22.0 | 7,217 | 166 | 12/18/33 | 0.378 | 2,728 |
| 2026-SAC-P024-T01-R017 | Ours (S) | 17,706 | 8 | 12,192 | 29.5 | 9,003 | 166 | 7/18/29 | 0.327 | 2,940 |
| 2026-SAC-P024-T01-R018 | Ours (P) | 20,316 | 8 | 13,051 | 25.5 | 9,143 | 166 | 7/12/23 | 0.256 | 2,343 |
| 2026-SAC-P024-T01-R019 | Ours (S) | 22,848 | 8 | 15,804 | 40.0 | 11,632 | 166 | 5/13/21 | 0.233 | 2,711 |
| 2026-SAC-P024-T01-R020 | Ours (P) | 26,802 | 8 | 17,430 | 32.5 | 11,661 | 162 | 5/10/18 | 0.199 | 2,324 |
| 2026-SAC-P024-T01-R021 | Ours (S) | 30,384 | 8 | 22,451 | 61.0 | 16,204 | 167 | 4/10/17 | 0.186 | 3,007 |
| 2026-SAC-P024-T01-R022 | Ours (P) | 36,193 | 8 | 25,623 | 46.5 | 15,801 | 161 | 4/8/15 | 0.170 | 2,680 |

## 正文指标与公式原文

### PDF 第 1 页

Nishant Pandey*1, Sanjay Deshpande*2, Dixit Dutt Bohra3, Debapriya Basu Roy1, Dip Sankar Banerjee3, and Jakub Szefer2 

### PDF 第 1 页

Abstract. This work presents a constant-time hardware design for HQC (Hamming Quasi-Cyclic), a code-based key encapsulation mechanism se- lected for standardization by NIST’s Post-Quantum Cryptography pro- cess. While existing hardware implementations of HQC have achieved limited performance due to area constraints, our work demonstrates that high performance can be attained with minimal hardware over- head using higher datawidth. We present a fully parameterizable, flexible data width, hardware design, configurable for both performance targets and security levels, implementing HQC key generation, encapsulation, and decapsulation in Verilog for FPGA deployment. The three opera- tional modules share a common SHAKE256 hash core to minimize area overhead while maintaining throughput. Our design significantly out- performs existing HQC hardware implementations in terms of latency, while achieving a similar or smaller value of the area-time (AT) prod- uct compared to existing implementations. The improved performance results from the optimizations introduced in the sparse polynomial mul- tiplier and fixed weight vector generator modules. We achieve upto 35% improvement in the AT product when compared to other most efficient unified HQC hardware designs in the literature. For our fastest configu- ration targeting HQC-1 (the L1 security level), key generation completes in 0.020 ms, encapsulation in 0.040 ms, and decapsulation in 0.081 ms when implemented on a Xilinx Artix 7 FPGA, showcasing a 40% improvement in latency when compared against the fastest design, while maintaining a competitive area footprint. 

### PDF 第 2 页

The advent of quantum computing poses a significant threat to modern crypto- graphic systems, particularly public-key algorithms such as RSA and ECC \[13, 18, 21, 27\]. These widely deployed schemes derive their security from the com- putational intractability of integer factorization and discrete logarithm prob- lems, assumptions that hold for classical computers but become vulnerable in the presence of sufficiently powerful quantum machines. In anticipation of this risk, researchers and cryptographers have proposed post-quantum cryptographic (PQC) algorithms designed to remain secure against both classical and quan- tum attacks. Recognizing the urgency, the National Institute of Standards and Technology (NIST) has led a multi-year effort to standardize PQC \[22\]. Among the candidates selected for standardization is the Hamming Quasi-Cyclic (HQC) algorithm, a code-based key encapsulation mechanism that was officially selected by NIST in March 2025 as the fifth post-quantum standard. With HQC now selected for standardization, its deployment in real-world applications has become a critical consideration. Hardware implementations of HQC are particularly important for applications requiring high throughput, low latency, or operation in resource-constrained environments. To date, sev- eral hardware implementations of HQC have been reported in the literature, in- cluding both high-level synthesis (HLS) based designs \[1,4\], Hardware–Software codesign based implementations \[24\], and purely hand-optimized RTL implemen- tations \[6, 7, 12, 19\] targeting FPGAs. However, existing designs predominantly focus on achieving either high-speed performance or compact area utilization as fixed design objectives, lacking the flexibility to dynamically trade off between performance and resource utilization within the same architecture. This limita- tion poses challenges for practical deployment scenarios where system require- ments may vary. Addressing this flexibility gap constitutes the primary focus of our work. In our work, we address this limitation by proposing a highly parameterizable HQC architecture that allows for seamless scaling across the throughput-area trade-off space. Specifically, we move beyond fixed-objective designs by intro- ducing a hardware architecture where the datapath width (W) is a synthesis- time parameter, enabling the same design architecture to target either ultra- compact footprints or high-performance systems. The core of our solution lies in breaking the fundamental timing and area bottlenecks that traditionally plague wide-bus implementations of HQC. By redesigning the polynomial multiplication stage with pipelining, our architecture minimizes critical path delays, allowing for seamless scaling toward more demanding performance targets. Furthermore, while most prior implementations rely on Block RAM (BRAM) for storing and accumulating polynomial products, we transition to a distributed memory (LU- TRAM) architecture for the accumulation stages. This shift is critical for scaling the design to high-performance 1024-bit configurations. By utilizing LUTRAM, we mitigate the rapid escalation of BRAM consumption typically seen as the datapath width (W) increases, ensuring that the area overhead remains man- 

### PDF 第 3 页

– We introduce a parameter W that represents the width of the datapath, which inherently helps is scaling the time and area of the design. – Our design supports all three security levels (HQC-1, HQC-3, HQC-5) specified in \[15\]. 2. We implement all three cryptographic primitives, key generation, encapsu- lation, and decapsulation, which can operate as standalone modules or as a unified architecture with shared components to minimize overall area uti- lization. 3. We propose an improved sparse-dense polynomial multiplication unit that achieves up to 67% better performance in terms of Area-Time (AT) product compared to the implementations presented in \[7,12\]. 4. We further propose a faster, improved Fixed-Weight Vector generation mod- ule that improves the performance of \[12\]’s design by 6.7–13× across different parameter sets. 5. Our unified HQC hardware design achieves a 11–35% reduction in AT prod- uct compared to previously reported designs, demonstrating superior effi- ciency across the performance-area trade-off space. 6. To support reproducibility, we make our implementation available as open source at https://github.com/dbroy-iitk/HQC_SAC. 

### PDF 第 3 页

Hamming Quasi-Cyclic (HQC) is a code-based Key Encapsulation Mechanism (KEM) that achieves IND-CCA2 security under the hardness assumption of the Quasi-Cyclic Syndrome Decoding (QCSD) problem \[15\]. A distinguishing fea- ture of HQC is that, unlike many code-based cryptosystems, it does not rely on the indistinguishability of structured codes from random codes. The construc- tion follows a standard paradigm: an underlying IND-CPA secure Public Key Encryption (PKE) scheme \[3\] is transformed into an IND-CCA2 secure KEM via the HHK transform \[17\]. Table 1 presents the HQC parameters that we will use in the rest of the paper. We also tabulate the key and ciphertext sizes for reference. 

### PDF 第 4 页

The HQC scheme operates in two layers: the underlying Public Key Encryption (PKE) layer and the IND-CCA2 secure KEM layer. The following algorithms reflect the updated specification incorporating the hardware-friendly sampling order and salted Fujisaki-Okamoto transform. 

### PDF 第 4 页

Encryption: To encrypt a message m using HQC.PKE.Encrypt, the sender first regenerates the vector h from the public seed seedPKE.ek. The message is en- coded into a codeword using the concatenated code C (combining Reed-Solomon and Reed-Muller codes). The algorithm then uses the input randomness θ to sam- ple three sparse error vectors: r1, r2 (both of weight ωr), and e (of weight ωe). To optimize hardware performance, these are sampled in the specific order r2, e, then r1. The ciphertext c = (u, v) is constructed by computing u = r1 +h·r2 and masked using the syndrome as v = C.Encode(m) + s · r2 + e. 

### PDF 第 5 页

Decryption: The decryption process (HQC.PKE.Decrypt) recovers the message by removing the masking term using the private key. The receiver first regener- ates the sparse vector y from the secret seed seedPKE.dk. Given the ciphertext (u, v), the algorithm computes the vector v′ = v −u · y. Due to the commu- tative property of the ring, this operation isolates the encoded message plus a manageable error term e′ = x · r2 −r1 · y + e. Finally, the decoding algorithm of C is applied to v′ to correct these errors and return the original plaintext m. 

### PDF 第 6 页

1: m ←{0, 1}k ▷Sample message uniformly 2: salt ←{0, 1}128 ▷Sample random salt 3: (K, θ) ←G(H(ekKEM) ∥m ∥salt) ▷Derive K and θ together 4: cPKE ←HQC.PKE.Encrypt(ekKEM, m, θ) 5: cKEM ←(cPKE, salt) 6: return (K, cKEM) 

### PDF 第 6 页

Dong et al. \[14\] present a detailed profiling study of HQC-1 software reference implementation, analyzing the distribution of computational costs across dif- ferent operations. Their results reveal that polynomial multiplication accounts for over 70% of the cycle count in each primitive, making it the primary opti- mization target for improving overall performance. Additionally, prior hardware 

### PDF 第 7 页

implementations \[12\] identify fixed-weight vector generation as the second largest contributor to cycle count, owing to its inherently sequential nature. Accordingly, our work prioritizes the optimization of these two operations, detailed in Sec- tions 4.1 and 4.2, respectively. Furthermore, we schedule operations to maximize hardware parallelism, as discussed in Sections 4, 5. 

### PDF 第 7 页

Memory Hierarchy and Accumulation A critical design decision is the storage of intermediate polynomial results. The large operand sizes (n ≈17–57 Kbits) typically necessitate Block RAM (BRAM). However, BRAMs have lim- ited read/write ports, creating a bottleneck when attempting to parallelize ac- cumulation. To achieve high-performance scaling, architectures must consider alternative storage strategies, such as distributed memory (LUTRAM), which allows for higher bandwidth at the cost of logic resources. This trade-off be- tween memory density (BRAM) and access bandwidth (LUTRAM) is central to optimizing the Area-Time Product (AT). 

### PDF 第 7 页

Note on Key Compression The latest HQC specification \[15\] introduces a compressed format for public and secret keys. While this reduces storage re- quirements, it incurs computational overhead, as the full keys must be expanded 

### PDF 第 8 页

from their respective seeds prior to encryption and decryption, as shown in Al- gorithm 2 and Algorithm 3. Our implementation adheres to this latest specification and supports key compression. To enable fair comparison with existing works \[1,4,6,7,12,19,24\] that do not support this feature, we report results for both configurations, with and without key compression. To the best of our knowledge, our design is the first hardware implementation to support the newly introduced key compression mechanism. 

### PDF 第 8 页

Since HQC’s evaluation in the NIST standardization process, several hardware implementations \[1, 4, 6, 7, 12, 19, 24\] have been proposed, spanning high-level synthesis (HLS), hardware-software codesign, and fully hand-optimized designs. As discussed in Section 2, profiling of the reference software implementation reveals that polynomial multiplication constitutes the primary timing bottleneck across all three primitives. Consequently, the hardware implementations in the literature employ various techniques to address this computational challenge. The first hardware implementation was proposed by the authors of HQC themselves using an HLS-based approach \[1\]. Their design combines Karatsuba and Toom-Cook methods \[9\] for polynomial multiplication, achieving speedup over the software implementation but at considerable area cost. A subsequent HLS implementation by \[4\] improved upon this work, offering modest gains in both timing and area efficiency. The first fully hand-optimized implementation was introduced by Deshpande et al. \[12\], who proposed a synthesis-time parameterizable design supporting multiple security levels. Their key optimization leverages the observation that in all polynomial multiplications across HQC’s primitives, at least one operand is a sparse polynomial, enabling an efficient sparse-dense multiplication strat- egy. This approach achieved significant speedup over prior HLS implementa- tions while substantially reducing area overhead. The authors presented two de- 

### PDF 第 9 页

sign variants: a balanced configuration employing a single polynomial multiplier shared across all primitives, and a high-speed configuration utilizing two multi- pliers to exploit independent polynomial multiplications in both encapsulation and decapsulation. Building on this work, Schöffel et al. \[24\] proposed a hardware-software code- sign approach that implements sparse-dense polynomial multiplication in pro- grammable logic while executing the remaining operations on a processor. Al- though sparse-dense multiplication provides computational benefits, the overall performance of this design falls short of pure hardware implementations due to data transfer overhead between the processing system and the hardware accel- erator. Antognazza et al. \[7\] subsequently proposed a fully hand-optimized imple- mentation that also employs sparse-dense polynomial multiplication while addi- tionally supporting runtime switching among all parameter sets. In more recent work \[6\], the same authors further optimized their design by introducing multiple lanes for independent shift operations within the polynomial multiplier. This en- hancement yields significant speedup compared to prior implementations, albeit at the cost of increased area and memory utilization. It is also worth noting that Antognazza et al. \[7\] identified that reordering the fixed-weight vector generation process enables parallelization of polynomial multiplication across key genera- tion, encapsulation, and decapsulation. The most recent HQC specification \[15\] was subsequently updated to incorporate this optimization. In addition to the aforementioned works, a natural question that arises in this context is whether Number Theoretic Transform (NTT) or Fast Fourier Trans- form (FFT)-based multiplication can be applied to achieve further speedup. One fundamental limitation is that, as described in Section 2, all arithmetic opera- tions in HQC are performed over F2, and NTT-style multiplication requires the underlying finite field to possess special roots of unity. Chen et al. \[10\] proposed a workaround using Frobenius Additive FFTs (FAFFTs) \[20\] in the context of BIKE \[8\], wherein binary polynomials are converted to a Cantor basis represen- tation before applying FFT-based operations. However, the overhead introduced by basis conversion, combined with the FFT computations, diminishes the po- tential gains, rendering this approach less effective than expected. This technique was subsequently implemented in hardware by Ras et al. \[23\], though the inher- ent overhead limitations persist. The architectural details of our work and comparisons with prior implemen- tations are summarized in Table 2. We present a fully parameterizable HQC architecture designed to support all security levels specified in \[15\], while en- abling systematic exploration of the time-area trade-off space. Specifically, we introduce a performance parameter W that determines the datapath width. Central to our design is a sparse-dense polynomial multiplication unit. A key architectural distinction from prior implementations is our use of distributed memory (LUTRAM) rather than Block RAM (BRAM) for polynomial accumu- lation. This design choice proves critical for scaling to high-performance con- figurations with wide datapaths, as it mitigates the rapid increase in BRAM 

### PDF 第 10 页

utilization that typically accompanies larger values of W, thereby maintaining manageable area overhead. While our architecture supports arbitrary datapath widths, we evaluate con- figurations with W = 128, 256, 512, and 1024 in this work. To ensure a fair comparison with prior implementations, we construct analogous design variants. First, in Tables 7 to 9, we compare standalone modules for key generation, encap- sulation, and decapsulation against designs that similarly provide independent primitives. Subsequently, in Table 10, we compare our unified design, which in- tegrates all primitives and shares common modules across operations, against comparable unified implementations from the literature. In both cases, several of our W configurations achieve superior performance in terms of timing, area (logic and memory resources), and Area-Time Product. Our work moves beyond fixed-objective designs by introducing a unified ar- chitecture with a synthesis-time configurable performance parameter W. This parameterizability enables a single hardware design to address diverse deploy- ment scenarios, ranging from ultra-compact implementations targeting mini- mal resource utilization to high-throughput configurations optimized for perfor- mance. 

### PDF 第 11 页

We first discuss the polynomial multiplication module used across the keygen, encapsulation and decapsulation stages in HQC. The polynomial multiplication step can be seen as a cyclic convolution between two polynomials with n com- ponents in F2, where one of the polynomials is sparse, with a fixed weight w. Mathematically, if a(X), b(X) are the input polynomials in F2 and b is sparse with hamming weight = w, then their product is given as c(X) = a(X) · b(X) mod (Xn −1). 

### PDF 第 11 页

Existing Architectures: Most designs in the literature follow a standard ‘shift- and-add’ approach by storing only the non-zero indices of the sparse polynomial and correspondingly shifting the dense polynomial by these indices. The final product is obtained by XORing all the shifted copies and performing an inter- leaved reduction to reduce the product modulo (Xn −1). Due to the sparse structure of HQC polynomials, this approach is a more efficient approach com- pared to schoolbook or Karatsuba-based methods. As the value of n is large in HQC (Table 1), a simple register-based shifter would consume a huge amount of hardware resources. To circumvent this, a more scalable Block RAM-based sequential variable shifter is used, where the dense polynomial is loaded into the BRAM in chunks, and a small barrel rotator assists in performing the shifts. Thus, the dense shifts are performed using the BRAM addressing and loading sequences in chunks, while the fine intra-chunk shifts are performed using a com- binatorial circuit, the barrel rotator. \[12\] perform fine rotations by concatenating two adjacent memory words of width W, shifting the resulting 2W-bit vector by i bits, and extracting the upper W bits. However, their implementation suffers from linear complexity because it resolves these shifts using bit-wise comparisons rather than a logarithmic structure. \[7\] propose a pipelined barrel rotation unit, which improves the operating frequency. They also utilise a memory organization with l read ports to parallelize the addition operation by using l = 4 shifters in parallel. This improves the overall multiplication latency at the cost of increased area and total BRAM count. 

### PDF 第 11 页

Proposed Optimization Strategy: The first major optimization is with respect to the utilization of the storage unit where the results are accumulated. As dis- cussed, existing designs utilize BRAMs for this purpose. However, a notable downside arises with using BRAMs when we scale the RAM-Width W. For higher values of W, the RAM-Depth, given by ⌈n/W⌉effectively decreases. How- ever, BRAM primitives have a rigid aspect ratio with a maximum native port width (e.g., 36 bits for Xilinx 7-Series \[28\]). When the design parameter W exceeds this native width, the synthesis tool must instantiate multiple physi- cal BRAMs in parallel to satisfy the interface bandwidth. Because the required depth D is shallow at high widths, the vast majority of the storage capacity in these parallel BRAMs remains unused. Thus, the existing architectures suffer from the abrupt increase in overhead due to the significant increase in BRAM count for higher datawidths. 

### PDF 第 12 页

Table 3: A comparison of area utilization with different types of memories. 

### PDF 第 12 页

Instance W BRAM LUTRAM HQC-1 128 4 1032 HQC-1 512 14.5 1368 HQC-1 1024 28.5 1368 

### PDF 第 12 页

To overcome these inefficiencies, we propose a design based on Distributed Memories (LUTRAMs). We use a dual port distributed LUTRAM with 2 reads and one write port. The advantage is that we can get less overhead and better frequencies compared to a BRAM \[5\] when using a distributed memory and avoid any underutilisation. Table 3 summarises the comparison with using BRAM versus using LUTRAM for the accumulator for different HQC instances. Note that, typically for AMD-Xilinx based FPGA design, a single BRAM is considered to have a overhead of 128 logic slices, where each logic slice contains 4 LUTs. Since the total number of bits that we have to store is constant (≈n), the total number of LUTs needed to organise this memory does not change significantly even as we increases W. On the contrary, since BRAMs cannot trade Depth for Width beyond a certain point, increasing W forces us to have multiple BRAMs which in turn increases the overhead significantly. For example, with W = 128, the equivalent overhead due to the BRAM based memory are given as 4×128×4 = 2048 (since 1 BRAM ≈128 Slices ≈512 LUTs), whereas, the distributed memory requires only 1032 LUTs. For W = 1024, the difference is much more significant, where overhead of BRAM-based memory is 14592 equivalent LUTs, whereas the distributed memory requires only 1368 LUTs. 

### PDF 第 12 页

W increments. In the first clock cycle, the module performs a "coarse" shift. This stage shifts the 2W- bit concatenated input by large increments based on the most significant bits of 

### PDF 第 13 页

// Stage 1: Coarse Shift (Cycle 1) 4: Vmid ←Vin ≪(Scoarse × R) 5: Pipeline_Reg ←{Vmid, Sfine} 

### PDF 第 13 页

// Stage 2: Fine Shift (Cycle 2) 6: Vout ←Vmid ≪Sfine 7: return Vout\[2W −1 : W\] 

### PDF 第 13 页

W + Sfine, where Scoarse is determined by the upper k/2 bits and Sfine by the lower k/2 bits. This decomposition allows the hardware to replace a single massive W-to-1 multiplexer layer with two much smaller √ 

### PDF 第 13 页

W-to-1 stages, reducing the multi- plexer selection complexity and signal fan-out from a factor of W to roughly 2 √ 

### PDF 第 13 页

W. Using this optimization, we observe a drastic decrease the overhead and stable frequencies as we sweep W from 128 to 1024, since the critical path no longer resides in the barrel shifter for higher W. 

### PDF 第 13 页

A detailed schematic of the architecture is given in Figure 1, illustrating the data flow and control interaction within the Polynomial Multiplier Core. The operation is orchestrated by the Sparse Poly Controller, which synchronizes data retrieval from the External RAM with the internal shifting logic. Input data is latched into registers A and B before entering the 2-Stage pipelined Shifter. As depicted, this unit decomposes the rotation into a Stage 1 Coarse shift (≪Shi · √ 

### PDF 第 13 页

W) and a Stage 2 Fine shift (≪Slo), separated by a pipeline register to isolate the critical path. The controller supplies the split shift indices, Shi and Slo, to their respective stages. The final shifted result is forwarded to the accumulation stage, where it is combined via a GF(2) adder (XOR gate) with the current state and stored in the Accumulator LUTRAM. This storage unit 

### PDF 第 14 页

Fig. 1: Polynomial Multiplication Architecture with Improved Barrel Rotator. The single-cycle barrel shifter is replaced by a two-stage pipelined architecture. Stage 1 performs coarse rotation (× √ 

### PDF 第 14 页

W) and Stage 2 performs fine rotation, separated by a pipeline register to break the critical path. 

### PDF 第 14 页

The clock cycle count required for a single polynomial multiplication can be calculated based on the HQC parameters. Specifically, the latency depends on the weight of the sparse polynomial (w), the polynomial size (n), and the block width of the barrel shifter (W). For each of the w non-zero coefficients, the hardware takes ⌈n/W⌉cycles to process all the chunks of the dense polynomial from BRAM, plus 3 additional cycles for the internal pipeline for the entire operation. We further add a total ⌈n/W⌉needed to initially clear the memory, and w clock cycles to synchronize writes for each sparse index after performing the shift operations. A final 2 cycles are added for overall start and done synchronization. This results in the following formula for the total latency: 

### PDF 第 14 页

Results. We give a detailed comparison against other designs in Table 4 (HQC-1) and Table 5 (HQC-5). Note that LUT overhead reported for our design includes the overhead of LUTRAMs. While our polynomial multiplier is the least efficient for W = 128, the AT product gradually decreases as we increase W, achieving significant improvement over the design proposed by \[7\]. Since the design by \[7\] also utilizes a 4-stage pipelined barrel shifter, we compare our design for W = 512 against their design, where we achieve an improvement of 57%. This drastic improvement is achieved by mitigating the inefficiencies described in the sections above. As observed in the trend for frequency, \[12\]’s design achieves lower frequencies as we increase W, owing to the huge combinatorial logic that arises in the Barrel shifter. On the contrary, our design achieves much stable frequencies 

### PDF 第 15 页

Table 4: Comparison of Area and Timing for the poly_mult module for HQC-1. All our experiments are performed targeting the Artix 7 board with xc7a200tfbv484-3 FPGA chip. Note for calculating area overhead, we have used eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8} 

### PDF 第 15 页

Design W Area Time AT LUT FF BRAM eSlices Fmax(MHz) Cycles \[12\] 128 1,439 496 4 760 238 9,374 29 Ours 1,865 482 0 467 211 9,579 21 

### PDF 第 15 页

(greater than 200 MHz) due to the pipelining step, resolving the critical path issue. Similarly, we achieve a marginal increase in the area overhead (captured in eSlice count) compared to \[12\]. This is explained by the huge cost of bit-by-bit comparisons and the usage of BRAMs. Thus, pipelining helps us with resolving the timing violations, enabling us to achieve one of the best area-delay products among existing designs. 

### PDF 第 15 页

The fixed-weight vector generator produces a uniformly random n-bit vector with a specified Hamming weight w. The original algorithm proposed in \[1\] ex- hibited non-constant-time behavior during rejection sampling, specifically in the threshold check and duplicate detection steps. This vulnerability was exploited in a timing attack against the HQC software reference implementation \[16\]. To address this issue, the HQC authors adopted the Constant-Weight Word (CWW) generation method, originally proposed by Sendrier \[26\], as a fourth-round rec- ommendation \[2\]. The CWW approach ensures constant-time execution at the cost of introducing a small, negligible bias in the output distribution. A hardware implementation of the CWW method was presented in \[12\]. How- ever, the authors reported that CWW was slower compared to the non-constant- time fixed-weight vector generator from \[1\]. We observed that this performance degradation stems from the default duplicate detection strategy specified in the CWW algorithm \[15, Section 3.2\], which forms the primary timing bottleneck. In this work, we present an optimized CWW implementation that achieves a significant speedup compared to \[12\]. This improvement is realized through a redesigned duplicate detection and replacement module. Specifically, we employ a one-pass traversal technique that trades off space for speed for our duplicate detection approach that identifies duplicates in O(n) complexity \[11\]. Since n is 

### PDF 第 16 页

Table 5: Comparison of Area and Timing for the poly_mult module for HQC-5. All our experiments are performed targeting the Artix 7 board with xc7a200tfbv484-3 FPGA chip. Note for calculating area overhead, we have used eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8} 

### PDF 第 16 页

Design W Area Time AT LUT FF BRAM eSlices Fmax(MHz) Cycles \[12\] 128 1,448 474 4 874 245 59,476 212 \[7\] 5,101 3,903 11 2,684 233 15,057 173 Ours 3,913 491 0 978 218 60,058 269 

### PDF 第 16 页

a large value (see Table 1), maintaining an n-bit bit-vector using registers would incur prohibitive resource utilization and routing complexity. To address this, we store the bit-vector in Block RAM (BRAM) and design a dedicated address decoder that maps each input index to its corresponding memory location for efficient duplicate checking and flag updates. 

### PDF 第 16 页

Results. Table 6 presents a comparative analysis between our optimized Constant- Weight Word (CWW) generator and the state-of-the-art implementation from \[12\]. The results demonstrate that our architecture achieves a drastic reduction in latency, offering a speedup of 6.7× to 13× across the HQC parameter sets. For instance, in the HQC-5 set, the cycle count drops from 11,487 to just 865, reducing the total execution time from 61.12 µs to 4.71 µs. This performance gain is achieved through a deliberate space-for-speed trade-off; while our O(n) duplicate detection logic increases resource utilization, requiring approximately 4.5× more eSlices and additional BRAM compared to \[12\], the overall efficiency is significantly improved. This is evidenced by the Area-Time (AT) product, which decreases from a range of 6–22 in the reference design to 4–7 in our work, confirming that the substantial gains in processing speed outweigh the overhead in logic and memory resources. 

### PDF 第 16 页

As shown in Algorithm 2, the HQC public key encryption process takes as input a message m, a public key ekPKE = (seedPKE, s), and randomness θ, producing the ciphertext CPKE = (u, v). The remainder of this subsection describes the constituent modules and details our Encrypt implementation. 

### PDF 第 17 页

Table 6: Comparison of Area and Timing for the Fixed-weight vec- tor module. All our experiments are performed targeting the Artix 7 board with xc7a200tfbv484-3 FPGA chip. Note we have used eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8} 

### PDF 第 17 页

Set LUT DSP FF BRAM Fmax Cycles Time (MHz) (µs) (×103) 

### PDF 第 17 页

Encode. Our encoder module integrates Reed–Solomon and Reed–Muller encod- ing modules. The encoding process accepts a K-bit input, which first undergoes Reed–Solomon encoding. This stage employs systematic encoding implemented via a linear feedback shift register (LFSR) with feedback taps derived from the generator polynomial. The Reed–Solomon encoder produces an n1-bit codeword. For Galois field arithmetic, we implement an LFSR-based multiplication unit optimized for area efficiency. The design instantiates multiple Galois field mul- tipliers operating in parallel, with the degree of parallelism matching the degree of the generator polynomial. The multiplier outputs are accumulated through an LFSR producing the final n1-bit Reed–Solomon codeword. This output is subsequently fed into Reed–Muller encoding, realized as a vector-matrix multi- plication. Each input byte serves as the vector, multiplied against the generator matrix G. Our implementation stores the 128-bit rows of G in ROM, with row selection determined by the input byte value. The resulting encoded output is generated in 128-bit codewords. 

### PDF 第 17 页

While the 128-bit Reed–Muller codewords align naturally with a W = 128 datapath, supporting arbitrary datapath widths requires additional consider- ation. Two approaches were evaluated: duplicating the Reed–Muller hardware to generate wider outputs, or implementing a wrapper that sequentially col- lects 128-bit codewords and assembles them into W-bit outputs. We adopt the latter approach, as profiling data (described in Section 2.2) suggests that the encoder contributes minimally to the overall cycle count in both encapsulation and decapsulation. Hardware duplication, therefore, offers negligible benefit. Our wrapper employs shift registers to accumulate 128-bit codewords and produce W-bit outputs over multiple clock cycles, incurring minimal overhead. 

### PDF 第 18 页

Standard (S) and Parallel (P) Design Variants As shown in Algorithm 2, the En- crypt operation involves two independent polynomial multiplications, h · r2 and s · r2, which can be computed concurrently given sufficient hardware resources. Our design therefore offers two configurations for the Encrypt module: (1) a Standard (S) configuration employing a single polynomial multiplier that com- putes h · r2 and s · r2 sequentially, and (2) a Parallel (P) configuration utilizing two polynomial multipliers to compute both products concurrently. 

### PDF 第 18 页

Operation Scheduling The operational schedule proceeds as follows. First, h is generated by sampling from SHAKE256 using seedPKE. Second, the fixed- weight vector r2 is generated by loading θ into the fixed-weight vector genera- tor described in Section 4.2. Third, polynomial multiplication commences: the Standard (S) configuration computes h · r2, while the Parallel (P) configuration computes both h · r2 and s · r2 concurrently. During the polynomial multiplica- tion, e and r1 are generated in parallel, and the encoder computes Encode(m), effectively hiding the latency of fixed-weight generation and encoding. Fourth, the polynomial additions u = r1 + h · r2 and vtemp = e + s · r2 are performed sequentially. Finally, the output v = Encode(m) + vtemp is computed via a final polynomial addition. 

### PDF 第 18 页

As described in Algorithm 3, the HQC Public Key Decryption process takes the shared secret (dkPKE), ciphertext (cPKE), and recovers the message (m). The rest of this subsection details our implementation of Decrypt module. 

### PDF 第 18 页

Operational Flow. Our Decrypt module operates as follows. First, the fixed- weight vector y is generated using dkPKE and the fixed-weight vector generator described in Section 4.2. Second, the polynomial multiplication u · y is com- puted. Third, polynomial subtraction yields v −u · y. As noted in Section 2, all arithmetic in HQC is performed over F2, and hence subtraction reduces to a simple XOR operation. Finally, the message m is recovered by applying Decode(v −u · y). 

### PDF 第 19 页

Table 7: Comparison of Area and Timing for the keygen module for HQC-1. All our experiments are performed targeting the Artix 7 board with xc7a200tfbv484-3 FPGA chip. Note that we have used eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8}. 

### PDF 第 19 页

Decode. The Decode module takes v −u · y as input and performs duplicated Reed–Muller decoding followed by shortened Reed–Solomon decoding to retrieve the message (m). Our implementation adopts the decode module from \[12\]; how- ever, this module is incompatible with our parameterizable architecture. There- fore, analogous to the Encode module (described in Section 4.3), we employ a wrapper utilizing shift registers to support arbitrary W-bit output widths. 

### PDF 第 19 页

– First, we realize standalone modules for key generation, encapsulation, and decapsulation, each operating independently. We note that, similar to prior works \[7,12\], SHAKE256 is interfaced externally. – Second, we realize a unified design that combines all three primitives through resource sharing, specifically the polynomial multiplier, SHAKE256 inter- face, fixed-weight vector generator, and encryption modules. 

### PDF 第 19 页

As discussed in Section 3, prior works in the literature follow both approaches, standalone modules and unified designs, and we therefore evaluate our imple- mentations against each category separately in the following subsections. Consis- tent with prior work, all design experiments are performed targeting the Artix 7 

### PDF 第 20 页

board with the xc7a200tfbv484-3 FPGA. To ensure a fair comparison with exist- ing implementations, in addition to LUTs, flip-flops, BRAM, and DSPs, we also adopt the Area-Time Product (AT) as our evaluation metric, computed using the equivalent slices (eSlice) metric, as defined in Equation 1. We report the AT product in eslices·nS, where eSlices encapsulates the effective area due to LUTs, flip-flops, BRAMs, and DSP blocks. A relation for eSlices has been given by \[7\] in their work, however we further include the term corresponding to DSP blocks, with the conversion factor of 1 DSP = 100 eSlices. Thus, the relation for eSlices becomes: 

### PDF 第 20 页

eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8}. (1) 

### PDF 第 20 页

As described in Section 2.2, our design supports the key compression mech- anism. However, to enable fair comparison with existing implementations that lack this feature, we report results for both configurations, with and without key compression, in Tables 8 to 10. The timing results indicate that the overhead introduced by key compression is minimal. We also note that our design sup- ports synthesis-time parameterizability across all HQC parameter sets (HQC-1, HQC-3, and HQC-5). However, for brevity, we report results only for HQC-1. 

### PDF 第 20 页

5.1 Standalone: Key Generation, Encapsulation, and Decapsulation 

### PDF 第 20 页

Keygen Table 7 presents the implementation results for our key generation mod- ule alongside comparisons with prior implementations. A key advantage of our parameterizable polynomial multiplier is that it extends directly to the key gen- eration module, enabling exploration of different datapath widths (W). As shown in the table, scaling W yields sublinear area growth while achieving substantial timing improvements. However, as W increases towards 1024, the benefits di- minish: although polynomial multiplication cycles scale effectively, the cycles consumed by SHAKE256 and fixed-weight vector generation remain constant, limiting overall speedup. Among all configurations evaluated, W = 256 achieves the optimal Area-Time Product, offering the most favorable balance between resource utilization and performance. For W ≥256, our design is the fastest among all the competing designs. 

### PDF 第 20 页

Encapsulation Our encapsulation module incorporates the encrypt unit de- scribed in Section 4. Consequently, in addition to the datapath width parameter (W), our design supports an optional parallel polynomial multiplication config- uration. As shown in Algorithm 2 and discussed in Section 4.3, this parallelism exploits the independent polynomial multiplications within the encrypt opera- tion, namely h · r2 and s · r2, which can be computed concurrently. Table 8 summarizes the implementation results for our encapsulation mod- ule alongside comparisons with prior implementations. Both design variants, the standard configuration and the parallel multiplication configuration achieve better resource utilization and timing compared to existing work, with our W = 256, 512, 1024 designs representing the fastest reported implementation 

### PDF 第 21 页

Table 8: Comparison of Area and Timing for the encap module for HQC-1. All our experiments are performed targeting the Artix 7 board with xc7a200tfbv484-3 FPGA chip. Note that we have used eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8}. 

### PDF 第 21 页

to date. Furthermore, our designs exhibit the best Area-Time Product among all implementations in the literature, while achieving the lowest latency over all the prior works. These improvements are attributed to the consistent operating frequencies maintained across all configurations of W, enabled by the pipelining strategy discussed in Section 4.1. An interesting observation from our results is that BRAM utilization re- mains constant across all configurations of W for the parallel encapsulation de- sign (employing two polynomial multipliers). While this configuration incurs a modest increase in logic resources, it reduces overall memory consumption. This behavior arises from a fundamental difference in data handling: in a standard encapsulation design with a single polynomial multiplier, the intermediate result u = r1+h·r2 must be copied to external memory before computing v = s·r2+e. 

### PDF 第 22 页

Table 9: Comparison of Area and Timing for the decap module for HQC-1. All our experiments are performed targeting the Artix 7 board with xc7a200tfbv484-3 FPGA chip. Note that we have used eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8}. 

### PDF 第 22 页

In contrast, the parallel configuration stores u and v in their respective multi- pliers’ internal memories, eliminating this overhead. We note that the design proposed in \[12\] employs a similar dual-multiplier strategy; however, their implementation incurs significant BRAM utilization in both single and parallel configurations. Since our polynomial multipliers do not utilize BRAM internally (as described in Section 4.1), the total BRAM count for parallel encapsulation remains independent of W, making our design highly efficient and scalable. 

### PDF 第 23 页

shown in Algorithm 6. Our decapsulation module, therefore reuses the entire en- capsulation unit with minor modifications to support rejection key computation. This design naturally enables both encapsulation configurations, standard and parallel, to be utilized within decapsulation as well. Table 9 summarizes the implementation results for our decapsulation mod- ule alongside comparisons with prior implementations. Consistent with the en- capsulation results, BRAM utilization remains constant as W increases, again attributable to the elimination of W dependent BRAMs through the use of parallel multipliers. Furthermore, resource utilization exhibits sublinear growth with increasing W, while clock cycle counts decrease substantially. Overall, the configurations with W = 256, 512 deliver optimal Area-Time Products, repre- senting the most efficient implementations in the literature. Additionally, the configuration with W ≥256 achieves the fastest timing among other competing designs. 

### PDF 第 23 页

As evident from Algorithms 1, 5 and 6, all three HQC primitives share com- mon computational modules, polynomial multiplication, polynomial addition, fixed-weight vector generation, and SHAKE256, differing only in their parame- terization. For instance, the fixed-weight vector generator uses weight ω during key generation, whereas encapsulation and decapsulation use weight ωr. To ex- ploit this structural similarity, we design all modules to be fully parameterizable and integrate them into a unified architecture with shared resources. Multiple prior works in the literature, including \[1,4,6,12\], also adopt a unified design ap- proach. We provide a comprehensive comparison of our implementation against these works in Table 10. Consistent with the resource utilization and timing trends observed for the standalone modules in Section 5.1, our unified designs demonstrate superior performance. As shown in Table 10, all configurations, both with and without key compression support, outperform existing implementations in terms of Area- Time Product across all values of W. Furthermore, configurations with W ≥ 256 achieve faster execution times than all prior works in the literature while maintaining a modest area overhead. The performance gains are particularly pronounced in the unified design, attributable to our efficient resource-sharing. 

### PDF 第 24 页

Table 10: Comparison of Area and Timing for the Unified Design for HQC-1. All our experiments are performed targeting the Artix 7 board with the xc7a200tfbv484-3 FPGA chip. Note that we have used eSlices = max{LUT/4 + 128 ∗BRAM + 100 ∗DSP, FF/8}. 

### PDF 第 24 页

multiplier, featuring a two-stage pipelined barrel shifter, combined with a sub- stantially faster fixed-weight vector generator, ensures stable frequency operation across datapath widths ranging from 128 to 1024. Experimental results on Xilinx Artix-7 FPGAs demonstrate that our unified design achieves an 11-35% reduc- tion in the Area-Time (AT) product and upto 40% improvement in the latency compared to state-of-the-art implementations, establishing a new benchmark for flexible and efficient post-quantum cryptographic hardware. 

### PDF 第 25 页

Support of this work is partially provided by Defence Research and Develop- ment Organisation (DRDO) through grant No. DRDO/CS/2023510, the Na- tional Quantum Mission (NQM), Department of Science and Technology (DST), Government of India, and Samgnya, the Thematic Hub for Quantum Commu- nication, and the U.S. National Science Foundation grant 2332406. 

### PDF 第 25 页

1. Aguilar-Melchor, C., Aragon, N., Bettaieb, S., Bidoux, L., Blazy, O., Deneuville, J.C., Gaborit, P., Persichetti, E., Zémor, G., Bos, J.: HQC. Tech. rep., National Institute of Standards and Technology (2020), avail- able at https://csrc.nist.gov/projects/post-quantum-cryptography/ post-quantum-cryptography-standardization/round-3-submissions 2. Aguilar-Melchor, C., Aragon, N., Bettaieb, S., Bidoux, L., Blazy, O., Deneuville, J.C., Gaborit, P., Persichetti, E., Zémor, G., Bos, J., Dion, A., Lacan, J., Robert, J.M., Veron, P.: HQC. Tech. rep., National Institute of Stan- dards and Technology (2022), available at https://csrc.nist.gov/Projects/ post-quantum-cryptography/round-4-submissions 3. Aguilar-Melchor, C., Blazy, O., Deneuville, J.C., Gaborit, P., Zémor, G.: Efficient encryption from random quasi-cyclic codes. IEEE Transactions on Information Theory 64(5), 3927–3943 (2018). https://doi.org/10.1109/TIT.2018.2804444 4. Aguilar-Melchor, C., Deneuville, J.C., Dion, A., Howe, J., Malmain, R., Migliore, V., Nawan, M., Nawaz, K.: Towards Automating Cryptographic Hardware Imple- mentations: A Case Study of HQC. In: Deneuville, J.C. (ed.) Code-Based Cryp- tography. pp. 62–76. Springer Nature Switzerland, Cham (2023) 5. AMD Xilinx: 7 Series FPGAs Configurable Logic Block User Guide (11 2014), https://docs.amd.com/r/en-US/ug474_7Series_CLB, v1.7 6. Antognazza, F., Barenghi, A., Pelosi, G.: An Efficient and Unified RTL Accelerator Design for HQC-128, HQC-192, and HQC-256. IEEE Transactions on Computers (2025) 7. Antognazza, F., Barenghi, A., Pelosi, G., Susella, R.: A high efficiency hardware design for the post-quantum KEM HQC. In: 2024 IEEE International Symposium on Hardware Oriented Security and Trust (HOST). pp. 431–441. IEEE (2024) 8. Aragon, N., Barreto, P., Bettaieb, S., Bidoux, L., Blazy, O., Deneuville, J.C., Gaborit, P., Gueron, S., Guneysu, T., Aguilar-Melchor, C., Misoczki, R., Persichetti, E., Sendrier, N., Tillich, J.P., Zémor, G., Vasseur, V., Ghosh, S., Richter-Brokmann, J.: BIKE. Tech. rep., National Institute of Stan- dards and Technology (2022), available at https://csrc.nist.gov/Projects/ post-quantum-cryptography/round-4-submissions 9. Bernstein, D.J., Institute, M.S.R.: Fast multiplication and its applications, p. 325–384. Mathematical Sciences Research Institute Publications, Cambridge Uni- versity Press (2008) 10. Chen, M.S., Chou, T., Krausz, M.: Optimizing BIKE for the Intel Haswell and ARM Cortex-M4. IACR Transactions on Cryptographic Hardware and Embedded Systems 2021(3), 97–124 (Jul 2021). https://doi.org/10.46586/tches.v2021. i3.97-124, https://tches.iacr.org/index.php/TCHES/article/view/8969 

### PDF 第 26 页

11. Cormen, T.H., Leiserson, C.E., Rivest, R.L., Stein, C.: Introduction to Algorithms. MIT Press, 4 edn. (2022) 12. Deshpande, S., Xu, C., Nawan, M., Nawaz, K., Szefer, J.: Fast and Efficient Hardware Implementation of HQC. In: Selected Areas in Cryptography – SAC 2023: 30th International Conference, Fredericton, Canada, August 14–18, 2023, Revised Selected Papers. p. 297–321. Springer-Verlag, Berlin, Heidelberg (2023). https://doi.org/10.1007/978-3-031-53368-6_15, https://doi.org/10.1007/ 978-3-031-53368-6_15 13. Devoret, M.H., Schoelkopf, R.J.: Superconducting circuits for quantum informa- tion: an outlook. Science 339(6124), 1169–1174 (2013) 14. Dong, B., Feng, H., Wang, Q.: OptHQC: Optimize HQC for High-Performance Post-Quantum Cryptography. arXiv preprint arXiv:2512.12904 (2025) 15. Gaborit, P., Aguilar-Melchor, C., Aragon, N., Bettaieb, S., Bidoux, L., Blazy, O., Deneuville, J.C., Persichetti, E., Zémor, G., Bos, J., Dion, A., Lacan, J., Robert, J.M., Véron, P., Barreto, P.L., Ghosh, S., Gueron, S., Güneysu, T., Misoczki, R., Richter-Brokmann, J., Sendrier, N., Tillich, J.P., Vasseur, V.: HQC. Tech. rep., National Institute of Standards and Technology (2025), available at https: //pqc-hqc.org/doc/hqc_specifications_2025_08_22.pdf 16. Guo, Q., Hlauschek, C., Johansson, T., Lahr, N., Nilsson, A., Schröder, R.L.: Don’t Reject This: Key-Recovery Timing Attacks Due to Rejection-Sampling in HQC and BIKE. IACR Transactions on Cryptographic Hardware and Embedded Sys- tems 2022, Issue 3, 223–263 (2022). https://doi.org/10.46586/tches.v2022. i3.223-263, https://tches.iacr.org/index.php/TCHES/article/view/9700 17. Hofheinz, D., Hövelmanns, K., Kiltz, E.: A Modular Analysis of the Fujisaki- Okamoto Transformation. In: Kalai, Y., Reyzin, L. (eds.) Theory of Cryptography. pp. 341–371. Springer International Publishing, Cham (2017) 18. Kelly, J., Barends, R., Fowler, A.G., Megrant, A., Jeffrey, E., White, T.C., Sank, D., Mutus, J.Y., Campbell, B., Chen, Y., Chen, Z., Chiaro, B., Dunsworth, A., Hoi, I.C., Neill, C., O’Malley, P.J.J., Quintana, C., Roushan, P., Vainsencher, A., Wenner, J., Cleland, A.N., Martinis, J.M.: State preservation by repetitive error detection in a superconducting quantum circuit. Nature 519, 66–69 (2015) 19. Li, C., Song, S., Tian, J., Wang, Z., Koç, K.: An Efficient Hardware Design for Fast Implementation of HQC. In: 2023 IEEE 36th International System-on-Chip Conference (SOCC). pp. 1–6 (2023). https://doi.org/10.1109/SOCC58585.2023. 10257054 20. Li, W.D., Chen, M.S., Kuo, P.C., Cheng, C.M., Yang, B.Y.: Frobenius additive fast fourier transform. In: Proceedings of the 2018 ACM International Symposium on Symbolic and Algebraic Computation. p. 263–270. ISSAC ’18, Association for Computing Machinery, New York, NY, USA (2018). https://doi.org/10.1145/ 3208976.3208998, https://doi.org/10.1145/3208976.3208998 21. Mosca, M.: Cybersecurity in an Era with Quantum Computers: Will We Be Ready? (2018), http://eprint.iacr.org/2015/1075 22. National Institute of Standards and Technology (NIST): Post-quantum cryp- tography standardization project (2017), http://csrc.nist.gov/groups/ST/ post-quantum-crypto/ 23. Ras, A., Loiseau, A., Carmona, M., Pontié, S., Renault, G., Smith, B., Valea, E.: PHOENIX: Crypto-agile hardware sharing for ML-KEM and HQC. Cryptology ePrint Archive, Paper 2025/601 (2025), https://eprint.iacr.org/2025/601 24. Schöffel, M., Feldmann, J., Wehn, N.: Code-based Cryptography in IoT: A HW/SW Co-Design of HQC. In: 2022 IEEE 8th World Forum on Internet of Things (WF- IoT). pp. 1–7 (2022). https://doi.org/10.1109/WF-IoT54382.2022.10152031 

### PDF 第 27 页

25. Schöffel, M., Feldmann, J., Wehn, N.: Code-based cryptography in iot: A hw/sw co-design of hqc (2023), https://arxiv.org/abs/2301.04888 26. Sendrier, N.: Secure Sampling of Constant-Weight Words – Application to BIKE. Cryptology ePrint Archive, Paper 2021/1631 (2021), https://eprint.iacr.org/ 2021/1631, https://eprint.iacr.org/2021/1631 27. Shor, P.W.: Algorithms for quantum computation: Discrete logarithms and factor- ing. In: Foundations of Computer Science, 1994 Proceedings., 35th Annual Sym- posium on. pp. 124–134. IEEE (1994) 28. Xilinx: 7 Series FPGAs Memory Resources User Guide (UG473). Xilinx Inc. (2019), https://docs.xilinx.com/v/u/en-US/ug473_7Series_Memory_Resources, v1.14 

