# An approach to double error correcting Reed-Solomon decoding without Chien search

[PDF](../../../references/RS/R094-0.pdf) · SHA-256 e48f537ffddc1d753315f41cddfe4854b6750d80477eb21d9011587fcb0fe2af

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

A fast decoding algorithm for double error correct-  ing Reed Solomon (RS) codes is presented. A new  approach to the RS code decoding is introduced to  eliminate the Chien search, to reduce substantially  the root search time and hence to increase the de-  coding speed. It is interesting that the error locating  time almost constant as the number of bits per sym-  bol is increased. The algorithm finds suitable for  microprocessor-based as well as VLSI implementa-  tions. Various RS codes are considered. Complexity,  memory space and decoding time are all minimized  as compared to the normal Chien search approach.  1. Introduction  

### PDF 第 1 页

is commonly used. As a result of the best construc-  tion, highest correction capability and most of all  its ability of correcting both random and burst er-  rors, the Reed Solomon codes find much suitable for  use in these applications.  Furthermore, the mes-  sage length of this ARQ system is normally specified  within 80 to 100 bits long, the double error correct-  ing code is  For example, the shortened  RS \[16,12,2\] was designed and first used in the radio  remote control for the EXPO86 Light Rapid Transit.  By introducing this RS code, the author could bring  the system BER from 85% to 98% which is better  than the required specification of 95%.  

### PDF 第 1 页

Fast decoding of low rate and short double error cor-  recting RS codes such as RS\[16,12,2\] code can be  implemented using a lock-up table method. The de-  coding information is pre-processed and stored in the  ROM. Hence, this method is traced off the decoding  time for the memory space. However, for high rate  and long codes, the look-up table technique is be-  coming inconvenient because the memory space is  rapidly increased.  

### PDF 第 2 页

Double error-correcting RS codes can be defined as  in \[3\]. For any given positive integer m 2 3 and  the correction capability T = 2 ( i e . ,  double errors),  there exists an RS code:  (i) Block length N = 2" - 1  (ii) Number of information symbols K = N - 2T =  N - 4, since each symbol is m-bits, then the infor-  mation bits are (:N - 4)m bits.  (iii)Minimum distance d = 2T + 1 = 5  The generator polynomial G(z) is normally chosen  as a self reciprocal polynomial which is given  

### PDF 第 2 页

Step3 : Combine R(z) and X(N-K)M(z)  to obtain  the codeword polynomial C(x) which can be expressed  

### PDF 第 2 页

where a is a primitive clement in the Galois field  GF(2m) and I = 2"-'  - T = 2"-l - 2. The ratio  K/N is called the rate of the RS code.  

### PDF 第 2 页

The minimum capability of these codes is to correct  at least two random bit errors or a burst of (m + 1)  bits. It can also correct up to N - K erased symbols.  Generally, any error pattern of symbol errors v and  p symbol erasers can be corrected provided that 2v+  p 5 N - A- \[41.  

### PDF 第 2 页

Where UN-1 is the first received symbol and so on.  The error pattern polynomial which specifies the er-  ror locations and their values is  

### PDF 第 2 页

It is clear that the RS code provides an optimum  structure with maximum distance separable codes  and a very large burst error correcting capability. By  int,roducing the self reciprocal polynomial expressed  by Eq (1) we can further reduce the memory space.  

### PDF 第 2 页

where X I  = Q*' and X2  cyi2 are error location  and Y1 and ' 2  are the error  

### PDF 第 2 页

In case of no error in the received codeword, Yl and  Y2 are zero in Eq (7), Therefore all the syndromes  are equal to zero and V(z) is the codeword.  

### PDF 第 2 页

In case of one error, Y2 is zero and from Eq (7) XI  and Y1 are given by  

### PDF 第 3 页

Using our new algorithm and the Chien search ap-  proach, the root locating time for Eq (10) are shown  in Fig. 1 and 2 for m = 3,4,5,6,7  and 8. It is clear  that as m increases the Chien search time is expo-  nentially increasing while our search time remains  almost constant. Comparing with the look-up table  method, our root locating time is about 9 to 10 CPU  cycles more. However, our memory space required is  only N while the look-up table method requires N2.  

### PDF 第 3 页

The error location numbers (XI, X2) are the roots of  C ( x )  = 0. Normally, X1 and X2 are found by simply  evaluating C(z) for x equal to all the elements of the  GF(2m) and compared with zero. This method is  known as Chien search. It is clear that when m is  large this method is not efficient. Another method  is the look-up table where all the possible solutions  are pre-processed and stored in the memory. This  is the fastest way if we have enough memory space.  When the error location numbers are known, the Eq  (7) becomes linear. Hence the error values are easily  determined .  3. RS decoding without Chien Search  

### PDF 第 3 页

Our new algorithm demonstrates an optimal solution  for both decoding time and memory space required.  4. Conclusions  

### PDF 第 3 页

(i) constant decoding time while that of the Chien  search is exponentially increasing when m is getting  larger as shown in Fig. 1 and Fig. 2.  

### PDF 第 3 页

when CT~ and 13 are known.  

### PDF 第 3 页

\[l\] S.Le-Ngoc, T.Le-Ngoc and V.K. Bhargawa; "De-  sign Aspects and Performance Evaluation of ATCS  Mobile Data Link."  \[2\] S.Le-Ngoc, "Design of An Adaptive Coding and  Retransmission Strategy For A Multipath Fading Chan-  nel".  \[3\] S.Lin and D.J. Costello; "Error control coding."  Printice Hall, 1983.  \[4\] Y.R. Shayan ; "Versatile Reed-Solomon Decoders."  Ph.D. thesis August 1990, Concordia University, Mon-  treal, PQ.  This algorithm is being considered for a patent ap-  plication by the Memorial University of Newfound-  

