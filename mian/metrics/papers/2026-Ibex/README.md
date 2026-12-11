# A Hardware/Software Co-Optimization of HQC Using Tightly-Coupled Accelerators on a 32-bit Ibex Core

[PDF](../../../2026/2026-Ibex.pdf) · SHA-256 6faf589a2d613e64b2d55f9b300e24215bd1a1fc921899bf07b2bfd62551be67

共 8 个表格区域、56 行、202 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2026-Ibex-P001-F01 · PDF 第 1 页 · Table I

TABLE I

[原表](2026-Ibex-P001-F01.png) · 提取方式 pdf_text

| 行号 | YoungBeom Kim∗ RUNNING TIME SECURITY LEVEL 1 ON LEVEL -O3 ON IBEX | TABLE COMPARISON BETWEEN IBEX CORE CONFIGURED WITH KeyGen (cc) | I ML-KEM (COMPILED WITH M A X P E R F. cc: Encaps (cc) | AND HQC FOR OPTIMIZATION CLOCK CYCLE) Decaps (cc) |
| --- | --- | --- | --- | --- |
| 2026-Ibex-P001-F01-R001 | HQC1 (Ibex) | 47,761,436 | 95,293,337 | 14,4408,626 |
| 2026-Ibex-P001-F01-R002 | ML-KEM 1 (Ibex) | 1,016,171 | 1,127,706 | 1,325,329 |

## 2026-Ibex-P001-T01 · PDF 第 1 页 · Table II

TABLE II

[原表](2026-Ibex-P001-T01.png) · 提取方式 pdf_text

| 行号 | RUNNING TIME SECURITY LEVEL 1 ON LEVEL -O3 ON IBEX | TABLE COMPARISON BETWEEN IBEX CORE CONFIGURED WITH KeyGen (cc) | I ML-KEM (COMPILED WITH M A X P E R F. cc: Encaps (cc) | AND HQC FOR OPTIMIZATION CLOCK CYCLE) Decaps (cc) |
| --- | --- | --- | --- | --- |
| 2026-Ibex-P001-T01-R001 | HQC1 (Ibex) | 47,761,436 | 95,293,337 | 14,4408,626 |
| 2026-Ibex-P001-T01-R002 | ML-KEM 1 (Ibex) | 1,016,171 | 1,127,706 | 1,325,329 |

## 2026-Ibex-P001-T02 · PDF 第 1 页 · Table II

TABLE II

