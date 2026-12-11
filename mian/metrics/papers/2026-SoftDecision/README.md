# HQC Post-Quantum Cryptography Decryption with Soft-Decision Reed-Solomon Decoder

[PDF](../../../2026/2026-SoftDecision.pdf) · SHA-256 9d48e7653b3e24cc5fb2daa25f0a111d876385e002b9e34e281d1d69b3b0a647

共 5 个表格区域、26 行、134 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2026-SoftDecision-P002-T01 · PDF 第 2 页 · Table I

TABLE I

[原表](2026-SoftDecision-P002-T01.png) · 提取方式 pdf_text

| 行号 | Sec. | level λ RM | TABLE HQC PARAMETER code m RS | I SETS \[9\] code n | w | wr = we |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-SoftDecision-P002-T01-R001 |  | 128 | \[128, 8\] 3 \[46, | 16\] 17669 | 66 | 75 |
| 2026-SoftDecision-P002-T01-R002 |  | 192 | \[128, 8\] 5 \[56, | 24\] 35851 | 100 | 114 |
| 2026-SoftDecision-P002-T01-R003 |  | 256 | \[128, 8\] 5 \[90, | 32\] 57637 | 131 | 149 |

## 2026-SoftDecision-P002-T02 · PDF 第 2 页 · Table I

TABLE I

