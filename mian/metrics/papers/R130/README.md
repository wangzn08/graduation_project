# FPGA Implementation of a Reed-Solomon CODEC for OTN G.709 Standard with Reduced Decoder Area

[PDF](../../../references/RS/R130-2010.pdf) · SHA-256 e3d0f9e8015ea3b935931e9094dec537ad6f32ef869ab6c03d6e36ab29386bf7

共 2 个表格区域、7 行、17 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R130-P003-F01 · PDF 第 3 页 · Table I

TABLE I.

[原表](R130-P003-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | Figure 6. OTN transmission The VHDL description was | structure. implemented in a XC5VFX70T |
| --- | --- | --- | --- |
| R130-P003-F01-R001 | Virtex | 5 FPGA using the Xilinx | ISE version 10.1. Table 1 |

## R130-P003-F02 · PDF 第 3 页 · Table II

TABLE II.

[原表](R130-P003-F02.png) · 提取方式 pdf_text

| 行号 | The proposed | decoding | architecture saves | 16 Berlekamp- |
| --- | --- | --- | --- | --- |
| R130-P003-F02-R001 | Massey blocks, 16 | Error Locator | and 16 | Error Evaluator |
| R130-P003-F02-R002 | Blocks | Total Available | 32 RS | 16 RS |
| R130-P003-F02-R003 | LTUs | 44,800 | 18,383 | 12,270 |
| R130-P003-F02-R004 | Registers | 44,800 | 35,144 | 23,991 |
| R130-P003-F02-R005 | Block Memory | 148 | 16 | 16 |
| R130-P003-F02-R006 | Response Time | - | 5 ns | 5.1 ns |

## 正文指标与公式原文

### PDF 第 1 页

FPGA Implementation of a Reed-Solomon CODEC  for OTN G.709 Standard with Reduced Decoder Area  

### PDF 第 1 页

Tiago C. Barbosa, Robson L. Moreno, Tales C. Pereira and Luis H. C. Ferreira  Universidade Federal de Itajubá – UNIFEI  Itajubá - Brazil      Abstract— The Reed-Solomon error correction code is widely  used in digital telecommunication systems, including satellite  communications and data recording systems such as CD and  DVD. This article presents an implementation for the encoder  and the decoder of optical communication systems, according to  the ITU-T G.709 standard. It presents an approach that  multiplexes the traditional decoder blocks. The implementation  promotes an expressive area reduction in an FPGA. It also  presents the circuit implementation in a Virtex 5 FPGA, using  software Xilinx ISE 10.1 tools.  

### PDF 第 1 页

The error correction codes, also known as Forward Error  Correction – FEC codes, allow the recovery of a certain  amount of error during data transmission without having to  resend the data itself, thus increasing the system transmission  capacity \[1 – 3\]. The high transmission rate communication  systems need high performance and low cost hardware  implementations of error correction codes. The block code, one  of the FEC code, adds a constant size redundancy and it is  capable of correcting multiple errors and \[4\].  

### PDF 第 1 页

Among other advantages, the error correction codes provide  larger communication links, power gain and inter-channel  interference correction. These advantages can be translated into  fewer repeaters in the system, thus reducing its final price \[4\].  On the other hand, the system requires a processing capability  \[4\].  

### PDF 第 1 页

The ITU-T G.709 optical communications standard  recommends the use of Reed-Solomon code RS (255,239),  which is implemented and discussed in this article \[5\].  

### PDF 第 1 页

Reed-Solomon is a non-linear and non-binary cyclic block  code, where the symbols are formed by sequences of m-bits  \[6\]. The code is identified as RS (n,k), where n is the total  number of symbols in a frame and k is the number of data  symbols, as shown in Figure 1 \[1,6,7\].  

### PDF 第 1 页

  The RS code based system has an encoder and a decoder as  indicated in Figure 2 \[2, 3\]. The data provided by the Source  receives the additional check bits (n-k) at the RS Encoder. At  the receiver, the data is decoded and up to t errors can be  corrected. Those errors may occur during the transmission.  

### PDF 第 1 页

The Reed-Solomon was developed based on abstract  algebra and uses finite Field theory, known as Galois Field  (after the French mathematician Évariste Galois). The  necessary finite Field theory required for the Reed-Solomon is  presented in \[1, 3, 8\]. The Galois Fields are implemented  according to a primitive polynomial.  The primitive polynomial  for the RS (255,239), established by the G.709 standard \[5\], is  given by expression (2).  

### PDF 第 2 页

where b is a random number. It must be carefully chosen to  avoid increasing the system complexity. The G.709 standard  \[5\] takes b as 0.  

### PDF 第 2 页

B. Decoder  The decoder is comprised of 4 blocks: Syndrome  Calculator, Key Equation Solver, Error Locator and Error  Evaluator, as indicated in Figure 3 \[9\].  

### PDF 第 2 页

There are two possible algorithm options for the Key  Equation Solver: the Euclidian and the Berlekam-Massey. The  Euclidian algorithm is simpler to implement but requires more  FPGA area due to the larger complexity of the finite field  equation divider. The Berlekamp-Massey algorithm is more  complex, but takes less hardware \[7\].  

### PDF 第 2 页

The Reed-Solomon (255,239) was implemented using  VHDL hardware description language, which offers high  abstraction level during the implementation \[11\]. The VHDL  description was simulated and implemented in a XC5VFX70T  Virtex 5 FPGA.  

### PDF 第 2 页

  An eight bits bus interconnects the byte size registers, and  the adder and multiplier finite filed arithmetic circuits. The  adding circuit is implemented by using bit to bit XOR logic.  The multiplication is a combination of AND and XOR gates, as  described by \[13\].  

### PDF 第 2 页

The example shows the multiplication of a Galois field  element (represented by bb) by the constant element α225. The  AND logic does not appear in the listing due to the circuit  simplification. An AND 0 operation results 0 and therefore is  eliminated. An AND 1 operation is represented by the element  itself. Therefore, the number of logic gates used to implement  an operation depends on the operands. The same operation  occurs both at the transmitter and the receiver.  

### PDF 第 2 页

The interleaving is used to minimize the chances of burst  errors compromising the communication. In the event of burst  errors, the error will not be concentrated in one line, but will be  distributed over the lines, and thus increasing the probability of  correcting the error. The OTN line encoding structure is shown  in Figure 6.  

### PDF 第 2 页

As indicated in Figure 7, the encoder receives 3,824  symbols. It adds the parity symbols and outputs 4,080 symbols,  which corresponds to line 1 of an OTN frame.  

### PDF 第 3 页

Block Memory  0    As can be observed, the FPGA does not require a large  area.  

### PDF 第 3 页

Since the system runs at 166 MHz and two symbols arrive  at each 8 clock cycles, the FIFO indicated in Figure 3 takes 12  µs to load one frame line. The implemented decoder takes a  maximum of 10 µs to process the error correction. The timing  diagram in Figure 8 represents that situation.  

### PDF 第 3 页

From the analysis of the timing diagram of Figure 8, it can  be observed that a single set of 16 decoders would not be  enough to implement the system. The decoder can start its  operation only after the FIFO is completely loaded. Therefore,  while it processes one line, the other line is being transmitted  and consequently must be stored. Another set of 16 decoders is  necessary for the second line, requiring a large FPGA area.  

### PDF 第 3 页

The proposed solution in this work is the duplication of the  Syndrome and the FIFO blocks, while maintaining a single set  of the other blocks, as indicated in Figure 9.  

### PDF 第 3 页

Initially, each line passes through a Syndrome Calculator  and them it is loaded into a FIFO memory. If necessary, each  line is processed by the Belerkamp-Massey, Error Locator and  Error Evaluator blocks. While the line is being processed, the  other memory is loading another incoming line, as can be  observed by the timing diagram in Figure 10.  

### PDF 第 3 页

The proposed decoding architecture saves 16 Berlekamp- Massey blocks, 16 Error Locator and 16 Error Evaluator  blocks. These blocks require large FPGA area, as shown by the  summary presented in Table 1.  

### PDF 第 4 页

As can be observed, the proposed decoding architecture  saves FPGA area. The number of registers is reduced by 14%  and the number of look-up tables is reduced by 25%, while  delay is increased by just 0.1 ns (increase of 2%) due to the  inclusion of a multiplexer. The delay is acceptable, considering  that a clock cycle at 166MHz requires 6 ns. Therefore, the  OTN frame decoding requires just 16 RS decoders instead of  32.  

### PDF 第 4 页

  \[1\] R. H. Morelos-Zaragoza, The Art of Error Correcting Coding, p. 1, 74,  John Wiley & Sons Ltd, Chichester (2006).  \[2\] A. Betten, Error-Correcting Linear Codes: Classification by Isometric  and Applications, p. 7, 4, Springer, Berlin (2006).  \[3\] J. C. Moreira and P. G. Farrell, Essentials of Error-Control Coding, p. 2,  166, 3, 166 , John Wiley & Sons Ltd, Chichester (2006).  \[4\] M. A. Ingale, Error Correcting Codes in Optical Communication  Systems, Gothenburg (2003).  \[5\] ITU-T G.709/Y.1331, Interfaces for Optical Transport Network (OTN),  (2001).  \[6\] B. Sklar. Reed-Solomon Codes, (2001).  \[7\] K. C. C. Wai and S. J. Yang, Field Programmable Gate Array  Implementation of Reed-Solomon Code, RS(255,239),  New York  (2006).  \[8\] A. Ferreira, Aplicação da Teoria dos Campos de Galois na Codificação  de Canal, Lisboa (1999).  \[9\] M. Song, S. Kuo, I. Lan, in Consumer Electronics, IEEE Transactions,  p. 265-273, A Low Complexity Design of Reed Solomon Code  Algorithm for Advanced RAID System, Rosemont, IL (2007).  \[10\] T. Le-Ngoct, M. T. Vot, B. Mallettt and V. K. Bhargava, in Military  

### PDF 第 4 页

Communications Conference, 1990. MILCOM '90, Conference Record,  A New Era/1990, p. 121-125, A gate-array-based programmable Reed- Solomon codec:structure-implementation-applications, Monterey, CA  (1990).  \[11\] S. Smith, M. Benaissa and D. Taylor, in VHDL (Very High Speed  

### PDF 第 4 页

Integrated Circuits Hardware Description Language) - Applications and  CAE Advances/1993, High Level Synthesis of an (N,K) Reed-Solomon  Encoder Using VHDL, London (1993).  \[12\] J. Koeter, What is an LFSR?, Texas Instruments Incorporated, Dallas  (1990).  \[13\] A. Halbutogullari and Ç. K. Koç, in IEEE Transactions on  Computers/2000, p. 503-518, Mastrovito Multipler for General  Irreducible Polynomials, Corvallis (2000).    

