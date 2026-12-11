# FPGA based design and implementation of Reed-Solomon encoder & decoder for error detection and correction

[PDF](../../../references/RS/R153-2015.pdf) · SHA-256 53650d01d9b071d9032df2bd66813215c6677995f781bf4b223a9c863ea01aef

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

2015 Conference on Power, Control, Communication and Computational Technologies for Sustainable Growth (PCCCTSG)  December11-12, 2015, Kurnool, Andhra Pradesh, India    

### PDF 第 1 页

P.Rajendra Prasad,  Assistant Professor,  Dept. of Electronics & Communication Engg,   Sri Venkateswara Engineering College,   Banglore, India  rajisvec@gmail.com     Abstract— This paper addresses to design an R-S(Reed- Solomon) encoder and R-S decoder and verify its functionality on  FPGA. An RTL (register transfer logic) code was developed for  an R-S encoder that takes a 32-bit input data and produces a 48- bit output. The logic synthesis and optimization of the code  was carried out using Quartus II tool. Also, an R-S decoder  was developed that decodes the transmitted data.  

### PDF 第 1 页

Error Checking and Correction method can be done by  identifying the error first and correcting it. Majority of errors  occur due to hardware failure, disturbance or noise in  transmission of data. Hamming method, RRS method, cyclic  method, linear method, convolution method etc. are some of  the error correction codes. Among these most efficient are  Hamming codes & RS codes. Hamming codes are generally  used to correct the errors present in main memory, whereas  RS codes perform error correction both in main memory and  peripheral devices like tapes and disk storage. Reed-Solomon  (R-S) codes are made up of m-bit sequences with m>2. They  are represented as R-S(n,k) for a particular encoded block with  k no. of data symbols that are encoded and n indicates total no  of code symbols. In general, R-S(n, k)=(2m-1, 2m-1-2t),with   n-k=2t is the number of parity symbols. Thorough study has  been made on the Reed-Solomon codes which include both  encoder and decoder part. Some of the basic concepts has  been learnt before going through the RS codes, they are: Finite  fields, Primitive element, primitive polynomial, Galois fields,  Properties of Finite fields, LFSR (linear feedback shift  register) etc. S.Lin and D.J.Costello author of “Fundamentals  of error control coding,” explains the basics of coding, types  of errors and different types of codes \[1\].     Bernard Sklar has proposed a tutorial paper, which  explains about the basics of Reed-Solomon codes, Finite fields  and its properties \[2\].I.S.Reed and G.Solomon has presented a  paper on “Polynomial codes over certain finite fields”, where  

### PDF 第 1 页

he explains about the Galois fields, primitive polynomial and  elements of finite fields \[3\]. Examples related to Reed- Solomon codes are given in \[2, 9\].H.Lee provided a paper  intended to be principally a tutorial introduction to RS  algorithm, its structure, and its analysis \[4, 11\].Todd K.Moon  author of “Error correcting coding: mathematical methods and  algorithm”, explains about the various algorithm and its  applications. Based on the applications, the algorithm has to  be chosen and detail explanation of the algorithm with  mathematical terms and equation \[6\]. T.R.Rao author of  “Error-control coding for computer systems”, explains about  the type of errors that occur in the computer system, causes of  error and the method of controlling these errors \[15\].  D.V.Sarwate explains how the performance in R-S decoder  can be improved \[10,17\]. An RTL code was developed based  on the specification. The RTL code was simulated using  Quartus II, to check the correctness of the developed code.  The logic synthesis and optimization of the code was carried  out using Quartus II tool. The synthesized and optimized  design and the RTL were verified for functionality.  

### PDF 第 1 页

Due to the noise in transmission of data, 0 bit may change  to 1 & vice versa. Hence data may be corrupted. Error  detection and correlation should ensure a reliable delivery of  data. These techniques should detect the errors and  reconstruction with error-free data. An EDAC code protects  the memory contents by using redundant bits. So, the  redundant bits can be added to original data using error- correcting coding techniques. If any changes occur in one or  more bits then Data should be corrected. This is done first  locating the address of error position and applying different  algorithms to make the data error free, which can be explained  in Section V.  

### PDF 第 2 页

