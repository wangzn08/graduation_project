# A novel VLSI architecture for Walsh-Hadamard transform

[PDF](../../../references/RM/R065-2010.pdf) · SHA-256 5c53cc01316e4e67c6b3626ad44a57540d3bbc2f23dc6533a693d6cebd41db85

共 3 个表格区域、9 行、36 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R065-P002-T01 · PDF 第 2 页 · Table I

Table I: Truth table for S, S*

[原表](R065-P002-T01.png) · 提取方式 pdf_text

| 行号 | String of ‘X’ | S | S* |
| --- | --- | --- | --- |
| R065-P002-T01-R001 | as it is | 0 | 1 |
| R065-P002-T01-R002 |  | 1 | 0 |
| R065-P002-T01-R003 | as it is | 0 | 0 |

## R065-P003-T01 · PDF 第 3 页 · Table II

Table II: Comparison of device utilization for different

[原表](R065-P003-T01.png) · 提取方式 pdf_text

| 行号 | Table II: Logic Utilization Number of | Comparison Available | of architectures. \[2\] (SA) | device \[3\] | utilization for \[5\] | different Proposed architecture |
| --- | --- | --- | --- | --- | --- | --- |
| R065-P003-T01-R001 | occupied | 5120 | 529 | 186 | 400 | 320 |
| R065-P003-T01-R002 | Slice Flip | 10240 | 496 | 183 | 289 | 200 |
| R065-P003-T01-R003 | input LUTs | 10240 | 769 | 249 | 408 | 427 |

## R065-P003-T02 · PDF 第 3 页 · Table III

Table III: comparison of implementation result for

[原表](R065-P003-T02.png) · 提取方式 pdf_text

| 行号 | Table Different Architectures | III: comparison Frequency (MHz) | of different Nos. of clock cycles to compute (8×8) image matrix block | implementation architectures. Power (mW) | result Throughput (ns) | for Power Latency Product (nJ) |
| --- | --- | --- | --- | --- | --- | --- |
| R065-P003-T02-R001 | \[2\] (SA) | 60.09 | 256 | 427 | 4260.09 | 2732.8 |
| R065-P003-T02-R002 | \[3\] | 121.37 | 296 | 395 | 2438.74 | 2923.0 |
| R065-P003-T02-R003 | \[5\] | 53.63 | 64 | 534 | 1193.47 | 854.4 |

## 正文指标与公式原文

### PDF 第 1 页

1,2School of VLSI Technology, Bengal Engineering and Science University,  Shibpur, Howrah-711103, West Bengal, India.  3,4 Department of Information Technology, Bengal Engineering and Science University,   Shibpur, Howrah-711103, West Bengal, India.  E-mail: sudip_etc@yahoo.co.in, s_talapatra@rediffmail.com, santipmaity@it.becs.ac.in,  rahaman_h@it.becs.ac.in    

### PDF 第 1 页

Abstract  In this paper, a novel VLSI architecture for one dimensional  Walsh-Hadamard transform (WHT) is proposed. The core of  the architecture is the HVMA (Hadamard Vector Merging  Adder) that adds the products of input data words and  transform (Hadamard) matrix elements in parallel using a  (4:2) compressor based carry-save tree structure. The core  also exploits the Hadamard matrix’s property of equal  distribution of +1 and -1 in all rows and columns, except for  the first row and the first column.The VLSI implementation  of the architecture for transforming an (8×8) image block  using Field Programmable Gate Array (FPGA) results in  clock frequency of 101 MHz, and power consumption of  424 mW. The energy consumption, calculated as power- latency product, is 678.4 nJ, which is 20.6% lower than the  existing architecture with the minimum value reported in the  literature. The throughput for a (8×8) block is 633.66ns  which is 46.9% lower than the fastest architecture.  

### PDF 第 1 页

1. Introduction    Discrete Walsh-Hadamard belongs to the family of  orthogonal transform and is being used widely in several  image and signal processing applications, namely satellite  radar altimetry, speech processing, error correction, code  division multiple access, digital watermarking to the typical  newer applications like gate in quantum information  processing  and quantum cryptography \[1\]. Real integer  valued kernel, symmetric matrix with orthogonal rows and  columns and ascending sequency analogous to Fourier  transform  makes  it  attractive  in  several  diverse  applications\[8\]\[9\]\[10\]. Real time implementation of these  applications  demands development of efficient hardware  implementation and quite a large number of architectures for  Fast Walsh Hadamard Transform have also been proposed  in the literature \[2\] \[3\] \[5\] \[7\].   In \[2\], authors proposed a systolic architecture (SA)  based on Baugh-Wooley multiplication (BWM) algorithm  for 1D Fast WHT. The time-complexity and the area of the  structure are  n(N + 1)T and 2N, respectively, where T is the  clock cycle fixed by the total gate delay of the BWM  multiplier. In \[3\], the same principle is extended from \[2\]  and the architecture has been parallelized and pipelined in  order to achieve high throughput rates. Its time complexity  

### PDF 第 1 页

