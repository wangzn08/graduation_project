# Design and implementation of Reed Solomon Decoder for 802.16 network using FPGA

[PDF](../../../references/RS/R139-2012.pdf) · SHA-256 06631e91edd0d19ab14d1b81a777764e4f63ba1d176de7447d96e41153f68468

共 3 个表格区域、17 行、18 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R139-P002-T01 · PDF 第 2 页 · Table I

Table I: RS Code Specification for 802.16 Network Standard

[原表](R139-P002-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R139-P002-T01-R001 | specification for 802.16 Network Standard. |
| R139-P002-T01-R002 | Table I: RS Code Specification for 802.16 Network Standard |
| R139-P002-T01-R003 | Code specification |
| R139-P002-T01-R004 | Symbol width m 8 |
| R139-P002-T01-R005 | (Bits /Symbol) |
| R139-P002-T01-R006 | Field Generator P(x)= x8+x4+x3+x2+1 |
| R139-P002-T01-R007 | polynomial |
| R139-P002-T01-R008 | Code Generator g(x)=( x+µ1 )( x+µ2)…. )( x+µ2T), |
| R139-P002-T01-R009 | polynomial where µ=02 hex |
| R139-P002-T01-R010 | Symbol per n 255 Range 4:255 |
| R139-P002-T01-R011 | block ( code |
| R139-P002-T01-R012 | length) |

## R139-P004-T01 · PDF 第 4 页 · Table II

Table II: Resource utilization on Xilinx Virtex II pro and

[原表](R139-P004-T01.png) · 提取方式 pdf_text

| 行号 | Table Spartan FPGA Resource | II: Resource 3e FPGA Device Type | utilization Virtex II (xc2vp50-5-ff1148) Used | on pro ratio | Xilinx Spartan Used | Virtex II pro 3e (xc3s500e-4-fg320) ratio |
| --- | --- | --- | --- | --- | --- | --- |
| R139-P004-T01-R001 | Slice | Flip flop | 994 out of | 2 % | 1043 out | 11 % |
| R139-P004-T01-R002 | 4 input | LUTs | 3463 out of | 7 % | 3408 out | 36 % |
| R139-P004-T01-R003 |  | RAMB16S | 1 out of 232 | 1% | 1 out of | 5% |

## R139-P004-T02 · PDF 第 4 页 · Table III

Table III: Timing Performance on Xilinx Virtex II pro and

[原表](R139-P004-T02.png) · 提取方式 pdf_text

| 行号 | Table III: Timing Spartan 3e FPGA FPGA Device | Performance on Viretx II pro (xc2vp50-5-ff1148) | Xilinx Virtex II pro Spartan 3e (xc3s500e-4-fg320) |
| --- | --- | --- | --- |
| R139-P004-T02-R001 | Speed Grade | -5 | -4 |
| R139-P004-T02-R002 | Minimum | 9.9660 ns | 9.9870 ns |

## 正文指标与公式原文

### PDF 第 1 页

Design and Implementation of Reed Solomon  Decoder for 802.16 Network using FPGA   

### PDF 第 1 页

Abstract—This  paper  presents  a  design  and  FPGA  implementation of a reconfigurable FEC Decoder based on Reed  Solomon Code for WiMax Network. The implementation, written  in Very High Speed hardware description Language (VHDL) is  based on Berlekamp Massey, Forney and Chein Algorithm. The  802.16 network standard recommends the use of Reed-Solomon  code RS (255,239), which is implemented and discussed in this  paper. It is targeted to be applied in a forward error correction  system based on 802.16 network standard to improve the overall  performance of the system. The objective of this work is to  implement a Reed- Solomon VHDL code to measure the  performance of the RS Decoder on Xilinx Virtex II pro (xc2vp50- 5-ff1148) and Xilinx Spartan 3e (xc3s500e-4-fg320) FPGA .The  performance of the implemented RS codec on both FPGAs will  be compared .The performance metrics to be used are the area  occupied by the design and the speed at which the design can run.    Keywords- Chien’s search, DVB, FEC, Forney, FPGA, Reed- Solomon (RS), reconfigurable, Syndrome calculator, VHDL,  WiMax  

