# Fast Less Recursive Hardware for Large Number Multiplication Using Karatsuba-Ofman’s Algorithm

[PDF](../../../references/POLY_GF/R037-2003.pdf) · SHA-256 c7209b4847c743a747a7077ab0b902912c89489a41b19589f3672573cc311016

共 3 个表格区域、11 行、44 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R037-P003-T01 · PDF 第 3 页 · Table 1

Table 1. Computing the third product

[原表](R037-P003-T01.png) · 提取方式 pdf_text

| 行号 | Table ZH | 1. UH | Computing the third product Product3 |
| --- | --- | --- | --- |
| R037-P003-T01-R001 | 0 | 0 | ZLYL |
| R037-P003-T01-R002 | 0 | 1 | 2nZL + ZLYL |
| R037-P003-T01-R003 | 1 | 0 | 2nUL + ZLYL |
| R037-P003-T01-R004 | 1 | 1 | 22n + 2n(UL + ZL) + ZLYL |

## R037-P008-T01 · PDF 第 8 页 · Table 2

Table 2. Performance ﬁgures for diﬀerent operand size

[原表](R037-P008-T01.png) · 提取方式 pdf_text

| 行号 | Nedjah and Table operand | L. de Macedo 2. Performance size KOarea | Mourelle ﬁgures ALKOarea | for diﬀerent KOdelay | operand size ALKOdelay |
| --- | --- | --- | --- | --- | --- |
| R037-P008-T01-R001 | 8 | 108 | 101 | 12.6 | 10.7 |
| R037-P008-T01-R002 | 16 | 525 | 428 | 22.8 | 16.9 |
| R037-P008-T01-R003 | 32 | 2645 | 2351 | 29.1 | 22.4 |
| R037-P008-T01-R004 | 64 | 12348 | 10056 | 41.0 | 30.4 |

## R037-P008-T02 · PDF 第 8 页 · Table 3

Table 3. Delays and areas for diﬀerent multipliers

[原表](R037-P008-T02.png) · 提取方式 pdf_text

| 行号 | Table operand | 3. Delays and size BWdelay | areas for BWarea | diﬀerent PRBdelay | multipliers PRBarea |
| --- | --- | --- | --- | --- | --- |
| R037-P008-T02-R001 | 8 | 44.6 | 1092 | 31.8 | 862 |
| R037-P008-T02-R002 | 16 | 93.9 | 5093 | 46.6 | 3955 |
| R037-P008-T02-R003 | 32 | 121.5 | 20097 | 64.9 | 17151 |

## 正文指标与公式原文

### PDF 第 1 页

Modular exponentiation is nonlinear scrambling operation used in most cryp- tosystems \[1\]. It consists of performing modular multiplication repeatedly. Mod- ular multiplication can be performed by ﬁrst multiplying then reducing or by interleaving the multiplication and reduction steps \[2\]. The former way is pre- ferred as there are very fast multiplication on-the-shelf algorithms \[3\] while the latter is used when there is only a limited storage as it is the case of smart cards \[4\]. Here, we concentrate on specifying a novel recursive hardware that is most adequate to the recursive multiplication algorithm proposed by Karatsuba and Ofman \[3\]. 

### PDF 第 1 页

Karatsuba-Ofman’s algorithm is based on a divide-and-conquer strategy. A multiplication of a 2n-digit integer is reduced to two n-digits multiplications, one (n + 1)-digits multplication, two n-digits subtractions, two left-shift operations, two n-digits additions and two 2n-digits additions. However, the algorithm is highly recursive. Here, we engineer a less recursive architecture \[5\] and thus more compact but not less eﬃcient. 

### PDF 第 1 页

This paper is organised as follows: In Section 2, we describe the Karatsuba- Ofman’s algorithm and sketch its complexity. In Section 3, we adapt the algo- rithm so that it can be implemented eﬃciently. In Section 4, we propose a less recursive and eﬃcient architecture of the hardware multiplier for Karatsuba- Ofman’s algorithm. In Section 5, we engineer a novel architecture for 4-bit mul- tiplier. In Section 6, we present some ﬁgures concerning time and space require- ments of the obtained multiplier. We then compare our hardware with two other multipliers that implement Booth’s multiplication algorithm. 

### PDF 第 1 页

A. Yazici and C. S¸ener (Eds.): ISCIS 2003, LNCS 2869, pp. 43–50, 2003. 

### PDF 第 2 页

44 N. Nedjah and L. de Macedo Mourelle 

### PDF 第 2 页

