# Code-based Cryptography in IoT: A HW/SW Co-Design of HQC

[PDF](../../../2023/2023-IoT.pdf) · SHA-256 fe4651843eb9c3cd54c7b5bff3e793db1f4a9b76b7ffac9dc1d8656c2fdfe4fc

共 7 个表格区域、63 行、234 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2023-IoT-P004-T01 · PDF 第 4 页 · Table I

TABLE I

[原表](2023-IoT-P004-T01.png) · 提取方式 pdf_text

| 行号 | SHARE OF IMPORTANT APPLICABLE) Function | FUNCTIONS OF REFERS TO FUNCTIONS Keygen Cycles | TABLE I THE NIST C REFERENCE WHICH ARE NOT Encaps Cycles | IMPLEMENTATION ON USED IN THIS STEP. Decaps Cycles |
| --- | --- | --- | --- | --- |
| 2023-IoT-P004-T01-R001 | Total | 5609k | 13850k | 19903k |
| 2023-IoT-P004-T01-R002 | Arithmetic in R | 1540k (27.46%) | 3448k (24.9%) | 4989k (25.1%) |
| 2023-IoT-P004-T01-R003 | - Vect Mul | 1528k | 3413k | 4942k |
| 2023-IoT-P004-T01-R004 | - Vect Add | 12k | 35k | 47k |
| 2023-IoT-P004-T01-R005 | SHAKE | 1854k (33.05%) | 5007k (36.15%) | 5414k (27.2%) |
| 2023-IoT-P004-T01-R006 | - Keccak State Permute | 1744k | 4626k | 5005k |
| 2023-IoT-P004-T01-R007 | - Keccak Inc Squeeze | 103k | 131k | 154k |
| 2023-IoT-P004-T01-R008 | - Keccak Inc Absorb | 7k | 250k | 255k |
| 2023-IoT-P004-T01-R009 | RS-RM Code | n.A. | 26k (0.18%) | 1440k (7.24%) |
| 2023-IoT-P004-T01-R010 | - RS-Encode | n.A. | 26k | 26k |
| 2023-IoT-P004-T01-R011 | Sampling | 81k (1.44%) | 155k (1.1%) | 236k (1.18%) |
| 2023-IoT-P004-T01-R012 | Memory-Operation | 2071k (36.92%) | 5068k (36.59%) | 7175k (36.05%) |
| 2023-IoT-P004-T01-R013 | - memcpy | 2045k | 5021k | 7092k |
| 2023-IoT-P004-T01-R014 | - memset | 26k | 47k | 83k |
| 2023-IoT-P004-T01-R015 | Rest | 63k (1.12%) | 146k (2.17%) | 649k (3.26%) |
| 2023-IoT-P004-T01-R016 | - unsigned division | 49k | 100k | 151k |
| 2023-IoT-P004-T01-R017 | - gf mul | n.A. | 20k | 162k |

## 2023-IoT-P004-T02 · PDF 第 4 页 · Table II

TABLE II

[原表](2023-IoT-P004-T02.png) · 提取方式 pdf_text

| 行号 | STACK MEMORY IMPLEMENTATION | TABLE AND CODE-SIZE OF HQC-128 Keygen | II OF THE NIST ON OUR Encaps | C REFERENCE RISC-V CORE. Decaps |
| --- | --- | --- | --- | --- |
| 2023-IoT-P004-T02-R001 | Code Size | 10.798 KB | 17.015 KB | 22.378 KB |
| 2023-IoT-P004-T02-R002 | Stack Memory | 53.018 KB | 68.714 KB | 77.762 KB |

## 2023-IoT-P006-T01 · PDF 第 6 页 · Table III

TABLE III

[原表](2023-IoT-P006-T01.png) · 提取方式 pdf_text

