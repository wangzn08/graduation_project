# Efficient Reed-Solomon Iterative Decoder Using Galois Field Instruction Set

[PDF](../../../references/RS/R075-0.pdf) · SHA-256 946817516715bf634b8d9fa8ca9d824b04f9489df836ec0bc685e15a138d6bca

共 4 个表格区域、15 行、30 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R075-P002-F01 · PDF 第 2 页 · Table 1

Table 1. Combinations of the number of errors and erasures

[原表](R075-P002-F01.png) · 提取方式 pdf_text

| 行号 | more than eight erroneous algorithm we developed, Table 1. | symbols per which is described Combinations of the Errors (r) | packet are encountered, the error and erasure below, becomes useful. In our previous number of errors and erasures Erasures (s) |
| --- | --- | --- | --- |
| R075-P002-F01-R001 |  | 8 | 0 |
| R075-P002-F01-R002 |  | 7 | 2 |
| R075-P002-F01-R003 |  | 6 | 4 |
| R075-P002-F01-R004 |  | 5 | 6 |
| R075-P002-F01-R005 |  | 4 | 8 |
| R075-P002-F01-R006 |  | 3 | 10 |
| R075-P002-F01-R007 |  | 2 | 12 |
| R075-P002-F01-R008 |  | 1 | 14 |
| R075-P002-F01-R009 |  | 0 | 16 |

## R075-P007-F01 · PDF 第 7 页 · Table 2

Table 2. Galois ﬁeld instructions (GF multiplier, multiplier add, normalize and multiply reduce).

[原表](R075-P007-F01.png) · 提取方式 pdf_text

| 行号 | The of gfmul GF(2M) bits are ﬁeld | instruction is when not 0. multiplication | set extensions for GF arithmetic are depicted in Table 2. The deﬁnition designed to allow implementation of Galois ﬁeld multiplication in the ﬁeld the lowest 16−M bits are 0. In particular the results are undeﬁned if the The deﬁnition of gfnorm is designed to allow implementation of Galois in the ﬁeld GF(2M) when the lowest 16 −M bits are 0; parameter |
| --- | --- | --- | --- |
| R075-P007-F01-R001 | vt will | hold the | 2M −1 bits of the result of the un-normalized multiply, right-padded |
| R075-P007-F01-R002 | with 17 | −2M | zeros. The parameter va will hold the M bits of the polynomial, right |

## R075-P008-F01 · PDF 第 8 页 · Table 3

Table 3. Deﬁnitions of instructions gfmul and gfnorm. ∧denotes bitwise AND.

[原表](R075-P008-F01.png) · 提取方式 pdf_text

| 行号 | 4 Performance Evaluation In order to verify the applicability of ments with Sandbridge Technologies processor is a multithreaded processor contain instruction set simulator allowing | the method and SBX processor with vector unit new instructions | estimate the performance, experi- \[12,13\] were carried out. The SBX and the SBX development tools to be incorporated. We mod- |
| --- | --- | --- | --- |
| R075-P008-F01-R001 | eled the GF multiplication instructions | from Tables 2 | and 3 and included these special |

## R075-P008-F02 · PDF 第 8 页 · Table 4

Table 4. Number of GF scalar and vector instructions required to decode one RS(204, 188) packet