[原表](2026-Ibex-P001-T02.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| 2026-Ibex-P001-T02-R001 | ML-KEM 1 (Ibex) | 1,016,171 |  | 1,127,706 | 1,325,329 |
| 2026-Ibex-P001-T02-R002 | Poly Mul 46,430,152 | 97.21% | 92,860,298 97.45% | 139,290,450 | 96.46% |
| 2026-Ibex-P001-T02-R003 | Sampling 1,261,041 | 2.64% | 1,779,581 | 1.87% | 2,165,924 1.5% |
| 2026-Ibex-P001-T02-R004 | Encode | - | 95,292 | 0.10% | 95,292 0.07% |
| 2026-Ibex-P001-T02-R005 | Decode | - |  | - 1,289,817 | 0.89% |
| 2026-Ibex-P001-T02-R006 | Total | 47,761,436 | 95,293,337 |  | 144,408,626 |

## 2026-Ibex-P003-T01 · PDF 第 3 页 · Table III

TABLE III

[原表](2026-Ibex-P003-T01.png) · 提取方式 pdf_text

| 行号 | PERFORMANCE (PARENTHESES Function | TABLE IMPROVEMENT DENOTE THE GF_MUL IS EXECUTED SW (cc) | III WITH PROPOSED ACCELERATORS EXECUTION TIME AND SPEEDUP WHEN FOUR TIMES) ISE-based (cc) Improvements |
| --- | --- | --- | --- |
| 2026-Ibex-P003-T01-R001 | MULT_64 | 2,444 | 31 ×78.84 |
| 2026-Ibex-P003-T01-R002 | GF_MUL | 179 (716) | 24 (24) ×7.46 (×29.83) |
| 2026-Ibex-P003-T01-R003 | Keccak-f | 25,447 | 245 ×103.87 |

## 2026-Ibex-P003-T02 · PDF 第 3 页 · Table III

TABLE III

[原表](2026-Ibex-P003-T02.png) · 提取方式 pdf_text

| 行号 | GF_MUL Keccak-f | 179 (716) 25,447 HQC-128 | 列3 | 24 (24) 245 143742 | ×7.46 148245 | (×29.83) ×103.87 | 列7 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-Ibex-P003-T02-R001 | 93 | 47 | 24 | 12 | 6 | 3 | 2 |
| 2026-Ibex-P003-T02-R002 | 187 | 94 | 47 | 24 12 | 6 | 3 | 2 |

## 2026-Ibex-P004-T01 · PDF 第 4 页 · Table IV

TABLE IV

[原表](2026-Ibex-P004-T01.png) · 提取方式 pdf_text

| 行号 | RESOURCE CARRYLESS Components | UTILIZATION MULTIPLIER, LUTs | TABLE IV ON ARTIX-7 FPGA ISE K: KECCAK Regs | (ISE M: UNIFIED ACCELERATOR.) DSPs | BRAM |
| --- | --- | --- | --- | --- | --- |
| 2026-Ibex-P004-T01-R001 | Ibex† | 7,014 | 6,200 | 10 | 32 |
| 2026-Ibex-P004-T01-R002 | Ibex†+M | 7,700 (+9.8%) | 6,326 (+2.1%) | 10 | 32 |
| 2026-Ibex-P004-T01-R003 | Ibex†+M+K | 11,564 (+64.9%) | 8,083 (+30.4%) | 10 | 32 |
| 2026-Ibex-P004-T01-R004 | Ibex‡ | 12,780 (+82.2%) | 6,882 (+11%) | 10 | 32 |

## 2026-Ibex-P004-T02 · PDF 第 4 页 · Table V

Table V summarizes the speedups of our HW/SW co-

[原表](2026-Ibex-P004-T02.png) · 提取方式 pdf_text

| 行号 | EXECUTION TIME OF THIS WORKS IS UNIFIED CARRYLESS Version Level | TABLE (KCYCLES) AND MEASURED RELATIVE MULTIPLIER, KeyGen | V PERFORMANCE TO THE HQC ISE K: KECCAK Encaps | GAIN (THE SPEEDUP BASELINE. ISE M: ACCELERATOR) Decaps |
| --- | --- | --- | --- | --- |
| 2026-Ibex-P004-T02-R001 | HQC-128 | 47,761.4 | 95,293.3 | 144,408.6 |
| 2026-Ibex-P004-T02-R002 | HQC-192 | 144,247.3 | 288,153.0 | 434,200.3 |
| 2026-Ibex-P004-T02-R003 | HQC-256 | 349,089.3 | 697,532.4 | 1,050,061.7 |
| 2026-Ibex-P004-T02-R004 | HQC-128 | 19,412.5 \[×2.46\] | 38,600.4 \[×2.47\] | 59,367.0 \[×2.43\] |
| 2026-Ibex-P004-T02-R005 | HQC-192 | 59,210.4 \[×2.44\] | 118,079.2 \[×2.44\] | 179,089.6 \[×2.42\] |
| 2026-Ibex-P004-T02-R006 | HQC-256 | 136,028.9 \[×2.57\] | 271,412.0 \[×2.57\] | 410,800.7 \[×2.56\] |
| 2026-Ibex-P004-T02-R007 | This work HQC-128 | 2,397.3 \[×19.92\] | 4,542.3 \[×20.98\] | 8,074.7 \[×17.88\] |
| 2026-Ibex-P004-T02-R008 | (SW: KA, HQC-192 | 6,390.6 \[×22.57\] | 12,370.1 \[×23.29\] | 20,161.4 \[×21.54\] |
| 2026-Ibex-P004-T02-R009 | ISE: native M) HQC-256 | 13,639.2 \[×25.59\] | 26,407.4 \[×26.41\] | 42,608.1 \[×24.64\] |
| 2026-Ibex-P004-T02-R010 | This work HQC-128 | 2,285.2 \[×20.90\] | 4,291.8 \[×22.20\] | 7,715.9 \[×18.72\] |
| 2026-Ibex-P004-T02-R011 | (SW: KA, HQC-192 | 6,042.1 \[×23.87\] | 11,617.5 \[×24.80\] | 19,089.8 \[×22.75\] |
| 2026-Ibex-P004-T02-R012 | ISE: M) HQC-256 | 12,491.8 \[×27.95\] | 24,044.6 \[×29.01\] | 39,068.1 \[×26.88\] |
| 2026-Ibex-P004-T02-R013 | This work HQC-128 | 1,679.1 \[×28.44\] | 3,232.1 \[×29.48\] | 5,774.2 \[×25.01\] |
| 2026-Ibex-P004-T02-R014 | (SW: KA, HQC-192 | 5,011.2 \[×28.78\] | 9,604.0 \[×30.00\] | 15,312.2 \[×28.36\] |
| 2026-Ibex-P004-T02-R015 | ISE: M, K) HQC-256 | 10,925.3 \[×31.95\] | 20,940.5 \[×33.31\] | 33,191.8 \[×31.64\] |
| 2026-Ibex-P004-T02-R016 | This work HQC-128 | 1,782.4 \[×26.80\] | 3,278.9 \[×29.06\] | 5,785.1 \[×24.96\] |
| 2026-Ibex-P004-T02-R017 | (SW: TC+KA, HQC-192 | 4,455.6 \[×32.37\] | 8,402.6 \[×34.29\] | 13,776.9 \[×31.52\] |
| 2026-Ibex-P004-T02-R018 | ISE: M) HQC-256 | 8,832.5 \[×39.52\] | 16,655.3 \[×41.88\] | 26,772.2 \[×39.22\] |
| 2026-Ibex-P004-T02-R019 | This work HQC-128 | 1,144.2 \[×40.58\] | 2,153.5 \[×42.94\] | 3,746.5 \[×37.56\] |
| 2026-Ibex-P004-T02-R020 | (SW: TC+KA, HQC-192 | 3,309.5 \[×42.33\] | 6,192.1 \[×45.10\] | 9,687.1 \[×43.50\] |
| 2026-Ibex-P004-T02-R021 | ISE: M, K) HQC-256 | 6,979.5 \[×48.21\] | 13,028.7 \[×51.47\] | 20,086.9 \[×50.31\] |

## 2026-Ibex-P005-T01 · PDF 第 5 页 · Table VI

TABLE VI

[原表](2026-Ibex-P005-T01.png) · 提取方式 pdf_text

| 行号 | TABLE VI RESOURCES, speedup/eSlice Version LUT/FF/BRAM | COMPARISON FOR speedup eSlice | HQC-128 \[×\] \[speedup/eSlice\] | (K/E/D) |
| --- | --- | --- | --- | --- |
| 2026-Ibex-P005-T01-R001 |  | 16.95 / | 16.37 | / 15.70 |
| 2026-Ibex-P005-T01-R002 | \[12\] (SW: KA, ISE: M) 3464/3168/0 | 866 |  |  |
| 2026-Ibex-P005-T01-R003 |  | 21.24 / | 21.15 | / 18.80 |
| 2026-Ibex-P005-T01-R004 | \[12\] (SW: KA, ISE: M, K) 8894/3710/0 | 2224 |  |  |
| 2026-Ibex-P005-T01-R005 |  | 23.60 | / 24.5 / | 21.70 |
| 2026-Ibex-P005-T01-R006 | \[16\] (SW: KA, ISE: M, K) 1535/466/0 | 383.75 |  |  |
| 2026-Ibex-P005-T01-R007 |  | 19.92 | / 20.98 | / 17.88 |
| 2026-Ibex-P005-T01-R008 | This work (SW: KA, ISE: native M) 5766/682/0 | 1441.5 |  |  |
| 2026-Ibex-P005-T01-R009 |  | 20.90 | / 22.20 | / 18.72 |
| 2026-Ibex-P005-T01-R010 | This work (SW: KA, ISE: M) 686/126/0 | 171.5 |  |  |
| 2026-Ibex-P005-T01-R011 |  | 28.44 / | 29.48 | / 25.01 |
| 2026-Ibex-P005-T01-R012 | This work (SW: KA, ISE: M, K) 4550/1757/0 | 1137.5 |  |  |
| 2026-Ibex-P005-T01-R013 |  | 10.89 | / 11.77 | / 10.26 |
| 2026-Ibex-P005-T01-R014 | This work (SW: TC+KA, ISE: M) 686/126/0 | 171.5 |  |  |
| 2026-Ibex-P005-T01-R015 |  | 16.49 / | 17.39 | / 15.44 |
| 2026-Ibex-P005-T01-R016 | This work (SW: TC+KA, ISE: M, K) 4550/1757/0 | 1137.5 |  |  |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—We present Hardware/Software co-optimization of Hamming Quasi-Cyclic (HQC) enabled by tightly coupled ac- celerators implemented on a 32-bit Ibex RISC-V core. On the hardware side, we propose a unified multiplier capable of effi- ciently performing carryless multiplication for both polynomial multiplication over F2\[X\]/(Xn −1) and multiplication over F28. We also design a Keccak permutation accelerator to support efficient randomness sampling. On the software side, we identify the optimal combination of Toom–Cook and Karatsuba methods for efficient polynomial multiplication on the Ibex core and enhance its performance by minimizing the number of memory accesses during its execution. With our co-optimization strategies, our HQC implementation achieves a performance improvement of several tens of times over the reference implementation. 

### PDF 第 1 页

I. INTRODUCTION H Amming Quasi-Cyclic (HQC) is a recently NIST- selected standard key encapsulation mechanism (KEM) \[1\]–\[3\]. Unlike ML-KEM \[4\], which is based on the Learning With Errors problem and was standardized earlier, HQC is code-based and is expected to complement ML-KEM from a crypto-agility perspective \[5\]. However, HQC is slower than ML-KEM on typical PCs because it relies heavily on large- degree polynomial multiplication (PM) over F2\[X\]/(Xn−1)1. This gap becomes even larger on embedded devices, as Table I shows that HQC is roughly ×47.00–108.96 slower than ML- KEM, hindering HQC deployment in many Internet-of-Things (IoT) applications. This widening disparity stems from the fact that typical PCs provide carryless multiplication instructions whereas embedded processors usually lack such support 2. RISC-V is an open instruction set architecture that enables application-specific customization via custom instruction ex- tensions, making it attractive for IoT platforms. Several studies have proposed custom instructions to accelerate PQC work- loads on RISC-V \[7\]–\[12\]. However, most prior work \[7\]–\[11\] has focused on lattice-based schemes, including ML-KEM \[4\] and ML-DSA \[13\]. Recently, A. Dolmeta et al. \[12\] proposed the first tightly coupled accelerators targeting large-degree PM, F28 arithmetic, and the Keccak permutation, integrated via the CV-X-IF \[14\] interface on the CV32E40PX RISC- V core \[15\]. As follow-up work, they also presented tightly coupled unified accelerators for both HQC and ML-KEM on the same CV32E40PX core \[16\]. Although their approach 

### PDF 第 1 页

This research was supported by Basic Science Research Program through the National Research Foundation of Korea (NRF) funded by the Ministry of Education (No. RS-2025-25411243,100%). Seog Chung Seo and YoungBeom Kim are with the Department of Cyber Security, Kookmin University, Seoul 02707, Republic of Korea (e-mail: scseo, darania@kookmin.ac.kr). (Corre- sponding author: YoungBeom Kim.) 1According to \[2\], HQC is about 4.4–11.9× slower than ML-KEM on a typical PC. 2Some RISC-V cores, including Ibex, provide carryless multiplication instructions, but enabling them via advanced synthesis configurations can significantly increase hardware resource usage \[6\]. 

### PDF 第 1 页

TABLE I RUNNING TIME COMPARISON BETWEEN ML-KEM AND HQC FOR SECURITY LEVEL 1 ON IBEX CORE (COMPILED WITH OPTIMIZATION LEVEL -O3 ON IBEX CONFIGURED WITH M A X P E R F. cc: CLOCK CYCLE) 

### PDF 第 1 页

achieves ×17–×21 speedups in \[12\] and ×21–×34 in \[16\] over the HQC reference implementation, it considers only the Karatsuba-based PM in the reference software and largely applies the proposed custom instructions in a straightforward manner. Moreover, in their work, the multiplier for PM and the multiplier for F28 arithmetic are implemented as separate units, and thus the hardware resource usage is not optimized. In this paper, we present a highly optimized HQC imple- mentation on a 32-bit Ibex core via HW/SW co-optimization. On the HW side, we propose (i) a unified carryless multiplier supporting both PM over F2\[X\]/(Xn −1) and multiplication over F28, and (ii) a Keccak permutation accelerator to speed up randomness sampling. On the SW side, we apply the optimal combination of Toom–Cook and Karatsuba methods for efficient PM and enhance its performance by minimizing the number of memory accesses during its execution. With only the carryless multiplier, we achieve speedups of ×26.80– ×39.52 (KeyGen), ×29.06–×41.88 (Encaps), and ×24.96– ×39.22 (Decaps) over the HQC reference, with 686 LUTs and 126 FFs overhead. With both accelerators, speedups increase to ×40.58–×48.21, ×42.94–×51.47, and ×37.56–×50.31, at an additional cost of 4,550 LUTs and 1,757 FFs. 

### PDF 第 1 页

II. BACKGROUND A. Hamming Quasi-Cyclic (HQC) HQC is a NIST-selected KEM and its security is based on the hardness of syndrome decoding over linear quasi-cyclic codes \[1\]. The KEM version of HQC consists of KeyGen, Encaps, and Decaps and it operates over R = F2\[X\]/(Xn−1) where n = 17, 669, 35, 851, and 57, 637, for security level 1, 3, and 5, respectively. 1) Profiling of HQC: To find performance bottlenecks, we conducted a profiling of the latest official HQC-128 reference from \[17\] on the Ibex-core. From the table II, we find that PM accounts for the majority of HQC’s execution time. Sampling 