[原表](2026-SoftDecision-P002-T02.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 |
| --- | --- | --- | --- | --- |
| 2026-SoftDecision-P002-T02-R001 | \[128, 8\] | 3 \[46, | 16\] 17669 | 66 |
| 2026-SoftDecision-P002-T02-R002 | \[128, 8\] | 5 \[56, | 24\] 35851 | 100 |
| 2026-SoftDecision-P002-T02-R003 | \[128, 8\] | 5 \[90, | 32\] 57637 | 131 |
| 2026-SoftDecision-P002-T02-R004 |  |  | 18 19 | 20 |
| 2026-SoftDecision-P002-T02-R005 |  |  | 37.3 39.8 41.2 |  |

## 2026-SoftDecision-P004-F01 · PDF 第 4 页 · Table II

TABLE II

[原表](2026-SoftDecision-P004-F01.png) · 提取方式 pdf_text

| 行号 | HARDWARE | ERASURE-ONLY General mult. | REQUIREMENT (40, Add. | TABLE AND 16) Inv. | II LATENCY RS DECODER Constant mult. | OF OVER Mux (8-bit) | THE PROPOSED GF(28) Reg. (8-bit) | Latency (# of clks) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SoftDecision-P004-F01-R001 | Syn. comp. | 0 | 24 | 0 | 24 | 0 | 24 | 40 |
| 2026-SoftDecision-P004-F01-R002 | Λ(X) comp. | 25 | 24 | 0 | 0 | 2 | 25 | 24 |
| 2026-SoftDecision-P004-F01-R003 | Ω(X) comp. | 24 | 23 | 0 | 0 | 0 | 24 | 24 |
| 2026-SoftDecision-P004-F01-R004 | Mag. comp. | 2 | 0 | 1 | 37 | 36 | 39 | 40 |
| 2026-SoftDecision-P004-F01-R005 | Total | 51 | 71 | 1 | 61 | 38 | 112 | 104 |

## 2026-SoftDecision-P004-T01 · PDF 第 4 页 · Table III

TABLE III

[原表](2026-SoftDecision-P004-T01.png) · 提取方式 pdf_text

| 行号 | HARDWARE | ERASURE-ONLY General mult. | REQUIREMENT (40, Add. | TABLE AND 16) Inv. | II LATENCY RS DECODER Constant mult. | OF OVER Mux (8-bit) | THE PROPOSED GF(28) Reg. (8-bit) | Latency (# of clks) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-SoftDecision-P004-T01-R001 | Syn. comp. | 0 | 24 | 0 | 24 | 0 | 24 | 40 |
| 2026-SoftDecision-P004-T01-R002 | Λ(X) comp. | 25 | 24 | 0 | 0 | 2 | 25 | 24 |
| 2026-SoftDecision-P004-T01-R003 | Ω(X) comp. | 24 | 23 | 0 | 0 | 0 | 24 | 24 |
| 2026-SoftDecision-P004-T01-R004 | Mag. comp. | 2 | 0 | 1 | 37 | 36 | 39 | 40 |
| 2026-SoftDecision-P004-T01-R005 | Total | 51 | 71 | 1 | 61 | 38 | 112 | 104 |

## 2026-SoftDecision-P004-T02 · PDF 第 4 页 · Table III

TABLE III

[原表](2026-SoftDecision-P004-T02.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| 2026-SoftDecision-P004-T02-R001 | Mag. comp. 2 | 0 1 | 37 | 36 39 | 40 |
| 2026-SoftDecision-P004-T02-R002 | Total 51 | 71 1 | 61 | 38 112 | 104 |
| 2026-SoftDecision-P004-T02-R003 | Codeword len. (bits) | 15361 |  | 17669 |  |
| 2026-SoftDecision-P004-T02-R004 | Poly. operations | 34332 | 8125 | 39006 | 9313 |
| 2026-SoftDecision-P004-T02-R005 | RM decoder | 20362 | 760 | 19702 | 874 |
| 2026-SoftDecision-P004-T02-R006 | Top-x selector | 748 | + 16 | / | / |
| 2026-SoftDecision-P004-T02-R007 | RS decoder | 10011 | 104 | 11816 | 122 |
| 2026-SoftDecision-P004-T02-R008 | Total (norm.) | 65453 (0.93) | 9003 (0.87) | 70524 (1) | 10309 (1) |

## 正文指标与公式原文

### PDF 第 1 页

Jiaxuan Cai and Xinmiao Zhang Dept. of Electrical & Computer Engineering, The Ohio State University, Columbus, OH 43210 U.S.A. 

### PDF 第 1 页

Abstract—Hamming Quasi-Cyclic (HQC) has been selected in the last round of the post-quantum cryptography standardization. The HQC decryption involves decoding a concatenated Reed- Muller (RM) code and Reed-Solomon (RS) code. The error- correcting capability of the decoding algorithms decides the codeword length, which in turn determines the key size and the ciphertext size, and affects the implementation complexity. Previous HQC instantiations have adopted hard-decision RS decoding, which is straightforward but offers limited error- correcting performance. This paper proposes soft-decision RS decoding for HQC in order to improve the correction capability and accordingly reduce the codeword length. Soft information is extracted from intermediate results of RM decoding to determine the reliability of RS decoder input symbols with small hardware overhead. The trade-off between error-correcting performance gain and implementation complexity is analyzed across various soft-decision decoding schemes, and erasure-only RS decoding is selected. Furthermore, low-complexity hardware architectures are developed for the soft information extraction and erasure- only RS decoder. For HQC-128, the proposed soft-decision decoding achieves a 13% reduction in codeword length compared to the current HQC specification with smaller estimated logic area and shorter latency for overall HQC decryption module. 

### PDF 第 1 页

In response to the challenges of quantum computing pos- ing to conventional cryptosystems, the National Institute of Standards and Technology (NIST) initiated the post-quantum cryptography (PQC) standardization process \[1\]. In the most recent round, the code-based finalists included the McEliece cryptosystem \[2\]–\[5\], Bit Flipping Key Encapsulation (BIKE) \[6\]–\[8\], and Hamming Quasi-Cyclic (HQC) \[9\], and the HQC was selected for final standardization \[10\]. 

### PDF 第 1 页

The HQC decryption process is composed of polynomial multiplication and subtraction, followed by the decoding of a concatenated Reed-Muller (RM) and Reed-Solomon (RS) code. To satisfy the security requirements of HQC-λ, the decoding failure rate (DFR) must be below 2−λ \[9\]. The DFR is decided by the error-correcting performance of the decoding algorithms and the lengths of the codes. 

### PDF 第 1 页

The polynomial operations have been optimized in \[11\], \[12\]. The designs in \[13\]–\[15\] put together existing hardware architectures for the steps to implement the overall HQC system. The data flow was manually optimized to reduce the latency. High-level synthesis \[16\] and hardware-software co- design \[17\] were also explored in prior work. Algorithmic optimizations have been proposed for constrained processors 

### PDF 第 1 页

\[18\], and a unified architecture for different security levels is designed in \[19\]. However, previous implementations use hard-decision RS decoders. Compared to hard-decision RS decoding, RS decoding algorithms that utilize soft inputs, which are reliability information of the received symbols, can achieve the target DFR with a shorter codeword length. This means that the sizes of the keys and ciphertexts can be reduced. 

### PDF 第 1 页

This paper proposes an efficient soft-decision RS decod- ing solution for the HQC system. Our proposed scheme effectively utilizes the soft reliability information generated during RM decoding to greatly improve the error-correcting performance and correspondingly reduce the codeword length without causing any hardware overhead. First, the type of soft information that can be made available and the error-correcting performance of the RS decoder are jointly evaluated. By an- alyzing the achievable error-correcting performance gain, the complexity of the soft-decision RS decoder, and complexity of soft information extraction of various schemes, it was proposed to utilize erasure-only RS decoder. The extracted soft reliability information is ranked to identify the least reliable symbol positions, which are marked as erasures, to improve the error-correcting capability. Then low-complexity hardware architectures are developed for the soft information extraction and erasure-only RS decoder. For HQC-128, the proposed design reduces the codeword length by 13% compared to the current specification while achieving smaller estimated area and shorter latency for the overall HQC decryption module. 

### PDF 第 1 页

The HQC-public key encryption (PKE) scheme is composed of three components: key generation, encryption, and decryp- tion. It operates over binary field GF(2) in the polynomial quotient ring R = GF(2)\[X\]/(Xn −1). Each polynomial in the ring can be also represented by a vector consisting of its co- efficients. In key generation, x and y of fixed weight w, along with h, are sampled from R. Then the secret key and public key are generated as sk = (x, y) and pk = (h, s = x + hy), respectively. The encryption randomly samples r1 and r2 of weight wr and error polynomial e with weight we from R. Then the public key is used to encrypt a message m into a ciphertext c = (u = r1 + hr2, v = mG + sr2 + e), where mG denotes the codeword generated by encoding m using the RS code followed by the RM code. Each RM codeword is duplicated to produce m copies. In decryption, the polynomial v−uy is processed by a concatenated RM and RS decoder to retrieve the original message m. The version of HQC selected 

### PDF 第 1 页

2026 IEEE International Symposium on Circuits and Systems (ISCAS) | 979-8-3315-7769-8/26/$31.00 ©2026 IEEE | DOI: 10.1109/ISCAS66217.2026.11562887 

### PDF 第 2 页

Fig. 1. DFRs of the concatenated RM \[384, 8\] and RS \[nRS, 16\] code for HQC-128. for final standardization is Key Encapsulation Mechanism (KEM), which is constructed from the PKE components to securely establish a shared secret key. However, the same concatenated RM and RS codes are utilized. 

### PDF 第 2 页

The HQC decryption carries out RM decoding followed by RS decoding. Denote the length and dimension of an RM (RS) code by \[n, k\]RM(RS). To avoid algebraic attacks, the size of the ring, n, is the smallest prime greater than mnRMnRS \[9\]. Table I lists the parameters for λ = 128, 192, and 256. The lowest mnRM ·nRS coefficients of v−uy are the inputs to the concatenated decoding. They are grouped into nRS vectors of mnRM bits. Each vector is further divided into m groups of nRM bits. After mapping 0 and 1 to -1 and +1, respectively, the m groups are added up component-wise to generate an nRM-integer input vector to the RM decoder. This is referred to as the de-duplication process. Each vector is individually processed by the RM decoder to output kRM bits, which are interpreted as a single symbol over GF(2kRM ). The RS code is constructed over GF(2kRM ), and each symbol of RM decoder output becomes one input symbol for RS decoding. Representing the RS decoding output symbol in binary format gives the message m. 

### PDF 第 2 页

The decoding of RM codes can be carried out by the fast Hadamard transform (FHT) algorithm \[20\], whose outputs include 2kRM−1 integers. The binary representation of the index of the integer with the largest magnitude along with its sign are used to form the kRM-bit decoding output. Hard- decision RS decoding consists of syndrome computation, key equation solver (KES), and Chien search steps. The syndrome computation and Chien search are straightforward. The KES can be efficiently implemented by the enhanced parallel inver- sionless Berlekamp-Massey (ePIBM) algorithm \[21\]. 

### PDF 第 2 页

Besides, the DFR is required to be under 2−λ to avoid various attacks \[9\]. For the same code dimension and same decoding algorithm, the DFR decreases as the codeword length increases. Assuming the parameters of the RM code remain fixed, to reduce the key length, the minimum nRS to use for a certain decoding algorithm can be determined from a plot of the DFR vs. nRS curve. Such a curve for λ = 128 and an RS code of dimension kRS = 16 over GF(28) with hard-decision decoding is depicted in Fig. 1 from theoretical analysis \[9\]. It can be observed that nRS needs to be at least 45 to reach a DFR lower than 2−λ. Since kRS = 16, nRS must be an even number and nRS = 46 is chosen in the HQC proposal \[9\]. 

### PDF 第 2 页

Various settings have been exploited to utilize the mag- nitudes of the integers to generate reliability information. The maximum magnitude of the 2kRM−1 integers, denoted by max1, itself can be considered as reliability information. Alternatively, if max1 is substantially larger than max2, which is the magnitude of the second largest integer, the symbol corresponding to max1 is also more likely to be correct. Both of these approaches have been investigated in our work and it was found that using max1 −max2 leads to better estimation on the RS input reliability and hence lower DFR. However, fully pipelinable architecture with a parallel comparable tree for finding max1 is needed to reduce the latency. Finding max2 within the same latency causes large area overhead. Therefore, max1 itself is chosen to generate soft inputs to RS decoder in our design to reduce the hardware complexity. 

### PDF 第 2 页

Chase decoding and erasure decoding are two types of soft- decision RS decoding schemes with low hardware complexity. However, the Chase decoding would need two candidates symbols for each unreliable input symbol. Finding the second candidate would require the max2 value, and is not further investigated in this work. In this design, the focus is given to erasure-only RS decoding. 

### PDF 第 3 页

Fig. 3. Computation schedule of the proposed concatenated RM and RS decoder. 

### PDF 第 3 页

smallest max1 to be the erasures. The simulation results are shown in Fig. 1, and the curve is extrapolated using the method in \[6\] to lower DFR region. It can be observed that using nRS = 40 can meet the requirement of DFR< 2−128. For RS \[40, 16\] codes, 40-16>16. Although the 16 RM outputs with the largest max1 can be selected and assigned as non-erasures instead, the selector needs extra hardware to implement. 

### PDF 第 3 页

The second method tries to minimize the hardware com- plexity of erasure assignment by using a threshold. If the max1 generated from the RM decoding is lower than the threshold, then the corresponding symbol is assigned as an erasure. Such a scheme only requires simple comparators. Simulations have been carried out to exhaustively search for the optimal threshold, and the DFR using the optimal threshold is also shown in Fig. 1. It can be observed that there is a significant gap between the DFRs of the first and second erasure assignment methods. An \[nRS, kRS\] RS code can correct up to nRS −kRS erasures. When the number of erasures found from threshold comparison is more than nRS −kRS, extra erasures are discarded. When there are less than nRS −kRS erasures, random symbols are used to fill the number. These two cases of imprecise erasure assignment cause the performance degradation. To mitigate the degradation, more thresholds can be utilized. However, our simulations show that the improvement is marginal. 

### PDF 第 3 页

Although the selector requires extra complexity, it con- tributes to a small portion of the overall decryptor area. Con- sidering this, the first method of erasure assignment is adopted in our design, since it leads to substantial RS codeword length reduction. Our design is not using max2 for hardware complexity purpose. To justify the claims made in the previous subsectin, the DFR in the case that the nRS −kRS RM outputs with the smallest max1 −max2 are assigned erasures is also shown in Fig. 1. It can be observed that using max1 −max2 would further reduce the required RS codeword length to 38. 

### PDF 第 3 页

Fig. 2 presents the top-level block diagram of the HQC decryption. The input ciphertexts v and u are first processed by the polynomial operation module to compute v −uy. Since all involved polynomials are binary, the multiplication can be implemented by using the shift-and-add architectures proposed in \[14\], \[15\]. For each of the w nonzero entries in y, the dense u is shifted by the index of that entry, and the shifted terms are sequentially accumulated to produce the final product. Then the lowest mnRM · nRS coefficients of v −uy are partitioned into nRS segments of mnRM bits. Each segment goes through the de-duplication process and serves as an input vector to the RM decoder. Fig. 3 shows the computation schedule of the concatenated RM and RS decoders. In the RM decoder, the nRM-entry vector is sent to the FHT, which can be implemented by using the standard iterative butterfly architecture \[22\]. The output of the FHT is a vector consisting of 2kRM−1 integers. A binary tree can be used to find the max1 value and its index, from which the output of RM decoding is generated. The parallelism of the tree, ptree, can be chosen to trade off latency and complexity. 

### PDF 第 3 页

The RM decoding for the nRS segments is carried out one after another. The max1 value from each RM decoding is sent to the top-x selector as it is generated. The top-x selector takes one input at a time and iteratively finds the kRS largest max1 values. Different from existing top-x sorters \[23\], our design does not need the kRS entries to be sorted with respect to their relative magnitudes. Hence, the implementation architecture can be substantially simplified. Our proposed top-x selector keeps the kRS largest max1 values along with their indices in the corresponding RM decoding output vector among all the inputs it has received at any time. Inspired by the algorithm \[24\], our design also tracks the smallest entry among the kRS max1 values. When a new input arrives, it is compared against this minimum value. If the input is greater, then it replaces the minimum entry. Then comparisons are carried out among the updated set of kRS entries to find the minimum value. Since RM decoding takes many clock cycles, a simple comparator in a feedback loop can be utilized to complete the comparison in kRS −1 clock cycles. After all RM decoding outputs have been processed, the registers in our top-x selector hold the kRS largest max1 values and their indices. 

### PDF 第 3 页

The symbols received by the RS decoder other than those with the kRS largest max1 values are set as erasures. Erasure- only RS decoding consists of three main components: syn- drome computation, erasure locator and evaluator polynomials computation, and erasure magnitude computation. Assume that the vector of nRS symbols received by the RS decoder is \[r0, r1, . . . , rnRS−1\]. They are considered as the coefficients of a polynomial r(X) = r0 + r1X + · · · + rnRS−1XnRS−1. The symbols set to erasures are replaced by zero. Then the nRS − kRS syndromes are computed as Si = Pn−1 

### PDF 第 3 页

j=0 rjαij, (0 ≤i < nRS −kRS), where α is a primitive element of GF(2kRM ). The architecture for computing Si is shown in Fig. 4(a). A total of nRS −kRS such units are utilized in parallel to compute all syndromes in nRS clock cycles. 

### PDF 第 4 页

error locator and evaluator polynomials for hard-decision error-correcting RS decoding as in prior works \[14\], \[15\], our proposed design adopts direct polynomial multiplication to compute the erasure locator and evaluator polynomials to reduce the complexity. Denote the erasure locations by l0, l1, · · · , lnRS−kRS−1. The erasure locator polynomial is de- fined as Λ(X) = QnRS−kRS−1 

### PDF 第 4 页

i=0 (X −αli). This polynomial can be computed using the parallel architecture presented in Fig. 4(b) simultaneously with the syndrome computation. The registers Λ0 and Λ1 are initialized to αl0 and 1, respectively, for the first term (X −αl0). In each clock cycle, one more (X −αli), i > 0 is multiplied, and the coefficients of Λ(X) are located at the registers after nRS −kRS clock cycles. The syndromes can be considered as the coefficients of a syndrome polynomial S(X). The erasure evaluator polynomial Ω(X) is defined as Ω(X) = S(X)Λ(X) mod XnRS−kRS. This operation is realized by a polynomial multiplication architecture similar to that of an FIR filter as shown in Fig. 4(c), where the coefficients of Λ(X) are supplied serially and the coefficients of S(X) act as filter coefficients. The coefficients of Ω(X) are located in the registers after the last coefficient of Λ(X) is processed. 

### PDF 第 4 页

The magnitudes of the erased symbols are computed using Forney’s formula eli = Ω(α−li)/Λ′(α−li), which can be reformulated as eli = α−liΩ(α−li)/Λodd(α−li) \[25\], where Λodd(X) is a polynomial consisting of the odd coefficients of Λ(X). Ω(α−li) and Λodd(α−li) can be computed using the Chien search architecture. Since nRS is small and the latency of the RS decoding contributes to a small portion of the overall HQC decryption latency, a serial Chien search architecture as depicted in Fig. 4(d) is employed for each of Ω(X) and Λodd(X) in our design to reduce the area requirement. 

### PDF 第 4 页

Table II lists the hardware requirement and latency of each component in the proposed erasure-only RS decoder with the reduced codeword length. For the operations in GF(28), the areas for an adder, a general multiplier, and an inverter are approximately the area requirement of 8, 100, and 148 XOR gates, respectively. The areas of 1 bit of memory, multiplexer, and register can be estimated as the areas of 1, 1, and 3 XOR gates, respectively \[25\]. The area of a constant multiplier 

### PDF 第 4 页

General Add. Inv. Constant Mux Reg. Latency mult. mult. (8-bit) (8-bit) (# of clks) Syn. comp. 0 24 0 24 0 24 40 Λ(X) comp. 25 24 0 0 2 25 24 Ω(X) comp. 24 23 0 0 0 24 24 Mag. comp. 2 0 1 37 36 39 40 

### PDF 第 4 页

TABLE III AREA AND LATENCY COMPARISON FOR THE HQC-128 DECRYPTION 

### PDF 第 4 页

Area Latency Area Latency (# of XORs) (# of clks) (# of XORs) (# of clks) Poly. operations 34332 8125 39006 9313 RM decoder 20362 760 19702 874 Top-x selector 748 + 16 / / RS decoder 10011 104 11816 122 

### PDF 第 4 页

depends on the constant operand, and can be estimated as the area of 15 XOR gates on average in our design \[26\]. 

### PDF 第 4 页

The area and latency of the overall HQC-128 decryption uti- lizing the proposed erasure-only RS decoder and top-x selector are analyzed and listed in Table III. Due to the improved error- correcting capability of the proposed soft-decision decoder, nRS is reduced from 46 to 40. Hence, the codeword length of the proposed design is reduced to 15361, which is the smallest primitive prime larger than nRSnRM = 15360. The area and latency of each module in the prior HQC decryptors with the original RS \[46, 16\] code using the hard-decision ePIBM decoder \[14\], \[15\] are also listed in the table. Since the critical path delays are similar, the latency is compared by the number of clock cycles. The polynomial operations process 128 bits at a time. The FHT takes kRM −1 = 7 clock cycles. Using ptree = 16 and taking into account the de-duplication, each RM decoding is completed in 3 + 7 + (128/16 + 1) = 19 clock cycles. The proposed design has smaller area and shorter latency than the prior works in polynomial operations, RM decoder, and RS decoder because of the smaller nRS. The top- x selector needs kRS clock cycles to incorporate one entry to the set of entries it keeps. All these updates overlap with RM decoding except the last one. Hence, it adds kRS = 16 clock cycles to the latency. Overall, our proposed design reduces the codeword length, area requirement and latency by 13%, 7%, and 13%, respectively. 

### PDF 第 5 页

Available: https://csrc.nist.gov/projects/post-quantum-cryptography \[2\] R. Misoczki, J.-P. Tillich, N. Sendrier, and P. S. L. M. Barreto, “MDPC- 

### PDF 第 5 页

McEliece: new McEliece variants from moderate density parity-check codes,” Proc. IEEE Intl. Symp. on Info. Theory, pp. 2069-2073, Oct. 2013. \[3\] J. Cai and X. Zhang, “Low-complexity parallel Min-sum medium- 

### PDF 第 5 页

density parity-check decoder for McEliece cryptosystem,” IEEE Trans. on Circuits and Syst.-I, vol. 70, no.12, pp. 5328-5338, Oct. 2023. \[4\] J. Cai and X. Zhang, “Highly efficient parallel row-layered Min- 

### PDF 第 5 页

Sum MDPC decoder for McEliece cryptosystem,” arXiv preprint arXiv:2407.12695, Jul. 2024. \[5\] J. Cai and X. Zhang, “Low-latency parallel row-layered Min-sum MDPC 

### PDF 第 5 页

sion. NIST. Accessed: Sep. 2024. \[Online\]. Available: https://bikesuite.org \[7\] J. Cai and X. Zhang, “Efficient layered new bit-flipping QC-MDPC 

### PDF 第 5 页

decoder for BIKE post-quantum cryptography,” Proc. IEEE Intl. Symp. on Circuits and Syst., pp. 1-5, May 2025. \[8\] J. Cai and X. Zhang, “Low-latency parallel row-layered Min-sum de- 

### PDF 第 5 页

quantum cryptography standardization process,” NIST, NIST IR 8545, Mar. 2025. \[11\] Y. Tu, P. He, C. K. Koc, and J. Xie, “LEAP: lightweight and efficient 

### PDF 第 5 页

accelerator for sparse polynomial multiplication of HQC,” IEEE Trans. on Very Large Scale Integr. Syst., vol.31, no.6, pp. 892–896, Mar. 2023. \[12\] P. He, Y. Tu, and J. Xie, “LOCS: low-latency and constant-timing 

### PDF 第 5 页

implementation of fixed-weight sampler for HQC,” Proc. IEEE Intl. Symp. on Circuits and Syst., pp. 1-5, May 2023. \[13\] S. Deshpande, M. Nawan, K. Nawaz, J. Szefer, and C. Xu, “Fast and 

### PDF 第 5 页

efficient hardware implementation of HQC,” IACR Cryptol. ePrint Arch., vol. 2022, no. 1, pp. 1183-1212, Sep. 2023. \[14\] C. Li, S. Song, J. Tian, Z. Wang, and C. K. Koc, “An efficient hardware 

### PDF 第 5 页

design for fast implementation of HQC,” Proc. IEEE Intl. Syst.-on-Chip Conf., pp. 1-6, Sep. 2023. \[15\] F. Antognazza, A. Barenghi, and G. Pelosi, “A high efficiency hardware 

### PDF 第 5 页

design for the post-quantum KEM HQC,” Proc. IEEE Intl. Symp. on Hardware Oriented Sec. and Trust, pp. 1-11, May 2024. \[16\] C. Aguilar-Melchor et al. “Towards automating cryptographic hardware 

### PDF 第 5 页

implementations: a case study of HQC,” Proc. Intl. Workshop on Code- Based Crypto., pp. 62-76, May 2022. \[17\] M. Schoffel, J. Feldmann, and N. Wehn, “Code-based cryptography in 

### PDF 第 5 页

IoT: a HW/SW co-design of HQC,” Proc. IEEE World Forum on Inet. of Things, pp. 1-7, Jun. 2023. \[18\] R. Aissaoui , J.-C. Deneuville, C. Guerber, and A. Pirovano, “A 

### PDF 第 5 页

performant quantum-resistant KEM for constrained hardware: optimized HQC,” Proc. Intl. Conf. on Sec. and Crypto., pp. 668-673. Sep. 2024. \[19\] F. Antognazza, A. Barenghi, and G. Pelosi, “An efficient and unified 

### PDF 第 5 页

RTL accelerator design for HQC-128, HQC-192, and HQC-256,” IEEE Trans. on Computers, vol. 74, no. 7, pp. 2306-2320, Jul. 2025. \[20\] Y. Be’ery and J. Snyders, “Optimal soft decision block decoders based 

### PDF 第 5 页

IEEE Trans. on Comms., vol. 63, no. 8, pp. 2741–2761, Jun. 2015. \[22\] M. Hashemipour-Nazari, K. Goossens, and A. BalatsoukasStimming, 

### PDF 第 5 页

“Hardware implementation of iterative projection-aggregation decoding of Reed-Muller codes,” Proc. IEEE Intl. Conf. on Acoust., Speech and Signal Processing, pp. 8293–8297, Jun. 2021. \[23\] W. Chen, W. Li, and F. Yu, “A hybrid pipelined architecture for high 

### PDF 第 5 页

performance tok-x sorting on FPGA,” IEEE Trans. on Circuits and Syst.- II, vol. 67, no. 8, pp. 1449-1453, Aug. 2020. \[24\] A. Shanbhag, H. Pirk, and S. Madden, “Efficient top-k query processing 

### PDF 第 5 页

\[25\] J. Zhu and X. Zhang, “High-speed re-encoder design for algebraic soft- 

### PDF 第 5 页

decision Reed–Solomon decoding,” Proc. IEEE Intl. Symp. on Circuits and Syst., pp. 465–468, May 2010. \[26\] X. Zhang and Y. Zheng, “Systematically re-encoded algebraic soft- 

### PDF 第 5 页

decision Reed–Solomon decoder,” IEEE Trans. on Circuits and Syst.-II, vol. 59, no. 6, pp. 376-380, May 2012. 

