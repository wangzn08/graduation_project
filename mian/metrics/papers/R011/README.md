# Fault Attacks Resistant Architecture for KECCAK Hash Function

[PDF](../../../references/HASH/R011-2017.pdf) · SHA-256 3be431db62b68b54fdc873ffd5ddfd4b289e983bd9cb1a5c611f47c6e546abed

共 6 个表格区域、15 行、56 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R011-P002-F02 · PDF 第 2 页 · Table II

TABLE II.

[原表](R011-P002-F02.png) · 提取方式 pdf_text

| 行号 | International Journal of Advanced Computer | Science and | Applications, | 列4 |
| --- | --- | --- | --- | --- |
| R011-P002-F02-R001 |  | Vol. 8, | No. 5, | 2017 |

## R011-P002-F01 · PDF 第 2 页 · Table I

TABLE I.

[原表](R011-P002-F01.png) · 提取方式 pdf_text

| 行号 | operation position i R\[x,y\] are TABLE | is indicated to position i the cyclic I. X=3 | by Rot + r (modulo shift offsets CONSTANTS X=4 | (w,r). the lane and are R\[X,Y\] OF X=0 | The bit is size). The specified in KECCAK X=1 | shifted by constants Table 1. ALGORITHM X=2 |
| --- | --- | --- | --- | --- | --- | --- |
| R011-P002-F01-R001 | Y=2 | 25 | 39 | 3 | 10 | 43 |
| R011-P002-F01-R002 | Y=1 | 55 | 20 | 36 | 44 | 6 |
| R011-P002-F01-R003 | Y=0 | 28 | 27 | 0 | 1 | 62 |
| R011-P002-F01-R004 | Y=4 | 56 | 14 | 18 | 2 | 61 |
| R011-P002-F01-R005 | Y=3 | 21 | 8 | 41 | 45 | 15 |

## R011-P004-F02 · PDF 第 4 页 · Table III

TABLE III.

[原表](R011-P004-F02.png) · 提取方式 pdf_text

| 行号 | (IJACSA) International | Journal of Advanced Computer | Science | and Applications, |
| --- | --- | --- | --- | --- |
| R011-P004-F02-R001 |  |  |  | Vol. 8, No. 5, 2017 |
| R011-P004-F02-R002 | \[22\] | 1414 271 | 12.3 | 8.68 |
| R011-P004-F02-R003 | \[23\] | 2640 122 | 5.2 | - |
| R011-P004-F02-R004 | Proposed | 1356 296.5 | 11,86 | 8.95 |

## R011-P004-F01 · PDF 第 4 页 · Table 3

Table 3 illustrated the occupied slices number; throughput

[原表](R011-P004-F01.png) · 提取方式 pdf_text

| 行号 | simulated XILINX (Gigabits efficiency | by 14.1. The Table 3 illustrated per (Gigabits The data | ModelSim simulator and synthesised using ISE FPGA platform used is the Virtex-5. the occupied slices number; throughput second), frequency (MegaHertz) and the per second per slices). throughput and efficiency are calculated by |
| --- | --- | --- | --- |
| R011-P004-F01-R001 | equation | 5 and | equation 6 respectively. |

## R011-P006-F01 · PDF 第 6 页 · Table 4

Table 4 illustrated the occupied slices number; throughput

[原表](R011-P006-F01.png) · 提取方式 pdf_text

| 行号 | protected and TABLE IV. Design Original | the unprotected KECCAK FPGA AND Area (Slice) (Overhead) | KECCAK HARDWARE COMPARISON Frequency (MHz) (Degradation) | implementation. IMPLEMENTATION: RESULTS Throu. (Gbps) (Degradation) |
| --- | --- | --- | --- | --- |
| R011-P006-F01-R001 |  | 1356 | 296.5 | 11,86 |
| R011-P006-F01-R002 | Protected | 2260 | 291.3 | 11,65 |

## R011-P006-F02 · PDF 第 6 页 · Table IV

