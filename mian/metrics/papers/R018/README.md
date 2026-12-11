# A High-Speed KECCAK Architecture Resistant to Fault Attacks

[PDF](../../../references/HASH/R018-2020.pdf) · SHA-256 47448c91f41af93a90d27d80850bf02e9821abe81b42cbe835652cbb296e0400

共 5 个表格区域、23 行、33 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R018-P002-T01 · PDF 第 2 页 · Table 1

TABLE 1.     KECCAK FPGA IMPLEMENTATION

[原表](R018-P002-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R018-P002-T01-R001 | family and the results in terms of Area, Frequency, |
| R018-P002-T01-R002 | Throughput and Efficiency are presented in table 1. |
| R018-P002-T01-R003 | TABLE1.K KECCAKFPGAIMPLEMENTATION |
| R018-P002-T01-R004 | Area Frequency Throughput Efficiency |
| R018-P002-T01-R005 | Design |
| R018-P002-T01-R006 | (Slice) (MHz) (Gbps) (Mbps/Slice) |

## R018-P003-F01 · PDF 第 3 页 · Table 3

TABLE 3.     PROPOSED KECCAK FAULT DETECTION

[原表](R018-P003-F01.png) · 提取方式 pdf_text

| 行号 | the results Type of | are presented TABLE 3. Faults | in table 3. PROPOSED KECCAK FAULT Fault Undetected fault | DETECTION coverage (%) Detected fault |
| --- | --- | --- | --- | --- |
| R018-P003-F01-R001 | Single-bit |  | 0.658 | 99.342 |
| R018-P003-F01-R002 |  | N = 2 | 0.33 | 99.67 |
| R018-P003-F01-R003 |  | N = 3 | 0.076 | 99.924 |
| R018-P003-F01-R004 |  | N = 4 | 0.018 | 99.982 |
| R018-P003-F01-R005 |  | N = 5 | 0.009 | 99.991 |
| R018-P003-F01-R006 |  | N = 6 | 0.003 | 99.997 |
| R018-P003-F01-R007 |  | Random | 0.004 | 99.996 |

## R018-P003-T01 · PDF 第 3 页 · Table 2

TABLE 2.     KECCAK SEQUENCE FAULT DETECTION

[原表](R018-P003-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R018-P003-T01-R001 | presented in table 2. |
| R018-P003-T01-R002 | TABLE 2. KECCAK SEQUENCE FAULT DETECTION |
| R018-P003-T01-R003 | Clock cycles Detection process KB1,j KB2,j |
| R018-P003-T01-R004 | 1 Data loading |
| R018-P003-T01-R005 | CR1← RPR |
| R018-P003-T01-R006 | Even cycles Hash Re-Hash |
| R018-P003-T01-R007 | EF2←CR2 ⊕ ROR |

## R018-P004-T01 · PDF 第 4 页 · Table 4

TABLE 4.     PROPOSED KECCAK FAULT DETECTION SCHEME IMPLEMENTATION: RESULTS

[原表](R018-P004-T01.png) · 提取方式 pdf_text

| 行号 | Design KECCAK without | TABLE 4. PROPOSED KECCAK Area (Slice) (Overhead) | FAULT DETECTION SCHEME Frequency (MHz) (Overhead) | IMPLEMENTATION: RESULTS Throu. (Gbps) (Degradation) | Efficiency (Mbps/Slice) (Degradation) |
| --- | --- | --- | --- | --- | --- |
| R018-P004-T01-R001 |  | 1350 | 252.4 | 10.1 | 7.658 |

## R018-P004-T02 · PDF 第 4 页 · Table 5

TABLE 5.     PROPOSED KECCAK FAULT DETECTION SCHEME IMPLEMENTATION: COMPARISON (decrease is denoted by using ‘-’ sign).

[原表](R018-P004-T02.png) · 提取方式 pdf_text

| 行号 | detection scheme TABLE 5. PROPOSED Design | (18.15%) KECCAK FAULT Fault coverage (%) | DETECTION SCHEME Area | (55.625%) IMPLEMENTATION: COMPARISON Overhead Frequency | (-20.56%) (decrease is denoted % Throughput | (-32.76%) by using ‘-’ sign). Efficiency |
| --- | --- | --- | --- | --- | --- | --- |
| R018-P004-T02-R001 | \[6\] | 99.996 | 66.66 | -1.75 | -1.77 | -38.59 |
| R018-P004-T02-R002 | \[7\] | 99.995 | 68.37 | -1.32 | -1.39 | -41.43 |

## 正文指标与公式原文

### PDF 第 1 页

Hassen Mestiri1,2,3, Imen Barraj4,5 and Mohsen Machhout3  

### PDF 第 1 页

1 Prince Sattam Bin Abdulaziz University, College of Computer Engineering and Sciences, Department of Computer  

### PDF 第 1 页

3 Electronics and Micro-Electronics Laboratory, Faculty of Sciences of Monastir, University of Monastir, Tunisia,  

### PDF 第 1 页

5 Higher Institute of Computer Science and Multimedia of Gabes, University of Gabes, Tunisia   

### PDF 第 1 页

Abstract— The hash KECCAK algorithm has been proposed  by the cryptographic architect with the goal to improve the hash  security and the design hardware performances. The KECCAK  hash algorithm has been implemented in the cryptographic  circuits to ensure the hash security. It is become the standard  hash algorithm used to determinate the information integrity.  To protect the KECCAK hardware implementation against the  fault attacks, a few numbers of fault detection schemes have  been proposed. The fault attacks consist to create an erroneous  KECCAK message to extract the hash secure data. In this  paper, a new fault detection scheme based on modifying the  KECCAK architecture is presented where the KECCAK round  is divided into two blocks. We explain the  details  implementation of each blocks. The security simulation results  demonstrate that our scheme reaches 99.995% fault coverage.  In addition, the proposed scheme has been evaluated from  viewpoint FPGA hardware implementation. The efficiency, the  throughput, the frequency and the area have been evaluated and  it is shown that our proposed scheme leads high frequency  overhead and minimum area overhead compared to the  previous work.  

### PDF 第 1 页

The KECCAK cryptographic hash algorithm was adopted  by the NIST in August 2015 \[1\]. It replaced the SHA-2 which  had been in use since 2009. Presently, the KECCAK  algorithm is implemented in cryptographic circuits to ensure  hash security and its performances have been evaluated \[2-8\].  

### PDF 第 1 页

In \[8\] the authors presented a KECCAK error detection  scheme based on parity checking. They implement their  scheme using VHDL and simulate the fault attack security at  gate level to obtain the fault coverage. The security results  show that this scheme achieves 89.89% fault coverage.   

### PDF 第 1 页

The paper is organized as follows: Section 2 present the  proposed KECCAK design and its hardware implementation  results. In Section 3, we present the KECCAK fault detection  scheme. Section 4 deals with the proposed architecture fault  attack coverage. In Section 5, the hardware FPGA  implementation performances are compared and discussed.  Finally, in Section 6, we conclude the paper.  

### PDF 第 1 页

The proposed hardware pipelined architecture of  KECCAK algorithm is shown in figure 1. This architecture  consists of five modules which Input Buffer, Padder Unit,  Control Unit, KECCAK Round and Output Buffer.  

### PDF 第 1 页

• Input  Buffer  is  implemented  to  ensure  the  communication between the KECCAK Round and the  input external modules.  • Padder Unit: implements the inversions per byte  execution and the padding operation. This module has  a 1600-bit output which is the KECCAK sponge  function. The data communication from the Padder  Unit to the KECCAK primary components is driving  using a multiplexer 2-to-1.  • The Control Unit is implemented to ensure the  synchronization of the data communication between  all KECCAK modules.  • KECCAK Round is the main KECCAK module which  requires 24 clock cycles to execute the 512-bit message  digests. Each current KECCAK Round requires the  output of the previous round as well as the constant  value RC to produce the hash output.  • Output Buffer is implemented to ensure the  communication between the KECCAK Round and the  output external modules.  

### PDF 第 2 页

The proposed KECCAK Round includes five operations  as shown in figure 1. The five operation are Theta, Rho, Pi,  Chi and Iota.  

### PDF 第 2 页

• Chi component χ: it consists of five rows of five lanes  and implements 25 XOR, 25 AND and 25 NOT of 64- bit logic gates.  

### PDF 第 2 页

• IOTA component ι: this component performs XOR  operation between the first lane (1599-1536) and the  round constant value.  

### PDF 第 2 页

As seen in figure 1, the KECCAK round consists of two  registers. The first register is implemented after the π  component where the KECCAK critical path is divided into  two equivalent parts. The second register is inserted at the  KECCAK round output. It must be noted that implementing  those registers in the hash path resulting in increased the  maximum frequency.  

### PDF 第 2 页

As seen in figure 2, the processing of message (i) and the  padding of message (i+1) are executed simultaneously which  allows reducing the clock cycles number and increasing the  data processing.  

### PDF 第 2 页

The proposed design has been modeled using VHDL  hardware language, simulated and synthesized with  ModelSim simulator and XILINX ISE respectively. The  hardware implementation was performed on FPGA Virtex-5  family and the results in terms of Area, Frequency,  Throughput and Efficiency are presented in table 1.  

### PDF 第 2 页

# # bit frequency Throughput clock cycles × =                                         (1)  

### PDF 第 2 页

Throughput Effeciency Area =                                                   (2)  

### PDF 第 2 页

The KECCAK FPGA implementation takes 1350 slices  for 252.4 MHz frequency. This proposed design achieves 10.1  Gbps throughput for 7.658 Mbps/Slice efficiency.  

### PDF 第 2 页

The KECCAK-512 round processing is executed in 24  times to perform the input message. The critical path of  KECCAK round is divided into two part using a stage register.  As presented in figure 3, 4 registers are presented.  

### PDF 第 3 页

The Round Output Register (ROR) and Round Pipeline  Register (RPR) store the output hash and the intermediate hash  values respectively, while the two comparator registers (CR1  and CR2) are implemented for comparison. The first  KECCAK block round (KB1,j) computes the intermediate hash  message using the input round and then stores it in the RPR.  However, The second KECCAK block round (KB2,j)  computes the hash output using intermediate message and  then stores it in the ROR. Where j is the round number.  

### PDF 第 3 页

The KB1,j and KB2,j should be have equivalent critical  path. The registers (RPR, ROR, CR1, CR2) are loaded in each  clock cycle to execute the hash and the detection procedure as  presented in table 2.  

### PDF 第 3 页

Clock cycles  Detection process  KB1,j  KB2,j  

### PDF 第 3 页

Even cycles CR1← RPR  EF2←CR2 ⊕ ROR  Hash  Re-Hash 

### PDF 第 3 页

Odd cycles  CR2← ROR  EF1←CR1 ⊕ RPR  Re-Hash  Hash  

### PDF 第 3 页

• The CR1 is loaded in even clock cycles and the CR2 is  loaded in odd clock cycles to store up the message  output and to perform the error checking.  

### PDF 第 3 页

• The error checking of KB1,j is performed in odd clock  cycles. Yet, the detection fault in KB2,j is executed in  even clock cycles.  

### PDF 第 3 页

As seen in table 2 and figure 3, each KECCAK block  round operations should switch exchange between the hash  and re-hash processing at each clock cycle.  The 1st error checking will be executed in the 3rd cycle  when the first KECCAK block output, in the hash process is  compared to the first block output in the re-hash execution.  The KECCAK processing will perform 49 clock cycles to  execute all the 24 KECCAK round.  

### PDF 第 3 页

The faults have been injected exhaustively in all possible  location:  •  In all KECCAK block round (KB1,j and KB2,j)  •  In the pipeline registers (RPR and ROR) and  comparator registers (CR1 and CR2)  

### PDF 第 3 页

We first analyzed our scheme robustness against the  single-bit faults where the fault is randomly injected into a  single bit in one of the possible location. The security  simulations are performed using 2,000,000 single faults and  the results are presented in table 3.  

### PDF 第 3 页

Random  0.004  99.996    The detected faults percentage is calculated as the division  of the detected faults number by the single-bit faults number.  As presented in table 3, the percentage of the undetected  single-bit fault is 0.658%, however the majority single-bit  faults part is detected: about 99.342%. The undetected fault  will be occurred if the same single fault is injected twice in the  same location at one clock cycle.      

### PDF 第 3 页

In the second simulation, we analyzed the KECCAK  robustness against the multiple-bit faults where the injected  faults affect more than one bit. The security simulations are  performed using 6 tests different by the multiplicity of fault  (N) where each test consists of 2,000,000 multiple faults and  the fault coverage are presented in table 3.  

### PDF 第 4 页

In order to evaluate our detection scheme in terms of  hardware implementation cost, our KECCAK without fault  detection scheme and KECCAK with fault detection scheme  have been implemented on Xilinx Virtex-5 FPGA. The two  architectures have been simulated and synthesized using  ModelSim and Xilinx ISE respectively. The hardware FPGA  implementation results are presented in table 4.  

### PDF 第 4 页

As seen in Table 4, the KECCAK without fault detection  scheme requires 1350 occupied slices for 252.4 MHz maximal  frequency. However, the KECCAK with fault detection  scheme increases the maximal frequency by 55.625% and  causes 18.15% area overhead than the unsecured KECCAK  architecture.  

### PDF 第 4 页

We also compared our protected KECCAK hardware  performances with some previous works for hardware  implementation and the results are shown in table 5.  

### PDF 第 4 页

Compared to \[6\], \[7\] and \[8\], our proposed KECCAK  architecture has the highest frequency, the minimum  efficiency degradation and the minimum area overhead. From  a fault detection viewpoint, our detection scheme achieves  99.995% fault coverage. The scheme proposed in \[7\] achieves  99.996% fault coverage and marginally affects the throughout  and the frequency of the unprotected KECCAK, however it  has the highest area overhead, about 68.37%.   

### PDF 第 4 页

Although the detection scheme proposed in \[6\] marginally  affects working frequency and the throughput of the original  KECCAK implementation, it causes 38.59% efficiency  degradation and more than three times area overhead as the  proposed design.   

### PDF 第 4 页

In this paper, in order to increase the KECCAK robustness  against the fault injection attacks, we proposed a new fault  detection scheme based on the architecture modification. The  proposed scheme has been evaluated using FPGA platform  and security simulation. The experimental results show that  our design increases the frequency by 55.625% than the  original implementation and the fault coverage achieves  99.996%. Compared to previous works, the proposed scheme  frequency overhead is higher and the area overhead is lower  than its counterparts.  

### PDF 第 4 页

\[1\] Morris  J.  Dworkin,  “Sha-3-standard:-Permutation-based-hash- andextendable-output-functions” Federal Information Processing  Standards - (FIPS-202), August 2015.  \[2\] T. N. Dat, K. Iwai, T. Matsubara, T. Kurokawa, “Implementation of  high speed hash function Keccak on GPU”, International Journal of  Networking and Computing, 9(2), pp. 370-389, 2019.  \[3\] A.  Sideris,  T.  Sanida,  M.  Dasygenis,  “High  Throughput  Implementation of the Keccak Hash Function Using the Nios-II  Processor” Technologies 8(1),15, 2020.  \[4\] F. Assad, F. Elotmani, M. Fettach, A. Tragha, “An optimal hardware  implementation of the KECCAK hash function on virtex-5 FPGA” the  International Conference on Systems of Collaboration Big Data,  Internet of Things & Security (SysCoBIoTS), March 2020  \[5\] M. M. Wong, J. Haj-Yahya, S. Sau, A. Chattopadhyay, “A New High  Throughput and Area Efficient SHA-3 Implementation”, IEEE  International Symposium on Circuits and Systems (ISCAS), May 2018  \[6\] F. Kahri, H. Mestiri, B. Bouallegue, M. Machhout, “Fault Attacks  Resistant Architecture for KECCAK Hash Function”, Journal of  Advanced Computer Science and Applications, 5(8), pp. 237-243,  2017.  \[7\] H. Mestiri, F. Kahri, B. Bouallegue, M. Marzougui  M. Machhout,  “Efficient Countermeasure for Reliable KECCAK Architecture against  Fault Attacks” Proceedings of the IEEE International Conference on  Anti-Cyber Crimes (ICACC), March 2017.  \[8\] P. Luo, C. Li, Y. Fei, “Concurrent Error Detection for Reliable SHA-3  Design”, the International Great Lakes Symposium on VLSI  (GLSVLSI), August 2016.  \[9\] A.  Purnal,  V.  Arribas,  L.  De  Meyer,”Trade-offs  in  Protecting Keccak Against  Combined  Side-Channel  and  Fault  Attacks”, : Constructive Side-Channel Analysis and Secure Design,  LNCS, volume 11421, pp. 285-302, 2019.  \[10\] A.  Maldini, N, Samwel, S,  Picek, L, Batina, “Optimizing  Electromagnetic Fault Injection with Genetic Algorithms”, Automated  Methods in Cryptographic Fault Analysis, Springer, pp. 281-300, 2019.  

