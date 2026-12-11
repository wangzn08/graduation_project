# FPGA Implementation of Reed-Solomon Encoder and Decoder for Wireless Network 802. 16

[PDF](../../../references/RS/R146-2013.pdf) · SHA-256 b7fd1a014520a78bf843fdb1485ebc27df3820627c84f8d6b626c2290fc9db66

共 3 个表格区域、20 行、62 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R146-P003-F01 · PDF 第 3 页 · Table 1

Table 1. Design summary for RS(255,239) encoder for

[原表](R146-P003-F01.png) · 提取方式 pdf_text

| 行号 | Table 1. Logic utilization Number of | Design summary 802.16 wireless Used | Volume 68– for RS(255,239) network Available | No.16, April 2013 encoder for Utilization |
| --- | --- | --- | --- | --- |
| R146-P003-F01-R001 |  | 380 | 4656 | 8% |
| R146-P003-F01-R002 |  | 426 | 9312 | 4% |
| R146-P003-F01-R003 |  | 719 | 9312 | 7% |
| R146-P003-F01-R004 |  | 67 | 232 | 28% |

## R146-P004-F01 · PDF 第 4 页 · Table 2

Table 2. Design summary for RS(255,239) decoder

[原表](R146-P004-F01.png) · 提取方式 pdf_text

| 行号 | compares Table 2. Logic utilization | resource utilization Design decoder Used | with RS summary for Reed-Solomon \[8\] utilization | decoder RS(255,239) Proposed decoder Used | given in \[8\]. decoder RS (255,239) Utilization |
| --- | --- | --- | --- | --- | --- |
| R146-P004-F01-R001 | Number | of 1830 | 39% | 1848 | 39% |
| R146-P004-F01-R002 |  | 4656 |  | 4656 |  |
| R146-P004-F01-R003 | Number of | flip 1043 | 11% | 751 | 8% |
| R146-P004-F01-R004 |  | 9312 |  | 9312 |  |
| R146-P004-F01-R005 | Number of | 4 3408 | 36% | 3447 | 37% |
| R146-P004-F01-R006 |  | 9312 |  | 9312 |  |
| R146-P004-F01-R007 | Number | of 1 out | 5% | 21 out | 9% |
| R146-P004-F01-R008 | bonded IOBs | of 20 |  | of 232 |  |

## R146-P004-F02 · PDF 第 4 页 · Table 3

Table 3. Design summary for RS(255,243) decoder

[原表](R146-P004-F02.png) · 提取方式 pdf_text

| 行号 | compares Table 2. Logic utilization | resource utilization Design decoder Used | with RS summary for Reed-Solomon \[8\] utilization | decoder RS(255,239) Proposed decoder Used | given in \[8\]. decoder RS (255,239) Utilization |
| --- | --- | --- | --- | --- | --- |
| R146-P004-F02-R001 | Number | of 1830 | 39% | 1848 | 39% |
| R146-P004-F02-R002 |  | 4656 |  | 4656 |  |
| R146-P004-F02-R003 | Number of | flip 1043 | 11% | 751 | 8% |
| R146-P004-F02-R004 |  | 9312 |  | 9312 |  |
| R146-P004-F02-R005 | Number of | 4 3408 | 36% | 3447 | 37% |
| R146-P004-F02-R006 |  | 9312 |  | 9312 |  |
| R146-P004-F02-R007 | Number | of 1 out | 5% | 21 out | 9% |
| R146-P004-F02-R008 | bonded IOBs | of 20 |  | of 232 |  |

## 正文指标与公式原文

### PDF 第 1 页

ABSTRACT  A new class of cyclic codes that is Reed-Solomon codes are  discussed for IEEE 802.16 wireless networks. Reed-Solomon  codes are used for the error detection and correction in  communication systems. This is important in information  theory and coding to correct burst errors. Here Reed-Solomon  code for wireless network 802.16 is synthesized using VHDL  on Xilinx and simulated on ISE simulator. The Reed-Solomon  encoder has been checked for different error-correcting  capabilities that is 4, 6, 8 etc. Reed-Solomon decoder for  IEEE 802.16 network is synthesized on VHDL for error  detection and correction. Here pipelining is introduced in  Reed-Solomon decoder to improve the performance. The  performance of Reed-Solomon encoder RS (255,239) for  IEEE 802.16 is shown and Reed-Solomon decoder is checked  for both RS(255,243) and RS(255,239) and synthesizable on  FPGA.   

### PDF 第 1 页

General Terms  Burst error detection and correction, IEEE 802.16 network.  

### PDF 第 1 页

Keywords  Generator polynomial, Syndrome calculation, Berkelamp- massey algorithm, Chien search, error-correction, wireless  network 802.16, Pipelining, VHDL, and FPGA.  

### PDF 第 1 页