[原表](R075-P008-F02.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 |
| --- | --- | --- | --- |
| R075-P008-F02-R001 | 18 | MHz (a fraction of the SBX processor | capabilities) compared to 277 MHz in scalar |
| R075-P008-F02-R002 | packet | has eight errors and eight erasures, | are the following: 29 MHz for the 31.67 Mbps |
| R075-P008-F02-R003 | DVB-T, | 9 MHz for the 4.4 Mbps DVB-H | including the optional second RS decoder at |

## 正文指标与公式原文

### PDF 第 1 页

Daniel Iancu1, Mayan Moudgill1, John Glossner1, and Jarmo Takala2 

### PDF 第 1 页

Abstract. Thispaperpresentsacomputationallyefﬁcient iterativeReed-Solomon (RS) decoder, which is suitable for software implementations on processors with instruction extensions for Galois ﬁeld multiplication. Simulation models of pro- posed instructions were included into a processor simulator and performance of RS decoding was analyzed. The method has been validated for both Digital Video Broadcasting (DVB-T/H) and WiMAX and the method provides a total link budget improvement of up to 1 dB. 

### PDF 第 1 页

The error correction capability of the RS code, i.e., the number of errors that can be corrected, t, is determined by the minimum distance 2t +1 of that speciﬁc code. There are many algorithms capable of correcting more than t errors as described in \[1,2,3\]. Exceeding the conventional errors correction capabilities requires signiﬁcantly more computational complexity, reﬂected in additional silicon area and increased power con- sumption. Maximum-likelihood (ML) or near-to-ML decoding algorithms have pro- hibitive computational complexity for large alphabet RS codes \[4\]. Simpliﬁed VLSI implementations of the Koetter-Vardy algorithm are reported in the literature \[5\]. In \[6\], a soft input RS algorithm is described, which is based on an algebraic bounded distance decoder. The decoder iterates through several decoding attempts, with different num- bers of erasures and compares the Euclidean distance between the candidate codeword and the received data with a threshold deﬁned by an acceptance criterion. The iteration starts by assuming 2t erasures and each iteration decreases the expected number of era- sures by two while in our case we start with two erasures and each iteration increases the expected number of erasures by two. Based on our end-to-end simulations of DVB- T/H and WiMAX, the total computational load is decreased by up to 15% using this approach. 

### PDF 第 1 页

M. Berekovic, N. Dimopoulos, and S. Wong (Eds.): SAMOS 2008, LNCS 5114, pp. 126–135, 2008. 

### PDF 第 2 页

Channel State Information (CSI) from the convolutional decoder is used to declare the erasures iteratively, as presented in \[7\] and in our previous work \[8\], such that the error correction capabilities of the RS decoder is maximized. Most of the erroneous data packets contain less than t errors per packet. In these cases, only the less computa- tionally demanding Peterson-Gorenstein-Zierler RS decoding algorithm is used (see \[4\] for details). If there are more that t errors in a data packet, a more complex decoding al- gorithm is employed. We start with two erasures, based on the observation that erasure reliability information is inversely proportional to the number of erasures. Our decision to increase the number of erasures and start a new iteration is based on the degree of the error locator polynomial, as described in \[8\]. The rest of the paper is organized as fol- lows: Section 2 describes the erasure iterative decoding algorithms. Section 3 describes the GF instruction set. The numerical simulations are given in Section 4 followed by conclusions in Section 5. 

### PDF 第 2 页

The error and erasure decoding algorithm described in this section is applicable to any communication protocol utilizing RS GF(2m) ﬁelds. It also applies for any GF(2m) ﬁeld for either full length or shortened codes. The total number of errors and erasures the algorithm can correct for is shown in Table 1. For most, if not all communication protocols, the link budget assumed in the standard is such that if the SNR at the receiver is in the bounds speciﬁed by the conformance testing, most of the time the RS packets have no errors at all. For example, based on our simulations for the DVB-T/H protocols, in the Quasi Error Free (QEF) transmission mode, on average only 0.02% of the packets have errors and the average number of erroneous symbols per packet is less than four. As the SNR further decreases, the number of packets with errors grows exponentially. 

### PDF 第 2 页

For an average of 99.98% of the time, there are no errors in the packets. For the remaining 0.02% of the time, if there are eight or less errors per packet, we use the Peterson-Gorenstein-Zierler \[4\] error-only correction algorithm. For low SNR, when more than eight erroneous symbols per packet are encountered, the error and erasure algorithm we developed, which is described below, becomes useful. In our previous 

### PDF 第 2 页

Table 1. Combinations of the number of errors and erasures 

### PDF 第 3 页

work \[8\], we described the derivation of the CSI information and decoding algorithms only brieﬂy touching the erasure decoding. For convenience, the decoding ﬂowchart from \[8\] is illustrated in Fig. 1. The erasure decoding algorithm is described next. Throughout this section the following notations are used. Array x = (x0,x1,...,xN−1) 

### PDF 第 4 页

is a valid codeword and r = (r0,r1,...,rN−1) is the received codeword. The generator polynomial g(·) is deﬁned as 

### PDF 第 4 页

where αj is the jth unity root, and 2t + 1 is the code’s minimum distance. Array m = (m1,m2,...,mt) is the error position vector and e = (em1,em2,...,emt) is the er- ror magnitude vector. The error polynomial, assuming that the decoder can decode t errors, reads as 

### PDF 第 4 页

where N′ = 1 in GF(2m). Given the error locators Lp = αmp, where p = 1,...,t the syndromes and the connection polynomial are 

### PDF 第 4 页

where i = 0,...,δ−2 and respectively 

### PDF 第 5 页

Or, with B0 = 1 and knowing that the maximum number of expected errors is t, the former expression becomes: 

### PDF 第 5 页

Any solution of the system equation (11) will lead to the error locators. In our approach, the error locations and magnitudes are determined using Peterson-Gorenstein-Zierler decoding described in \[4\]. 

### PDF 第 5 页

After decoding, the syndromes are computed again and tested against zero. If all the syndromes are zero, the decoding process is successful and the next packet is passed to the decoder. If there are nonzero syndromes, the error and erasure decoding is enabled. The error and erasure decoding is described next. The interested reader can ﬁnd a more detailed description in \[4\]. The error and erasure locators are Lp = αmp where p = 1,...,r and Zp = αmp, p = 1,...,s, respectively, with r and s described in Table 1. 

### PDF 第 6 页

(a) Initialize: k = 0, B(0)(x) = 1, L = 0, and T(x) = x. (b) Loop k = 1,...,2t −s . (c) Compute the discrepancy 

### PDF 第 7 页

where Ω(x) = B(x)\[S(x) + 1\], Ψ′(D) is the formal derivative of Ψ(D) = Γ(D)\[S(D)+1\], and Γ(D) is the erasure locator polynomial. 9. Compute the erasure magnitudes 

### PDF 第 7 页

10. Correct for errors and erasures. 

### PDF 第 7 页

The instruction set extensions for GF arithmetic are depicted in Table 2. The deﬁnition of gfmul is designed to allow implementation of Galois ﬁeld multiplication in the ﬁeld GF(2M) when the lowest 16−M bits are 0. In particular the results are undeﬁned if the bits are not 0. The deﬁnition of gfnorm is designed to allow implementation of Galois ﬁeld multiplication in the ﬁeld GF(2M) when the lowest 16 −M bits are 0; parameter vt will hold the 2M −1 bits of the result of the un-normalized multiply, right-padded with 17 −2M zeros. The parameter va will hold the M bits of the polynomial, right padded with 16−M zeros. It is assumed that the MSB of the polynomial is a 1 and, therefore, does not need to be represented. Parameter N should be M −2. In particular the results are undeﬁned if the bits are other than 0. The instructions gfmul and gfnorm are described in Table 3. 

### PDF 第 7 页

Table 2. Galois ﬁeld instructions (GF multiplier, multiplier add, normalize and multiply reduce). ⊗denotes bitwise XOR, N is prime polynomial degree, acr is accumulator register. 

### PDF 第 8 页

Table 3. Deﬁnitions of instructions gfmul and gfnorm. ∧denotes bitwise AND. 

### PDF 第 8 页

In order to verify the applicability of the method and estimate the performance, experi- ments with Sandbridge Technologies SBX processor \[12,13\] were carried out. The SBX processor is a multithreaded processor with vector unit and the SBX development tools contain instruction set simulator allowing new instructions to be incorporated. We mod- eled the GF multiplication instructions from Tables 2 and 3 and included these special instructions to SBX simulation model. Next, software code for the iterative decoding algorithm described in this paper was written such that the code special Galois ﬁeld instructions were exploited in the code. 

### PDF 第 8 页

As an example, in Table 4, it is illustrated the total number of GF instructions re- quired to decode one RS(2004,188) packet for two distinct cases, ﬁrst using only scalar and second using only vector instructions. 

### PDF 第 8 页

The total number of instructions required for decoding one RS packet is roughly 16 times higher in the scalar case then in the vector case. In the DVB-T case, for the highest bitrate of 31.67 Mbps, the decoder is called 21763 times per second. The total number of cycles spent by the processor in vector mode for the GF operations only is less then 18 MHz (a fraction of the SBX processor capabilities) compared to 277 MHz in scalar mode. 

### PDF 第 8 页

The iterative decoding algorithm was tested in the end-to-end DVB-T/H and WiMAX simulated systems, speciﬁed by ETSI EN 744 V1.4.1 (2001-01) and IEEE802.16d. The simulations were performed by using the SBX simulation tools. Us- ing our GF instructions, the total number of cycles per second consumed in the SBX processor, for the highest bit rates speciﬁed in the standards and assuming that every packet has eight errors and eight erasures, are the following: 29 MHz for the 31.67 Mbps DVB-T, 9 MHz for the 4.4 Mbps DVB-H including the optional second RS decoder at 

### PDF 第 8 页

Table 4. Number of GF scalar and vector instructions required to decode one RS(204, 188) packet using the Peterson method 

### PDF 第 9 页

the link layer, and 68 MHz for the WiMAX 73.19 Mbps. Based on Monte-Carlo analy- sis, for the end-to-end DVB-T/H and WiMAX system, our method provides a total link budget improvement of up to 1 dB. 

### PDF 第 9 页

In this paper, a computationally efﬁcient iterative RS decoder was proposed, which is suitable for software implementations on processors with instruction extensions for Galois Field multiplication. Our experiments showed that adding vector GF instructions to the SBX processor, the overall performance of the Reed Solomon decoding for both DVB-T/H and WiMAX was improved about 16 times. The signiﬁcant speedup in the execution of cyclic codes decoding makes the iterative decoding possible, improving the total link budget with up to 1 dB, based on our end-to-end simulations. The total number of cycles per second consumed by the SBX processor were 29 MHz for the 31.67 Mbps DVB-T, 9 MHz for the 4.4 Mbps DVB-H and 68 MHz for the WiMAX 73.19 Mbps and these numbers prove the real time capabilities or the proposed approach. 

### PDF 第 9 页

IEEE Trans. Inform. Theory 37(1), 167–172 (1991) 4. Wicker, S.B.: Error Control Systems for Digital Communication and Storage. Prentice Hall, 

### PDF 第 9 页

convolutional concatenated codes. In: Proc. 3rd Int. Symp. Turbo Codes and Related Topics, Brest, France, September 1–5, pp. 543–546 (2003) 7. Hagenauer, J., Hoeher, P., Viterbi, A.: Algorithm with soft decision outputs and its applica- 

### PDF 第 10 页

10. Wilson, S.G.: Digital Modulation and Coding. Prentice-Hall, Englewood Cliffs (1996) 11. Massey, J.L.: Shift register synthesis and BCH decoding. IEEE Trans. Inform. Theory 15(1), 

### PDF 第 10 页

Reed-Solomon encoding and decoding. In: Proc. IEEE Int. Conf. Application-Speciﬁc Syst. Arch. Processors, Samos, Greece, July 23-25, pp. 231–237 (2005) 

