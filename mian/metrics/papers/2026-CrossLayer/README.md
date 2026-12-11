# Efficient HQC Implementations on RISC-V: A Cross-Layer Design Space Exploration

[PDF](../../../2026/2026-CrossLayer.pdf) · SHA-256 58356b5a3957a4a8051cda34706d91635099fefe4e343bb5a5d0334c44f84ad2

共 4 个表格区域、20 行、76 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2026-CrossLayer-P003-T01 · PDF 第 3 页 · Table I

TABLE I

[原表](2026-CrossLayer-P003-T01.png) · 提取方式 pdf_text

| 行号 | EXPLORED ARCHITECTURAL TO THE INTERNAL PARALLELIZATION TO THE WIDTH OF MEM2 DENOTE Group Parameter | CONFIGURATION OF AND MEM3. DISTINCT | THE Alternatives | PARAMETERS. P REFERS HQC ACCELERATORS, AND NUMBERS IN PARENTHESES CONFIGURATIONS. |
| --- | --- | --- | --- | --- |
| 2026-CrossLayer-P003-T01-R001 | XLEN | 32, | 64 |  |
| 2026-CrossLayer-P003-T01-R002 | P | 32, | 64, | 128 bit |
| 2026-CrossLayer-P003-T01-R003 | KECCAK-Permute | 4, | 8, 16 | or 32 slices, full state |

## 2026-CrossLayer-P006-T01 · PDF 第 6 页 · Table II

TABLE II

