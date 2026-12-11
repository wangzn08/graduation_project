# Optimizing HQC using Frobenius Additive FFT on a RISC-V-based System-on-Chip

[PDF](../../../2025/2025-ANDROMEDA.pdf) · SHA-256 fd1552133ab3d15ef27f4d794b163913065d0c04879e7b4d84de8e990dd244f6

共 7 个表格区域、34 行、79 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2025-ANDROMEDA-P002-T01 · PDF 第 2 页 · Table I

TABLE I: HQC Parameter Sets

[原表](2025-ANDROMEDA-P002-T01.png) · 提取方式 pdf_text

| 行号 | remove the HQC | errors n1 | and TABLE I: n2 | recover the HQC n | original Parameter w | message. Sets wr = we DFR |
| --- | --- | --- | --- | --- | --- | --- |
| 2025-ANDROMEDA-P002-T01-R001 | HQC-128 | 46 | 384 | 17,669 | 66 | 75 2−128 |
| 2025-ANDROMEDA-P002-T01-R002 | HQC-192 | 56 | 640 | 35,851 | 100 | 114 2−192 |
| 2025-ANDROMEDA-P002-T01-R003 | HQC-256 | 90 | 640 | 57,637 | 131 | 149 2−256 |

## 2025-ANDROMEDA-P004-T01 · PDF 第 4 页 · Table II

TABLE II: FAFFT parameters for all HQC levels. nHQC is

[原表](2025-ANDROMEDA-P004-T01.png) · 提取方式 pdf_text

| 行号 | TABLE II: the n-parameter the FFT-based NIST Level | FAFFT from operation nHQC | parameters the HQC size n | for in bits. m | all HQC specification, np | levels. nHQC and n denotes lnp Σ |
| --- | --- | --- | --- | --- | --- | --- |
| 2025-ANDROMEDA-P004-T01-R001 | HQC-128 | 17,669 | 65536 | 32 | 2048 | 11 β27 + V11 |
| 2025-ANDROMEDA-P004-T01-R002 |  |  | 131072 | 32 | 4096 | 12 β28 + V12 |

## 2025-ANDROMEDA-P005-T01 · PDF 第 5 页 · Table III

TABLE III: Software execution time (in cycles) for the original

[原表](2025-ANDROMEDA-P005-T01.png) · 提取方式 pdf_text

| 行号 | TABLE III: Software HQC and our FAFFT-based variant are shown in Work Level | execution time variant. brackets. KeyGen | (in cycles) for Speedups Encaps | the original relative to our Decaps |
| --- | --- | --- | --- | --- |
| 2025-ANDROMEDA-P005-T01-R001 |  | 43,592,464 | 87,574,395 | 132,101,254 |
| 2025-ANDROMEDA-P005-T01-R002 |  | 132,528,662 | 265,882,733 | 399,562,345 |
| 2025-ANDROMEDA-P005-T01-R003 |  | 242,546,831 | 486,241,524 | 731,405,854 |
| 2025-ANDROMEDA-P005-T01-R004 | This work HQC-128 | 12,208,482 | 24,882,981 | 38,099,269 |
| 2025-ANDROMEDA-P005-T01-R005 | (SW) HQC-192 | 26,347,517 | 53,528,998 | 81,043,401 |
| 2025-ANDROMEDA-P005-T01-R006 | HQC-256 | 29,545,963 | 60,238,075 | 91,987,793 |

## 2025-ANDROMEDA-P006-F01 · PDF 第 6 页 · Table IV

Table IV presents the execution time (in clock cycles)