### PDF 第 1 页

Information through a practical communication system may be  corrupted by noise in the channel during transaction. Because  of  increasing  demand  for  development  of  reliable  telecommunication and wireless systems, it is important for  communication systems to have adequate means for the  detection and correction of errors in the information received  over communication channels and thus made error control  coding an important and necessary step in communication  system design. In recent years, original work of Shannon,  Hamming & Golay on error control coding has turned into an  important branch of communication system engineering which  provides mathematical structure of the codes and large variety  of very efficient coding algorithms and techniques.  Reed-Solomon coding is a very efficient and popular Forward  Error Correction technique discovered by Reed and Solomon  in 1960 \[1\].Reed-Solomon (RS) codes are among the most  widely  used  block  error-correcting  codes  in  digital  communication and storage systems \[2\] and are very effective  in correcting random symbol errors and random burst errors.  Therefore they are applied in many systems such as storage  devices, mobile communications, digital television/DVB,  high-speed modems etc. RS codes are adopted by various  standards like DVB T,   DVB S, DVB DSNG, DVB C, IEEE  802.16, OTN G.709.     

### PDF 第 1 页

The rest of the paper is organized as follows. Section II briefly  review forward error correction codes. Details of the proposed  RS Decoder for IEEE 802.16 network are described in Section  III. The FPGA implementation and its results are presented in  Section IV. Section V provides conclusion.    

### PDF 第 1 页

In communication, information and coding theory, error- control technique is used for controlling errors in data  transmission over unreliable or noisy communication channels  to provide robust data transmission through imperfect channel  by adding redundancy to the data according to predetermined  algorithm. The redundancy allows the receiver to detect a  limited number of errors that may occur anywhere in the  message, and often to correct these errors without  retransmission. Forward Error correction (FEC) is the key  ingredient for improving reliability of modern digital  communication and storage systems and to guarantee data  integrity. FEC gives the receiver the ability to correct errors  without needing a reverse channel to request retransmission of  data, but at the cost of a fixed, higher forward channel  bandwidth. FEC is therefore applied in situations where  retransmissions are costly or impossible, such as when  broadcasting to multiple receivers in multicast. Design of the  FEC code determine maximum fractions of errors or of  missing bits that can be corrected, so different forward error  correcting codes are suitable for different applications.  Designers have tradeoffs to consider when choosing a FEC  code for a transmission system such as power, FEC  complexity, and FEC performance, etc.    The error correction codes, also known as Forward Error  Correction (FEC) codes, allow the recovery of a certain  amount of error during data transmission without having to  resend the data itself, thus increasing the system transmission  capacity\[3\]. The high transmission rate communication  systems need high performance and low cost hardware  implementations of error correction codes. The block code,  one of the FEC code, adds a constant size redundancy and it is  capable of correcting multiple errors \[4\]. Error correction  codes provide various benefits such as larger communication  links, power gain and inter-channel interference correction.    

### PDF 第 2 页

B. Reed Solomon Codes  RS code is short for Reed-Solomon encoder, which is a kind  of non-binary BCH codes, and is particularly applicable in  correcting burst errors. Reed Solomon codes have higher error  correcting capability that any other codes have. The  parameters of RS code are:    m= the number of bits per symbol  n= the block length  k = the uncoded message length in symbols  (n- k) = the parity check symbols (check bytes)  t= the number of correctable symbol errors.    Reed Solomon (RS) codes are a subset of BCH codes and also  in a class of linear block codes. A RS code is specified as  RS(n, k) with s-bit symbols. This means that the encoder takes  k data symbols of s bits each and adds parity symbols to make  an n symbol codeword. There are n – k parity symbols of s   bits each. A RS decoder can correct up to t symbols that  contain errors in a codeword, where 2t = n – k. Figure 2 shows  a typical RS codeword which is also known as a systematic  code.         DATA  PARITY  k  2t    Fig .2  Typical RS Codeword  