[原表](2026-CrossLayer-P006-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| 2026-CrossLayer-P006-T01-R001 | highest efficiency |

## 2026-CrossLayer-P006-T02 · PDF 第 6 页 · Table III

TABLE III

[原表](2026-CrossLayer-P006-T02.png) · 提取方式 pdf_text

| 行号 | COMPARISON RESOURCES GIVEN Work | WITH ARE REPORTED IN THOUSANDS, HQC | TABLE III RELATED HQC AS LUTS/FFS/#, AND # Resources \[kLUT/kFF/#\] | FPGA WITH DENOTING Key \[ms\] | IMPLEMENTATIONS. LUTS AND BRAM36. Enc \[ms\] | FFS Dec \[ms\] |
| --- | --- | --- | --- | --- | --- | --- |
| 2026-CrossLayer-P006-T02-R001 | Ours A1 | 1 | 7/4/26 | 14.43 | 30.86 | 63.82 |
| 2026-CrossLayer-P006-T02-R002 | HW/SW \[7\]† | 1 | 34/22/148 | 20.73 | 42.02 | 73.97 |
| 2026-CrossLayer-P006-T02-R003 | HW/SW \[8\]§ | 1 | 17.3/8.6/32 | 11.44 | 21.54 | 37.47 |
| 2026-CrossLayer-P006-T02-R004 | Ours A98 | 1 | 24.1/11/14 | 0.25 | 0.49 | 1.11 |
| 2026-CrossLayer-P006-T02-R005 | Ours A1 | 5 | 7/3/26 | 67.90 | 154.79 | 285.04 |
| 2026-CrossLayer-P006-T02-R006 | Ours A98 | 5 | 24.1/11/14 | 0.89 | 1.78 | 3.64 |
| 2026-CrossLayer-P006-T02-R007 | HW/SW \[7\]† | 5 | 34/22/148 | 134.36 | 276.46 | 433.33 |
| 2026-CrossLayer-P006-T02-R008 | HW/SW‡ \[6\] | 1 | 14/7/27 | 0.56 | 1.31 | 5.57 |
| 2026-CrossLayer-P006-T02-R009 | Full HW∗\[20\] | 1 | 15.3/7.3/24 | 0.1 | 0.2 | 0.29 |

## 2026-CrossLayer-P006-T03 · PDF 第 6 页 · Table II

TABLE II

[原表](2026-CrossLayer-P006-T03.png) · 提取方式 pdf_text

| 行号 | HQC-5 CODE AND CONFIGURATIONS. THE RV32I BASELINE INDIVIDUALLY. # Configuration | DATA MEMORY EACH ENTRY WITH THE DENOTES THE ROM \[kB\] | FOR SELECTED REPORTS THE MEMORY INDICATED NUMBER OF BRAM36 RAM \[kB\] | ARCHITECTURAL REQUIRED FEATURE ENABLED EQUIVALENTS. Total # |
| --- | --- | --- | --- | --- |
| 2026-CrossLayer-P006-T03-R001 | RV32I | 35.0 | 44.0 | 26 |
| 2026-CrossLayer-P006-T03-R002 | + RV32E | 36.4 | 44.0 | 26 |
| 2026-CrossLayer-P006-T03-R003 | + C | 29.2 | 44.0 | 24 |
| 2026-CrossLayer-P006-T03-R004 | + FIPS 202 | 22.0 | 44.0 | 22 |
| 2026-CrossLayer-P006-T03-R005 | + RS decoder | 22.5 | 44.0 | 22 |
| 2026-CrossLayer-P006-T03-R006 | + R-UNIT | 35.3 | 31.2 | 22 |
| 2026-CrossLayer-P006-T03-R007 | All active | 5.9 | 30.5 | 10 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—RISC-V-based hardware/software co-design has be- come an established methodology for implementing post- quantum cryptography (PQC) on embedded devices. Its software programmability, extensible instruction-set architecture, and op- tional dedicated accelerators create a broad design space that of- fers the flexibility required for crypto-agility and post-deployment updates. For HQC, a PQC key-encapsulation mechanism selected for standardization, several RISC-V-based implementations have already been published. However, these works explore only a small subset of this design space. We present, to the best of our knowledge, the most compre- hensive exploration of RISC-V-based HQC. Our exploration is centered around a new, parametrizable architecture framework on which we characterize 29,920 distinct architectural config- urations across all three HQC security levels on FPGA. The Pareto-optimal configurations from this framework outperform the state-of-the-art RISC-V-based HQC implementation, ranging from 4.8× lower LUT utilization at 17 % lower latency to 69.6× lower latency at 30 % lower LUT utilization, while also requiring up to 10.6× fewer block RAMs. Index Terms—HQC, PQC, RISC-V, FPGA 

### PDF 第 1 页

Since quantum computers are expected to break current public-key cryptosystems within the next decade \[1\], the U.S. National Institute of Standards and Technology (NIST) has meanwhile selected the first Post-Quantum Cryptography (PQC) standards. Consequently, research attention is increas- ingly shifting toward the practical and efficient implementation of these algorithms in real-world systems. So far, research on PQC implementations for embedded de- vices has predominantly focused on lattice-based schemes due to their relatively small keys, lower computational complexity, and early selection for standardization by NIST \[2\]. Following NIST’s selection of the code-based Hamming Quasi-Cyclic (HQC) key-encapsulation mechanism (KEM) as an additional standard in 2025 \[3\], however, there has been a growing inter- est in efficient HQC implementations. Compared with lattice- based alternatives, HQC imposes substantially higher com- putational demands, making its implementation on resource- constrained embedded platforms particularly challenging. 

### PDF 第 1 页

This work was partly funded by the German Federal Ministry of Research, Technology and Space as part of the “SUSTAINET-GuarDian” project under grant number 16KIS2248, and co-funded by the European Union and the State of Rhineland-Palatinate as part of the “InnoProm” project. It was also co-funded by the Deutsche Forschungsgemeinschaft (DFG, German Research Foundation) as part of “GRK 2982”. 

### PDF 第 1 页

However, beyond meeting constraints such as latency (the time to complete a cryptographic operation) and Field Pro- grammable Gate Array (FPGA) resources, PQC implementa- tions must also provide sufficient flexibility to support crypto- agility, i.e., the post-deployment adaptability of cryptographic implementations if vulnerabilities are discovered. Therefore, hardware/software co-design based on the open-source Instruc- tion Set Architecture (ISA) RISC-V \[4\] has become a widely used strategy for PQC, combining software programmability, a wide range of standard and custom ISA extensions, and hardware acceleration for computational bottlenecks. For example, Fritzmann et al. \[5\] introduced multiple cus- tom instructions targeting lattice-based schemes from the NIST process. In \[6\], the first hardware/software co-design for HQC followed a three-stage approach comprising software optimiza- tion, custom instruction-set extensions, and loosely coupled accelerators for FPGA and application-specific integrated cir- cuit (ASIC) implementations. More recently, Dolmeta et al. \[7\] and Seo and Kim \[8\] targeted similar HQC computational ker- nels using custom RISC-V instructions. Additional work has investigated fully hardware-based HQC implementations \[9\], \[10\] and optimized implementations of individual computa- tional kernels \[11\]–\[13\]. Despite these advances, prior work explores only a few manually selected configurations, potentially excluding archi- tectures with better trade-offs, and does not systematically analyze the interactions among algorithmic refinements, RISC- V ISA choices, hardware/software partitioning, and accelerator design. Moreover, state-of-the-art (SoA) works primarily opti- mize latency or report only clock cycles \[8\], providing limited insight into latency–resource trade-offs. Our new contributions are: 1) We employ a cross-layer methodology spanning algo- rithmic and implementation choices to develop a highly configurable RISC-V-based HQC architecture template. It supports all HQC security levels and allows variation of processor width and base ISA, standard and HQC- specific ISA extensions, interconnect width, HW/SW kernel mapping, accelerator configuration, and paral- lelism. In total, we cover 29,920 distinct architectural configurations. 2) We characterize the FPGA resources and latency of the KEM operations for all these configurations on Xilinx 

