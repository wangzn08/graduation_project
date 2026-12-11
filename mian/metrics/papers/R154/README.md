# Reed Solomon decoder with scalable reconfigurable architecture

[PDF](../../../references/RS/R154-2015.pdf) · SHA-256 9953f5d139af5880d8ccab646368cdf3af1217742e13825ff5cc138606f8c6fa

共 1 个表格区域、3 行、12 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R154-P004-F01 · PDF 第 4 页 · Table 1

Table 1. Comparison of different parameters

[原表](R154-P004-F01.png) · 提取方式 pdf_text

| 行号 | Decoder | with their Table 1. 4 Bit Multiplie r | gate count, Comparison 4 Bit Latch | average of different Syndrome Calculatio n (S0) | power and parameters Modified Euclidean Algorithm (R0) &(Q0) | latency. Error Correction (σ0) |
| --- | --- | --- | --- | --- | --- | --- |
| R154-P004-F01-R001 | Gate | 320 | 56 | 6048 | 808 | 2160 |
| R154-P004-F01-R002 | Simulatio | 2.87 Sec. | 2031Sec. | 1269.37 | 4.94 Sec. | 12.47 Sec |
| R154-P004-F01-R003 | Latency | 0.5nSec | 0.1nSec | 0.25 nSec | 0.9 nSec | 0.2 nSec |

## 正文指标与公式原文

### PDF 第 1 页

Rajiv Gandhi College of Engineering and Research,  Nagpur  1suvarna.wakhare06@gmail.com  

### PDF 第 1 页

Rajiv Gandhi College of Engineering and Research,  Nagpur  2vrushali.shirpurkar@gmail.com  

### PDF 第 1 页

  I.  INTRODUCTION     Reed-Solomon codes are used in Forward Error Correcting  (FEC) technique. In modern digital communication and  computer system RS code is used along with this. It is also  used in a variety of Communication systems such as space  communication systems, digital subscriber loops, networking  communications \[1\]. These codes are based on Galois Fields  (GF) also known as Finite fields.  A design of a RS decoder can be implemented with a  reconfigurable architecture with scalable design which  performs the highest data throughput rate and is also used in  folding architecture which performs lowest data throughput  rate as compared to other decoder architecture design. This  consists of less arithmetic operations and gate count is also  comparatively less.  Basic block diagram of RS decoder is shown in Fig.1. There  are three blocks in the RS decoder for operations viz,  syndrome calculation, key equation solving, and error  correction. The key equations can be solved by using  Euclidean Algorithm \[1\].  

### PDF 第 1 页

Where t is the error correcting capability, t = 4 and   i= 0,1,2,……7.   Also 2t = n-k.  Then, the coefficients of syndrome polynomial can be  calculated by  

### PDF 第 1 页

Where n is the code length and α0 , α1 ,…..,  α2t-I  are the roots  of the generation polynomial in encoding.   Here, t = 4, n = 15 & k = 7.  A finite-field multiplication and a finite-field addition are  needed for each iterations in syndrome calculations. Also a  Bit-parallel  Systolic  Multiplier  defined  by  All-One  Polynomial is used as a multiplier \[2\]. The architecture of  syndrome calculation module is shown in Fig. 2(a) and its  processing unit is shown in Fig. 2(b).    

### PDF 第 2 页

Fig. 2(b) Processing unit of Syndrome Calculation  Fig. 2(c) shows the schematic multiplier where the receive  code r14_1, r14_2, r14_3, r14_4 are the inputs which get  multiplied with α0_1, α0_2, α0_3, α0_4 and then added with  r13_1, r13_2, r13_3, r14_4 and finally the output obtained is  s0_1, s0_2, s0_3, s0_4. Fig. 2(d) shows the output waveform  of syndrome calculation.  

### PDF 第 2 页

For multiplication over a class of fields GF(2m) the algorithm  Bit-Parallel Systolic Multiplier is used for computing which is  very effective. The development of this multiplier is based on  All-One Polynomial. In this there are Two operations, the  cyclic shifting and the inner product \[2\]. And are defined by  the properties of irreducible all one polynomials.   This multiplier is composed of (m)2 identical cells, each  consist of one 2-input AND gate, one 2-input XOR gate and  three 1-bit latches. They exhibit very low latency and   propagation delay and hence very fast.  

