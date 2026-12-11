# LEAP: Lightweight and Efficient Accelerator for Sparse Polynomial Multiplication of HQC

[PDF](../../../2023/2023-LEAP.pdf) · SHA-256 3b9001f701622dbf7f0aa4d9c457c8bed4dc6acaf57a6fa685c2ddb8eb0c2d3e

共 4 个表格区域、30 行、309 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2023-LEAP-P004-T01 · PDF 第 4 页 · Table I

TABLE I

[原表](2023-LEAP-P004-T01.png) · 提取方式 ocr

| 行号 | * | W | Fr.1 | Cycle | TABLEI IMPLEMENTATIONRESULTSFORTHEPROPOSEDLEAP Time (μs) hqc-128 (n = 17,669) | LUT | Area FF | CLB | # |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2023-LEAP-P004-T01-R001 | 32 | 66 | 203 | 36,565 | 179.97 | 214 | 152 | 73 | 2 |
| 2023-LEAP-P004-T01-R002 | 32 | 75 | 196 | 41,551 | 211.36 | 213 | 152 | 78 | 2 |
| 2023-LEAP-P004-T01-R003 | 64 | 66 | 182 | 18,349 | 100.72 | 440 | 278 | 135 | 2 |
| 2023-LEAP-P004-T01-R004 | 64 | 75 | 179 | 20,851 | 116.81 | 458 | 278 | 150 | 2 |
| 2023-LEAP-P004-T01-R005 | 128 | 66 | 196 | 9,241 | 47.14 | 2,453 | 663 | 678 | 4 |
| 2023-LEAP-P004-T01-R006 | 128 | 75 | 201 | 10,501 | 52.23 | 2,443 | 662 | 689 | 4 |
| 2023-LEAP-P004-T01-R007 | 32 | 100 | 202 | 111,301 | 551.50 | 238 | 156 | 86 | 4 |
| 2023-LEAP-P004-T01-R008 | 32 | 114 | 198 | 126,883 | 640.82 | 234 | 154 | 91 | 4 |
| 2023-LEAP-P004-T01-R009 | 64 | 100 | 188 | 55,701 | 296.16 | 452 | 280 | 152 | 4 |
| 2023-LEAP-P004-T01-R010 | 64 | 114 | 191 | 63,499 | 333.12 | 439 | 280 | 152 | 4 |
| 2023-LEAP-P004-T01-R011 | 128 | 100 | 210 | 27,901 | 132.50 | 2,370 | 664 | 657 | 4 |
| 2023-LEAP-P004-T01-R012 | 128 | 114 | 201 | 31,807 | 158.08 | 2,371 | 664 | 665 | 4 |
| 2023-LEAP-P004-T01-R013 | 32 | 131 | 195 | 236,194 | 1,208.13 | 211 | 158 | 84 | 8 |
| 2023-LEAP-P004-T01-R014 | 32 | 149 | 195 | 268,648 | 1,376.82 | 206 | 156 | 76 | 8 |
| 2023-LEAP-P004-T01-R015 | 64 | 131 | 182 | 118,163 | 648.36 | 448 | 291 | 174 | 8 |
| 2023-LEAP-P004-T01-R016 | 64 | 149 | 188 | 134,399 | 713.12 | 440 | 284 | 164 | 8 |
| 2023-LEAP-P004-T01-R017 | 128 | 131 | 207 | 59,213 | 285.47 | 2,247 | 665 | 648 | 8 |

## 2023-LEAP-P004-F01 · PDF 第 4 页 · Table II

Table II for comparison, based on the same memory block size, the

[原表](2023-LEAP-P004-F01.png) · 提取方式 pdf_text

| 行号 | same ω, and the same FPGA of \[7\] does not give the CLB to obtain the equivalent LUT (ADP) (following the strategy to 70 CLBs and one CLB proposed design has better existing one. For the security | device. Note that the existing report usage and hence we just use the LUT (ELUT) to calculate area-delay product in \[9\] that one BRAM (8 k) is equal contains four LUTs). It is shown that the overall area-time complexities than the levels of hqc-128, hqc-192, and hqc- |
| --- | --- | --- |
| 2023-LEAP-P004-F01-R001 | 256, the proposed LEAP has | 23.46%, 31.03%, and 24.72% less ADP |

## 2023-LEAP-P005-T01 · PDF 第 5 页 · Table II

TABLE II

[原表](2023-LEAP-P005-T01.png) · 提取方式 ocr

