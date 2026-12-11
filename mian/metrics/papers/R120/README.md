# New reed solomon encoder design using galois subfield multiplier

[PDF](../../../references/RS/R120-2005.pdf) · SHA-256 af7811dcd2b16243a388129904bd447d5544ed5926623f40ed1b707aa6d2817e

共 1 个表格区域、2 行、5 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R120-P002-F01 · PDF 第 2 页 · Table I

Table I. 15s!

[原表](R120-P002-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | Table I. Power Representation | 15s! ibols in GF(24)field Polynomial Representation | 4 tuple or binary Representation |
| --- | --- | --- | --- | --- |
| R120-P002-F01-R001 |  | 0 |  | 0000 |
| R120-P002-F01-R002 |  | 1 | 1 | 1000 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract-A  new  RS(Reed  Solomon) Encoder  design method, using Galois Subfield GF(2') Multiplier,  is describe& The Encoder is designed  using Erasure  Correction  method. Here  New  Multiplier  in  GF(2&) is designed, which is simpler  and  faster  than  the  classical  GF(2') Multiplier,  using  the  Galois Subfield GF(2') Multiplier.  Keywords: RS(Reed Solomon), Syndrome, Encoder,  Decoder, Erasure, Galois Field(GF)  

### PDF 第 1 页

. . Reed Solomon coding theory is very famous well known  nonbinary error correction method for Digital. Electronic  Devices (Consumer and Communication products.)\[3\].  In  this  paper,  new RS(Reed  Solomon)  Encoder design  method is proposed  using Erasure  correction algorithm of  RS  decoder\[2\].  Especially  new Multiplier in  GF(2') is  implemented  using its  Galois Subfield GF(2') Multiplier. The new  Subfield  Multiplier is much . simpler and faster than before,  So  More  efficient  RS  Encoder  design  is  Possible\[ 11.  

### PDF 第 1 页

In chapter 2, we briefly described RS(Reed Solomon)  ECC method For example we describe how to calculate  syndromes, design RS encoder & decoder. Also Galois  Field product, addition (subtraction) methods are briefly  described with table and Diagram. In chapter 3, we show  the New RS Encoder design method is described. Here  Erasure Correction method of RS decoder is used.  Example is  showing  the  resultant  syndromes are  zeros as expected. In CDP(Compact Disc Player) , 4  erasure values are the desired 4 Parities of its RS  Encoder.  In chapter 4, the new Multiplier, in CF(27, design  method is  described. Inversing  and  Dividing  can  be  done using  Multiplier only. Definitely the  new  Multiplier, using Galois subfield GF(2') Multiplier, is  much  more  efficient  than  the  direct  GF(2*)  Multiplier  

### PDF 第 1 页

In chapter 5 conclusions are made. Gate  counts  Comparison between the new Multiplier' and the old  one is  shown.  Also  Brief  algorithms  how  the  Inversing  and Dividing is  done  using  Galois  Multiplier are described.  

### PDF 第 1 页

In CDP, RSC(32,28), on GF(Z8) field, codes is used and  up to 2 symbol errors can be corrected.  

### PDF 第 2 页

Table I. 15s!  Power  Representation  0  

### PDF 第 2 页

When we design a Reed Solomon Encoder, normally  we use the  Encoder  shown 'in  Fig.2.But VLSI  WW of this method is very complex, because there  are separate RS Encoder and Decoder 'md Encoder  itself is not so simple in HW  wise also.  

### PDF 第 3 页

Here to save the Encoding HW(Hardware) we  briefly  describe  the  encoding hardware ,which is  the Erasure  corrector  of  the RS Decoder. So  Encoder is  part  of  the  RS  decoder and  we  neednot  design  the  separate Encoder saving the  Encoder HW \[2\].  

### PDF 第 3 页

< Encoding Steps>  1.  Assume arbitrary parity values ( Normally  assumeo) :P’,P  1 , ~   Z , . . . , ~ ’ a l   2.  Using K syndromes  calculated by  the  cct in Fig. 3, Erasure Decoder get the  K Erasure Values.  3. K Erasure  values are added to  the  assumed Parities and the result values  Are True Parities.  

### PDF 第 3 页

(i =0,1,2,3)  are parities and D, Cj=4,5, ... ,31) are data  bytes. If D, i3=3,4, ..., 30) = 0, D3, = a’ =I , Find  the Correct Parities P,( i=O  to . 3 ) .   <Sol>  Parity  positions are known so this  is the Erasure  Correction case. Because all  assumed Parities are  0  and using given data bytes, we calculate syndromes .  s, = C(aO)= 1  

### PDF 第 3 页

equations  (1)  and (2),  

### PDF 第 3 页

So  From Fig.4 and  Equation (3), we find  correct  Pasrities as follows.  

### PDF 第 4 页

Using this  Correct Parities, we find all  zeros  and this is correct.  syndro'mes Si , j=O to 3 are  

### PDF 第 4 页

in this section , we describe how to simplify  the multiplier using  GaIois subfield\[  1.  The  Multiplier  is  most  important HW in  RS  Codec  and Division can be done using Multiplication only.  Using the  Multiplier  in  this  section RS Encoder  can be simplified and faster. In Fig. 5  we draw the  New Multiplier block diagram \[ 1 3.  

### PDF 第 4 页

Let ak is in GF(2') field as (bo, bl, ..., b,), it can be  expressed  as at= a + bp where a  and  b is  in  GF(z4) field  and p is  in GF(2*) . Here a and b are  (zo,z~,z~,z~)  and (r4,q,a,z7) respectively. All b,, 3 (j=O to  

### PDF 第 4 页

7)   CY^ 1314  ( z1+  B Z ~ + ~   ) $, y ~ G F ( 2 3  and y4 = $+I  (GF(Z4) Primitive  Polynomial) .  Then  

### PDF 第 4 页

This is the desired multiplication core formula for  GF(2') elements using GF(Z4) elements. The y multiplier  is calculated as  follows . Suppose that element  A=ao+alyfa2~+a3$.  Then y A = a o y + a I ~ + a z ~ ~ a ~ y ' = a ~ + a ~ ~ ~ a ~ ~ + ( a ~ + a ~ ( Since y4$ +1) , So The circuit  Also The circuit for CO , CI can be drawn  using the  y multiplier, mutiplier, and adder  in  GFQ4) field.  

### PDF 第 4 页

A=%+alp,  B=b0+b$ . Then  a l = d  and  bo=a'2,bl=a13 in GF(Z4) using Equation (5). Now from  equation (S), Co=ar24+a'9y = a9+a4y = CL' using the  circuit in Fig.6. Also CI=a12(a6+a'3)+a4 = a5 using  

### PDF 第 5 页

5. Conclusions  With the implementation of the multiplier, the  dividerAnd the inversion circuit over GF(2’) by using the  subfield  GF(Z4), the idea presented in the paper simplies  the circuit and performs high speed operation by decreasing  the number of logic gates \[ 11.  Also  RS encoder can  be  implemented  using  the  circuit of  Erasure correction .RS decoder . This  means we  don’t need separate  RS encoder and  decoder  €or  RS  codec  in  digital AV  I  Communication devices.  So implementing  the  RS  codec is just  implementing RS decoder including RS  erasure decoding circuit,  resutting  in  greately  reducing RS codec HW circuitry\[ 2 1.  

### PDF 第 5 页

\[l\]. US patent number 5227992, ‘‘ Operational Method  and Apparatus over GF(27 using a Subfield GF(2mn)”,  Man-young Lee, Hyeong-Keon An et al., 1993 Jul. 13  

### PDF 第 5 页

\[23. Hyeong-Keon An, TS Joo et al, ‘‘ The New RS  Ecc Codec  For  Digital Audio  and  Video”, IEEE  CES Conference paper, PP112-115,1992  1  \[3\]. Lee Man Young, ‘‘ BCH coding and Reed-Solomon  Coding theory,” 1990, Minumsa(Daewoo Academic Press).  

### PDF 第 5 页

\[4\]. Sunghoon Kwon and Hyunchul Shin, ‘‘ Anarea-  efficient  VLSI  architecture  of  Reed-Solomon  decoderiencoder for digital VCRs, ” IEEE Transactions on  Consumer Electronics, Vol. 43, No.4, Nov. 1997  

