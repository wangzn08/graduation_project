# FPGA-based Design Approaches of Keccak Hash Function

[PDF](../../../references/HASH/R002-2012.pdf) · SHA-256 a3c1d10175042a159f1307f3c5928fab8fc693c4628df33bd9f69c66613d18fa

共 2 个表格区域、10 行、41 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R002-P004-T01 · PDF 第 4 页 · Table I

TABLE I.

[原表](R002-P004-T01.png) · 提取方式 pdf_text

| 行号 | measurement a Architectures | 512-bit data TABLE I. Device: Slices | output was EXPERIMENTAL XC5VSX240T - Clock Cycles | used. RESULTS 2FF1738 Freq (MHz) | Throughput (Gbps) |
| --- | --- | --- | --- | --- | --- |
| R002-P004-T01-R001 | Keccak | 2573 | 25 | 285 | 5,70 |
| R002-P004-T01-R002 | Kec_DSP | 3176 | 25 | 58 | 1,16 |
| R002-P004-T01-R003 | Kec_DSP2 | 3009 | 384 | 334 | 0,43 |
| R002-P004-T01-R004 | Kec_Pip | 2326 | 49 | 306 | 3,12 |

## R002-P005-T01 · PDF 第 5 页 · Table II

TABLE II.

[原表](R002-P005-T01.png) · 提取方式 pdf_text

| 行号 | TABLE II. Archite Technology ctures | HARDWARE Slices | PERFORMANCE Clock Cycles | COMPARISONS Freq (MHz) | Throughput (Gbps) |
| --- | --- | --- | --- | --- | --- |
| R002-P005-T01-R001 | Proposed V5 | 2573 | 25 | 285 | 5,70 |
| R002-P005-T01-R002 | \[10\] V5 | 444 | 5160 | 265 | 0,07 |
| R002-P005-T01-R003 | \[11\] V6 | 188 | 1896 | 285 | 0,08 |
| R002-P005-T01-R004 | \[12\] V6 | 1043 | 24 | 231 | 10,25 |
| R002-P005-T01-R005 | \[13\] V4 | 2024 | 25 | 143 | 6,07 |
| R002-P005-T01-R006 | \[14\] 0,13 m | - | 24 | 250 | 10,67 |

## 正文指标与公式原文

### PDF 第 1 页

    Abstract—Keccak hash function has been submitted to SHA-3  competition and it belongs to the final five candidate functions.  In this paper FPGA implementations of Keccak function are  presented. The designs were coded using HDL language and  for the hardware implementation, a XILINX Virtex-5 FPGA  was used. Some of the proposed implementations use DSP48E  blocks in order to accelerate the designs execution. So,  comparisons between the proposed designs in terms of time  performance and FPGA resources are given in order to  examine the efficiency of the using DSP48E blocks. Also,  comparisons with previous published works are provided.  

### PDF 第 1 页

Keywords- SHA-3 competition, Keccak hash function,  DSP48E, VIRTEX-5 FPGA  

### PDF 第 1 页

It is well known that the old fashion hash functions  standards are candidates for attacking using up to date  cryptanalysis methods. A good example of this assumption is  Secure Hash Algorithm-1 (SHA-1) \[1\] that it has attacked  some years ago \[2\]. As well SHA-2 \[3\] standard functions  are designed with similar philosophy as SHA-1 function, so  is a possible subject for an attack. The National Institute of  Standard and Technology (NIST) have been organized a  public competition to develop a new cryptographic hash  function standard \[4\] (call SHA-3) that will replace the SHA- 2 standard.   

### PDF 第 1 页

Keccak \[5\] hash function has been submitted to SHA-3  competition and it belongs to the final five candidate  functions. In this paper FPGA implementations of Keccak  hash function are presented. Many FPGA vendors have  further increased the proposition of utilizing FPGAs for DSP  applications by providing specialized programmable logic  blocks for DSP operations. Xilinx has developed FPGA  

### PDF 第 1 页