### PDF 第 2 页

RS codes are particularly suitable to correct burst errors where  a series of bits in the codeword are received in error. The RS  algebraic decoding procedure can correct errors as well as  erasures. An erasure occurs when the position of an error  symbol is identified at the decoder by the external circuitry.    In general, an RS decoder can detect and correct up to (t = r/2)  incorrect symbols if there are (r = n-k) redundant symbols in  the encoded message. One redundant symbol is used in  identifying the precise value of that error. If the RS decoder  has been instructed that a specific message symbol is in error,  it only has to use one redundant symbol to correct that error  and does not have to use an additional redundant symbol to  determine the location of the error .2t erasures can be  corrected if the locations of all the errors are given to the RS  codec by the control logic of the system,  

### PDF 第 2 页

A. Reed Solomon Decoder Theory  A decoder can correct up to t errors or up to 2t erasures. At  decoder, there are three possible conditions when a codeword  is decoded a) If 2s+r<2t, (s errors r erasures), then the original  transmitted codeword always be recovered. b) The decoder  detects that it cannot recover the original codeword and  indicates this fact. c) The decoder misses to decode and  recover an incorrect codeword without any indication. The  probability of each of these three possibilities depends on the  particular RS code chosen, the number of errors and the  distribution of errors. Table I summarizes the RS Code  specification for 802.16 Network Standard.    Table I: RS Code Specification for 802.16 Network Standard    Code specification    Symbol  width  (Bits /Symbol)  m  8  

### PDF 第 2 页

  The error correcting ability could be defined as t= (n-k)/2 in  RS (n, k), in which n is the length of codeword and k is the  length of source data. So a typical system RS codeword is  comprised of k symbols source data and n-k symbols  redundancy (parity check). RS encoder could be designed by a  LFSR, but the decoder is more complex. A common decoder  is made of syndrome computation (SC), key equation solver  

### PDF 第 3 页

(KES), error correcting (EC) and FIFO if no erasure is taken  into consideration.  The Reed-Solomon codes are based on abstract algebra and  uses finite Field theory, known as Galois Field. The Galois  Fields are implemented according to a primitive polynomial.  The primitive polynomial for the RS (255,239), established by  the 802.16 standard is given by expression in (1)     P(X) = X 8  + X 4  + X 3  + X 2  +1         (1)    The polynomial must be primitive, so that all of its roots are  primitive elements, represents as powers of α. It means that all  field elements can be represented by using powers of α,  ranging from 1 to the number elements of the field minus 1.    The Encoder receives blocks of 239 information bytes and  calculates on the 16 parity bytes for each incoming  information block. Since the encoder is systematic, the 239  information symbols are transmitted unaltered. To form a 255  bytes codeword the parity bytes are appended at the end of the  information block. The Decoder receives the corrupted  channel data, detects the error locations, calculates the error  magnitudes and corrects the errors. It can detect and correct up  to eight errors introduced in the 255 bytes codeword. The  decoder marks the codeword as uncorrectable, asserts the  corresponding flag and the information is sent out without  correction if the encountered errors are greater than 8. Data  can be received continuously or with gaps.   

### PDF 第 3 页

B. Design of Reed Solomon Decoder  Channel coding systems based on Reed Solomon FEC codes,  play a crucial role in today’s digital transmission and storage  systems. RS decoder is mainly composed of various parts  which are calculating syndrome, calculation of error locations  and error value polynomial, calculation of error locations and  error value and modeling between error patterns and original  input vector. Today there are mainly two modes of seeking  key equations: Berlekamp-Massey (BM) algorithm and  (Euclid) algorithm.  Dilip V.Sarwate proposed a kind of RiBM  algorithm  by  the  very  large-scale  integrated  circuit    architecture \[5-7\] which   has shorter time delay, more regular  architecture and is easy to realize by the VHDL language.       

