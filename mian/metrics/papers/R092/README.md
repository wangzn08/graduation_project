# Design of reed-solomon encoder/decoder using modified euclid's algorithm

[PDF](../../../references/RS/R092-0.pdf) · SHA-256 b07929685c636c0c86119d740da16a4c9fea0d54118a114fcb5c4ebc6fe59a52

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Abstract  Reed-Solomon (204, 188) encodeddecoder was designed on Xilinx FPGA for the application of  communication system. This decoder corrects the symbol errors up to eight symbols. It employs a  modified Euclid’s algorithm to compute the error locator polynomials and error evaluator polynomials of  input data.  The proposed architecture of RS Decoder has the following features. The circuit size is reduced by  applying a modified Euclid’s algorithm. Only one Euclid’s cell is necessary for mutual process. And the  processing rate of decoder.is improved by using ROM and parallel structure. The RS decoder designed in  this paper can be used as an LF’ library for communication system. The proposed encoder/decoder is  simulated with ModelSim and synthesized with Synopsys. When the chip is implemented on Xilinx  Vertex XCVSOO. The number of gates is about 60,000. The RS code is the error correction code included  in standard for the IMT-2000 and B-WLL.  

### PDF 第 1 页

1. Introduction  According to the paper, channcl coding theory, by Shannon in 1948, if the data  transmission rate is not over the channel capacity, then errors generated in the data transmission  can be corrected. RS(Reed-Solomon) code has been.widely used for computer communication,  photo disc; ‘mobile communication.on information process systems. Especially, it has been used  for error control coding to protect against the errors that.occur during data transmission or storage  since it serves a sensitive error control and an effective decoding algorithm.  In order to design RS code by using the modified Euclid’s algorithm we have two  methodologies, Systolic Arraymd Multiplexing methods \[l\]. Using Systolic Array method, we  use 2t cells in Euclid’s cell. Otherwise, using Multiplexing method, we use (N - K)* / N ‘cells in  Euclid’s cell \[2\]. Where t is the number of error correction, N is the number of coded data  symbol, and K is the number of original data symbol.  In this paper, we design and simulate 8-error correctable modified RS (N=204,K=188)  decoder using only one modified Euclid’s-cell. Using only one cell, we may meet difficult  problem such as data collision. This problem can be solved by using proper clocking and buffers.  

### PDF 第 1 页

11. Design of RS encodeddecoder  Encoding for RS (N, K) code is usually performed by (N - K) stages of LFSR (linear  Feedback Shift Register). The RS encoder and decoder architectures use 8-bit symbols over  Galois Field (GF) 2* and 8-bit symbols are defined by the primitive polynomial P (x) which is  represented as  

### PDF 第 2 页

Where m (x) is an information polynomial, g (x) is a generator polynomial, q (x) is a  quotient and p (x) is a remainder polynofial, and c (x) is a codeword polynomial. A generator  polynomial of a t-error correcring RS code is expressed as  . g(x)=(x+a")(x+a"Gl). " (*+a"+2'-I)  (3)  

### PDF 第 2 页

Where a is a primitive element is GF (2"' ) and n is an arbitrary number. The implemented RS  encoder has N = 204 and t=S. Fig. 1 shows the RS encoder that has 17-stage LFSR.  

### PDF 第 2 页

Fig. 2 shows the block of RS decoder using modified Euclid's algorithm. Decoding for (N,  K) RS code is usually performed as follows. At fflst, 16 syndromes (S1 - S16) come out in a  parallel way from Syndrome Generator after 204 cycles. We find out the error locator polynomial  (A(x)) and the error evaluator polynomial(Q(x)) from Euclid block. And then we find out the  error locator and the error value from Chien search and Fomey algorithm with inputs (A(x),  Q(x)). The calculated values in previous process are compared with the corresponding received  symbols that are fetched from a FIFO (First In First Out) memory. The symbols received during  the decoding process are buffered. And each error value is simply added to the received symbols.  to produce the corrected symbol.  In modified Euclid's algorithm block, computing the error locator polynomial (A(x)) and  the error evaluator polynomial(Q (x)). To overcome the disadvantage of division described .in  paper \[3\], we employ a division-free modified Euclidean algorithm as shown on Fig.3\[4\]1: The  algorithm is summarized as follows.  Initialization;  

### PDF 第 3 页

I,  =deg(Ri_l(x))-deg(Qi_l(x)) ahd bi_,  = 1;if ri_, 2 0 .  oi-\[ = o', if li.l  1 0 .   . The process stops when deg(Ri(x)) < t . If  and u ( x )  =,$(I) .  

### PDF 第 3 页

Chien search & Fomey algorithm block calculates the error locator and error value from the  error-locator polynomial (A(x)) and error-evaluator polynomial (Q (x)). In the Chien search  algorithm, an exclusive summation A ( d )  = 0, then error occurs. At the same time the exclusive  summation of error evaluator polynomial (Q(x)) is multiplied with the inversed A(al). Then the  error value is obtained as shown in Fig. 4.  

### PDF 第 3 页

111. Result and Performance Comparison  We have implemented the proposed RS decoder architectures using VHDL and synthesized  them using the synopsys. The implemented RS decoder on FPGA is required 14 registers, 4  multiplexes, 4 multipliers ,and 2 adders. Comparing with the result of Wicker \[6\] , we may say  that the proposed RS code algorithm is required fewer blocks of registers and multiplexes . In the  other hand, our algorithm is required more registers than the result of Okano and Imai \[SI. And  on comparison for the number of gates, the result of Okano and Imai\[5\] is required 50 thousand  of gates and the result of Wicker \[6\] is required 55 thousand of gates. Our decoder has more gates  than those of two results.  

### PDF 第 3 页

IV. Conclusion  In this paper, the 8-error correctable RS(204,188) decoder is designed using only one  Euclid's cell. We have investigated clock frequency and data processing rate for RS decoder. By  using only one Euclid's cell, data collision may occur. New clock strategy and buffers were used  to prevent it. It is shown that the proposed RS decoder using modified Euclid's algorithm  requires smaller size but longer critical path delay than expected. The clock frequency and  maximum data processing rate of our decoder are 35MHz and 280Mbit/s under the worst case for  RS decoder.  Acknowledgement: This was supported by the IDEC in Korea  

### PDF 第 4 页

References  1. H. M. Shao, et al., "A VLSI design of a pipeline Reed Solomon decoder", IEEE Trans..Comput.,  vol.,C-34, no. 5, pp.393-402, May 1985.  2. H. M. Shao and I. S .  Reed, "On the VLSI design of a pipeline Reed-Solomon decoder using  systolic arrays," IEEE Trans. Compute., vol. C-37, no. 10, pp.1273-1279, Oct 1988.  3. T. Iwaki, et al., "Architecture for a high speed Reed-Solomon decoder", IEEE Trans, Consumer  Electron., vol. 40, no. 1, pp. 75-82, Feb. 1994.  4. J. L. Massey, "Bit-serial systolic array implementation of Euclid's algorithm for inversion and  division in GF", IEEE Trans. on Inform. Theory, vol. IT-15, no. 1, pp. 122-127, Jan. 1969.  5 .  Hirokazu Okano and Hikeki Imai, " A construction method of high-speed decoders using ROM's  for Bose-chaudhuri-Hocauenghem and Reed-Solomon codes", IEEE Trans. Comput., vol. C-36, pp.1165-  1171,Oct. 1987.  6. Setphen B. Wicker, "Error Control systems for Digital Communication and Storage." Prentice  Hall, 1995.  