TABLE IV.

[原表](R011-P006-F02.png) · 提取方式 pdf_text

| 行号 | protected and TABLE IV. Design Original | the unprotected KECCAK FPGA AND Area (Slice) (Overhead) | KECCAK HARDWARE COMPARISON Frequency (MHz) (Degradation) | implementation. IMPLEMENTATION: RESULTS Throu. (Gbps) (Degradation) |
| --- | --- | --- | --- | --- |
| R011-P006-F02-R001 |  | 1356 | 296.5 | 11,86 |
| R011-P006-F02-R002 | Protected | 2260 | 291.3 | 11,65 |

## 正文指标与公式原文

### PDF 第 1 页

    Abstract—The KECCAK cryptographic algorithms widely  used in embedded circuits to ensure a high level of security to any  systems which require hashing as the integrity checking and  random number generation. One of the most efficient  cryptanalysis techniques against KECCAK implementation is the  fault injection attacks. Until now, only a few fault detection  schemes for KECCAK have been presented. In this paper, in  order to provide a high level of security against fault attacks, an  efficient error detection scheme based on scrambling technique  has been proposed. To evaluate the robust of the proposed  detection scheme against faults attacks, we perform fault  injection simulations and we show that the fault coverage is  about 99,996%. We have described the proposed detection  scheme and through the Field-Programmable Gate Array  analysis, results show that the proposed scheme can be easily  implemented with low complexity and can efficiently protect  KECCAK  against  fault  attacks.  Moreover,  the  Field- Programmable Gate Array implementation results show that the  proposed  KECCAK  fault  detection  scheme  realises  a  compromise between implementation cost and KECCAK  robustness against fault attacks.  

### PDF 第 1 页

In August 2015, the cryptographic hash algorithm SHA-3  was finalised by the National Institute of Standard and  Technology (NIST), when the KECCAK algorithm was  adopted. Currently, the KECCAK algorithm replaced the  Secure Hash Algorithm (SHA-2) which has been in use since  2009 \[1-2\].  

### PDF 第 1 页

Currently, various hardware implementation architectures  and optimisations of KECCAK algorithm have been proposed  for different applications and their performances have been  evaluated by using ASIC and FPGA \[3-7\].  

### PDF 第 1 页

Yet, the malicious injected and the natural faults decrease  the KECCAK robustness in may cause secure data leakage in  non-secure implementation. The injected faults are caused by  ambient environment, power consumption, computation time  or electromagnetic radiation; the cryptographic systems are  sensitive to these errors. We noted that the random errors are  presenting false results which make these systems unreliable.  Also we can inject faults temporarily in the cryptographic  system in reason to retrieve the secret key or state. Many error  detection schemes have been implemented to make a robust  hardware design and to secure cryptographic systems against  faults injection attacks \[12-21\].  

### PDF 第 1 页

In \[12\] Bayat-Sarmadi et al. proposed a new fault detection  scheme for the KECCAK hash function. This is based on  rotated by a random number before each round operation, and  shifted back after KECCAK operations without changing the  results. Then, they implement another copy of the hardware  KECCAK algorithm to perform a comparison between the two  copies results. Moreover, they perform fault attacks  simulations and they show that the detection capability of close  to 100% is derived.  

### PDF 第 1 页

The paper is organised as: Section 2 describes the  background knowledge. In Section 3 we present the KECCAK  design. Section 4 presents the KECCAK fault detection  scheme. Section 5 deals with the detection capability  evaluation of the proposed architecture. In Section 6, the FPGA  implementation results and performances are discussed and  compared. Finally, in Section 7, we conclude the paper.  

### PDF 第 2 页

correspond to higher values of c and r respectively. The hash  procedure is as follow: first, to get a fixed size message, the  input message is padded. Then, five internals steps are applied  for each round. Finally, the squeezing phase occurs. The  sponge function is composed of two phases: Absorbing and  squeezing phases. Figure 1 shows the Sponge Function.  