### PDF 第 3 页

The proposed RS decoder model contains the syndrome  calculation (SC) block, key equation solver (KES) block,  Chien search and Forney algorithms (CSFA) blocks and a  FIFO as shown in Fig. 3    1) Syndrome Calculator: The syndrome takes in codeword  as a series of polynomial coefficient i.e. codeword after  codeword at a rate of 1 symbol/clock cycle and calculates a  syndrome  polynomial of 2t coefficient. The syndrome  polynomial contains the location and magnitude of up to t  errors in an invalid codeword. A valid codeword generates a  syndrome polynomial with all zero coefficients. The received  codeword R consists of the original codeword which is  superposed by the error E, assuming a corrupt transmission.    2) key Equation Solver: The main block of an RS-  Decoder is the key equation calculation block which solves a  set of 2t linearly dependent equations. It generates the two key  equations i.e. locator polynomial σ(x) and evaluator  polynomial Ω(x)  from the syndrome polynomials. The  evaluator polynomial contains information about the error  magnitude of the bad symbols and the locator polynomial  contains information about the location of bad symbols in the  codeword. The two polynomials are related to S(x) through  the Key equation, therefore we can determine the above two  unknown polynomials σ (x) and Ω (x) by solving the key  equation 2.    S(x)×σ (x) = Ω(x) mod x2t        (2)    The techniques generally used to solve the key equation are   Berlekamp–Massey algorithm and the Euclidean algorithm. In  comparison to the Euclidean algorithm, the Berlekamp– Massey algorithm have least hardware complexity The  Berlekamp–Massey algorithm\[8\] finds an LFSR of minimal  length such that the first (2t) elements in the LFSR output  sequence are the (2t)syndromes. The taps of this shift register  are the coefficients of the desired error locator polynomial.    3) Forney algorithm: The Forney algorithm is used to  compute the error values Yi. The error magnitude polynomial  Ω(x) and error locator polynomial σ(x) are used by Forney  algorithm for this computation.    4) Chien search: It is possible to determine the error  locations by checking whether the error locator polynomial  equals zero or not. A Chien Search (CS) was conducted to  find the roots of the polynomial. It uses all possible input  values and then checks to see if the outputs are zero. This  condition only exists only when an error occurs. For each  element that is substituted into the polynomial that equates  to zero, the element is stored into memory, as these  elements are the roots of the polynomial. The roots of the  error locator polynomial are the inverse error locations of  the codeword.    

### PDF 第 4 页

  Reconfigurable technology is an advance field of study  derives from the advantages and applications of FPGA. The  flexible hardware can be reconfigured by parameters which  determine the architectures of the logic design for different  systems according to the resemblance among the algorithms  \[9\]. Hence, a reconfigurable RS Decoder could be designed to  reduce the consumption of hardware and complexity.     

### PDF 第 4 页

A. FPGA Implementation Results    The decoder is synthesized targeting Xilinx Virtex II pro  FPGA to measure the performance of the implemented RS  code, which is compared to the performance of the Reed  Solomon code provided by Xilinx Spartan 3e FPGA. The  Performance comparison in terms of resource utilization of  FPGA and timing performance of the decoder are shown in  Table II and Table III, respectively.    Table II: Resource utilization on Xilinx Virtex II pro and  Spartan 3e FPGA    FPGA Device  Virtex  II  pro  (xc2vp50-5-ff1148)   Spartan 3e  (xc3s500e-4-fg320)  Resource Type  Used   ratio  Used   ratio  Slice Flip flop  994 out of  47232   2 %  1043 out  of 9312  11 %  

### PDF 第 4 页

4 input LUTs  3463 out of  47232  7 %  3408 out  of 9312  36 %  