### PDF 第 2 页

accounts for the second-largest portion and internally invokes a number of Keccak-related functions \[18\]. The next are encoding and decoding, which internally perform a number of multiplications over F28. Thus, we aim at optimizing the performance of PM, Keccak permutation, and multiplication over F28 with our custom instruction sets. 2) Polynomial Multiplication (PM): The core operation of HQC is the PM over R = F2\[X\]/(Xn −1). Since multiplication over F2\[X\] does not involve carry propagation, it is called carryless multiplication. The basic method to compute a PM over F2\[X\] is the schoolbook method: it scans the multiplier bits and conditionally XORs the multiplicand into the accumulator only when the scanned bit is 1. The complexity of schoolbook multiplication is O(n2). Karatsuba Algorithm (KA): KA is a divide-and-conquer method that reduces the number of multiplications using additional additions \[19\]. Karatsuba 2-way (KA2) replaces four degree-n/2 multiplications with three, at the cost of extra ad- ditions, and can be applied recursively until a threshold where schoolbook becomes faster (This threshold marks the point at which the overhead incurred by applying KA recursively outweighs the performance gains it provides). Its asymptotic complexity is O(n1.585). Toom–Cook Algorithm (TC): TC generalizes KA by splitting operands into k parts and performing evaluation, pointwise multiplication, and interpolation, trading multiplications for more additions and constant multiplications \[19\]. As k in- creases, the number of multiplications can be further reduced; however, the numbers of additions and constant multiplications increase, and thus Toom-Cook 3-way (TC3) or Toom-Cook 4- way (TC4) is commonly used. While recursive TC3 yields O(n1.46), it is typically combined with KA; e.g., applying TC3 once reduces nine degree-n/3 multiplications to five, after which KA is applied to the sub-multiplications. The official HQC implementation provides two variants: the C-based ref using recursive KA and x86/64 using TC3+KA with Advanced Vector eXtensions 2 (AVX2) and carryless multiplication instruction (PCLMULQDQ). Since x86_64 can- not run on the Ibex core, we use ref as our software baseline. 