We now describe the details of Karatsuba-Ofman’s multiplication algorithm \[3\]. Let X and Y be the binary representation of two long integers: 

### PDF 第 2 页

We wish to compute eﬃciently the product XY . The operands X and Y can be decomposed into to equal-size parts XH and XL, YH and YL respectively, which represent the n higher order bits and lower order bits of X and Y . Let k = 2n. If k is odd, it can be right-padded with a zero. The product P = XY can be computed as indicated in Equation (4) and Equation (5): 

### PDF 第 2 页

Using the equation above, it needs 4 n-bits multiplications to compute the product P. The standard multiplication algorithm is based on that equation. So assuming that a multiplication of k-bits operands is performed using T(k) one-bit operations, we can formulate T(k) as in Equation (6), wherein δk is a number of one-bit operations to compute all the additions and shift operations. Considering that T(1) = 1, we ﬁnd that the standard multiplication algorithm has the complexity stipulated in Equation (7). However, The computation of P can be improved by noticing Equation (8): 

### PDF 第 2 页

The Karatsuba-Ofman’s algorithm is based on the above observation and so the 2n-bits multiplication can be reduced to three n-bits multiplications, namely XHYH, XLYL and (XH +XL)(YH +YL). The Karatsuba-Ofman’s multiplication method can then be expressed as in Algorithm 1, wherein function |X| represents the number of bits of X, function High(X) returns the higher half part of X, function Low(X) returns the lower half of X, RShift(X, n) returns X2n and OneBitMultiplier(X, Y ) returns XY when both X and Y are of size 1. If |X| is odd, then we right-pad X with a zero before extracting the high and the low half respectively. 

### PDF 第 3 页

The algorithm above requires 3 n-bits multiplications to compute the product P as shown in Equation (9), wherein δ′n is a number of one-bit operations to compute all the additions, subtractions and shift operations. Considering that T(1) = 1, we ﬁnd that the Karatsuba-Ofman’s algorithm has the complexity stipulated in Equation (10), and so is asymptotically faster than the standard multiplication algorithm. 

### PDF 第 3 页

3 Adapted and Less Recursive Algorithm 

### PDF 第 3 页

We now modify Algorithm 1 so that the third multiplication is performed eﬃ- ciently. For this, consider the arguments of the third recursive call, which com- putes P3. They have |X|/2+1 bits. Let Z and U be these arguments left-padded with |X|/2 −1 zeros. Now Z and U have |X| bits. So we can write the third product P3 as follows, wherein |X| = 2n, ZH and UH are the high parts of Z and U respectively and ZL and UL are the low parts of Z and U respectively. Note that ZH and UH are equal to 0 or 1. 

### PDF 第 3 页

Depending on the value of ZH and UH, the above expression can be obtained using one of the alternatives of Table 1. As it is clear from Table 1, computing the third product requires one multiplication of size n and some extra adding, shifting and multiplexing operations. 

### PDF 第 4 页

46 N. Nedjah and L. de Macedo Mourelle 

### PDF 第 4 页

So we adapt Algorithm 1 to this modiﬁcation as shown in Algorithm 2. On the other hand, the adapted Karatsuba-Ofman’s algorithm is less recursive as it stops at operand size 4, and so uses instead of OneBitMultiplier component a FourBitMultiplier component. In Algorithm 2, ALKO stands for Adapted Less Recursive Karatsuba-Ofman’s algorithm. 

### PDF 第 4 页

In this section, we concentrate on explaining the proposed architecture of the hardware. The component KaratsubaOfman implements the computation of Algorithm 2. The input ports are the multiplier X and the multiplicand Y and the single output port is the product XY . It is clear that the multiplication of 2 n-bit operands yields a product of 2n-bits product. 

### PDF 第 4 页

The detailed architecture of component KaratsubaOfman is depicted in Fig. 1. In this ﬁgure, the signals SXL and SYL are the two n-bits results of the additions XH + XL and YH + YL respectively. The two one-bit carryout of these additions are represented in by CX and CY respectively. 

### PDF 第 4 页

The component ShiftnAdd (in Fig. 2) ﬁrst computes the sum S as SXL + SYL, SXL, SYL, or 0 depending on the values of CX and CY (see also Table 1), then computes P3 as depicted in Fig. 3(a), wherein T represents CX.CY . The computation implemented by component ShiftSubnAdd (in Fig. 2) i.e. the computation speciﬁed in the last line of Algorithm 1 and Algorithm 2 can be performed eﬃciently if the execution order of the operations constituting it is chosen carefully. This is shown in the architecture of Fig. 4. 

### PDF 第 4 页