| 行号 | THE HQC-KEM IN RESPECT TO THE | OUR SETUP NIST C Cycles | WITH THE REFERENCE Keygen Improvement | DIFFERENT HARDWARE IMPLEMENTATION Cycles | MODULES. WITHOUT ANY Encaps Improvement | THE HARDWARE Cycles | IMPROVEMENT REFERS ACCELERATORS. Decaps Improvement |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2023-IoT-P006-T01-R001 | Reference | 5609k | - | 13850k |  | 19903k | - |
| 2023-IoT-P006-T01-R002 | DMA + SW OPT | 3587k | 36.0% | 7044k | 49.1% | 10851k | 45.5% |
| 2023-IoT-P006-T01-R003 | + R-Unit | 1862k | 66.8% | 5183k | 62.6% | 7245k | 63.6% |
| 2023-IoT-P006-T01-R004 | + Sampling-Unit | 1623k | 71.1% | 1955k | 85.9% | 5176k | 74.0% |
| 2023-IoT-P006-T01-R005 | + F28-Instruction | n.A. | n.A. | 7028k | 49.3% | 10722k | 46.1% |
| 2023-IoT-P006-T01-R006 | + All Modules | 56k | 98.9% | 131k | 99% | 557k | 97.2% |
| 2023-IoT-P006-T01-R007 | Code Size | 1.5 KB | 86.1% | 6.6 KB | 61.2% | 13.362 KB | 40.3% |
| 2023-IoT-P006-T01-R008 | Stack Memory | 10 KB | 81.1% | 24 KB | 65.7% | 31 KB | 60.1% |

## 2023-IoT-P006-F01 · PDF 第 6 页 · Table V

Table V presents the required clock cycles for the different

[原表](2023-IoT-P006-F01.png) · 提取方式 pdf_text

| 行号 | controlling of the unit hidden inside the RESOURCE | requires RISC-V core. TABLE IV UTILIZATION ON LUTs | additional resources FPGA (ARTIX7) Registers Block | which are RAM |
| --- | --- | --- | --- | --- |
| 2023-IoT-P006-F01-R001 | RISC-V | 2210 | 1682 | 0 |
| 2023-IoT-P006-F01-R002 | ⌞F28-Unit | 27 | 0 | 0 |
| 2023-IoT-P006-F01-R003 | Interconnect | 2775 | 1919 | 0 |
| 2023-IoT-P006-F01-R004 | Memories | 53 | 6 | 24 |
| 2023-IoT-P006-F01-R005 | HQC Accelerator | 7920 | 2370 | 3 |
| 2023-IoT-P006-F01-R006 | ⊢R-Unit | 565 | 117 | 0 |
| 2023-IoT-P006-F01-R007 | ⊢RM-Decoder | 435 | 63 | 0 |
| 2023-IoT-P006-F01-R008 | ⌞Sampling Unit | 5610 | 1814 | 0 |
| 2023-IoT-P006-F01-R009 | ⌞Keccak Permute | 4685 | 1622 | 0 |
| 2023-IoT-P006-F01-R010 | DMA | 489 | 412 | 0 |
| 2023-IoT-P006-F01-R011 | JTAG | 452 | 546 | 0 |
| 2023-IoT-P006-F01-R012 | I/O Controller | 41 | 68 | 0 |
| 2023-IoT-P006-F01-R013 | IoT-PS | 13934 | 7003 | 27 |

## 2023-IoT-P006-T02 · PDF 第 6 页 · Table IV

TABLE IV

[原表](2023-IoT-P006-T02.png) · 提取方式 pdf_text

| 行号 | RESOURCE | TABLE IV UTILIZATION ON LUTs | FPGA (ARTIX7) Registers Block | RAM |
| --- | --- | --- | --- | --- |
| 2023-IoT-P006-T02-R001 | RISC-V | 2210 | 1682 | 0 |
| 2023-IoT-P006-T02-R002 | ⌞F28-Unit | 27 | 0 | 0 |
| 2023-IoT-P006-T02-R003 | Interconnect | 2775 | 1919 | 0 |
| 2023-IoT-P006-T02-R004 | Memories | 53 | 6 | 24 |
| 2023-IoT-P006-T02-R005 | HQC Accelerator | 7920 | 2370 | 3 |
| 2023-IoT-P006-T02-R006 | ⊢R-Unit | 565 | 117 | 0 |
| 2023-IoT-P006-T02-R007 | ⊢RM-Decoder | 435 | 63 | 0 |
| 2023-IoT-P006-T02-R008 | ⌞Sampling Unit | 5610 | 1814 | 0 |
| 2023-IoT-P006-T02-R009 | ⌞Keccak Permute | 4685 | 1622 | 0 |
| 2023-IoT-P006-T02-R010 | DMA | 489 | 412 | 0 |
| 2023-IoT-P006-T02-R011 | JTAG | 452 | 546 | 0 |
| 2023-IoT-P006-T02-R012 | I/O Controller | 41 | 68 | 0 |
| 2023-IoT-P006-T02-R013 | IoT-PS | 13934 | 7003 | 27 |