### PDF 第 2 页

Artix 7. We present a Pareto-based evaluation method- ology that (i) identifies the lookup table (LUT)–latency optimal configurations and (ii) introduces metrics to determine how individual architectural choices shape and persist along the Pareto front. 3) We show that the proposed architecture template enables a fine-grained architecture selection under application- specific FPGA resource and latency constraints. Com- pared with SoA RISC-V-based HQC implementations, every configuration on our Pareto front requires fewer FPGA resources and achieves lower latency than the most recent RISC-V-based HQC design. The remainder of this paper is structured as follows. Section II briefly describes the background of HQC and KEMs. Section III presents an analysis of the cross-layer design space, di- vided into the algorithmic and implementation layers. Section IV introduces an evaluation methodology for analyzing the configurations. Section V presents our results, while Section VI draws the conclusions. 

### PDF 第 2 页

1) Key Generation: Alice randomly generates the keypair (skAlice, pkAlice) using KEYGEN. 2) Encapsulation: Bob uses pkAlice and ENCAPS to generate the ciphertext c and the shared secret ss. 3) Decapsulation: Alice uses skAlice and DECAPS to derive the same shared secret ss from c. 

### PDF 第 2 页

1) Polynomial Arithmetic. Arithmetic operations (addi- tion, multiplication, and modular reduction) are per- formed over the quotient ring R = F2\[x\]/(xn −1), where n depends on the code length. Polynomials can be represented in two ways: an explicit bit array vi in v = Pn−1 i=0 vi · xi where bit i represents coefficient vi, or a support form array v = Pω−1 i=0 xci that holds the positions of the ω non-zero coefficients. 2) FIPS 202. This standard encompasses the Secure Hash Algorithm 3 (SHA-3) functions and the SHAKE extendable-output functions \[15\]. Both are based on the KECCAK sponge construction, which absorbs inputs into an internal state, applies the KECCAK-f1600 permuta- tion, and squeezes outputs from this state. HQC uses this for hashing and pseudorandom-data generation. 3) Error-Correcting Codes. HQC combines two code constructions. A decodable code C with error-correction capability δ is constructed from concatenated Reed– Muller (RM) and Reed–Solomon (RS) codes and is used to recover the encoded message. In addition, a random 

### PDF 第 2 页

double-circulant code defined by the parity-check matrix H introduces structured noise that can be corrected by C \[16\]. 4) Sampling. HQC expands random seeds using SHAKE to generate error polynomials with a fixed Hamming weight ω. These polynomials provide the noise required for security. In this work, we consider the HQC specification 5.0 and support all three security levels \[14\]. 

### PDF 第 2 页

