# Implementation of high speed Reed-Solomon decoder

[PDF](../../../references/RS/R096-0.pdf) · SHA-256 94a5e7fe3f8caf638a19a0ac2804f71adea1e5487bae22d68ad69b673564ca28

共 2 个表格区域、12 行、6 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R096-P002-F01 · PDF 第 2 页 · Table 2

Table 2. Delay analysis for pipelined architecture

[原表](R096-P002-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R096-P002-F01-R001 | U |
| R096-P002-F01-R002 | Fig. 2. Signal flow of RS Decoder |
| R096-P002-F01-R003 | Two blocks consist of each parallel group are designed |
| R096-P002-F01-R004 | same delay time to reduce the additional delay |
| R096-P002-F01-R005 | elements. In this paper, two stage-pipelined structures is |
| R096-P002-F01-R006 | implemented to calculate concurrently. Table 2 shows |
| R096-P002-F01-R007 | parallel blocks, S5 and SS have a different |
| R096-P002-F01-R008 | calculating time. |
| R096-P002-F01-R009 | Table 2. Delay analysis for pipelined architecture |

## R096-P005-F01 · PDF 第 5 页 · Table 3

Table 3 Performance comparison Of the Conference on Signal Processing Applications &

[原表](R096-P005-F01.png) · 提取方式 pdf_text

| 行号 | Table 3. proposed RS | Performance decoder area | DVD/CD," Proceedings of the ISCPATfThe international comparison of the Conference on Signal Processing Applications & Technology- Volume 1 ,9/14/97 I Latency Area latency |
| --- | --- | --- | --- |
| R096-P005-F01-R001 | Syndrome | circuit 32 a, | 80 a, |
| R096-P005-F01-R002 |  |  | 255 ' 128 |
| R096-P005-F01-R003 | a' -generation | 8 a, | 3 a,, |

## 正文指标与公式原文

### PDF 第 1 页

Today the digital coded systems for either data  transmission or data storage are much in common. The  output of the channel or storage medium differs from its  input because they are both sensitive to the errors that  can result fiom impaired transmission. For that reason,  Reed-Solomon(RS) codes are commonly used in various  applications. In this paper, we propose the VLSI  implementation of Reed-Solomon decoder with the  development of an architecture featuring paratiel and  pipelined processing to improve the speed and low power  design. V e  analyzed the RS decoding algorithm for the  eficient parallel and pipelined structwe and modiJied the  Euclid's algorithm arithmetic part to apply the parallel  structure. The overall 3s decoder is compared to Shao's.  We show the 10 % area efficiency than Shao's time  domailz decoder and three times faster. in addition, we  approve the proposed RS decoders with Altera FPGA  Flex 1OK-50,  and implemented with LG 0.6  processing.  

### PDF 第 1 页

In the (n,k)l RS code, n is a code word length, k is a  information length and a nlinimum distance(d) over finite  field GF(28) is n-k, where the number of maximum  correctable emrs without erasure information t, is (n-k)/2.  An RS code c,m be defined as a polynomial, c(x), of order  n-k, which can be represented by the information  polynomial, m(x), and a generate polynomial, g(x),  polynomials as follows.  

### PDF 第 1 页

The overall decoding block is shown in fig. 1. The first  stage of the I S  decoder is the syndrome polynomial S(x)  calculation arid the erasure calculation block. we encoding  the transmitted infomation using the division of the code  word by generator polynomial and adding the its  remainders. 'Therefore the coefficients of the syndrome  polynomial are calculated as  

### PDF 第 2 页

Two blocks consist of each parallel group are designed  for same delay time to reduce the additional delay  elements. In this paper, two stage-pipelined structures is  implemented to calculate concurrently. Table 2 shows  three parallel blocks, S5 and SS have a different  calculating time.  

### PDF 第 2 页

Table 2. Delay analysis for pipelined architecture  Step 3) Compute R(x), Q(x) and p(x)  

### PDF 第 3 页

3.1. Syndromes and ak  -generation Block  

### PDF 第 3 页

si = ((I-,,-~X +r,,-,)x2 + . . a +   rl)xl +r0 . In this way, it  takes N system clocks to finish the syndrome calculation.  So we separate this rule to even and odd term and reduce  the delay time to N/2. Fig 3. Show the modified syndrom,e  calculation block and ak -generation block.  

