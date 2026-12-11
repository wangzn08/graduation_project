# A reconfigurable recursive and efficient hardware for Karatsuba-Ofman's multiplication algorithm

[PDF](../../../references/POLY_GF/R035-0.pdf) · SHA-256 c958ffd3645a4141139ef377ebdbd8450a857c1fa683b1aa1b7d7bf1021b53ae

共 2 个表格区域、15 行、2 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R035-P002-F01 · PDF 第 2 页 · Table I

Table I .  As it is clear from Table I, computing the third

[原表](R035-P002-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R035-P002-F01-R001 | follows, wherein Size(X) = 2n, Z, and U, are the high parts |
| R035-P002-F01-R002 | of Z and U respectively and Z, and U, are the low parts of Z |
| R035-P002-F01-R003 | and U respectively. Note that Z, and U, may be equal to 0 |
| R035-P002-F01-R004 | or 1. |
| R035-P002-F01-R005 | Productj = ZU |
| R035-P002-F01-R006 | = (Z, 2" + Z/,)(UH 2" + U,) |
| R035-P002-F01-R007 | = 22fl(Z/,UH) t 2"(ZHUL + Z/,U,) + Z,U, |
| R035-P002-F01-R008 | Depending on the value of Z, and U, the above |
| R035-P002-F01-R009 | expression can be obtained using one of the alternatives of |
| R035-P002-F01-R010 | Table I . As it is clear from Table I, computing the third |
| R035-P002-F01-R011 | product requires one multiplication of size n and some |
| R035-P002-F01-R012 | extra adding, shifting and multiplexing operations. So we |
| R035-P002-F01-R013 | adapt Karatsub-Ofman's algorithm of Figure 1 to this |
| R035-P002-F01-R014 | modification as shown in the algorithm of Figure 2. |

## R035-P005-F01 · PDF 第 5 页 · Table 2

Table 2 Delays and areas far different multipliers

[原表](R035-P005-F01.png) · 提取方式 pdf_text

| 行号 | our multiplier for a hardware multiplier which partial products Booth’s algorithm encoding (PRB) (dW02). This delays are | (KO) together implementation uses a ( B W), another that uses and the is given for three expressed in ns. | with those obtained from \[I41 of the modified Booth Wallace tree for adding up the hardware implemeritatiori~of a redundant binary Booth TN Synopsys library multiplier different operand sizes. The These delays are represented |
| --- | --- | --- | --- |
| R035-P005-F01-R001 | graphically ;in | Figure 9. | Table 2 also shows the area |

## 正文指标与公式原文

### PDF 第 1 页

A Reconfigurable Recursive and Efficient  Hardware for Karatsuba-0 fman ’ s  Multiplication Algorithm  

### PDF 第 1 页

THE practicality of a cryptosystem \[I\], \[2\], \[3\] is often  determined based, on how fast an encryptionidecryption  operation  can be done., Modular exponentiation is  scrambling operatio!  used in most cryptosystems. It  consists .of performing modular multiplication- repeatedly.  Modular multiplication  can  be performed by .first  mujtiplying .then reducing or by  interleaving the  multiplication and reduction steps \[4\]. The former way is  

### PDF 第 1 页

~  preferred as there are very fast multiplication algorithmsas  they were over studied \[5\]. \[6\], 171 while the latter is used  when there is only a limited. storage as it is the case of  smart cards \[8\]. Here, we concentrate on specifying a novel  recursive hardware that is- most adequate to the ‘recursive  lication algorithm-proposed by Karatsuba and Ofman  

### PDF 第 1 页

Karatsuba-Ofman’s algorithm is considered one of the  fastest ways to multiply long integers. Generalisations of  this algorithm were shown to be even faster than  SchBnhage-Strassen’s FFT method \[7\].  

### PDF 第 1 页

Karatsuba-Ofman’s algorithm is based on a divide-and-  conquer strategy. A multiplication of a 2n-digit integer is  reduced to two n-digits multiplications, one (n+l)-digits  multplication, two n-digits subtractions, two left-shift  operations, two n-digits additions and two 2n-digits  additions. Karatsuba-Ofman’s algorithm will be explained  in details in the next section.  Even though this algorithm was proposed long ago and  as far as we know, there is no published hardware  implementation for this algorithm. In contrast with the  work presented in this paper, and after an extensive paper  research, we only found publications on hardware  implementations of Karatsuba-Ofman’s algorithm adapted  to multiplication in the Galois fields \[9\], \[IO\]. Unlike in our  implementation, the addition (mod 2) of two bits in these  implementations delivers a single bit using a xor gate In  contrast with these, our implementation cares about the  c q o u t  bit, as it is necessary to obtaining the product. It is  unnecessary to emphasise that this makes the designer face  a completely different problem as eiplained later on.  The hardware specification is expressed using the most  popular hardware description language VHDL \[I  I\]. Note  that VHDL does not provide a recursive feature to  implement recursive computation \[12\]. The proposed  model exploits the generate feature to yield the recursive  hardware model.  This paper is organised as follows: In Section 2, we  describe the Karatsuba-Ofman’s algorithm and sketch its  complexity. In Section 3, we adapt the algorithm so that it  can be implemented efficiently. In Section 4, we propose a  recursive and eficient architecture of. the hardware  multiplier for Karatsuba-Ofman’s algorithm. In Section 5,  we implement the proposed hardware using the XilinrTM  project manager and present some figures concerning time  and space requirements of the obtained multiplier. We then  compare our hardware with a SynopsisTM library multiplier  and two other multipliers  that implement Booth’s  multiplication algorithm. Finally, we conclude in Section 6.  

### PDF 第 1 页

11. KARATSUBA-OFMAN’S ALGORITHM : ...  . - We now describe the details of Karatsuba-Ofman’s  multiplication algorithm \[6\]. Let X and Y be the binary  representation of two long integers:  

### PDF 第 1 页

We wish to compute the product XI‘. The operands X  ~. -  ..-  ’ .  The &hors &;e with the state Universilyof Rio de Janeiro, Faculty of - and  can be decomposed into to equal-size parts xH and  .-  -~n~ineering.  ~ e ~ a r t m ~ l i t   of system Engineering and Computation,  - XL, YH and YL respectively, ~which represent the n higher  S2o Francisco Xavier, 524, 50. andar, Bloc0 D, Sala 5022, Marams, Rio . order bits and lower order bits of Xand Y. Let k = 2n. If k is  

### PDF 第 2 页

wherein 6k is a number of one-bit operations to compute all  the additions and shift operations. Considering that  

### PDF 第 2 页

The Karatsuba-Ofman's algorithm is based on the  above observation and so the 2n-bits multiplication can be  reduced to three n-bits multiplications, namely XHYH, X,Y,  and (X, + XI,)(Y,  + YL). The Karatsuba-Ofman's  multiplication method can then be expressed as in the  algorithm in Fig. 'I. wherein function Sizefa returns the  number of bits of X ,  function High(X) returns the higher  half part ofX, hnction Low(X) retums the lower half ofX,  RighlSh@(X, n) returns X n  and OneBilMulliplication(X, Y)  retums.XY when both X and Y are formed by a single bit. If  Size(X) is odd, then High(X) and Low(X) right-pad X with a  zero before extracting the high and the low half  respectively.  

### PDF 第 2 页

follows, wherein Size(X) = 2n, Z, and U, are the high parts  of Z and U respectively and Z, and U, are the low parts of Z  and U respectively. Note that Z, and U, may be equal to 0  or 1.  

### PDF 第 2 页

Depending on the value of Z, and U,  the above  expression can be obtained using one of the alternatives of  Table I .  As it is clear from Table I, computing the third  product requires one multiplication of size n and some  extra adding, shifting and multiplexing operations. So we  adapt Karatsub-Ofman's algorithm of Figure 1 to this  modification as shown in the algorithm of Figure 2.  

### PDF 第 2 页

We now modify Karatsuba-Ohan's algorithm of  Figure 1 so that the third multiplication is performed  efficiently. For this, consider the arguments of the third  recursive call, which computes Product3. They have  Size(4/2+1 bits. Let Z and U be these arguments left-  padded with Size(X)/Z-l 0-bits. So now Z and U have  Size(X) bits. So we can write the product Product, as  l'ablel Computing eflicienlly the third product  

### PDF 第 3 页

The component KarafsubaOfman implements the  port (  algorithm of Figure 2. Its interface is given in Figure 3. The  input ports are the multiplier Xand the multiplicand Y and  the single output port is the product XY. It is clear that the  1 :   . .   multiplication of 2 n-bit operands yields a product of 2n-  bits product. The VHDL recursive specification of the  component architecture is given in the concise code of  Figure 4.  

### PDF 第 3 页

The architecture details of the component KurutsubaOfmun  are given in Figure 5. The signals ,WI, and SY, are the two  n-bits results of the additions XH + XY and YH + Y,,  

### PDF 第 4 页

The component ShifrnAdd (in Figure 5 )  first computes  the sum S as Sf,, + SY,  Sf,,, SY,,, or 0 depending on the  values of CX and CY (see also Table I). Then computes  Product; as depicted in Figure 6, wherein T represents  cx XCY.  The  computation  implemented  by  component  ShiftsubnAdd (in Figure 5 )  i.e. the computation specified in  the last line of the Karatsuba-Ofman algorithm in Figure I  and Figure 2 can be performed efficiently if the execution  order of the operations constituting it is chosen carefully.  This is shown in the architecture of Figure 7.  

### PDF 第 4 页

Component ShiflSiibnAdd proceeds as follows: first  computes R = Product, + Productz; then obtains 2CR,  which is the two's complement of R; subsequently,  computes U = Product; + 2CR finally, as the bits of  Product, and U must be shifted to the left 2n times and n  times respectively, the component reduces the first and last  additions as well as the shift operations in the last line  computation of Karatsuba-Ofman's algorithm (see Figure 1  and Figure 2) to a unique addition that is depicted in Figure  

### PDF 第 5 页

The design was done using the XilimTM Project  Manager (version Build 6.00.09) \[I31 through the steps of  the classical design cycle: simulation, synthesis and  programming. The design was implemented into logic  blocks using a specific device family, namely SPARTAN  SO5PC84-4. -  As explained in Section 4, the proposed multiplier  reduces to an ensemble of adders. These adders are  implemented using ripple-carry adders, which can he very  efficiently implemented into FPGAs as the carryout signal  uses dedicated interconnects in the CLB and so there is no  routing delays in the data path. An n-bit ripple-carry adder  is implemented using n/2+2 CLBs and has a total fixed  

### PDF 第 5 页

Table 2 shows the delay introduced and area required by  our multiplier (KO) together with those obtained from \[I41  for a hardware implementation of the modified Booth  multiplier which uses a Wallace tree for adding up the  partial products ( B  W), another hardware implemeritatiori~of  Booth’s algorithm that uses a redundant binary Booth  encoding (PRB) and the Synopsys  library multiplier  (dW02). This is given for three different operand sizes. The  delays are expressed in ns. These delays are represented  graphically ;in Figure 9. Table 2 also shows the area  required by our multiplier compared with those needed for  the implementation of BW, PBR and DW02. The areas are  given in terms of total number of gates necessary for the  implementation. These results .are represented graphically  in Figure IO.  ,  ~  

### PDF 第 5 页

Table 2 Delays and areas far different multipliers  

### PDF 第 5 页

It is clear from Figure 9 and Figure I O  that the  engineered Karatsuba-Ofman multiplier works much faster  than the other three multipliers. However, it consumes  mare hardware area. Nevertheless, the histogram of Figure  

### PDF 第 5 页

I I ,  which represents the meaxfime factor for the four  compared  multipliers  implementations,  shows  that  proposed multiplier improves this product. So, our  multiplier improves the areaxtime factor- as well as time  requirement while the other three improve area at the  expense of both time requirement and the ureuxfime factor.  Moreover, we strongly think that for larger operands, the  proposed Karatsuba-Ofman multiplier will yield very much  better characteristics, i.e. time and area requirements as it is  clear from Figure 9, Figure 10 and Figure I I .   

### PDF 第 5 页

In this paper, we specified and implemented the  hardware component for the recursive Karatsuba-Ofman’s  algorithm for long number multiplication. This algorithm  reduces the multiplication of 2n-digit multiplication to two  n-digit multiplications and one n+l-digit multiplication  plus  some extra addition,  subtraction and shifting  operations. We modified Karatsuba-Ofman’s algorithm so  that 2n-digit multiplication is performed through only three  n-digit multiplications plus some extra addition, subtraction  and shifting operations. The proposed multiplier improves  the areaxlime product as well as time requirement while  the other three improve area at the expense of both. time  requirement and the factor areaxtime.  

### PDF 第 6 页

R.L. Rivest, A. Shamir and L. Adleman. A method for  obtaining  signatures  and  public-ke.v  cryptosystemr.  Communication of ACM. vol. 21, pp. 120-126, 1978.  W. Diffic and M.E.  Hellman,  New direclions  in  cryptogrophy, IEEE Transactions on Information Theory,  vol. 22, pp. 644-654, 1976.  T. EIGamal, A public-key c'yptosysrems and signnturv  scheme based on discrete logarithms, IEEE Transactions on  Information Theory. vol. 3 I ,  no. 4; pp. 469-472, 1985.  C. K. KO?; High speed RSA implementalion. Technical  report, RSA Laboratories. RSA Data Security Inc. CA,  version 2, I 994.  C.H. Lim. H.S. Hwane and P.J. Lee. Fast modular  

### PDF 第 6 页

~  reduction wirh precompatation. In Proceedings of Korea-  Japan Saint Workshop on Information Security and  Cryptology; Lecture Notes in Computer Science, vol. 488;  pp. 323-334, 1991.  D.E. Knuth,  The  arr  of  computer ' programming:  seminumerical algorithms, vol 2. 2"d Edition, Addison-  Wesley, Reading, Mass._ 1981.  D. Zuras, On squaring and multiplying large integers, In  Proceedings of International Symposium on Computer  Arithmetic, IEEE Computer Society Press, pp. 260-271,  1993.  

### PDF 第 6 页

\[8\]  S.F. Dhem, Design of an eflcient public-key cyprographic  library for RISC-based smart cards, Ph.D. Thesis, Faculty  of Applied Science. Catholic University of Louvain, May  1998.  191  M. Sung, F. Madtener. h4. Emst and S.A. Huss, A  reconfigurable coprocessor for finite field multiplication in  GF(2'7, Proc. of IEEE Workshop on Heterogeneous  Reconiigurablc systems on Chip, Hamburg, Germany, 2002.  \[IO\] C. Paar, A new architecture for a parallel finite field  multiplier with low complex;@ based on cnmposile fjelds,  IEEE Transactions on Computers, vol. 45, no. 7, pp. 856-  861, 1996.  1111 Z. Navabi. I'HDL - anacusis and modelling qf digital  systems, 2"d Edition, MacCrawHill, 1998.  \[ 121 P.J. Ashenden, Recursive and Repetitive Hardware  Models in VHDL, Joint Technical Report, TR  160/12/93/ECE, University of Cincinnati, and TR 93-  19, University of Adelaide, 1993.  \[I31 Xilinx,  Inc.  Foundation  Series  Sofmare.  http://w,ww.xilinx.com.  \[I41 S.H. Kim, I. H. Ryu, A high speed and low power I'LSl  multiplier using a redundant binary Booth encoding, Proc.  of 6Ih Korean Semiconductor Conference, PA-30, 1999.  

