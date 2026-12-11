# VLSI design of Reed-Solomon decoder architectures

[PDF](../../../references/RS/R086-0.pdf) · SHA-256 20d8abd03f2717a6a979d5a7d818532b9688f28001a4d4fd006f3383952bda30

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

ISCAS 2000 - IEEE International Symposium on Circuits and Systems, May 28-31, 2000, Geneva, Switzerland  

### PDF 第 1 页

’Dept. of Electrical and Computer Engineering, University of Minnesota, Minneapolis, MN 55455, USA  ’DSP & VLSI Systems Research Dept., Bell Labs, Lucent Technologies, Holmdel, NJ 07733, USA  hhlee@ece.umn.edu, {m yu, Ilson$@ilucent.com  

### PDF 第 1 页

ABSTRACT  This paper presents VLSI implementations of an 8-error cor-  recting (255, 239) Reed-Solomon (RS) decoder architecture for  the optical fibre systems. We presen t the RS decoders using  Euclidean and modified Euclidean algorithms which are regu-  lar and simple, and naturally suitable for VLSI implementa-  tion. We investigate h a r d w e  complexity, clock frequency and  data processing rate for those RS decoders. The RS decoder  based on the modified Euclidcan algorithm operates at a clock  frequency of 75 MHz and has a data processing rate of 600  Mbits/s in 0.25-pm CMOS technology with a supply voltage  of 2.5 V.  

### PDF 第 1 页

1. INTRODUCTION  Reed-Solomon (RS) codes have been widely used in a mriety  of communication systems to protect digital data against errors  occurred in the transmissipmccss \[I\].  Since the decoding  process for RS codes is rather computation-intensive, special-  purpose hardware structures are often necessary to meet the  real-time requirements.  A syndrome-based RS decoder consists of three components.  First part is a syndrome alculator. It generates a syndrome  polynomial that is used in the second component for solving  a key equation. Either the Berlek amp-Masseyalgorithm or  the Euclidean algorithm can be used to solve the key equation  for an error-locator polynomial and an error-value polynomial.  Then in the third component, these t w o polynomials are used  to find out the error locations and the corresponding error  values according to the Chien search and Forney’s algorithm.  In addition, a FIFO memory is used in order to buffer the  received symbols according to the latency of these components.  A general RS code is represented by (n, k ,  t ) ,  where  

### PDF 第 1 页

n - k = the number of check symbols.  m = the number of bits per symbol.  In this paper, w e  presen t design and implemehtion of 8-  error correcting RS(255, 239) decoders, whic hare used for  submarine system \[2\], using Euclidean algorithm and modified  Euclidean algorithm. The methods based on Euclidean and  modified Euclidean algorithms are used because their regular  data flow structure can be easily implemented in VLSI \[3\]-\[5\].  The proposed decodcrs shown in Fig. 1 are pipelined and con-  sist of fiv e functional bloc ks, whic hare syndrome computa-  tion, Euclidean algorithm (or modified Euclidean algorithm)  procesqing, Chien search: error correction, and FIFO memory.  

### PDF 第 1 页

This paper is organized as follows. Sections 2.-4. describe  the proposed architectures for the RS decoder components and  illustrate the decoding process. The comparisons of these.tw o  RS decoder realizations are described in Section 5. Finally, the  conclusions are given in Section 6.  

### PDF 第 1 页

Let C(z) and R(z) be the codeword polynomial and the  received polynomial, respectively. The received polynomial  can be corrupted by channel noise during transmission. This  can be described as R(z) = C(z) + E(z) = Rn--lxn-’ + . .  +  Rlx + Ro, where E(z) is the error polynomial.  The first stepin the decoding algorithm i$o  calculate 2t  syndromes Si, 1 5 i <_ 16, which are used to correct correctable  errors. The syndrome polynomial S(x) is defined as S ( x )  =  x:?ilSi  . xi with Si = xy<i  rj . aij, where a is root of a  primitive polynomial p ( z )  = x8 + z4 + x3 + x 2  + 1, hence  a primitive element in GF(28). ForRS(255, 239) code, a j s   (0 5 j 5 254) denote the possible error locations. The received  polynomial R(z) is a valid codeword when and only when all  the syndromes Si (1 5 i 5 16) are zero.  The syndrome calculator shown in Fig. 2 accepts the re-  ceived symbols. It considers the symbol values as polynomial  coefficients and determines if the series of symbols contained  in a data block form a valid codeword for the particular Reed-  Solomon code chosen. It evaluates the polynomial for 2 syn-  drome values and detects whether the evaluations are zero (the  data block is a codeword) or non-zero (the data block is not a  

### PDF 第 2 页

3.  SOLVING THE KEY EQUATION  We need to obtain the error locator U(.)  and error value  W ( Z )  polynomials by solving the key equations S(x)u(z) =  U(.)  mod x Z t .  The error locator and error value polynomi-  als can be obtained by using Euclidean algorithm or modified  Euclidean algorithm.  

### PDF 第 2 页

In i-th iteration, compute Ri = Ri-2 - Ri-1Qi-1 and B, =  Bi-2 -Q,-lBi-l, until the degree of R, is less than t. Ri-1 =  RiQi + R,+1 is the Euclidean division of Ri-1 by Ri; Qi is  the quotient and Ri+l is the remainder. 4 teach step, w e  ha veS(z) . Bi = R, mod zzt. For all i = 1,2, . . . , IC, we have  deg(R,+1) < deg(Ri), and deg(Q,) = tleg(Ri-1) - deg(Rt).  Therefore, the algorithm always finishes in less than t steps.  Finally w ehave Bk # 0, a(.)  = Bk(z)/Bk(O)  and ~ ( z )   =  

### PDF 第 2 页

Rk ( z ) / B k  (0).  The Euclidean algorithm block consists of Euclidean divider  module and Euclidean multiply module, as shown in Fig. 3.  The circuit for implementing the Euclidean algorithm contains  a first and a second register groups for storing the dividend  polynomials and the divisor polynomials, respectively, a feed-  back loop, and an exchanger for exchanging the coefficients  of the dividend polynomials with coefficients of the divisor  polynomials. The dividend R-l(z) and the divisor Ro(z) of  the first iteration step of the Euclidean algorithm are initial-  ized to zZt and s ( ~ ) .   After the division process of the i-th  iteration step is accomplished, the divisor R,-i(z) and the re-  mainder Ri(x) become dividend and divisor for the (i + 1)th  iteration step. These polynomial division steps are repeated  until deg(R,-I(x)) 2 t and deg(Ri(2)) < t.  

### PDF 第 2 页

3.1.1. Euclidean divider module  An Euclidean divider module shown in Fig. 3(a) performs  the division 2  in each iteration. It generates the quo-  tient Qi-1 and stores the new remainder R,. The quotient  Qi-1 is used in the Euclidean m ultiplymodule to compute  

### PDF 第 2 页

Figure 3. (a) Euclidean divider module, (b) Euclidean mul-  tiply module, and (c) Euclidean algorithm block.  

### PDF 第 2 页

Bi = Bi-2 - Qi-1Bi-1. Ev entuallyafter k iterations, the  R polynomial in the Euclidean divider module is the desired  ~ ( 5 ) ;   the B polynomial in the Euclidean multiply module is  the u ( z ) .   The Euclidean divider module is initialized by resetting all  the Ri registers to zero except for cell ( 2 t  - 1) Rz(2t-ll is set  to “00000001”. Registers RA1 are for storing coefficients of a  dividend Ri2 and registers RA2 are for storing coefficients of  a divisor Ril. Output data from the registers RA1 are sup-  plied to adders and a multiplier, respectively, and also to data  inputs of the registers RA2. Output data from the registers  RA2 are supplied to multipliers and an inverse R OM, and also  to the multiplexers M1. The multiplexer MO in the first cell  is provided with 0 and a syndrome coefficient SO under the  control signals “LDO” and “LD1”. Similarly, the multiplexers  MO in the cells (2-15) are pro vided with the outputs of the  adders and the syndrome coefficients (SO - 515) at the previ-  ous stage, respectively. The inverse ROM outputs the inverse  element of the output from the registers RA2 in the final cell to  an AND gate. The AND gate supplies the inverse element to  a multiplier when signal “QEN” is “High”. The last (higher  order) cell computes the quotient Q(5) and feeds it to tho 15  cells at low er order position (cells(0-14)).  

### PDF 第 2 页

3.1.2. Euclidean multiply module  An Euclidean multiply block shown in Fig. 3(b) is used to  obtain error locator polynomial u(z). Initially >the control  signal ”LD3” is “Low” and Bil registers are preset to ‘1’; Biz  and RBi registers are cleared. The preset values inthe Bil  register are Bo=l, Bi=O, Bz=O, ..., Be=O. Then, during the  first clock cycle, coefficients of the quotient Q ( z )  are’input  sequen tially from the higher coeficieh. Here, when a signal  “SFC” is “High’;, the data in the Bil and Biz registers are  kept and RBi register active. In the third clock cycle, the  control signal “SFC” becomes “Low:’ to store the result of  

### PDF 第 3 页

product sum operation in the Bil registers .and the contents  of the Bil registers are transferred to the Biz registers for  the next time calculation. During the fourth clock cycle, the  control signal ‘204’’ becomes “Low” and the RB, registers are  cleared. In this doc k cycle, w get the output result of the first  time product operation sum Bl(z) = B-l(z) - Ql(z)Bo(z).  In the eighth clock cycle, w get the output Bz(z).  

### PDF 第 3 页

3.2.  Modified Euclidean Algorithm  As shown in Fig. 3(a), Euclidean algorithm block requires  the ROM for finite field inversion, whih causes the path de-  lay to be increased significantly, and can not be pipelined due  to feedback connection. One proposal to ove7come this short-  coming is described in paper \[4\], which employs a division-free  modified Euclidean algorithm.  The algorithm is summarized as follows. Initially  

### PDF 第 3 页

where ai-1 and bi-1 are the leading coefficients of Ri-l(z)  and Q~-I(z), respectively, and  1,-1  = deg(Ri-I(z)) -  deg(&i- 1 (z) 1 1   

### PDF 第 3 页

3.2.1. Modified Euclidean algorithm block  Fig. 4(a) shows one basic cell of the modified Euclidean algo-  rithm block. The parallel in, serial out shift-register is added  to allow the resulting syndromes from one code block to be  transferred to the modifieEuclidean  algorithm block while  the syndromes from the next code block are,being calculated,  as shown in Fig. 2(b).  A systolic array is designed to compute the error locator  polynomial u ( z )  and error value polynomial U(.)  by a modified  Euclidean algorithm. The array requires 2t cells, twice the  number of correctable errors, which are capable of performing  the modified Euclidean algorithm continuously .The basic cell  consists of a ”degree computation block” and a “polynomial  arithmetic block”, in which degree computation block includes  an exc hange cotrol circuit. E,xchange control circuits control  whether the first (R,(z)) and second data lines (z&i(z)) are  exchanged or not, and also control whether the third (Li(z))  and fourth data lines (zUi(z)) are exchanged or not.  Degree computation block has the following tw o roles. First,  it performs the control to determine when the polynomials of  two systems are to be exchanged and when the initial polyno-  mial and product polynomial are to be exchanged. Second, it  detects if the arithmetic operation stop condition of deg(w(z))  < deg(a(z)) or deg(Ri(z)) < t is satisfied.  A “Start” signal is a timing signal used to indicate the be-  ginning of the polynomials, i.e., the leading coefficients. The  “Start” signal, as w ellas zQo(z) and, z U ~ ( z ) ,   is delayed b y   one time unit in such a manner that the leading coefficients of  Rl(z),.Ql(z), Ll(z) and Ul(z) are properly initiated by the  start signal at the output of cell 1.  Signal “sw” is used to indicate whether the first ,and sec-  ond inputs are exchanged (sw = 1) or not (sw = 0) in the  exchanger circuit. Signal “stopo” is used to indicate whether  the computation is stop (stopo=l) or not (stopo=O). Signal  “2-lead” has to be generated in order to check whethekhe  leading coefficients of Q2(z) is equal to ‘‘zero”. A serial in,  parallel out shift-register is also included to receive outputs of  modified Euclidean algorithm block for the next Chien search  block.  

### PDF 第 3 页

the error locations and values are described as follows:  Fori = 1 to 255  If ( m ( d )  == 0 ) then  

### PDF 第 4 页

Figure 6. Forney’s algorithm and error corrector blo&.  

### PDF 第 4 页

where d(x) is the deriv atia of U ( % ) ;  Ri and cci denote the i-th  symbol in the received polynomial and the corrected codeword  polynomial, respectiv ely. Note that the computation of er-  ror locations and values in volv es evaluating three polynomials  ~ ( 0 % )   (of degree t), w(a’) (of degree t-1) and u‘(oz)  (of degree  t - 1). Rewriting U ( = )  as the sum of the even terms ueutn(z)  and the odd terms uodd(z),  we haveu,dd(x) 7  x . u f ( x ) .  There-  fore, first computing ueven(ai)  and uqdd(az)  and then u(ai)  can eliminate the computation of u’(a’).  Fig. 5 and Fig. 6 show the block diagrams of Chien search  and F orney’s algorithm blocks. A straigh tforw archpproach  for computation of the inverse of a nonzero element in GF(2’)  is to use a 256x8 ROM in which the inverse of field elements  are stored. As eac h error v alue is computed, the corresponding  received symbol is fetched from a FIFO memory, whic h buffers  the received symbols during the decoding process. Eac h error  value is simply added to the receiwd symbol to produce the  corrected symbol.  

### PDF 第 4 页

5. P E R F O R M A N C E  COMPARISON  We ha veimplemented the proposed RS decoder architec-  tures using VHDL and synthesized them using Synopsys de-  sign tool with 0.25-pm, 2.5V CMOS technology. Table l shows  

### PDF 第 4 页

T able 1. Hardware requirement, clock frequency and  data processing rate for RS(255, 239) decoders  

### PDF 第 4 页

an estimate of the number of transistors, clock frequency and  data processing rate for the RS(255, 239) decoders using Eu-  clidean algorithm and modified Euclidean algorithm from the  synthesized results. The modified Euclidean algorithm block  requires 1.8 times the complexity of the Euclidean algorithm  block. Th us,the RS decoder using Euclidean algorithm re-  quires less complex hardware than an RS decoder using mod-  ified Euclidean algorithm.  The critical path of the decoder using Euclidean algorithm  is (ROM+AND+2Mult+Add+2MUX) which exists in a feed-  back loop of divider block, as shown in Fig. 3(a). The crit-  ical path of the decoder using modified Euclidean algorithm  is (Mult+Add+MUX) which exists in the modified Euclidean  algorithm processing cell, as shown in Fig. 4(a). The length  of the critical path inthe RS decoder using Euclidean algo-  rithm is longer than that in the RS decoder using modified  Euclidean algorithm. This reduces the maximum achievable  clock frequency. However in practice the data processing rate  (throughput) of the RS decoder based on the Euclidean algo-  rithm is 1.8 time slower than the maximum data rate of that  based on the modified Euclidean algorithm. Thus, the clock  frequency for the RS decoder using modified Euclidean algo-  rithm is much faster than that for the RS decoder using Eu-  clidean algorithm. The RS decoder using modified Euclidean  algorithm takes in code blocks consecutively, performs the ap-  propriate coding operation and outputs the data with a fixed  latency of n + 3t + 42 clock cycles, where n + 1 is the pro-  cessing delay required for computing syndromes and 3t + 37  is the dela y required for the modified Euclidean algorithm in-  cluding serial-parallel converter and 4 is the delay required for  the Chien search and Forney’s algorithm blocks.  

### PDF 第 4 页

6 .  CONCLUSIONS  In this paper, the 8-error correcting RS(255, 239) decoders  using Euclidean algorithm and modified Euclidean algorithm  w ere presented. We have investigated hardware complexity,  clock frequency and data processing rate for RS decoders. It  is shown that the RS decoder using Euclidean algorithm re-  quires less complex hardware, but the critical path delay is  longer than that in the RS decoder using modified Euclidean  algorithm. The clock frequency and maximum data process-  ing rate are 75 MHz and 600 Mbit/s, respectively, under the  w orst case condition for RS decoder using modified Euclidean  algorithm.  

### PDF 第 4 页

R E F E R E N C E S   S. B. Wicker and V. K. Bhargava, “Reed-Solomon CO des  and Their Applications, ” New Tork, IEEE Press, 1994.  F orw ardError Correction for Submarine Systems, “For-  ward Err OT Correction for Submarine Systems, ” ITU-T  Recommendation G.975.  P o Tong, “A ~ O - M H Z  Enc oder-De code6‘hzp Generated  by a Reed-Solomon CO de Compiler,”Proc. of IEEE 1990  Custom Integrated Circuits Conference, pp. 13.5.1-13.5.4,  1990.  H. M. Shao, T. K. Truong, L. J .  Deutsch, J .  H. Yuen and  I. S. Reed, “‘A VLSI Design of a Pip eline Red-Solomon  Decoder,” IEEE Trans. on Computers, Vol. C-34, No. 5,  pp. 393-403, May 1985.  W. Wilhelm, “A New Scalable VLSI Architecture for R eed-  Solomon Decoders, ” IEEE Journal of Solid-state Circuits  , Vol. 34, No. 3, March 1999.  S. Lin, ‘%?or Control CO ding:Fundamentals and Appli-  cations, ” Englewood cliffs., Prentice Hall, 1983.  

