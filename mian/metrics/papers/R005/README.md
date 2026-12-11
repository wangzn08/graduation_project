# Compact implementation of SHA3-512 on FPGA

[PDF](../../../references/HASH/R005-2014.pdf) · SHA-256 259c1050b2b02dbe58f7a8d2c6d5fd7f7e65581375fc47748142581430aea78b

共 2 个表格区域、9 行、41 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R005-P002-F01 · PDF 第 2 页 · Table I

TABLE I.

[原表](R005-P002-F01.png) · 提取方式 pdf_text

| 行号 | and finally message and TABLE | squeezing Z is the I. X=3 | stage as hash output. THE CYCLIC FOR X=4 | shown in During SHIFT KECCAK X=0 | Fig. 1, OFFSETS X=1 | where M is the initialization phase, ”R(X, Y)” X=2 |
| --- | --- | --- | --- | --- | --- | --- |
| R005-P002-F01-R001 | Y=2 | 25 | 39 | 3 | 10 | 43 |
| R005-P002-F01-R002 | Y=1 | 55 | 20 | 36 | 44 | 6 |
| R005-P002-F01-R003 | Y=0 | 28 | 27 | 0 | 1 | 62 |
| R005-P002-F01-R004 | Y=4 | 56 | 14 | 18 | 2 | 61 |
| R005-P002-F01-R005 | Y=3 | 21 | 8 | 41 | 45 | 15 |

## R005-P004-T01 · PDF 第 4 页 · Table II

TABLE II.

[原表](R005-P004-T01.png) · 提取方式 pdf_text

| 行号 | low as compared to our utilized TABLE II. Implementation | compact COMPARISON RESULTS Devices Area | design as OF Frequency (MHz) | these KECCAK-512 TP (Gbps) | designs TPS |
| --- | --- | --- | --- | --- | --- |
| R005-P004-T01-R001 | Our Design | Virtex-5 240 | 301.02 | 7.224 | 30.1 |
| R005-P004-T01-R002 | S. Kerckhof et al. \[6\] | V6 188 | 285 | 0.08 | 0.425 |
| R005-P004-T01-R003 | A. Akin et al. \[7\] | V4 2024 | 143 | 6.07 | 2.99 |
| R005-P004-T01-R004 | Kris Gaj et al \[8\] | V5 1229 | 238.4 | 1.0805 | 0.879 |

## 正文指标与公式原文

### PDF 第 1 页

2014 Conference on Information Assurance and Cyber Security (CIACS)    

### PDF 第 1 页

Department of Electrical Engineering   National University of Sciences and Technology   Islamabad, Pakistan  1aliaarshad@pnec.nust.edu.pk, 2shahwar@pnec.nust.edu.pk, 3arshad@nust.edu.pk         Abstract— In this work we present a compact design of newly  selected Secure Hash Algorithm (SHA-3) on Xilinx Field  Programable Gate Array (FPGA) device Virtex-5. The design is  logically optimized for area efficiency by merging Rho, Pi and  Chi steps of algorithm into single step. By logically merging these  three steps we save 16 % logical resources for overall  implementation. It in turn reduced latency and enhanced  maximum operating frequency of design. It utilizes only 240  Slices and has frequency of 301.02 MHz. Comparing the results  of  our  design  with  the  previously  reported  FPGA  implementations of SHA3-512, our design shows the best  throughput per slice (TPS) ratio of 30.1.  

### PDF 第 1 页

A cryptographic hash function is a deterministic process  whose input is arbitrary random block of data and produces an  output of fixed size, which is known as the (Cryptographic)  hash value. These functions were initially introduced to  provide specific security requirements and integrity. Recent  secure hash algorithms were found Susceptible to attacks  including MD5, RIPEMD, SHA-0, SHA-1 and SHA-2 \[1\]. The  longterm security of these algorithms was uncertain, which led  to requirement of new cryptographic hash function. Therefore  National Institute of Standards and Technology (NIST)  announced Keccak algorithm as new secure hash algorithm  (SHA-3) in the year 2012 \[2\] and announced as Federal  Information Processing Standard Publication (FIPS PUB) 202  in April, 2014 \[3\].  

### PDF 第 1 页