consisting of n=2m-1 symbols, each, where m is the symbol  size in bits The encoder divides the information bit sequence  into message blocks of k=n-2t symbols. Each message block  is equivalent to a message polynomial of degree k-1, denoted  as                   m(x)=m0+m1x+m2x2+m3x3+……………….mk-1xk-1  where the coefficient m0, m1, m2, ………..mk-1 of the  polynomial m(x) are the symbols of a message block.  Moreover, these coefficient are elements of GF(2m). So the  information sequence is mapped into an abstract polynomial  by setting the coefficient equal to the symbol value.   R-S(15,11) is considered ,which is shortened to RS(12,8) as  per the given specification. The result of it is shown in section  VI.    R-S encoder uses GF arithmetic operation to add parity  symbols. The Galois field is explained in the previous chapter.  The explanation for generating parity symbols and the  codeword polynomial (encoded output) are explained below.  List of formulae’s that is to be known in R-S(n, k) codes are:    1. Generator polynomial:       g(x)=g0+g1x1+g2x2+………………..+g2t-1x2t-1+x2t  

### PDF 第 2 页

Where g0 ,g1 ,…….g2t-1 are the coefficient from GF(2m).    2. Parity polynomial (redundant polynomial):   p(x) = (x2t *m(x)) mod g(x), where g(x) is the generator  polynomial and m(x) is the message polynomial.    3. Codeword polynomial: c(x) = x2tm(x) + p(x).  

### PDF 第 2 页

The encoding of R-S codes is performed in systematic  form. The codeword is formed by simply appending parity (or  redundant) symbols to the end of the k-symbols. In particular,  codeword k-symbols message block consists of k consecutive  coefficients of a message polynomial, and 2t parity symbols  are the coefficient (from GF(2m)) of a redundant polynomial.  Applying the polynomial notation, it shifts the information  into the leftmost bits by multiplying by x2t, leaving a  codeword of the form       c(x) = x2tm(x) + p(x)          (1)   where c(x) is the codeword polynomial, m(x) is the message  polynomial and p(x) is the redundant polynomial.  

### PDF 第 2 页

The  redundant  polynomial  p(x)  is  obtained  as           p(x)=(x2t*m(x))modg(x)               (2)    So, as R-S codeword is generated using a generator  polynomial, which has such property that all valid codeword  are exactly divisible by the generator polynomial.         g(x)=g0+g1x1+g2x2+……….+g2t-1x2t-1+x2t           (3)     where α is a primitive element in GF(2m) and g0, g1, g2t-1 are  the coefficient from GF(2m), the degree of the generator  polynomial is equal to the number of parity symbols, as per  the given specification     For R-S(12,8) of m=4, here n=12, and k=8 of 4–bit each  (as m=4 as per given specification).and t=2.The generator  polynomial for the above specification will be as g(x) = α10 +  α3x+ α6x2+ α13x3+x4, which is obtained from equation 3. This  generator polynomial is fixed for the above codes  specification. The redundant polynomial p(x) will vary as the  message polynomial m(x) varies.   For encoding the R-S (12, 8) has generated a D-flip  flop as a register, Mux as a switch and a Galois addition and  multiplication tables. The fig 1 shown below is the linear  feedback shift register, which is used for generation the parity  symbols. The encoder is a 2t tap shift register, where each  register is 4-bits wide. The multiplier coefficients are fixed for           R-S(12,8). The coefficients are obtained from the generator  polynomial which is shown above. The Linear feedback shift  register for R-S(12,8) is explained in Fig1. The parity symbols  are sitting in the register, and it just remains to shift them out  one by one  

### PDF 第 2 页

Fig: 1 Linear feedback shift register for a R-S (12,8) code.    For RS(12, 8), if consider   m(x)=α1+α10x+α11x2+α12x3+α1x4+α2x5+α3x6+α4x7   Where the values of α1 =0100, α10=1110, α11=0111, α12=1111,  α2=0010, α3=0001, α4=1100,.   After the eight clock cycles, the register contents are  the four parity symbols α0 α6 α6 α7 as shown. The output  codeword c(x) in polynomial form is given by:  C(x)= α0+ α6x1+ α6x2+ α7x3+ α1x4+ α10x5+ α11x6+ α12x7+ α1x8+  α2x9+ α3x10+ α4x11   in binary form the encoded output  1000 0011 0011 1101 0100 1110 0111 1111 0100 0010 0001  1100.Hence RS encoder produces an output of 48-bit, for an  input of 32-bit.  