Our platform does not use caches or off-chip memory, en- suring constant-time memory access. This property allows us to prioritize computationally efficient support-form algorithms for the sparse polynomials with low Hamming weight that would otherwise leak secret timing side-channel information on cached processors. 1) Polynomial Arithmetic: Polynomial multiplication is the primary bottleneck of HQC \[6\]. Three realizations have been proposed: (i) window-based \[6\] \[9\] reducing complexity from O(n2) (naive approach) to O(ωn), (ii) rotation-based \[13\], also O(ωn), and (iii) Karatsuba/Toom–Cook \[14\], which of- fers platform-independent constant-time execution but higher complexity than sparse-dense methods. We use the window- based method, as it enables preloading sampled error poly- nomials into the result buffer to perform post-multiplication addition implicitly. Furthermore, this reduces storage require- ments from O(n) to O(ω) for sparse polynomials. 2) FIPS 202: The bottleneck is the KECCAK permutation. We explore a full-state approach (contiguous 1600-bit blocks) and bit-sliced variants \[17\], which trade off latency, paral- lelism, and FPGA resources. Additionally, we evaluate sponge interface granularity (byte vs. 64b block) where the software handles the alignment to determine the impact on buffering and hardware/software transfer overhead. 3) Error-Correcting Codes (ECC): While the decoding procedures are the primary computational bottlenecks of the ECC kernel, they are critical to the scheme’s correctness. Deviations from the specified decoding logic may increase the decryption-failure probability and invalidate the formal security assumptions of HQC. Consequently, we restrict our design space to the reference algorithms \[14\]. 

### PDF 第 3 页

Fig. 1. Configurable RISC-V architecture used for the exploration. The HQC- specific units share the dual-port memories MEM2 and MEM3, whereas FIPS 202 is integrated as an independent bus master. 

### PDF 第 3 页

4) Sampling: HQC 5.0 employs rejection-based sampling for KEYGEN and Fisher-Yates (FY) for ENCAPS/DECAPS. To optimize the FY uniqueness check, we utilize explicit- form lookups rather than the reference support-form search, reducing search complexity from O(n) to O(1) \[11\]. 

### PDF 第 3 页

The architecture template for the explored implementations is shown in Fig. 1. It comprises the configurable RISC-V pro- cessor, code and data memories, an interconnect, an optional FIPS 202 accelerator, and optional HQC-specific accelerators. Each HQC kernel can be either implemented in software or as a dedicated hardware accelerator; our unified architecture supports all three HQC parameter sets. 1) Processor and ISA Configuration: We use our propri- etary RISC-V processor with a three-stage pipeline (fetch, decode, execute/memory), an instruction-prefetch depth of four, and support for four outstanding read requests. Across the explored HQC software configurations, the processor mostly achieves between 1.35 and 1.60 cycles per instruction (CPI). The processor configurations vary XLEN, the RV32I/RV32E base ISA, interconnect width, the M and C extensions, and four cumulative ISA profiles. The base profile comprises Zicsr and Zifencei; zbasic additionally includes Zba, Zbb, Zbc, and Zbs; zbcrypto further adds Zbkc and Zbkx; and zpqc includes the custom GF(28) extension used by the RS codes \[6\]. The M and C extensions are varied independently. The floating-point F extension is excluded as HQC relies on integer arithmetic; the vector extension V is omitted due to its resource overhead, but remains a candidate for future work. We prioritize these standardized extensions specified in \[4\] over custom instructions because of their reuse potential across 

### PDF 第 3 页

TABLE I EXPLORED ARCHITECTURAL CONFIGURATION PARAMETERS. P REFERS TO THE INTERNAL PARALLELIZATION OF THE HQC ACCELERATORS, AND TO THE WIDTH OF MEM2 AND MEM3. NUMBERS IN PARENTHESES DENOTE DISTINCT CONFIGURATIONS. 

### PDF 第 3 页

software workloads. The published custom extensions are omitted as they target algorithmic realizations outside of the selected kernels \[7\] or require the F extension \[5\], providing limited benefit relative to dedicated acceleration. 2) Accelerator Organization: Inter-kernel data dependen- cies within the KEM operations limit opportunities for con- current execution. Therefore, we closely follow our design described in \[6\]: the R-UNIT (polynomial arithmetic), FY sampler, and RM/RS decoders share two local memories. Only one compute unit is active at a time, allowing the memories and interconnect logic to be reused, and to keep intermediate values within the accelerator subsystem. The internal paral- lelism P ∈{32, 64, 128} is coupled to the memory-width. FIPS 202 is integrated separately because of its streaming dataflow. It operates as a bus master and writes pseudorandom data or hash outputs directly to the destination memory after being configured by the processor. Its architecture varies the sponge interface and the implementation of the KECCAK permutation, comprising sliced variants based on \[18\] and our full-state implementation. 

### PDF 第 3 页

