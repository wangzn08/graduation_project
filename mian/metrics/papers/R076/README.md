# Reed-Solomon encoder & decoder design, simulation and synthesis

[PDF](../../../references/RS/R076-0.pdf) · SHA-256 08d933f9367dda1e21796c7c54a6de05a263a46a3eccb576655ea964c8f9f7cf

共 1 个表格区域、1 行、3 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R076-P004-F01 · PDF 第 4 页 · Table 2

Table2 Summery of Design From Synthesis

[原表](R076-P004-F01.png) · 提取方式 pdf_text

| 行号 | 6. CONCLUSION We selected the BM and the result of synthesis process design is shown in Table.2 We | algorithm for of used Synopsys | 列3 | this design structural-behavioral synthesis |
| --- | --- | --- | --- | --- |
| R076-P004-F01-R001 | tools for generating the gate | level in 0 . | 3 | 5 ~ CMOS |

## 正文指标与公式原文

### PDF 第 1 页

Truth of information in any communication  system is very critical. Use of Forward Error Correction  (FEC) to lower the probability of error and increase  transmission disiance has become common. Reed-  Solomon is a block FEC, capable of correcting multiple  errors, specifically focusing on burst errors, making it  widespread for storage devices, and wireless and mobile  communication units.  This paper presents an implementation of a (7.3) Reed-  Solomon  encoder-decoder using VHSIC Hardware  Description Language (HDL). The encoder downloaded  into Altera MAX 7128 CPLD for functional and timing  verification, and Decoder is ready for fabrication.  

### PDF 第 1 页

Reed Solomon codes are a subset of BCH codes and are  linear block codes. A Reed-Solomon code is specified as  RS (n, k) with s-bit symbols. This means that the encoder  takes k data symbols of s bits each and adds parity  symbols to make an n symbol codeword. There are n-k  parity symbols of s bits each. A Reed-Solomon decoder  can correct up to t symbols that contain errors in a  codeword, where 2t = n-k \[l\].  Fig2 shows a typical Reed-Solomon codeword (this is  known as a Systematic code because the data is left  unchanged and the parity symbols are appended).  

### PDF 第 2 页

Reed-Solomon codes operate on the information  by dividing the message stream into blocks of data,  adding redundancy per block, dependent only on the  current inputs.  The symbols in Reed Solomon coding are elements of a  Galois Field (finite field). Encoding is achieved by  appending the remainder of a Galois field polynomial  division into the message. Tbis division is done by a  Linear Feedback Shir Regisfer (LFSR) implementation.  The LFSR is the main computational element of the RS  encoder \[3\].  The mathematics of RS encoding and decoding are based  on Finite Field operations. For this system, the defining  polynomial was the 3d-degree polynomial.  

### PDF 第 2 页

Reed Solomon encoding is a block-encoding scheme. The  system implemented in this project was a (7,3) system, in  which (n, k) denotes an output codeword length of n and  an input word of length k, as shown in Fig.2. It bas a  symbol size equal to three. In this case the decoder has a  correcting capability of. 2 symbol errors. The encoder  forms a code word X"-*m(X)+ p ( x )  by means of  the following equations:  

### PDF 第 2 页

Eq.2, 3 imply that the generator polynomial g(X) is a  factor of all possible code words. In digital hardware, the  encoder is an LFSR with internal feedback connections  corresponding to g(X) ,as seen in Fig.3.The operations  involved are GF addition and multiplication.  This design was implemented on Altera-7128 and the  result of the simulation is shown in Fig.4.  

### PDF 第 2 页

p ( X )  = X"-'m(X)modg(X)  Decoding RS codes involves the extraction of  two information entities from the received word. These  U(X) = p(X)+X"-"(X)  ,  (Eq.3)  are the set of Partial Syndromes, and the Error Locator  

### PDF 第 2 页