### PDF 第 3 页

transfers symbols to data syndrome and it identifies the errors  if detected. Based on syndromes in the finite GF(Galois field),  algorithm computes error polynomial. The below figure 2  shows the block diagram of decoder block for R-S codes. The  following tasks that the decoder has to perform are:  1) Compute the syndrome  2) Find the coefficient of the error-location polynomial  σ(x)  3) Find the inverses of the roots of σ(x) that is location  of the errors  4) Find the values of the errors  5) Correct the received codeword with the error location  and values found    

### PDF 第 3 页

Fig. 2. Architecture of a Reed-Solomon decoder    The syndrome accumulate is the first step in the R-S  decoding process. This is done to detect if there are any errors  in the received codeword.    After encoding a given message, the codeword polynomial         c(x)=c0+c1x+c2x2+……………….+cn-1xn-1          (4)                 then the   received polynomial r(x) is expressed as          r(x)=r0+r1x+r2x2+…….+rn-1xn-1             (5)  Which is related to the error polynomial e(x) and the  codeword polynomial c(x) as         r(x)=c(x)+e(x)                (6)  Where the error pattern e(x) is expressed as         e(x)=e0+e1x+e2x2+……+en-1xn-1             (7)         Any errors will result in one or more computation  yielding a non-zero result. So the computation of a syndrome  symbol can be described as        Si=r(αi), i=1,2,3…2t                (8)  where α, α2, α3,………………. α2t are the roots of g(x). For  r(x) to be a valid codeword, each syndrome symbol Si should  be equal to zero, if one or more syndromes are non-zero,  errors have been detected.  

### PDF 第 3 页

      Let us assume that the error polynomial e(x) contains v≤ t  non–zero elements, which means that during transmission v  errors occurred, placed at positions   xj1, xj2, …………….…xjv , where 0≤ j1≤j2………...jv≤(n-1).  Then   e(x)= ej1xj1+ej2xj2+…….+ejvxjv                          (9)          The indices 1, 2,…v refer to the first, second, vth errors,  and the index j refers to the error location. Hence to correct  the corrupted codeword need to determine e(x) or in other  words, and to determine the error location xj1 and error values  ej1.           Let us now define the error-location number as                      βl= αjl  , where l=1, 2, 3, …………..v  

### PDF 第 3 页

Next, the 2t syndrome symbols are obtained by substituting αi  into the received polynomial for   i= 1, 2,3, ………………………………2t:  S1=r(α)=ej1β1+ ej2β2+ ej3β3+…………………. ejvβv  S2=r(α2)=ej1β2 1+ ej2β2 2+ ej3β2 3+…………….. ejvβ2 v      .                                                                             .                                                                                         S2t=r(α2t)=ej1β2t 1+ ej2β2t 2+ ej3β2t 3+…………….. ejvβ2t v        (10)    From the above equations there are 2t unknowns   (t error values and t locations), and 2t simultaneous equations.  As some of the unknowns have exponents, these 2t  simultaneous equations are non-linear. Solving this system of  equations (10) constitutes the most computationally intensive  operation in decoding R-S codes. Berlekamp-Massey  algorithm for R-S decoding process. The elements involved in  computation of (10) belong to a Galois field, and so the  operations of addition and multiplication are also done over  GF(2m).  

### PDF 第 3 页

The overall integrated module for RS encoder and decoder  with 1MB of memory is shown in the below fig 3. Fig 4  shows a simple flowchart of the proposed RS encoder &  decoder. An RTL (register transfer logic) code was developed  for an R-S encoder that takes a 32-bit input data and produces  a 48-bit output. Also, an R-S decoder was developed that  decodes the transmitted data. Given data: R-S (12, 8) where  m=4 and t (symbol-error correcting capability of the code) =2.    

### PDF 第 3 页

  Fig. 3. Overall integrated module of EDAC.    1 Reed-Solomon encoder part:    For a given message m(x) = α+ α2x+ α3x2+ α4x3+ α5x4+  α6x5+ α7x6+ α8x7 , the generator polynomial, redundant  polynomial and the codeword polynomial is obtained as  follows. The decoder part is also explained by considering the  same message polynomial. From equation 3 the generator  polynomial: g(x) = α10+ α3x+ α6x2+ α13x+ α4.   From equation 2 the redundant polynomial p(x) = 0x3+ α11x2+  α4x+ α14 and from equation 1 the codeword polynomial:   c(x) = α14+ α4x+ α11x2+ 0x3+ α1x4+ α2x5+ α3x6+ α4x7+ α5x8+  α6x9+ α7x10+ α8x11     2. Reed-Solomon decoder part:  