devices such as Virtex-4, Virtex-5, Virtex-6 and Virtex-7  devices, with logic blocks named Xtreme DSP appropriate  for DSP applications. This block provides improved  flexibility and utilization, application efficiency and overall  low power consumption. In simpler terms, a DSP48 block is  a  multiplier  and  multiply-accumulator  with  several  specialized features such us multiply add, three-input add,  barrel shift, wide-bus multiplexing, magnitude comparator,  bit-wise logic functions, pattern detect, and wide counter  provided in a dedicated circuit. In this work FPGA-design  considerations were given in the sense of using or not using  the DSP48 \[6\] (DSP48E is the name of Xtreme DSP in  Virtex-5 FPGA) slice in a VIRTEX-5 \[7\] device. This work  can easily extend to any device that uses similar slices such  as Virtex-6 and Virtex-7 family devices.   

### PDF 第 1 页

Firstly, for the I/O interface, NIST requires the candidate  algorithms to support at least four different output lengths n  ∈ (224, 256, 384 and 512). According to the desired output  length, the algorithm uses two parameters for the sponge  construction. These two input parameters are the bitrate r and  capacity c.  

### PDF 第 1 页

In order to obtain the sponge the input data are padded  according to “pad10*1” rule and then follows some  inversions per byte. More specifically, initially attached two  

### PDF 第 3 页

there are five XORed columns. Then, those five columns are  left-rotated for one bit and XORed again with the results  from previous XOR operations. Finally, the data from the  last XOR operations are driven to a finally XOR stage with  the component  input lanes. In  component 50 XOR of  64-bit logic gates are used in total. The hardware architecture  of the  component is shown in Figure 2.   

### PDF 第 3 页

given from Keccak specifications. Note that the mapping in  P component is different from the standard one. Lane \[0\]\[0\]  is depicted at the center of the 2D array since x, y parameters  takes the values with the sequence (3,4,0,1 and 2).  

### PDF 第 4 页

In Figure 3 the implementation of X component for a  single row is given. Since there are five rows of five lanes,  the X component uses 25 NOT, 25 AND and 25 XOR of 64- bit logic gates. The next component, I, implement a XOR  operation between the first lane (1599 1536) and the round  constant value. These values are fixed and are given from the  function specifications. At the end of the round a register is  used in order to synchronize the data path. The design needs  one clock cycle to operate one round. This means that the  hash value will be ready after twenty five clock cycles. The  last component is the Truncating component which simply  truncates its input data to the hash output desired length.  Also applies the inverse procedure of padding, as described  previously.  

### PDF 第 4 页

The first technique uses DSPs slices (the implementation  is symbolized as Kec_DSP). With this technique better time  performance of the FPGA implementations were achieved.  The major scope was to examine if this method is  appropriate for high throughputs in Keccak implementation.  The component’s name is DSP48E \[6\] and it has an I/O  interface with two inputs of 48-bit each of them, one output  and also some control signals. The DSP48E could be useful  for many digital signal procedures. However, in the proposed  implementation the DSP48E was used in order to implement  

### PDF 第 4 页

In addition, the DSP48E provide the capability for internal  pipelining stages. So, it is possible to choose the pipelining  mode from one to four pipelining levels. After some  experiments three pipelining levels were used. This is  because the best tradeoff between area and time performance  was achieved. This implementation is symbolized as  Kec_DSP2.  

### PDF 第 4 页

In the last design some instructions by the Xilinx's \[9\] are  adopted for high performance designs. According to Xilinx  rules a FPGA design should used only synchronized control  signals. In addition, the control signals such as reset signals  should avoided (when is possible). Resets signals were used  only were really necessary and also all control signals into  counters  and  registers  were  synchronized.  The  implementation in this case is symbolized as Kec_Sync.  

### PDF 第 4 页

The designs were implemented and synthesized with  Xilinx ISE 11 tool. The target FPGA device was  XC5VSX240T-2FF1738. The measurements were focused in  design output throughput and the consumed FPGA area  resources. In Table 1 the measurements results from the  proposed architectures are shown. In DSP implementations  were used 201 DSP48E components. For the throughput  measurement a 512-bit data output was used.  

### PDF 第 4 页

(Gbps)  Keccak  2573  25  285  5,70  Kec_DSP  3176  25  58  1,16  Kec_DSP2  3009  384  334  0,43  Kec_Pip  2326  49  306  3,12  Kec_Sync  2517  25  278  5,56    In first row the measurements the FPGA resources of the  hardware implementation (Figure 1) are shown. This design  achieves a maximum operating frequency at 258 MHz. With  output of 512-bit per 25 clock cycles gives a throughput of  