### PDF 第 2 页

HQC uses several hash functions—SHAKE256, SHA3-256, and SHA3-512—to expand random seeds and to sample ran- dom vectors. Keccak permutation (Keccak-f1600) dominates the cost of these hash functions: it applies 24 rounds of six steps (pre-θ, θ, π, ρ, χ, and ι) to a 1600-bit internal state \[18\]. 

### PDF 第 2 页

Ibex is an open-source 32-bit RISC-V core developed by lowRISC, featuring a configurable 2-stage (small) or 3-stage (maxperf) pipeline \[20\]. Designed for low power and area, it is well suited to IoT devices. Since ARM Cortex-M4, a common PQC benchmarking platform, is a 32-bit MCU with a 3-stage pipeline, we use Ibex in the maxperf configuration as our target. Ibex also provides 32 general-purpose regis- ters (R0–R31), which we exploit for software optimization. 

### PDF 第 2 页

Fig. 1 shows the overall structure of the proposed HW accelerators: a Karatsuba-based carryless multiplier and a Keccak permutation accelerator. 

### PDF 第 2 页

1) Karatsuba-based 64-bit by 64-bit Carryless Multiplier: HQC represents polynomials as 64-bit words, but the Ibex R- type instruction format provides only two 32-bit inputs and one 32-bit output (i.e., a single 32-bit result per instruction) \[7\], \[12\], \[20\]. Therefore, a 64-bit × 64-bit carryless multiplication cannot output the full 128-bit product in one step and requires at least four instructions. To this end, we adopt a 2-way Karatsuba-based carryless multiplier, similar to \[12\], that com- pletes a 64-bit by 64-bit carryless multiplication in four custom instructions (Karat1–Karat4). The design combines a 32- bit by 32-bit combinational multiplier with 128-bit internal sequential registers to buffer partial results across instructions. For R ←A·B, where R = (R3||R2||R1||R0), A = (A1||A0), and B = (B1||B0) (Ai, Bi, and Ri are all 32-bit registers), we execute Karat1(R0, A0, B0), Karat2(R3, A1, B1), Karat3(R1, A0, B0), and Karat4(R2, x, x) in order. Karat1 and Karat2 compute A0B0 and A1B1, respectively, exposing only the lower (resp. upper) one 32-bit word to the register file and buffering the remaining 32-bit internally. Karat3 uses the previously supplied (A1, B1) to form the Karatsuba cross term via XOR with (A0, B0), returns the lower 32-bit, and stores the upper 32-bit internally. Finally, Karat4 outputs this stored upper 32-bit word. 2) Unified Carryless Multiplier: Unlike the work in \[12\], which designs schoolbook-based 32-bit by 32-bit carryless multiplier and a F28 multiplier as separate units, we present a unified carryless multiplier that can compute either a 32-bit by 32-bit carryless multiplication or four multiplications over F28. To integrate these two modes, we derive a unified hardware datapath based on 8-bit carryless multiplication. A 32-bit by 32-bit carryless multiplication is computed with nine 8-bit by 8-bit carryless multiplication (CLMUL). The 32-bit operands A and B are split into 16-bit halves (ai, bi) and further into 8-bit bytes (ai, bi): A = (a1∥a0) = (a3∥a2∥a1∥a0) and 