### PDF 第 4 页

then from equation 6;    r(x)= α5+ α4x+ α11x2+ 0x3+ α1x4+ α2x5+ α3x6+ α4x7+ α5x8+  α6x9+ α7x10+ α12x11   From equation 8 the syndrome symbols are:  S1(α)= α14, S2(α2)= α13, S3(α3)= 0, S4(α4)= α9   From the equations of Berlekamp-Massey algorithm the  coefficient of the error-location polynomial σ(x) = 1+ α12x+  α11x2 the error position are β1= α0 and β2= α11, finally the error  values are calculated from equations of Forney algorithm and  the error values are e1= α12 and e2= α9. So having found the  error locations and error values finally can form the error  polynomial e(x) and correct the received polynomial r(x) just  by adding (with XOR operation) these two polynomials  together, as shown in figure 2. Therefore the corrected  codeword c(x) is as follows,  c(x) = α14+ α4x+ α11x2+ 0x3+ α1x4+ α2x5+ α3x6+ α4x7+ α5x8+  α6x9+ α7x10+ α8x11 , since the message symbols constitute the  rightmost k=8 symbols, the decoded message is α1α2α3 α4 α5  α6 α7 α8 , which is exactly the text message.    

### PDF 第 4 页

This section consists of all the possible snapshots taken  during the entire process of implementing Reed-Solomon  encoder and decoder. Fig 5 shows the project workspace with  the Verilog code for Reed-Solomon encoder and decoder.  After the successful completion of the analysis and synthesis,  

### PDF 第 4 页

the code is checked for its syntax. Fig 6 shows all the signals  involved in the code and its simulated waveform.   Ex if input is 1010 1101 0011 0110 1100 0001 0010 0100  then Encoder output: 1001 1100 0111 0000 0100 0010 0001  1100 0110 0011 1101 1010    Thus an RTL (register transfer logic) code was developed  for an R-S encoder that takes a 32-bit input data and produces  a 48-bit output. Also, an R-S decoder was developed that  decodes the transmitted data. Fig15 shows the output of  decoder for   Ex if input is 1001 1100 0111 0000 0100 0010 0001 1100  0110 0011 1101 1010 then the decoded output:   1010 1101 0011 0110 1100 0001 0010 0100    Berlekamp-Massey algorithm is used to find the coefficient  of error polynomial Chien-search algorithm is used to find the  error position. The output of it is shown in fig 8 Forney  algorithm is used to find the error values. The output of it is  shown in fig 8. The output of the decoder block is shown in  fig 12. Fig 16 shows the 48 bit output. The below fig 13 and  14 shows the decoder block with error flag indication and with  zero error flag.     

### PDF 第 4 页

  Fig. 5. Integrated code of RS encoder, decoder and memory.    

