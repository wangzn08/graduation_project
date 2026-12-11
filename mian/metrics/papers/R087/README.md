# High-speed VLSI architecture for parallel Reed-Solomon decoder

[PDF](../../../references/RS/R087-0.pdf) · SHA-256 d09691668259e2dd5274b5bb2bab7ac62b79cc4df9d57cd39b20adb628a94785

共 2 个表格区域、12 行、43 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R087-P003-F01 · PDF 第 3 页 · Table 1

Table 1: Comparison of critical path delay and latency for KES blocks,

[原表](R087-P003-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R087-P003-F01-R001 | Table 1: Comparison of critical path delay and latency for KES blocks, |
| R087-P003-F01-R002 | ucvm(z) and the odd teIInS u,,dd(z). we have uou(z) = z; u'(z). There |

## R087-P004-F01 · PDF 第 4 页 · Table 2

Table 2: Comparison of hardware complexity, frequency and throughput for

[原表](R087-P004-F01.png) · 提取方式 pdf_text

| 行号 | Figure.6: C h d Table 2: Comparison parallel RS(255,239) | Parallel Reed-Solomon of hardware decoders. | decoder complexity, | using ME frequency and | algorithm throughput for |
| --- | --- | --- | --- | --- | --- |
| R087-P004-F01-R001 | I | I I | 1 |  | I 1 |
| R087-P004-F01-R002 | Decoderblocks | C h = l | C h = 2 | C h = 3 | C h = 4 |
| R087-P004-F01-R003 | I Svndrome como. | 1 4.300 1 | 7.900 | I 12.000 | 1 15.900 1 |
| R087-P004-F01-R004 | ME algonthm | 102,500 | 102,500 | 102,500 | 102,500 |
| R087-P004-F01-R005 | Chen, Forney. | Error 8.700 | 21,300 | 32,100 | 43,200 |
| R087-P004-F01-R006 | #of FIFO memory | 1 | 2 | 3 | 4 |
| R087-P004-F01-R007 | Tural#ofCares | 115,500 | 131,700 | 146,600 | 161,600 |
| R087-P004-F01-R008 | Frequency ( M | H r ) 770 | 770 | 770 | 770 - |
| R087-P004-F01-R009 | Latency (docks) | 355 | 355 | 355 | 355 |
| R087-P004-F01-R010 | Throughput(Ghtsls1 | 6 16 | 123 | 18 5 | 266 |

## 正文指标与公式原文

### PDF 第 1 页

Dept. of Electrical and Computer Engineering  University of Connecticut, Storrs, CT 06269, USA.  

### PDF 第 1 页

ABSTRACT  This paper presents high-speed parallel RS(255,239) decoder architecture  using modified Euclidean algorithm for the high-speed fiber optic systems.  Pipelining and parallelizing allow inputs to be received at very high fiber  optic rates and outputs to be delivered at correspondingly high rates with  minimum delay. Parallel processing architechlre results in a speed-ups of as  much as or more than IO Gbitsls, since the maximum achievable clock fre-  quency is generally bounded by the critical path of the modified Euclidean  algorithm block. The parallel RS decoders have been designed and imple-  mented with the 0.13-pm CMOS standard cell technology in a supply volt-  age of 1.lV. It is suggested that a parallel RS decoder, which can keep up  with optical transmission rates, i.e., 10 Gbitsls and beyond, could be im-  plemented. The proposed channel4 parallel RS decoder operates at a clock  frequency of 770 M H z  and has a throughput of 26.6 Gbitsls.  

### PDF 第 1 页

The use of Forward Error Correction (FEC)  in optical networks was pi-  oneered for submarine systems where detection and correction of errors was  critical for transmission over very long haul networks. Out of many error  correction codes, Reed-Solomon (RS) codes have been widely used in a va-  riety of communication systems such as space communication link, digital  subscriber loops, and wireless systems as well as in networking communi-  cations. The RS decoder can be implemented using the modified Euclidean  (ME) algorithm or Berlekamp-Massey (BM) algorithm to solve a key equa-  r i m  For either algorithm, a finite-field (also called Galois-Field) is a math-  ematical Stmcture which plays,a crucial role in the theory of RS codes and  the finite-field arithmetic operations are the fundamental building blocks for  RS decoder \[I\].  If no erasure is taken into consideration, a syndrome-based RS decoder  consists of three components. First part is a syndrome compuration (SC)  block. It generates a syndrome polynomial S(z) that is used in the key-  equation salver (KES) block for solving a key equation S(z)a(x)  = w(z)  mod xZt. Either ME algorithm or BM algorithm can be used to solve a key  equation for an error-locator polynomial U(.)  and an error-value polynomial  w ( x ) .  Then in the third component, these two polynomials are used to find  out the error locations and the corresponding error values according to the  Chien search and Fomey algorithm and corrects the errors as the received  word is being read out of the decoder. In addition, a FIFO memory i s  used in  order to buffer the received symbols according to the latency of these compo-  nents. The very high-speed data transmission techniques that have developed  for fiber optical networking systems have necessitated the implementation of  high-speed RS decoder architecture to meet the continuing demands for ever  higher data rates. With the advent of dense wavelength division multiplexing  (DWDM), the capacity of optical transmission systems has rapidly increased  over past ten years. In particular, the RS(255,239) code is now commonly  used in high-speed (IO Gbitsls and beyond) fiber optic systems such as  DWDM Systems due IO its 8-byte error-correcting capability. The through-  put bottleneck in a RS decoder is the KES block, since the other blocks of  the decoder are simple to pipeline due to their feedforward structure. Thus,,  we propose a highly pipelined ME algorithm block that significantly im-  proves the clock frequency of RS decoder as compared to otherKES blocks.  As the maximum clock frequency is generally bounded by the physical con-  straints of the circuit, the parallel-processing approach is an effective method  for speeding up the data processing rate to more than IOGbitsls. Thus, we  present a very high-speed VLSI architecture for parallel RS(255.239) de-  coder based onME algorithm. Tnis RS(255.239) decoder is now commonly  

### PDF 第 1 页

used for submarine fiber optic systems \[21. Section 2 shows the proposed ar-  chitecture for the pipelined decoder components and illustrate the decoding  process. In Section 3, we describe high-speed parallel-processing RS de-  coder architecture that achieves more than 10 Gbitsls throughput. Finally,  the conclusions are given in Section 4.  

### PDF 第 1 页

w i  = dh + E:;*  dig?', represents the final result for the product W .   Using a polynomial to represent a field element. the.finite-field multiplica-  tion of A and B can be more concisely formatted as W ( z )  = A(z)B(z)  modp(x). Thus, the multiplication consists of two procedures, i.e.. the mul-  tiplication and the modular reduction. There are no data dependences in both  procedures and they can be computed with parallel. respectively.  The standard step is to perform one simultaneous computations of 64  ANDs fallowed by 77 XOR's. Fig. 2 shows the logic diagram of a pipelined  fully-parallel multiplier over GF(P).  The upper part is for parallel multi-  plication and the lower pan is for parallel modular reduction. This fully-  parallel multiplier can be pipelined at XOR trees using pipeline cutsets as  shown in Fig. 2. For both parts, balanced XOR vees are used to have the  shortest logic paths. Thus, the critical path delay is Tp;pc.muit = T f ,  +  TandZ + TzO,z + TaO13.  where Tff. T,,d,, T,,,, and T L s  are the delays  of D Flip-flop, 2-input AND, XOR and 3-input XOR gates, respectively. The  pipelined multiplier structure will provide significant gains for critical path  delay.  

### PDF 第 2 页

Let C(z) and R(z) be the code word polynomial and the received poly-  nomial, respectively. Thereceived polynomial can be corrupted by channel  noise during transmission. This can be described asR(z) = C(z)+E(z) =  Rn-,za-' + . +  The first step in the decoding algorithm is to calculate Zt syndromes S;,  1 5 i 5 2t, which are used to correct correctable errors. If all 2 syndromes  S; (1 5 i 5 2t) are zero, then the received polynomial R(z) is a valid  codeword C(z), that is, no errors have occurred. The syndrome polynomial  S(z) is defined as  Szt--lxai-' = xi:;'  Si .xi, with S; =  

### PDF 第 2 页

j , ai', where a is a root of primitive polynomial p(z) = z8 +  z' + z3 + zz + 1 "d  t = 8, hence a primitive element in GF(2'). For  RS(255.239) code, d s (0 5 j 5 254) denote the possible error locations.  The syndrome computation block shown in Fig. 3 accepls the received sym-  bols which are transmitted through noisy channel. It considers the sym-  bol values as polynomial coefficients and determines if the series of sym-  bols contained in a data block form a valid code word for the'pmicular RS  code chosen. It evaluates the polynomial for 2t syndrome values and detects  whether the evaluations are zero (the data block is a code word) or non-zero  (the data block is not a code word). Any block that is not a code word is cor-  rupted by errors. As shown in Fig. 3(a). the parlial syndrome is multiplied  with a' at each,cycle and accumulated with the received symbol. Fig. 3(b)  shows how 16.syndrome cells are organized. This syndrome computation  block render it.possible to compute the syndromes withinn symbol periods.  The syndrome symbols So, SI>.  , . , SIS  are outputed serially for solving a  k q  equation.  

### PDF 第 2 页

We need moblain the error locator polynomial a(z) and the error value  polynomial w(z) by solving the key equations S(z)a(z) = ~ ( z )   mod zzt.  These polynomials can be obtained by.usingME algorithm.  The ME algorithm is summarized as follows. Initially, &(z) = zZt,  Qo(z) = S(z), Lo(z) 9 , Uo(z) = 1.  In i-th iteration,  

### PDF 第 2 页

whereai-1 andbi-1 aretheleadingcoefficientsofR-1(1) andQi-l(z),  respectively, and  

### PDF 第 2 页

Fig. 4(a) shows the ME algorithm Processing Element (PE) which con-  sists of a Degree Computarion CDC) block and a Polynomial Arithmetic (PA)  block. The ME algorithm processing block shown in Fig. 4(b) consists of  2t PES connected by means of a systolic-array structure. Such systolic ar-  ray of 2t PES computes the error locator polynomial a(x) and error value  polynomial w(z).  The DC block processes several operations such as the degree compu-  tation, the degree update using subtraction and the leading zero detection  in order to calculate the equations (5),(6). First, it performs the control to  determine when the polynomials of two systems are to be exchanged and  when the initial polynomial and product polynomial are to be exchanged.  Thus, each exchange control circuit controls whether the first (R;(z)) and  second data lines (zQi(z)) are exchanged or not, and also control whether  the third (Li(x)) and founh data lines (zU;(z)) are exchanged or not. That  is. exchange control circuit compute 1; = deg(Q(z))-  dq(Q;(z)). If  deg(Q(z)) < deg(Q;(z)), then the signal "SW" is asserted high (sw = 1).  otherwise it is assened low (sw = 0). Second, it detects if the arithmetic  operation stop condition of (deg(w(z)) < deg(a(z))) or deg(R,(z)) < t  is satisfied. That is, if deg(&+l) < (t =)8 or deg(Q;+l) < (t = 8).  then stop.=l and computation stop, otherwise s t o p . 4 .  A "start" signal  is used to indicate the beginning of the polynomials, i.e.. the leading coef-  ficients ai-,. bi-1. The "start" sienal. as well as zOdx) and zUofz). is  I  .-. I  .~  I .   ~~  ~~  delayed by one time unit in such a manner that the leading coefficients of  RI(%), Ql(z), L ( z )  and U~(zl  are properly initiated bv the start sienal at  . . . . .   the output of first PE'(PE1). Signal ";lead';has to be gineraled in oyder to  check whether the leading coefficients of Q;(z) is equal to ''zero". 5-bits of  arithmetic data are passed fromDC block to DC block in ME algorithm pro-  cessing block, and these data are used to generate multiplexer control signals  "sw" and "stop" in each PE. The PA block processes finite-field multiplica-  lions and additions. One PA block contains four pipelined multipliers, two  

### PDF 第 2 页

1 i f L 1 >  0  0  ifli-l< 0.  (6)  {  The algorithm stops when deg(Q (2)) < t ,  where deg(.) denotes the degree  of a polynomial. If the stop condition is satisfied, then w(z) .B ;(x) and  a(.) = L;(z).  

### PDF 第 3 页

Table 1: Comparison of critical path delay and latency for KES blocks,  

### PDF 第 3 页

Figure 5: (a) Chien search cell Ci, (b) Chien search block, and (c) Fomev  algorithm and error correction block  

### PDF 第 3 页

tird iier.itiun \isp ut \[he ME Jlgunthm. &(a') and Qo(z) are inittalrzed to  1'  in3 S(r). rsspecu\ely. L o ( r )  and L'o(.r) are tnittalizeJ to '0' and '1'.  r?speatvely.  Ihe PA blo:k  uses pipelmed full) -parallel multiplier to redux the cnti-  (31 pith dehy 3n.i h3s provided significmi gains for clock frequency There-  ~~r:.the:nucalp~thdclayofPAblock  tsrcducedfromTllrT,,~,+T.dd  

### PDF 第 3 页

i ~ i   0 5 i 5 t - 1. Then, finding the roots of s u h  a pulynomtal cm  intdve an chtenrire compurnunn in 311 RS decoder It IS w e l l  knuwn that the  Chien reach ilgonthm \[I\] cxt be used tu find the ronu of 3n error Iocatm  p t r l \ n ~ m t i   o i  degree i in CF(2,). where t 1s the m.uimum number of  ~ . i i o ~ i   thx x c  1.1 he :nnc;reJ  I" th: RS Ludc Houever, the Ch1r.n serrch  .tlrmtnm requires the multipli:auon uied:h coefhctent ut by the pouers of  o. anere U i s  the root oia p r i m "  irreducible pol)nomal of degree t ovcr  L'P,?) ' l h e  Chien ie3r:h and Fomc) algonihm for :alculmng the error  1~:3tions and %dues u e  dexnbed 3s follous:  

### PDF 第 3 页

w h m  U ' I T )  ti the dm\aive oi a(z). Ih md cc; denote \[he i-ih symbol  In ihe re-ei\ed polynomil dnd the curreaed 2udeuord polynumi31. respec.  ti\cl) Note that the :omputdtion oferror loc3113n, and vilues in\31ies etal.  cmng three pdynoninl, a(a') (of degree t ) .  - ( c t ' )  (of degree t - 1, md  a'(o-'J (Jf degree t - 1) Rcunting a ( z )  3r the >um of the even terms  

### PDF 第 3 页

ucvm(z)  and the odd teIInS u,,dd(z). we have uou(z) = z; u'(z). There  fore, first computing ucucn(oi)  and U.odd(d) and then ~ ( 0 % )   can eliminate  the computation of u'(a'). The circuit of i-th Chien search cell is s h o w   in Fig. 5(a). Fig. 5(b) shows the block diagram of Chien search block with  eight Chein search cells. The finite-field adders accumulate the result of two  Chien search cells, and send the sum to the next adder.  Fig. 5(c) shows the block diagram of the Fomey algorithm and error cor-  rection blocks which generate the error value and then the corrected symbol.  For division of the Galois-field, first of all. the inverse element of the divisor  is derived, and it is then multiplied with the element of the dividend by the  pipelined fully-parallel multiplier, A straightforward approach for computa-  tion of the inverse of a nonzero element in GF(2') is to use a simple look-up  table composed of 255 words of 8-bits, in which inverse of the field elements  are stored. Consequently, it can be realized by means of a static ROM which  gives a critical path delay less than that of pipelined multiplier. As each er-  ror value is computed, the corresponding received symbol is fetched from a  FIFO memory which buffers the received'symbols during the decoding pro-  cess. Each error value is simply added lo the received symbol to produce the  corrected symbol.  

### PDF 第 3 页

2.5. Result and Comparison  

### PDF 第 3 页

The proposed RS decoder was modeled in Verilog HDL and simulated  to verify its functionality. After complete verification of the design functioo-  alily, it was then synthesized using appmpriate time and area constraints.  Both simulation and, synthesis steps were carried out using SYNOPSYS de-  sign tool and a 0.13pm CMOS technology optimized for a 1.1V supply  voltage. The column 2 of Table 2 shows the implementation ~+ts for the  proposed pipelined RS(255.239) decoder using ME algorithm. The total  number of gates is 115,500 from the synthesized results excluding the FIFU  memory and the clock frequency is 770 MHz.  The critical path delay in the conventional architectures is mostly due  to the finite-field multipliers in the ICES block \[3\]-\[5\]. For the ME a l p   rithm PE shown in Fig. 4(a), the pipelined multiplier structure was used U,  reduce lhe critical path delay and has provide significant gains for the clock  frequency. As discussed in Section 2.3, the critical path delay of ME al-  gorithm block can be defined Tff + 3T0,2 + TInorz  + T,,,z. which is  the critical path delay of proposed RS decoder. This proposed RS decoder  using ME algorithm achieves smaller critical path delay 1.3 ns than pre-  vious RS decoders as shown in Table 1. The pipclined multiplier smcture  in combination with the systolic architecture provides significant gains aver  existing approaches. The proposed RS decoder has much higher speed and  throughput than the other architectures published in the past \[3\]-\[6\].  

### PDF 第 3 页

Since the maximum achievable clock frequency is bounded by the phys-  ical constraints ofME algorithm block, the parallel processing is an effective  method to keep up with high throughput (i.e., more than 10 Gbitsls). The  parallel RS decoder is designed to parallelize the entire decoding process  using blocks parallel processing, i.e.. the received symbols are inputted in  parallel and the estimated codeword symbols are outputed in parallel.  Fig. 6 shows a proposed architecture for the channel (Ch) 4 parallel-  processing RS decoder, while Fig. 7 shows the timing chm for this decoder.  Since the decoding process which finds the error locator polynomial and  error magnitude polynomial involves high computational complexity, it af-  fects the speed and the hardware complexity of RS decoders. Syndrome  

### PDF 第 4 页

Throughput(Ghtsls1  6 16  123  18 5  266  -  Latency (docks)  355  355  355  355  

### PDF 第 4 页

Table 2: Comparison of hardware complexity, frequency and throughput for  parallel RS(255,239) decoders.  

### PDF 第 4 页

dcncritivn And 3ppli;mun 01 concctiun ha\e to hr. ~nstantidcd ulepcitdent  :<,I e3:h  .d ihc t a u  decoding Lhannelr. U hile hlE 3Igonrhm block c d n  be  shtrcd hctueen all channels. It just rc11es on the result of <yndromr gen-  

### PDF 第 4 页

11 Jan pn,;ess input dari at niFH ~btals,.  uherc F 1s the cluck frequency  .>i  the dcoder And H can he chosen 3s an arbttra~ integer. We beltcte that  this p3rdlel RS decoder using ME algunrhni ;U hc used tu achw\e much  xghcr ..peed> thu, can be achtevcd by othrr implemcntdions 01 the RS de.  cudco using \IE md Bhl dlgonthms. although Its harduarc ctmplcxity 1s  not proponiunal to the number ui paraUel symbols H  

### PDF 第 4 页

Tiblu 2 COrnpJrCs the g3te count. trcqucniy. lJlc~~c!  and throughput 01  the SCWJI parallel RS dechlcrr  It I, clear that the C h d  pmllel RS de.  .uJcrrequircronly 401 ufthcgitea~ounioithcCh=I RSdecoder. Shanng  di hlE 3lgonthm bluik among C h d  RS decoder leads to rubswnual hud-  % d e  wings as ME dgonthm blo:k  rcquire, ahout 8O?Z ui the iowl gatss  li ins KS dedder Thc Ch-l pirdllel KS decoder opcr3tes at a clock ire-  ;uen<) of 770.4IHr dnd hrr the throughput ul26.6Gbtsls n i c  proposed  psr~llcl RS decoders have 3 wry high-spced penormdncc 10 meet mnunual  Jenimd fur ever higher J3ta rates ior fiber opuc s) stems  

### PDF 第 4 页

We have presented the components of pipelined RS decoder and very  high-speed parallel RS decoder using ME algorithm for fiber optic sys-  tems. Their regular data flow s m m r e  can be highly pipelined and eas-  ily implemented in VLSI. The pipelined multiplier structure in combina-  tion with the systolic architecture result in an order of magnitude reduction  in the critical path delay and provides significant gains over existing ap  proaches. Parallel processing architecture results in a speed-ups of as much  as or more than 10 Gbitsls. since the maximum achievable clock frequency  is generally bounded by the critical path of the modified Euclidean algorithm  block. These pipelined and parallel RS decoders have been implemented  with the 0.13-pm CMOS technology in a supply voltage of 1, IV. The C k l   pipelined RS decoder has a throughput oi6.16Gbitsls at the frequency of  770 MHn, whereas C h 4  parallel RS decoder can pmcess at the throughput  of 26.6 Gbitsls. The proposed parallel RS decoders have a very high-speed  performance to meet continual demand for fiber optic systems with speed  beyond 10 Gbitsls.  

### PDF 第 4 页

\[I\] S. B. Wicker, “Ermr Conrml Systems for Digiral Communicarion and  Srorage,” Prentice Hall, 1995.  

### PDF 第 4 页

\[3\] Po Tong, “A 40-MHz Encoder-Decoder Chip Generated by a Reed-  Solomon Code Compiles” Proc. of IEEE 1990 Custom Integrated Cir-  cuits Conference, pp. 13.5.1.13.5.4, 1990.  141 H. M. Shao, T. K. Truong, L. I. Deutsch. I. H. Yuen and I. S. Reed. “A  VLSI Design of a Pipeline Reed-Solomon Decode<” IEEE Trans. on  Computers, Vol. C-34, No. 5, pp. 393-403, May. 1985.  