### PDF 第 3 页

Each 16-bit multiplication (Tk) is again decomposed into 8-bit operations using a second layer of Karatsuba. The terms T0 and T2 are expanded as: 

### PDF 第 3 页

where the auxiliary 8-bit terms and products are defined as: 

### PDF 第 3 页

The proposed unified multiplier requires nine 8-bit by 8- bit carryless multiplication units CLMUL; among them, four CLMUL units (blue-colored a0 ·b0 and a1 ·b1 in T0, and a2 ·b2 and a3 · b3 in T2) are reused to compute four simultaneous multiplications over F28. The detailed structure is given in Fig. 2. In the figure, Recons is the Karatsuba reconstruction unit and Red is the reduction unit which reduces the result of multiplication in F28. Since the irreducible polynomial used in F28 is f(X) = X8 + X4 + X3 + X2 + 1, we optimize its hardware logic by using its special structure. In the case of 64-bit by 64-bit carryless multiplications (e.g., Karat1/2/3), the unified multiplier outputs a 64-bit result. For multiplications over F28, the operands a0–a3 and b0–b3 are first loaded into the multiplier via the PACK instruction in Fig. 1. The multiplier then computes the four products a0b0, a1b1, a2b2, and a3b3, reduces them using the Red unit, and packs the reduced results into a single 32-bit return value. 3) Keccak Operation: Since the Keccak permutation op- erates on a 1600-bit state, it cannot be kept in 32×32- bit registers in the Ibex core. Therefore, our accelera- tor offers dedicated 1600-bit state registers. As shown in 