Table I summarizes the explored parameters yielding 29,920 functionally distinct architectures. KEMs are typically em- ployed with ephemeral keys, and KEYGEN is also significantly less computationally intensive than ENCAPS and DECAPS for HQC \[6\]. Therefore, each architecture is evaluated for the Alice metric (KEYGEN + DECAPS) and the Bob metric (ENCAPS, therefore without RM- and RS-Decoder as unused during ENCAPS), using the HQC-1, HQC-3, and HQC-5 parameter sets. For the Alice metric, this yields (64 + 16) × 34 × 11 = 29,920, and for the Bob metric this yields 6,160 configurations per security level, resulting in 198,000 to be evaluated architecture–operation combinations. To analyze this large number of configurations on a Pareto front, let aj be any architectural alternative between the described configurations, e.g., the presence or absence of the R-UNIT. Let P = (p1, . . . , pN) be the set of Pareto-optimal configurations ordered from highest to lowest latency. For any 

### PDF 第 4 页

aj, let xi(aj) ∈{0, 1} indicate whether pi selects aj, and define Ij = { i ∈{1, . . . , N} | xi(aj) = 1 }. 

### PDF 第 4 页

The total occupancy ηtot(aj) measures the prevalence of an architectural feature over the complete Pareto front; a value close to 1 indicates that the feature is required in almost all Pareto-optimal configurations. The relative occupancy ηrel(aj) measures the continuity of a feature between its first and last occurrence on the Pareto front. A high ηrel(aj) together with a low ηtot(aj) therefore indicates that the feature is relevant only within a limited region of the front, but is selected consistently throughout that active region. Let Rj form the maximal contiguous intervals contained in Ij with the number of intervals 

### PDF 第 4 页

If ηpers(aj) > 0, the respective feature is required at the minimum-latency Pareto-optimal point. A larger ηpers(aj) in- dicates that the feature is required earlier along the Pareto front and remains selected up to the minimum-latency endpoint. 

### PDF 第 4 页

The software part was implemented in C based on the HQC reference \[14\], optimized for the selected processor width and ISA extensions, and the software was compiled using GCC Version 15.2.1 with the -Os flag. For the FIPS 202 software we used the RISC-V optimized implementations from the XKCP project for RV32 and RV64 \[19\]. Memory requirements were largest for HQC-5, ranging from 6 KB to 36 KB (”ROM”, text and rodata sections) and from 30 KB to 45 KB (”RAM”, sbss, bss, sdata, data sections, and maximum stack). The hardware design was described in SystemVerilog and implemented on the Xilinx Artix 7 FPGA using Vivado 2024.2. As exhaustive simulation and physical implementation of all configurations is infeasible, we employ a two-stage char- acterization flow. First, the clock cycles of the KEM functions were measured using superset systems containing all required ISA extensions and accelerators. For each measurement, the 

### PDF 第 4 页

corresponding superset was loaded on the FPGA and the software was compiled for the selected ISA and accelerator configuration. All 198,000 KEM-operation results were veri- fied against the reference implementation on the host server. Second, resource utilization was reconstructed from imple- mentation sweeps of the RISC-V, HQC, and FIPS 202 groups in Table I. All 80 RISC-V configurations were implemented, while the HQC and FIPS 202 sweeps used a fixed minimum RV32E processor and were conducted for 32- and 64-bit inter- connects. Resource contributions of individual configurations were derived from the differences within these sweeps and combined to estimate full-system utilization. This was cross- verified against 200 full-system implementations distributed across the design space, yielding a mean LUT discrepancy of 2.56 % and a maximum discrepancy of 5.42 %. Timing was evaluated over the sweeps; the critical path remained in the processor, yielding achievable frequencies ranging from 76 MHz for the largest RV64 configuration to 102 MHz for the minimum RV32E. LUTs were used as the primary metric for the FPGA resources, and the Flip-Flop usage stayed below 12.5K (4.7 % utilization). Required Block Random Access Memories (BRAMs) are detailed in Section V-C. 

### PDF 第 4 页

Figs. 2 and 4 show the LUT–latency results of the explored HQC-1 configurations for the Bob and Alice metrics. Each point represents one architectural configuration. RV32 config- urations are shown in blue, whereas RV64 configurations are shown in black. The configurations on the global LUT–latency Pareto front are highlighted in red. As shown, the Pareto fronts range from 6.8 kLUTs to 24 kLUTs and reduce the latency by 57.5× from 78.25 ms 