### PDF 第 3 页

Fig.3 Syndrome calculation and ak - generation  block.  

### PDF 第 3 页

For the implementation of RS decoder,  ONO  polynomial expansion circuits are required. One is for  obtaining the forney syndrome polynomial and the other  is for expanding the erasure locator polynomial. Shao  implemented these hctions using 2t multipliers for each  function but it is too many multipliers for economy  implementations.  

### PDF 第 3 页

j=l  This c;m be accomplished by adding a linear shift Of  S(X) an'd the multiplied result of S(x) and  ,  recursively such as T(x) = xS(x) - S(x)a-' . The  parallel ;trchitecture for fomey syndrome expansion is  shown in Fig 4.  

### PDF 第 4 页

detecting the leading zero coefficient of Q,(x). In  addition,  Shao  proposed  Multiplexing  and  demultiplexing technique using the same arithmetic  cell to reduce the hardware size and shift the leading  coefficient to detect the zero. Such structure takes a  (N - 1)' calculation delay and it increases the number  of arithmetic cell.  In this paper, we developed a new additional circuit  to predict the leading coefficient and control signal  generator such as shift coefficient ( A ). Using  proposed architecture, we can reduce the number of  arithmetic cells and delay time to 2(N-I) . Our  proposed architecture compute the degree of leading  coefficient and subtraction between two polynomials  in a clock. So it doesn't need the shift operation and  extra control signals proposed in Shao's architecture.  Fig. 7.and Fig. 8. shows the proposed euclid arithmetic  unit.  

### PDF 第 4 页

Fig. 8. Polynomial and control arithmetic units  for euclid algorithm  

### PDF 第 4 页

In this paper, we developed RS decoder suitable for  high speed. For proper time sharing, we use two-stage  pipelined architecture and proposed the new prediction  circuit for degree position calculation. We can reduce the  hardware size and the delay time of syndrome calculation  using parallel architecture because of eliminating the  extra time to detect leading coefficient and the  substraction between two polynomials. This decoder size  is about 37,000 -gate and it's package is 100 MQFP. This  chip is realized in 0.6umm CMOS technology at  semiconductor division of LG Electronics Co., LTD. Fig.  9. shows that microphotography of the implemented chip  and it's simulation result using HP-1662 logic analyzer.  In Fig.9. (b), we supposed that all-zero code words  transmitted and errata occurred at x12,x8 and x 3 .  And  Our proposed decoder detected these errata and we can  just correct these problem by the addition of the received  code words.  

### PDF 第 4 页

Our proposed RS decoder is compared to Shao's and we  normalized the RS decoder for comparing the size. Let us  define the chip area taken by the fixed multiplicand  multiplier cells as one unit, a, . Table 3 shows the  comparison of chip area and delay time. we obtained 10%  efficiency in area and three times faster in speed when  compared to shao's time domain decoder.  

### PDF 第 5 页

\[2\] R. T. Chien, "Cyclic decoding procedures for the  Bose-Chaudhuri-Hocquenghem codes," IEEE Trans. Inf.  Theory, Vol. IT-10, pp 357-363, Oct. 1964.  \[3\] H. M. Shao and et. al., 'I A VLSI design of a pipeline  Reed-Solomon Decoder," IEEE Trans. Comput., vol. C-  34. pp393-403, May 1985  \[4\]  Sunghoon Kwon,  "An Area-Efficient VLSI  Architecture of A Reed-Solomon DecoderEncoder For  Digital VCRs," IEEE Trans. on Computer, vol. 43, No4,  

### PDF 第 5 页

\[5\] Kuang Yung Liu, "Architecture for VLSI Design of  Reed-Solomon Decoders," IEEE Trans. on computers,  Vol. C-33, No 2, pp 178-189, Feb.1984  \[6\] R. P. Brent and H. T. Kung, "Systolic VLSI arrays for  polynomial GCD computations," DEP. Comput. Sci,.  Carneigie-Mellon Univ., Pittsburgh. PA Rep., 1982  \[7\] GoangSeog Choi, HoonSoon Choi, YoungHwan Kim,  