### PDF 第 3 页

Cycles (×106) 

### PDF 第 3 页

Fig. 3. Computation time as a function of the Karatsuba threshold. The red and blue circles denote the optimal and sub-optimal thresholds, respectively. 

### PDF 第 3 页

Fig. 1, its finite state machine consists of four states (KEC- CAK IDLE, KECCAK LOAD, KECCAK PERM, and KEC- CAK STORE) each corresponding to a dedicated instruction. KECCAK_IDLE resets the internal state. The input is then loaded by issuing KECCAK_LOAD 25 times, where each invocation transfers 64-bit (two 32-bit source registers) into the state registers. The 24-round permutation is executed by invoking KECCAK_PERM 24 times (one round per instruction), and the final 1600-bit state is exported back to the register file via 50 KECCAK_STORE instructions. Table III compares the (64-bit by 64-bit carryless multi- plication (MULT_64), F28 multiplication (GF_MUL), and the Keccak permutation) through the proposed accelerators with baseline C implementations and reports substantial speedups. The latency of GF_MUL includes both the 8-bit by 8-bit carryless multiplication and the F28 reduction. 

### PDF 第 3 页

From a SW perspective, we apply a hybrid of TC3 and KA2 to the ref version of HQC 3, which originally relied solely on KA for computing PM. Furthermore, we accelerate PM using the proposed carryless multiplication instruction by minimizing memory-access operations. 1) Finding an Optimal Threshold in Karatsuba: To op- timize PM, we apply TC3 at the top level and then apply recursive KA2 in the subsequent levels. To achieve optimal performance with recursive KA2, it is necessary to identify a threshold at which the recursion should stop and switch to the schoolbook method. For HQC-128/192/256, n = 17, 669, 

### PDF 第 3 页

3Actually, we evaluated the performance of the HQC implementation after applying the TC3 + KA2 and the TC4 + KA2 combinations, respectively, and confirmed that the former achieves better performance on the Ibex core. 

### PDF 第 4 页

35, 851, and 57, 637, corresponding to 277, 561, and 901 64- bit words. With TC3, this leads to five KA applications on sub-polynomials of 93, 187, and 301 words, respectively. We determine the optimal KA threshold by measuring execution time while sweeping the threshold (using the ISE-based 64- bit by 64-bit carryless multiplication with our proposed ac- celerator). Fig. 3 shows how the execution time varies as the threshold value is changed. Although using thresholds of 6, 6, and 5 in KA for HQC-128, HQC-192, and HQC-256 is slightly slower than using 12, 12, and 10, we adopt these values as the thresholds in our implementation. The rationale is that they enable a memory-access–optimized design, allowing us to minimize load/store operations by keeping operands and intermediate values in registers as much as possible. 

### PDF 第 4 页

2) Memory-access Minimization Strategy for PM: In the previous section, we selected KA thresholds of 6, 6, and 5 for HQC-128, HQC-192, and HQC-256, respectively, al- though they are not optimal. These thresholds, however, enable a highly efficient schoolbook multiplication by minimizing memory accesses, yielding better overall performance. For 5- or 6-word (64-bit) polynomial products, we propose a product- scanning (PS)–based carryless multiplication method (Fig. 4) \[21\]. Both input polynomials are first fully loaded into the Ibex general-purpose registers, after which 64-bit by 64-bit carryless multiplications are executed column-wise from left to right, and within each column from top to bottom. 