### PDF 第 2 页

2 ( ) ( ) ( )mod( ) t S x x x x σ ω = ………. (4)  where σ(x) is the error location polynomial and ω(x) is the  error magnitude polynomial.  The modified Euclidean algorithm can be explained by  following equations.  

### PDF 第 2 页

Processing unit of solving key equation is shown in Fig. 3(a).  Where R is the reminder and Q is the quotient. Four finite- field multiplication operations and two finite-field addition  operations are required for processing unit of solving key  equation in each iteration.     

### PDF 第 3 页

R & Q    Fig. 3(b) shows schematic of modified Euclidean algorithm  for R & Q and its output waveform is shown in Fig. 3(c).  Same procedure can be applied for calculating parameters L &  U as well.     

### PDF 第 3 页

IV.  ERROR CORRECTION    The architecture of error correction and  processing unit of  error correction module is shown in Fig.4(a) and Fig4(b)  respectively.   The error correction module locations of errors by check if  

### PDF 第 3 页

  ω(α-k) = W0k + W1k + . . . + W(t-1)k      …..(6)    Eq.(5) and Eq.(6) need a finite-field multiplication and a  finite-field addition for each iteration. Fig.4(c) shows the  schematic of error correction for σ0 and its waveform output  in Fig.4(d).  

### PDF 第 4 页

V.  PROCESSING ELEMENT    From the results above, a unified finite field processing  element (PE) as shown in Fig. 5(a) is, with its schematic for  complete RS block shown in Fig.5(b) and output waveform in  Fig.5(c),  which takes the advantage that all  the three  procedures can be done at the same time.    

### PDF 第 4 页

VI.  CONCLUSION    In this paper, we have design a scalable reconfigurable  architecture of  Reed-Solomon decoding processor which is  based on Bit-parallel systolic multiplier  using AOP for GF  (2m). The multiplier designed with 4-bit has a high throughput  rate due to low propagation delay in each cell. Also, the  latency of the AOP-based multiplier is very low that is only   m + 1 clock cycles to compute a multiplication in GF(2m). The  main difference between simple multiplier and Bit-parallel  systolic multiplier is that, in this multiplication of 4 bit with  another 4 bit gives the result of 4 bit. Therefore, this multiplier  is efficient for error control coding and cryptography. The RS  decoder has different data throughput rate and hence good  flexibility with less power consumption and moderate gate  count. Table 1 shows the utilization of three blocks of the RS  Decoder with their gate count, average power and latency.  

### PDF 第 4 页

Latency  0.5nSec  0.1nSec  0.25 nSec  0.9 nSec  0.2 nSec  

### PDF 第 4 页

REFERENCES    \[1\] Jih-Chiang Yeo, Huai-Yi Hsu, An-Yeu (Andy) Wu “A Scalable  Reed-Solomon Decoding processor based on Unified finite-field  processing element design”, IEEE workshop on signal processing  systems design and implementation, pp. 148-151, October 2004  \[2\] Chiou-Yng Lee, Erl-Huei Lu, and Jau-Yien Lee “Bit-Parallel  Systolic Multipliers for GF(2m) Fields Defined by All-One  Polynomials”, Senior Member, IEEE. IEEE Transaction on  computers, vol. 50, no. 5, May 2001.  \[3\] Suvarna K. Gosavi. "Reed-Solomon Decoder Architecture Using  Bit-Parallel Systolic Multiplier", Communications in Computer  and Information Science, 2011  \[4\] Chang-Seok Choi and Hanho Lee “High Throughput Four-Parallel  RS Decoder Architecture for 60 GHz mm WAVE WPAN  Systems”,2010 IEEE.  \[5\] Hanho Lee, Meng-Lin Yu, and Leilei Song, “VLSI Design of  Reed-Solomon Decoder Architectures,” IEEE ISCAS, pp. 705-708,  May 2000 