[原表](2025-ANDROMEDA-P006-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| 2025-ANDROMEDA-P006-F01-R001 | to be computed on-the-fly by reading the four necessary values |
| 2025-ANDROMEDA-P006-F01-R002 | in parallel and summing them. |
| 2025-ANDROMEDA-P006-F01-R003 | C. Performance results |
| 2025-ANDROMEDA-P006-F01-R004 | We implemented Carry-Free Butterfly and ANDROMEDA |
| 2025-ANDROMEDA-P006-F01-R005 | using SystemVerilog Hardware Description Language (HDL). |
| 2025-ANDROMEDA-P006-F01-R006 | We simulated, synthetized and implemented them using Vi- |
| 2025-ANDROMEDA-P006-F01-R007 | vado 2019.1 design suite on a Xilinx FPGA Artix-7, embedded |
| 2025-ANDROMEDA-P006-F01-R008 | on a Zybo Z7-20 Diligent board xc7z020clg400-1 \[21\]. |
| 2025-ANDROMEDA-P006-F01-R009 | The critical path delay of ANDROMEDA, imposed by the |
| 2025-ANDROMEDA-P006-F01-R010 | Carry-Free Butterfly unit, is 8ns; this corresponds to the |
| 2025-ANDROMEDA-P006-F01-R011 | maximum frequency of 125MHz. |
| 2025-ANDROMEDA-P006-F01-R012 | Table IV presents the execution time (in clock cycles) |
| 2025-ANDROMEDA-P006-F01-R013 | of a single FAFFT polynomial multiplication, showing the |

## 2025-ANDROMEDA-P007-T01 · PDF 第 7 页 · Table IV

TABLE IV: Cycle counts for FAFFT polynomial multiplica-

[原表](2025-ANDROMEDA-P007-T01.png) · 提取方式 pdf_text

| 行号 | TABLE IV: Cycle counts tion targeting the HQC FAFFT Size Function \[bits\] | for FAFFT parameter sets Software | polynomial from Table II. ANDROMEDA | multiplica- Gain |
| --- | --- | --- | --- | --- |
| 2025-ANDROMEDA-P007-T01-R001 | 2×FFTLCH | 5,122,527 | 11,520 | 445× |
| 2025-ANDROMEDA-P007-T01-R002 | 1×PWM | 430,092 | 1,102 | 390× |
| 2025-ANDROMEDA-P007-T01-R003 | 65536 1×IFFTLCH | 2,559,224 | 5,760 | 444× |
| 2025-ANDROMEDA-P007-T01-R004 | Others | 2,518,901 | 2,518,901 | - |
| 2025-ANDROMEDA-P007-T01-R005 | Total | 10,630,744 | 2,537,283 | 4.19× |

## 2025-ANDROMEDA-P007-T02 · PDF 第 7 页 · Table VI

TABLE VI: Cycle counts for official HQC, FAFFT-based

[原表](2025-ANDROMEDA-P007-T02.png) · 提取方式 pdf_text

| 行号 | TABLE VI: Cycle software-only, and speed-ups achieved by Work Level | counts for official ANDROMEDA the co-design KeyGen | HQC, co-design. are given in Encaps | FAFFT-based The relative brackets. Decaps |
| --- | --- | --- | --- | --- |
| 2025-ANDROMEDA-P007-T02-R001 |  | 43,592,464 | 87,574,395 | 132,101,254 |
| 2025-ANDROMEDA-P007-T02-R002 |  | 132,528,662 | 265,882,733 | 399,562,345 |
| 2025-ANDROMEDA-P007-T02-R003 |  | 242,546,831 | 486,241,524 | 731,405,854 |

## 2025-ANDROMEDA-P007-T03 · PDF 第 7 页 · Table V

TABLE V: ANDROMEDA hardware resources utilizations

[原表](2025-ANDROMEDA-P007-T03.png) · 提取方式 pdf_text

| 行号 | maintaining a compact TABLE V: | resource ANDROMEDA LUT | hardware FF | utilization. resources BRAM | DSP | utilizations SEC |
| --- | --- | --- | --- | --- | --- | --- |
| 2025-ANDROMEDA-P007-T03-R001 | ANDROMEDA | 2482 | 1158 | 8 | 0 | 2356 |
| 2025-ANDROMEDA-P007-T03-R002 | ⌊1× CFB butterfly | 600 | 127 | 0 | 0 | 166 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—HQC is a quantum-resistant cryptographic key encapsulation mechanism, recently selected by NIST as a fu- ture standard. Polynomial multiplication is one of the most critical operations in HQC. Due to side-channel security con- cerns, the previously-used sparse-dense method was recently replaced by classical dense-dense multiplication implemented using Karatsuba’s algorithm. This change has made polynomial multiplication the primary performance bottleneck, accounting for approximately 95% of the total execution time. This paper presents an alternative polynomial multiplication technique for HQC: the Frobenius Additive Fast Fourier Transform (FAFFT), which provides significant algorithmic-level performance im- provements. We also present ANDROMEDA, the first state-of- the-art hardware implementation of FAFFT, and evaluate its performance impact by integrating our solution in a resource- constrained RISC-V-based System-on-Chip scenario. Experimen- tal results show that our solution improves HQC performance by approximately 9.64× and 19.22× across its security levels, making HQC more practical for real-world deployment. Index Terms—Post-Quantum Cryptography, HQC, Polynomial Multiplication, FAFFT, RISC-V, FPGA, Hardware Acceleration 

### PDF 第 1 页

Modern public-key cryptosystems like RSA and ECC de- pend on the difficulty of problems such as integer factor- ization and discrete logarithms, which are secure against classical computers. However, Shor’s quantum algorithm \[1\] can efficiently solve these problems, destroying their security. Post-Quantum Cryptography (PQC) \[2\] aims to develop new cryptosystems based on problems that remain hard even for quantum computers, including problems based on Euclidean lattices and error-correcting codes. In 2016, the National Insti- tute of Standards and Technology (NIST) launched a process to standardize quantum-resistant algorithms for Key Encapsu- lation Mechanisms (KEM) and Digital Signatures (DS) \[3\]. Their KEM selection process has now concluded, with ML- KEM (lattice-based) already standardized and HQC \[4\] (code- based) selected as a future standard, to enhance security and promote cryptographic diversity in the transition to quantum- safe cryptography \[5\]. HQC is a code-based IND-CCA2 secure KEM whose security relies on the syndrome decoding problem for Quasi- Cyclic codes. Binary polynomial multiplication is currently the major bottleneck for this scheme. Earlier drafts of HQC proposed sparse-dense multiplication, exploiting the fixed low Hamming weight of one of the polynomials to skip inter- 

### PDF 第 1 页

mediate operations and improve performance. However, this method was not constant-time, risking side-channel leaks. To mitigate this, the latest HQC specification switched to dense- dense multiplication using the 2-way Karatsuba algorithm, which now accounts for about 95% of execution time. In this paper, we present an alternative method for perform- ing binary polynomial multiplication in HQC. Our approach, called Frobenius Additive Fast Fourier Transform (FAFFT), is a state-of-the-art technique for long binary polynomial multiplication \[6\], \[7\]. The FAFFT has already been tested in BIKE \[8\], a former competitor in the NIST standardization process that was passed over in favour of HQC. We show that applying FAFFT to HQC significantly enhances polynomial multiplication performance on a resource-constrained RISC- V-based platform, achieving speedups between 3.52× and 8.08× across the three HQC security levels. To further boost performance, we introduce ANDROMEDA, a hardware accel- erator designed to mitigate the FAFFT’s main computational bottlenecks. It leverages a configurable hardware module, the Carry-Free Butterfly, which handles the execution of key pro- cessing steps within the multiplication workflow. We integrate our hardware solution into the RISC-V-based platform, using a loosely-coupled approach. ANDROMEDA achieves further speedups of between 2.74× and 2.38× over the FAFFT- based software implementation, resulting in total performance gains between 9.64× and 19.22× over the HQC reference implementation. To summarize our contributions: 

### PDF 第 2 页

Hamming Quasi-Cyclic (HQC) \[4\] is an IND-CCA2-secure KEM, recently selected by NIST as future standard. HQC uses two linear codes: a quasi-cyclic random code that underpins the security of the scheme, and a fixed public code with efficient decoding and strong error-correction properties. HQC uses the public code to encode a short random string, from which the KEM session key is derived. The secret key is then used to introduce errors into the encoded string—well beyond the correction threshold of the public code—ensuring that only the entity that generated the cryptographic key pair is able to remove the errors and recover the original message. 

### PDF 第 2 页

Table I shows the HQC parameter sets for the three main NIST security levels. The parameters n and w de- fine a ring R := F2\[X\]/(Xn + 1) with a special subset Rw = {v ∈R | ω(v) = w} where ω(·) is the Hamming weight. HQC is constructed in two stages: the first defines HQC.PKE, an IND-CPA-secure public-key encryption scheme whose security relies on the hardness of the Quasi-Cyclic Syndrome Decoding problem (QCSD) \[4\]. The second ap- plies the Hofheinz–H¨ovelmanns–Kiltz (HHK) transform \[9\] to HQC.PKE to derive an IND-CCA2-secure KEM. HQC.PKE consists of three algorithms: 

### PDF 第 2 页

• HQC.PKE.Encrypt: To encrypt a 32-byte message m, we uniformly sample r1, r2 ∈Rwr, e ∈Rwe, then compute u = r1+h·r2 ∈R and v = mG+s·r2+h ∈R, where mG = C.Encode(m) is the encoding of m in the public linear code. The ciphertext is (u, v). 

### PDF 第 2 页

advantage of the fixed and low Hamming weight of one of the operands. This sparse binary polynomial can be represented by the positions of its non-zero coefficients. This representa- tion allows skipping many intermediate operations during the multiplication, improving computational efficiency and overall performance \[4\], \[10\]. However, the efficient execution of the sparse-dense approach results in implementations that are not constant-time, which can leak sensitive information through side-channels \[4, Section 3.2\]. For this reason, sparse-dense multiplication was re- placed with a dense-dense multiplication algorithm—2-way Karatsuba—in the latest update of the HQC. Thus, multipli- cation has become the main bottleneck of HQC, consuming approximately 95% of the total execution time. The Karatsuba approach recursively breaks down the multiplication of large polynomials into smaller and more manageable sub-problems. Once the sub-problems are solved, the intermediate results are combined to obtain the final product. However, for HQC the binary input polynomials range in size from 17,669 to 57,637 bits, so Karatsuba’s recursion is deep, with many intermediate polynomials. These require a significant amount of temporary memory and they contribute to increased computation time, further hindering performance. The need to improve polynomial multiplication in HQC motivates our use of an alternative algorithm: the FAFFT. 

### PDF 第 2 页

We briefly recall the Fast Fourier Transform (FFT) based polynomial multiplication technique using Kronecker segmen- tation (see \[11\] for further detail and background). Suppose we want to compute the product C(x) of two polynomials A(x) = a0+· · ·+adxd and B(x) = b0+· · ·+bdxd ∈F2\[x\]≤d, each represented as a bit sequence of length d + 1. Filling high-degree coefficients with 0 as required, we can assume n = 2(d + 1) is a power of 2 (note that the coefficients of C fit into a bit sequence of length n). Fix a parameter 0 < w ≤d and set ℓ:= ⌈d/w⌉. Choose an irreducible polynomial g in F2\[x\] of degree m := 2w, and let F2m = F2\[z\]/g(z). Now, to compute C we proceed as follows: 

### PDF 第 2 页

1) Partition the coefficients of A and B into ℓblocks of w bits: 