## 2023-IoT-P007-T01 · PDF 第 7 页 · Table V

TABLE V

[原表](2023-IoT-P007-T01.png) · 提取方式 pdf_text

| 行号 | AND KYBER ARE Implementation | STRUCTURED-LATTICE BASED Keygen Cycles | ALGORITHMS, Encaps Cycles | IMPLEMENTATIONS Decaps Cycles | FRODOKEM IS ARE BASED Frequency MHz | BASED ON ON CODES. FPGA LUTs | LESS-STRUCTURED FFs | LATTICES, AND THE REMAINING Resources Target Plattform BRAMs |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2023-IoT-P007-T01-R001 | HQC (low area, HW) \[4\] | 630k | 1500k | 2100k | 132 | 8.9k | 4k | 14 FPGA (Xilinx Artix-7) |
| 2023-IoT-P007-T01-R002 | HQC (low latency, HW) \[4\] | 40k | 89k | 190k | 148 | 20k | 16k | 12.5 FPGA (Xilinx Artix-7) |
| 2023-IoT-P007-T01-R003 | BIKE (low area, HW) \[12\] | 2671k | 153k | 1628k | 121 | 13k | 5k | 17 FPGA (Xilinx Artix-7) |
| 2023-IoT-P007-T01-R004 | BIKE (low latency, HW) \[12\] | 259k | 12k | 189k | 96 | 53k | 7k | 49 FPGA (Xilinx Artix-7) |
| 2023-IoT-P007-T01-R005 | NewHope (HW/SW) \[10\] | 357k | 590k | 167k | n.A. | 11k | 5k | 1 FPGA (Xilinx Zynq-7000) |
| 2023-IoT-P007-T01-R006 | FrodoKEM (HW/SW) \[11\] | 23.4M | 25.5M | 25.3M | 100 | 5.6k | 1.1k | 0 FPGA (Xilinx Zynq Ultrascale+) |
| 2023-IoT-P007-T01-R007 | Kyber (HW/SW) \[9\] | 75k | 132k | 142k | 72 | n.A. | n.A. | n.A. ASIC (40nm) |

## 2023-IoT-P007-T02 · PDF 第 7 页 · Table VI

TABLE VI

[原表](2023-IoT-P007-T02.png) · 提取方式 pdf_text

| 行号 | COMPARISON OF ENERGY AND LATENCY, OUR WITH A Implementation | TABLE VI CONSUMPTION. FOR DESIGN WAS 200 MHZ CLOCK. Keygen µJ | A TRADE-OFF IMPLEMENTED Encaps µJ | BETWEEN AND SIMULATED Decaps µJ |
| --- | --- | --- | --- | --- |
| 2023-IoT-P007-T02-R001 | Kyber (HW/SW) \[9\] | 5.97 | 9.37 | 11.25 |
| 2023-IoT-P007-T02-R002 | HQC on Cortex M4 (SW) | 500 | 1184 | 1872 |
| 2023-IoT-P007-T02-R003 | This Work HQC (HW/SW) | 1.02 | 2.41 | 7.1 |

## 正文指标与公式原文

### PDF 第 1 页

Privacy and data integrity are a key requirement in the In- ternet of Things (IoT). In many applications such as industrial IoT (IIoT), medical and healthcare, online banking, and even smart homes, highly sensitive data that should not be altered or made available to the public is transmitted over the Internet. In the vast majority of cases, the required security is provided by a combination of symmetric cryptography and Public Key Cryptography (PKC). However, recent advances in quantum computing severely compromise the security of the State-of- the-Art (SoA) PKC. While they are intractable on conven- tional computers, the underlying mathematical problems can be solved in polynomial time using Shor’s Algorithms \[1\] once large scale quantum computers become available. This is 

### PDF 第 1 页