| 行号 | Design | Nmem | W | Fr.1 | Cycle | TimeComplexity (μs) | TABLE II IMPLEMENTATION RESULTS AND COMPARISON (SPARSEPOLYNOMIAL MULTIPLIERFORHQC) TR2 LUT hqc-128 (n =17,669) | LUTR2 FF | Area Complexity BRAM BR2 | ELUT3 | ADP5 ADPR6 AR2,4 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2023-LEAP-P005-T01-R001 | \[7\] | 128 | 75 | 228 | 18,765 | 82.30 | 1,834 | - 573 | 4 - | 2,954 | 二 243k - |
| 2023-LEAP-P005-T01-R002 | LEAP | 128 | 75 | 201 | 10,501 | 52.23 | 36.54% 2,443 | -24.93% 662 | 4 0% | 3,563 | -17.09% 186k 23.46% |
| 2023-LEAP-P005-T01-R003 | \[7\] | 128 | 114 | 215 | 56,969 | 264.97 | 1,821 | 587 | 6 | 3,501 | 928k |
| 2023-LEAP-P005-T01-R004 | LEAP | 128 | 114 | 201 | 31,807 | 158.08 | 40.34% 2,371 | -23.20% 664 | 6 0% | 4,051 | -13.58% 640k 31.03% |
| 2023-LEAP-P005-T01-R005 | \[7\] | 128 | 149 | 203 | 119,333 | 587.85 | - 1,837 | 606 | 6 | 3,517 | - 2,067k |
| 2023-LEAP-P005-T01-R006 | LEAP | 128 | 149 | 211 | 71,869 | 340.44 | 42.09% 2,330 | -21.16% 669 | 8 -25% | 4,570 | -23.04% 1,556k 24.72% |

## 2023-LEAP-P005-T02 · PDF 第 5 页 · Table III

TABLE III

[原表](2023-LEAP-P005-T02.png) · 提取方式 ocr

| 行号 | Design | n | calculated as theELUT usage reduction). W | Fr.1 | Cycle | TimeComplexity (μus) | TR2 | 5: (Area-delay product) ADP=#ELUT×Time. LUT | TABLE III IMPLEMENTATION RESULTS AND COMPARISON (EXTENSION TO BIKE, WHERE Nmem = 128) FF | CLB | CLBR2 | AreaComplexity BRAM | 6:ADPR (area-delay product reduction). BR2 | ECLB3 | AR2,4 | ADP5 | ADPR6 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2023-LEAP-P005-T02-R001 | \[10\] | 12,323 | 71 | 185 | 7,172 | 38.77 |  | 1,136 | 381 | 378 | - | 8 |  | 938 |  | 36k |  |
| 2023-LEAP-P005-T02-R002 | LEAP | 12,323 | 71 | 208 | 6,959 | 33.46 | 13.70% | 2,433 | 660 | 676 | -44.08% | 4 | 50% | 956 | -1.88% | 32k | 11.11% |
| 2023-LEAP-P005-T02-R003 | \[10\] | 12,323 | 134 | 184 | 13,535 | 73.44 |  | 1,249 | 386 | 437 | - | 8 | 二 | 997 | - | 73k | - |
| 2023-LEAP-P005-T02-R004 | LEAP | 12,323 | 134 | 208 | 13,133 | 63.14 | 14.03% | 2,467 | 661 | 682 | -35.92% | 4 | 50% | 962 | 3.51% | 61k | 16.44% |
| 2023-LEAP-P005-T02-R005 | \[11\] | 10,163 | 71 | 210 | 51,688 | 246.13 | - |  | 二 | 292 | - | 5 |  | 642 | - | 158k | 二 |
| 2023-LEAP-P005-T02-R006 | LEAP | 10,163 | 71 | 222 | 5,752 | 25.91 | 89.47% | 2,460 | 661 | 681 | -57.12% | 4 | 20% | 961 | -33.19% | 25k | 84.18% |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— The Hamming quasi-cyclic (HQC) code-based encryption scheme is one of the fourth-round algorithms selected by the National Institute of Standards and Technology (NIST) postquantum cryptography (PQC) standardization process. However, very few hardware implemen- tations have been reported for HQC to date. In this brief, we propose a novel Lightweight and Efficient Accelerator for sparse Polynomial multiplication (LEAP) of HQC, compatible with different parameters, on the field-programmable gate array (FPGA) platform. First, we give a mathematical derivation process for the sparse polynomial multiplication deployed in HQC. Then, we explain the proposed hardware structure in detail. Finally, we present the FPGA implementation results to confirm the efficiency of the proposed LEAP, for example, the proposed design for hqc-192 has at least 31.03% less area-delay product (ADP) than the existing design. LEAP can be extended further to construct efficient HQC cryptoprocessors. 