### PDF 第 5 页

  Fig. 10. Output of a Berlekamp`s Massey algorithm and Chein search  

### PDF 第 5 页

Fig. 15. RTL view of an integrated R-S encoder, memory and a decoder    

### PDF 第 5 页

  Fig. 16. Output of an integrated R-S encoder, memory and a decoder          

### PDF 第 6 页

Summary of the RS (12, 8) codes:    ¾ Hardware Language  :  Verilog  ¾ Tool used                    : Quartus II (Altera)    1. Simulation time :  1:05:45  2. Compilation report:  ¾ Total ALUs………………………….12,484  ¾ Total registers……………………….12,484  ¾ Total pins……………………….………240  ¾ Memory bits………………………….1,536  3. Analysis and Synthesis time :  00:05:41  4. Resource usage:  ¾ Total ALUs……………………...…..12,484  ¾ Total combinational function…………5674  5. ALUT usage by number of  input  ¾ 7 input function…………………….……36  ¾ 6 input function……………………….4455  ¾ 5 input function…………………..…….301  ¾ 4 input function………………………...540  ¾ ≤3 input function ……………………....342  6. Total fanout ………………………………..…81,454  7. Hardware Platform: Stratix II FPGA  (EP2S60F672C3)  

### PDF 第 6 页

  The overall design of an R-S encoder and R-S decoder  and its functionality on FPGA is completed and its results are  shown. An RTL (register transfer logic) code was developed  for an R-S encoder that takes a 32-bit input data and produces  a 48-bit output. Also, an R-S decoder was developed that  decodes the transmitted data. The same circuit in future can be  implemented as an application specific integrated circuit  (ASIC). The R-S codes with higher number of data symbols  can be implemented in the future and can be used in the field  of communication applications.  

### PDF 第 6 页

\[1\] S.Lin and D.J.Costello, “Error control coding: Fundamentals and  Applications”, Prentice Hall: Englewood Cliffs, NJ, 1983  \[2\] Bernard Sklar, Reed-Solomon codes, April 2002, available from:  

### PDF 第 6 页

http://www.phptr/com/articles/article.asp?p=26335&r1=1.  \[3\]  Reed I.S. and Solomon.G, “Polynomial Codes Over Certain Finite  Fields”, SIAM Journal of Applied Math., Vol.8, 1960, pp. 300-304.  \[4\] H.Lee, “High Speed VLSI Architecture for parallel Reed-Solomon  ecoder”, IEEE Trans.Very Large Scale Integration (VLSI) syst.vol.11,  no.2, pp. 288-294, April 2003  \[5\] W.Wilhelm, “A New scalable VLSI Architecture for Reed Solomon  decoder”, IEEE J.Solid state circuits, vol.34, no.3, Mar 1999, pp. 388- 396  \[6\] Tood K.Moon, “Error correction coding: Mathematical methods and  algorithm”, John Wiley and sons Ltd 2005.  \[7\] S.Keneda and E.Fujiwara, “Single Byte error correcting, Double byte  error detecting codes for memory system”, IEEE Trans. vol-31, July  1982, pp.596-602   \[8\] Jorge C. Moreira, P. Guy Farrell, Essentials of Error-Control Coding",  

### PDF 第 6 页

John Wiley&Sons, Ltd., Sep 2006.   \[9\] Wicker, “Error control system for Digital communication and storage”,  Prentice hall 1995  \[10\] Bernard  Sklar,  “Digital  Communication:  Fundamentals  and  Application”, 2rd Edition (Prentice hall, 2001)  \[11\] D.V.Sarwate and N.R.Shanbhag, “High Speed architecture for Reed- Solomon decoders”, IEEE Trans.Very Large Scale (VLSI) Integr.Syst.  vol.9, no.5, Oct. 2001, pp 641-655  \[12\] Sarwate, D.V., and Shanbhag, N.R.: 'High-speed architectures for Reed- 

### PDF 第 6 页

Solomon decoders', IEEE Trans. Very Large Scale Integr. (VLSI) Syst.,  2001, 9, (5), pp. 641-655   \[13\] H.Lee, “An area-efficient Euclidean algorithm block for Reed-Solomon  decoder”, in IEEE Computer Society Annu. Symp. VLSI, Feb. 2003, pp  209-210  \[14\] T.K.Truong, J.H.Jeng , T.C.Cheng, “A New Decoding Algorithm for  Correcting Both Erasures and Errors of Reed-Solomon codes”, IEEE  Transactions on communications, March 2003, pp.381-388.  \[15\] Stratix II device Handbook (All Three Volumes) (ver. 6.1, Jun 2006)  and BEL documents.  \[16\] “New  Scalable Decoder Architectures  for Reed–Solomon Codes”,  Yingquan Wu, IEEE Transactions on Communications, Year:  2015, Volume: 63, Issue: 8 Pages: 2741 - 2761  \[17\] Yi Hua Chen; Chang Lueng Chu; Chun Chun Yeh "FPGA  

### PDF 第 6 页

implementation and verification of Reed-Solomon (31, 15, 8) code in  SDR system",  Computer Science and Network Technology (ICCSNT),  2012 2nd International Conference on, On page(s): 465 - 468  \[18\] R.Koetter and A.Vardy, “Algebraic soft-decision decoding of Reed- Solomon codes”, IEEE Trans.Information Theory, Vol. 49, Nov.2003,  pp.2809-2825  \[19\]  T.R.N.Rao and E.Fujiwara, “Error-control coding for computer  systems”, Prentice Hall, 1989.    