FPGAs are ideal platform for the implementation of  cryptographic algorithms. Modern FPGAs are equipped with  enhanced embedded resources such as BRAMs and Digital  Signal Processing (DSP) blocks in addition to LUTs and CLBs  \[4\] that can be used to optimize the implementations. Different  implementations of secure hash algorithm (SHA-3) on FPGA  platform are reported in open literature \[5\]. The previous work  has  been  categorized  into  low-area  and  highspeed  implementations. The main challenge was to implement the  design with most suitable available resources keeping a balance  between area and throughput constraints. Different approaches  have been adopted previously for the implementation of SHA-3  depending whether it is for low-area or highspeed designs. This  paper  describes  high  throughput  compact  FPGA  implementation of SHA-3 that offers maximum possible  throughput with better device utilization in terms of TPS.  

### PDF 第 1 页

The remaining paper is organized as follows. Section 2  describes the previous work related to implementation of SHA- 3 on FPGA and section 3 gives brief overview of SHA-3  algorithm. In section 4 we present the compact hardware  implementation of SHA-3. In section 5 we give the  implementation results of our work and compare it with the  other reported implementations of SHA-3 on FPGA platform.  At the end, we provide conclusions related to our work in  section 6.   

### PDF 第 1 页

A lot of earlier work related to FPGA implementations of  the SHA-3 has been reported since 2012. Most of these  implementations \[6\], \[7\], \[8\] are optimized for high throughput  and few are known about compact designs \[9\]. In terms of area,  the design in \[6\] has the lowest hardware resources utilization  that occupies 188 slices and operates at 285 MHz frequency.  This design has very small throughput because it requires large  number of clock cycles to produce final output. The  implementation \[7\] has the throughput of 6.07 Gbps with clock  frequency of 143 MHz. The design requires 25 clock cycles  and 2024 slices to fit and reported the TPS of 2.99. The Kris  Gaj et al. \[8\] design implemented in Virtex-5 operates at the  maximum frequency of 238.4 and requires 24 clock cycles.  The throughput of this design is 1.0805 Gbps because of its  large area utilization of 1229 slices; therefore its TPS is 0.879  which is very low. The compact implementation of SHA-3  (Keccak) was published in \[9\] which reported results of SHA-3  for Virtex-6 and Spartan-6 FPGAs. They show the  implementation results for both 256-bit and 512-bit digests. We  only consider the implementation of SHA-3 on Virtex-6 for  512-bit digest which offers the frequency of 285 MHz and  throughput of 0.08 Gbps which is considerably much less than  the results presented in paper. The implementation reported in  G. Provelengios et al. \[10\] for Virtex-5 operates at the  maximum frequency of 285 MHz with high area consumption  of 2573 slices. This design needs 25 clock cycles and has the  high throughput of 5.70 Gbps but the TPS of this design is 2.21  that is very low due to high area consumption. K. Latif et al.  \[11\] gives the implementation results of Keccak-512 design  when implemented in Virtex-5, and outline the better  throughput of 6.32 Gbps because of the reduced clock cycles.  This design utilized 1197 slices and TPS of the design is 5.27.  E. Hom. et al \[12\] gives the throughput of 6.56 Gbps on  Virtex-5 and its TPS is 5.37.  

### PDF 第 2 页

Keccak is recognized as a new Secure Hash Algorithm-3  i.e. SHA-3 \[3\] announced by NIST. Gilles Van Assche, Guido  Bertoni, Michael Peeters and Joan Daemen designed and  proposed the construction of Keccak Hash function. The  Keccak-f permutation is the basic component of Keccak Hash  function and supports 224-bit, 256-bit, 384-bit and 512-bit  hash variants. It consists of number of rounds and each round  is the combination of logical operations and bit permutations.  Keccak is generated from sponge function with Keccak \[r, c\]  members. It is categorized by these additional functions i.e bit- rate (r) and capacity (c). The addition of r + c gives width of  the Keccak function permutation and is it is further limited to  values as indicated 25, 50, 100, 200, 400, 800, 1600. The  Keccak team introduced the Keccak \[1600\] function for SHA3  proposal with different values of ’r’ and ’c’. Keccak \[1600\]  was selected because of its increased number of rounds in  order to provide improved security margin. For 256-bit hash  value r = 1088 and c = 512. For 512-bit hash output, the  values of r and c are 576 and 1024 respectively. The 1600-bit  state matrix of Keccak composed of 5x5 matrixes of 64-bit  words. Initially, the message block should undergo the  inversion procedure so that last byte should come first and  first byte should become last. Every single compression  function of Keccak composed of 24 rounds and each round is  sub-divided into five steps i.e. Theta (Θ), Rho (ρ) and Pi (π),  Chi (χ), Iota (i) explained in below section.  