### PDF 第 5 页

5,70 Gbps which is the highest of all proposed architectures.  The second row shows the results for the time performance  for the Kec_DSP implementation. The operating frequency  is decreased up to 58 MHz. In this case a reduction of  throughput up to 1,16 Gbps was measured. Kec_DSP2 is the  implementation were used the inner pipelining technique of  three levels through the DSP components. This increases the  operating frequency at 334 MHz but also increases the clock  cycles of execution algorithm. With 512-bit output per 384  clock cycles we have the lowest throughput from all  architectures at 0.43 Gbps. The Kec_pip implementation  achieves a high operational frequency of 306 MHz but also  doubles the execution clock cycles. As a result a reduction of  throughput at 3,12 Gbps was achieved. Finally, the  Kec_Sync architecture achieves a frequency at 278 MHz  however reduce the execution clock cycles. So in  synchronous implementation has been achieved the second  best throughput at 5,56 Gbps. As a result for algorithms with  very low complexity such as Keccak neither the technique  with DSP component nor the technique with synchronous  control signals achieves high time performance.  

### PDF 第 5 页

In terms of area consumption Keccak design requires  2573 slices. On architectures that use DSP components the  hardware requirements are increased at 3176 slices for  Kec_DSP design and 3009 slices for Kec_DSP2 design.  This is explained by the fact that DSP48E component has  48-bit inputs length and each of lane has a size of 64-bit. So  to use DSP48E components each of lane should be split into  two smaller component that will fit in DSP48E component.  As a result it is increased the circuit complexity and the  hardware requirements are increased. The other two  architectures have small reductions in FPGA resources. The  Kec_Pip design uses 2326 slices. Finally, the Kec_Sync  design also achieves a low area reduction. This decrement is  explained by the fact that the circuit complexity is reduced  since less control signals are used.  

### PDF 第 5 页

In the Table II, the measurements results from other  hardware implementation \[10-15\] in comparison with the  better proposed architecture are given. For the throughput  measurements some of the implementations use the input  throughput. For the calculation of internal throughput the  length of input Block in bits is used instead of the data  output length that used in the proposed implementations.   

### PDF 第 5 页

The design in \[10\] achieves an operating frequency at  265 MHz with low area consumption. But needs 2573 clock  cycles so, the throughput is very low at 0,07 Gbps.  Similarly, the implementation in \[11\] has a small throughput  at 0,08 Gbps because needs 1896 clock cycles. In terms of  hardware resources has the lowest value with 188 slices and  with 285 MHz operating frequency. Then in \[12\] use a  block size of 1088-bit for the internal data rate computation.  So this implementation achieves an input throughput at  10,25 Gbps in 24 clock cycles with 231 MHz operating  frequency. With the same block size the implementation \[13\]  has an input throughput of 6,07 Gbps with 143 MHz  operating frequency. Also, this design has hardware  requirements of 2043 slices. The next design \[14\] is an ASIC  

### PDF 第 5 页

implementation that uses a 0,13 m CMOS technology with  CMR8SF-RTV standard cell library. This design achieves an  input throughput up to 10,67 Gbps with block size of 1024- bit and 250 MHz operating frequency. The last design \[15\] is  also an ASIC implementation on a standard 0,13 m CMOS  technology. The goal of this implementation was a  lightweight version of Keccak because of it has a low input  throughput at 4,4 Mbps with block size of 1088-bit and 0,1  MHz operating frequency.   

### PDF 第 5 页

Keccak hash function hardware implementations are  described in this paper which has been implemented by  means of a Virtex-5 FPGA device. The design approaches  include the usage of DSP blocks which result in the minimal  use of traditional user logic such as look-up tables (LUTs),  pipelining which result the increase of time performance and  a combination of the two techniques. The experimental  results prove that the Keccak implementations is a very good  solution for applications with high throughput demands and  also the use of DSP block is a inefficient method in design  with low complexity demands.   

### PDF 第 5 页

\[1\] SHA-1 Standard, National Institute of Standards and Technology  

### PDF 第 5 页