### PDF 第 1 页

I. INTRODUCTION It has been proven that traditional cryptosystems such as RSA and ECC are vulnerable to attacks launched from large-scale quantum computers \[1\]. Hence, the need for cryptosystems that are safe against quantum attacks, collectively known as postquantum cryptography (PQC), is at an all-time high \[1\], \[2\]. The National Institute of Stan- dards and Technology (NIST) has started the PQC standardization process, and the code-based Hamming quasi-cyclic (HQC) is recently selected as one of the fourth-round candidates \[3\], \[4\]. 

### PDF 第 1 页

Code-based cryptography refers to the cryptosystem that is based on error-correcting codes \[5\]. HQC is a code-based PQC scheme whose security relies on decoding small weight vectors of random quasi-cyclic codes \[4\], \[6\]. Following the NIST PQC standardization process, efforts are needed for efficient hardware implementation of HQC, for example, on field-programmable gate array (FPGA) \[3\], \[7\], which offers flexibility and fast development cycle to evaluate the PQC scheme’s hardware complexity (a recent trend in the PQC field \[2\]). 

### PDF 第 1 页

On the other side, however, very few hardware implementation reports have been released for HQC: 1) the authors of HQC have given a high-level synthesis-based hardware result \[4\] (no subcom- ponents’ results like polynomial multiplier) and 2) another recent hardware design was reported in \[7\]. 

### PDF 第 1 页

It is noted that the polynomial multiplier over F2 is a critical com- ponent of HQC and its performance largely determines the overall 

### PDF 第 1 页

Manuscript received 14 October 2022; revised 1 January 2023; accepted 9 February 2023. Date of publication 13 March 2023; date of current version 23 May 2023. The work of Jiafeng Xie was supported in part by NIST- 60NANB20D20 and in part by NSF under Grant SaTC-2020625. The work of Çetin Kaya Koç was supported by TUBITAK under Grant 1001-121F348. (Corresponding author: Yazheng Tu.) Yazheng Tu, Pengzhou He, and Jiafeng Xie are with the Depart- ment of Electrical and Computer Engineering, Villanova University, Villanova, PA 19085 USA (e-mail: ytu1@villanova.edu; phe@villanova.edu; jiafeng.xie@villanova.edu). Çetin Kaya Koç is with the Department of Computer Science (DEEC), University of California at Santa Barbara, Santa Barbara, CA 93106 USA, and also with I˘gdır University, NUAA, Nanjing 210016, China (e-mail: cetinkoc@ucsb.edu). Color versions of one or more figures in this article are available at https://doi.org/10.1109/TVLSI.2023.3246923. Digital Object Identifier 10.1109/TVLSI.2023.3246923 

### PDF 第 1 页

efficiency of the scheme implementation \[4\]. However, one has to be aware that the polynomial multiplier of HQC involves operations of sparse matrices or vectors with very large dimensions \[4\], \[7\], for example, polynomials of size n = 57 637 with only 149 nonzero elements, which is extremely time- and space-consuming. Overall, there exist two challenges: 1) for the multiplication algorithm, the size and sparsity of the polynomial multiplication make it difficult to deploy a suitable algorithmic procedure and 2) for the hardware architecture design, the selection of a proper processing strategy is tricky, as it will affect the other components (like memories) and the total performance. Finally, we also consider the fact that very few hardware designs are released so far. 

### PDF 第 1 页

to-architecture mapping techniques and strategies. 3) We provide sufficient implementation and comparison results 

### PDF 第 1 页

We define Z as the ring of integers and F2 as the binary finite field. V is a vector space of dimension n over F2, where n ∈Z. Elements in V are vectors/polynomials in R = F2\[X\]/(Xn−1) (lower-case bold), while matrices are denoted by upper-case bold letters. ω(·) denotes the Hamming weight of a vector (number of its nonzero coordinates). C\[n, k\] denotes a linear code with length n and dimension. Elements of C are referred to as codewords \[8\]. δ is the minimum number of errors that the decoding algorithm can correct. All computations in HQC are made in the ambient space Fn 2. We have also used G, D, and W to represent related polynomials for the proposed algorithm (\[G\] denotes the corresponding matrix). 