### PDF 第 3 页

3) Using the FFT, evaluate A′(y) and B′(y) at 2ℓpoints α0, . . . , α2ℓ−1 in F2m\[y\]≤2ℓto get 

### PDF 第 3 页

5) Use the IFFT to interpolate the C′(y) such that C′(αi) = ˆci for 0 ≤i < 2ℓ. 6) Map C′(y) to C(x) ∈F2\[x\]≤n via z 7→x and y 7→xw, collecting terms and coefficients using the Interleave and Combine operation. 

### PDF 第 3 页

We now present the necessary elements for binary poly- nomial multiplication using the Lin-Cheng-Han Additive FFT (AFFT) \[6\] and its optimized version based on the Frobenius map \[12\]. Cantor Basis: The representation of elements of F2m as vectors in Fm 2 always depends on a choice of F2-basis (β0, . . . , βm−1) of F2m. Cantor \[13\] defined useful bases when m is a power of 2, i.e. m = 2ℓm for some ℓm > 0. Gao and Mateer \[14\] give an explicit recursive construction: 

### PDF 第 3 页

β0 = 1 and β2 i + βi = βi−1 for 0 < i < m . (1) 

### PDF 第 3 页

Given a Cantor basis (βi)m−1 i=0 of F2m, we define a sequence of subspaces Vk and a corresponding vanishing polynomial sk(x), for 0 ≤k ≤m, as follows: 