### PDF 第 5 页

Fig. 3. Occupancy statistics computed using the described evaluation methodology. For each Pareto-optimal design point in Fig. 4, the figure indicates which architectural options are active; each column represents one configuration. Selected mutually exclusive options are combined into a single row and distinguished using black and wine red. The columns on the right report the corresponding occupancy metrics for each architectural option. 

### PDF 第 5 页

to 1.36 ms (Alice), and 7–20.4 kLUT at 30.86–0.50 ms (Bob). Overall, the explored configurations enable a fine-grained trade-off between LUTs and latency through the densely populated front; the median increment between adjacent non- dominated points is ≈160 LUTs for the Alice metric. The Pareto fronts consist of regions with moderate slopes, separated by sharp latency reductions caused by accelerator integration. The crossover markers indicate the beginning of the corresponding persistence range Qj: below each marker, 

### PDF 第 5 页

no Pareto-optimal configuration exists without the respective accelerator. They therefore define an integration order, with the R-UNIT becoming the first mandatory accelerator for both metrics. Fig. 3 details the architectural choices along the Alice Pareto front. All explored features contribute to Pareto optimality except RV64, which is excluded because of its resource overhead and lower frequency. The 32-bit interconnect is selected in most configurations (ηtot = 0.81), whereas the base-ISA choice varies considerably, with RV32E appearing in approximately two-thirds of the points. The M extension becomes increasingly relevant toward lower latencies. The Zpqc profile is selected in ηtot = 0.55 of the Pareto- optimal configurations, demonstrating the benefit of its fine- grained GF(28) instructions over the general-purpose carry- less multiplication provided by Zbc. Among the accelerators, the R-UNIT exhibits the longest persistence range (ηpers = 0.93), followed by the FIPS 202 accelerator. In contrast, the FY sampler has the highest rj, hence mainly contributes to local refinements of the Pareto front. The KECCAK variants provide additional fine-tuning. The block-level FIPS 202 interface dominates most of the Pareto front. Beyond a distinct transition point, the byte-level variant becomes Pareto-optimal and remains so (ηrel = 1) for all lower-latency configurations. 

### PDF 第 5 页

Fig. 5 shows the Pareto fronts for the different HQC security levels for the Alice metric. Absolute latency increases with the security level, while the overall shape and accelerator ordering of the Pareto fronts are the same for different security 

### PDF 第 6 页

Fig. 5. LUT–latency Pareto fronts for the Alice metric of the different HQC security levels. 

### PDF 第 6 页

TABLE II HQC-5 CODE AND DATA MEMORY FOR SELECTED ARCHITECTURAL CONFIGURATIONS. EACH ENTRY REPORTS THE MEMORY REQUIRED FOR THE RV32I BASELINE WITH THE INDICATED FEATURE ENABLED INDIVIDUALLY. # DENOTES THE NUMBER OF BRAM36 EQUIVALENTS. 

### PDF 第 6 页

levels. Hence, the same acceleration hierarchy applies across all parameter sets. For example, to guarantee an Alice latency of at most 20 ms across all three security levels, the R-UNIT, RM decoder, Zpqc profile, and FIPS 202 accelerator are required. Overall, the explored architecture therefore enables application-specific selection across three dimensions: FPGA resources, latency, and required security level. 

### PDF 第 6 页

Table II shows how the explored configurations affect the code (MEM0 in Fig. 1) and data (MEM1 in Fig. 1) memory requirements for HQC-5. For code memory, several configu- rations provide substantial reductions. In particular, the C ex- tension reduces the ROM requirement by approximately 6 kB, while the FIPS 202 accelerator reduces it by approximately 13 kB. Overall, processor code/data memory is reduced from 26 to 10 BRAM36 blocks, i.e., by more than 50 %; however, at the cost of 2 (P = 32) or 4 (P = 64/128) additional BRAM36 blocks for the HQC accelerators. 

### PDF 第 6 页

TABLE III COMPARISON WITH RELATED HQC FPGA IMPLEMENTATIONS. RESOURCES ARE REPORTED AS LUTS/FFS/#, WITH LUTS AND FFS GIVEN IN THOUSANDS, AND # DENOTING BRAM36. 

### PDF 第 6 页