### PDF 第 1 页

HQC is an Indistinguishability under Chosen Ciphertext Attack (IND-CCA) secure encryption scheme built on the hardness of a decision version of the syndrome decoding on structured codes \[4\]. HQC uses a decodable code C\[n, k\] and a random double-circulant \[2n, n\] code, which features a precise upper bound for the decryption failure probability analysis \[4\]. 

### PDF 第 1 页

Let G(·), H(·), K(·) denote SHAKE256-512 (B7||G_FCT_ DOMAIN), SHAKE256-512 (B7||H_FCT_DOMAIN), and SHAKE256-512 (B7||K_FCT_DOMAIN), respectively. Algorithms 1 1063-8210 © 2023 IEEE. Personal use is permitted, but republication/redistribution requires IEEE permission. See https://www.ieee.org/publications/rights/index.html for more information. 

### PDF 第 2 页

and 2 are the public-key encryption (PKE) and key encapsulation mechanism (KEM) versions of HQC, respectively. 

### PDF 第 2 页

There exist three security levels of HQC: hqc-128, hqc-192, and hqc-256 \[4\] (LEAP is applicable to all three levels). 

### PDF 第 2 页

Polynomial multiplication over ring R = F2\[X\]/(Xn −1) exists in most steps of HQC and thus has a huge impact on the overall performance. Due to the large size of operand vectors but with only very few nonzero elements, this polynomial multiplication is 

### PDF 第 2 页

Fig. 1. Indices and related columns within \[G\] and \[D\]. 

### PDF 第 2 页

defined as a “sparse polynomial multiplier.” For instance, in hqc- 128, the Hamming weight of the vector is only ω = 66 or ωe = 75 when n = 17 669 \[4\]. Thus, traditional strategies like the schoolbook method would be inappropriate as its complexity is O(n2). Based on this consideration, we decided to propose a new polynomial multiplication algorithm. 

### PDF 第 2 页

Definition 1: We define the sparse polynomial multiplication for HQC as W = GD mod f (x), where f (x) = xn −1, W = Pn−1 i=0 wi xi, G = Pn−1 i=0 gi xi, and D = Pn−1 i=0 di xi (gi, di, and wi are all binary values in F2/(xn −1)). Note that G is a polynomial with only ω nonzero coefficients. Then, we have 

### PDF 第 2 页

The direct computation of (3) will incur huge resource usage and long delay time. Even with the deploying of subquadratic complexity fast algorithms such as the Karatsuba algorithm \[6\], the computation complexity could still be large. Considering that G is a polynomial with only ω nonzero coefficients and \[G\]n×n is a circulant matrix, we thus have the following definition. 

### PDF 第 2 页

\[W\]n×1 = rot(G) × \[D\]n×1 = rot(D) × \[G\]n×1. (5) From (4) and (5), one can see that after we switched the circulant matrix from rot(G) to rot(D), we can compute (3) as follows: 1) mark the nonzero indices of those coefficients within vector \[G\]n×1 

### PDF 第 2 页

and 2) sum the corresponding columns in the circulant matrix of rot(D) to obtain the final results, as shown in Fig. 1. Following 

### PDF 第 3 页

this strategy, the computation complexity of (3) is now reduced to only O(nω). 

### PDF 第 3 页

As shown in Fig. 1, the indices of nonzero elements G are denoted as P\[·\] and we can see that the polynomial multiplication is equivalent to the sum of column vectors in rot(D) corresponding to the nonzero elements in \[G\]n×1 (Fig. 2). We finally summarize this process in Algorithm 3. 

### PDF 第 3 页

IV. LEAP (PROPOSED HARDWARE STRUCTURE DESIGN) The overall structure of the proposed accelerator is shown in Fig. 3, where it consists of two major components—the Preparatory Component and the Multiplier—as described below. 

### PDF 第 3 页

The Preparatory Component contains one memory and one Index Marker. As the proposed Algorithm 3 executes the multiplication process assuming that the indices of nonzero elements in polynomial G are provided as the input, an Index Marker for nonzero elements is needed to deliver the correct indices to the following Multiplier. 

### PDF 第 3 页

As is shown in Fig. 4, the Index Marker consists of a circular-shift register (ω blocks, each with ⌈log2n⌉bits) and a counter. The Index Marker takes one coefficient of the polynomial as its only input each cycle and outputs the indices of the nonzero coefficients/elements in serial. The counter counts one up each cycle and delivers the count to the shift register; while the register, taking the count as an input and the incoming coefficient/element of the polynomial as its enable signal, records the count, that is, the index, when the element is “1.” After recording the index, the shift register will shift 1 block (⌈log2n⌉ bits) until all elements are examined. 