### PDF 第 2 页

A. Theta (Θ) Step  Theta function comprises of three equations that involves  simple XOR and bitwise cyclic shift operations. Equation (1)  involves the XOR operation between lanes (set composed of  64-bits along the constant x and y co-ordinates) of each row of  the state matrix A that results in five output lanes.  

### PDF 第 2 页

Initially left circular shift will be applied on the five output  lanes in such a way that last lane becomes first and second last  lane becomes last lane in (2). After that right circular shift will  be carried out on the lanes so that first lane becomes the last  and second lane becomes the first lane and then left circular  shift will be applied on each lane in order to change the  positions of the bits within each lane.  

### PDF 第 2 页

  (2)                      4   X   0          )  1,1\] + ROT(C\[X 1\] - C\[X = D\[X\] ≤ ≤ ⊕   Equation (3) of Theta just involves XORing between the  input state matrix and output lanes obtained from (2).   

### PDF 第 2 页

B. Rho (ρ) and Pi (π) Step  The next two steps Rho (ρ) and Pi (π) can be expressed  jointly by (4) that compute an auxiliary 5 x 5 array B from the  state array ’A’. The operation of Rho (ρ) and Pi (π) take each  of the 25 lanes of the state array ’A’, perform circular rotation  on it by the fixed number of values depending upon the ’x’ and  ’y’ co-ordinates i.e r\[x, y\] given in Table I \[3\] (called Rho (ρ)  step) and then place the above rotated lanes at the different  location in the new array B (called Pi (π) step). Note that all  the indices are taken modulo 5.  

### PDF 第 2 页

C. Chi (χ) Step  The Chi (χ) step operates on the lanes, i.e. words with 64- bits and manipulates the B array obtained in the previous Rho  (ρ) and Pi (π) step and replaces the result in the state array A.  We can say that the Chi (χ) step takes the lane at location \[x,y\]  and XOR it with the logical AND of the lane at address  location of \[x+1,y\] and the complement at location \[x+2,y\].  Following equation is illustrating the function Chi (χ).   

### PDF 第 2 页

(5)                                            4 Y X, 0            )  Y\] 2, + B\[X    AND                  

### PDF 第 2 页

D. Iota (i) Step  The Iota step is the simplest step of Keccak algoritm. It just  performs the XOR operation of predefined 64-bit constant RC  given in \[3\] with the lane at location \[0,0\] of the new state  matrix ’A’.  

### PDF 第 2 页

 The operation of Keccak hash function comprised of three  different stages i.e. first initialization followed by absorbing  and finally squeezing stage as shown in Fig. 1, where M is the  message and Z is the hash output. During initialization phase,  

### PDF 第 3 页

every single bit of state matrix ’A’ is initialized with zero. In  2nd stage i.e absorbing stage, all r-bit wide block of messages  is XORed with recent matrix state, in this way 24 rounds of  Keccak permutation are accomplished sequentially. When  absorbs every block of initial message taken as input block  comes in that sequence. Finally, in squeezing stage, matrix  state is basically truncated to attainable length of output hash  and extra bits are removed from current state matrix to achieve  desired hash length. If hash value is required more than r-bit  (bit-rate), then additional Keccak permutations are actively  achieved and further their results are awaited until hash width  attains its desired length.  

### PDF 第 3 页

In this work, we present an iterative design of SHA-3 512- bit for compact implementation as shown in Fig. 2. The  architecture has 128-bit input data just to save extra input bits.  The next block in proposed design is padder block which pads  the required number of zeros with the input data in order to  form 1600-bit state and then inversion is applied on each byte.  The output from the padder block is forwarded to 2 x 1  Multiplexer (MUX) which drives the output data from padder  to the compression-box of the architecture and selects the input  data for the first round and feedback data for other twenty three  rounds of Keccak with the help of controlling signal (Ctrl 1).  

### PDF 第 3 页

When Ctrl 1 is low, MUX select the input data and at high,  MUX will select the feedback data. First padded message is  directly copied to Reg A which previously initialized with all  zeroes and resulting bits are forward to Compression-Box (C- Box). It is basically the implementation of compression  function in SHA-3 algorithm which comprises of thetha (Θ),  rho (ρ), pi (π), chi (χ) and iota (i) step. For performance, we  logically optimized our design by implementing rho (ρ), pi (π)  and chi (χ) steps as a single step. This results in saving of  hardware resources in term of 48 slices. After completing 24  iterations, final output is forwarded to Reg B for storage in  order to synchronize the data-path. The last component in the  architecture is Truncating component where inversion per byte  is performed on the output bits and then truncated to the  desired length of hash output.  

### PDF 第 3 页

1) Theta Step (Θ): Theta step consists of three main steps  in terms of equations that mainly require bitwise XOR  operation. Equation (1) involves bitwise XOR operation  between the 64-bit lanes of each row where every lane of each  row is independent of each other so parallel operations can be  applied on these lanes. We have used conventional 64-bit  XOR operator in parallel to perform XORing between the five  lanes in each row of the state array ’A’ and results are stored  in intermediate registers. The above parallel XOR operations  makes our design fast and more efficient in terms of  performance. Second step (2) of step theta involves one bit left  circular rotation which is accompanied by simple rewiring or  replacing the bit pattern of each row, then XORed with the  previous output lanes. The results are stored in an intermediate  registers in the form of five lanes. These lanes are again  XORed with input state matrix A\[x, y\] to form new 5 x 5 state  matrix A’\[x,y\]. All the operations are done on modulo 5.    2) Integrated Rho (ρ), Pi (π) and Chi (χ) Step: The rho and  pi are basically permutations and each lane require cyclic shift  by some fixed numbers according to the value of cyclic shift  offset given in SHA-3 FIPS PUB 202. If this step is  implemented separately, we would need extra 48 slices for the  operation of rho and pi step. In order to save these slices we  have logically optimized our design by merging the rho and pi  step into the chi step. We have performed all the calculations  required in rho and pi step manually and applied cyclic shift                                                   