### PDF 第 3 页

Vk := ⟨β0, β1, ..., βk−1⟩ and sk(x) = Y 

### PDF 第 3 页

This suggests a particularly convenient of α ∈F2m as an unsigned m-bit integer k such that ϕβ(k) = α. Using this encoding and the respective Cantor properties, we get 

### PDF 第 3 页

where k ≫i denotes the integer k shifted right by i bits. That is: evaluating si at α corresponds to computing the image under ϕβ of the bit-shifted integer k ≫i. This makes evaluating si extremely fast and convenient. Basis conversion (BasisCvt): Evaluation and interpolation of a polynomial f ∈F2\[x\]<n at n = 2ln points in F2m expressed in a Cantor basis is particularly efficient if f is represented in a particular basis of F2\[x\] called novelpoly. Each of its basis 

### PDF 第 3 页

We convert polynomials f(x) from the monomial basis to the novelpoly basis by splitting f(x) as f0(x) + si(x)f1(x), where si(x) is a vanishing polynomial with 2i < deg(f), and repeating recursively. Each division by si(x) is done with XOR operations, whose cost depends on the number of terms in si. To reduce this cost, we select only the vanishing polynomials s2i(x) = x22i +x, which have exactly two terms. This is achieved via variable substitution, expressing f as a power series in s2i(x). The result ensures both correctness and minimal XOR cost (see \[6, §2.4\] for more details). FFT-based operations: Given f(x) ∈F2m\[x\]<n converted to g(X) in the novelpoly basis, we can efficiently evaluate f at the set ˆΣ := α+Vℓn = {α+u | u ∈Vℓn} for α ∈F2m (where n = 2ℓn) using the FFTLCH algorithm \[6, §2.3.2, Alg. 1\]. The general idea of evaluating at all points of Vℓn is to divide the subspace in two sets, Vℓn−1 and Vℓn−1+βℓn−1 := {x+βℓn−1 : x ∈Vℓn−1}. The algorithm follows a classic divide-and-conquer ap- proach: we rewrite f(x) = g(X) = p0(X) + si(x) · p1(X), where si(x) = X2i(x) with 2i = 2ℓn−1, and p0, p1 are half- sized parts of g. We then apply the butterfly operation, defined as follows: 

