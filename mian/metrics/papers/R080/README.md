# A parametrical architecture for Reed-Solomon decoders

[PDF](../../../references/RS/R080-0.pdf) · SHA-256 5a44b75b0d96f8b93d6df4d00cdd9125ab0ef02a62a594d00f400be551baac1b

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

A (n, k )  RS code is a block code \[2\] whose code words  are blocks of n symbols, including k symbols of infor-  mation and n - k parity-check symbols. Each symbol  is m-bit-long. Hence, the calculations are performed in  a Galois field of 2"  elements noted G F ( P ) ,  defined  by a primitive monic polynomial f(z) over GF(2) of  degree m. The length of the block code is n = 2" - 1.  The error correcting capability of the code is defined  by 2t + p 5 n - k ,  where t is the maximum number  of erroneous symbols that can be corrected, and p is  the number of erased symbols, which are errors with  known locations.  Due their remarkable capabiiity of combatting combi-  nations of random as well as burst errors, RS codes  have a lot of applications. The digital audio discs  and compact discs use RS codes for the error correc-  tion and error concealment. Other applications include  mobile data transmission systems and high-readability  communications systems. RS codes were also used in  NASA and ESA planetary exploration missions, for the  deep space transmission.  Sections 2 and 3 describe the encoding and decoding  

### PDF 第 1 页

algorithms for RS codes used for our implementation  while section 4 presents the architecture obtained and  secticm 5 presents the estimates in terms of the RS de-  coder complexiity.  

### PDF 第 1 页