### PDF 第 4 页

on each lane of state matrix obtained at the output of theta step  and relocated them after calculating its new position according  to (4). For example, for X=1, and Y=2, (4) can be written as  (7).        (7)                              )  r\[1,2\] , ROT(A\[1,2\] = \]  3(2) + B\[2,2(1)                     The value of r(1,2) is 10 according to cyclic shift offset  table in FIPS PUB 202 and all the operations are done modulo  5, therefore (7) is transformed into (8).  

### PDF 第 4 页

In this way, we have performed calculations for all the  possible combinations of the state matrix and placed these  values directly in (5) of chi step. For X=1 and Y=3, (5) can be  represented as follows shown by (9).  

### PDF 第 4 页

  (9)                            )  B\[3,3\]   AND   B\[2,3\])   ((NOT B\[1,3\] = A\[1,3\]   ⊕   

### PDF 第 4 页

Putting the values of B\[1, 3\], B\[2, 3\] and B\[3, 3\] in (9).  

### PDF 第 4 页

  (10)                                                     )  ,15) ROT(A\[2,3\]   AND                 

### PDF 第 4 页

We have performed all the cyclic rotations manually and  placed the results in (10) and then XOR, NOT and AND  operations are applied on them.  

### PDF 第 4 页

The above logical optimization technique allow us to  minimize the resources by 16 % that results in enhanced  performance of our design. The diagrammatic view of  integrated Rho, Pi and Chi step is shown in Fig. 3. It shows the  implementation of integrated rho, pi and chi step, it can be  easily seen that Rho and Pi permutations are applied directly  during the implementation of Chi step by simple re-wiring.  

### PDF 第 4 页

3) Iota (i): In Iota (i) step, we have used conventional 64  bit XOR operator to perform XORing between the least  significant 64-bits of state array and round constant RC. The  values of round constant are fixed and different for every  round. These round constants are stored in registers.    

### PDF 第 4 页

The designs has been implemented and verified on Xilinx  ISI Design Suite, System Edition 14.6 tool. The targeted  device for the implementation was a Xilinx Virtex 5  (xc5vlx330t- 2ff1738). We have implemented and tested each  step of SHA- 3 as an individual module. These modules were  instantiated in the main code of our design to examine its  results in detail. Result outputs and behavior of design is  verified by giving the pre-defined test vectors defined in SHA- 3 FIPS PUB 202 \[3\] against standard SHA-3 output for testing  and validation. Table II shows the implementation results of  above SHA-3 hash core in terms of Area, Frequency,  Throughput (TP) and throughput per area (TPS) in terms of  slices. The maximum operating frequency achieved is 301.02  MHz with a throughput of 7.224 Gbps design takes 240 CLB  slices(1%) and 24 clock cycles are required to reach final hash  value.  

### PDF 第 4 页