(NIST), Secure Hash Standard, FIPS PUB 180-1, 1995, available on  line at www.itl.nist.gov/fipspubs/ fip180-1.htm  \[2\] Xiaoyun Wang, Yiqun Lisa Yin, and Hongbo Yu, “Finding collisions  

### PDF 第 5 页

in the full SHA-1,” 25th Annual Int. Cryptology Conference-  CRYPTO 2005, Santa Barbara, California, USA, August 14-18, 2005,  LNCS 3621, 2005.   \[3\] Secure Hash Standard (SHS), National Institute of Standards and  

### PDF 第 5 页

Technology (NIST), FIPS PUB 180-3, 2008, available on line at  http://csrc.nist.gov/publications/fips/fips180-3/fips180-3_final.pdf   \[4\] National  Institute  of  Standard  and  Technology  (NIST),  “Cryptographic hash algorithm competition”, 2007, available on line  at http://www.nist.gov/itl/csd/ct/hash_competition.cfm  

### PDF 第 5 页

(Gbps)  Proposed  V5  2573  25  285  5,70  \[10\]  V5  444  5160  265  0,07  \[11\]  V6  188  1896  285  0,08  \[12\]  V6  1043  24  231  10,25  \[13\]  V4  2024  25  143  6,07  \[14\]  0,13 m  -  24  250  10,67  \[15\]  0,13 m  -  24  0,1  4,4 Mbps  

### PDF 第 6 页

\[5\] Guido Bertoni, Joan Daemen, Michaël Peeters and Gilles Van  

### PDF 第 6 页

at  http://www.xilinx.com/support/documentation/user_guides/ug193.pdf  \[7\] Xilinx,  Virtex-5  FPGAs,  available  on  line  at  http://www.xilinx.com/support/documentation/virtex-5.htm   \[8\] Guido Bertoni, Joan Daemen, Michaël Peeters and Gilles Van  

### PDF 第 6 页

Assche, “On the indifferentiability of the sponge construction”,  Advances in Cryptology ̄  Eurocrypt 2008, Lecture Notes in  Computer Science, vol. 4965, Springer, 2008.   \[9\]  Brian Philofsky, “HDL Coding and design practices for improving  Virtex-5 utilization, performance, and power”, Xcell Jounal, Issue 59,  Four Quarter 2006, Xilinx.   \[10\] Guido Bertoni, Joan Daemen, Michaël Peeters and Gilles Van  

### PDF 第 6 页

Francesco Regazzoni, Guerric Meurice de Dormale, François-Xavier  Standaert, “Compact FPGA implementations of the five SHA-3  finalists”, 10th IFIP Smart Card Research and Advanced Applications  

### PDF 第 6 页

2011 (CARDIS 2011), Leuven, Belgium, pp. 217-233, September 14- 16, 2011.  \[12\] Kashif Latif, M Muzaffar Rao, Arshad Aziz and Athar Mahboob,  

### PDF 第 6 页

“Efficient hardware implementations and hardware performance  evaluation of SHA-3 finalists”, NIST Third SHA-3 Candidate  Conference, Washington D.C., March 22-23, 2012.   \[13\] Abdulkadir Akin, Aydin Aysu, Onur Can Ulusel, Erkay Sava	,  

### PDF 第 6 页

“Efficient hardware implementations of high throughput SHA-3  candidates Keccak, Luffa and Blue Midnight Wish for single- and  multi-message hashing”, NIST 2nd SHA-3 Candidate Conference,  Santa Barbara, August 23-24, 2010.  \[14\] Xu Guo, Meeta Srivastav, Sinan Huang, Dinesh Ganta, Michael B.  

### PDF 第 6 页

Henry,  Leyla  Nazhandali  and Patrick  Schaumont,  “Silicon  implementation of SHA-3 finalists: BLAKE, Grostl, JH, Keccak and  Skein”, ECRYPT II Hash Workshop 2011, Tallinn, Estonia, 19-20  May 2011.   \[15\] Elif Bilge Kavun and Tolga Yalcin, “A lightweight implementation of  

### PDF 第 6 页

Keccak hash function for radio-frequency identification applications”,  Radio Frequency Identification: Security and Privacy Issues, Lecture  Notes in Computer Science, 2010, Volume 6370/2010, 258-269.  