### PDF 第 3 页

The algorithm proceeds recursively on the two half-sized poly- nomials by calling the FFTLCH function again, passing α as the input for h0(X) and α+βi for h1(X). The recursion continues until reaching the base case of size 1, where evaluation simply returns the constant coefficient of the polynomial. The inverse IFFTLCH algorithm recursively reconstructs the original polynomial from its evaluations using an inverse butterfly process: 

### PDF 第 3 页

The full procedure consists of ℓn layers, each comprising n/2 butterfly operations, enabling fast evaluation and interpolation over structured subspaces in F2m. New evaluation points: We can reduce the number of evalu- ation points using the Frobenius map ϕ2 over F2, defined by ϕ2(a) = a2 for a ∈F2m. This map satisfies the key property 

### PDF 第 3 页

The starting n evaluation points can be reduced to np = n/m using the Frobenius map and, as suggested in \[12\], by taking 

### PDF 第 3 页

where ℓnp = log(np) < m/2 and ℓnp + m/2 < m. Note that the cardinality of the evaluation set is #Σ = np = n/m. 

### PDF 第 4 页

(11) The overall process starts by converting the size-n polynomial f(x) into the novelpoly basis. Then, we encore the first ℓm layers of the size-n FFTLCH evaluation. After that, the remaining ℓnp layers are computed using a standard size-np FFTLCH evaluation over the reduced point set Σ. The last ℓm layers of the IFFTLCH are handled by the decode map corresponding to the inverse of the linear map. The overall Frobenius Additive FFT alternative method for binary polynomial multiplication is reported in Algorithm 1. 

### PDF 第 4 页

4 ( ˆf0, . . . , ˆfnp−1) ∈Fnp 2m ←FFTLCH((f′ 0, . . . , f′ np−1), Σ); 

### PDF 第 4 页

cryptographic applications, specifically for PQC schemes. On the other hand, \[8\] integrates an efficient FAFFT software implementation into BIKE (a post-quantum KEM passed over by NIST in favor of HQC). This solution, tailored for Intel Haswell and ARM Cortex-M4 processors, multiplies elements using the tower field construction, which gives better per- formance than the Cantor approach. The proposed solution also uses bit-sliced data representations, improves the en- code/decode phases, and provides assembly-based optimiza- tions for Cortex-M4. As far as we know, this paper is the first to propose implementing HQC based on the FAFFT technique. 

### PDF 第 4 页

A. FAFFT in Software We implemented the FAFFT in C, starting from existing state-of-the-art solutions \[7\], \[8\]. Our software is intended to provide a clean and portable baseline, so we did not use any SIMD instructions or assembly-level optimizations. We choose the basic working field 

### PDF 第 5 页

sets in Table II and the evaluation point sets of to Equation (9). We zero-padded polynomials to the next power-of-2 size (required by the FAFFT method). This allows us to use the same FAFFT internal parameters for HQC-192 and HQC-256. Compute evaluation points: We can significantly improve FAFFT performance by precomputing all si(α) constants, along with the evaluation points in Σ for the butterfly struc- tures in Equations (6) and (7). However, for HQC-192 and HQC-256, the number of required constants grows to 4096 32-bit values, imposing considerable storage overhead for the hardware-based approach. To address this issue, we exploit the so-called four Russians method \[15\]. The FAFFT uses fast evaluation of expressions sk(α) = βm/2+i + sk(γ) where 1 ≤i ≤q and γ ranges over all the points in Vq. Starting the original V12 = ⟨β0, . . . , β11⟩, where q = 12, we prepare four constant tables: T0 contains the Cantor basis values βm/2+1, . . . , βm/2+q, while T1, T2, and T3 contain all of the elements in 

### PDF 第 5 页