1. INTRODUCTION  The most commonly used cyclic error correcting codes are the  BCH (Bose, Ray-Chaudhari, and Hocquenghem) and Reed- Solomon codes. Reed-Solomon codes are preferred in  communication and storage systems because of correction of  burst and random errors. Error-correction coding attaches  redundancy, for example, parity-check symbols, to the data at  the system’s error correction encoder and uses that  redundancy to correct erroneous data at the error correction  decoder \[1\]. The purpose of error correction coding can be  expressed as increasing the reliability of data communications  or data storage over a noisy channel, controlling errors so the  reliable reproduction of data can be obtained, increasing the  overall system’s signal-to-noise energy ratio (SNR), reducing  noise effects within a system. The reed-Solomon error  correction codes were firstly introduced in the paper  “Polynomial codes over certain finite fields” in 1960 for burst  error correction \[2\]. These codes are non-binary systematic  cyclic linear block codes. These codes work with symbols that  consist of several bits. The mostly used symbol size for non- binary codes is 8-bits, or a byte. A systematic code generates  codeword that contain the message symbols in unaltered form.  The encoder used mathematical function to the message  symbols in order to generate the redundancy, or parity  symbols. The codeword is formed by appending the parity  symbols to the data symbols and is shown in Figure 1. RS  codes are generally represented as an RS (n,k), with m-bit  symbols,   

### PDF 第 1 页

Where k is the number of data symbols being encoded, n is  the total number of code symbols in the encoded block, and t  is the symbol error correcting capability of the code. The n-k  =2t is the number of parity symbols. A codeword is  represented by  

### PDF 第 1 页

The remaining part of the paper is organized as. Section 2  reviews the proposed Reed-Solomon encoder and Reed- Solomon decoder. Section 3 presented Implementation and  results. Section 4 gives conclusion of the paper.  

### PDF 第 1 页

2. REED-SOLOMON CODES  To know the encoding and decoding of the Reed-Solomon  codes, the knowledge of finite fields known as Galois Fields  (GF), Primitive polynomial, Generator polynomial, Extension  field etc is necessary. For any prime number p there exists a  finite field denoted GF(p), containing p elements. A monic  irreducible polynomial of degree at least one is called a  primitive polynomial \[4\]. The addition and subtraction within  the GF(2m) is performed by exclusive-or or modulo-2. The  multiplication and division is performed by the method of add  the symbols exponents modulo 2m-1. Reed-Solomon codes are  used in number of applications like storage devices, digital  video broadcasting, IEEE 802.16 etc.  

### PDF 第 1 页

2.1  Reed-Solomon Encoder  Reed-Solomon code is represented by RS (n,k) with m-bit  symbols. Two types of encoders are available systematic and  non-systematic. Systematic encoder is used for Reed-Solomon  

### PDF 第 2 页

encoder in which data remains unaltered. This requires that  data symbols must be shifted from power level of (n-1) down  to (n-k) and remaining positions from power (n-k-1) to 0 be  filled with zeros. RS encoder performs two main operations,  shifting and division. Both operations are implemented by  using linear-feedback shift registers \[5\]. Let a message or data  is represented in the polynomial form as:     

### PDF 第 2 页

2.2 Reed-Solomon Decoder  Decoding processes are cumbersome, difficult to understand  and to implement in the hardware than encoding process.  Reed-Solomon decoder works in two parts error detection and  correction of that detected errors. The capability of correct  error is depend on the code uses. It is denoted by t and  calculated by the formula t= (n-k)/2 in which n is the length of  codeword and k is the length of source data and n-k is the  parity symbols. The main blocks of reed-Solomon decoder are  the syndrome calculation, Berlekamp-Massey algorithm, and  Chien search and error correction \[8\]. Syndrome means  symptoms and it detect whether the error is present or not. If  the result of syndrome calculator is zero then it means there is  

### PDF 第 2 页

2.2.1 Syndrome calculation  At the receiver, syndrome is calculated to check the presence  of errors. If the error correction capability of code is 8 then  syndromes will be 16 that is 2t. The syndrome polynomial  contains the location and magnitude of up to t errors in an  invalid codeword. A valid codeword generates a syndrome  polynomial with all zero coefficients.  

### PDF 第 2 页

Where R(x)= R0+R1x+R2x2+………..+Rn-1xn-1  is the received  polynomial and Rn-1 is the first received symbol.  

### PDF 第 2 页

Where µ(x) is the error locator polynomial and Ω(x) is the  error evaluator polynomial. The error locator polynomial  contains information about location of bad symbols and error  evaluator polynomial contains information about the error  magnitude of the bad symbols. There are different techniques  for solving key equation are berkelamp algorithm \[10\] and  Euclidean algorithm \[11\]. The technique used in this paper is  the berkelamp-massey algorithm because this algorithm  having less hardware complexity.  

### PDF 第 2 页

