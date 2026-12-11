# Efficient standard basis Reed-Solomon encoder

[PDF](../../../references/RS/R083-0.pdf) · SHA-256 da0aef97e920ecdaf50144ce8ffaf6b93d6f254076e2c1ec846c92e0d1bbf65b

共 1 个表格区域、1 行、2 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R083-P004-F01 · PDF 第 4 页 · Table I

Table I: Comparison of Reed-Solomon Encoders

[原表](R083-P004-F01.png) · 提取方式 pdf_text

| 行号 | Berlekamp’s ware savings. I Item Nimher of basic Basic Cell Latency | encoder and results I Berlekamu’s cells m(rt1) 2-input m(rt1) 2-input m(rt2) I-hit | in considerable hard- Encoder I Prouosed 1 AND, ( r t l ) 2-inpnt AND. XOR ( r t l ) 2-inpntXOR latches (rt2) I-hit latches |
| --- | --- | --- | --- |
| R083-P004-F01-R001 | Critical Path | 1 2-inpnt AND | and 1 2-inpnt AND and |

## 正文指标与公式原文

### PDF 第 1 页

Reed-Solomon (RS) codes prove to be the best error  correcting codes for burst error correction. They are  typically used in applications such as space commu-  nications, optical recording and digital storage. In all  these applications, the available hardware resources are  at a premium. Hence, the design of circuits for Reed-  Solomon coding with low circuit complexity, short corn-  putation delay and high throughput rate is an active  research area.  Reed-Solomon encoding consists of multiplication of  a feedback term with several (possibly) known terms.  In this paper, we utilize the recently developed low-  latency, standard basis multiplier to implement this key  operation of Reed-Solomon encoding \[ 11. The proposed  encoder accepts inputs in standard basis and also out-  puts the result in standard basis. The critical path  in this design is equal to the propagation delay of a  2-input AND gate followed by a 2-input XOR gate.  This critical path is independent of the order of Reed-  Solomon code. The hardware complexity of this new  encoder is identical to the well-known Berlekamp en-  coder.  

### PDF 第 1 页

This research was supported by Atlvanced Research Project  Agency and the Solid State Electronics Directorate, Wright-  Patterson AFH under contract nuniber AF/F33615-93-C-1309.  

### PDF 第 1 页

A (71., k) RS code is a block code whose codewords con-  tain blocks of n symbols, including k information sym-  bols and T = 71. - k redundant symbols. The T re-  dundant symbols are generated from the k information  symbols using a RS encoder. This RS code can detect  upto t = \[7-/2j symbol errors in a block of 7% symbols.  Each symbol is an element of GF(2nL) and can be rep-  resented using  bits. G F ( P )  denotes the finite field  of 2nL elements. Typically, 7,1 = 2m - 1. Thus, a (15,9)  RS code would have 15 code symbols and 9 information  symbols in a block. It would have 6 redundant sym-  bols and would be triple error correcting. Each symbol  would be an element of GF(f!4) represented using 4 bits.  It is convenient to represent the code symbols a.nd  information symbols as the coefficients of polynomials.  Thus, the code polynomial ,U(.)  can be represented as  

### PDF 第 1 页

'UO + 7712 + . . . + u,-lxn-' and the inforrnation poly-  nomial U(.)  can be represented as u g  + u1x + . . . +  uk-1  The information polynomial is transformied  into the code polynomial using the generator polyno-  mial.  The equation  

### PDF 第 1 页

where xn-k7~(x)gt(5)  is the remainder when xn-'u(x)  is divided by gt(x). This equation ensures that 71(x)  is a multiple of yt(x) and the code is systematic. The  block diagram of RS encoder is given in Figure 1.  Remember, that in Figure 1, each multiplication is  a multiplication of two elenients of GF(2.l).  Each el-  ement of GF(2m) is represented using m bits. It is  obvious from Figure 1 that RS encoding essentially  involves multiplication of I. feedback term with sjev-  era1 known terms. We first briefly discuss Berlekamp's  

### PDF 第 2 页

encoder based on dual basis representation. We then  present the algorithm for standard basis multiplication  and utilize this algorithm to present an efficient archi-  tecture for a standard basis RS encoder. This paper  focuses on the key operation of RS encoding - multi-  plication of 1 feedback term with several known terms.  The fairly trivial feedback circuitry associated with the  encoder will be ignored for the sake of clarity in the rest  of paper.  -ai  

### PDF 第 2 页

resented in standard basis) can be obtained by succes-  sively taking the inner product of BZ,  i = 1,2,. . . T   with A, aA, a2A,. ... a"-'A.  This architecture is il-  lustrated in Figure 2.  The computation of inner product of 2 m bit vec-  tores is fairly straightforward and involves AND and  XOR operations only. Inner product of two m bit vec-  tors is defined as  

### PDF 第 2 页

and the multiplier coefficents BZ,  i = 1,2,. . .T ( rep-  

### PDF 第 2 页

The circuit to perform multiplication by a for an  element of GF(2m) in dual basis is shown in Figure  3. The reader is referred to \[2\] for more details on  Berlekamp encoder.  The critical path in this encoder consists of 1 2-  input AND gate followed by rZogz(m - 1)1 2 -input  

### PDF 第 2 页

XOR gates. The feedback term in this encoder design  is represented in dual basis while the multiplier coef-  ficients are represented in standard basis. The result  of multiplication is also represented in dual basis. It  therefore needs a basis conversion at the 1/0 of the  encoder. This RS encoder suffers from two main draw-  backs. First, the critical path is dependent on the order  of RS code being implemented and secondly, we need a  basis converter at 1/0 to convert from standard basis  to dual basis and vice versa. Both these problems can  be eliminated by a standard basis RS encoder which is  presented next.  

### PDF 第 3 页

The standard basis multiplier consists of 7n2 identi-  cal cells. The latency of this multiplier is in + land the  delay involved in the circuit is the propagation delay of  1 2-input AND gate followed by a 2-input XOR gate.  

### PDF 第 3 页

The standard basis multiplication algorithm successively  computes A, A a ,  . . . A 0 - l  and performs a scalar mul-  tiplication of these vectors with 60, bl , . . . ,&+I,  re-  spectively. These partial products are added to com-  pute the final result A B .  The computation of the vec-  tors A, Aa, . . . AanL-l can be shared if we need to mul-  tiply one term A with a number of terms simultane-  ously. Suppose, we need to compute PI = AB1 and  F'A = AB2. Then,  

### PDF 第 3 页

The basic cell for implementing (6) is shown in Fig-  ure 5. Figure 5 shows the basic cell used for the simul-  taneous multiplication of A with T different terms. Tlhis  basic cell allows for a completely programmable design  where both the primitive polynomial used to generate  the finite field and the operitnds can be programmed.  

### PDF 第 3 页

Utilizing this basic cell, the key circuit of the RS  encoder - multiplication of 1 feedback term with sev-  eral terms is shown in Figure 6. Figure 6 shows an  encoder for (15,9) triple error correcting code (T == 6  )with symbols from GF(24). The fairly trivial feedback  circuitry associated with the RS encoder isn't shown  in Figure 6 for sake of clarity. In Figure 6, signals A,  B, F and C represent the feedback term, multiplier  coeffcients, primitive polynomial and the enocder out-  puts respectively. For this example, the proposed RS  encoder consists of 16 cells identical to the basic cell  shown in Figure 5. The critical path consists of 1 2-  input AND gate followed by a 2-input XOR gate.  

### PDF 第 3 页

In general, for a (71.,k) RS encoder with symbols  from GF(2m), the proposedl RS encoder would consist  of m2 basic cells. Each basic cell would have (71. - k -I- 1)  2 -input AND gates, (71. - k + 1) 2-input XOR gates and  

### PDF 第 3 页

(TI. - k + 2) l-bit latches. The critical path in the pro-  posed RS encoder is independent of the RS code being  implemented and is equal to the propagation delay of  1 2-input AND gate followed by a 2-input XOR gate.  

### PDF 第 4 页

The properties of the proposed RS encoder are com-  pared with the well-known Berlekamp’s encoder in Ta-  ble l. The comparison is done for a (n, k) RS encoder  with symbols from GF(2”) and the generator poly-  nomial having T = n - k coefficients. The generator  polynomial and the primitive polynomial are both pro-  grammable.  It is obvious from this table that the proposed en-  coder has the same hardware complexity as Berlekamp’s  encoder. It however, offers two basic advantages over  the Berlekamp’s encoder. Firstly, the critical path is in-  dependent of the order of RS code being implemented.  Berlekamp’s encoder, on the other hand, has a critical  path dependent on the RS code being implemented.  Secondly, this encoder has I/O in standard basis only.  This removes the need for a basis converter required in  Berlekamp’s encoder and results in considerable hard-  ware savings.  

### PDF 第 4 页

Nimher of basic cells  Basic Cell  m(rt1) 2-input AND,  ( r t l )  2-inpnt AND.  m(rt1) 2-input XOR  ( r t l )  2-inpntXOR  m(rt2) I-hit latches  (rt2) I-hit latches  Latency  Critical Path  1 2-inpnt AND and  1 2-inpnt AND and  lloy~(m - l)\] 2-inpnt XOR gate  1 2-input XOR gate  

### PDF 第 4 页

\[l\] S. K .  Jain and K. K. Parhi, “Low Latency GF(2m)  Multiplier and Squarer Architectures,”  Proc. of  IEEE Intl. Conf. on Acoustics, Speech and Sag-  nal Processing (ICASSP), Detroit(MI), vol. IV,  pp. 2747-2750, May 1995.  

### PDF 第 4 页

\[3\] R. Blahut, Theory and Practice of Error Control  Codes. Addison-Wesley Publishing Company, 1983.  

### PDF 第 4 页

\[4\] F. J. MacWilliams and N. J. A. Sloane, Theory of  Error Correcting Codes. New-York:North-Holland,  1977.  