V4 = ⟨β0, . . . , β3⟩, ⟨β4, . . . , β7⟩, and ⟨β8, . . . , β11⟩, 

### PDF 第 5 页

using the γi as table indexes. Overall, this method requires storing 60 32-bit constants and it is fully compatible for HQC-128. 

### PDF 第 5 页

We integrated our FAFFT alternative in the official HQC software implementation (taken from the additional imple- mentation folder of the Round-4 submission package1). We benchmarked this across all HQC security levels on an embedded systems platform using the CV32E40P RISC-V- based processor \[16\] with an Instruction RAM of 256KB and a Data RAM of the same size. The System-on-Chip (SoC) also includes a JTAG module for accessing the mem- ory and the platform registers, and a UART module for serial communication. All components communicate via an OBI bus \[17\], an open-source interconnect standard for RISC-V systems. The SoC platform has been deployed on the Xilinx Kintex-7 FPGA from Diligent Genesys 2 board xc7k325t-2ffg900c \[18\]. Synthesis and Place&Route are performed using Xilinx Vivado 2019.1 \[19\]. The code was compiled using the riscv32-unknown-elf-gcc com- piler with the -O3 optimization flag. Since this is the first integration of FAFFT in HQC, we compare our approach solely with the HQC software reference implementation, which relies on a conventional dense-dense multiplication strategy. Table III reports cycle counts for key generation, encapsulation, and decapsulation. Our approach improves KEM performance over the baseline implementation by 3.52×, 4,98×, and 8,08× across the three HQC security 

### PDF 第 5 页

We profiled Algorithm 1, including PWM step for consis- tency. We observed that FFT-based operations take up about 79% of the total polynomial multiplication time, and therefore chose to accelerate these steps using a hardware approach. The FFT-based operations rely on the butterfly structures outlined in Equations 6 and 7. To accelerate them, we intro- duce the Carry-Free Butterfly (CFB) unit, shown in Figure 1. This is a configurable, pipelined hardware architecture with a 2-clock cycles latency, designed to perform the required FAFFT arithmetic operations in F232. Figure 2 presents the three specific butterfly configurations that are employed in the computation of the target operations. The Carry-Free Butterfly unit takes as input two polynomial coefficients and one constant value, and produces two output values. It is composed of a modular carryless multiplier and three carryless adders, implemented using XOR operations. For the multiplication, the hardware implementation includes modular reduction of the multiplier through the shift-and- add method, based on the chosen irreducible polynomial. To minimize hardware resources and improve performance, we employ the classical 2-way Karatsuba algorithm for scalar carryless multiplication. This allows us to multiply two 32- bit field elements using three 16-bit multipliers, which we implemented using a Schoolbook-based architecture. 

### PDF 第 6 页

To efficiently accelerate FAFFT-based polynomial multipli- cation in HQC, we leverage the Carry-Free Butterfly unit to perform the FFTLCH, PWM, and IFFTLCH operations within a dedicated hardware accelerator, ANDROMEDA, shown in Figure 3. Our proposal is currently the first proposal for hardware implementation of the FAFFT-based multiplication. ANDROMEDA performs operations in-place, i.e., the mem- ory addresses used to read coefficients are also used to write the corresponding results from the Carry-Free Butterfly units. Components: ANDROMEDA relies on four internal blocks: 

### PDF 第 6 页

• Butterfly element contains two Carry-Free Butter- fly units, CFB0 and CFB1, which work independently. They receive a unique control signal to properly configure them as in Figure 2. 

### PDF 第 6 页

• Memories store both input polynomials and constant values. The polynomial memories are split into two sets, BRAM0−3 and BRAM4−7, which accomodate the two polynomials for the targeted operations. 

### PDF 第 6 页

• Address generation calculates the memory in- dexes of the coefficients consumed by CFB0 and CFB1. Its Coeffs-indexes submodule stores index pairs. The bank-decoder then determines the corresponding 

### PDF 第 6 页

1 BRAM  

### PDF 第 6 页

3 BRAM  

### PDF 第 6 页

5 BRAM  

### PDF 第 6 页

7 BRAM  

### PDF 第 6 页

Fig. 3: ANDROMEDA hardware and its internal components 

### PDF 第 6 页

