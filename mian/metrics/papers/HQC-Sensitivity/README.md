# Side-Channel Sensitivity Analysis on HQC: Towards a Fully Masked Implementation

[PDF](../../../references/HQC/HQC-Sensitivity.pdf) · SHA-256 1fb0489f9dfdd1abae52b44c758412e525ac19919bd18d36c26f507f400269ec

共 8 个表格区域、73 行、359 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## HQC-Sensitivity-P006-T01 · PDF 第 6 页 · Table 1

Table 1: HQC parameters from \[AMAB+17\].

[原表](HQC-Sensitivity-P006-T01.png) · 提取方式 pdf_text

| 行号 | Security | mul | Table k1 | 1: k2 | HQC n1 | parameters n2 | from n1n2 | n | \[AMAB+17\]. l | ω | ωe = ωr |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| HQC-Sensitivity-P006-T01-R001 | HQC-128 | 3 | 16 | 8 | 46 | 384 | 17664 | 17669 | 5 | 66 | 75 |
| HQC-Sensitivity-P006-T01-R002 | HQC-192 | 5 | 24 | 8 | 56 | 640 | 35840 | 35851 | 11 | 100 | 114 |
| HQC-Sensitivity-P006-T01-R003 | HQC-256 | 5 | 32 | 8 | 90 | 640 | 57600 | 57637 | 37 | 131 | 149 |

## HQC-Sensitivity-P012-F01 · PDF 第 12 页 · Table 2

Table 2: Secured gadgets used in our implementation

