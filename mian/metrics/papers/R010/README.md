# Efficient countermeasure for reliable KECCAK architecture against fault attacks

[PDF](../../../references/HASH/R010-2017.pdf) · SHA-256 055597a19d1222b4b118b52072d63ac62d21d0fed1d6c91391396305d0623eeb

共 5 个表格区域、43 行、18 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R010-P002-F01 · PDF 第 2 页 · Table 1

TABLE 1. KECCAK ALGORITHM CONSTANTS R\[X,Y\]

[原表](R010-P002-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R010-P002-F01-R001 | and C\[x\]. RC\[i\] present round constants. While the rotation |
| R010-P002-F01-R002 | offsets constants are designed R\[x,y\]. The binary cyclic shift |
| R010-P002-F01-R003 | operation is indicated by Rot (w,r). The bit is shifted to the |
| R010-P002-F01-R004 | position i + r. The cyclic shift R\[x,y\] illustrated in table 1. |
| R010-P002-F01-R005 | TABLE 1. KECCAK ALGORITHM CONSTANTS R\[X,Y\] |

## R010-P002-F02 · PDF 第 2 页 · Table 2

Table 2 show the constants rounds RC\[i\]. These values are

[原表](R010-P002-F02.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R010-P002-F02-R001 | position i + r. The cyclic shift R\[x,y\] illustrated in table 1. |
| R010-P002-F02-R002 | TABLE 1. KECCAK ALGORITHM CONSTANTS R\[X,Y\] |
| R010-P002-F02-R003 | Table 2 show the constants rounds RC\[i\]. These values are |
| R010-P002-F02-R004 | specified in hexadecimal number for lane size 64. The hash |
| R010-P002-F02-R005 | function KECCAK includes 24 transformations, there are |
| R010-P002-F02-R006 | same. The process for every round has had five steps: Chi (χ), |
| R010-P002-F02-R007 | Theta (θ), Pi (π), Rho (ρ) and Iota (ι). |
| R010-P002-F02-R008 | TABLE 2. CONSTANT RC\[I\] |
| R010-P002-F02-R009 | RC\[0\] 0X0000000000000001 RC\[12\] 0X000000008000808B |
| R010-P002-F02-R010 | RC\[1\] 0X0000000000008082 RC\[13\] 0X800000000000008B |

## R010-P003-F01 · PDF 第 3 页 · Table 3

TABLE 3. FPGA KECCAK IMPLEMENTATION: RESULTS AND COMPARISON

[原表](R010-P003-F01.png) · 提取方式 pdf_text

| 行号 | Efficiency = | Throughput Area | (6) |
| --- | --- | --- | --- |
| R010-P003-F01-R001 | As presented | in table 3, our KECCAK | design requires 1388 |
| R010-P003-F01-R002 | slices for | 287.4 MHz working | frequency and 11.5 Gbps |

## R010-P004-T01 · PDF 第 4 页 · Table 4

TABLE 4. DETECTION CAPABILITY AGAINST FAULT ATTACKS

[原表](R010-P004-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R010-P004-T01-R001 | The injected fault locations are randomly |
| R010-P004-T01-R002 | CAPABILITY AGAINST FAULT ATTACKS |
| R010-P004-T01-R003 | Percentage of the undetected faults |
| R010-P004-T01-R004 | 0.906% |
| R010-P004-T01-R005 | 0.323% |
| R010-P004-T01-R006 | 0.056% |
| R010-P004-T01-R007 | 0.01% |
| R010-P004-T01-R008 | 0.006% |
| R010-P004-T01-R009 | 0.002% |
| R010-P004-T01-R010 | 0.0008% |
| R010-P004-T01-R011 | 0.0003% |
| R010-P004-T01-R012 | 0.0001% |
| R010-P004-T01-R013 | 0% |
| R010-P004-T01-R014 | 0% |
| R010-P004-T01-R015 | 0 % |
| R010-P004-T01-R016 | 0% |
| R010-P004-T01-R017 | 0% |
| R010-P004-T01-R018 | 0% |
| R010-P004-T01-R019 | 0.005% |

## R010-P004-F01 · PDF 第 4 页 · Table 5

Table 5 illustrated the occupied slices number; throughput

[原表](R010-P004-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 |
| --- | --- | --- | --- |
| R010-P004-F01-R001 |  | 9 | 0.0001% |
| R010-P004-F01-R002 |  | 10 | 0% |
| R010-P004-F01-R003 |  | 11 | 0% |
| R010-P004-F01-R004 |  | 12 | 0 % |
| R010-P004-F01-R005 |  | 13 | 0% |
| R010-P004-F01-R006 |  | 14 | 0% |
| R010-P004-F01-R007 |  | 15 | 0% |

## 正文指标与公式原文

### PDF 第 1 页

1Electronics and Micro-Electronics Laboratory (E.μ.E.L), Faculty of Sciences of Monastir,  University of Monastir, Tunisia  2College of Computer Science, King Khalid University, Saudi Arabia  Hassen.mestiri@yahoo.fr, belgacem_bouallegue@yahoo.fr    Abstract— The cryptographic KECCAK algorithm has been  developed by the circuit architect with the objective to enhance  the design performances from frequency, throughput, efficiency,  power consumption and area viewpoint of. The cryptographic  KECCAK algorithm is implemented in many cryptographic  circuits to ensure security. It is become the standard algorithm  used to ensure the information integrity in numerous  applications. To secure the KECCAK algorithm against the  physical attacks as the fault attacks, a few numbers of  countermeasures have been proposed. These fault attacks consist  to inject a faulty data into KECCAK design to obtain the  confidential information.   In this work, we proposed a fault detection scheme based  scrambling technique to secure KECCAK algorithm. We explain  the KECCAK scheme details in each operation. The simulation  faults results demonstrate that the fault coverage percentage  reaches 99.995% for KECCAK scheme. In addition, the  proposed architecture has been implemented on the FPGA  platform. The frequency and the throughput degradations and  area overhead of the KECCAK detection scheme have been  evaluated and it is shown that our scheme leads high  performances from frequency and throughput viewpoint.    Keywords— Cryptography, Security, KECCAK algorithm, Fault  detection, Fault attacks  

### PDF 第 1 页

In August 2015, the cryptographic hash algorithm  KECCAK (SHA-3) was adopted by the NIST \[1\]. The  KECCAK hash function replaced the hash function SHA-2,  which had been in use since 2009. Currently, many  architecture of KECCAK have been presented and their FPGA  and ASIC implementation performances have been \[2-8\]. The  KECCAK is used in many cryptographic circuits to ensure  security.  Hence, it is an obligation to secure the KECCAK design  against fault attacks \[9\] which are based on inserting one or  more faulty data into KECCAK design to take the secure data.  This modifies the normal execution behaviour, then it causes  in creating wrong hash outputs. Hence, the cryptanalyst can  guess confidential information and analyze wrong outputs. To  secure the cryptographic KECCAK design against fault  attacks, a few numbers of countermeasures have been  presented.  In \[3\], the authors proposed a temporal-redundancy method  for fault detection for KECCAK SHA-3. This scheme requires  low hardware overhead. The authors show that, through ASIC  synthesis, the throughput and area degradations are 11.8% and  4.4% respectively.  

### PDF 第 1 页

Pei Luo et al. present in \[4\] new scheme method based on  parity checking to protect KECCAK against fault injection  attacks. They use the KECCAK arithmetical properties to  implement the parity scheme based fault detection. Moreover,  they demonstrate that its scheme is able to detect 83.6% of  random faults.  The paper is planned as follows. The specification of  KECCAK cryptographic is presented in section II. The section  III presents the details of KECCAK implementation and the  experimental synthesis. In section IV, the proposed KECCAK  scheme is presented. Section V deals with the evaluation of  fault coverage of our KECCAK design. Section VI presents  our experimental results and the performances are evaluated  from area, throughput and frequency viewpoint. Finally, in  section VII, we conclude the paper.  

### PDF 第 1 页

The KECCAK state is composed of 5×5 array. w is a length  of lane, when w  = 2n, n ∈ {1, 2, 3, 4, 5, 6} and (b = 25w).  The sponge construction is applied to KECCAK-function, so  we applied the padding operation to the initial data for  obtaining the \[r,c\] KECCAK-function with c is capacity      and r is bitrate. The intermediate variables are B\[x,y\], D\[x\]  

### PDF 第 2 页

and C\[x\]. RC\[i\] present round constants. While the rotation  offsets constants are designed R\[x,y\]. The binary cyclic shift  operation is indicated by Rot (w,r). The bit is shifted to the  position i + r. The cyclic shift R\[x,y\] illustrated in table 1.  

### PDF 第 2 页

    Table 2 show the constants rounds RC\[i\]. These values are  specified in hexadecimal number for lane size 64. The hash  function KECCAK includes 24 transformations, there are  same. The process for every round has had five steps: Chi (χ),  Theta (θ), Pi (π), Rho (ρ) and Iota (ι).  

### PDF 第 2 页

ρ and π steps:  B\[y,2 x+3 y\] = rot(A\[x,y\],r\[x,y\])                                           (2)  

### PDF 第 2 页

χ step:  A\[x,y\] = B\[x,y\] (B\[x+2,y\] and not(B\[x+1,y\])) ⊕                (3)  

### PDF 第 2 页

A. Detail implementation of KECCAK architecture  The proposed KECCAK architecture is presented in     figure 2. It consists of four modules: the Input/Output Buffer,  the Controller, the Padder Unit and the KECCAK Round.  

### PDF 第 2 页

Input/Output Buffer is the input blocks. The input message  is 1600-bit length, yet the output is 512-bit.  Controller makes the synchronization between all modules.  Padder Unit implements the padding operation where the  output is 1600-bit. The transfer of Padder output information  to the primary KECCAK module is performed via a 2-to-1  multiplexer.  KECCAK Round is the main component of proposed design.  It requires 25 clock cycles to generate the 512 bits message  digests. It includes five operations: Chi, Theta, Pi, Rho) and  Iota).  

### PDF 第 2 页

B. Experimental results and comparisons  In this section, the VHDL description language has been  used for modelling the new KECCAK design. Also it is  simulated and synthesized using ModelSim Simulator and ISE  XILINIX 14.1 respectively. The FPGA platform used is the  Virtex-5. The studied design performances are: area,  frequency, efficiency and throughput. The data throughput  and efficiency are calculated by equation 5 and equation 6  respectively.  

### PDF 第 2 页

bit frequency Throughput clock cycles × =                                               (5)  

### PDF 第 3 页

Throughput Efficiency Area =                                                       (6)  

### PDF 第 3 页

As presented in table 3, our KECCAK design requires 1388  slices for 287.4 MHz working frequency and 11.5 Gbps  throughput.  

### PDF 第 3 页

TABLE 3. FPGA KECCAK IMPLEMENTATION: RESULTS AND COMPARISON  

### PDF 第 3 页

In addition, the table 3 compares our KECCAK designs  with other works. Compared to \[8\], \[10\] and \[11\], the  proposed architecture has the highest working frequency and  the lowest area. From hardware performances viewpoint, our  architecture requires 1388 slices for 287.4 MHz working  frequency while the KECCAK design in \[11\] requires 2640  slices with 122 MHz working frequency. Although the design  in \[8\] increases the throughput compared to our work, our  design is more efficient from area and frequency viewpoint.  Therefore, our design realizes a trade-off between the  hardware performances.  

### PDF 第 3 页

The slice KECCAK half (in data path 1) are scrambled with  the KECCAK slice (in data path 2). The bit level scrambling  technique causes a robust KECCAK design. In addition, in  terms of hardware implementation, it is effortless to  implement this technique. Also, it does not augment the  implementation complexity level.  

### PDF 第 4 页

In this section the VHDL description language has been  used for modelling the original KECCAK design and our  protected KECCAK design. They are simulated by ModelSim  simulator and synthesized using ISE XILINX 14.1. The FPGA  platform used is the Virtex-5.  Table 5 illustrated the occupied slices number; throughput  (gigabits per second), frequency (megahertz), the frequency  and throughput degradations and the area overhead, for the  protected and the unprotected KECCAK implementation.  

### PDF 第 4 页

The KECCAK hash implementation without fault detection  scheme requires 1388 occupied slices for 287.4 MHz working  frequency. The protected KECCAK requires 68.37% more  occupied slices and the working frequency decreased by  1.32% compared to the original KECCAK. In addition, the  detection scheme causes throughput degradation: about 1.39%.  Thus, our proposed KECCAK design realizes a compromise  between implementation cost and KECCAK robustness.  

### PDF 第 4 页

TABLE 5. KECCAK FPGA HARDWARE IMPLEMENTATION: RESULTS AND  COMPARISON  

### PDF 第 4 页

In this work, to improve the KECCAK safety, we proposed  a new KECCAK fault detection scheme based on scrambling  technique. We discuss the robustness of the proposed  KECCAK architecture against fault attacks. We implemented  the architectures: the original and the protected KECCAK on  FPGA Virtex-5. Compared to the original implementation, our  proposed KECCAK achieves 99.995% fault coverage and  causes a very little frequency and throughput degradations.  

### PDF 第 4 页

\[1\]  Morris J. Dworkin, “Sha-3-standard:-Permutation-based-hash-and- extendable-output-functions”  Federal  Information  Processing  Standards - (FIPS-202), August 2015.  \[2\]  F. Kahri, H. Mestiri, B. Bouallegue and M. Machhout;; “High Speed  FPGA Implementation of Cryptographic KECCAK Hash Function  Crypto-Processor” in the Journal of Circuits Systems & Computers  (JCSC)  Vol.25, No.4, 2016.  \[3\]  Bayat-SarmadiSiavash,, Mozaffari-KermaniMehran,, Arash Reyhani- Masoleh,,“Efficient and Concurrent Reliable Realization of the Secure  Cryptographic  SHA  3  Algorithm”,  IEEE  Transactions,on,  Computer,Aided,Design,of,Integrated,Circuits,and,Systems,  Volume.  33(7), 2014.  \[4\]  Pei LUO,, Yunsi FEI,, Liwei ZHANG,, A. Adam Ding; "Concurrent  Error Detection for Reliable SHA-3 Design"; in the Great Lakes  Symposium on VLSI edition, pp. 39-44, 2016.  \[5\]  Athanasiou George S,, Makkas George-Paris,, Theodoridis Georgios,,  “High throughput piplined FPGA implementation of the new SHA-3  cryptographic hash algorithm”, the sixth International Symposium  CCSP, Athens, 21–23, pp. 538–541, May 2014.  \[6\]  B. Guido, D. Joan, P. Michael and V. A. Gilles “The KECCAK SHA-3  submission,Submission-to-NIST-(R3)”; csrc.nist.gov/groups/ST/hash.  \[7\]  B. Nicholas and S. sankar “Design of FPGA based encryption  algorithm using KECCAK hashing functions” in the Int. Journal  Engineering Trends Technology, pp. 2438–2441, 2013.  \[8\]  J. Yaser, T. Lo’ai, T. Hala and M. Abidalrahman “Hardware  performance evaluation of SHA-3 candidate algorithms” in the Journal  of Information Security, 2012, pp. 69–76.  \[9\]  Pei LUO,, Yunsi FEI,, Liwei ZHANG,, A. Adam Ding; “Differential  fault analysis of SHA3-224 and SHA3-256”; in the 13th Workshop  FDTC in Cryptography  , 2016.  \[10\] Kerckhof Stéphanie,, Durvaux François,, Veyrat-Charvillon Nicolas,,  

### PDF 第 4 页

Regazzoni Francesco,, Meurice de Dormale Guerric,, Standaert  François-Xavier,, "Compact FPGA implementations of the SHA-3  finalists" in the Smart Card Research and Advanced Applications”;  LNCS, Vol. 7079, pp. 217-233, 2011.  

### PDF 第 5 页

Daun SAKAI,, Allan Mariano de Souza, "Exploiting Parallelism on  Keccak:FPGA and GPU Comparison"; in the Parallel and Cloud  Computing, 2013, vol. 2(1), p. 1-6.    