• Control unit orchestrate everything, sending control signals to the previous blocks and managing the different polynomial sizes for different HQC security levels. Memories and memory access: The use of two Carry-Free Butterfly units requires reading four polynomial coefficients simultaneously for processing. Since these coefficients are distributed across multiple BRAMs, an inefficient selection of coefficient pairs may lead to performance overhead due to potential memory address conflicts. To prevent this, we adopt the conflict-free memory addressing strategy described in \[20\], organizing the input polynomials according to this method. While this approach necessitates a more complex bank decoder, it significantly enhances performance by en- suring conflict-free memory accesses and eliminating data dependencies. The two input polynomials are stored in 8 Dual- Port BRAMs, split into two groups of four, one for each polynomial. Each BRAM has 1024 32-bit data words to handle the maximum polynomial size. Constants generation: We employ the Four Russian method, as explained in Section II-C, by distributing the required constant values across four separate ROMs, each containing 16 entries of 32-bit values. This approach enables the constants to be computed on-the-fly by reading the four necessary values in parallel and summing them. 

### PDF 第 6 页

We implemented Carry-Free Butterfly and ANDROMEDA using SystemVerilog Hardware Description Language (HDL). We simulated, synthetized and implemented them using Vi- vado 2019.1 design suite on a Xilinx FPGA Artix-7, embedded on a Zybo Z7-20 Diligent board xc7z020clg400-1 \[21\]. The critical path delay of ANDROMEDA, imposed by the Carry-Free Butterfly unit, is 8ns; this corresponds to the maximum frequency of 125MHz. Table IV presents the execution time (in clock cycles) of a single FAFFT polynomial multiplication, showing the 

### PDF 第 7 页

speedup factor between software-only and ANDROMEDA. The hardware-software co-design results exclude the data exchange overhead involved in offloading polynomials from the main memory to the hardware accelerator and vice versa. This overhead will be taken into account in Section V. The results across all HQC security levels, shown in Table IV, demonstrate that ANDROMEDA significantly accelerates the core FAFFT operations: FFTLCH, PWM, and IFFTLCH, achiev- ing speedups of 442×, 385×, and 441×, respectively. Al- though the remaining FAFFT steps—grouped under the Others category—remain unchanged and dominates the hardware- side total, the overall polynomial multiplication execution still benefits from a 4.30× improvement, confirming the impact of offloading the most expensive computations to hardware. 

### PDF 第 7 页

2×FFTLCH 5,122,527 11,520 445× 1×PWM 430,092 1,102 390× 1×IFFTLCH 2,559,224 5,760 444× Others 2,518,901 2,518,901 - Total 10,630,744 2,537,283 4.19× 

### PDF 第 7 页

2× FFTLCH 11,133,449 25,316 440× 1×PWM 860,172 2,258 381× 131072 1×IFFTLCH 5,562,637 12,658 439× Others 5,096,923 5,096,923 - Total 22,653,181 5,137,155 4.41× 

### PDF 第 7 页

Table V present the SoC hardware-resources utilization on the Kintex-7 FPGA. As the first-ever hardware implementation of the FAFFT-based multiplication method, our results set a new benchmark in the field. The Slice Equivalent Cost (SEC) metric \[22\] collects and weights various hardware resource costs in a single value. For our Kintex-7 FPGA platform, 

### PDF 第 7 页

SEC := ⌊LUT/4⌋+ ⌊FF/8⌋+ 200 · BRAM + 100 · DSP . 

### PDF 第 7 页

We integrated ANDROMEDA as a loosely-coupled accel- erator into the already-used RISC-V SoC platform illustrated in Figure 4. We repeated the Synthesis and Place&Route steps using Xilinx Vivado 2019.1, targeting the Kintex-7 FPGA. 

### PDF 第 7 页

Table VI compares the performance (and relative speed- up) of our ANDROMEDA integration against both the official HQC implementation and our software-only FAFFT-based alternative. For a fair comparison, the co-design was compiled using the riscv32-unknown-elf-gcc toolchain with - O3 optimization and executed on the FPGA platform. Table VI highlights the performance benefits of the proposed FAFFT-based approach across different HQC security levels. The integration of the ANDROMEDA accelerator significantly enhances performance, yielding KEM execution speedups of 9.64×, 13.87× and 19.22× over the original HQC implemen- tation, and providing an additional improvement of 2.74×, 2.79× and 2.38× over our FAFFT-based software variant. 

### PDF 第 8 页