expected to be the case by the end of this decade \[2\] and thus, the US NIST is currently conducting a standardization process to ﬁnd new post-quantum cryptographic (PQC) algorithms. The Key Encapsulation Mechanisms (KEMs) in the current, third round of the US NIST PQC standardization process rely on assumptions about the computational hardness of lattice-, code-, or isogeny-based problems. Among these, the structured lattice-based algorithms are considered as most promising can- didates for future standardization and for IoT applications due to their low-complexity computations. However, the structure of the lattices used is still the subject of cryptanalysis, and the security claims of the developers remain controversial \[3\]. Due to the novelty of these algorithms, crypto-agility, i.e. the ability to seamlessly replace cryptographic algorithms in case that they are vulnerable, is even more important for PQC than for SoA cryptography. Code-based algorithms are based on different, well studied security assumptions, but have a higher computational complexity and larger memory footprints than lattice-based algorithms in state-of-the-art implementa- tions \[4\]. To determine if they are a viable alternative in low- power IoT environments in case that lattice-based algorithms turn out to be vulnerable, hardware implementations are essen- tial for a conclusive evaluation and have also been requested by the US NIST \[5\]. Therefore, in this work we present to the best of our knowledge the ﬁrst HW/SW co-design based implementation of the code-based Hamming Quasi Cyclic KEM (HQC) \[4\]. Our design deploys a custom RISC-V processor and was im- plemented as an application-speciﬁc integrated circuit (ASIC) and ﬁeld programmable gate array (FPGA). In summary, the new contributions of this work are: 

### PDF 第 1 页

1) We provide the ﬁrst ASIC implementation of a code- based KEM from the US NIST standardization process, which is fully compatible with the NIST C reference implementation. 2) We identify the bottlenecks of the PQC algorithm and investigate for each bottleneck the best implementation method. We develop and implement software optimiza- tions, instruction set extensions, and loosely coupled accelerators and provide detailed information about their individual beneﬁts and overhead. 

### PDF 第 2 页

3) We compare the energy consumption, hardware require- ments, and latency of our design to SoA implementa- tions of lattice- and code-based primitives. The results show that our implementation is the most efﬁcient design. Furthermore, we show that HQC can be implemented with a similar resource utilization as lattice-based algorithms while achieving viable performance. This paper is structured as follows. In Section II, we brieﬂy introduce the working principle of KEMs in general and HQC. In Section III, we provide an overview of the related work and of the SoA. In Section IV, we identify and evaluate the computational bottlenecks of HQC in software. In Section V, we present the IoT processing system and the hardware implementation of the different accelerators. In Section VI, we compare our results with the SoA. In Section VII, we draw a conclusion. 

### PDF 第 2 页

II. BACKGROUND KEMs form a public key cryptosystem that is build out of three algorithms, Key-Generation (KeyGen), Encapsula- tion (Encaps) and Decapsulation (Decaps). Unlike general purpose Public Key Encryption Schemes (PKEs), KEMs are not thought to perform any application data encryption, but are designed to establish a randomly generated shared secret between communication partners in cryptographic protocols like Transport Layer Security (TLS) similar to the state-of-the- art Difﬁe-Hellmann Key-Exchange. Afterwards, this shared secret is used to derive a secret key for de- and encryption of application data with fast symmetric cryptographic algorithms like Advanced Encryption Standard (AES). KEMs are often build out of existing PKEs using transformations like the Fujisaki-Okamoto Transform. The ﬁrst code-based PKE was introduced by McEliece in 1978 and is based on the assumption that the error-correction code used is indistinguishable from random codes \[6\]. Al- though the original McEliece cryptosystem, which relied on Goppa codes, remains secure to this day, the method of hiding the generator matrix of the code in the public key carries a potential vulnerability. Attempts to reduce the key size by using more structured codes than the original McEliece approach have shown that this vulnerability can be exploited to crack the cryptosystems in 0.06 seconds \[7\]. Therefore, the authors of HQC proposed a novel approach which combines two different types of codes: 

### PDF 第 2 页

1) A decodable \[n, k\] code C with a ﬁxed, publicly known generator matrix G ∈Fk×n 2 and the error correction capability δ based on concatenated Reed-Muller (RM) and Reed-Solomon (RS) codes. 2) A random double-circulant \[2n, n\] code with a publicly known parity check matrix h. This design rational allows HQC to use signiﬁcantly smaller keys than the other code-based KEM Classic McEliece (2 KB vs 255 KB public key size) while still achieving the same security metrics. Fig. 1 shows how the shared secret ss is established between the communication partners using the HQC KEM. HQC uses 

### PDF 第 2 页