### PDF 第 4 页

    Table III: Timing Performance on Xilinx Virtex II pro and  Spartan 3e FPGA    FPGA Device  Viretx  II  pro  (xc2vp50-5-ff1148)   Spartan 3e  (xc3s500e-4-fg320)  Speed Grade  -5    -4  

### PDF 第 4 页

Maximum  frequency  100.30 MHz  100.00 MHz  

### PDF 第 4 页

  The simulation waveform Decoder schematic as designed  using ISE 10.1 design tool and is shown in fig.4 and fig 5  respectively.     

### PDF 第 4 页

    Fig. 5 RS Decoder Schematic showing input and output port    

### PDF 第 4 页

B. Comparison of FPGA Architectures  The structural element in an FPGA that is in highest demand  for an FEC application is the Look Up Table (LUT).The  VHDL description was implemented in a Xilinx Virtex II pro  (xc2vp50-5-ff1148) FPGA and Spartan 3e (xc3s500e-4-fg320)  using the Xilinx ISE version 10.1. Table II and III summarizes  the comparison of logic utilization and timing performance.  We can observe from this comparison table II that Reed  Solomon Decoder implemented on Virtex II pro FPGA can  save a lot of area. This represents reduction in cost and  hardware complexity for the system. Maximum frequency for  this case is also found to be higher than that of Spartan 3e  implementation.    

### PDF 第 5 页

In this paper, FPGA implementation of RS Decoder has been  presented to analyze performance of wireless communication  system particularly for 802.16 network standard. Reed- Solomon (RS) code has been widely used in the FEC systems  and provides an excellent way for correcting both random and  burst errors. High performance FEC algorithms can be  implemented for 802.16 networks using single FPGA devices.  This paper demonstrates the implementation RS decoder for  Wireless Communication systems, according to the 802.16  standard. The implementation results shows that the designed  RS Decoder is capable of efficient correction of errors in  wireless applications to provide high performance solution for  802.16  based  wireless  communication  system.  The  implementation shows an area and complexity reduction in an  FPGA.  

### PDF 第 5 页

\[1\] I. S. Reed and G. Solomon, “Polynomial Codes Over Certain  Finite Fields”, Journal of the Society of Industrial and Applied  Mathematics, pp. 300–304,1960  

### PDF 第 5 页

\[2\] M. Sudan, “Decoding of Reed-Solomon codes beyond the error  correction bound,” J. Complexity, vol. 12, pp. 180-193, 1997  \[3\] A. Betten, “Error-Correcting Linear Codes: Classification by  Isometric and Applications”, Springer, Berlin (2006).  \[4\] J. C. Moreira and P. G. Farrell, “Essentials of Error-Control  Coding”, John Wiley & Sons Ltd, Chichester (2006).  \[5\] H.-Y.Hsu and A.-Y.Wu, “VLSI design of a reconfigurable multi- mode Reed-Solomon codec for high-speed communication systems,”  Proceeding in IEEE Asia-Pacific Conference on ASIC, pp. 359-362,  2002.  \[6\] I. S. Reed, M. T. Shih, T. K. Truong, "VLSI design of inverse- free Berlekamp-Massey algorithm," Proceedings of Computers and  Digital Techniques, Vol. 138, pp.295-298, 1991.  \[7\] H. Lee, "Modified Euclidean algorithm block for high-speed  ReedSolomon decoder," IEEE Electronics Letters, Vol. 37, pp.903- 909, 200l.  \[8\] D. V. Sarwate, N. R. Shanbhag, "High-speed architectures for  Reed-Solomon decoders," Very Large Scale Integration (VLSI)  Systems, Vol. 9, pp.641-655, 200l.  \[9\] Lamia Chaari, Mohamed Fourati, Nouri Masmoudi, Lotfi  Kamoun, “ A reconfigurable FEC system based on Reed Solomon  Codec for DVB and 802.16 network”, WSEAS Transactions on  Circuits and Systems, Issue 8, volume 8, pp 729-744, August 2009  