### PDF 第 3 页

Fig. 5. Structural details of the Multiplier Component. Control signals: “addr_rd” denotes the address read; “rd_data” is the data read; “wen” denotes the write enable; “addr_wr” represents the address write; and “wr_data” is the data write. 

### PDF 第 3 页

Fig. 6. Internal structure of the Execution Unit. Signal “rd_data_Daddr” denotes the data read of D-related address and “rd_data_acc” represents the data read of accumulation. 

### PDF 第 3 页

LEAP deals with the data reading from a whole memory block at a time based on Algorithm 3 (see Fig. 5). According to Fig. 2, the summation of the columns in rot(D) is bit-wise XOR operations, where one operand can be obtained by circularly shifting from another. The Component executes the multiplication by taking a whole block of memory and adding it to the sum of the previous column(s) read from the other memory (new input) and then writing the data back. Note Nmem is the processing bit-length of the memory. 

### PDF 第 3 页

The Control Unit of the Multiplier Component takes the indices from the Index Marker as its input and then calculates the corre- sponding reading addresses. Apart from that, the Control Unit also determines the position of the first bit in the column vector, that is, the index of p\[i\]\[0\] in the memory block of Fig. 1. Then starting from the calculated bit, the Control Unit determines if the next memory block will be used to form a Nmem-bit calculation segment, which is 

### PDF 第 3 页

The Execution Unit (see Fig. 6) contains two Nmem-bit regis- ters, which are used to store the calculation segment and coeffi- cients formed/read in the previous cycle. The Calculation Segment 

### PDF 第 4 页

The complexities of the Index Marker are: one ⌈log2n⌉× n bit circular shift register and one ⌈log2n⌉counter. The Index Marker needs n cycles to examine G and records the indices of the nonzero coefficients. 

### PDF 第 4 页

The complexities of the proposed LEAP are listed below: the Control Unit requires a ⌈log2n⌉-bit counter and a ⌈log2n/Nmem⌉-bit counter; the Execution Unit requires two Nmem-bit registers and 

### PDF 第 4 页

Nmem XOR gates. The latency is ⌈(n/Nmem +1)⌉×ω (or ωr) cycles. 

### PDF 第 4 页

The experimental setup is as follows: 1) the proposed LEAP was coded in VHDL and tested using Modelsim, then implemented using Xilinx Vivado 2020.2; 2) the accelerator was coded in a generic format that different parameter sets of HQC (n, ω, and ωr) can be set during the implementation process; 3) different memory block lengths were also chosen, that is, Nmem = 32, 64, and 128, respectively (these are the regular memory processing bits, the implemented results help us to have a comprehensive understanding of the complexity of the proposed design); and 4) the accelerator was implemented on the Artix-7 xc7a200t-3 FPGA. The obtained results are listed in Table I, including the number of LUTs, FFs, CLBs, and required BRAM tiles. 

### PDF 第 4 页

We have also listed the results of the state-of-the-art work in Table II for comparison, based on the same memory block size, the same ω, and the same FPGA device. Note that the existing report of \[7\] does not give the CLB usage and hence we just use the LUT to obtain the equivalent LUT (ELUT) to calculate area-delay product (ADP) (following the strategy in \[9\] that one BRAM (8 k) is equal to 70 CLBs and one CLB contains four LUTs). It is shown that the proposed design has better overall area-time complexities than the existing one. For the security levels of hqc-128, hqc-192, and hqc- 256, the proposed LEAP has 23.46%, 31.03%, and 24.72% less ADP than the one of \[7\], respectively. 

### PDF 第 4 页

BIKE is another NIST fourth-round PQC standardization candi- date \[3\], \[12\], which also involves a sparse polynomial multiplier with different parameter settings. We have extended the proposed design to the sparse polynomial multiplier in BIKE \[12\] and implemented it on the Artix-7 xc7a200t-3 FPGA and compared the performance with \[10\], \[11\] (on the same FPGA). We have followed the com- parison strategy of Table III; both area reduction and time reduction are considered comprehensively to reach the final conclusion: the proposed one has better area–time complexities than the existing ones given in \[10\] and \[11\] (note that as both the proposed and the existing designs have reported the CLB usage, we just follow the strategy of \[9\] to convert the overall resource usage into equivalent CLB (ECLB) usage). For instance, for n = 12, 323 and ω = 134, the proposed design has 35.92% more CLBs than \[10\] but with 50% reduction in BRAM usage (the ECLB of the proposed design is smaller than \[10\]). Meanwhile, as LEAP has 14.03% less latency time than \[10\], the ADP of LEAP is 16.44% less than \[10\]. A similar situation applies to the comparison with \[11\]: 84.18% less ADP than \[11\]. 