### PDF 第 2 页

The state is composed of an array of 5×5 lanes. w is a  length of lane, when w {1, 2, 4, 8, 16, 32, 64}, and (b = 25w).  The sponge construction is applied to KECCAK-f, so we  applied the padding to the message input for obtaining the  KECCAK-f \[r,c\]. With c is capacity and r is bitrate. All the  operations on the indices are done modulo 5. A signify the  complete permutation state array, and A\[x,y\] show a particular  lane in that state. The intermediate variables are B\[x,y\], C\[x\]  and D\[x\]. RC\[i\] present the round constants. While the  constants R\[x,y\] are the rotation offsets. The binary cyclic shift  operation is indicated by Rot (w,r). The bit is shifted by  position i to position i + r (modulo the lane size). The constants  R\[x,y\] are the cyclic shift offsets and are specified in Table 1.  

### PDF 第 2 页

Table 2 shows the constants rounds RC\[i\]. These values are  specified in hexadecimal notation for lane size 64. The hash  function KECCAK-f consists of 24 rounds, there are identical.  The process for each round has had five steps: Theta (),      Rho (ρ), Pi (π), Chi (χ) and Iota (). They feature simple logical  operations and permutations of the state bits. Should be noted  

### PDF 第 2 页

A\[x,y\]=B\[x,y\] ((notB\[x+1,y\]) and B\[x+2,y\])            (3)  1 Step:  

### PDF 第 2 页

Figure 2 shows the block diagram of proposed KECCAK  architecture. This architecture takes 1600-bit for the inputs  data. Then it performs the padding operation and the hash  process. The output data is 512-bit.  

### PDF 第 2 页

The architecture of KECCAK consists of four modules: (1)  the Input/Output Interface, (2) the Control Unit, (3) the Padder  Unit, and (4) the KECCAK Round.  

### PDF 第 3 页

inversions per byte procedure and has an output of  1600-bit which is the sponge function of KECCAK.  Then a 2-to-1 multiplexer drives the output data from  padder to the primary KECCAK components.  

### PDF 第 3 页

design. It requires 25 clock cycles to produce the 512- bit message digests where each clock cycle requires the  previous round, as well as the constant value RC at the  start of the each round.  

### PDF 第 3 页

computes the addition modulo 2 between the lanes at  each matrix column. The results are five xored columns.  The second step, those columns are left rotated by one  bit and xored again with the results of previous  operations. Finally step, the results of the second step  are driven to a finally XOR stage with the component   input lanes.  

### PDF 第 3 页

Chi component implement 25 NOT, 25 AND and 25  XOR of 64-bit logic gates.  

### PDF 第 4 页

addition modulo 2 between the round constant value  and the first lane (1599-1536).  

### PDF 第 4 页

In this subsection, we present the hardware FPGA  implementation of the proposed KECCAK architecture. The  hardware description was performed via the VHDL language,  simulated by ModelSim simulator and synthesised using ISE  XILINX 14.1. The FPGA platform used is the Virtex-5.  

### PDF 第 4 页

Table 3 illustrated the occupied slices number; throughput  (Gigabits per second), frequency (MegaHertz) and the  efficiency (Gigabits per second per slices).  

### PDF 第 4 页

The data throughput and efficiency are calculated by  equation 5 and equation 6 respectively.  

### PDF 第 4 页

Throughput Efficiency Area                                                       (6)  

### PDF 第 4 页

Table 3 shows that the proposed KECCAK architecture  necessitates 1356 slices for 296.5 MHz working frequency and  11.86 Gbps throughput.  

### PDF 第 4 页

In addition, Table 3 presents a comparison between the  proposed KECCAK designs and other previous works.  Compared to \[22\] and \[23\], the proposed architecture has the  lowest area and the highest working frequency. From hardware  performances viewpoint, the proposed architecture requires  1356 slices for 296.5 MHz working frequency while the  KECCAK design in \[23\] requires 2640 slices with 122 MHz  working frequency. Although the design in \[22\] increases the  throughput compared to our work, the proposed design is more  efficient from area and frequency viewpoint. Therefore, our  design realises a trade-off between the implementation  hardware performances.  