Older Version HW/SW‡ \[6\] 1 14/7/27 0.56 1.31 5.57 Full HW∗\[20\] 1 15.3/7.3/24 0.1 0.2 0.29 †: more powerful FPGA (Kintex-7). ∗: Full-hardware implementation, older version (only HQC-1 counterpart). §: Assumed 100 MHz clock; true clock frequency not reported. 

### PDF 第 6 页

version. Compared to the tightly coupled RISC-V implemen- tation \[7\], all of our configurations require fewer LUTs and achieve a lower latency, ranging from 4.8× lower LUT uti- lization at 17 % lower latency to 69.6× lower latency at 30 % lower LUT utilization (Alice metric). A major reason is likely our use of support-form representations and our combination of custom instructions with dedicated accelerators, rather than the custom Karatsuba-based multiplication instruction used in \[7\]. The full-hardware design \[20\] lies below the RISC-V front in the low latency region; however, it uses an older HQC version, supports only one parameter set, and does not provide software programmability. With respect to memory resources, our implementations require substantially fewer BRAMs than all compared prior works despite supporting all HQC pa- rameter sets, with the most memory-efficient configuration fitting into 14 BRAMs compared to 148 BRAMs in \[7\], corresponding to a 10.6× reduction. 

### PDF 第 6 页

This work presented, to the best of our knowledge, the most comprehensive cross-layer design-space exploration of RISC-V-based HQC implementations on FPGA, yielding both the smallest and fastest RISC-V-based HQC implementations reported to date in terms of FPGA resources and latency. We proposed an architecture template that produces densely popu- lated LUT–latency Pareto fronts on the Xilinx Artix 7 FPGA, enabling fine-grained architecture selection under application- specific constraints. Using our evaluation methodology, we identified how individual features of this template shape the Pareto front and distinguished features with a persistent impact across large regions from those that provide only local fine- tuning. All investigated architectural features appeared in at least one Pareto-optimal configuration, except for the 64- bit RISC-V variant. Future work should extend the explored processor space, e.g., by including the vector extension, and investigate multi-algorithm PQC platforms. 

### PDF 第 7 页