Let the sequence of k data symbols in GF(2") be  d = j',do, d l ,  , . . d k - l \] .  The data vector can be repre-  sented by a :polynomial as follows: d(z) = do + dlz +  . . . + ,&-1xk-'.  RS encoding consists in adding n - k  extra-symbo:ls to the k information symbols, obtaining  in thiiii way ia systematic code word. This is done by  adding the remainder of  = p ( z )  to d(z), where  g(z) =:I ~yr~f-'  ncz + ,'+I>  is the generator polyno-  mial of degree n -. k ,  cr is the root of the primitive  polynomial f(3) and d(z) is the data polynomial. The  resulting code polynomialis c(z) = d(z)+p(z).zn-" It  is divisible by g(z), and g(&) = 0 for i = 1,2,. . ., 2t.  There are ah30 other methods for encoding the mes-  sage \[SI. The code word polynomials could be formed  as d(z) . g(z), or an RS code can be generated in the  so-called frequency domain. %ut these codes are not  systematic becanse the k data symbols are not explic-  itly present in the code word. Hence, one extra step is  needed in the decoding process to extract the informa-  tion from the corrected code word.  

### PDF 第 1 页

The task of the decoder is to generate the syndrome  equations, depending on the additive noise, and to  solve them in order to find the locations and the values  of errors and erasures. The following main steps are  required.  Syndro;mes Generator The received code word is eval-  uated at the zero's of the generator polynomial. In  this waby we compute a set {Szt} of non-linear equa-  tions called syndromes: sj = v ( d )  = ~ " - l   a=O  vja'j, j =  1,2,. . , ,2t.  Calcula.tion of Erasure Locator Polynomial The era-  

### PDF 第 2 页

A(p)(z) = l?(z),B(P)(x) = I'(z),Lo = 0, and 5 = 1  if both Ai # 0 and 2Li-1 5 i - 1 + p ,  otherwise 5 = 0.  Then A("-'))(z)  is the resulting polynomial. Similar  equations give the error evaluator polynomial R(z).  Chien Search Algorithm This algorithm consists in  finding the roots of the error locator polynomial and  then the errors positions \[a, 11.  Forney Algorithm, used to compute the values to add  to correct the code word \[2, 11.  

### PDF 第 2 页

The global decoder architecture is shown in Fig. 1.  It mainly consists on five processing blocks eachone  requiring computation in GF(am), which can be per-  formed in either a bit-serial or bit-parallel fashion \[I, 41.  In the following sections the gate-level implementation  of main blocks is described.  

### PDF 第 2 页

The syndromes computation block can be built with  2t = n - IC identical cells. The received code word en-  ters in bit-serial fashion and after a delay we obtain  at the output all the syndromes in bit-parallel fash-  ion. For implementing the T-cell, the triangular basis  multiplication is used \[6\]; then the rows of the Hankel  matrix are generated, the matrix-vector multiplication  is performed and an inverse transformation is made to  obtain the coordinates in the canonical basis. In Fig. 2  the T-cell implementation for GF(24) is shown. At  any clock time we obtain at the output of the flip-flop  register SREG3 a row of the Hankel matrix. Next, we  

### PDF 第 3 页

This is the most complicated block in the decoder  (Fig. 3). The Q ( x )  and h(z) computations are per-  formed simultaneously, according to equation given in  section 3: A($) polynomial has as roots the locations  of errors and erasures, and Q(z) is used later in the  Forney block to correct the errors and erasures. It is  assumed that the control unit generates 6 and the se1  signal. Registers BB2-reg are for polynomials B(z),  A(x), S(Z), R(z) and A(x). All. these registers have di-  mension n - L, except S( z) who has dimension n - k + 1  and at any clock they give at the output a m bit vector.  Each register is large enough to hold the largest pos-  sible degree of its polynomial. Initially registers B(x),  

### PDF 第 3 页

4.4 'Chiensearch and Forney2 Blocks  

### PDF 第 3 页

Using  the  Chien  search  method,  A(l), A.(a-'), A(a-2), . . . ,  are computed.  Each zero in the previous sequence corresponds to an  error, whose value is computed using the Forney algo-  rithm. For the calculation of each term, just a constant  multiplier and a register are required.  The .Forney2 block computes the errors values that  

### PDF 第 4 页

5  Complexity  

### PDF 第 4 页

The decoder complexity is now evaluated at the  functional level. The gate count of basic cells used  to write the block complexity are the following: 2  gates for AND2 and OR2 functions, 8 gates for XOR8  gates, 4 gates for XOR2 and MUX2, 9 gates for a D-  flipflop. In addition, m2m bits are needed for the ROM  storing the inverse values of the GF elements. From  these figures, the following numbers of functional gates  needed by each block have been obtained: Csyndr =  78mt + 64t -k 9772, C C h i e n  = 48mt + 72t - 8, C B e r l e k  =  2"2" +got + 175m 4- 160, C F o r n e y  = 66m+ m2" + 64,  

### PDF 第 4 页

C D a l a l i f o  = 30m2m - 35m, where t = n - k is the  correction capability of the decoder. Instead of the  Datalifo block previously described, a RAM as a LIFO  can be used: in this case the complexity of the block  becomes 2m(2m + 4t). The resulting RS decoder com-  plexity is: C d e e  = 182mt + 2925 + 215m + 5m2m + 208.  The formula calculated for the decoder complexity  should be multiplied by 1.3 to take into account the ex-  tra hardware needed by buffers, control and test. The  graph on Fig. 5 gives the gate complexity of the decoder  with parameter m varying from 4 to 8 and parameter  t varying from 1 to 10.  

### PDF 第 4 页

\[I\] E. R. Berlekamp. Bit-serial Reed-Solomon encoder.  IEEE Transactions on Information Theory, 28(6):869-  874, November 1982.  \[2\] R. E. Blahut. Theory and Practice of Error Control  Codes. Addison Wesley, Reading, Mass., 1984.  \[3\] C.C.Wang, T. K. Truong, H. M. Shao, L. J. Deutsch,  J. Omura, and I. S. Reed. VLSI architecture for com-  puting multiplications and inverses in GF(2").  IEEE  Transactions on Computers, 34(8):709-717,  August  1985.  \[4\] M.A.Hasan and V.K.Bhargava. Division and bit-serial  multiplication over GF(qm). IEE Proceedings-E, Com-  puters and Digital Techniques, 139(3):230-236, May  1992.  \[5\] H. MShao, T. K. Truong, L. J. Deutsch, J. H. Yuen,  and I. S. Reed. A VLSI design of a pipeline Reed-  Solomon decoder. IEEE Transactions on Computers,  34(1):393-403, January 1985.  \[6\] S. B. Wicker and V. K. Bhargava. Reed-Solomon codes  and their applications. IEEE PRESS, New York, 1994.  