\[1\] P. W. Shor, “Algorithms for quantum computation: Discrete logarithms and factoring,” in Proceedings of the 35th Annual Symposium on Foundations of Computer Science (FOCS), pp. 124–134, IEEE, 1994. \[2\] D. J. Bernstein, J. Buchmann, and E. Dahmen, “Introduction to post- quantum cryptography,” Post-Quantum Cryptography, pp. 1–14, 2009. \[3\] L. Chen, S. Jordan, Y.-K. Liu, D. Moody, and R. Peralta, “Report on post-quantum cryptography,” Tech. Rep. NISTIR 8105, National Institute of Standards and Technology (NIST), 2016. Accessed: 2024- 04-30. \[4\] C. Aguilar Melchor, N. Aragon, S. Bettaieb, L. Bidoux, O. Blazy, J. Bos, J.-C. Deneuville, A. Dion, P. Gaborit, J. Lacan, E. Persichetti, J.-M. Robert, P. V´eron, and G. Z´emor, “HQC (Hamming Quasi-Cyclic),” 2024. \[5\] G. Alagic et al., “(2025) status report on the fourth round of the nist post-quantum cryptography standardization process,” 2025. https://doi. org/10.6028/NIST.IR.8545. \[6\] M.-S. Chen, C.-M. Cheng, P.-C. Kuo, W.-D. Li, and B.-Y. Yang, “Faster multiplication for long binary polynomials,” arXiv preprint arXiv:1708.09746, 2017. \[7\] M.-S. Chen, C.-M. Cheng, P.-C. Kuo, W.-D. Li, and B.-Y. Yang, “Multiplying boolean polynomials with Frobenius partitions in additive Fast Fourier Transform,” arXiv preprint arXiv:1803.11301, 2018. \[8\] M.-S. Chen, T. Chou, and M. Krausz, “Optimizing BIKE for the Intel Haswell and ARM Cortex-M4,” IACR Transactions on Cryptographic Hardware and Embedded Systems, pp. 97–124, 2021. \[9\] D. Hofheinz, K. H¨ovelmanns, and E. Kiltz, “A modular analysis of the Fujisaki–Okamoto transformation,” in Theory of Cryptography Confer- ence, pp. 341–371, Springer, 2017. \[10\] S. Deshpande, C. Xu, M. Nawan, K. Nawaz, and J. Szefer, “Fast and efficient hardware implementation of HQC,” in International Conference on Selected Areas in Cryptography, pp. 297–321, Springer, 2023. \[11\] T. H. Cormen, C. E. Leiserson, R. L. Rivest, and C. Stein, Introduction to algorithms. MIT press, 2022. \[12\] W.-D. Li, M.-S. Chen, P.-C. Kuo, C.-M. Cheng, and B.-Y. Yang, “Frobenius additive Fast Fourier Transform,” in Proceedings of the 2018 ACM International Symposium on Symbolic and Algebraic Computation, pp. 263–270, 2018. \[13\] D. G. Cantor, “On arithmetical algorithms over finite fields,” Journal of Combinatorial Theory, Series A, vol. 50, no. 2, pp. 285–300, 1989. \[14\] S. Gao and T. Mateer, “Additive Fast Fourier Transforms over finite fields,” IEEE Transactions on Information Theory, vol. 56, no. 12, pp. 6265–6272, 2010. \[15\] V. Arlazov, Y. Dinitz, M. Kronrod, and I. Faradzhev, “On economical construction of the transitive closure of an oriented graph,” Dokl. Akad. Nauk SSR, vol. 194, pp. 487–488, 1970. \[16\] OpenHW Group, CV32E40 User Manual, 2024. Accessed: 2024-06-11. \[17\] OpenHW Group, Open Bus Interface Protocol, 2024. https://github.com/ openhwgroup/obi, Accessed: 2024-04-07. \[18\] I. Digilent, Genesys 2 FPGA Board Reference Manual. Digilent, 2017. https://digilent.com/reference/ media/reference/programmable-logic/ genesys-2/genesys2 rm.pdf. \[19\] I. Xilinx, Vivado Design Suite User Guide. Xilinx, 2019. https://www.xilinx.com/support/documentation-navigation/design-hubs/ dh0002-vivado-design-hub.html. \[20\] J. Mu et al., “Scalable and conflict-free NTT hardware accelerator design: Methodology, proof, and implementation,” IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems, vol. 42, no. 5, pp. 1504–1517, 2022. \[21\] I. Xilinx, XC7Z020-1CLG400C: Zynq-7000 All Programmable SoC, 2023. https://docs.xilinx.com/v/u/en-US/ds190-Zynq-7000-Overview. 

### PDF 第 8 页

\[22\] M. Li, J. Tian, X. Hu, and Z. Wang, “Reconfigurable and high- efficiency polynomial multiplication accelerator for Crystals-Kyber,” IEEE Transactions on Computer-Aided Design of Integrated Circuits and Systems, vol. 42, no. 8, pp. 2540–2551, 2022. 