Fig. 1. HQC KEM as deﬁned in \[4\] with R = F2\[X\]/(Xn −1), the hash functions G, H, K, the sampling operator $ ←−and the KEM’s public key pk, private key sk, ciphertext ct and shared secret ss. θ is the seed for the pseudo- random number generation during the encryption in Encaps() and Decaps(). 

### PDF 第 2 页

the Keccak-based extendable output function SHAKE as a seedexpander of a random generated seed as the scheme requires a large amount of random bytes (n = 17669 for the smallest parameter set HQC-128). Furthermore, the Keccak- based Secure Hash Alorithm 3 (SHA3) \[8\] is used for the G, H and K functions which are required due to the KEM-DEM transformation in HQC to construct an IND-CCA2 secure KEM. 

### PDF 第 2 页

The procedure of HQC in short is as follows, a detailed description can be found in \[4\]. First, Alice randomly gener- ates the parity check matrix h and the private key sk, from which the public key pk is constructed. Here, the polynomials x and y which build the secret key are hidden in the public key by multiplying h with y and adding x in R. Bob uses pk to encrypt his randomly generated message m, which is the basis for the shared secret ss. During this encryption, the randomly generated vectors r1, r2 and e which have a ﬁxed, predeﬁned hamming weight are used to disguise m further. The hamming weights are selected in a way such that they still allow a correct decryption of m by Alice with respect to δ with a very high probability. The ciphertext ct is sent back to Alice, who decrypts the message m′ and calculates ss based on it. 

### PDF 第 3 页

Many works have been published which deal with hard- ware accelerations of new PQC primitives. Among these publications, the vast majority is focused on accelerators for lattice-based algorithms. A cryptographic co-processor was implemented in \[9\] as an ASIC to support various lattice based NIST schemes. Fritzmann et al. developed a HW/SW based co-design on a RISCV core for the lattice-based scheme NewHope \[10\]. In \[11\], FrodoKEM, an algorithm which has a high security conﬁdentiality due to its less structured lattice, was accelerated by using a HW/SW co-design approach. In contrast, the code-based KEMs have not yet been in- vestigated to the same depth. For BIKE, another code-based candidate with a comparable key size to HQC, an FPGA implementation has been proposed in \[12\]. So far, the only hardware implementation for HQC was presented by the original authors of HQC in \[4\] and is based on FPGA HLS. Therefore, in this work, we present the ﬁrst HW/SW co-design approach of HQC and implement our design both as ASIC and FPGA. 

### PDF 第 3 页

There are three possibilities for implementation: 1) Software. 2) Custom processor instructions. 3) Loosely coupled accelerators. In a ﬁrst step, the execution of the NIST reference software was proﬁled to determine the computational bottlenecks and the memory footprint. In a second step, we investigated for each bottleneck the most suitable approach to ﬁnd the optimum trade-off between the area, latency, memory footprint, and energy consumption. The highest priority was assigned to software optimization, as it offers high ﬂexibility without additional costs. Then, if this is not efﬁcient, custom processor instructions were considered as a second option, since they are still ﬂexible and require little additional hardware. Only when these two approaches were found to be ineffective a loosely- coupled accelerator was considered. 

### PDF 第 3 页

Our methodology requires a processing system that allows instruction set extensions and the efﬁcient interfacing of loosely-coupled accelerators. Therefore, we chose an adaptive platform that includes a RISC-V core whose instruction set architecture provides the ability to add custom instructions. Fig. 2 shows the ﬁnal architecture of the IoT-PS. Our custom, area optimized RISC-V core supports the RV32IC instruction set which features additional compressed instructions and, therefore, signiﬁcantly reduces the program size. The Direct Memory Access (DMA) controller features a memory copy (memcpy) and memory initialization (memset) function, of which both are able to operate on byte, half-word, and word granularity. The JTAG module provides access to the memories and the register ﬁle of the RISC-V core. It also can be used to start, stop, and reset the IoT-PS. Depending on the target platform, the data memory module was either based 

### PDF 第 3 页