### PDF 第 4 页

To accumulate partial products efficiently, we propose a rotating-accumulator scheme that requires only four registers, rather than the n accumulators typically used in naive imple- mentations. After completing the i-th column, the lower two accumulators are written to C\[i\] and then rotated to serve as the upper accumulators for the (i+1)-th column (Right side in Fig. 4 shows the example for first two columns); this procedure repeats until the final column is processed. Overall, our method fits within 30 registers (12 for the multiplicand, 12 for the multiplier, 4 for the accumulators, and 2 for temporaries), so memory accesses occur only when loading operands and storing the per-column outputs. Consequently, the number of memory-access operations is reduced from 120 (resp. 85) in the conventional PS approach to 46 (resp. 38) for 6-word (resp. 5-word) multiplication \[21\]. As a result, KA with threshold 6 (security levels 1 and 3) and threshold 5 (security level 5) consumes 91,449, 288,214, and 783,935 cycles, providing performance improvements of 38.3%, 37.3%, and 25.6% over KA with the optimal threshold shown in Fig. 3. 

### PDF 第 4 页

Table IV summarizes the area overhead of the proposed accelerators synthesized using Xilinx Vivado v2022.02 with xc7a35tcg324-1. The carryless multiplier adds 686 LUTs (Look-Up Tables) and 126 FFs (Flip-Flops), increasing LUT and FF utilization by 9.8% and 2.1% over the baseline, respec- tively. Integrating both the carryless multiplier and the Keccak accelerator increases the overhead to 4,550 LUTs and 1,757 FFs, corresponding to 64.9% and 30.4% increases. The higher cost is mainly due to the complexity of the Keccak permutation and its 1600-bit internal state. Ibex core synthesized with maxperf-pmp-bmbalanced option (denoted as Ibex‡) provides several bit-manipulation instructions \[6\] including native carryless multiplication instructions such as clmul, clmulh, and clmulr 4 with the increase of the hardware resources compared to the maxperf which is our baseline hardware option. 

### PDF 第 5 页

×2.4 over the baseline. On the HW side, we evaluate two accelerator configurations: (i) the proposed carryless multiplier only and (ii) both the carryless multiplier and the Keccak accelerator. For PM, we consider two algorithmic variants: KA-only and TC+KA. With both accelerators, the KA-only im- plementation achieves speedups of ×28.44–×31.95, ×29.48– ×33.31, and ×25.01–×31.64 for KeyGen, Encaps, and De- caps, respectively. The best results are obtained by combin- ing TC+KA with both accelerators, reaching ×40.58–×48.21, ×42.94–×51.47, and ×37.56–×50.31 speedups. Moreover, this substantially narrows the performance gap between HQC and ML-KEM (Table I) from ×47/×84.5/×108.96 to ×1.13/×1.91/×2.83 for KeyGen/Encaps/Decaps, respectively, making HQC practical for real embedded deployments from a crypto-agility perspective. The HQC software using the maxperf-pmp-bmbalanced configuration can substan- tially improve performance over the baseline; however, we confirm that the HQC software leveraging the proposed unified multiplier, which is the core contribution of this paper, still achieves higher performance. 

### PDF 第 5 页

Table VI compares our HQC implementations against the latest HQC designs with tightly coupled accelerators \[12\], \[16\]. Because a direct comparison is challenging due to differences in the target core, synthesis toolchain, and the poly- nomial multiplication strategy, we report speedup/eSlices—the achieved speedup normalized by the hardware cost in eS- lices5—to provide a fairer comparison. Since \[12\] and \[16\] uses KA-based PM, we evaluate two software variants of our implementation: KA-only and a TC+KA hybrid. To enable a clear comparison of hardware efficiency, the speedups reported in Table VI are measured against HQC SW using the same PM method. Namely, speedups for the last two rows in Table VI are computed based on the performance of HQC SW with TC+KA presented in the third row in Table V as a baseline. This is why the speedups between Table V and Table VI are different when TC+KA is used. For the same accelerator configuration, our design consistently achieves higher speedup/eSlices than \[12\] and \[16\]. This demonstrates the efficiency of the proposed unified carryless multiplier. 

### PDF 第 5 页

