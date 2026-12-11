# A Sparse Polynomial Multiplier for HQC Integrating Parallelism and Power-Based Side-Channel Countermeasures

[PDF](../../../2025/2025-SparseParallel.pdf) · SHA-256 5174cd3ac3dff08c34176ef726466595936de620e50ad22ce7be2542496adbdf

共 7 个表格区域、26 行、136 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2025-SparseParallel-P005-T01 · PDF 第 5 页 · Table 1

Table 1: HQC instances and parameters relevant to sparse–dense multiplications (with

[原表](2025-SparseParallel-P005-T01.png) · 提取方式 pdf_text

| 行号 | and parameters Instance Security | relevant | to n | sparse–dense ω | ωr |
| --- | --- | --- | --- | --- | --- |
| 2025-SparseParallel-P005-T01-R001 | HQC-1 NIST-1 | 17 | 669 | 66 | 75 |
| 2025-SparseParallel-P005-T01-R002 | HQC-3 NIST-3 | 35 | 851 | 100 | 114 |
| 2025-SparseParallel-P005-T01-R003 | HQC-5 NIST-5 | 57 | 637 | 131 | 149 |

## 2025-SparseParallel-P014-T01 · PDF 第 14 页 · Table 2

Table 2: Area and performance results of the dummy insertion module on Xilinx

[原表](2025-SparseParallel-P014-T01.png) · 提取方式 pdf_text

| 行号 | Table 2: Area and Artix-7 xc7a200t FPGA. (ephemeral weight). Param Set nd | performance Left value Slices | results of the corresponds to FPGA LUT (×103) | dummy insertion ω (secret weight) Utilization FF (×103) | module on Xilinx and right value to ωr Latency BRAM (cycles) |
| --- | --- | --- | --- | --- | --- |
| 2025-SparseParallel-P014-T01-R001 | HQC-1 (18, | 14) 42 | 240 | 38 | 1 (212, 230) |
| 2025-SparseParallel-P014-T01-R002 | HQC-3 (36, | 34) 47 | 278 | 39 | 1 (346, 378) |
| 2025-SparseParallel-P014-T01-R003 | HQC-5 (58, | 54) 48 | 301 | 38 | 1 (534, 572) |

## 2025-SparseParallel-P015-T01 · PDF 第 15 页 · Table 3

Table 3: Area and performance results of the shift-register module on Xilinx Artix-7

[原表](2025-SparseParallel-P015-T01.png) · 提取方式 pdf_text

| 行号 | Table 3: Area xc7a200t Param | and FPGA. Slices | performance FPGA LUT | results Utilization FF | of the BRAM (36Kb) | shift-register nd | module † | on Latency | Xilinx Artix-7 (cycles) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2025-SparseParallel-P015-T01-R001 | HQC-1 | 202 | 657 | 159 | 2 | 18 / | 14 | 29,326 | / 29,745 |
| 2025-SparseParallel-P015-T01-R002 | HQC-3 | 200 | 648 | 164 | 3 | 36 / | 34 | 98,041 / | 103,741 |
| 2025-SparseParallel-P015-T01-R003 | HQC-5 | 209 | 648 | 164 | 5 | 58 / | 54 | 225,805 | / 234,910 |

## 2025-SparseParallel-P018-T01 · PDF 第 18 页 · Table 4

Table 4: FPGA implementation results for HQC sparse polynomial multipliers based on

[原表](2025-SparseParallel-P018-T01.png) · 提取方式 pdf_text

| 行号 | Table 4: FPGA the secret Reference | weight ω LUT | implementation on Xilinx FF | results Artix-7 Slices | for HQC xc7a200t BRAM (36Kb) HQC-1 (ω | sparse (32-bit Cycles = 66) | polynomial multipliers based on bandwidth). Area–Time CPA Prot. (Slices×Cycles) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2025-SparseParallel-P018-T01-R001 | \[THKX23\] | 214 | 152 | 146* | 2 | 36,565 | 5,338,490 ✗ |
| 2025-SparseParallel-P018-T01-R002 | \[DXN+23\] | 412 | 189 | 139 | 1 | 36,698 | 5,101,022 ✗ |
| 2025-SparseParallel-P018-T01-R003 | This Work | 657 | 159 | 202 | 2 | 29,326 | 5,923,852 ✓ |
| 2025-SparseParallel-P018-T01-R004 | \[THKX23\] | 238 | 156 | 172* | 4 | 111,301 | 19,143,772 ✗ |
| 2025-SparseParallel-P018-T01-R005 | \[DXN+23\] | 387 | 193 | 131 | 2 | 112,402 | 14,724,662 ✗ |
| 2025-SparseParallel-P018-T01-R006 | This Work | 648 | 164 | 200 | 3 | 98,041 | 19,608,200 ✓ |
| 2025-SparseParallel-P018-T01-R007 | \[THKX23\] | 211 | 158 | 168* | 8 | 236,194 | 39,680,592 ✗ |
| 2025-SparseParallel-P018-T01-R008 | \[DXN+23\] | 397 | 199 | 134 | 3 | 236,457 | 31,685,238 ✗ |
| 2025-SparseParallel-P018-T01-R009 | This Work | 648 | 164 | 209 | 5 | 225,805 | 47,193,245 ✓ |

## 2025-SparseParallel-P018-T02 · PDF 第 18 页 · Table 5

Table 5:

[原表](2025-SparseParallel-P018-T02.png) · 提取方式 pdf_text

| 行号 | Table 5: (n=12,323, Reference | FPGA ω=71, 32-bit LUT | implementation FF | bandwidth) on Slices BIKE-1 | results for Xilinx BRAM (36Kb) (n=12,323, | BIKE-1 sparse Artix-7 xc7a200t Cycles ω=71) | polynomial multipliers FPGA. Area–Time CPA Prot. (Slices×Cycles) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2025-SparseParallel-P018-T02-R001 | \[RBCGG22\] | 319 | 127 | 132 | 2 | 27,691 | 3,655,212 ✗ |
| 2025-SparseParallel-P018-T02-R002 | This Work | 647 | 155 | 194 | 2 | 19,036 | 3,692,984 ✓ |

## 2025-SparseParallel-P019-T01 · PDF 第 19 页 · Table 6

Table 6: Qualitative effect of each countermeasure (relative to baseline shift-and-add).

[原表](2025-SparseParallel-P019-T01.png) · 提取方式 pdf_text

| 行号 | validating the co-design Table 6: Qualitative Configuration | approach described effect of each Cycles | in Section 1.1. countermeasure (relative to baseline shift-and-add). Slices Side-Channel Resistance |
| --- | --- | --- | --- |
| 2025-SparseParallel-P019-T01-R001 | Baseline | 36.8K | 88 – |
| 2025-SparseParallel-P019-T01-R002 | + Dummy Insertion | 56.9K (↑1.55× | slower) 88 ↑(real index obfuscation) |
| 2025-SparseParallel-P019-T01-R003 | + Parallelization | 18.9K (↓0.51× | faster) 697 (↑7.9× area) ↑(CPA hypothesis complexity) |
| 2025-SparseParallel-P019-T01-R004 | + Dummy + Parallel + | Shuffle 29.2K (↓0.79× | faster) 202 (↑2.3× area) ⊚(highest SCA resistance achieved) |

## 2025-SparseParallel-P023-F01 · PDF 第 23 页 · Table 7

Table 7: Resource and performance at HQC-1 (Artix-7, 32-bit bandwidth). Baseline and

[原表](2025-SparseParallel-P023-F01.png) · 提取方式 pdf_text

| 行号 | state \[NRR06, for the Table 7: This Work Design | CPRR13\]. \[DXN+23\] and our Resource and are measured; Slices | Table 7 design. performance masked BRAM | summarizes at HQC-1 figures are Cycles | these estimates alongside measured results (Artix-7, 32-bit bandwidth). Baseline and conservative estimates. AT (S×C) RNG TVLA (1st) Notes |
| --- | --- | --- | --- | --- | --- |
| 2025-SparseParallel-P023-F01-R001 | \[DXN+23\] | 139 | 1 | 36,698 | 5.10M – fails fast, vulnerable |
| 2025-SparseParallel-P023-F01-R002 | This Work | 202 | 2 | 29,326 | 5.92M yes pass (0.03%) parallel + dummy + shuffle |

## 正文指标与公式原文

### PDF 第 1 页

Jaeho Jeon1, Suseong Lee1, Myeongjun Kim2, Eunyoung Seo1, Myunghyun Cho3, Seonggyeom Kim3, Bo Gyeong Kang3 and Young-Sik Kim1 

### PDF 第 1 页

1 Department of Electrical Engineering and Computer Science, DGIST, Daegu, Korea, dgwogh@dgist.ac.kr,mercury@dgist.ac.kr,eyseo_dgist@dgist.ac.kr,ysk@dgist.ac.kr 

### PDF 第 1 页

Abstract. The Hamming Quasi-Cyclic (HQC) scheme has recently been standardized as a post-quantum key encapsulation mechanism (KEM), emphasizing the importance of efficient and secure hardware realizations on embedded platforms. However, HQC relies heavily on sparse–dense polynomial multiplications, where conventional shift- and-add architectures remain both performance- and security-critical. In FPGA implementations, these multiplications dominate execution time—occupying 59.5%, 56.1%, and 58.3% of the total latency for KeyGen, Encap, and Decap, respectively—and are further vulnerable to correlation power analysis (CPA) due to deterministic, index-driven memory access patterns. As countermeasures, parallelization improves performance at the cost of additional area. Dummy insertion with random shuffling mitigates leakage but incurs extra cycle overhead. To address this, we propose a co-designed dummy-inserted parallel shift-and-add multiplier for HQC. The design integrates dummy insertion and two-index paral- lelism in a complementary manner, achieving reduced cycles with area efficiency while providing intrinsic resistance to CPA. Implemented on a Xilinx Artix-7 FPGA, the proposed architecture achieves up to a 1.25× speedup over the baseline sequential multiplier while maintaining near–state-of-the-art area–time efficiency—incurring only a 1.16× AT overhead to simultaneously deliver accelerated performance and CPA resistance. Test Vector Leakage Assessment (TVLA) measurements and theoretical analysis confirm that the parallel architecture effectively suppresses power- based side-channel leakage and provides inherent resistance against CPA—reducing significant leakage points from 4.29% to 0.09%. This work demonstrates that per- formance and side-channel resistance can be jointly optimized through synergistic hardware–algorithm co-design, offering a practical and scalable HQC accelerator for post-quantum embedded systems. 

### PDF 第 1 页

The advancement of quantum computing presents a significant threat to classical public-key cryptographic systems such as RSA \[RSA78\] and ECC \[Mil86\]. In particular, Shor’s algo- rithm \[Sho94\] has demonstrated the ability to efficiently break these schemes in polynomial time on a quantum computer. In response, the US National Institute of Standards and 

### PDF 第 2 页

2 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 2 页

Technology (NIST) initiated the Post-Quantum Cryptography (PQC) standardization pro- cess \[BL17, CCJ+16\]. As a result, in 2022, several PQC schemes, such as the lattice-based key encapsulation mechanism (KEM) CRYSTALS-Kyber \[BDK+18\], the lattice-based sig- nature schemes CRYSTALS-Dilithium \[DKL+18\] and Falcon \[FHK+18\], and the stateless hash-based signature scheme SPHINCS+ \[BHK+19\], were selected as new NIST PQC standards. Recognizing that diversified assumptions about computational hardness are essential for robust cryptographic security, the standardization process emphasized the inclusion of schemes based on diverse mathematical foundations \[AAC+22\]. Accordingly, the fourth-round KEM finalists featured code-based candidates such as BIKE \[ABB+22\], Classic McEliece \[BCL+17\], and Hamming Quasi-Cyclic (HQC) \[MAB+18\], with HQC officially adopted as a new standard in 2025 \[ABC+25\]. Beyond theoretical robustness, NIST has underscored the importance of practical perfor- mance, particularly for embedded and resource-constrained hardware platforms \[AAC+22\]. This focus extends beyond general-purpose computing to include lightweight devices such as IoT nodes and smart cards, where efficient cryptographic implementations are vital for real-world deployment. Consequently, an increasing number of studies have explored FPGA- and ASIC-based implementations of PQC algorithms \[DHSY24, XL21, ALCZ20\]. In the case of HQC, several works have examined FPGA acceleration of its key components \[DXN+23, THKX23, RBCGG22, ABP25, ABPS24\], with particular emphasis on sparse–dense polynomial multiplication—a core and performance-critical operation. While the HQC specification and reference software deliberately avoid shift-and-add multipliers, whose control flow depends on secret sparse indices \[MAB+18\], many hardware designs still employ this approach for efficiency. Recently, a power side-channel key-recovery attack on a BIKE FPGA implementation \[BZKG24\]—which shares structural similarities with HQC—has demonstrated the practical vulnerability of such architectures, highlighting the need for more robust and side-channel-aware hardware countermeasures. 

### PDF 第 2 页

Figure 1: Performance–security trade-off in HQC polynomial multiplication. Dummy insertion improves side-channel resistance but increases latency, whereas parallelization reduces latency at the cost of area. 

### PDF 第 3 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 3 

### PDF 第 3 页

• Performance bottleneck. The sequential nature of shift-and-add makes it inher- ently slow. In a full HQC hardware implementation by Deshpande et al. \[DXN+23\], polynomial multiplications dominate the total runtime—occupying 59.5% of Keygen, 56.1% of Encap, and 58.3% of Decap. 

### PDF 第 3 页

• Side-channel vulnerability. The index-driven control flow leaks determinis- tic, cycle-aligned memory accesses that correlate with secret indices. Beckwith et al. \[BZKG24\] showed that such leakage enables full key recovery with only dozens of traces. 

### PDF 第 3 页

Figure 2 maps existing HQC multiplier designs across area and latency. Individual countermeasures push toward opposite extremes: dummy insertion improves security but slows execution (➀), while parallelization speeds up computation at significant area cost (➁). Prior work thus trades performance for security, or vice versa. 

### PDF 第 3 页

0 100 200 300 400 500 600 700 Area (Slices) 

### PDF 第 3 页

Figure 2: Hardware implementation trade-offs among HQC multiplier designs on Xilinx Artix-7 (xc7a200t, 32-bit bandwidth). The plot compares area (Slices) and latency (Cycles), with marker color indicating side-channel resistance level (0–3). The proposed co-designed architecture achieves 1.16× AT overhead compared to SOTA while offering both 1.25× higher speed and strong side-channel resistance compared with prior SOTA \[DXN+23\]. 

### PDF 第 4 页

4 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 4 页

We break this trade-off by co-designing dummy insertion and parallelization so they reinforce each other. Inserting canceling dummy pairs bounds the maximum rotation distance, which in turn allows shallower shift registers for parallel execution. The result (arrow ➂in Fig. 2) is a multiplier that runs faster than the baseline while using minimal area overhead and providing strong side-channel protection. This work makes three contributions: 

### PDF 第 4 页

1. Co-designed dummy–parallel architecture. We combine dummy insertion, randomized scheduling, and two-index parallelism to achieve both speed and security with low area overhead. 

### PDF 第 4 页

2. Empirical validation. Hardware measurements on a Xilinx Artix-7 (xc7a200t) demonstrate that the proposed design achieves a 1.25× higher speed compared to the SOTA shift-and-add multiplier, while significantly improving first-order TVLA results (Fixed-vs-Random |t| < 4.5). 

### PDF 第 4 页

3. Lightweight implementation. The design maintains high efficiency under single- port 32-bit BRAM constraints, incurring only a 1.45× area overhead to deliver enhanced performance and side-channel resistance, demonstrating its practicality for embedded and resource-constrained PQC hardware. 

### PDF 第 4 页

• ⊕: bitwise XOR (addition in F2). “·”: polynomial multiplication in F2\[X\]/(Xn−1). 

### PDF 第 4 页

• ωr (= ωe in HQC spec): Hamming weight of ephemeral sparse vectors r1, r2 and noise e. 

### PDF 第 5 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 5 

### PDF 第 5 页

• sparse_BRAM: BRAM storing packed sparse indices. Each 32-bit word holds two 16-bit indices. In the baseline (single) mode, it stores ω words corresponding to all nonzero indices. In the parallel mode, dummy insertion increases the total count, resulting in about ⌈(ω + 2nd)/2⌉valid words. 

### PDF 第 5 页

• acc_BRAM: BRAM for the accumulator (size ≈2n bits), organized as Wacc = ⌈2n/bandwidth⌉words. 

### PDF 第 5 页

Recently, NIST has selected HQC KEM as a standard PQC KEM scheme \[MAB+18\]. HQC is a code-based public-key encryption (PKE) scheme whose IND-CPA security is proven based on the hardness of the syndrome decoding problem on random codes. It can be converted into a KEM that satisfies IND-CCA2 security. In this paper, we focus on the HQC-PKE procedures (Keygen, Encrypt, Decrypt), which form the hardware core, and refer to Appendix C for the KEM details. Table 1 summarizes the HQC core parameters used for the sparse polynomial multiplication considered in this paper. The algorithmic descriptions follow the official HQC specification \[MAB+18\]. 

### PDF 第 5 页

Table 1: HQC instances and parameters relevant to sparse–dense multiplications (with ωr = ωe) 

### PDF 第 5 页

HQC Keygen The key idea in the Keygen procedure lies in the sampling steps. First, SampleFixedWeightVect is executed with the set Rω to generate the vectors x and y of fixed Hamming weight ω. These vectors constitute the decryption key dkPKE and represent the secret values of the scheme. Since ω is much smaller than the polynomial length n, both x and y are sparse. Next, the vector h is sampled uniformly at random from the entire space, and thus behaves as a dense polynomial. Finally, the dense vector h is multiplied with the sparse vector y, and the result is combined with x to compute s = x ⊕(h · y), which forms part of the encryption key ekPKE (see Algorithm 1). 

### PDF 第 6 页

6 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 6 页

HQC Encrypt Based on the public encryption key ekPKE produced in Keygen, the procedure encrypts the message m. The encoder first reconstructs the public polynomial h (dense) from ekPKE, and then samples fresh ephemeral randomness for this encryption: the fixed–weight vectors r2 and r1 (both sparse with weight ωr), and the noise vector e (sparse with weight ωe). The ciphertext components are computed as u = r1 ⊕(h · r2) and v = C.Encode(m) ⊕Truncate(s · r2 ⊕e, ℓ), where s is the dense key part stored in ekPKE. For each encryption, r1, r2, and e are re-sampled to guarantee IND-CPA security (fresh ciphertexts for the identical message) and to decorrelate cycle-level activity across traces, complementing dummy insertion and shuffling. 

### PDF 第 6 页

HQC Decrypt Given the decryption key dkPKE and ciphertext cPKE = (u, v), the decoder regenerates the fixed–weight secret vector y and computes m = C.Decode   v −Truncate(u · y, ℓ)  . The inner product u·y is a dense–sparse multiplication, as highlighted in Algorithm 3. 

### PDF 第 6 页

• In Algorithm 1, the computation h · y involves the dense public polynomial h and the sparse secret polynomial y. 

### PDF 第 7 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 7 

### PDF 第 7 页

• In Algorithm 2, the computations h · r2 and s · r2 involve the sparse ephemeral secret vector r2 and the dense public-key components h and s. 

### PDF 第 7 页

• In Algorithm 3, the computation u · y involves the dense ciphertext component u and the sparse secret polynomial y. 

### PDF 第 7 页

2.3 Correlation Power Attack 

### PDF 第 7 页

Overview. Correlation Power Analysis (CPA) \[BCO04\] is a first-order side-channel attack that measures the linear correlation between predicted switching activity and measured power consumption. Given N traces of length L, the Pearson correlation for a key hypothesis κ is 

### PDF 第 7 页

Leakage source. In CMOS circuits, dynamic power mainly arises from logic transitions; each 0→1 or 1→0 switch charges or discharges the load capacitance, making the number of bit toggles proportional to power consumption. 

### PDF 第 7 页

We follow the Test Vector Leakage Assessment (TVLA) methodology proposed by Goodwill et al. \[GGJR+11\], which employs Welch’s two-sample t-test to statistically detect side- channel leakage. TVLA performs a pass/fail test to determine whether an implementation exhibits distinguishable data-dependent variations in its power traces. In essence, it evaluates whether two groups of traces—collected under different conditions—originate from the same underlying distribution. If the t-statistic remains small across all time samples, the implementation is considered non-leaking at the tested order. 

### PDF 第 7 页

Statistical model. Given two sets of traces, group 0 and group 1, with means µ0, µ1, standard deviations σ0, σ1, and sample sizes n0, n1, the Welch’s t-statistic is computed as: 

### PDF 第 8 页

8 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 8 页

3.1 Shift-and-add Multiplier 

### PDF 第 8 页

As discussed in Algorithms 1, 2, and 3, the core products in HQC-PKE are h·y, h·r2, s·r2, and u·y. In each case, one operand is dense (public or ciphertext component) while the other is sparse and tied to secret or ephemeral secret material (x, y, r2). A naive schoolbook multiplication over F2\[X\]/(Xn−1) requires O(n2) bit-operations, producing all partial products (left of Fig. 3). 

### PDF 第 8 页

Figure 3: Comparison of schoolbook dense–sparse multiplication (left) versus shift-and-add (right). In the naive schoolbook approach every partial product is generated, resulting in O(n2) complexity. In the shift-and-add approach, only the ω nonzero positions of the sparse operand are processed, each producing a shifted copy of the dense operand (j0, j1, . . .), resulting in O(ωn) complexity. 

### PDF 第 8 页

As a result, many hardware implementations of code-based PQC schemes adopt the shift-and-add method for dense–sparse multiplications. For instance, Deshpande et al.\[DXN+23\] present a full HQC FPGA implementation based on a conventional shift- and-add multiplier, while Richter et al. \[RBCGG22\] report an FPGA implementation of BIKE, which employs the same sparse–dense multiplication principle but with different parameter sizes and code dimensions. Moreover, the LEAP multiplier \[THKX23\] focuses on HQC and provides a standalone optimized implementation of the multiplication unit. 

### PDF 第 9 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 9 

### PDF 第 9 页

Antognazza et al. \[ABPS24\] also implemented a complete HQC hardware architecture, maintaining the shift-and-add approach but exploring parallel configurations depending on the memory bandwidth and the number of memory ports, thereby improving throughput under various FPGA resource constraints. Although the implementation details vary across these works, the underlying principle is the same: partial products of the dense polynomial are shifted according to the indices of the sparse operand and accumulated via XOR. In this work we developed our own baseline shift-and-add multiplier (Fig. 4) that captures this common logic, in order to provide a fair comparison with the proposed parallel architecture and to evaluate side-channel resistance under identical conditions. 

### PDF 第 9 页

Baseline configuration. All performance and security evaluations use the HQC-1 parame- ters, where n = 17,669 and ω = 66, with a 32-bit memory interface (i.e., bandwidth = 32). The sparse indices are stored in sparse_BRAM, where each 32-bit word holds a single 16-bit index (one index per word for simplicity in the baseline). Since ω = 66, this results in a total of 66 words stored in sparse_BRAM. The dense operand is divided into Wdense = ⌈n/bandwidth⌉= ⌈17,669/32⌉= 553, and the accumulator polynomial, which has twice the length, requires Wacc = ⌈2n/bandwidth⌉= ⌈35,338/32⌉= 1,105 words in acc_BRAM. Thus, sparse_BRAM, dense_BRAM, and acc_BRAM respectively store 66, 553, and 1,105 32-bit words in the HQC-1 baseline configuration. When the multiplier receives a start signal, the controller issues a sparse_addr request to fetch the first index from sparse_BRAM. From the index value, it computes the target accumulator address (acc_addr) in word-level granularity, as well as the fine-grained bit shift. The word-level shift determines the offset into acc_BRAM, while the bit-level shift controls the alignment of the dense operand inside the xor_adder unit. 

### PDF 第 9 页

dense BRAM \[552:0\] 

### PDF 第 9 页

acc BRAM \[1104:0\] 

### PDF 第 9 页

Figure 4: Block diagram of the baseline shift-and-add multiplier. The design consists of three main BRAMs (sparse, dense, and accumulator), a controller, and the xor_adder module that performs word- and bit-shifts followed by XOR accumulation. 

### PDF 第 9 页

Example. For instance, suppose that the first index fetched from sparse_BRAM\[0\] is 148. Since the memory bandwidth is 32 bits, the corresponding word and bit offsets are computed as 

### PDF 第 9 页

In this case, the controller requests acc_BRAM\[4\] for accumulation and forwards bit_shift = 20 to the xor_adder.v module, which performs a 20-bit left rotation of the dense input word before the XOR operation. This example illustrates how the system separates the 

### PDF 第 10 页

10 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 10 页

coarse (word-level) address computation from the fine-grained (bit-level) alignment within the datapath. The xor_adder.v module contains two registers that can delay and align the dense input by the required bit shift. Each 32-bit word from dense_BRAM is shifted accordingly, then XORed with the corresponding acc_in value from acc_BRAM. The result (xor_result) is written back into acc_BRAM. This process is repeated for all 553 dense words. The operation continues iteratively for all ω = 66 nonzero positions of the sparse operand. Consequently, the total latency of the baseline design can be expressed as: 

### PDF 第 10 页

where Wdense is 553. For the HQC-1 configuration, cyclesbaseline is evaluated as approxi- mately 36,830 cycles. 

### PDF 第 10 页

3.2 CPA on shift-and-add Multiplier 

### PDF 第 10 页

Beckwith et al. \[BZKG24\] present a practical Correlation Power Analysis (CPA) key- recovery attack against an FPGA implementation of BIKE that uses a sequential shift-and- add multiplier (the RacingBIKE design \[RBCGG22\]). The attack demonstrates that the sequential, index-driven nature of the multiplier produces a large number of exploitable intermediate values within each power trace, enabling coefficient-by-coefficient recovery of the sparse secret polynomial with relatively few traces. In Fig. 5 we indicate two classes of datapath signals relevant to the attack: the red- dashed region (the signals actually exploited in Beckwith et al.) and a yellow-dashed region (a plausible secondary leakage point). Concretely, the red-dashed signals correspond to the accumulator I/O in our baseline multiplier (see Fig. 4), i.e. the word-level inputs/outputs that appear as acc_in\[31:0\] (these are the signals labeled as resa_in, resb_in in the reference design). The yellow-dashed region corresponds to the final write-back path (the value we call xor_result\[31:0\], labeled as res_out in the reference figure). Both sets of signals show secret-dependent, cycle-aligned activity in a sequential shift-and-add datapath. 

### PDF 第 10 页

Figure 5: Target datapath of the CPA attack in BIKE’s shift-and-add multiplier, adapted from Beckwith et al. \[BZKG24\]. The leakage is concentrated around accumulator memory I/O signals (resa_in, resb_in), which CPA exploits to recover sparse secret coefficients. The write-back signal (res_out) is also a plausible leakage point. 

### PDF 第 11 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 11 

### PDF 第 11 页

r = 12,323 and ω = 71. The attacker forms hypotheses for the nonzero index/rotation of each coefficient of h0 (i.e., guesses in the range 0 . . . r −1), and for each hypothesis computes the corresponding intermediate memory outputs of the shift-and-add datapath. The primary leakage target in the implementation is the accumulator memory I/O (signals denoted resa_in, resb_in), which correlates strongly with measured power samples. Operationally, Beckwith et al. divide the recovery into three phases: 

### PDF 第 11 页

3. Recover the remaining bit-shift bits by modeling memory read/write behavior and correlating predictions with power traces. 

### PDF 第 11 页

For each guess, the adversary computes hypothetical memory outputs (using public c0 and partial key information) and applies a Hamming-distance leakage model against measured traces to select the most likely hypothesis. Beckwith et al. report very low Measurement-to-Disclosure (MTD) figures: full key recovery at BIKE-1 security level typically requires only a few dozen traces (average MTD ≈17 traces). The attack needs only known ciphertexts and power traces — no chosen-ciphertext or profiling is required. 

### PDF 第 11 页

Illustrative example (baseline). To clarify the leakage model of the baseline shift-and-add datapath, consider two consecutive sparse indices stored in sparse_BRAM: sparse_BRAM\[0\] = 148 and sparse_BRAM\[1\] = 342. When processing index 148, the shifted copy of the dense operand is XORed into the accumulator at the corresponding word address, producing a concrete 32-bit value that is later re-read from acc_BRAM. When index 342 is serviced, the datapath fetches acc_in from the same accumulator region, now containing the earlier contribution from 148. An attacker, knowing the dense public operand, can hypothesize secret indices κ ∈ \[0, n−1\] (here n=17,669). For each guess, the attacker computes the expected accumulator value on the acc_in bus—denoted Z = f(public dense, κ)—using the known dense data and the guessed sparse rotation. A Hamming-distance or Hamming-weight model L(Z) yields the predicted leakage h(i)(κ), which is then correlated with measured power traces around the corresponding cycle. The hypothesis showing the highest correlation is taken as the correct index. In the sequential baseline design, this per-cycle determinism allows coefficient-by-coefficient recovery of the secret polynomial when traces are aligned. 

### PDF 第 11 页

Implementation-independence of the leakage. It is important to emphasise that the red/yellow leakage points identified above are not implementation-specific quirks of a single FPGA design. Rather, they stem from the fundamental control flow of any sequential, index-driven shift-and-add multiplier (“read sparse index →rotate dense operand →XOR into accumulator”). Consequently, regardless of implementation choices such as word width, BRAM arrangement, or minor pipelining, the same per-index, cycle-aligned memory events occur and can produce secret-dependent intermediate values that CPA can exploit. This implementation-independence motivates our focus on architectural changes (parallel datapaths) and lightweight countermeasures (dummy insertion and randomized scheduling) in Section 4. 

### PDF 第 12 页

12 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 12 页

Rationale for correctness. In the HQC multiplier, all arithmetic operations are performed on F2\[X\]/(Xn −1), where addition corresponds to bitwise XOR. Therefore, inserting dummy operations—i.e., redundant multiplications with repeated sparse indices—does not alter the final result. Each multiplication in the shift-and-add process performs an XOR accumulation between the shifted dense operand and the accumulator. If the same index is processed twice, its contribution is XORed twice: 

### PDF 第 12 页

Illustrative example (HQC-1). To clarify the dummy-insertion process, we illustrate it using the HQC-1 parameter set (n=17,669, ω=66) with 18 inserted dummies. Initially, 66 valid sparse indices {j0, j1, . . . , j65} are stored in ascending order, as shown on the left of Fig. 6. Dummies {d0, d1, . . . , d17} are then inserted at positions where the gaps ∆i = ji+1 −ji exceed a predefined threshold (e.g., 512). Each insertion effectively splits an original pair δi = (ji, ji+1) into two shorter pairs, reducing the local spacing between valid indices. For example, consider δ0 = (j0, j1). When a dummy d0 is inserted between them, the pair is split into δ∗ 0 = (j0, d0) and δ∗ 33 = (d0, j1), as depicted in Fig. 6 (right). After inserting all 18 dummies, the total number of 32-bit words increases to 51, each containing two indices. Consequently, large gaps are replaced by smaller, bounded intervals, enabling predictable index spacing for subsequent parallel processing. 

### PDF 第 12 页

Enabling parallelism. Without dummy insertion, the maximum inter-index distance varies widely and is hard to predict, forcing the design to provision shift registers up to 4096 bits to accommodate worst-case gaps. This variability prevents a compact, fixed- depth parallel aligner. By bounding all adjacent distances to ≤512 through deterministic dummy insertion, we obtain a predictable maximum delay that maps directly to a 17-tap 

### PDF 第 13 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 13 

### PDF 第 13 页

Figure 6: Illustration of the dummy insertion process. The left side shows the original index distribution and corresponding gap values δ. Dummies are inserted at positions where δ > 512, and the right side depicts how empty slots in sparse_BRAM are filled with duplicated pairs (j, j) as insertion proceeds. 

### PDF 第 13 页

Hardware architecture of dummy insertion. The dummy-insertion module operates as a simple, fixed-time controller that scans all index pairs and inserts additional dummy values to ensure that every pair of consecutive indices lies within a distance of 512 or less. It iteratively applies four thresholds Tk = {4096, 2048, 1024, 512} in descending order, as summarized in Algorithm 4 (Appendix B). For each threshold pass, all index pairs (w2i, w2i+1) are examined: if their distance δ = w2i+1 −w2i exceeds Tk, a new dummy index w2i + Tk is inserted between them, reducing the gap. After the final pass (T3 = 512), any remaining dummies are evenly distributed by splitting the residual gaps (i.e., halving distances already below 512). 

### PDF 第 13 页

This deterministic procedure guarantees that all adjacent indices are spaced within 512 positions, enabling efficient mapping to the 17-tap shift-register structure in the parallel multiplier. The entire process completes in a constant 212 cycles, independent of the input index distribution, providing both timing consistency and minimal control complexity. 

### PDF 第 13 页

Once generated during Keygen, the dummy-augmented sparse indices can be reused across all subsequent decapsulation (Decap) operations for the same key without regener- ation. In contrast, during Encap, a new ephemeral secret vector r2 is sampled for every encryption; hence the dummy-insertion module incurs an additional 230-cycle cost per instantiation to populate its dummy pairs. 

### PDF 第 14 页

14 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 14 页

Table 2: Area and performance results of the dummy insertion module on Xilinx Artix-7 xc7a200t FPGA. Left value corresponds to ω (secret weight) and right value to ωr (ephemeral weight). 

### PDF 第 14 页

Param Set nd FPGA Utilization Latency Slices LUT (×103) FF (×103) BRAM (cycles) HQC-1 (18, 14) 42 240 38 1 (212, 230) HQC-3 (36, 34) 47 278 39 1 (346, 378) HQC-5 (58, 54) 48 301 38 1 (534, 572) 

### PDF 第 14 页

dense BRAM \[552:0\] 

### PDF 第 14 页

acc BRAM \[1104:0\] 

### PDF 第 14 页

Figure 7: Shuffle + shift-register datapath overview. A SHAKE256-driven shuffle supplies randomized idx ∈\[0, 49\] to fetch sparse_in (two packed indices). The controller de- rives per-index shifts word_shift_1, bit_shift_1 and word_shift_2, bit_shift_2; the shift-register aligns the two dense contributions in parallel before XOR accumulation into acc_BRAM at the corresponding word addresses. 

### PDF 第 14 页

Shuffle via SHAKE256. The controller derives pseudorandom indices from the HQC- internal SHAKE256 stream and enforces a permutation using a 50-bit visited bitmap. It draws 16-bit candidates from SHAKE256, reduces each modulo 50 to obtain idx ∈\[0, 49\], and accepts the first candidate whose bitmap bit is clear (otherwise, it discards the candidate and continues scanning). Crucially, this candidate generation runs in parallel with the datapath: while the current index word is being processed, the SHAKE256 engine streams candidates into a small FIFO and the bitmap filter resolves the next unused idx in the background. By the time the datapath finishes the current iteration, a ready idx is already available, so sparse_addr←idx can be issued without wait states. This overlap hides any internal rejections, preventing rejection-induced timing variation on the critical path and preserving identical functionality while degrading trace-to-trace cycle alignment. 

### PDF 第 15 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 15 

### PDF 第 15 页

Randomized fetch and shift computation. For each accepted idx, the controller requests sparse_addr\[5:0\] and receives sparse_in\[31:0\], i.e., two packed indices (jlo, jhi). The word-level offset between these indices is computed directly from their 32-bit word indices as 

### PDF 第 15 页

Parallel alignment via shift registers. The shift-register.v keeps a 17-tap register array (reg0–reg16) buffering dense_in\[31:0\] by programmable word delays (0–16). A small barrel shifter applies bit_shift_k per index. Because dummy insertion bounds inter-index gaps to ≤512 bits (16 words), 17 taps suffice to align both contributions. The aligned words shifted1 and shifted2 are XORed with acc_in\[31:0\] to produce xor_result\[31:0\], written back to acc_BRAM at acc_addr\[10:0\]. The dense stream is deterministic; only tap selection varies with the SHAKE256-driven order. To minimize resources, the delay line is implemented with Xilinx’s LUT-based shift-register primitive SRLC32E1. 

### PDF 第 15 页

where all terms inside the first parentheses are constants for a given configuration. In our HQC-128 setup, Wdense = ⌈n/bandwidth⌉= 553, and Nshift_reg follows directly from the maximum allowed inter-index distance of 512 bits: Nshift_reg = ⌈512/32⌉+ 1 = 17. With ω = 66 and nd = 17, this evaluates to ≈28,751 cycles. 

### PDF 第 15 页

Table 3: Area and performance results of the shift-register module on Xilinx Artix-7 xc7a200t FPGA. 

### PDF 第 15 页

Param FPGA Utilization nd † Latency (cycles) Slices LUT FF BRAM (36Kb) HQC-1 202 657 159 2 18 / 14 29,326 / 29,745 HQC-3 200 648 164 3 36 / 34 98,041 / 103,741 HQC-5 209 648 164 5 58 / 54 225,805 / 234,910 

### PDF 第 15 页

Parameter summary. For HQC-{1,3,5}, the secret weights are ω = {66, 100, 131} (“left”) and the ephemeral/noise weights are ωr = {75, 114, 149} (“right”). The ring sizes are n = {17,669, 35,851, 57,637}, respectively. †nd is the number of inserted dummy pairs. The entry “right/left” lists the counts used for ωr (right) and ω (left), e.g., 18 / 14 means nd=18 for ωr and 17 for ω at HQC-1. 

### PDF 第 15 页

1https://docs.amd.com/r/en-US/ug953-vivado-7series-libraries/SRLC32E. An addressable 32-bit shift register with clock enable and tap selection (A\[4:0\]), providing low-LUT/FF usage and easy cascading for deeper delays (outputs Q, Q31). 

### PDF 第 16 页

16 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 16 页

Experimental setup. We captured power traces on a ChipWhisperer CW305 target (Xilinx Artix-7 XC7A35T) \[OC14\], clocked at 2.5 MHz, using a PicoScope 3403D at 500 MS/s (≈200 samples per device clock cycle), with hardware triggering the multiplier start signal. 

### PDF 第 16 页

Claim 1 — Parallel + Dummy + Random Co-Design Increases CPA Complexity. We evaluate how the proposed parallel multiplier with dummy insertion and SHAKE256- driven shuffling affects standard leakage tests and the CPA attack model of Beckwith et al. \[BZKG24\]. 

### PDF 第 16 页

1.1 Increased CPA hypothesis complexity (from Θ(n) to Θ(n2) per iteration). Under the sequential shift-and-add model, an attacker formulates a single-index hypothesis for each sparse access, e.g., h(0), h(1), . . . , h(n −1) for indices in the range \[0, n −1\], so the search space is Θ(n). In our parallel scheduler, two sparse indices contribute simultaneously in the same iteration, so a CPA must consider pairs of the indices rather than singletons. Concretely, the attacker now needs to enumerate hypotheses of the form h(i, j) (e.g., h(0, 1), h(0, 2), . . . ), rather than h(i) alone. This expands the effective hypothesis space from n to Θ(n2), increasing the correlation-search time and creating greater ambiguity among competing hypotheses, thus raising the practical work factor for CPA even with large trace counts. 

### PDF 第 16 页

1.2 Parallel alignment hides the cycle-level power pattern (Fixed-vs-Fixed TVLA). We ran Fixed-vs-Fixed TVLA on two distinct keys for the baseline single-path and our parallel path. This test highlights a repeatable key-dependent structure even without randomness. To isolate the intrinsic effect of parallelism, this experiment excludes dummy insertion and random shuffling—evaluating the parallel datapath alone. As shown in Fig. 8, the single-path design exhibits a higher fraction of significant points (|t| > 4.5) at 1.62%, whereas the parallel design reduces this to 1.26%. Intuitively, with two secret-controlled contributions aligned per iteration (and taps determined by word_shift/bit_shift), the deterministic per-cycle pattern of the baseline is blurred, increasing apparent noise, and suppressing the consistent alignment that CPA exploits across traces. 

### PDF 第 16 页

Figure 8: Fixed-vs-Fixed TVLA comparison around the processing of sparse_BRAM\[3\] (2000 traces). All other sparse indices {j0, . . . , j65} are identical across both configurations, except for sparse_BRAM\[3\], which is intentionally varied to isolate its effect. The upper plot shows the baseline single-path mode (1.62% significant points), and the lower plot shows the proposed parallel mode (1.26% significant points). Parallel execution visibly reduces the density of significant t-values, indicating weaker cycle-aligned correlation localized to this BRAM access. 

### PDF 第 17 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 17 

### PDF 第 17 页

1.3 Dummy insertion + shuffling obscures which hits correspond to real key indices. Even if an attacker observes residual peaks, dummy insertion (18 duplicated pairs among 51 words) and SHAKE256-driven shuffling create uncertainty about whether a detected event corresponds to a real or dummy index. In our HQC-128 configuration, the fraction of dummy words is 18/51, so a naive association of “leakage peak →recovered index” is wrong with non-negligible probability. Beckwith’s attack maps peaks to unique per-index events in a deterministic scan; our shuffled schedule breaks that one-to-one mapping, and the duplicated dummies ensure many “hits” self-cancel in F2, frustrating brute-force stitching of partially recovered positions. 

### PDF 第 17 页

Claim 2 — Co-Designed Countermeasures Conceal Residual Power-Based Side-Channel Leakage. We evaluate the combined effect of all three countermeasures—parallelization, dummy insertion, and SHAKE256-driven random shuffling—using a Fixed-vs-Random TVLA. Unlike Fixed-vs-Fixed, which detects key-dependent regularity, Fixed-vs-Random assesses whether traces from a fixed key are statistically distinguishable from those obtained under random keys. An indistinguishable result implies that residual power leakage has been effectively suppressed. As shown in Fig. 9, the full co-designed architecture reduces the fraction of significant points (|t| > 4.5) from 4.29% in the baseline single-path design to only 0.09% with 5,000 traces. While a small fraction of outliers remain, these points are randomly scattered and lack any cycle-synchronous alignment, and the number of significant samples saturates even as the trace count increases, indicating that no additional leakage emerges with more measurements. Following the cycle-level leakage model of Beckwith et al. \[BZKG24\], the baseline reveals periodic leakage peaks every 200 samples—one per index—enabling key-dependent correlation across Wdense iterations. Fig. 8 zooms into a single sparse_BRAM\[i\] access. In Beckwith’s CPA on RacingBIKE \[RBCGG22\], the attack modeled the 32-bit HD sequence of the shift-and-add port over Wdense cycles to correlate each index access with power samples. In contrast, our parallel architecture removes these leakage anchors: each iteration mixes two randomized index contributions, breaking the deterministic HD pattern and leaving no stable points for correlation. 

### PDF 第 17 页

Figure 9: Fixed-vs-Random TVLA comparison between the baseline (blue) and the proposed method (green) multipliers. The left plots show representative power traces and corresponding t-values, while the right plots summarize how the maximum |t| and the number of significant points (|t| > 4.5) evolve as the number of traces increases from 100 to 5000. 

### PDF 第 18 页

18 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 18 页

Overall results. Table 4 summarizes FPGA synthesis results of the proposed multi- plier across the HQC parameter sets. Compared to prior shift-and-add designs \[DXN+23, THKX23\], our co-designed architecture achieves a 1.25× speedup at HQC-1 (36.5K →29.3K cycles) while maintaining near-SOTA AT efficiency. Although the slice count increases moderately due to the parallel datapath and shuffle controller, the overall AT product remains competitive because of the proportional cycle reduction. Unlike previous designs, which lack countermeasures against CPA, the proposed architecture simultaneously delivers high throughput and intrinsic resistance to power-based side-channel attacks within a single lightweight framework. For larger parameter sets (HQC-3 and HQC-5), the same architectural scaling holds, demonstrating that the two-index parallel structure and fixed- depth shift alignment adapt efficiently to higher security levels without exponential area growth. 

### PDF 第 18 页

Reference LUT FF Slices BRAM (36Kb) Cycles Area–Time (Slices×Cycles) CPA Prot. 

### PDF 第 18 页

Cross-scheme applicability. To confirm that the design generalizes beyond HQC, we applied the same architecture to BIKE-1 parameters (n=12,323, ω=71) for comparison with the RacingBIKE implementation \[RBCGG22\]. As shown in Table 5, our design completes each multiplication in 19.0K cycles—a 1.46× speedup over the sequential baseline—while maintaining comparable area (194 slices vs. 132). The resulting AT product (3.69M) remains nearly identical to the reference, indicating that the added countermeasures introduce minimal cost even under smaller BIKE parameters. 

### PDF 第 18 页

Reference LUT FF Slices BRAM (36Kb) Cycles Area–Time (Slices×Cycles) CPA Prot. 

### PDF 第 19 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 19 

### PDF 第 19 页

Qualitative synergy analysis. Table 6 qualitatively compares the effect of each individual countermeasure. Dummy insertion alone obscures index-dependent patterns but increases latency by 1.55×, while parallelization halves the cycle count at the cost of a 7.9× area overhead due to deep shift alignment under single-port BRAMs. Random shuffling further desynchronizes power traces without additional hardware cost. When combined, however, the three techniques complement one another: the dummy mechanism bounds shift distances, enabling shallower parallel alignment and recovering much of the cycle loss while reducing area from 7.9× to only 2.3× over baseline. This dummy–parallel synergy achieves a 0.79× cycle improvement with strong first-order side-channel resistance, validating the co-design approach described in Section 1.1. 

### PDF 第 19 页

Table 6: Qualitative effect of each countermeasure (relative to baseline shift-and-add). 

### PDF 第 19 页

Configuration Cycles Slices Side-Channel Resistance Baseline 36.8K 88 – + Dummy Insertion 56.9K (↑1.55× slower) 88 ↑(real index obfuscation) + Parallelization 18.9K (↓0.51× faster) 697 (↑7.9× area) ↑(CPA hypothesis complexity) + Random Shuffling – – ↑(trace desynchronization) + Dummy + Parallel + Shuffle 29.2K (↓0.79× faster) 202 (↑2.3× area) ⊚(highest SCA resistance achieved) 

### PDF 第 19 页

Legend: ↑increase / improvement, ↓decrease, – no significant change, ⊚strong improvement. baseline: 36.8K cycles, 88 slices (Artix-7 xc7a200t, 32-bit bandwidth). 

### PDF 第 19 页

Summary. We have shown that side-channel protection need not compromise performance. Despite using single-port BRAMs, our multiplier achieves 1.25× speedup with only 2.3× area overhead while suppressing first-order leakage to near-background levels (0.09% significant points). The design principles extend naturally to other code-based KEMs like BIKE. 

### PDF 第 19 页

This paper presented a co-designed sparse–dense polynomial multiplier for HQC that integrates dummy insertion, randomized scheduling, and two-index parallel execution within a compact architecture. The proposed design resolves the long-standing trade-off between performance and side-channel resistance in conventional shift-and-add multipliers. Implementation on a Xilinx Artix-7 FPGA achieved a 1.25× speedup at the HQC-1 parameter set with near–state-of-the-art area–time efficiency. Test Vector Leakage Assessment (TVLA) results show that significant leakage points drop from 4.29% to 0.09%, confirming strong first-order side-channel resistance, while the parallel structure theoretically increases CPA complexity to quadratic (n2) per iteration. Based on the proportion of polynomial multiplications in the full HQC flow, this speedup is expected to yield an overall acceleration of about 1.13× for KeyGen, Encap, and Decap phases. The bounded-distance dummy mechanism and fixed-depth shift-register alignment provide a tunable trade-off between area and latency, allowing efficient adaptation to various FPGA resource budgets. Overall, the proposed architecture demonstrates that parallelism and side-channel robustness can be synergistically co-optimized, offering a practical template for secure and efficient HQC and BIKE hardware accelerators. 

### PDF 第 20 页

20 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 20 页

\[ABP25\] Francesco Antognazza, Alessandro Barenghi, and Gerardo Pelosi. An efficient and unified rtl accelerator design for hqc-128, hqc-192, and hqc-256. IEEE Transactions on Computers, 2025. 

### PDF 第 20 页

\[ABPS24\] Francesco Antognazza, Alessandro Barenghi, Gerardo Pelosi, and Ruggero Susella. A high efficiency hardware design for the post-quantum kem hqc. In 2024 IEEE International Symposium on Hardware Oriented Security and Trust (HOST), pages 431–441. IEEE, 2024. 

### PDF 第 20 页

\[ALCZ20\] Dorian Amiet, Lukas Leuenberger, Andreas Curiger, and Paul Zbinden. Fpga- based sphincs+ implementations: Mind the glitch. In 2020 23rd Euromicro Conference on Digital System Design (DSD), pages 229–237. IEEE, 2020. 

### PDF 第 20 页

\[BCO04\] Eric Brier, Christophe Clavier, and Francis Olivier. Correlation power analysis with a leakage model. In Cryptographic Hardware and Embedded Systems- CHES 2004: 6th International Workshop Cambridge, MA, USA, August 11-13, 2004. Proceedings 6, pages 16–29. Springer, 2004. 

### PDF 第 20 页

\[BDK+18\] Joppe Bos, Léo Ducas, Eike Kiltz, Tancrède Lepoint, Vadim Lyubashevsky, John M Schanck, Peter Schwabe, Gregor Seiler, and Damien Stehlé. Crystals- kyber: a cca-secure module-lattice-based kem. In 2018 IEEE European Symposium on Security and Privacy (EuroS&P), pages 353–367. IEEE, 2018. 

### PDF 第 20 页

\[BHK+19\] Daniel J Bernstein, Andreas Hülsing, Stefan Kölbl, Ruben Niederhagen, Joost Rijneveld, and Peter Schwabe. The sphincs+ signature framework. In Proceed- ings of the 2019 ACM SIGSAC conference on computer and communications security, pages 2129–2146, 2019. 

### PDF 第 20 页

\[BL17\] Daniel J Bernstein and Tanja Lange. Post-quantum cryptography. Nature, 549(7671):188–194, 2017. 

### PDF 第 21 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 21 

### PDF 第 21 页

\[BZKG24\] Luke Beckwith, Huizhen Zhou, Jens-Peter Kaps, and Kris Gaj. Power side- channel key recovery attack on a hardware implementation of bike. In 2024 Asian Hardware Oriented Security and Trust Symposium (AsianHOST), pages 1–6. IEEE, 2024. 

### PDF 第 21 页

\[CCJ+16\] Lily Chen, Lily Chen, Stephen Jordan, Yi-Kai Liu, Dustin Moody, Rene Peralta, Ray A Perlner, and Daniel Smith-Tone. Report on post-quantum cryptography, volume 12. US Department of Commerce, National Institute of Standards and Technology . . . , 2016. 

### PDF 第 21 页

\[CPRR13\] Jean-Sébastien Coron, Emmanuel Prouff, Matthieu Rivain, and Thomas Roche. Higher-order side channel security and mask refreshing. In In- ternational Workshop on Fast Software Encryption, pages 410–424, Berlin, Heidelberg, March 2013. Springer. 

### PDF 第 21 页

\[DHSY24\] Sanjay Deshpande, James Howe, Jakub Szefer, and Dongze Yue. Sdith in hardware. IACR Transactions on Cryptographic Hardware and Embedded Systems, 2024(2):215–251, 2024. 

### PDF 第 21 页

\[DKL+18\] Léo Ducas, Eike Kiltz, Tancrede Lepoint, Vadim Lyubashevsky, Peter Schwabe, Gregor Seiler, and Damien Stehlé. Crystals-dilithium: A lattice- based digital signature scheme. IACR Transactions on Cryptographic Hard- ware and Embedded Systems, pages 238–268, 2018. 

### PDF 第 21 页

\[DXN+23\] Sanjay Deshpande, Chuanqi Xu, Mamuri Nawan, Kashif Nawaz, and Jakub Szefer. Fast and efficient hardware implementation of hqc. In International Conference on Selected Areas in Cryptography, pages 297–321. Springer, 2023. 

### PDF 第 21 页

\[MAB+18\] Carlos Aguilar Melchor, Nicolas Aragon, Slim Bettaieb, Loıc Bidoux, Olivier Blazy, Jean-Christophe Deneuville, Philippe Gaborit, Edoardo Persichetti, Gilles Zémor, and IC Bourges. Hamming quasi-cyclic (hqc). NIST PQC Round, 2(4):13, 2018. 

### PDF 第 21 页

\[NRR06\] Svetla Nikova, Christian Rechberger, and Vincent Rijmen. Threshold imple- mentations against side-channel attacks and glitches. In Peng Ning, Sihan Qing, and Ninghui Li, editors, Information and Communications Security, pages 529–545, Berlin, Heidelberg, 2006. Springer Berlin Heidelberg. 

### PDF 第 21 页

\[OC14\] Colin O’flynn and Zhizhang Chen. Chipwhisperer: An open-source platform for hardware embedded security research. In International Workshop on Con- structive Side-Channel Analysis and Secure Design, pages 243–260. Springer, 2014. 

### PDF 第 22 页

22 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 22 页

\[RBCGG22\] Jan Richter-Brockmann, Ming-Shing Chen, Santosh Ghosh, and Tim Güneysu. Racing bike: Improved polynomial multiplication and inversion in hardware. IACR Transactions on Cryptographic Hardware and Embedded Systems, pages 557–588, 2022. 

### PDF 第 22 页

\[RSA78\] Ronald L Rivest, Adi Shamir, and Leonard Adleman. A method for obtaining digital signatures and public-key cryptosystems. Communications of the ACM, 21(2):120–126, 1978. 

### PDF 第 22 页

\[Sho94\] Peter W Shor. Algorithms for quantum computation: discrete logarithms and factoring. In Proceedings 35th annual symposium on foundations of computer science, pages 124–134. Ieee, 1994. 

### PDF 第 22 页

\[THKX23\] Yazheng Tu, Pengzhou He, Çetin Kaya Koç, and Jiafeng Xie. Leap: Lightweight and efficient accelerator for sparse polynomial multiplication of hqc. IEEE Transactions on Very Large Scale Integration (VLSI) Systems, 31(6):892–896, 2023. 

### PDF 第 22 页

\[XL21\] Yufei Xing and Shuguo Li. A compact hardware implementation of cca-secure key exchange mechanism crystals-kyber on fpga. IACR Transactions on Cryptographic Hardware and Embedded Systems, pages 328–356, 2021. 

### PDF 第 23 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 23 

### PDF 第 23 页

We now compare our approach to first-order Boolean masking, the standard defense for arithmetic and logic datapaths on FPGAs. To be conservative, we assume a two-share masked implementation with DOM- or TI-style glitch-safe gates, regular share refresh, and duplicated memory for each share. Such designs typically incur ≈2.0–2.5× logic overhead, ≈1.8–2.2× cycle increase (due to refresh synchronization), and 2–3 BRAMs for per-share state \[NRR06, CPRR13\]. Table 7 summarizes these estimates alongside measured results for the \[DXN+23\] and our design. 

### PDF 第 23 页

Table 7: Resource and performance at HQC-1 (Artix-7, 32-bit bandwidth). Baseline and This Work are measured; masked figures are conservative estimates. 

### PDF 第 23 页

Design Slices BRAM Cycles AT (S×C) RNG TVLA (1st) Notes \[DXN+23\] 139 1 36,698 5.10M – fails fast, vulnerable Masked (est.) 280–350 2–3 65–80K 18–28M yes pass two shares, refresh This Work 202 2 29,326 5.92M yes pass (0.03%) parallel + dummy + shuffle 

### PDF 第 23 页

Our multiplier delivers first-order TVLA non-leakage (0.03% significant samples at |t| > 4.5) with only 2.3× area and 0.79× latency relative to the baseline—a 16% AT increase (5.10M →5.92M). In contrast, generic first-order masking inflates AT by roughly 3–5×, making it prohibitive when slices and cycles are tightly constrained. The security semantics differ. Masking provides information-theoretic first-order protec- tion under standard leakage models. Our design achieves empirical first-order non-leakage (TVLA) and raises CPA complexity from O(n) to O(n2) per iteration by processing two randomized indices in parallel (Claim 1). However, we do not claim provable d-th order security or resilience against advanced profiled attacks. For systems requiring higher-order guarantees, a hybrid approach—lightweight sharing on critical non-linear operations com- bined with our dummy/shuffle/parallel pipeline—may retain most of our performance gains while extending robustness. On embedded FPGAs with single-port BRAM and tight area budgets, the co-designed multiplier offers a better overhead-to-security ratio than generic masking for first-order protection. 

### PDF 第 24 页

24 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 25 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 25 

### PDF 第 25 页

C.Encode and C.Decode that appear in the HQC algorithms. All binary operations are over F2, whereas byte symbols are identified with F28. 

### PDF 第 25 页

Concatenated construction. Let RS\[nRS, kRS\] denote a Reed–Solomon code over F28, and let RM(1, m) denote the first-order Reed–Muller code of length 2m. The binary code C is obtained by concatenation: each RS symbol is mapped, via a fixed F2-linear transform ϕ : F28 →{0, 1}2m, to a valid RM(1, m) codeword, whence an encoded word has length nRS · 2m. This two-scale design delegates bit-level disturbance to the inner RM stage and residual symbol errors to the outer RS stage. 

### PDF 第 25 页

Inner code. The code RM(1, m) is the evaluation set of affine Boolean functions f(x) = a0 ⊕a1x1 ⊕· · · ⊕amxm over all x ∈{0, 1}m. It has parameters \[2m, m + 1, 2m−1\] and thus corrects up to t1 = ⌊(2m−1 −1)/2⌋= 2m−2 random bit errors under its standard majority-/parity-based decoder. The uniform and low-latency nature of this decoder makes RM particularly suitable as the inner component. 

### PDF 第 25 页

Outer code. Codewords of RS\[nRS, kRS\] are evaluations of degree < kRS polynomials at nRS distinct points of F28. Since RS is MDS, the minimum distance equals d = nRS−kRS+1, and syndrome decoding (e.g., Berlekamp–Massey with Chien search and the Forney formula) corrects up to t2 =  (nRS −kRS)/2  symbol errors. 

### PDF 第 25 页

Encoding operator. Given a message m (viewed as kRS bytes), the map C.Encode(m) first applies RS encoding to produce nRS symbols and then applies ϕ symbolwise to obtain a binary word of length nRS · 2m. In HQC this word is combined with auxiliary linear/noise terms in the ring F2\[X\]/(Xn −1). To reconcile the two lengths, a fixed truncation parameter ℓ= n −nRS2m is used, yielding the encryption update 

### PDF 第 25 页

Decoding operator. On decryption, the structured term introduced at encryption is first canceled by computing ˜v = v −Truncate(u · y, ℓ). The word ˜v is then partitioned into 2m-bit blocks and each block is decoded by RM(1, m), which outputs nRS bytes in F28. The resulting RS word is finally syndrome-decoded, recovering the original kRS message symbols; in short, m ←C.Decode   v −Truncate(u · y, ℓ)  . 

### PDF 第 25 页

Truncation and correctness. Choosing n > nRS2m preserves a convenient cyclic structure for the polynomial multiplications used elsewhere in HQC; applying the same truncation position ℓ= n −nRS2m in both directions ensures block alignment. Let ERM be the number of blocks miscorrected by the RM stage. Decoding succeeds whenever ERM ≤t2. The parameters (m, nRS, kRS, ℓ) are selected so that, under the HQC noise model, the probability of ERM > t2 is negligible; otherwise the KEM employs implicit rejection as specified. 

### PDF 第 26 页

26 Parallel and Power-Secure Sparse Multiplier for HQC 

### PDF 第 26 页

▷Compute seedPKE and randomness σ 2: ctKEM ←XOF.Init(seedKEM) 3: (ctKEM, seedPKE) ←XOF.GetBytes(ctKEM, |seed|) 4: (ctKEM, σ) ←XOF.GetBytes(ctKEM, |k|) 

### PDF 第 26 页

▷Compute shared key K and ciphertext cKEM 3: (K, θ) ←G   H(ekKEM) ∥m ∥salt  

### PDF 第 27 页

Jaeho Jeon, Suseong Lee , Myeongjun Kim , Eunyoung Seo , Myunghyun Cho , Seonggyeom Kim , Bo Gyeong Kang and Young-Sik Kim 27 

### PDF 第 27 页

▷Compute shared key K′ and ciphertext c′KEM 7: (K′, θ′) ←G   H(ekKEM) ∥m′ ∥salt  