### PDF 第 4 页

The slice KECCAK half (in data path 1) are scrambled with  the KECCAK slice (in data path 2). The bit level scrambling  technique causes a robust KECCAK design. In addition, in  terms of hardware implementation, it is effortless to implement  this technique. Also, it does not augment the implementation  complexity level.  

### PDF 第 5 页

 The single-bit and the multiple-bit faults are injected into  all KECCAK operations where the erroneous bits number for  the multiple-bit faults varies from 1 to 16. For this purpose, we  developed a simulation fault model as shown in Figure 5.  

### PDF 第 6 页

In this section, we present the hardware FPGA  implementation of the original KECCAK and the protected  KECCAK designs. The hardware description was performed  via the VHDL language the proposed architectures are  simulated by ModelSim simulator and synthesised using ISE  XILINX 14.1. The FPGA platform used is the Virtex-5.  

### PDF 第 6 页

Table 4 illustrated the occupied slices number; throughput  (Gigabits per second), frequency (MegaHertz), the frequency  and throughput degradations and the area overhead, for the  protected and the unprotected KECCAK implementation.  

### PDF 第 6 页

As seen in Table 4, the original KECCAK hash function  requires 1356 occupied slices for 296.5 MHz maximal  frequency. However, the proposed protected KECCAK  requires 66.66% more occupied slices and the maximal  frequency decreased by 1.75% than the original KECCAK.  Also, the proposed secured design causes 1.77% throughput  

### PDF 第 6 页

In this work, to improve the KECCAK safety, we proposed  a new KECCAK fault detection scheme based on scrambling  technique. We discuss the robustness of the proposed  KECCAK architecture against fault attacks. We implemented  the architectures: the original and the protected KECCAK on  FPGA Virtex-5. Compared to the original implementation, the  proposed KECCAK achieves 99.996% fault coverage and  causes a very little frequency and throughput degradations. In  the future works, we will try to protect the KECCAK  architecture against the power attacks.  

### PDF 第 6 页

REFERENCES  \[1\] I. Ahmad and A. Das, “Analysis and detection of errors in  

### PDF 第 6 页

implementation of SHA-512 algorithms on FPGAs”, The Computer  Journal., vol 50( 6), pp. 728-738, 2007.  \[2\] M. Bahramali, J. Jiang, and A. Reyhani-Masoleh, “A fault detection  

### PDF 第 6 页

scheme for the FPGA implementation of SHA-1 and SHA-512 round  computations”,  Journal of Electronic Testing, vol. 27, no. 4, pp. 517- 530, 2011.  \[3\] Morris J. Dworkin, "Sha-3 standard: Permutation-based hash and  

### PDF 第 6 页

extendable-output functions", Federal Inf. Process. Stds. (NIST FIPS) -  202, August 2015.    \[4\] Fatma Kahri, Hassen Mestiri, Belgacem Bouallegue and Mohsen  

### PDF 第 6 页

Machhout, "High Speed FPGA Implementation of Cryptographic  KECCAK Hash  Function  Crypto-Processor", Journal of Circuits,  Systems, and Computers, Vol.25(4), 2016.  \[5\] G. S. Athanasiou, G.-P. Makkas and G. Theodoridis, "High throughput  

### PDF 第 6 页

piplined FPGA  implementation of the new SHA-3 cryptographic hash  algorithm",  Int.  Symp.  Communications,  Control  and  Signal  Processing, pp. 538-541, May 2014.  \[6\] G. Bertoni, J. Daemen, M. Peeters and G. Van Assche, "The KECCAK  

### PDF 第 7 页

\[7\] D. Barbara Nicholas and A. Sivasankar, "Design of FPGA based  

### PDF 第 7 页