The US NIST C reference implementation was used to identify the bottlenecks of the HQC-128 execution in our setup. The code was compiled with optimization level 2 (O2) and simulated cycle-accurately with the RTL model of our IoT-PS. Compared to Fig. 2, the size of ROM and RAM had to be increased for the analysis due to the large requirements of the reference implementation. The simulation results are shown in Table I. The speciﬁed clock cycles in the table refer to the processor cycles that the RISC-V core spends within the respective C function and excluding the time spent in sub-functions, e.g., gf mul is called during the computation of RS-Encode, but not included in its reported cycles. For all three KEM-functions, (1) the arithmetic in R, (2) the SHAKE-based hashing and (3) mem- ory operations are the main contributors to the total execution time. On top of that, the sampling operation, the RM-Decoding algorithm (4) and the ﬁnite ﬁeld multiplication (5) are further contributors to the computation time. The unsigned division, which is performed in software, is mostly used during the polynomial multiplication in (1). In (1), the largest part is accounted by the multiplication of the large polynomials (n = 17669 for HQC-128), which are represented as bit vectors. This includes the subsequent reduc- tion by Xn −1 of the intermediate result, and is performed, for example, in steps 3., 8. and 9. in Fig. 1. The multiplication complexity is reduced by the fact that one of the vectors is sparse and has a small, known hamming weight w ≤75, which allows to consider only the non-zero coefﬁcients in the sparse polynomial during processing. The execution of the multiplication consists mostly of XOR operations for adding the binary coefﬁcients of the same degrees and SHIFT / AND operations to determine the degree of the intermediate results. Due to the high degree of the polynomials, a large number of LOAD and STORE instructions is required during the computation. 

### PDF 第 4 页

Keccak’s permutation function in (2) is the computational core of the sponge construction in SHA3 and consists of bitwise AND, XOR, and rotate operations on the 25 lanes of 64 bits each. The major bottleneck in this permutation is the interdependence of the intermediate results which causes the contents of the processor registers to be swapped with the main memory multiple times during the execution of one of the 24 rounds. The large overhead of the memory operations in (3) is driven by two reasons. First, the RISC-V core supports only one outstanding memory read or write access at a time. It waits for a slave response before continuing the program execution. Second, the reference implementation is not optimized for low memory usage, e.g., it often stores multiple copies of temporary results, initializes a larger number of arrays, or copies parts of arrays to different memory locations. 

### PDF 第 4 页

TABLE II STACK MEMORY AND CODE-SIZE OF THE NIST C REFERENCE IMPLEMENTATION OF HQC-128 ON OUR RISC-V CORE. 

### PDF 第 4 页

C. Software Optimization In multiple functions, the reference implementation uses non-optimal data-types which increases the number of required memory accesses and processor instructions. An example of this is the comparisons in Step 16 of Fig. 1, which are performed on a byte boundary rather than a processor word boundary. The memory footprint and computation time was 

### PDF 第 4 页

The bottleneck of RS-Encoding and -Decoding is caused by the multiplication in F28. This operation has only three operands, including the generator polynomial, and one return value with the size of one byte each. A F28-Unit is added to the RISC-V core which is able to perform the operation shown in Equation 1, where a = (a15, · · · , a0) and b = (b7, · · · , b0) are the input operands, and d = (d14, · · · , d0) is the output. This unit is made accessible via both an R-type and an I-type custom instruction, where register rs1 is used as operand a, register rs2 respectively the immediate value imm is used as operand b, and the output d is stored in register rd. 

### PDF 第 4 页

Using these custom instructions, a multiplication in F28 is performed within four clock cycles. 

### PDF 第 4 页

Fig. 4 shows the block diagram of the loosely-coupled HQC accelerators. To enable parallel calculations between the processor and the accelerator, the accelerator has both an AXI slave and an AXI master interface and fetches its calculation inputs (e.g. the polynomials) from the processor’s 

### PDF 第 5 页

Fig. 3. Working principle of the polynomial multiplication in R with n = 17669 and 64-bit memory words. 

### PDF 第 5 页

The R-Unit implements the addition, multiplication and reduction of the polynomials in R. Fig. 3 shows the working principle of the polynomial multiplication. The values of the sparse polynomial contain the locations of its non-zero coordinates. In our implementation, we iterate through the multiplication by a word-by-word shift of the dense polyno- mial by the coordinates given in the sparse polynomial. After the shift, the interim result is XOR-ed with the word that is currently stored at the respective location in memory and the carry out with respect to the word alignment of the 

### PDF 第 5 页

