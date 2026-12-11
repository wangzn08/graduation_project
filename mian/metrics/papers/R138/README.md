# A low power error detection in the Chien Search Block for Reed-Solomon code

[PDF](../../../references/RS/R138-2012.pdf) · SHA-256 e366be3237cbb5a9f73f0aedffd65518b32732770b0de5291f310512d6576403

共 1 个表格区域、14 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R138-P003-T01 · PDF 第 3 页 · Table I

TABLE I.      NUMBER OF MINIMIZED  LOGIC GATES FOR

[原表](R138-P003-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R138-P003-T01-R001 | TABLE I. NUMBER OF MINIMIZED |
| R138-P003-T01-R002 | DIFFERENT ERROR LOCATOR |
| R138-P003-T01-R003 | Error locator Number of |
| R138-P003-T01-R004 | polynomial logic gates |
| R138-P003-T01-R005 | for the |
| R138-P003-T01-R006 | basic |
| R138-P003-T01-R007 | circuit |
| R138-P003-T01-R008 | Λ(X)=AX2+BX+C 11 |
| R138-P003-T01-R009 | Λ(X)=AX3+BX2+CX+D 15 |
| R138-P003-T01-R010 | Λ(X)=AX4+BX3+CX2+ 19 |
| R138-P003-T01-R011 | DX+E |
| R138-P003-T01-R012 | . |
| R138-P003-T01-R013 | . |
| R138-P003-T01-R014 | . |

## 正文指标与公式原文

### PDF 第 1 页

Hlou Lamari  Laboratory of Electrical Engineering and Energy System.  Faculty of Sciences, University Ibn Tofail Kenitra, Morocco  hloul@yahoo.com         Abstract—The Reed-Solomon (RS) codes are widely used in  communication systems and data storages to recover data from  possible errors that occur during transmission and from disk  error respectively. This paper describes a new method for error  detection in the Chien Search block of RS decoders. The main  feature of this method is to introduce a factorization of the error  locator polynomial, which allowed us to reduce the number of  components required to implement the algorithm of Chien  Search Block of RS decoders on FPGA board and consequently  reduces the power consumption with a percentage which can  reach 50 % compared to the basic RS decoder. The design for  Chien Search Block was created and the hardware description  language source code was generated and simulated using  Quartus software tools.  

### PDF 第 1 页

The Reed-Solomon codes have found applications  in the  world of conservation of digital information, as well as in  communication systems. We find for example the code RS  (255,233,33) which is used by the NASA2 in space  communications. Different versions in the Galois Field  exponent eight binary GF (28) is founed in the CD, DVD, and  HDTV \[1\] broadcast, and then in other versions GF (27) are  found in cable modems \[2\]. A Reed-Solomon code is a block  code and can be specified as RS (n, k) as shown in Figure.1 the  variable n is the size of the codeword with the unit of symbols,  k is the number of data symbols and 2t is the number of parity  symbols each symbol contains m number of bits \[3\].  

### PDF 第 1 页

The objective of this work is to prove that it’s possible to  reduce a large number of components in the Chien Search  Block by using a new method called factorization method  which followed us to conceive an other circuit of Chien Search  Block \[4\]. With an important number of minimized logic gates.   

### PDF 第 1 页

If the expression reduces to 0 Λ (α-i) = 0, then that value of  x is a root and identifies the error position else the position  does not contain an error.  

### PDF 第 1 页

A. Factorization method   The factorization method  is the method in which we  factorize with x the error locator polynomial such that (xn,  where n ≥ 2) should not be depicted in the expression of the  error locator polynomial. And with this method we can  conceive another form of the circuit of the Chien Search i.e. we  can minimize a large number of the used logic gates in the  

### PDF 第 2 页

circuit, and therefore we will have a low power consumption  on this circuit. If we take the case of RS (15, 11) the error  locator polynomial is:  

### PDF 第 2 页

    Figure 3. Simulation of the basic circuit (equation 4) with Quartus II  With a0, a1 et a2 represent respectively α0, α1, et α2 of  figure 2, And  en1, en2 et en3 represent respectively A, B et C.  

### PDF 第 3 页

  Figure 5.  Simulation of the modified circuit (equation 5) with Quartus II    With a0 represent α of figure 6 and srt represent the error  position  

### PDF 第 3 页

B. Comparison of circuits   According to the simulation we managed to get the same  result in comparison with the modified circuit but with an  important number of minimized logic gates. This minimization  can save a percentage of power which can reach 50%  compared to the basic circuit.   

### PDF 第 3 页

The table 1, shows the number of the used logic gates by using  the basic circuit and the number of used logic gates by using  the modified circuit for different error locator polynomials.      

### PDF 第 3 页

CONCLUSION                      The modified circuit depends on the degree of error locator  polynomial. The more the degree of locator polynomial  increases the more the number of minimized logic gates  becomes more important and takes as value the double of  polynomial degree. in other words, if the polynomial degree is  n, deg (P (X)) = n then the number of  minimized logic gates is  2n. This minimization reduces the power consumption \[7\] with  a percentage which can reach  50 % compared to the basic  circuit \[8\] and plays a very important role in the  standard DVB  and in particular the  standard  DVB-T. Finally the   factorization method is a new method which can be considered  an added value \[9\] for the chien search block and  mainly  Reed-Solomon codes, which reduces a large number of used  logic gates.  ACKNOWLEDGEMENT   

### PDF 第 3 页

\[1\] Y. Chang, T.K. Truong, and J. H. Jeng, “VLSI architecture of modified  Euclidean algorithm for Reed-Solomon code,” information sciences.I- Shou university, kaohsiung country, kaohsiung 840,Taiwan, ROC, vol.  155 ,  pp. 139–150,  May 2003.   \[2\] P.  Djiknavorian,“  Codes  de  Reed-Solomon  Etude  et  simulation,”unpublished.  \[3\] H. Wang, W. Chang and J. R. Cruz, “Performance of a Chase-type  decoding algorithm for Reed-Solomon codes on perpendicular magnetic  recording channels,” Journal of manetism and magnetic materials, vol.  320, pp. 3124–3127, August  2008.,in  press.  \[4\] R. Huynh, G. Ning, and Y.Huazhung, “A Low Power Error detection in  the syndrome calculator Block for Reed-Solomon codes RS:  (248,1881),” J. Tsinghua Science and Technologie, vol. 14, pp 474-477,  August 2009.,in  press.  \[5\] P. Mursanto, “Generic Reed-Solomon encoder,”MAKARA, SAINS,  vol.10, pp. 58-62, November 2006.   \[6\] BBC Research and Development,“Reed-Solomon Error Correction,  ”unpublished.   \[7\] J. Allen, “Energy efficient adaptive Reed-Solomon decoding System,  ”unpublished.  \[8\] P.Beelen, K. Brander, “List decoding of Reed–Solomon codes from a  Gr¨obner basis perspective,”J. Journal of symbolic computation, vol. 45,  pp. 773-786, January 2008.,in press.  \[9\] B.Y Bing, E.G. Zeng,” New concatenated soft decoding of Reed- Solomon codes with lower complexities,” The Journal of China  Universities of  Posts  and Telecommunications,vol. 16, pp. 4-7 June  2009.,in press.        

