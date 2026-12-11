# Design of a self checking Reed Solomon encoder

[PDF](../../../references/RS/R121-2005.pdf) · SHA-256 cde468333ac429ee4411a7246d37ef8c89e9d3654cb8922b509aafa2da3a1bbc

共 1 个表格区域、7 行、21 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R121-P002-T01 · PDF 第 2 页 · Table I

TABLE I

[原表](R121-P002-T01.png) · 提取方式 pdf_text

| 行号 | a 4 input evaluated as symbol. | XOR, the ⌈(n−k)(s+1) 3 Normal (# of LUTs) | number of ⌉, where s Self-Checking (# of LUTs) | LUTs of the is the # FF |
| --- | --- | --- | --- | --- |
| R121-P002-T01-R001 | adder | 8 | 8 | 0 |
| R121-P002-T01-R002 | g0 mult | 8 | 8 | 0 |
| R121-P002-T01-R003 | g1 mult | 13 | 16 | 0 |
| R121-P002-T01-R004 | g2 mult | 9 | 10 | 0 |
| R121-P002-T01-R005 | g3 mult | 11 | 14 | 0 |
| R121-P002-T01-R006 | slice* | 18 | 20 | 8 |
| R121-P002-T01-R007 | Parity | - | 12 | 0 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— In this paper, an innovative self-checking Reed Solomon encoder architecture is described. The presented ar- chitecture exploits some properties of the arithmetic operations in GF(2s) related to the parity of the binary representation of the ﬁeld elements. Moreover, a method for introducing self-checking capabilities on all the arithmetic structures used in the Reed Solomon encoder is presented. Finally the self-checking encoder architecture has been mapped on a FPGA evaluating its area overhead. 

### PDF 第 1 页

High reliability data transmission and storage systems fre- quently make use of Error Correction Codes (ECC) to protect the data. The coder and decoder blocks are critical for the design of high reliable system, in fact any error in this circuits may introduce catastrophic effects on the overall system. A fault in the encoder can produce an uncorrect codeword, while a fault in the decoder circuit can give a wrong data word even if no errors occurs during the transmission of the codeword. Moreover these errors will be present in each data ﬂowing in the system. Therefore great attention must be paid in order to detect and recover faults in encoding and decoding circuitry. Nowadays, one of the most used error correcting code class is the Reed-Solomon one. It is based on the properties of the ﬁnite ﬁeld arithmetic. In this paper, the property of ﬁnite ﬁelds arithmetic will be exploited to detect faults occurring in the coders, achieving the self-checking property in the arithmetic structures used in the design of the Reed Solomon encoder. The coder has been implemented on a Xilinx FPGA and the area overhead has been evaluated showing that the overhead is about 50% independently from the number of check symbols used in the code. The paper is organized as follows: Section II describes the properties of the arithmetic structures used in the Reed Solomon encoders with respect to the parity of the arithmetic operands. In Section III the architecture of the proposed self- checking Reed Solomon encoder is presented while in Section IV some area overhead evaluations are provided. 

### PDF 第 1 页

• Parity of constant multipliers in GF(2s) First of all we deﬁne the parity P(a(x)) of a symbol as the XOR of the bits ai composing the symbol. For GF(2s) the 

### PDF 第 1 页

For multipliers in GF(2s) we focus our attention only on the multiplication by a constant symbol g, because in the Reed Solomon encoder the irreducible polynomial used to encode the data is constant and the polynomial multiplication can be implemented starting from the multiplication for the constant gi, where gi are the coefﬁcients of the irreducible generator polynomial g(x). In this case the multiplier can be implemented by using a suitable network of XOR gates. As an example Fig. 1 shows the network implementing the two LSb of a multiplication by constant g equal to 1010 over GF(24) 

### PDF 第 2 页

III. THE SELF CHECKING REED SOLOMON ENCODER The implementation of a Reed Solomon encoder is usually realized through an LFSR, which implements the polynomial division over the ﬁnite ﬁeld \[4\]. The RS encoder is composed by several slice blocks composed by a constant multiplier, an adder and a register. The number of slices for a RS(n,k) code is n−k. The self-checking implementation requires the insertion of some parity prediction blocks and of a parity checker block. We propose to check the correctness of each slice using the structure presented in Fig. 2. 

### PDF 第 2 页

The parity prediction block is implemented by using equa- tion (3). It must be noticed that some constraints in the implementation of the constant multiplier should be added (see \[3\],\[5\]), in order to avoid interferences between different outputs when a fault occurs. These interferences are due to the share of intermediate results between different outputs of the constant multiplier and can be avoided using networks with fan-out equal to one. This constraint is not a serious drawback in the FPGA implementation of constant multiplier, since each output bit is computed by implementing a XOR network that requires a very limited number of LUTs: depending on the number N of inputs, the implementation of the constant multiplier requires in the worst case 3 LUTs for 8 XORs, one LUT if N less or equal 4 and 2 LUTs if N up to 7. As an example of this considerations in Table I are reported the overhead factors introduced for different constant coefﬁcients. 

### PDF 第 2 页

The predicted parity bit and the output of each slice are evaluated by the parity checker block as shown in Fig. 3, and an error indicator signal informs if a difference between 

### PDF 第 2 页

The area overhead of the proposed encoder architecture has been carried out by using a Xilinx Virtex II as the target device. We used the Galois Field GF(28) with the polynomial i(x) = x8+x4+x3+x2+1 and the evaluation of the area of the four constant multipliers used to compute the generator polynomial g(x) = (x+1)(x+α)(x+α2)(x+α3) = x4 +g3x3 +g2x2 + g1x + g0 that realizes a encoder with n −k = 4 has been carried out. In table I the area used for each of the blocks described in Section III is shown in terms of number of used LUTs. The adder is implemented by using one LUT for each output, while the area of the constant multiplier and of the parity prediction block depends by the coefﬁcient gi. The parity checker is implemented as a network of XOR gates, and using a LUT to implement a 4 input XOR, the number of LUTs of the checker can be evaluated as ⌈(n−k)(s+1) 

### PDF 第 2 页

Normal Self-Checking # FF (# of LUTs) (# of LUTs) adder 8 8 0 g0 mult 8 8 0 g1 mult 13 16 0 g2 mult 9 10 0 g3 mult 11 14 0 slice* 18 20 8 Parity - 12 0 Checker 

### PDF 第 2 页

By using the results in Table I the area overhead for the given encoder can be estimated as the ratio between the implementation of the four slices without constraints and the four slices without sharing plus the additional logic and the parity checker. The overhead for the given case is exactly 50%, and it is independent from the number of check symbols (n−k). In fact, the equation estimating the overhead between the self-checking implementation and the ones without self- checking capabilities is: 

### PDF 第 2 页

\[1\] H. Wu, “Bit-parallel ﬁnite ﬁeld multiplier and squarer using polynomial basis”, Computers, IEEE Trans. on, Vol. 51, no. 7, pp. 750-758, July 2002 \[2\] A. Reyhani-Masoleh, M.A. Hasan, “Low complexity bit parallel architec- tures for polynomial basis multiplication over GF(2m)”, Computers, IEEE Transactions on , Vol. 53 , no 8, pp. 945-959, Aug. 2004 \[3\] C. Bolchini, F. Salice, D. Sciuto, “A novel methodology for designing TSC networks based on the parity bit code”, European Design and Test Conference, 1997. ED&TC 97. Proceedings , pp. 440-444, March 1997 \[4\] R.E. Blahut, “Theory and Practice of Error Control Codes”, Addison- Wesley Publishing Company, 1983 \[5\] N. A. Touba, E. J. McCluskey, “Logic Synthesis Techniques for Reduced Area Implementation of Multilevel Circuits with Concurrent Error Detec- tion”, Int. Conf. on Computer Aided Design (ICCAD), pp. 65l-654, 1994. 