memory is calculated. The R-Unit is designed such that only two cycles are necessary for calculating a resulting word. In the ﬁrst cycle the address of the dense polynomial and the intermediate polynomial are calculated and read based on the coordinate, while in the second cycle the new value and the carry-out are calculated and written to memory. The Sampling-Unit combines the sponge functions squeeze and absorb of the incremental version of SHAKE, the permu- tation function of Keccak and the rejection-based sampling, during which SHAKE functions are used as extendable output functions (XOF). For the permutation function, a highspeed open-source implementation by the original authors of Kec- cak was used, which executes the permutation in 24 clock cycles \[13\]. As shown in Table I, the vast majority of decoding time is spent on the RM-Codes, which employs a Maximum Likelihood (ML) algorithm based on the Hadamard Transform and a subsequent peak-search for the highest value in the transformed codeword. Because HQC uses duplicated RM codes, the decoding algorithm must be preceded by another transformation function \[4\]. This transform requires many single-bit operations, and thus, the implementation in soft- ware is not efﬁcient. Therefore, we adapted the transform and the subsequent decoding steps to an efﬁcient hardware- implementation. 

### PDF 第 5 页

The IoT-PS presented was implemented in a 22 nm FD-SOI technology from GlobalFoundries under worst case Process, Voltage and Temperature (PVT) conditions (125 °C, 0.72 V for timing; 25 °C, 0.8 V for power). Synthesis is performed with the Synopsys DesignCompiler, Place&Route is carried out with the Synopsys IC-Compiler. The SRAMs were generated by the INVECAS Memory Compiler. Power numbers are calculated with back-annotated wiring data. The layout of ASIC IP core presented in this work can be seen in Figure 5 has a size of 0.12 mm2 with an aspect ratio of 1.77 and a maximum frequency of 700 MHz. The IoT-PS presented was also implemented on a Xilinx Artix xc7a100tcsg324-3 using Xilinx Vivado for a better comparison to existing work. 

### PDF 第 6 页

Table III shows the extent to which the presented hardware modules accelerate the computation time of the three KEM functions. As illustrated, the use of a DMA and the software optimization already provide a signiﬁcant speed up between 36% and 49% over the reference implementation. This shows that the NIST C reference implementation is not meant to be used in IoT devices without optimizations. The loosely coupled Sampling-Unit is the accelerator that provides the a runtime reduction of at least 50% compared to the optimized software implementation with DMA in all KEM functions. The R-Unit, however, reduces the runtime only between 26.5% and 48% depending on the KEM function. The RM-Decoder has the least impact on the performance since it is only used in Decaps. Also it is able to achieve a runtime reduction of 11.2%. The F28-Instructions give only a minor speedup on its own, but shows its potential in combination with all loosely coupled accelerators. 

### PDF 第 6 页

Figure 5 shows a qualitative area distribution of the distinct modules for ASIC, while Table IV shows a quantitative distribution for FPGA. The R-Unit shows the highest area efﬁciency among all loosely coupled accelerators. Although this unit has a lower runtime reduction compared to the 

### PDF 第 6 页

Sampling-Unit, it needs less than 10% of its FPGA resources. The RM-Decoder, however, requires fewer resources than the R-Unit, but also offers the least performance gain and is only used in Decaps. Therefore, it is far less efﬁcient compared to both R-Unit and Sampling-Unit. The F28-Unit, which is used by the custom instructions, requires only negligible resources. However, the decoding of these instructions as well as the controlling of the unit requires additional resources which are hidden inside the RISC-V core. 

### PDF 第 7 页

HQC (low area, HW) \[4\] 630k 1500k 2100k 132 8.9k 4k 14 FPGA (Xilinx Artix-7) HQC (low latency, HW) \[4\] 40k 89k 190k 148 20k 16k 12.5 FPGA (Xilinx Artix-7) BIKE (low area, HW) \[12\] 2671k 153k 1628k 121 13k 5k 17 FPGA (Xilinx Artix-7) BIKE (low latency, HW) \[12\] 259k 12k 189k 96 53k 7k 49 FPGA (Xilinx Artix-7) NewHope (HW/SW) \[10\] 357k 590k 167k n.A. 11k 5k 1 FPGA (Xilinx Zynq-7000) FrodoKEM (HW/SW) \[11\] 23.4M 25.5M 25.3M 100 5.6k 1.1k 0 FPGA (Xilinx Zynq Ultrascale+) Kyber (HW/SW) \[9\] 75k 132k 142k 72 n.A. n.A. n.A. ASIC (40nm) 

### PDF 第 7 页