\[1\] M. Mosca and M. Piani, “Quantum Threat Timeline Report 2024,” 2024. \[2\] G. Alagic, D. Apon, D. Cooper, Q. Dang, T. Dang, J. Kelsey, J. Lichtinger, C. Miller, D. Moody, R. Peralta, R. Perlner, A. Robinson, D. Smith-Tone, and Y.-K. Liu, “Status Report on the Third Round of the NIST Post-Quantum Cryptography Standardization Process,” National Institute of Standards and Technology (NIST), Tech. Rep. NIST IR 8413-upd1, 2022. \[Online\]. Available: https: //doi.org/10.6028/NIST.IR.8413-upd1 \[3\] G. Alagic, M. Bros, P. Ciadoux, D. Cooper, Q. Dang, T. Dang, J. Kelsey, J. Lichtinger, Y.-K. Liu, C. Miller, D. Moody, R. Peralta, R. Perlner, A. Robinson, H. Silberg, D. Smith-Tone, and N. Waller, “Status Report on the Fourth Round of the NIST Post-Quantum Cryptography Standardization Process,” National Institute of Standards and Technology, NIST Internal Report 8545, Mar. 2025. \[Online\]. Available: https://nvlpubs.nist.gov/nistpubs/ir/2025/NIST.IR.8545.pdf \[4\] RISC-V International, “The RISC-V Instruction Set Manual, Volume I,” 2026. \[Online\]. Available: https://docs.riscv.org/reference/ isa/v20260120/index.html \[5\] T. Fritzmann, G. Sigl, and J. Sep´ulveda, “RISQ-V: Tightly coupled RISC-V accelerators for post-quantum cryptography,” IACR Transac- tions on Cryptographic Hardware and Embedded Systems, pp. 239–280, 2020. \[6\] M. Sch¨offel, J. Feldmann, and N. Wehn, “Code-based Cryptography in IoT: A HW/SW Co-Design of HQC,” in Proceedings of the 2022 IEEE 8th World Forum on Internet of Things (WF-IoT), Yokohama, Japan, Nov. 2022. \[7\] A. Dolmeta, S. Di Matteo, E. Valea, M. Carmona, A. Loiseau, M. Martina, and G. Masera, “TYRCA: A RISC-V Tightly-Coupled Accelerator for Code-Based Cryptography,” in 2025 Design, Automation & Test in Europe Conference (DATE), Mar. 2025, pp. 1–7. \[Online\]. Available: https://ieeexplore.ieee.org/document/10993202/ \[8\] S. C. Seo and Y. Kim, “A Hardware/Software Co-Optimization of HQC Using Tightly-Coupled Accelerators on a 32-bit Ibex Core,” IEEE Transactions on Circuits and Systems II: Express Briefs, vol. 73, no. 5, pp. 583–587, May 2026. \[Online\]. Available: https://ieeexplore.ieee.org/document/11414189/ \[9\] C. Aguilar-Melchor, J.-C. Deneuville, A. Dion, J. Howe, R. Malmain, V. Migliore, M. Nawan, and K. Nawaz, “Towards Automating Crypto- graphic Hardware Implementations: A Case Study of HQC,” in Code- Based Cryptography, J.-C. Deneuville, Ed. Cham: Springer Nature Switzerland, 2023, pp. 62–76. \[10\] F. Antognazza, A. Barenghi, G. Pelosi, and R. Susella, “A High Efficiency Hardware Design for the Post-Quantum KEM HQC,” in 2024 IEEE International Symposium on Hardware Oriented Security and Trust (HOST), May 2024, pp. 431–441. \[Online\]. Available: https://ieeexplore.ieee.org/abstract/document/10545409 \[11\] M. Sch¨offel, J. Feldmann, and N. Wehn, “Efficient Hardware Imple- mentation of Constant Time Sampling for HQC,” arXiv:2309.16493, Sep. 2023. \[12\] P. He, Y. Tu, and J. Xie, “LOCS: LOw-Latency and ConStant-Timing Implementation of Fixed-Weight Sampler for HQC,” in 2023 IEEE International Symposium on Circuits and Systems (ISCAS), May 2023, pp. 1–5. \[Online\]. Available: https://ieeexplore.ieee.org/abstract/ document/10181319 \[13\] Y. Tu, P. He, C. K. Koc, and J. Xie, “LEAP: Lightweight and Efficient Accelerator for Sparse Polynomial Multiplication of HQC,” IEEE Transactions on Very Large Scale Integration (VLSI) Systems, vol. 31, no. 6, pp. 892–896, Jun. 2023. \[Online\]. Available: https://ieeexplore.ieee.org/abstract/document/10068178 \[14\] C. A. Melchor, N. Aragon, S. Bettaieb, L. Bidoux, O. Blazy, J.-C. Deneuville, and P. Gaborit, “Hamming Quasi-Cyclic (HQC) (Version 5.0),” 2025. \[Online\]. Available: https://pqc-hqc.org/doc/hqc specifications 2025 08 22.pdf \[15\] National Institute of Standards and Technology (US), “SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions,” National Institute of Standards and Technology (U.S.), Washington, D.C., Tech. Rep., 2015. \[Online\]. Available: https://nvlpubs.nist.gov/nistpubs/FIPS/ NIST.FIPS.202.pdf \[16\] C. Aguilar-Melchor, O. Blazy, J.-C. Deneuville, P. Gaborit, and G. Z´emor, “Efficient Encryption From Random Quasi-Cyclic Codes,” IEEE Transactions on Information Theory, vol. 64, no. 5, pp. 3927– 3943, 2018. 

### PDF 第 7 页

\[17\] G. Bertoni, J. Daemen, M. Peeters, G. Van Assche, and R. Van Keer, “1001 Ways To Implement Keccak.” \[Online\]. Available: https: //keccak.team/files/Keccak1001.pdf \[18\] G. Bertoni, J. Daemen, S. Hoffert, M. Peeters, G. Van Assche, and R. Van Keer, “Keccak in VHDL,” 2015. \[Online\]. Available: https://keccak.team/files/KeccakVHDL-3.1.zip \[19\] XKCP Contributors, “eXtended Keccak Code Package (XKCP),” Sep. 2025. \[Online\]. Available: https://github.com/XKCP/XKCP \[20\] S. Deshpande, C. Xu, M. Nawan, K. Nawaz, and J. Szefer, “Fast and Efficient Hardware Implementation of HQC,” in Selected Areas in Cryptography – SAC 2023, C. Carlet, K. Mandal, and V. Rijmen, Eds. Cham: Springer Nature Switzerland, 2024, pp. 297–321. 