Component ShiftSubnAdd proceeds as follows: ﬁrst computes R = P1 + P2; then obtains 2CR, which is the two’s complement of R; subsequently, computes U = P3+2CR; ﬁnally, as the bits of P1 and U must be shifted to the left 2n times and n times respectively, the component reduces the ﬁrst and last additions as well as the shift operations in the last line computation of Karatsuba-Ofman’s algorithm to a unique addition that is depicted in Fig. 3(b). 

### PDF 第 5 页

Fig. 3. (a) Operation performed by ShiftnAdder2n and (b) Last addition performed by the ShiftSubnAdder2 

### PDF 第 6 页

48 N. Nedjah and L. de Macedo Mourelle 

### PDF 第 6 页

The modiﬁcations of Karatsuba-Ofman’s algorithm we introduced in the pre- vious sections will improve the space and time requirements of the imple- mentation if and only if the the 4-bit multiplier, i.e. FourBitsMultiplier in Fig. 2 is implemented eﬃciently. For this purpose, we specialise once again the Karatsuba-Ofman’s algorithm. Let A = ⟨A3A2A1A0⟩, B = ⟨B3B2B1B0⟩ and P be the product AB, with P = ⟨P7P6P5P4P3P2P1P0⟩. Applying Equa- tion (5) we can compute P as in Equation (13) and Equation (14), wherein AL = ⟨A2A1A0⟩and BL = ⟨B2B1B0⟩and 0i is a run of i zeros. Assuming that ⟨A3A2A0⟩⟨B2B1B0⟩= ⟨C5C4C3C2C1C0⟩then, we can compute the bits forming product P as indicated in Equation (15) and Equation (16), wherein CH = ⟨C5C4C3⟩and Cy is the most signiﬁcant bit of the sum, i.e. the carry out signal of summation process. Based on these eqautions, we designed the hardware architecture of an eﬃcient 4-bit multiplier. 

### PDF 第 6 页

The multiplier of Fig. 5 uses a 3-bit multiplier to yield the product of the lower 3 bits of X and Y and a 3:1-adder to perform the necessary two 3-bit additions. It also employs 8 and-gates. The 3-bit multiplier, denoted by ThreeBitMultiplier, is implemented using the most compact and most eﬃcient 3-bit multiplier that was obtained through an evolutionary process \[6\]. It uses 24 gates and is the 8-levels circuit shown in Fig. 6. 

### PDF 第 7 页

6 Area and Time Requirements 

### PDF 第 7 页

The design of the fully recursive as well as the less recursive were engineered using the Xilinx Project Manager (version Build 6.00.09) \[7\]. The design was elaborated using VHDL and implemented into logic blocks using SPARTAN S05PC84-4. 

### PDF 第 7 页

Table 2 shows the time and area in terms of required CLBs obtained from the Xilinx project manager for the fully recursive (KO) versus the adapted and less recursive (ALKO) Karatsuba-Ofman’s multiplication algorithm. Table 3 shows the delay and area required by the hardware implementation of the modiﬁed Booth multiplier which uses a Wallace tree for adding up the partial products (BW) and another hardware implementation of Booth’s algorithm that uses a redundant binary Booth encoding (PRB) \[8\]. The engineered Karatsuba- Ofman multiplier works faster than the other three multipliers. However, it con- sumes more hardware area. Nevertheless, it also improves also the the area× time factor. Moreover, we strongly think that for larger operands, the proposed Karatsuba-Ofman multipliers will yield much better characteristics. 

### PDF 第 8 页

50 N. Nedjah and L. de Macedo Mourelle 

### PDF 第 8 页

Table 3. Delays and areas for diﬀerent multipliers 

### PDF 第 8 页

1. T. ElGamal, A public-key cryptosystems and signature scheme based on discrete 

### PDF 第 8 页

smart cards, Ph.D. Thesis, Catholic University of Louvain, (1998) 5. N. Nedjah,L. Mourelle, A reconﬁgurable recursive and eﬃcient hardware for 

### PDF 第 8 页

Karatsuba-Ofman’s multiplication algorithm, Proc. of IEEE Conference on Con- trol Applications, (2003) 6. J.F. Miller, D. Job and V.K. Vassilev, Principles in the evolutionary design of digital 

### PDF 第 8 页

circuits, Journal of Genetic Programming and Evolvable Machines 1, (2000) 259–288 7. Xilinx, Inc. Foundation Series Software, http://www.xilinx.com. 8. J.H. Kim, J. H. Ryu, A high speed and low power VLSI multiplier using a redundant 