and area complexity are O (2(W+1)) and O (2N/2),  respectively. The work reported in \[5\] is an extension of \[4\].  Here the authors proposed a radix-2 fast algorithm for  SCHT (Sequency-ordered complex Hadamard Transform)  based on decimation-in-sequency (DIS) decomposition  method. This architecture achieves a full hardware  utilization  and  requires  only  log2  N  modified  adder/subtracters and 2(N-1) complex data stores for an N- point SCHT. The existing architectures suffer from high  values of power-latency product which shows the energy  consumption is more and is not suitable for energy efficient  design intended for real time applications.  Walsh-Hadamard matrix has 50% elements +1 and 50%  elements -1, in all rows (columns) except the first row  (column) with all elements +1. This property, we call here,  as ‘balanced property’. However, none of the above  mentioned architectures exploit ‘balanced property’ of  Walsh-Hadamard matrix which has been utilized here to  design an energy efficient architecture. This ‘balanced  property’ and the parallel addition of products/vectors using  (4:2) compressor trees, called here as Hadamard vector  merging adder (HVMA)  significantly reduces power- latency product with respect to the other existing works.      The rest of the paper is organized as follows.  Section 2 discusses briefly the proposed algorithm for  HVMA architecture. Section 3 presents datapath and  controller. Experimental results are reported in section 4  while conclusion is drawn in section 5.  

### PDF 第 1 页

2. Proposed Algorithm for HVMA Architecture    The schematic of Fig.1 represents the proposed algorithm,  where the width of the input pixel is 8 bits  and is  represented in signed 2’s complement form. Bit ‘0’ to bit ‘6’  represent the magnitude and 7th bit represents the sign bit.  The symbols (P0-P7) represent 11 bits sign extended 2’s  complement  representation  of  input  pixel  after  multiplication with the elements of Walsh-Hadamard (WH)  matrix. In our architecture, the WH matrix elements are  stored in a ROM (Read Only Memory) named as Hrom.  Hrom (i, j)  is the elements of  WH matrix of  ith  row and jth  column, where i , j = 0,1,2,3,4,5,6,7. In Hrom(i,j) , ‘-1’ is  represented by ‘1’ and ‘+1’ is represented by ‘0’. Since we  are adding 8 pixels, each one with 8 bits resolution, the  transformed data corresponds to resolution of 11 bits. To  accomplish this, the sign bit of P0 to P7 is extended upto  10th bit position.  

### PDF 第 2 页

We are extending the sign bit using string of 1s and S*(i,j)  as shown in Fig. 1. S*(i,j) represents the output of X-NOR  operation between Hrom (i, j) and  x(j,i)(7)  as shown in Fig.  2. For negative value of pixel (results from multiplication of  pixel value and Hadamard matrix), x(j,i)(7) = ‘1’, otherwise   x(j,i)(7) = ‘0’. When x(j,i)(7) = ‘1’, the 1’s complement is  achieved in hardware by passing this value through an  inverter as shown in Fig. 2. To obtain 2’s complement, we  add S= ‘1’ in the LSB and also add S*(i,j)= ‘0’ at the 8th bit  position. The value of X is either ‘0’ or ‘1’. Table I shows  the truth table for  S and S*. Fig. 3 shows the  interconnection of ‘W’ numbers  of  4:2 compressor cells in  a 4:2 compressor block. Fig. 4 shows a single 4:2  compressor cell.To reduce the computational complexity we  can precompute the sum of all strings of 1s and  S  separately. Table I shows that ‘S’=1 when the elements of  WH matrix is (-1) during multiplication of single row of  WH matrix with input column vector. In 0th row of WH  matrix, all are positive terms, so sum of all ‘S’ = 0. In rows  1-7, 50% terms are (+1) and 50% terms are (-1), so sum of  all ‘S’=4.  The total number of strings of 1’s in Fig. 1 (as shown  within dotted rectangular box) is 8. Addition of these, results  a value of ‘11100000000000’. Since the width of the final  result will be 11 bits, we can discard the bits above 10th bit  position. Hence, the value for the sum of strings of 1s  becomes ‘00000000000’. On the other hand, sum of all ‘S’  is ‘00000000Z00’. Here Z= ‘0’,for row 0 and Z= ‘1’ for  rows 1-7. So, adding both the values of sum of strings of 1s  and sum of all S, we get the compensating value of  “00000000Z00” which is added in the STAGE -4 of this  algorithm.The datapath and controller of the design is  briefly   discussed in the next section.    Table I: Truth table for S, S*  

### PDF 第 2 页

3. Datapath and Controller     Top level block diagram of  Fast WHT  architecture for  (8x8) image matrix block is shown in Fig. 5. It consists of a  controller, Hrom (8x8) and datapath. Detailed architecture  of the data path is shown in Fig.6. The following signals that  are used in the data path are mentioned below with their  functionality:-  i) CPU i/f – CPU interface.  

### PDF 第 2 页