Polynomial. From these two parameters, Error Locations  and Error magnitudes are exnacted, and are directly  applied upon the received word to extract the original,  correctcd message \[31.  Let denoteU(X) the transmitted codeword polynomial  

### PDF 第 2 页

where g(X) is known as the generator polynomial and  m(X) is message, p(X) is parity and U(X) is coded  message polynomial \[2,3,4\]. For this case the generator  polynomial equals:  

### PDF 第 2 页

and let denoteR(X) the received word polynomial. The  g(X)=a3 +U'1x  +U'oxz  + x 4  (Eq'4)  inputtothedecoderisR(X) ,anditassumesthat:  

### PDF 第 3 页

Solving the key equation  (Eq.11) to determine  bothQ(X) and a(x) from S(x) is the hardest part  of the decoding process. There are many algorithms for  solving Eq.11 in literatures \[2,3,5,6,7\].  A Rea-Solomon decoder consists of three blocks:  

### PDF 第 3 页

These blocks usually operate in pipelined mode in which  the three blocks are separately and simultaneously  working on three successive received words. The SC  block generate the syndromes via Eq.7 usually as the  received word is incoming the decoder.  The syndromes are passed to the KES block, which solves  Eq.11 to verify the error locator and error evaluator  polynomials. These polynomials are then passed to the  

### PDF 第 3 页

CSEE lock, which computes the error locations and error  values and corrects the errors as the received word \[4\].  The throughput bottleneck in Reed-Solomon decoders is  in the KES block, which solves Eq.11: in contrast, the SC  and CSEE blocks are relatively simple to implement (41.  

### PDF 第 3 页

Table-1 summarizes the complexity of the  various published KES arcbitectures\[4\]. It can be seen  that, in comparison to the conventional iBM architecture  (Berlekamp's version), the riBM systolic architecture  requires more multipliers and more multiplexers. All two  architectures require the same numbers of latches and  adders and all two architectures require 2t cycles to solve  the key equation for a I error-correcting code.  

### PDF 第 3 页

The riBM architecture requires considerably more gates  than the conventional  iBM architecture (Blahut's  version), but also require only 2f clock cycles as  compared to the 31 clock cycles required by the latter.  Furthermore, since the critical path delay in the nBM  architecture is less than half the critical path delay in  either of the iBM architectures, \[4\] concludes that the  riBM architecture significantly reduces the total time  required to solve the key equation (and thus achieve  higher throughput) with only a modest increase in gate  count. More important, the regularity and scalability of  the  riBM  architecture  creates  the potential  for  automatically generating regular layouts (via a core  generator) with predictable delays for various values o f f   and m \[4\].  

### PDF 第 3 页

In our design we used BM algorithm for implementation  of the decoder block and design was done in structural -  behavioral method. Decoder block consist of three suh-  blocks: (Fig.5)  

### PDF 第 4 页

ER (ERror corrector) takes 2 syndromes and error locator  polynomial as an input then generates the error value and  correct code. (Eq.11). Fully behavioral design was  synthesized and was generated 738 Cells for this block.  

### PDF 第 4 页

We selected the BM algorithm for this design  and the result of synthesis process of structural-behavioral  design is shown in Table.2 We used Synopsys synthesis  tools for generating the gate level in 0 . 3 5 ~  CMOS  technology layout was done by Silicon Ensemble and  Cadence Virtuoso.  

### PDF 第 4 页

437 mW  I Area  I 0.450  I  

### PDF 第 4 页

\[I\] S. Nikneshan and H. Shakiba, “Reed-Solomon Codes  for Transmission of Digital Audio over DVI Link,”  Technical Document, Valence Semiconductor Co., 2001.  111 B. SWar, “Digital communication Fundamentals &  Application,” Rentice-Hall; 2001.  I21 S. Lin and D. J. Costello, ‘‘Ermr Control Coding,’’  Prentice-Hall, 1983.  \[31 A. Amina, P. Chio, I. A. Sahagun and D. J. Sabido IX,  “VLSI Implementation of A (255,223) Reed-Solomon  Error- Correction Codec,” Roc. Of Second National ECE  Conference.  \[41 D. V. Sarwate and N. Rshanbhag, “High-speed  Architectures for  Reed-Solomon Decoder,” IEEE  transaction on VLSI system, OCT, 2001.  \[51 H. C. Chang and C. B. Shung, “New Serial  Architecture for Berlekamp-Massey Algorithm,” IFEE  transaction on communications, April 1999.  \[6\] H. M. Shao, T. K. Truong, L. J. Deutsch and J. H.  Yuen, “A VLSI Design of a Pipeline Reed-Solomon  Decoder,” IEEE transaction on computers, May, 1985.  \[71 S. R. Whitaker, A. Canaris and K. B. Cameron, “Reed  Solomon VLSI Codec For Advanced Television,” IEEE  transaction on circuit and system for video technology,  June, 1991.  