### PDF 第 5 页

TABLE III IMPLEMENTATION RESULTS AND COMPARISON (EXTENSION TO BIKE, WHERE Nmem = 128) 

### PDF 第 5 页

Other hardware implementations in the PQC field also include lattice-based PQC designs of \[13\], \[14\], \[15\], \[16\], \[17\], \[18\], and \[19\]. 

### PDF 第 5 页

and factoring,” in Proc. 35th Annu. Symp. Found. Comput. Sci., 1994, pp. 124–134. \[2\] J. Xie, K. Basu, K. Gaj, and U. Guin, “Special session: The recent 

### PDF 第 5 页

advance in hardware implementation of post-quantum cryptography,” in Proc. IEEE 38th VLSI Test Symp. (VTS), Apr. 2020, pp. 1–10. \[3\] PQC Standardization Process: Announcing Four Candidates to be Standardized, Plus Fourth Round Candidates. \[Online\]. Avail- able: https://csrc.nist.gov/News/2022/pqc-candidates-to-be-standardized- and-round-4 \[4\] C. A. Melchor et al. Hamming Quasi-Cyclic (HQC) (NIST Round 4 

### PDF 第 5 页

Submission). \[Online\]. Available: https://pqc-hqc.org/index.html \[5\] R. Overbeck and N. Sendrier, “Code-based cryptography,” in Post-Quantum Cryptography. Cham, Switzerland: Springer, 2009, pp. 95–145. \[6\] C.-Y. Lee and J. Xie, “Digit-serial versatile multiplier based on a novel 

### PDF 第 5 页

\[7\] S. Deshpande, M. Nawan, K. Nawaz, J. Szefer, and C. Xu, “Towards 

### PDF 第 5 页

a fast and efficient hardware implementation of HQC,” Cryptol. ePrint Arch., pp. 1–24, 2022. \[8\] S. Lin and D. J. Costello, Error Control Coding, vol. 2. New York, NJ, 

### PDF 第 5 页

USA: Prentice-Hall, 2001. \[9\] W. Liu, S. Fan, A. Khalid, C. Rafferty, and M. O’Neill, “Optimized 

### PDF 第 5 页

cation and inversion in hardware,” in Proc. IACR TCHES, 2022, pp. 557–588. \[11\] J. Hu, W. Wang, R. C. C. Cheung, and H. Wang, “Optimized poly- 

### PDF 第 5 页

Submission). \[Online\]. Available: https://bikesuite.org/ \[13\] A. Basso and S. S. Roy, “Optimized polynomial multiplier architectures 

### PDF 第 5 页

for post-quantum KEM saber,” in Proc. 58th ACM/IEEE Design Autom. Conf. (DAC), Dec. 2021, pp. 1285–1290. \[14\] T. Bao, P. He, and J. Xie, “Systolic acceleration of polynomial multi- 

### PDF 第 5 页

plication for KEM saber and binary ring-LWE post-quantum cryptogra- phy,” in Proc. IEEE Int. Symp. Hardw. Oriented Secur. Trust (HOST), Jun. 2022, pp. 157–160. \[15\] K. Basu et al., “NIST post-quantum cryptography—A hardware evalu- 

### PDF 第 5 页

ation study,” Cryptol. ePrint Arch., pp. 1–16, 2019. \[16\] D.-E.-S. Kundi, A. Khalid, S. Bian, C. Wang, M. O’Neill, and 

### PDF 第 5 页

W. Liu, “AxRLWE: A multilevel approximate ring-LWE co-processor for lightweight IoT applications,” IEEE Internet Things J., vol. 9, no. 13, pp. 10492–10501, Jul. 2022. \[17\] C. P. Rentería-Mejía and J. Velasco-Medina, “High-throughput ring- 

### PDF 第 5 页

LWE cryptoprocessors,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 25, no. 8, pp. 2332–2345, Aug. 2017. \[18\] S. Bian, M. Hiromoto, and T. Sato, “Filianore: Better multiplier architec- 