[原表](HQC-Sensitivity-P012-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| HQC-Sensitivity-P012-F01-R001 | follows that all such elements must be properly protected to ensure the overall security of |
| HQC-Sensitivity-P012-F01-R002 | the implementation. |
| HQC-Sensitivity-P012-F01-R003 | 5 Implementation details |
| HQC-Sensitivity-P012-F01-R004 | 5.1 MIMO-SNI security proof |
| HQC-Sensitivity-P012-F01-R005 | To complete our fully masked HQC implementation, we use some generic gadgets (see Ta- |
| HQC-Sensitivity-P012-F01-R006 | ble 2) from the state-of-the-art. Some generic gadgets are used as-in for our implementaion, |
| HQC-Sensitivity-P012-F01-R007 | while we re-implemented some of them. |
| HQC-Sensitivity-P012-F01-R008 | Table 2: Secured gadgets used in our implementation |
| HQC-Sensitivity-P012-F01-R009 | Gadget Security Function |
| HQC-Sensitivity-P012-F01-R010 | Sec& \[CGTV15\] SNI and operator |
| HQC-Sensitivity-P012-F01-R011 | SecAdd \[CGTV15\] NI Addition in Z |
| HQC-Sensitivity-P012-F01-R012 | Refresh \[BCPZ16\] SNI Refresh mask |
| HQC-Sensitivity-P012-F01-R013 | ConvertAtoB \[CGV14\] NI1 Convert Arithmetic to Boolean |
| HQC-Sensitivity-P012-F01-R014 | ConvertBtoA \[CGV14\] NI1 Convert Boolean to Arithmetic |
| HQC-Sensitivity-P012-F01-R015 | Sec= \[DR24\] NI Verify masked variables equality |
| HQC-Sensitivity-P012-F01-R016 | Secif \[DR24\] NI Conditional branch |
| HQC-Sensitivity-P012-F01-R017 | SecSHA-3 \[CGL+24\]\[Ger24\] NI Secured SHA-3 |

## HQC-Sensitivity-P014-F01 · PDF 第 14 页 · Table 3

Table 3: Secured HQC functions

[原表](HQC-Sensitivity-P014-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| HQC-Sensitivity-P014-F01-R001 | 14 Side-Channel Sensitivity Analysis on HQC: Towards a Fully Masked Implementation |
| HQC-Sensitivity-P014-F01-R002 | Table 3: Secured HQC functions |
| HQC-Sensitivity-P014-F01-R003 | Algorithm Security Function |
| HQC-Sensitivity-P014-F01-R004 | Secgf_mul MIMO-SNI Multiplication in Galois Field |
| HQC-Sensitivity-P014-F01-R005 | Secfft MIMO-SNI Fast Fourier Transform |
| HQC-Sensitivity-P014-F01-R006 | Secbarrett MIMO-SNI Barrett reduction |
| HQC-Sensitivity-P014-F01-R007 | Secenc_RS MIMO-SNI Reed-Solomon Encoder |
| HQC-Sensitivity-P014-F01-R008 | Secdec_RS MIMO-SNI Reed-Solomon Decoder |
| HQC-Sensitivity-P014-F01-R009 | Secenc_RM MIMO-SNI Reed-Muller Encoder |
| HQC-Sensitivity-P014-F01-R010 | Secdec_RM MIMO-SNI Reed-Muller Decoder |

## HQC-Sensitivity-P016-T01 · PDF 第 16 页 · Table 4

Table 4: Benchmarks of MIMO-SNI HQC masked implementation (in millions of cycles)

[原表](HQC-Sensitivity-P016-T01.png) · 提取方式 pdf_text

| 行号 | Table 4: Benchmarks with -O3 | of optimization flag. | MIMO-SNI | HQC | masked | implementation | (in | millions | of cycles) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| HQC-Sensitivity-P016-T01-R001 | Order | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| HQC-Sensitivity-P016-T01-R002 | KeyGen | 6.3 | 43.7 | 95.1 | 247.0 | 328.1 | 447.1 | 644.4 | 845.3 |
| HQC-Sensitivity-P016-T01-R003 | Encaps | 11.7 | 81.7 | 181.5 | 463.9 | 622.5 | 843.4 | 1230.8 | 1608.9 |
| HQC-Sensitivity-P016-T01-R004 | Decaps | 25.8 | 128.3 | 270.9 | 675.1 | 911.5 | 1220.5 | 1827.0 | 2374.5 |
| HQC-Sensitivity-P016-T01-R005 | KeyGen | 19.0 | 122.5 | 262.9 | 690.8 | 916.1 | 1211.5 | 1787.7 | 2338.2 |
| HQC-Sensitivity-P016-T01-R006 | Encaps | 35.2 | 227.5 | 492.9 | 1285.5 | 1718.8 | 2297.1 | 3378.0 | 4433.1 |
| HQC-Sensitivity-P016-T01-R007 | Decaps | 61.9 | 332.2 | 705.4 | 1799.7 | 2429.1 | 3231.9 | 4800.1 | 6267.4 |
| HQC-Sensitivity-P016-T01-R008 | KeyGen | 36.9 | 232.3 | 509.1 | 1352.8 | 1779.7 | 2340.4 | 3484.1 | 4574.9 |
| HQC-Sensitivity-P016-T01-R009 | Encaps | 67.7 | 428.2 | 947.3 | 2486.2 | 3303.9 | 4371.5 | 6509.0 | 8517.3 |
| HQC-Sensitivity-P016-T01-R010 | Decaps | 115.8 | 618.3 | 1340.8 | 3461.1 | 4630.2 | 6129.8 | 9162.8 | 11975.6 |

## HQC-Sensitivity-P016-T02 · PDF 第 16 页 · Table 5

Table 5: Benchmarks of NI HQC masked implementation (in millions of cycles) with -O3

[原表](HQC-Sensitivity-P016-T02.png) · 提取方式 pdf_text

| 行号 | Table 5: Benchmarks optimization flag. | of NI | HQC | masked | implementation | (in | millions | of cycles) | with -O3 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| HQC-Sensitivity-P016-T02-R001 | Order | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| HQC-Sensitivity-P016-T02-R002 | KeyGen | 6.2 | 43.0 | 93.6 | 239.6 | 318.4 | 421.4 | 620.8 | 817.6 |
| HQC-Sensitivity-P016-T02-R003 | Encaps | 11.4 | 79.7 | 178.0 | 446.5 | 610.1 | 805.6 | 1179.8 | 1538.8 |
| HQC-Sensitivity-P016-T02-R004 | Decaps | 25.3 | 125.5 | 263.7 | 650.4 | 878.4 | 1170.7 | 1749.3 | 2264.9 |
| HQC-Sensitivity-P016-T02-R005 | KeyGen | 18.3 | 117.0 | 257.2 | 670.2 | 878.8 | 1175.5 | 1735.3 | 2256.4 |
| HQC-Sensitivity-P016-T02-R006 | Encaps | 34.0 | 217.0 | 483.1 | 1231.6 | 1648.2 | 2223.5 | 3277.5 | 4253.9 |
| HQC-Sensitivity-P016-T02-R007 | Decaps | 60.1 | 317.2 | 687.4 | 1726.1 | 2312.7 | 3117.0 | 4616.8 | 5996.5 |
| HQC-Sensitivity-P016-T02-R008 | KeyGen | 35.8 | 227.5 | 501.8 | 1305.9 | 1718.0 | 2279.9 | 3364.8 | 4357.2 |
| HQC-Sensitivity-P016-T02-R009 | Encaps | 65.3 | 417.8 | 928.0 | 2387.0 | 3171.0 | 4265.2 | 6345.3 | 8161.0 |
| HQC-Sensitivity-P016-T02-R010 | Decaps | 112.8 | 604.7 | 1310.9 | 3318.5 | 4453.5 | 5972.6 | 8783.2 | 11445.3 |

## HQC-Sensitivity-P023-T01 · PDF 第 23 页 · Table 6

Table 6: Benchmarks of MIMO-SNI HQC masked implementation (in millions of cycles)

[原表](HQC-Sensitivity-P023-T01.png) · 提取方式 pdf_text

| 行号 | masking structures. Table 6: Benchmarks with -O0 | of optimization flag. | MIMO-SNI | HQC | masked | implementation | (in | millions of | cycles) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| HQC-Sensitivity-P023-T01-R001 | Order | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| HQC-Sensitivity-P023-T01-R002 | KeyGen | 43.8 | 140.9 | 305.8 | 603.8 | 909.6 | 1224.2 | 1717.5 | 2265.7 |
| HQC-Sensitivity-P023-T01-R003 | Encaps | 79.3 | 263.7 | 571.1 | 1120.6 | 1696.6 | 2289.0 | 3217.5 | 4232.4 |
| HQC-Sensitivity-P023-T01-R004 | Decaps | 132.3 | 414.6 | 885.4 | 1732.9 | 2605.5 | 3497.4 | 4917.5 | 6455.8 |
| HQC-Sensitivity-P023-T01-R005 | KeyGen | 121.9 | 389.9 | 862.8 | 1691.7 | 2497.8 | 3466.0 | 4871.1 | 6371.4 |
| HQC-Sensitivity-P023-T01-R006 | Encaps | 221.8 | 733.3 | 1610.8 | 3126.5 | 4680.7 | 6450.7 | 9074.0 | 11893.3 |
| HQC-Sensitivity-P023-T01-R007 | Decaps | 338.2 | 1077.5 | 2352.1 | 4593.9 | 6867.2 | 9480.0 | 13263.3 | 17245.3 |
| HQC-Sensitivity-P023-T01-R008 | KeyGen | 233.0 | 758.7 | 1655.9 | 3292.2 | 4880.5 | 6693.6 | 9198.3 | 12179.9 |
| HQC-Sensitivity-P023-T01-R009 | Encaps | 429.6 | 1401.1 | 3035.6 | 6073.3 | 8958.1 | 12291.4 | 17056.4 | 22614.3 |
| HQC-Sensitivity-P023-T01-R010 | Decaps | 646.0 | 2056.2 | 4433.9 | 8794.2 | 12998.6 | 17867.4 | 24738.1 | 32703.0 |

## HQC-Sensitivity-P024-T01 · PDF 第 24 页 · Table 7

Table 7: Benchmarks of NI HQC masked implementation (in millions of cycles) with -O0

[原表](HQC-Sensitivity-P024-T01.png) · 提取方式 pdf_text

| 行号 | Table 7: Benchmarks optimization flag. | of NI | HQC | masked | implementation | (in | millions of | cycles) with | -O0 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| HQC-Sensitivity-P024-T01-R001 | Order | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| HQC-Sensitivity-P024-T01-R002 | KeyGen | 43.5 | 137.0 | 296.9 | 584.5 | 867.5 | 1195.1 | 1664.4 | 2254.5 |
| HQC-Sensitivity-P024-T01-R003 | Encaps | 78.5 | 252.3 | 549.5 | 1079.9 | 1607.8 | 2230.7 | 3118.9 | 4158.8 |
| HQC-Sensitivity-P024-T01-R004 | Decaps | 132.1 | 402.8 | 854.3 | 1665.5 | 2501.5 | 3438.6 | 4770.1 | 6317.3 |
| HQC-Sensitivity-P024-T01-R005 | KeyGen | 119.6 | 387.6 | 832.4 | 1660.5 | 2431.6 | 3370.0 | 4883.0 | 6194.0 |
| HQC-Sensitivity-P024-T01-R006 | Encaps | 217.4 | 713.5 | 1559.3 | 3068.7 | 4480.5 | 6321.9 | 8880.4 | 11539.9 |
| HQC-Sensitivity-P024-T01-R007 | Decaps | 329.8 | 1054.5 | 2277.5 | 4458.1 | 6531.2 | 9200.9 | 12950.8 | 16753.3 |
| HQC-Sensitivity-P024-T01-R008 | KeyGen | 232.6 | 731.7 | 1625.9 | 3190.0 | 4759.8 | 6434.5 | 9058.0 | 11870.6 |
| HQC-Sensitivity-P024-T01-R009 | Encaps | 419.7 | 1346.7 | 2981.0 | 5837.9 | 8735.0 | 11988.8 | 16809.1 | 21892.5 |
| HQC-Sensitivity-P024-T01-R010 | Decaps | 630.7 | 1995.6 | 4349.7 | 8494.0 | 12644.3 | 17327.5 | 24222.1 | 31732.0 |

## HQC-Sensitivity-P026-F01 · PDF 第 26 页 · Table 8

Table 8: Parameters of HQC Reed-Muller codes

[原表](HQC-Sensitivity-P026-F01.png) · 提取方式 pdf_text

| 行号 | Find different minimal Security | collisions with y Table 8 HQC security levels. The distance d using the Table 8: Non-duplicated code | shows the parameters codes are specified by common \[n, k, d\] notation. Parameters of HQC Multiplicity | of the Reed-Muller code for the their length n, dimension k and Reed-Muller codes Duplicated code |
| --- | --- | --- | --- | --- |
| HQC-Sensitivity-P026-F01-R001 | HQC-128 | \[128, 8, 64\] | 3 | \[384, 8, 192\] |
| HQC-Sensitivity-P026-F01-R002 | HQC-192 | \[128, 8, 64\] | 5 | \[640, 8, 320\] |
| HQC-Sensitivity-P026-F01-R003 | HQC-256 | \[128, 8, 64\] | 5 | \[640, 8, 320\] |

## 正文指标与公式原文

### PDF 第 1 页

Guillaume Goy1, Maxime Spyropoulos2,3, Nicolas Aragon1, Philippe Gaborit1, Renaud Pacalet2, Fabrice Perion3, Laurent Sauvage2 and David Vigilant3 

### PDF 第 1 页

Abstract. Hamming Quasi-Cyclic (HQC) has recently been officially selected for standardization by NIST as a post-quantum KEM alternative to ML-KEM. This milestone raises new requirements, in particular the need to design and deploy secure implementations of the scheme. This paper presents two major contributions to secure HQC against Side-Channel Attacks (SCAs). First, we present a detailed sensitivity analysis of HQC, highlighting the critical variables and critical internal functions that need to be protected. Second and main contribution, we propose the first fully masked HQC implementation at any order. It is also the first PQC masked implementation that is formally proved to be secure in the MIMO-SNI security model. This security, introduced by Cassiers and Standaert in 2020, ensures the security of gadgets composition against propagating probes. In this paper, we provide benchmarks of our implementation, showing that our masked implementation is competitive in the state-of-the-art masked PQC implementations. 

### PDF 第 1 页

The threat posed by quantum computers to cryptographic security has spurred research into Post-Quantum Cryptography (PQC). In 2016, the U.S. National Institute of Stan- dards and Technology (NIST) launched a competition to standardize PQC schemes. By September 2022 \[AAA+22\], NIST had selected three lattice-based algorithms (Ky- ber \[BDK+18\], Dilithium \[DKL+18\], Falcon \[PFH+20\]) and one hash-based algorithm (SPHINCS+ \[BHK+19\]) as standards. At this time, NIST extended the contest to a fourth round to select new algorithms not based on lattices, aiming to increase the diversity of computational hardness assumptions. Hamming Quasi-Cyclic (HQC) \[AMAB+17\] was one of the four alternate candidates and has recently been selected by NIST as a new PQC standard \[AAC+23\]. Although BIKE \[ABB+17\] offers smaller public key and ciphertext sizes, HQC was ultimately chosen due to its stable Decryption Failure Rate (DFR) analysis. Since 2019, HQC has employed concatenated Reed-Muller and Reed-Solomon codes as its public code structure, enabling a precise analysis of the distribution of the error vector \[AGZ20\] and, consequently, a precise DFR analysis. HQC is a Key Encapsulation Mechanism (KEM) built on a Public 

### PDF 第 2 页

Prior art regarding Side-Channel Attacks on HQC Although HQC is secure against quan- tum adversaries, its implementations have been shown to be vulnerable to physical attacks, particularly Side-Channel Attacks (SCAs). The first implementations of HQC decoders were not constant-time and thus vulnerable to timing attacks \[WTBB+20\]\[PT19\]\[HSC+23\]. In addition, in 2022, Guo et al. \[GJ20\] showed that the rejection sampling process, used to generate small Hamming weight vectors, was also sensitive to timing attack. In conse- quence, the HQC specification has been corrected to become constant-time and prevent these attacks. Since 2019, several side-channel attacks have been developed against HQC. The first category of attacks \[SRSWZ20\]\[SHR+22\]\[GLG22a\]\[PRJB\]\[BMG+24\] aims at recovering the secret key of HQC. These Chosen Ciphertext Attacks (CCA) train an oracle to obtain information about the secret key. They all strike the decoding step of HQC, \[SHR+22\] exploiting leakage from the Reed-Solomon outer code of HQC, while other attacks target the Reed-Muller inner code. With the development of new attack strategies, the number of physical traces (power, electro-magnetic) required has been significantly reduced. For instance since the first 50.000 required traces, Baïsse et al. \[BMG+24\] showed that no more than 5 are sufficient with Belief Propagation (BP) tools. The second category of attacks \[GLG22b\]\[GMGL23\]\[BMG+24\] aims at recovering the shared key of HQC, which is the message of the PKE version of HQC. Since the shared key changes in each HQC session, these attacks must be performed with a single trace. They mostly target the first steps of the outer Reed-Solomon decoder of HQC, and are based on the BP framework, allowing to recover the shared key within minutes. 

### PDF 第 2 页

Masking security models The state of the art in SCAs against PQC, and more precisely against code-based cryptography, underscores the need for robust countermeasures, espe- cially in embedded systems. A common countermeasure is masking, where each sensitive variable is split into d shares. With a masked implementation, an adversary with an access to t < d shares is unable to recover any information about the secret. Providing a masked implementation of a cryptographic scheme can be a significant challenge due to the complexity of ensuring security against SCAs. Nevertheless, Raccoon \[dPKPR24\] demonstrates that it is possible to design such masked implementations from the ground up with side-channel resistance as a primary goal. However, usually masked implementations are built using gadgets which are generic secured operations that satisfy certain composition and security-preserving properties. To study the formal security of gadgets composition, various security models have been introduced, among which the most widely adopted are the Non-Interference (NI) and Strong Non-Interference (SNI) models. However, in 2020, Cassiers and Standaert \[CS20\] demonstrated that the composition of NI and SNI-secure gadgets does not necessarily guarantee secure gadget composition. They identified vulnerabilities resulting from what they called propagating probes, which can undermine the composition of such gadgets. To address this issue, they introduced two new security models called Multiple-Input-Multiple-Output Strong Non Interference (MIMO-SNI) and Probe Isolating Non Interference (PINI), which explicitly protect against propagating probe vulnerabilities. Within this framework, they also proposed a method to prove that an algorithm satisfies MIMO-SNI-security and showed that any MIMO-SNI-secure algorithm is also PINI-secure. 

### PDF 第 3 页

Prior art regarding Countermeasures and secure implementations HQC is not the only post-quantum cryptosystem requiring protection against side-channel leakage. Prior work has explored masking implementations for other schemes: Migliore et al. \[MGTF19\] proposed a masked version of the lattice-based signature scheme Dilithium in 2019. Three years later, Azouaoui et al. \[ABC+22a\] identified two flaws in this implementation: (i) unmasked sensitive variables, creating a security gap, and (ii) unnecessary masking of public information, degrading performance. Azouaoui et al. improved the sensitivity analysis by categorizing intermediate computations and their security requirements. Regarding Kyber, the other NIST-selected Key Exchange Mechanism (KEM) standard, several studies have referenced masked implementations or accelerations of masked op- erations, particularly focusing on the Number Theoretic Transform (NTT). Notably, a number of works have proposed first-order masked implementations, such as \[HKL+22\] and \[FVBR+22\], the latter of which also includes first-order masking for SABER and KECCAK. For higher-order masking, Bos et al. \[BGR+21\] introduced a generic masking scheme that is provably secure at any orders under the SNI model. In 2022, Bronchain and Cassiers \[BC22\] Kyber implementation achieves PINI security level. In 2024, Demange et al. \[DR24\], introduced a NI secure masked implementation for BIKE, using only Boolean masking (avoiding arithmetic masking common in lattice- based schemes). The advantages of this choice are twofold: (i) it does not require mask conversions, which are known to be of high complexity, and (ii) BIKE is mainly based on binary operations, which makes boolean masking more natural and efficient. Also in 2024, Spyropoulos et al. \[SVP+25\] presented a partially masked HQC imple- mentation, covering key generation. Their approach uses a masked Barrett reduction with a NI security proof, showing that a hybrid arithmetic/Boolean masking is more efficient than pure Boolean masking. This brings us the following questions: Can we provide a strong sensitivity analysis for variables of HQC? Can we design a fully masked implementation of HQC secured in the MIMO-SNI security model? 

### PDF 第 3 页

1. We perform a full sensitivity analysis of HQC operations. Based on the side-channel attacks background on HQC, we highlight that most variables and functions must be secured to prevent side-channel attacks. We show that the knowledge of variables leads either to a trivial secret recovery, or to a reduced cryptographic security of HQC. 

### PDF 第 3 页

2. Our primary contribution is the fully masked implementation of HQC. We protect each sensitive operation of HQC with secured functions such as a secured multi- plication in Galois Field (gf_mul) or Fast Fourier Transform (fft). We show the security of our secured functions by providing evidence that they satisfy the MIMO- SNI conditions. To the best of our knowledge, this work presents the first masked implementation of a cryptographic scheme that is formally proved to be secure under the MIMO-SNI model, which strengthens the security guarantees compared to the widely used NI model. This proof is further supported by a practical side-channel analysis. We also provide a performance evaluation of our implementation and show that, despite the stronger security assumptions, it remains competitive with existing state-of-the-art masked implementations, including the masked implementation of BIKE \[DR24\]. 

### PDF 第 3 页

Paper organization In Section 2, we present security models, notably the MIMO-SNI security model, and masking backgrounds. In Section 3, we recall HQC’s main operations 

### PDF 第 4 页

and security assumptions. Section 4 is dedicated to the sensitivity analysis of HQC variables and functions. Finally, Section 5 presents the specificities of our fully masked implementation, along with a Test Vector Leakage Assessment (TVLA) and benchmark results. We have three appendices: Appendix A for additional benchmarks, Appendix B which introduces a new theoretical approach to exploit leakage from Reed-Solomon decoding step; and lastly, Appendix C, which presents an ANOVA leakage analysis that complements the TVLA. 

### PDF 第 4 页

Masking is a widely used countermeasure to protect implementations of sensitive algorithms against side-channel attacks. It consists in splitting any sensitive variable into d shares, d −1 of which are chosen uniformly at random, and the last one such that the “sharing relation” is satisfied. Any set of d −1 shares is thus always statistically independent of the 

### PDF 第 4 页

• A gadget is d-strong non-interfering (d-SNI) \[BBD+16\] if and only if any set of at most d = dint + dout probes, where dint is the number of internal probes and dout is the number of output probes, can be perfectly simulated from at most dint shares of each input. The d-SNI refresh gadget is crucial as it allows secure composition of gadgets \[BBD+16\]. We use it when needed to refresh the output of a d-NI gadget and turn it into a d-SNI gadget. 

### PDF 第 5 页

MIMO-SNI is a notion proposed by Cassiers and Standaert \[CS20\] to allow the secure composition of Multiple Inputs (MI) and Multiple Outputs (MO) gadgets. It’s an extension of SNI they developed after observing that the composition rules defined in \[BBD+16\] were not sufficient when considering MIMO gadgets. Cassiers and Standaert also introduce a generic method to prove that a gadget composition satisfies the MIMO-SNI property. Their approach relies on a Directed Acyclic Graph (DAG) capturing the interconnections between gadgets: the computation graph. To ensure structural correctness, the computation graph forbids multiple edges being connected to the same gadget output or to a single input. In cases where an output needs to be reused, the authors introduce special nodes called Split. These nodes have one input and n identical outputs, and they perform no operation. The composition involves three types of components: (i) NI gadgets with a single output, (ii) SNI refresh gadgets, and (iii) Split gadgets. Any SNI gadget is modeled as a composition of a NI gadget followed by a SNI refresh. By leveraging the connection between the computation graph and the probe propagation framework, and exploiting the fact that SNI refresh gadgets block the propagation of probes, the authors propose a simplification step. This consists in removing all SNI refresh gadgets and their incident edges from the graph. The internal probes of these refresh gadgets are conservatively reassigned to their inputs, preserving security equivalence in the probing model. This results in a simplified graph that remains faithful to the original structure from a security standpoint. Finally, the authors demonstrate that the gadget composition corresponding to this simplified graph satisfies the MIMO-SNI property if the following three conditions are satisfied: 

### PDF 第 5 页

1. There exists at most one path between any pair of nodes u and v. 

### PDF 第 5 页

2. For any pair of output nodes u1 and u2, there is no node v such that there is a path from v to u1 and a path from v to u2. 

### PDF 第 5 页

3. For any pair of input nodes u1 and u2, there is no node v such that there exists a path from u1 to v and a path from u2 to v. 

### PDF 第 5 页

Hamming Quasi-Cyclic (HQC) \[AMAB+17\] is a code-based post-quantum Key Encapsula- tion Mechanism (KEM). HQC was recently selected by the National Institute of Standard and Technology (NIST) to become a new standard for Post-Quantum Cryptography (PQC) \[AAC+25\]. HQC has been noticed especially for its “DFR analysis” which “has remained stable throughout the NIST PQC standardization process”. 

### PDF 第 6 页

HQC is a KEM based on a Public Key Encryption (PKE) scheme, thanks to the HHK transform \[HHK17\], a variant of the well-known Fujisaki-Okamoto transform \[FO99\]. HQC uses two codes: (i) a random code to ensure the security of secret keys and (ii) an efficient public code for encryption and decryption. 

### PDF 第 6 页

The PKE version of HQC (HQC-PKE) is described by three algorithm: Key Generation (algorithm 1), Encryption (algorithm 2) and Decryption (algorithm 3). These algorithms are summarized in Figure 1 where R denotes the polynomial ring F2\[X\]/(Xn −1), HW is 

### PDF 第 6 页

In HQC-KEM, the encryption function is de-randomized thanks to a hash of the message and public key used as a seed. This allows to re-encrypt the message after decryption to verify if the received ciphertext is equal to the computed one (this step is required by the HHK transform). The session key, that corresponds to a hash of the concatenation of the message and the ciphertext, is shared only if the equality is verified. The KEM is composed of Encapsulation (algorithm 4) and Decapsulation (algorithm 5), where G, H and K are cryptographically secure hash functions and pk32 represents the 32 first bytes of pk. 

### PDF 第 7 页

HQC-PKE has been proved IND-CPA secure, and the application of the HHK transform, combined with the strong DFR analysis, allows HQC-KEM to reach IND-CCA2 security. The security of HQC relies on the hardness of solving the Quasi-Cyclic Syndrome Decoding (QCSD) problem \[BMVT78\] without any other assumptions. Security reduction proofs can be found in section 5 of HQC documentation \[AMAB+17\]. First, the secret keys security relies on solving an instance of the 2 −QCSD −P problem: 

### PDF 第 7 页

In this section, we provide a strong side-channel sensitivity analysis of variables of HQC. We first represent variables and functions of HQC-KEM in an oriented graph (see Figure 2). A variable node is connected to a function node with a descending arrow if it is an input or with an ascending arrow if it is an output. The purpose of this section is to decide if a variable leaks information about a secret and must thus be masked. Variables holding a secret key (sk) or part of the shared key are considered as sensitive while variables holding part of the public key (pk) or ciphertext (ct) are considered as non-sensitive. For any other variable v, we show that the knowledge of v (denoted K (v)) leads to the recovery of another sensitive data or secret. We summarize our analyzes in Figure 2 where sensitive variables and functions are red and non-sensitive variables and functions are green. 

### PDF 第 7 页

KeyGen The following variables must be secured: (i) (x, y) since it is the secret key and (ii) t0 since K (t0) =⇒K (x) by: x := s −t0. 

### PDF 第 8 页

Figure 2: Variables and functions of HQC KEM, red: sensitive, blue: non-sensitive, green: public data 

### PDF 第 9 页

Encaps The Encaps function involves the generation of ephemeral random values r1, r2 and e. From Section 3, we know that the security reduction relies on the hardness of solving an instance of Equation 2. The knowledge of any of the three vectors r1,r2 or e dramatically decreases the complexity of this operation which can be solved by inverting the residual matrix. We thus have that: 

### PDF 第 9 页

Decaps The following variables must be secured: (i) K, y as they are respectively the shared key and part of the secret key. (ii) m′ since K is a publicly known hash function, so K (m’) =⇒K (K). (iii) z since the decoder is publicly known and decoding z allows K (m’). (iv) t5 since K (t5) =⇒K (z), by: z = v −t5. (v) θ′ since it allows to generate all re-encryption random values e, r1, r2. (vi) u′ and v′ since the result of Comp could be used to build a CCA and bypass the re-encryption security. 

### PDF 第 9 页

Any function that manipulates at least one sensitive variable is considered a sensitive function. Each sensitive function must be transformed into a secure gadget to ensure that the manipulation of sensitive variables is carried out in a protected manner. These functions are: (i) + addition in characteristic 2. (ii) · binary vector multiplication. (iii) × binary matrix vector multiplication. (iv) $Rω random sample from a given set (with Hamming weight constraint). (v) G, K and H hash functions. (vi) Comp equality verification (inputs are secret and output must be secured to prevent CCA). (vii) HQC Decoder is a complex operation, the next section is dedicated to its sensitivity analysis. 

### PDF 第 9 页

The decoder of HQC is a concatenation of Reed-Muller and Reed-Solomon decoders. It is a complex function composed of numerous operations. Many side-channel attacks \[GLG22a\]\[PRJB\]\[BMG+24\] exploit some leakage of the Reed-Muller decoder at various steps of the processing (from ExpandAndSum to the FindPeaks operation). It follows that all operations of this decoder must be protected to thwart these attacks. On the other hand, \[GLG22b\] and \[GMGL23\] showed the Reed-Solomon syndrome computation leaks information that lead to recover the shared key of HQC. The authors also showed that the encoding process of HQC can leak information about the shared key and thus also needs to be secured. Furthermore, the attack in \[SHR+22\] demonstrates that the whole Reed-Solomon decoder can be exploited for key recovery. In Appendix B, 

### PDF 第 10 页

we introduce a new theoretical approach, that confirms the need to protect any operation of the Reed-Solomon code, not only the syndrome computation. Hence, each operation of the HQC encoder and decoder needs to be masked to ensure the global security of the scheme. Figure 3 and Figure 4 presents the HQC encoder and decoder functions. 

### PDF 第 10 页

Figure 3: Variables and functions of the HQC encoder, red: sensitive, green: public data 

### PDF 第 10 页

Figure 4: Variables and functions of the HQC decoder, red: sensitive, green: public data 

### PDF 第 10 页

1. The first step, called ExpandAndSum, removes the multiplicity (part of a repetition code) in its input binary vector, and outputs a vector of natural integers. 

### PDF 第 10 页

2. The second step, the fast Hadamard transform (FHT), is the main operation and consists of natural additions and subtractions. 

### PDF 第 10 页

4. The fourth and last step, FindPeaks, finds the sign and location of the component of the output vector with maximum absolute value, from which the final output value is computed. 

### PDF 第 10 页

Reed-Solomon decoder The Reed-Solomon decoder of HQC decodes by computing the roots of the error location polynomial as described in \[MS77\]. The first step is the syndrome computation. It has already been targeted by side-channel attacks \[GLG22b\]\[GMGL23\] and must be protected. The last step mostly processes zeros due to the low decryption failure rate after the Reed-Muller decoder. Indeed, Schamberger et al. \[SHR+22\] demonstrated that leakage from the Reed-Solomon decoder can reveal information about the HQC secret key. Their attack leverages the fact that a decoding failure in the Reed-Solomon code correlates directly with a failure in the Reed-Muller decoder. As a result, monitoring the physical behavior of the Reed-Solomon decoder can leak critical information about the secret key. Their full attack is completed by an Information Set Decoding (ISD) phase, which ultimately enables recovery of the entire secret key. We also present a new approach (see Appendix B) to mount a key recovery side-channel attack exploiting the Reed-Solomon leakages. 

### PDF 第 11 页

Figure 5: Variables and functions of HQC Reed-Muller decoder, red: sensitive 

### PDF 第 11 页

Figure 6: Variables and functions of HQC Reed-Solomon decoder, red: sensitive, green: public data 

### PDF 第 12 页

Wrap-up The attack presented in \[SHR+22\], together with our analysis in Appendix B, highlights the necessity of protecting the entire Reed-Solomon decoder against side-channel attacks. Moreover, numerous state-of-the-art attacks \[GLG22a\]\[PRJB\]\[BMG+24\] targeting the Reed-Muller decoding step demonstrate that this component must also be secured. In addition, we have established that all variables and functions involved in HQC (excluding public key generation and manipulation) are sensitive (see Figure 2), in the sense that knowledge of any one of them could lead to the disclosure of a cryptographic secret. It follows that all such elements must be properly protected to ensure the overall security of the implementation. 

### PDF 第 12 页

Table 2: Secured gadgets used in our implementation Gadget Security Function Sec& \[CGTV15\] SNI and operator SecAdd \[CGTV15\] NI Addition in Z Refresh \[BCPZ16\] SNI Refresh mask ConvertAtoB \[CGV14\] NI1 Convert Arithmetic to Boolean ConvertBtoA \[CGV14\] NI1 Convert Boolean to Arithmetic Sec= \[DR24\] NI Verify masked variables equality Secif \[DR24\] NI Conditional branch SecSHA-3 \[CGL+24\]\[Ger24\] NI Secured SHA-3 

### PDF 第 12 页

To ensure that the functions we develop satisfy the security requirements of the MIMO- SNI model, we must verify specific structural properties on the simplified graph of the algorithm, as outlined in Section 2. To facilitate this process, we developed a tool that automatically generates a graphical representation of an algorithm where the nodes are the elementary operations and the edges represent the data flows. This ad hoc solution is built upon a Python parser inspired by whitebox analysis methods. The parser scans a pre-compiled C file in order to extract function calls and link their inputs and outputs together. It then creates a file containing the graph’s vertexes and edges in dot format, that we plot with igraph. Using this tool, we are able to model and analyze any algorithm and transform it into a MIMO-SNI gadget. We used this methodology to secure all algorithms of HQC (see Table 3). As an example, Figure 7 shows the output of our representation tool for the Barrett reduction used in HQC. Verifying that the three security conditions are met then reduces to a refresh placement problem within the graph of the algorithm. In masked implementations, refresh operations are computationally expensive. Our tool was specifically developed to help us with their placement. It can verify that the three conditions for compliance with the MIMO-SNI model are met. If not, the graphical representation allows us to identify the most efficient placement of refresh operations, with the dual objective of minimizing their number and ensuring that the required security properties are satisfied. As a result, we provide evidence that our masked implementation of HQC satisfies the conditions required by the MIMO-SNI security model. 

### PDF 第 14 页

If S0 and S1 denote two sets of respective cardinalities n0 and n1, with means µ0 and µ1, and variances σ2 0 and σ2 1. The Welch’s t-test result, commonly known as t-value is computed as follows: 

### PDF 第 14 页

It is statistically proven that a threshold value of |t| = 4.5 represents a classifier with a confidence greater than 99.999%. An absolute t-value exceeding this threshold indicates that the two distributions S0 and S1 are statistically distinguishable \[DCE16\]. Otherwise, an absolute t-value below this threshold shows that the two sets cannot be distinguished by a linear classifier. 

### PDF 第 14 页

We tested the practical security of our implementation by targeting the masked Reed- Solomon decoder. It was chosen because of its sensibility to SCA, as recalled in our sensitivity analysis (see Section 4). To conduct our experiments we used the STM32 Nucleo-F439ZI development board which is equipped with an ARM Cortex-M4 core running at 168 MHz. We performed a fixed-vs-random t-test by recording two sets of electro-magnetic traces: one with a fixed input and the other with random inputs. For this first test we set all masks to zero, to virtually unmask our implementation in order to assess its leakage level in an unprotected setting. Then we ran a second fixed-vs-random t-test, this time with random masks to find out if there was any leakage in the typical use case of our solution. The results are visible in Figure 8. The noticeable peak at 1e6 in Figure 8a corresponds to the moment when we create the codeword that will be decoded. This is not part of the decoder, but we wanted to capture what comes before, to assess the leakage level of the algorithm when it is not manipulating the codeword. This is an important information, because we can directly compare it to the apparent leakage level when using random masks. Both have a similar amplitude, contained between -4.5/+4.5 (red horizontal lines), which conforts us in the relevance of our solution. In Figure 8b, small peaks are still visible around 1e6. Again, they are due to the creation of the codeword, they are not part of the decoder, thus not significant in the leakage analysis. For completeness, we also ran an ANOVA leakage analysis (see Appendix C), which corroborates the conclusions we drew from the t-tests. 

### PDF 第 15 页

We performed a series of benchmarks on our masked implementations to compare the execution times for different numbers of shares and different security models. We conducted these experiments on a laptop equipped with an Intel Core Ultra 7 165U processor (14 logical CPUs), 16 GB of RAM, a 512 GB SSD, and running a Windows operating system. The processor was configured to maintain a fixed frequency of 2.69GHz, ensuring stable experimental conditions. To measure executions times, we directly accessed the processor’s time-stamp counter unsing the rdtsc instruction, which directly provides the number of CPU clock cycles. We compiled our HQC masked implementations using gcc 11.4.0 with the -O3 optimization flag. We also performed a series of additionnal benchmark with -O0 optimization flag, which can be found in Appendix A. For each masking order from 0 to 7 (1 to 8 shares) we repeated the experiment 120 times, preceded by a warm-up step, to obtain an average time for KeyGen, Encaps, and Decaps. We did a benchmark for two different HQC implementations with two security models, NI and MIMO-SNI, to estimate the impact of increased security on performance. The results of the benchmarks are shown in Table 4 for the MIMO-SNI security model and in Table 5 for the NI security model. We also provide scaled values, with reference 1 for masking order 0, for easier comparison of the impact of masking orders. The order-0 masking configuration corresponds to an implementation using a single share per variable. While this configuration provides no protection for sensitive variables, it serves as a baseline for comparing execution time scaling across implementations with masking structures. As expected, increasing the security requirements introduces additional performance and computational overhead. We observe an overhead of approximately 5 to 10% for the MIMO-SNI implementation compared to the NI version. In this performance-security trade- 

### PDF 第 16 页

Table 4: Benchmarks of MIMO-SNI HQC masked implementation (in millions of cycles) with -O3 optimization flag. 

### PDF 第 16 页

Table 5: Benchmarks of NI HQC masked implementation (in millions of cycles) with -O3 optimization flag. 

### PDF 第 17 页

off, one may choose between (i) an implementation secure in the NI model, which remains comparable to most state-of-the-art masked PQC schemes \[DR24, ABC+22b\], or (ii) a more robust implementation that satisfies the MIMO-SNI security model. Nevertheless, even our MIMO-SNI-masked implementation remains competitive when compared to BIKE for the same masking order. For example, at masking order 5, HQC key generation requires 447 million cycles, compared to 853 million for BIKE \[DR24\]. For the same masking order, the encapsulation and decapsulation phases require 2063 million cycles for both NI BIKE and MIMO-SNI HQC, while the NI version of HQC reduces this number to 1975 million cycles. It is worth noting that the observed difference in cycle counts for encapsulation between HQC and BIKE is due to the intrinsic structural differences between the two schemes. This performance gap is already present in the unmasked reference implementations: according to benchmark data from the official documentations (Table 8 of \[AMAB+23\] and Tables 8 and 9 of \[ABB+22\]), HQC encapsulation is inherently slower by a factor of 2 to 4 compared to BIKE encapsulation. This trend is consistently reflected in the masked implementations. A significant part of the computation time in HQC comes from the encoding and decoding operations of the public concatenated Reed-Muller and Reed-Solomon codes. It is known that this concatenated construction can be replaced, without compromising security, by an alternative code exhibiting similar properties, particularly the proven low Decryption Failure Rate (DFR). A future work could be to identify a code that remains compatible with the HQC specifications while offering a friendlier structure to masking techniques. 

### PDF 第 17 页

Scaling Figure 9 represents the scaling of the number of cycles of our implementation with the masking order. We use the execution time of our order-0 masked implementation as the reference value to construct the plot. 

### PDF 第 17 页

Figure 9: Scaling of the number of cycles with masking order, for all security levels, based on benchmarks with -O3 optimization flag. 

### PDF 第 18 页

be achieved in practice to secure HQC. This work is grounded in prior research on masked implementations of post-quantum cryptographic schemes, particularly BIKE \[DR24\] and Dilithium \[ABC+22b\], which served as valuable references for the design and evaluation of our work. 

### PDF 第 18 页

We also provide portable, fully masked, implementations of HQC (formally and practi- cally verified) for its three security levels, in two distinct variants: (i) one adhering to the NI security model, aligned with the state of the art in PQC masking, and (ii) one complying with the MIMO-SNI security model, which offers stronger composability guarantees. To support both variants, we first designed a generic set of dedicated gadgets, which we then secured under each respective security model (NI and MIMO-SNI). The NI variant and its corresponding benchmarks enable fair comparisons with other masked implementations built under the same assumptions. Our stronger MIMO-SNI variant, constructed as a composition of MIMO-SNI-secured gadgets, is, to the best of our knowledge, the first of its kind. We demonstrated that the enhanced security guarantees of this variant incur only a modest performance overhead: for HQC, the performance gap between the two security models is approximately 5% to 10%. Nevertheless, across all evaluated masking orders (0 to 7) and both security models, the execution time of our fully masked HQC remains lower than that of BIKE, the other fully masked code-based implementation. 

### PDF 第 18 页

Future works In future work, we could focus on optimizing various aspects of our implementation. Preliminary observations suggest that specific computational routines and function calls may be restructured or refined to reduce execution time and improve overall efficiency. These optimizations could involve algorithmic improvements, or the use of more efficient data structures, all of which have the potential to significantly enhance performance. The focus could also shift towards developing a version with a reduced memory footprint, targeting constrained environments. As demonstrated in this paper, the overhead introduced when upgrading from NI to MIMO-SNI security remains relatively low—approximately 10%. This observation opens a promising avenue for future work: strengthening the security of existing masked implementations by securing each gadget individually under the MIMO-SNI model and composing them following the required composability rules. Such an approach could significantly improve security guarantees while maintaining acceptable performance levels. 

### PDF 第 19 页

\[ABC+22a\] Melissa Azouaoui, Olivier Bronchain, Gaëtan Cassiers, Clément Hoffmann, Yulia Kuzovkova, Joost Renes, Markus Schönauer, Tobias Schneider, François- Xavier Standaert, and Christine van Vredendaal. Protecting dilithium against leakage: Revisited sensitivity analysis and improved implementations. Cryp- tology ePrint Archive, 2022. 

### PDF 第 19 页

\[ABC+22b\] Melissa Azouaoui, Olivier Bronchain, Gaëtan Cassiers, Clément Hoffmann, Yulia Kuzovkova, Joost Renes, Markus Schönauer, Tobias Schneider, François- Xavier Standaert, and Christine van Vredendaal. Protecting dilithium against leakage: Revisited sensitivity analysis and improved implementations. Cryp- tology ePrint Archive, 2022. 

### PDF 第 19 页

\[AGZ20\] Nicolas Aragon, Philippe Gaborit, and Gilles Zémor. HQC-RMRS, an instantiation of the HQC encryption framework with a more efficient auxiliary error-correcting code. arXiv preprint arXiv:2005.10741, 2020. 

### PDF 第 19 页

\[AMAB+17\] Carlos Aguilar-Melchor, Nicolas Aragon, Slim Bettaieb, Loïc Bidoux, Olivier Blazy, Jean-Christophe Deneuville, Philippe Gaborit, Edoardo Persichetti, and Gilles Zémor. Hamming Quasi-Cyclic (HQC). 2017. 

### PDF 第 19 页

\[AMAB+23\] Carlos Aguilar-Melchor, Nicolas Aragon, Slim Bettaieb, Loïc Bidoux, Olivier Blazy, Jean-Christophe Deneuville, Philippe Gaborit, Edoardo Persichetti, and Gilles Zémor. HQC reference implementation, April, 2023. https: //pqc-hqc.org/implementation.html. 

### PDF 第 19 页

\[BBD+16\] Gilles Barthe, Sonia Belaïd, François Dupressoir, Pierre-Alain Fouque, Ben- jamin Grégoire, Pierre-Yves Strub, and Rébecca Zucchini. Strong non- interference and type-directed higher-order masking. In Proceedings of the 2016 ACM SIGSAC Conference on Computer and Communications Security, pages 116–129, 2016. 

### PDF 第 20 页

\[BC22\] Olivier Bronchain and Gaëtan Cassiers. Bitslicing arithmetic/boolean mask- ing conversions for fun and profit: with application to lattice-based kems. IACR Transactions on Cryptographic Hardware and Embedded Systems, pages 553–588, 2022. 

### PDF 第 20 页

\[BCPZ16\] Alberto Battistello, Jean-Sébastien Coron, Emmanuel Prouff, and Rina Zeitoun. Horizontal side-channel attacks and countermeasures on the isw masking scheme. In International Conference on Cryptographic Hardware and Embedded Systems, pages 23–39. Springer, 2016. 

### PDF 第 20 页

\[BDK+18\] Joppe Bos, Léo Ducas, Eike Kiltz, Tancrède Lepoint, Vadim Lyuba- shevsky, John M Schanck, Peter Schwabe, Gregor Seiler, and Damien Stehlé. CRYSTALS-Kyber: a CCA-secure module-lattice-based KEM. In 2018 IEEE European Symposium on Security and Privacy (EuroS&P), pages 353–367. IEEE, 2018. 

### PDF 第 20 页

\[BGR+21\] Joppe W Bos, Marc Gourjon, Joost Renes, Tobias Schneider, and Christine van Vredendaal. Masking kyber: first-and higher-order implementations, 2021. 

### PDF 第 20 页

\[BHK+19\] Daniel J Bernstein, Andreas Hülsing, Stefan Kölbl, Ruben Niederhagen, Joost Rijneveld, and Peter Schwabe. The sphincs+ signature framework. In Proceed- ings of the 2019 ACM SIGSAC conference on computer and communications security, pages 2129–2146, 2019. 

### PDF 第 20 页

\[BMG+24\] Chloé Baïsse, Antoine Moran, Guillaume Goy, Julien Maillard, Nicolas Aragon, Philippe Gaborit, Maxime Lecomte, and Antoine Loiseau. Secret and shared keys recovery on hamming quasi-cyclic with sasca. Cryptology ePrint Archive, 2024. 

### PDF 第 20 页

\[BMVT78\] Elwyn Berlekamp, Robert McEliece, and Henk Van Tilborg. On the inherent intractability of certain coding problems (corresp.). IEEE Transactions on Information Theory, 24(3):384–386, 1978. 

### PDF 第 20 页

\[CGL+24\] Jean-Sébastien Coron, François Gérard, Tancrède Lepoint, Matthias Trannoy, and Rina Zeitoun. Improved high-order masked generation of masking vector and rejection sampling in dilithium. Cryptology ePrint Archive, 2024. 

### PDF 第 20 页

\[CGTV15\] Jean-Sébastien Coron, Johann Großschädl, Mehdi Tibouchi, and Praveen Ku- mar Vadnala. Conversion from arithmetic to boolean masking with logarith- mic complexity. In Fast Software Encryption: 22nd International Workshop, FSE 2015, Istanbul, Turkey, March 8-11, 2015, Revised Selected Papers 22, pages 130–149. Springer, 2015. 

### PDF 第 20 页

\[CGV14\] Jean-Sébastien Coron, Johann Großschädl, and Praveen Kumar Vadnala. Secure conversion between boolean and arithmetic masking of any order. In International Workshop on Cryptographic Hardware and Embedded Systems, pages 188–205. Springer, 2014. 

### PDF 第 20 页

\[CS20\] Gaëtan Cassiers and François-Xavier Standaert. Trivially and efficiently composing masked gadgets with probe isolating non-interference. IEEE Transactions on Information Forensics and Security, 15:2542–2555, 2020. 

### PDF 第 21 页

\[DCE16\] A. Adam Ding, Cong Chen, and Thomas Eisenbarth. Simpler, faster, and more robust t-test based leakage detection. In François-Xavier Standaert and Elisabeth Oswald, editors, Constructive Side-Channel Analysis and Secure Design, pages 163–183, Cham, 2016. Springer International Publishing. 

### PDF 第 21 页

\[DKL+18\] Léo Ducas, Eike Kiltz, Tancrede Lepoint, Vadim Lyubashevsky, Peter Schwabe, Gregor Seiler, and Damien Stehlé. Crystals-dilithium: A lattice- based digital signature scheme. IACR Transactions on Cryptographic Hard- ware and Embedded Systems, pages 238–268, 2018. 

### PDF 第 21 页

\[dPKPR24\] Rafaël del Pino, Shuichi Katsumata, Thomas Prest, and Mélissa Rossi. Raccoon: A masking-friendly signature proven in the probing model. In Annual International Cryptology Conference, pages 409–444. Springer, 2024. 

### PDF 第 21 页

\[DR24\] Loïc Demange and Mélissa Rossi. A provably masked implementation of bike key encapsulation mechanism. Cryptology ePrint Archive, 2024. 

### PDF 第 21 页

\[FO99\] Eiichiro Fujisaki and Tatsuaki Okamoto. Secure integration of asymmetric and symmetric encryption schemes. In Annual international cryptology conference, pages 537–554. Springer, 1999. 

### PDF 第 21 页

\[FVBR+22\] Tim Fritzmann, Michiel Van Beirendonck, Debapriya Basu Roy, Patrick Karl, Thomas Schamberger, Ingrid Verbauwhede, and Georg Sigl. Masked accelerators and instruction set extensions for post-quantum cryptography. IACR Transactions on Cryptographic Hardware and Embedded Systems, pages 414–460, 2022. 

### PDF 第 21 页

\[GJ20\] Qian Guo and Thomas Johansson. A new decryption failure attack against hqc. In International Conference on the Theory and Application of Cryptology and Information Security, pages 353–382. Springer, 2020. 

### PDF 第 21 页

\[GLG22a\] Guillaume Goy, Antoine Loiseau, and Philippe Gaborit. A new key recov- ery side-channel attack on HQC with chosen ciphertext. In International Conference on Post-Quantum Cryptography, pages 353–371. Springer, 2022. 

### PDF 第 21 页

\[GLG22b\] Guillaume Goy, Antoine Loiseau, and Phlippe Gaborit. Estimating the strength of horizontal correlation attacks in the hamming weight leak- age model: A side-channel analysis on HQC KEM. In WCC 2022: The Twelfth International Workshop on Coding and Cryptography, page WCC_2022_paper_48, 2022. 

### PDF 第 21 页

\[GMGL23\] Guillaume Goy, Julien Maillard, Philippe Gaborit, and Antoine Loiseau. Single trace HQC shared key recovery with SASCA. Cryptology ePrint Archive, 2023. https://ia.cr/2023/1590. 

### PDF 第 21 页

\[HHK17\] Dennis Hofheinz, Kathrin Hövelmanns, and Eike Kiltz. A modular analysis of the fujisaki-okamoto transformation. In Theory of Cryptography Conference, pages 341–371. Springer, 2017. 

### PDF 第 21 页

\[HKL+22\] Daniel Heinz, Matthias J Kannwischer, Georg Land, Thomas Pöppelmann, Peter Schwabe, and Amber Sprenkels. First-order masked kyber on arm cortex-m4. Cryptology ePrint Archive, 2022. 

### PDF 第 22 页

\[HSC+23\] Senyang Huang, Rui Qi Sim, Chitchanok Chuengsatiansup, Qian Guo, and Thomas Johansson. Cache-timing attack against HQC. Cryptology ePrint Archive, 2023. 

### PDF 第 22 页

\[MGTF19\] Vincent Migliore, Benoît Gérard, Mehdi Tibouchi, and Pierre-Alain Fouque. Masking dilithium: Efficient implementation and side-channel evaluation. In Applied Cryptography and Network Security: 17th International Conference, ACNS 2019, Bogota, Colombia, June 5–7, 2019, Proceedings 17, pages 344– 362. Springer, 2019. 

### PDF 第 22 页

\[MS77\] Florence Jessie MacWilliams and Neil James Alexander Sloane. The theory of error correcting codes, volume 16. Elsevier, 1977. 

### PDF 第 22 页

\[PFH+20\] Thomas Prest, Pierre-Alain Fouque, Jeffrey Hoffstein, Paul Kirchner, Vadim Lyubashevsky, Thomas Pornin, Thomas Ricosset, Gregor Seiler, William Whyte, and Zhenfei Zhang. Falcon. Post-Quantum Cryptography Project of NIST, 2020. 

### PDF 第 22 页

\[PT19\] Thales Bandiera Paiva and Routo Terada. A timing attack on the hqc encryp- tion scheme. In International Conference on Selected Areas in Cryptography, pages 551–573. Springer, 2019. 

### PDF 第 22 页

\[SHR+22\] Thomas Schamberger, Lukas Holzbaur, Julian Renner, Antonia Wachter-Zeh, and Georg Sigl. A power side-channel attack on the reed-muller reed-solomon version of the HQC cryptosystem. In International Conference on Post- Quantum Cryptography, pages 327–352. Springer, 2022. 

### PDF 第 22 页

\[SRSWZ20\] Thomas Schamberger, Julian Renner, Georg Sigl, and Antonia Wachter-Zeh. A power side-channel attack on the CCA2-secure HQC KEM. In 19th Smart Card Research and Advanced Application Conference (CARDIS2020), 2020. 

### PDF 第 22 页

\[SVP+25\] Maxime Spyropoulos, David Vigilant, Fabrice Perion, Renaud Pacalet, and Laurent Sauvage. Masked vector sampling for HQC. In Proceedings of the 22nd International Conference on Security and Cryptography - Volume 1: SECRYPT, pages 750–758. INSTICC, SciTePress, 2025. 

### PDF 第 22 页

\[WTBB+20\] Guillaume Wafo-Tapa, Slim Bettaieb, Loïc Bidoux, Philippe Gaborit, and Etienne Marcatel. A practicable timing attack against HQC and its counter- measure. Advances in Mathematics of Communications, 2020. 

### PDF 第 22 页

We conducted additionnal benchmarks on a laptop equipped with an Intel Core Ultra 7 165U processor (14 logical CPUs), 16 GB of RAM, a 512 GB SSD, and running a Windows operating system. The processor was configured to maintain a fixed frequency of 2.69GHz, ensuring stable experimental conditions. To measure executions times, we directly accessed the processor’s time-stamp counter unsing the rdtsc instruction, which directly provides the number of CPU clock cycles. We compiled our HQC masked implementations using gcc 11.4.0 with the -O0 optimization flag. For each masking order from 0 to 7 (1 to 8 shares) we repeated the experiment 100 times, preceded by a warm-up step, to obtain an average time for KeyGen, Encaps, and Decaps. We did a benchmark for two different HQC implementations with two security 

### PDF 第 23 页

models, NI and MIMO-SNI, to estimate the impact of increased security on performance. The results of the benchmarks are shown in Table 6 for the MIMO-SNI security model and in Table 7 for the NI security model. We also provide scaled values, with reference 1 for masking order 0, for easier comparison of the impact of masking orders. The order-0 masking configuration corresponds to an implementation using a single share per variable. While this configuration provides no protection for sensitive variables, it serves as a baseline for comparing execution time scaling across implementations with masking structures. 

### PDF 第 23 页

Table 6: Benchmarks of MIMO-SNI HQC masked implementation (in millions of cycles) with -O0 optimization flag. 

### PDF 第 23 页

Scaling Figure 10 represents the scaling of the number of cycles of our implementation with the masking order. We use the execution time of our order-0 masked implementation as the reference value to construct the plot. 

### PDF 第 24 页

Table 7: Benchmarks of NI HQC masked implementation (in millions of cycles) with -O0 optimization flag. 

### PDF 第 24 页

Figure 10: Scaling of the number of cycles with masking order, for all security levels, based on benchmark with -O0 optimization flag. 

### PDF 第 25 页

Practical validation of the oracle We acquired traces of power consumption of a STM32F407 micro-controller during the Reed-Solomon decoding, without residual er- rors (trace set S0) and with residual errors (trace set S1). S0 is the set of traces for which the Reed-Muller code corrected all errors, the Reed-Solomon code operates with zero data. S1 is the set of traces for which the Reed-Muller code left some remaining errors, the Reed-Solomon code operates with nonzero data. We then applied a Test Vector Leakage Assessment (TVLA) using the Welch’s t-test which results are shown in Figure 11. To perform this analysis, we use the Welch’s t-test described in Equation 4. Results are plotted in Figure 11 and show that the threshold is exceeded in many samples. It follows that the two sets are statistically distinguishable with a high level of confidence, which suggests that a classifier could be constructed based on these traces to detect Reed-Muller decoding failures. 

### PDF 第 26 页

Reed-Muller code of HQC is indeed made of n1 independent Reed-Muller codes. Our new attack can be performed independently on each of the n1 Reed-Muller decoders. Indeed, a decoding failure in a single of these decoders leads to an erroneous codeword at the input of the Reed-Solomon code. As is done in the state of the art, we consider a ciphertext of the form (u, v) = (1, v), such that the HQC decoder decodes v −y. Because y has a small Hamming weight, the Reed-Muller decoder decodes it as the zero codeword, which is also a Reed-Solomon error-free codeword. We consider this as a Decoding Success case. As the Reed-Muller code is public, and its parameters known, it is easy to chose vector v just above the Reed-Muller error Correcting Capability (CC): O(v) = Decoding Failure. We then call our oracle to obtain O(v −y) with two possible outcomes: 

### PDF 第 26 页

Find collisions with y Table 8 shows the parameters of the Reed-Muller code for the different HQC security levels. The codes are specified by their length n, dimension k and minimal distance d using the common \[n, k, d\] notation. 

### PDF 第 26 页

The input v −y of the Reed-Muller decoder is a vector of length mul × 128, where mul = 3 or 5 depending on the security level (see Table 8). It is composed of mul blocks of length 128, and is first transformed by ExpandAndSum into a 128-components vector z = ExpandAndSum(v −y) where the 3 or 5 multiplicity has been removed. The transformation is defined component-wise as: 

### PDF 第 26 页

Since the multiplicity is removed with a maximum-likelihood decoding strategy, for which no exact formula exists, we cannot precisely determine the decoding pattern of the duplicated Reed-Muller code. However, we can do this for the non-duplicated Reed-Muller code used after ExpandAndSum: z is further processed by the Reed-Muller decoder that detects an error if any component of z is different from 0 and mul. The minimal distance d of the Reed-Muller codes does not depend on the security level, it is always 64. So their error CC is always  d 

### PDF 第 26 页

2  −1 = 31. We can leverage this to construct our chosen-ciphertext attack and identify the non-zero coordinates of y with a dichotomous strategy. To build vector v we first select a set I of 32 positions from 128. Next we choose a set B of  mul 

### PDF 第 26 页

2  + 1 blocks of v and in each of these blocks, we set to 1 the locations in I. 

### PDF 第 26 页

1 if i mod 128 ∈I and 

### PDF 第 27 页

• If l mod 128 ∈I but l /∈Supp (v), the error pattern remains uncorrectable: the Hamming weight of v remains unchanged, and its non-zero components are farther from zero, leading to a decoding failure: O(v −y) = Decoding Failure. 

### PDF 第 27 页

• If l mod 128 /∈I, vector z has an even larger Hamming weight, staying above the Reed-Muller error CC, and leading again to a decoding failure: O(v −y) = Decoding Failure 

### PDF 第 27 页

Attack complexity We can estimate the number of oracle calls, and therefore the number of physical measurements that are required to perform our attack. Let us denote k the number of traces required for a perfect accuracy of our oracle (this value depends on the oracle construction, noise level and physical target). We attack the n1 independent Reed-Muller decoders. A single step of the aforementioned attack provides one equation about a n2-bits secret, so n2 independent equations are required to recover y. Each step 