5eSlices is computed as max{ LUT 

### PDF 第 5 页

4 + BRAM × 128, F F 

### PDF 第 5 页

\[1\] N. A. e. a. Philippe Gaborit, Carlos Aguilar-Melchor, “Hamming quasi- cyclic (hqc).” https://pqc-hqc.org/. \[2\] N. I. of Standards and Technology, “Nist ir 8545 : Status report on the fourth round of the nist post-quantum cryptography standardization process,” tech. rep., NIST, 2025. \[3\] J. Xie, W. Zhao, H. Lee, D. B. Roy, and X. Zhang, “Hardware circuits and systems design for post-quantum cryptography - A tutorial brief,” IEEE Trans. Circuits Syst. II Express Briefs, vol. 71, no. 3, pp. 1670– 1676, 2024. \[4\] National Institute of Standards and Technology (NIST), “FIPS 203: Module-lattice-based key-encapsulation mechanism standard,” Tech. Rep. 203, NIST, 2024. \[5\] D. C. D. M. A. R. M. S. W. N. R. H. Elaine Barker, Lily Chen and S. Turner, “Considerations for achieving cryptographic agility: Strategies and practices (draft). technical report, us department of commerce,” tech. rep., NIST, 2025. \[6\] RISC-V International, “B Extension for Bit Manipulation.” https://docs. riscv.org/reference/isa/unpriv/b-st-ext.html. \[7\] T. Fritzmann, G. Sigl, and J. Sep´ulveda, “RISQ-V: tightly coupled RISC- V accelerators for post-quantum cryptography,” IACR Trans. Cryptogr. Hardw. Embed. Syst., vol. 2020, no. 4, pp. 239–280, 2020. \[8\] P. Nannipieri, S. D. Matteo, L. Zulberti, F. Albicocchi, S. Saponara, and L. Fanucci, “A RISC-V post quantum cryptography instruction set extension for number theoretic transform to speed-up CRYSTALS algorithms,” IEEE Access, vol. 9, pp. 150798–150808, 2021. \[9\] K. Miteloudi, J. W. Bos, O. Bronchain, B. Fay, and J. Renes, “PQ.V.ALU.E: post-quantum RISC-V custom ALU extensions on dilithium and kyber,” IACR Cryptol. ePrint Arch., p. 1505, 2023. \[10\] Z. Ye, R. Song, H. Zhang, D. Chen, R. C. Cheung, and K. Huang, “A highly-efficient lattice-based post-quantum cryptography processor for iot applications,” IACR Trans. Cryptogr. Hardw. Embed. Syst., vol. 2024, no. 2, pp. 130–153, 2024. \[11\] J. Zhang, J. Lu, A. Li, M. Wang, X. Li, T. Huang, L. Chen, and D. Liu, “Super-k: A superscalar CRYSTALS-KYBER processor based on efficient arithmetic array,” IEEE Trans. Circuits Syst. II Express Briefs, vol. 71, no. 9, pp. 4286–4290, 2024. \[12\] A. Dolmeta, S. D. Matteo, E. Valea, M. Carmona, A. Loiseau, M. Mar- tina, and G. Masera, “TYRCA: A RISC-V tightly-coupled accelerator for code-based cryptography,” in Design, Automation & Test in Europe Conference, DATE 2025, pp. 1–7, 2025. \[13\] National Institute of Standards and Technology (NIST), “FIPS 204: Module-lattice-based digital signature standard,” Tech. Rep. 204, 2024. \[14\] OpenHW Group, “Core-V eXtension interface (CV-X-IF).” https:// github.com/openhwgroup/core-v-xif. \[15\] OpenHW Group, “CORE-V CV32E40PX RISC-V IP.” https://github. com/x-heep/cv32e40px. \[16\] A. Dolmeta, V. Piscopo, G. Masera, M. Martina, and M. Hutter, “HOR- CRUX - a lightweight PQC-RISC-v eXtension architecture.” Cryptology ePrint Archive, Paper 2025/1934, 2025. \[17\] HQC Team, “Hamming Quasi-Cyclic (HQC) Official Implementation, Released on 19th August, 2025.” https://gitlab.com/pqc-hqc/hqc. \[18\] National Institute of Standards and Technology (NIST), “FIPS 202: Sha- 3 standard: Permutation-based hash and extendable-output functions,” Tech. Rep. 202, NIST, 2015. \[19\] J. M. B. Mera, A. Karmakar, and I. Verbauwhede, “Time-memory trade- off in toom-cook multiplication: an application to module-lattice based cryptography,” IACR Trans. Cryptogr. Hardw. Embed. Syst., vol. 2020, no. 2, pp. 222–244, 2020. \[20\] lowRISC CIC, “Ibex: 32-bit RISC-V Core.” https://github.com/ lowRISC/ibex. \[21\] M. Hutter and E. Wenger, “Fast multi-precision multiplication for public- key cryptography on embedded microprocessors,” J. Cryptol., vol. 33, no. 4, pp. 1442–1460, 2020. \[22\] F. Antognazza, A. Barenghi, G. Pelosi, and R. Susella, “A high efficiency hardware design for the post-quantum KEM HQC,” in IEEE Interna- tional Symposium on Hardware Oriented Security and Trust, HOST 2024, Tysons Corner, VA, USA, May 6-9, 2024, pp. 431–441, IEEE, 2024. 