We have compared our proposed design results with  previously reported FPGA based hardware designs of SHA-3  in open literature in terms of area, frequency, throughput (TP)  and throughput per slices (TPS) in Table II. Our main focus  was to utilize minimum area resources in our design with  sufficient TP, so that best TPS would be achieved. There is  always a tradeoff between area utilization and TP, therefore  we have taken another parameter TPS to judge the efficiency  of the designs.  

### PDF 第 4 页

The design reported in S. Kerckhof et al. \[6\] is utilizing  minimum number of area resources and needs 2154 number of  clock cycles for final hash value, that results in less TP as  compared to other designs. Also the TPS of this design is  0.425 that is again less than the other results reported in the  table.  

### PDF 第 4 页

The TP reported by A. Akin et al. \[7\] and Kris Gaj et al.  \[8\] is better than the previous designs but requires much more  hardware resources. The TPS of these designs are 2.99 and  0.879 respectively which is very low as compared to our  design. The designs reported in K.Latif et al. \[11\] and  E.Hom.  et al. \[12\] shows the better TPS of 5.27 and 5.37  which is still  low as compared to our  compact design as these designs  utilized  

### PDF 第 4 页

Fig. 3. Integrated Rho, Pi and Chi.  

### PDF 第 5 页

        utilized large number of slices. The above comparison shows  that our design is better than previously reported FPGA  implementations in terms of TP and TPS as our design  provides best TPS of 30.1.  

### PDF 第 5 页

In this work we have presented the design for compact  hardware implementation of SHA3-512. We tried to keep  balance tradeoff between area and throughput where our  design presents best possible results both in term of area and  throughput as compared to previous reported results. Our  logical optimization by merging the three transforms i.e. rho,  pi and chi in to single transform and by exploring maximum  parallelism in the algorithm are contributing factor. This  optimization results in overall reduced latency which  significantly enhanced the system performance.  

### PDF 第 5 页

REFERENCES    \[1\] X. Wang, D. Feng, X. Lai, and H. Yu, “Collisions for hash functions  md4, md5, haval-128 and ripemd,” IACR, August 2004.  \[2\] National Institute of Standards and Technology (nist), “Cryptographic  hash algorithm competition,” 2007.  \[3\] FIPS-202, “Federal information processing standards publication fips- 202, secure hash algorithm-3 (sha-3),” 2014.  \[4\] Xilinx, “Virtex 2.5 V field programmable gate arrays”.  \[5\] F.R. Henrquez, A.D. Prez, N.A. Saqib, and C.K. Koc, Cryptographic  Algorithms on Reconfigurable Hardware. Signals and Communication  Technology, Springer, 2007.  \[6\] S. Kerckhof, F. Durvaux, N.V. Charvillon, F. Regazzoni, G.M. de  Dormale, and F.X. Standaert, “compact fpga implementations of the five  sha-3 finalists,” Springer Berlin Heidelberg, vol. 7079, pp. 217–233,  2011.  \[7\] A. Akin, A. Aysu, O.C. Ulusel, E. Savas, “Efficient hardware  implementations of high throughput sha-3 candidates keccak, luffa and  blue mid night wish for single- and multi-message hashing,” ACM, pp.  168–177, 2010.  \[8\] K. Gaj, E. Homsirikamol, and M. Rogawski, “Comprehensive  comparison of hardware performance of fourteen round 2 sha-3  candidates with 512-bit outputs using field programmable gate arrays,”  2nd SHA-3 Candidate Conference, pp 23-24, August 2010.  \[9\] B. Baldwin, N. Hanley, M. Hamilton, L. Lu, A. Byrne, M. ONeill, and  W.P. Marnane, “FPGA implementations of the round two sha-3  candidates,” The second SHA-3 Candidate Conference, 2010.  \[10\] G. Provelengios, P. Kitsos, N. Sklavos, and C. Koulamas, “FPGA-based  design approaches of keccak hash function,” 15th Euromicro  Conference, pp. 648–653, 2012.  \[11\] K. Latif, M.M. Rao, A. Aziz, and A. Mahboob, “efficient hardware  implementations and hardware performance evaluation of sha-3  finalists,” in Proceeding of 3rd SHA-3 Candidate Conference, march  2012.  \[12\] E. Homsirikamol, M. Rogawski, and K. Gaj, “comparing hardware  performance of round 3 sha-3 candidates using multiple hardware  

### PDF 第 5 页

architectures in xilinx and altera fpgas,” ECRYPT II Hash Workshop,  pp. 1–15, 19-20 May 2011.    