encryption algorithm using KECCAK hashing functions", International  Journal of Engineering Trends and Technology, pp. 2438-2441, 2013.  \[8\] R. Karri, K. Wu, P. Mishra, and Y. Kim, “Concurrent error detection  

### PDF 第 7 页

schemes of fault based side-channel cryptanalysis of symmetric block  ciphers”, IEEE Transactions on Computer-Aided Design of Integrated  Circuits and Systems, vol. 21(12), pp.1509-1517, 2002.  \[9\] S. Bayat-Sarmadi and M. A. Hasan,“On concurrent detection of errors in  

### PDF 第 7 页

 polynomial basis multiplication”, IEEE Transactions on Very Large  Scale Integration (VLSI) Systems, vol. 15(4), pp. 413-426, Apr. 2007.  \[10\] S. Tillich, M. Feldhofer, M. Kirschbaum, T. Plos, J.-M. Schmidt, and A.  

### PDF 第 7 页

 Szekely, “Uniform evaluation of hardware implementations of the  round-two SHA-3 candidates”, in Proc. Conf. SHA-3 Candidate, pp. 1- 16, 2010.  \[11\] M. Knezevic et al., “Fair and consistent hardware evaluation of fourteen  

### PDF 第 7 页

round two SHA-3 candidates”, IEEE Transactions on Very Large Scale  Integration (VLSI) Systems, vol. 20(5), pp. 827-840, 2012.  \[12\] S. Bayat-sarmadi, M. Mozaffari-Kermani, and A. Reyhani-Masoleh,  

### PDF 第 7 页

"Effcient and concurrent reliable realization of the secure cryptographic  SHA-3 algorithm", IEEE Transactions on Computer-Aided Design of  Integrated Circuits and Systems, 33(7), July 2014.   \[13\] X. Guo and R. Karri, "Invariance-based concurrent error detection for  

### PDF 第 7 页

Advanced Encryption Standard", In Proc. IEEE Design Automation  Conference (DAC), 2012.   \[14\]  X. Guo and R. Karri, "Recomputing with permuted operands: A  

### PDF 第 7 页

concurrent error  detection approach", IEEE Transactions on Computer- Aided Design of Integrated Circuits & Systems, vol. 32(10), pp. 1595- 1608, 2013.  \[15\] M. Mozaffari-Kermani and A. Reyhani-Masoleh, "A lightweight high- 

### PDF 第 7 页

Standard using composite fields", IEEE Transactions on Very Large  Scale Integration Systems, vol. 19(1), pp. 85-91, 2011.  \[16\] M. Karpovsky, K. Kulikowski, and A. Taubin, "Differential fault  

### PDF 第 7 页

analysis attack resistant architectures for the Advanced Encryption  Standard", In Smart Card Research and Advanced Applications VI, vol.  153, pp. 177-192, 2004.  \[17\] R. Karri, K. Wu, P. Mishra, and Y. Kim, "Concurrent error detection of  

### PDF 第 7 页

fault- based side-channel cryptanalysis of 128-bit symmetric block  ciphers," In Proc. IEEE Design Automation Conference, pp. 579-584,  2001.  \[18\] P. Luo, Y. Fei, L. Zhang, and A. Ding, "Side-channel power analysis of  

### PDF 第 7 页

di_erent protection schemes against fault attacks on AES", In Int. Conf.   ReConFigurable Computing & FPGAs (ReConFig), 2014.  \[19\] P. Maistri and R. Leveugle, "Double-data-rate computation as a  

### PDF 第 7 页

"A high-speed AES design resistant to fault injection attacks",  Microprocessors and Microsystems Journal, vol. 41, pp.47-55, 2016.  \[22\] J. Yaser, T. Lo’ai, T. Hala and M. Abidalrahman, “Hardware  

### PDF 第 7 页

Parallelism on Keccak: FPGA and GPU Comparison", in the Parallel  and Cloud Computing, 2013, vol. 2(1), p. 1-6.  