2.2.3 Chien search and error-correction  Chien search is used to find the roots of polynomial in reed- solomon decoder. Chien search performs the function of  finding the error locations, and correcting the data, using  Forney’s algorithm, when the Chien sum is zero. The  evaluation of the polynomials needed for error correction is  pipelined. Chien search uses all possible input values and then  checks to see if the outputs are zero. In the reed-solomon  decoder, the delay block is the necessary to adjust for the  delays in the syndrome block and startup delay in the Chien  search block. The bock diagram for Reed-Solomon decoder is  shown in Figure 3.  

### PDF 第 2 页

In this paper, Reed-Solomon Decoder is implemented for both  RS(255,243) and RS(255,239) for IEEE 802.16 wireless  network. The code generator polynomials for the both codes  according to IEEE 802.16 network is given as \[6\]:  

### PDF 第 3 页

For RS(255,243) code, the error-correction capability is 6 and  parity or redundant bits are 2t=(255-243)/2 that is 12. This  decoder can detect and correct six random errors. For  RS(255.239) code, the error correction capability is 8 and  parity or redundant bits are 2t=(255-239)/2 that is 16. This  decoder can detect and correct 8 symbols. Both codes for  decoder are implemented on Xilinx 12.4 using VHDL  language and simulated on ISE simulator. The complexity for  Reed-Solomon decoder for RS(255,239) increases than  RS(255,243).   

### PDF 第 3 页

3. IMPLEMENTATION  Reed-Solomon encoder and Reed-Solomon decoder for IEEE  802.16 wireless network is written in VHDL \[12\],\[13\] on  Xilinx 12.4 and simulated in ISE simulator and synthesizable  on Spartan 3e FPGA. Reed-Solomon codes are implemented  to reduce the hardware complexity and utilization.   3.1 Encoder Implementation  Reed-Solomon encoder for RS(255,239) for IEEE 802.16  wireless network is implemented in VHDL to encode the data  symbols for reliable communication. The register transfer  level (RTL) for this code is shown in figure 4. The RTL view  technology for this is shown in figure 5. The design summary  is shown in Table 1.  

### PDF 第 3 页

input LUTs  719  9312  7%  

### PDF 第 3 页

3.2 Decoder Implementation  Reed-Solomon Decoder for RS(255,243) and RS(255,239)  codes for IEEE 802.16 wireless network are implemented in  VHDL on Xilinx 12.4 and synthesized on FPGA device. The  results are shown in the Figures 6, 7.  

### PDF 第 4 页

The design summary for both the decoders for IEEE 802.16  wireless network is shown in Table 2 and Table 3. It shows  that RS(255,243) code having less hardware utilization than  RS(255,239) code. The proposed RS decoder RS(255,239)  compares resource utilization with RS decoder given in \[8\].  

### PDF 第 4 页

Number of 4  input LUTs  

### PDF 第 4 页

input LUTs  2738  9312  29%  

### PDF 第 4 页

4. CONCLUSION  This paper implements the Reed-Solomon encoder and Reed- Solomon decoder for IEEE 802.16 wireless network. Error  detection and correction technique is used here for reliable  communication. The main element in the FPGA that is highest  in the demand is the LUT’s (look up table). In this paper less  number of LUT’s are used in RS(255,243) as comparison to  RS(255,239).  It  means  the  resource  utilization  for  RS(255,243) is less than the second code. The RS decoder  RS(255,239) compares results with the results given by \[8\].  This represents reduction in the cost and save a lot of area.  Reed-Solomon encoder RS(255,239) for IEEE 802.16 is  implemented to encode the data symbols. The code is  implemented in VHDL on Xilinx 12.4 and synthesized on the  FPGA.  

### PDF 第 4 页

6. REFERENCES  \[1\] National Aeronautics and Space Administration (NASA)  

### PDF 第 4 页

\[2\] Reed, I. S. and Solomon, G., “Polynomial Codes Over  

### PDF 第 4 页

\[4\] Sklar, B., Digital Communications: Fundamentals and  

### PDF 第 4 页

“Efficient Hardware Implementation of Reed Solomon  Encoder and Decoder in FPGA using Verilog”,  International  Conference  on  Advancements  in  Electronics and Power Engineering (ICAEPE'2011)   Bangkok Dec., 2011.  

### PDF 第 4 页

Kamoun, “A Reconfigurable Fec System Based On  Reed-Solomon Codec For Dvb And 802.16 Network”,  Issue 8, Volume 8, August 2009.  

### PDF 第 4 页

\[8\] Bhawna  Tiwari,  Rajesh  Mehra,  “Design  and   Implementation of Reed Solomon Decoder for 802.16  Network using FPGA” 978-1-4673-1318, IEEE 2012.  

### PDF 第 4 页

\[9\] Dilip V. Sarwate, Fellow, IEEE, and Naresh R.  

### PDF 第 4 页

\[11\] Y.Sugiyama, M. Kasahara, S. Hirasawa, and T.   

### PDF 第 4 页

Namekawa, “A method for solving key equation for  decoding Goppa codes,” Information and Control, vol.  27, pp. 87–99, Jan. 1975.  

