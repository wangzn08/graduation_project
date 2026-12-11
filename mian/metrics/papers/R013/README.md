# An optimal hardware implementation of the KECCAK hash function on virtex-5 FPGA

[PDF](../../../references/HASH/R013-2019.pdf) · SHA-256 4f0a2fc8fe2586f638a1f9e1ebacd3a9ac1e044357a50c669e1c1748fa55faee

共 3 个表格区域、34 行、30 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R013-P003-F01 · PDF 第 3 页 · Table 1

TABLE 1.

[原表](R013-P003-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R013-P003-F01-R001 | The constants RC\[z\] are the round constants. |
| R013-P003-F01-R002 | The following table determines their values in |
| R013-P003-F01-R003 | hexadecimal notation for lane size 64 and shown in |
| R013-P003-F01-R004 | TABLE 1. |
| R013-P003-F01-R005 | TABLE I. RC CONSTANT VALUES |
| R013-P003-F01-R006 | RC \[0\] 0x0000000000000001 RC \[12\] 0x000000008000808B |
| R013-P003-F01-R007 | RC \[1\] 0x0000000000008082 RC \[13\] 0x800000000000008B |
| R013-P003-F01-R008 | RC \[2\] 0x800000000000808A RC \[14\] 0x8000000000008089 |
| R013-P003-F01-R009 | RC \[3\] 0x8000000080008000 RC \[15\] 0x8000000000008002 |
| R013-P003-F01-R010 | RC \[4\] 0x000000000000808B RC \[16\] 0x800000000000808B |
| R013-P003-F01-R011 | RC \[5\] 0x0000000080000001 RC \[17\] 0x8000000000000080 |
| R013-P003-F01-R012 | RC \[6\] 0x8000000080008081 RC \[18\] 0x000000000000800A |
| R013-P003-F01-R013 | RC \[7\] 0x8000000000008081 RC \[19\] 0x800000008000000A |

## R013-P003-T01 · PDF 第 3 页 · Table I

TABLE I.

[原表](R013-P003-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R013-P003-T01-R001 | TABLE 1. |
| R013-P003-T01-R002 | TABLE I. RC CONSTANT VALUES |
| R013-P003-T01-R003 | RC \[0\] 0x0000000000000001 RC \[12\] 0x000000008000808B |
| R013-P003-T01-R004 | RC \[1\] 0x0000000000008082 RC \[13\] 0x800000000000008B |
| R013-P003-T01-R005 | RC \[2\] 0x800000000000808A RC \[14\] 0x8000000000008089 |
| R013-P003-T01-R006 | RC \[3\] 0x8000000080008000 RC \[15\] 0x8000000000008002 |
| R013-P003-T01-R007 | RC \[4\] 0x000000000000808B RC \[16\] 0x800000000000808B |
| R013-P003-T01-R008 | RC \[5\] 0x0000000080000001 RC \[17\] 0x8000000000000080 |
| R013-P003-T01-R009 | RC \[6\] 0x8000000080008081 RC \[18\] 0x000000000000800A |
| R013-P003-T01-R010 | RC \[7\] 0x8000000000008081 RC \[19\] 0x800000008000000A |
| R013-P003-T01-R011 | RC \[8\] 0x000000000000008A RC \[20\] 0x8000000080008081 |
| R013-P003-T01-R012 | RC \[9\] 0x0000000000000088 RC \[21\] 0x8000000000008080 |
| R013-P003-T01-R013 | RC \[10\] 0x0000000000008082 RC \[22\] 0x0000000080000001 |

## R013-P005-T01 · PDF 第 5 页 · Table II

TABLE II.

[原表](R013-P005-T01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R013-P005-T01-R001 | TABLE II. | COMPARISON | RESULTS OF | KECCAK -512 | ON VIRTEX 5 |
| R013-P005-T01-R002 | \[11\] | 4793 | 317.11 | 12.68 | 2.71 |
| R013-P005-T01-R003 | \[7\] | 1702 | 389 | 18.7 | 10.99 |
| R013-P005-T01-R004 | \[12\] | 1647 | 137.01 | 2.39 | 1.45 |
| R013-P005-T01-R005 | \[13\] | 1192 | 223 | 5.35 | 4.49 |
| R013-P005-T01-R006 | \[8\] | 1388 | 287.39 | 11.50 | 8.28 |
| R013-P005-T01-R007 | \[3\] | 240 | 301 | 7.224 | 30.1 |
| R013-P005-T01-R008 | \[14\] | 2573 | 285 | 5.70 | 2.21 |

## 正文指标与公式原文

### PDF 第 1 页

1Information Processing Laboratory, Hassan II Mohammedia-Casablanca University {fatimazahraa.assad, fadwa.elotmani fettachmohamed,  }@gmail.com  2 Information Treatment and Modeling, Laboratory Hassan II  Mohammedia-Casablanca University {atragha@yahoo.com}      Abstract— Security has become a very demanding  parameter in today’s world of speed communication, one of the  methods to ensure information integrity is the use of hash  function which generates a stream of bytes (hash) which must  be unique. The Keccak hash function is one of more than fifty  candidates accepted by NIST for the SHA-3 hash function  competition. In this article, an optimal implementation of this  function will be presented.  This implementation intended to  reducing circuit complexity, and increasing performance  hardware implementations of this cryptographic hash function.  The proposed design is coded in VHDL and implemented on  Virtex 5 FPGA.  

### PDF 第 1 页

A secure cryptographic hash function must have two  important properties: it should be irreversible and it should be  collision free. However, many previous hash functions and  cryptographic hash functions, such as SHA-0, SHA-1,  RIPEMD, MD4, MD5, and HAVAL, have been found  vulnerable to pre-image and collision attacks and should not  be used because of their weaknesses \[1\].  

### PDF 第 1 页

Attacks successive presenting fragilities found in  functions of hash as MD5, SHA-0, SHA-1 and SHA-2  stimulated the scientific community to search a successor  more robust and secure. For this reason, the national institute  of standards and technology (NIST) has organized SHA-3  competition which the winner of this competition was the  keccak hash function. It should be stressed that Keccak is  based on a new structure called sponge construction where  random permutations are repeated with a wide data bus.and  

### PDF 第 1 页

has thus a quite different structure from hash functions that  belong to the MD4 family, such as SHA1 and SHA-2.  

### PDF 第 1 页

In this paper, we propose a new architecture of the keccak  representing a trade-off between speed and area. The main  challenge is to implement the design with most suitable  available resources keeping a balance between area and  throughput constraints. The designs were coded using VHDL  language and for the hardware implementation, a XILINX  Virtex- 5 FPGA was used.  

### PDF 第 1 页

FPGAs are the best known leading reconfigurable  platform for hardware implementation \[2\]. All modern Xilinx  FPGAs are equipped with Configurable Logic Blocks (CLBs)  that contain not only Look-Up-Tables (LUTs) but also  dedicated hardware resources, such as Fast Carry Chain logic,  MUXCY and XORCY gates. These resources can be  effectively utilized to speed up the operation of cryptographic  hash algorithms with minimum area resources\[1\].  

### PDF 第 1 页

The remainder of this paper is organized as follows.  Section 2 presents related works. In Section 3, we provide  keccak specifications. Section 4 presents the proposed  implementation. Section 5 provides a comparison between our  results and the results of the previous works. The conclusion  is given in Section 6.  

### PDF 第 1 页

Due to of the importance and the utility of the hardware  implementations of the hash functions, several previous works  have proposed various architectures of the Keccak hash  functions on FPGA.  These implementations could be divided  into two main streams high-speed implementations and  compact implementations. The first category of these  implementations are optimized for compact designs by  merging Rho, Pi and Chi steps of the algorithm into a single  step \[3\] \[4\] also others techniques are used to decrease the area  consumption. The second category of implementations are  optimized for high frequency by  using pipeline techniques or  parallelism \[5\] \[6\]. We can also consider a third category that  combine the two previous categories, where the designs allow  a trade-off between speed and area consumption \[7\] \[8\] Our  work could be classified in the last category where it tries to  keep a balance between the maximum frequency and the area  constraints.  

### PDF 第 2 页

Unlike SHA-1 and SHA-2, SHA-3 does not rely upon the  Merkle–Damg°ard construction. Rather, the hash function  depends on a sponge construction, where random  permutations are repeated with a wide data bus. The sponge  construction contains of two phases:  

### PDF 第 2 页

For the two phases a similar function is being utilized as  appeared in figure 1, this function is named Keccak-f. Figure  1 shows how the sponge construction peruses in the input  blocks pi, and how the outputs block z j are generated. The  sponge construction permits arbitrary-length outputs z0… zn.  \[9\]  

### PDF 第 2 页

There are four principal cryptographic hash function of  SHA-3 family, called SHA3-224, SHA3-256, SHA3-384, and  SHA3-512 \[10\]  

### PDF 第 2 页

Generally, SHA-3 comprises of 24 rounds, each round is  sub-divided into five steps: θ (Theta), ϱ (Rho), π (Pi), χ (Chi)  and ι (Iota). the mathematic formulas of each one of the 5  permutations functions are given below.\[10\]  

### PDF 第 2 页

0 ≤ x < 5 and 0 ≤ z < w  

### PDF 第 2 页

0 ≤ x < 5 and 0 ≤ z < w  

### PDF 第 2 页

0 ≤ x < 5, 0 ≤ y < 5 and 0 ≤ z < w  

### PDF 第 2 页

 0 ≤ t ≤ 23 and 0 < z < w  

### PDF 第 2 页

0≤x<5, 0≤y<5 and 0≤z<w  

### PDF 第 2 页

AND A’ ((x + 2)  

### PDF 第 2 页

0≤x<5, 0≤y<5 and 0≤z<w  

### PDF 第 3 页

The following table determines their values in  hexadecimal notation for lane size 64 and shown in         TABLE 1.   

### PDF 第 3 页

  The purpose of this work is to implement in an optimal  way the KECCAK (SHA-3) hash function. The hardware  architecture of the KECCAK hash function is shown in  fig.2.The proposed design treated the message block from the  beginning until the generation of the hash value including the  padding part. This design can be divided into 3 parts  preprocessing unit, a processing unit, and a control unit as  shown in fig.2.  

### PDF 第 3 页

Unlike a number of works, our design treated the message  block from the beginning until the generation of the hash  value including the padding Unit. Additionally, it did not  depend on any FPGA resources such as Digital signal  processors (DSPs)) and did not use any software aid or any  dedicated interfaces.  Firstly, the processed message must be padded. The  padding consists of adding a predetermined bit string as  indicated by “pad10*1” rule (Eq. 1), at first annexes a single  1 bit and afterward it adds the minimum number of 0 bits  pursued by a single 1 bit, so the length of the result is a  multiple of r.  

### PDF 第 3 页

After the process of padding, the padded message must be  cut into blocks of a similar size, the underneath formula is  utilized so as to get a 1600 bits data, that will be changed over  in this way to a state data = (Block xor r) ||C.  

### PDF 第 3 页

And finally, the 1600-bit data will be converted into 3  dimensional arrays (state) by applying the following equation.  

### PDF 第 3 页

The output of the Mux is forwarded to the compression  functions which is the fundamental part of KECCAK.  Throughout this phase, the computation part of the algorithm  will be done. This module consists of 24 processing rounds of  the compression function. The mathematical formulas of these  permutations are given above (Section II). Toward the end of  the round a register is used in order to synchronize the data  path, the result of each round is put away in this register, this  component is controlled by two signals that are fed as inputs  into the core: clock and reset.   

### PDF 第 4 页

The output from the register block is forwarded to 1×2  demultiplexer so as to be operated the twenty-four rounds,  When Ctrl_DMux is low, the demultiplexer select the  feedback data and at high, the DMux will choose the input of  truncating block. the input of truncating block is selected for  the last round and the feedback data for other twenty-three  rounds.  

### PDF 第 4 页

And as it referenced already the data path is controlled  using the Control Unit which is implemented using an FSM.  This FSM is used to control and synchronize the tasks of the  different modules of SHA-3 core.   

### PDF 第 4 页

Table 2 shows a comparison between the proposed design  with some previous works in terms of Area, Frequency,  Throughput (TP) and throughput per area (TPS) or efficiency  for FPGA implementation on Virtex 5.  

### PDF 第 5 页

The throughput is obtained by using the following equation   Eq. 3      

### PDF 第 5 页

Device:xc5vlx110-1ff1760  References  Area  (slices)  Frequency  (MHz)  Throughpt  (Gbps)  Efficiency  (Mbps/slices)  \[11\]  4793  317.11  12.68  2.71  \[7\]  1702  389  18.7  10.99  \[12\]  1647  137.01  2.39  1.45  \[13\]  1192  223  5.35  4.49  \[8\]  1388  287.39  11.50  8.28  \[3\]  240  301   7.224  30.1  \[14\]  2573  285  5.70  2.21    Our Results   1304  312.98  7.511  5.75  

### PDF 第 5 页

    To implement and synthesize the proposed design we  opted for Xilinx ISE design suite 12.1 This design  accomplishes a greatest operating frequency at 312.98 MHz  on virtex 5 which is one of the most elevated of the previous  proposed architectures, with output of 512 bit per 24 clock  cycle gives a throughput of 7.511Gbps on Virtex-5 devices. In  terms of area consumption Keccak design requires 1304 slices  on virtex 5. \[15\] are focused on improving the speed  (throughput ) of keccak by increasing the number of clock  cycles needed to produce a hash value, while the work  presented in this paper presents a trade-off between the  maximum frequency and the occupied area. And in order to  ameliorate the throughput, Athanasiou et al. in  \[7\] proposed  a two-staged pipelined architecture,this implementation  achieve a higher frequency than our implementation ,but our  design requires less area than \[7\].  

### PDF 第 5 页

As it can be seen, the proposed implementation of  KECCAK achieves a  significant results comparing with the  previous published works in term of maximum frequency  comparing to existing FPGA implementations on virtex 5,   it  allows us to design data paths of SHA-3 with minimum  resources and higher clock frequencies. So accordingly, our  implementation permits a trade-off between the maximum  frequency and the area occupied by the function.  

### PDF 第 5 页

This work has as objective to implement the recent hash  function SHA-3. This architecture permits a tradeoff between  zone utilization and frequency. we are basically diminishing  circuit complexity for increasing the performance of the  algorithm. We reported the performance values of our  implementations in terms of area, frequency, throughput and  efficiency and compared them with the implementations  already done. This went described in VHDL and implemented  in a FPGA Virtex 5.  

### PDF 第 5 页

\[1\]  D.-S. Kundi, A. Aziz, and K. Latif, “Resource Efficient  Implementation of the Keccak, Skein & JH Algorithms on a  Reconfigurable Platform,” no. 1, p. 18, 2016.  \[2\]  “7 Series FPGAs Configurable Logic Block User Guide (UG474),” p.  74, 2016.  \[3\]  A. Arshad, D.-S. Kundi, and A. Aziz, “Compact implementation of  SHA3-512 on FPGA,” in 2014 Conference on Information Assurance  and Cyber Security (CIACS), Rawalpindi, Pakistan, 2014, pp. 29–33.  \[4\]  A. Akin, A. Aysu, O. C. Ulusel, and E. Savaş, “Efficient hardware  implementations of high throughput SHA-3 candidates keccak, luffa  and blue midnight wish for single- and multi-message hashing,” in  Proceedings of the 3rd international conference on Security of  information and networks - SIN ’10, Taganrog, Rostov-on-Don,  Russian Federation, 2010, p. 168.  \[5\]  H. Mestiri, F. Kahri, M. Bedoui, B. Bouallegue, and M. Machhout,  “High throughput pipelined hardware implementation of the  KECCAK hash function,” in 2016 International Symposium on Signal,  Image, Video and Communications (ISIVC), Tunis, Tunisia, 2016, pp.  282–286.  \[6\]  F. D. Pereira, E. D. M. Ordonez, I. D. Sakai, and A. M. de Souza,  “Exploiting Parallelism on Keccak: FPGA and GPU Comparison,”  Cloud Co mputing, p. 6, 2013.  \[7\]  G. S. Athanasiou, G.-P. Makkas, and G. Theodoridis, “High  throughput pipelined FPGA implementation of the new SHA-3  cryptographic hash algorithm,” in 2014 6th International Symposium  on Communications, Control and Signal Processing (ISCCSP),  Athens, Greece, 2014, pp. 538–541.  \[8\]  F. Kahri, H. Mestiri, B. Bouallegue, and M. Machhout, “High Speed  FPGA Implementation of Cryptographic KECCAK Hash Function  Crypto-Processor,” J CIRCUIT SYST COMP, vol. 25, no. 04, p.  1650026, Apr. 2016.  \[9\]  C. Paar and J. Pelzl, Understanding Cryptography: A Textbook for  Students and Practitioners. Berlin, Heidelberg: Springer Berlin  Heidelberg, 2010.  \[10\] M. J. Dworkin, “SHA-3 Standard: Permutation-Based Hash and  Extendable-Output Functions,” National Institute of Standards and  Technology, NIST FIPS 202, Jul. 2015.  \[11\] H. Mestiri, F. Kahri, B. Bouallegue, and M. Machhout, “An Efficient  Hardware Implementation of KECCAK Algorithm,” vol. 3, no. 12, p.  5, 2017.  \[12\] T. Honda, H. Guntur, and A. Satoh, “FPGA implementation of new  standard hash function Keccak,” in 2014 IEEE 3rd Global Conference  on Consumer Electronics (GCCE), Tokyo, Japan, 2014, pp. 275–279.  \[13\] M. Sundal and R. Chaves, “Efficient FPGA Implementation of the  SHA-3 Hash Function,” in 2017 IEEE Computer Society Annual  Symposium on VLSI (ISVLSI), Bochum, Germany, 2017, pp. 86–91.  \[14\] G. Provelengios, P. Kitsos, N. Sklavos, and C. Koulamas, “FPGA- based Design Approaches of Keccak Hash Function,” in 2012 15th  Euromicro Conference on Digital System Design, Cesme, Izmir,  Turkey, 2012, pp. 648–653.  \[15\] S. El Moumni, M. Fettach, and A. Tragha, “High throughput  implementation of SHA3 hash algorithm on field programmable gate  array (FPGA),” Microelectronics Journal, vol. 93, p. 104615, Nov.  2019.    