4. Experimental Results     This section presents experimental results of synthesis under  the following constraints and conditions:    Class of Device: Virtex2, Device:2v1000-6fg456;   Voltage for synthesis & Post P&R STA: 1.5 V;   Temp.: 250 C;   IO type: LVCMOS (2.5 V);   Current driving capacity: 12 mA;  The programming language used is VHDL and the FPGA is  Xilinx based. The simulation is done in Modelsim.      Table II compares the device utilization of different  architectures which are heterogeneous in terms of their  input-output configurations and their computing processes.  Synthesis results show that proposed architecture occupies    59.68% fewer Slice flip flops, 39.51% fewer  occupied  slices and 44.47% fewer  4-input LUTs  than \[2\]. When  compared with \[5\], the proposed architecture occupies 20%  fewer number of occupied slice and 30.8% fewer slice flip  flops but the number of 4-input LUTs is increased by 4.7% .  To compare the computing speed of these architectures, the  throughput is defined as the time interval for computing  transform of a (8×8) matrix of bytes starting from the  application of the first byte till the output of the complete  sixty fourth transformed word, as shown in Table III. The  FPGA implementation of the architecture, for N=8, results  in clock frequency of 101 MHz, power consumption of 424  mW. The energy consumption, calculated as power-latency  product, is 678.4 nJ, which is 20.6% lower than the  architecture \[5\] having the minimum value reported so far.  The throughput for a (8×8) block is 633.66ns which is  46.9% lower than the fastest architecture \[5\].  The power is calculated with SDF (standard delay  format) annotated to design netlist at 40 MHz for simulation  of input (8x8) image matrix block with 8 bits per pixel. The  power latency product is calculated as (power × cycle  latency × clock period) for the proposed and the reference  architectures in Table III. Due to high power consumption,  the maximum operating frequency is less than the maximum  achievable frequency but at any operating frequency subject  to the   constraint of maximum frequencies of \[2\],\[3\],\[5\] and  proposed, the energy consumption is the least.       

### PDF 第 3 页

  In Table II and III the results for \[2\],\[3\],\[5\] are the   reimplementation results by us.    Table III: comparison of implementation result for  different architectures.    

### PDF 第 3 页

5. Conclusion and Scope of Future Work  This paper proposes a novel VLSI architecture of Walsh- Hadamard transform with HVMA as the core of the  architecture. Implementation results show that the proposed  architecture outperforms existing implementations in key  performance metrics like throughput and power-latency  product. Current work is going on to extend this architecture  for image and video watermarking.     

### PDF 第 3 页

6. References    \[1\]   A.Aung, B.P.Ng, and S.Rahardja, “ Performance of  SCHT sequences in asynchronous CDMA system,”  IEEE commun.Lett. , Vol.11, no.8,        pp.641-643,    Aug.2007.  \[2\]   A.Amira, A.Bouridane, P.Milligan and M.Roula,  “Novel FPGA implementations of Walsh-Hadamard  transforms for signal rocessing”, IEE Proceedings.  Vision,Image and Signal Processing,  Vol. 148,No. 6,  pp. 377-383,2001.  

### PDF 第 3 页

\[3\]   Abbes Amira, Shrutisagar Chandrasekaran, “Power  Modeling and Efficient FPGA Implementation of FHT  for Signal Processing”, IEEE Trans. Very Large Scale  Integration (VLSI) System, Vol. 15, No. 3, pp. 286- 295, 2007.  \[4\]   Aye Aung, Boon Poh Ng, and  Susanto Rahardja,  “Sequency-  Ordered  Complex  Hadamard  Transform:Properties, Computational Complexity and  Applications”, IEEE Trans. Signal Processing, Vol.  56, No. 8, pp. 3562-3571, 2008.  \[5\]   Guoan Bi, Aye Aung, and Boon Poh Ng, “Pipelined  Hardware Structure for Sequency-Ordered Complex  Hadamard Transform”, IEEE Signal Processing  Letters, Vol. 15, pp. 401-404, 2008.  \[6\]   M.Lukac and M.Perkowski, “Evolving quantum  circuits using genetic algorithm”,in   proc. NASA/DOD  conf.Evolvable Hardw., pp. 177-185, 2002  \[7\]    Bogdan J.Falkowski, Shixing Yan, “Fixed Sign Walsh  Transform and Its Iterative Hardware Architecture”,  IEEE  International  Symposium  Circuits  and  System(ISCAS), Vol-1,pp 484-487, 2005.  \[8\]    Rafael C.Gonzalez, Richard E. Woods, “Digital Image  Processing” Second Edition, Pearson Education,  (2005).  \[9\] Anil K. Jain, “Fundamentals of Digital Image  Processings”,Pearson  Education, (2003).  \[10\]  K.G. Beauchamp, “Applications of  Walsh and Related  Functions”, New York :    Academic,1984.                                                    

### PDF 第 3 页

Number of 4  input LUTs    10240    769    249    408    427  Equivalent  gate count      8,713    3,481    5,446    4,755  

### PDF 第 3 页

Nos. of  clock   cycles to   compute  (8×8)   image  matrix  block  