proven to be vulnerable to attacks, is overall 100 times slower than our work. Table VI shows the energy consumption of our implementa- tion, of HQC on a Cortex M4 processor and of the structured lattice-based KYBER, also implemented as an ASIC. As can be seen, our implementation requires considerably less energy than the pure software on the Cortex M4 and also less than KYBER’s ASIC implementation, which, however, was implemented on a larger technology node. 

### PDF 第 7 页

TABLE VI COMPARISON OF ENERGY CONSUMPTION. FOR A TRADE-OFF BETWEEN POWER AND LATENCY, OUR DESIGN WAS IMPLEMENTED AND SIMULATED WITH A 200 MHZ CLOCK. 

### PDF 第 7 页

This paper was partly founded by the German Federal Ministry of Education and Research as part of the project “SIKRIN-KRYPTOV” (16KIS1069). 

### PDF 第 7 页

\[1\] P. W. Shor, “Algorithms for quantum computation: Discrete logarithms and factoring,” in Proceedings of the 35th Annual Symposium on Foundations of Computer Science. IEEE Computer Society, 1994, p. 124–134. \[2\] M. Mosca, “Cybersecurity in an Era with Quantum Computers: Will We Be Ready?” IEEE Security & Privacy, vol. 16, no. 5, pp. 38–41, 2018. \[3\] Peikert, Christopher J. and Bernstein, D.J., “CRYSTALS- KYBER: Round 3 Ofﬁcial Comments,” https://csrc.nist.gov/ CSRC/media/Projects/post-quantum-cryptography/documents/round-3/ ofﬁcial-comments/CRYSTALS-KYBER-round3-ofﬁcial-comment.pdf, 2022, Retrieved 2022-06-07. \[4\] C. A. Melchor, N. Aragon, S. Bettaieb, L. Bidoux, O. Blazy, J.- C. Deneuville, P. Gaborit, E. Persichetti, G. Z´emor, and I. Bourges, “Hamming Quasi-Cyclic (HQC),” 2021. \[5\] G. Alagic, J. Alperin-Sheriff, D. Apon, D. Cooper, Q. Dang, J. Kelsey, Y.-K. Liu, C. Miller, D. Moody, R. Peralta et al., “Status Report on the Second Round of the NIST Post-Quantum Cryptography Standardization Process,” NIST, Tech. Rep., July, 2020. \[6\] R. J. McEliece, “A public-key cryptosystem based on algebraic coding theory,” The Deep Space Network Progress Report, vol. 42-44, pp. 114– 116, 1978. \[7\] J.-C. Faugere, A. Otmani, L. Perret, and J.-P. Tillich, “Algebraic crypt- analysis of McEliece variants with compact keys,” in Annual Interna- tional Conference on the Theory and Applications of Cryptographic Techniques. Springer, 2010, pp. 279–298. \[8\] National Institute of Standards and Technology, “FIPS PUB 202 -SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions,” https://csrc.nist.gov/Projects/post-quantum-cryptography, Retrieved 2022-02-17. \[9\] U. Banerjee, T. S. Ukyab, and A. P. Chandrakasan, “Sapphire: A Con- ﬁgurable Crypto-Processor for Post-Quantum Lattice-Based Protocols,” arXiv preprint arXiv:1910.07557, 2019. \[10\] T. Fritzmann, U. Sharif, D. M¨uller-Gritschneder, C. Reinbrecht, U. Schlichtmann, and J. Sepulveda, “Towards Reliable and Secure Post- Quantum Co-Processors based on RISC-V,” in 2019 Design, Automation & Test in Europe Conference & Exhibition (DATE), 2019, pp. 1148– 1153. \[11\] P. Karl, T. Fritzmann, and G. Sigl, “Hardware Accelerated FrodoKEM on RISC-V,” in 2022 25th International Symposium on Design and Diagnostics of Electronic Circuits and Systems (DDECS), 2022, pp. 154–159. \[12\] J. Richter-Brockmann, J. Mono, and T. Guneysu, “Folding BIKE: Scalable Hardware Implementation for Reconﬁgurable Devices,” IEEE Transactions on Computers, vol. 71, no. 5, pp. 1204-1215, 2022. \[13\] Bertoni, G. and Daemen, J. and Peeters, M. and Van Assche, G., “Keccak in VHDL,” https://keccak.team/hardware.html, 2022, Retrieved 2022-06- 07. 

