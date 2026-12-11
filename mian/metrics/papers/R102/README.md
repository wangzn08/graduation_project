# Architecture for VLSI Design of Reed-Solomon Encoders

[PDF](../../../references/RS/R102-1982.pdf) · SHA-256 fd96a6c067193708308fd987b180c5e87f3e029a1f1c0679d259bb435e213f8c

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

\[8\] J. D. Brule, R. A. Johnson, and E. J. Kletsky, "Diagnosis of equipment failures," IRE Trans. Rel. Qual. Contr., vol. RQC-9, Jan. 1960. \[9\] D. Comer and R. Sethi, "The complexity of trie index construction," J. Ass. Comput. Mach., vol. 24, pp. 428-440, July 1977. \[10\] L. Hyafil and R. L. Rivest, "Constructing optimal binary decision trees is NP-complete," Inform. Process. Lett., vol. 5, pp. 15-17, May 1976. \[11\] D. Mandelbaum, "A measure of efficiency of diagnostic tests upon se- quential logic," IEEE Trans. Electron. Comput., vol. EC-13, p. 630, Oct. 1964. \[12\] S. Seshu, "On an improved diagnosis program," IEEE Trans. Electron. Comput., vol. EC-14, Feb. 1965. \[13\] J. L. Massey, "Topics in discrete information processing," Dep. Elec. Eng., Univ. of Notre Dame, Notre Dame, IN, 1976. \[14\] R. G. Gallager, Information Theory and Reliable Communication. New York: Wiley, 1968. \[15\] S. Ganapathy, "Information theory applied to decision tables," M. Tech. thesis, Indian Inst. of Technol., Kanpur, India, July 1969. \[16\] K. Shwayder, "Conversion of limited entry decision tables to computer programs-A proposed modification to Pollack's algorithm," Commun. Ass. Comput. Mach., vol. 14, pp. 69-73, Feb. 1971. \[17\] S. Ganapathy and V. Rajaraman, "Information theory applied to the conversion of decision tables to computer programs," Commun. Ass. Comput. Mach., vol. 16, pp. 532-539, Sept. 1973. \[18\] K. Shwayder, "Extending the information theory approach to converting limited-entry decision tables to computer programs," Commun. Ass. Comput. Mach., vol. 17, pp. 532-537, Sept. 1974. \[19\] J. M. de Faria, C. R. P. Hartmann, C. L. Gerberich, and P. K. Varshney, "An information theoretic approach to the construction of efficient decision trees," Sch. of Comput. Inform. Sci., Syracuse Univ., Syracuse, NY, Tech. Rep. 1-80; also presented at the 1981 IEEE Int. Symp. In- form. Theory, Santa Monica, CA, Feb. 1981. \[20\] R. A. Johnson, "An information theory approach to diagnosis," in Proc. 6th Annu. Conf. Rel. and Qual. Contr., Jan. 1960. \[21\] J. L. Massey, "An information-theoretic approach to data-processing algorithms, "presented at 1974 IEEE lnt. Symp. inform. Theory, Notre Dame, IN, Oct. 1974. 

### PDF 第 1 页

Abstract-In this correspondence the logic structure of a universal VLSI chip called the symbol-slice Reed-Solomon (RS) encoder chip is presented. An RS encoder can be constructed by cascading and properly interconnecting a group of such VLSI chips. As a design example, it is shown that a (255, 223) RS encoder requiring around 40 discrete CMOS IC's may be replaced by an RS encoder consisting of four identical interconnected VLSI RS encoder chips. Besides the size advantage, the VLSI RS encoder also has the potential ad- vantages of requiring less power and having a higher reliability. 

### PDF 第 1 页

Reed-Solomon (RS) codes \[1 \] are nonbinary BCH codes. These codes can correct both random and burst errors over a communication channel. Recently, concatenated coding systems using RS codes as the outer codes have been proposed for space communication to achieve very low error probabilities \[2\]-\[7\]. Several deep space flight 

### PDF 第 1 页

Manuscript received February 23, 1981; revised October 12, 1981. This work was supported by NASA under Contract NAS-7-100 and conducted at the Jet Propulsion Laboratory, California Institute of Technology, Pasa- dena, CA. The author is with the Jet Propulsion Laboratory, California Institute of Technology, Pasadena, CA 91109. 

### PDF 第 1 页

projects such as the Voyager at Uranus encounter, the Galileo, and the International Solar Polar Mission (ISPM) have also considered using the concatenated RS/Viterbi channel coding scheme. Hence, RS codes are quite important for space communications. The complexity of an RS encoder is proportional to the error- correcting capability of the code, the speed of the encoding, and the interleaving level used \[4\]. For reliable space communication there is a need to use RS codes with large error-correcting capability and large interleaving level \[4\], \[5\], \[8\], \[9\]. Hence, one is especially in- terested in minimizing the complexity of RS encoders for space communication applications. In a spacecraft the power, size, and reliability requirements are usually quite severe. Thus, there is con- siderable interest in a VLSI (very large scale integration) RS encoder which has the potential for significant savings in size, weight, and power, while at the same time providing higher reliability over an RS encoder implemented in discrete logic circuits. This correspondence introduces a symbol-sliced logic structure suitable for a VLSI implementation of RS encoders. By cascading and properly interconnecting a group of such VLSI chips, each con- sisting of a fixed portion of the encoder, it is possible to obtain an RS encoder with any desired error-correcting capability and interleaving level. As a design example, it is shown that a (255, 223) RS encoder requiring 40 discrete CMOS IC's may be replaced by an RS encoder consisting of four identical interconnected VLSI encoder chips. 

### PDF 第 1 页

An RS codeword has (2J - 1) symbols, where each symbol has J bits. Of the (2J - 1) symbols there are (2J - 1 - 2E) information symbols and 2E parity-check symbols, where E is the number of symbols an RS code is able to correct. If one treats the (2-' - 1 - 2E) information symbols as the coefficients of the polynomial 

### PDF 第 1 页

where a is a primitive element of the Galois field GF(2J), and gj's are the coefficients of g(x) with g2E = 1. The generator polynomial defined above does not have symmetrical coefficients, i.e., 

### PDF 第 1 页

A block diagram of an RS encoder which generates the remainder off(x)/g(x) is given in Fig. 1. The switches in Fig. 1 are normally in the "ON" position until the last information symbol gets into the encoder. At this moment all switches are switched to the "OFF" pO- sition and the encoder is behaving like a long shift register. The output of the encoder is then taken from the output of the last shift register. Note that in Fig. 1, 2E multipliers are needed in the encoder. To reduce the number of multipliers needed, a special class of the generator polynomial which has symmetrical coefficients was pro- posed by Berlekamp \[11\]. This generator polynomial is defined as 

### PDF 第 1 页

gj =g2Ej and go=g2 = 1. 

### PDF 第 2 页

Note that since go = 1, only E multipliers are needed. Thus, using this new generator polynomial will reduce the number of multipliers re- quired by one-half (see Fig. 2). There are several schemes for interleaving the RS code \[5\]. One scheme, which is illustrated in Fig. 3 as "Interleave B," requires memory only for the parity-check symbols in the encoder. In this scheme the input bits are grouped into J-bit symbols and transmitted in their natural order. However, every Ith symbol belongs to the same codeword, where I is the interleaving depth used. Thus, I codewords make up such an interleaved code block. After the information symbols are transmitted, the parity-check symbols of each interleaved codeword are then transmitted. If interleaving is used, then the encoder logic structure is the same as shown in Fig. 1, except now each J-bit shift register is replaced by an I X J-bit shift register. As an example, a block diagram of a (255, 223) RS encoder with interleaving level I and generator polyno- mial 143 

### PDF 第 2 页

III. SYMBOL-SLICE VLSI RS ENCODER ARCHITECTURE A finite field multiplication is a quite complicated operation. There are basically three techniques for implementing a finite field multi- plication. The first technique is to use log and antilog tables stored in read-only memories (ROM's) \[4\]. The second technique is to use a linear feedback shift register type of approach \[10\]. The third technique is to use the property of the trace in a finite field to form a smaller ROM look-up table \[ 1\]. Due to the advent of LSI ROM technology, techniques 1 and 3 are usually used in an RS encoder design optimized for discrete IC's. As an example a 400 kHz (255, 233) RS encoder using the Berlekamp's approach \[ I1\] requires only around 40 CMOS IC's. When one is interested in further drastic reduction of the power and size of an RS encoder for high-speed applications, one has to consider VLSI implementations. An RS encoder design optimized for discrete IC's usually does not have a modular structure. Hence, when one uses such an architecture for VLSI layout one has the fol- lowing problems: 1) the design is too big to be put on one chip, 

### PDF 第 2 页

2) if a multiple-chip approach is used, then one needs several chip designs, where each chip has an impractical number of input/output pins, 3) the design is not modular; therefore the design is not easy to adapt to other RS code parameters. Hence, there is a need to find a VLSI logic structure which can alleviate the above problems. The repetitive architecture of the RS encoders shown in Figs. 1, 2, and 4 suggested that a symbol-slice type of VLSI chips, each one consisting of a fixed portion of the encoder, may be cascaded to form a complete RS encoder. Also, to reduce the VLSI chip size RS en- coders using generator polynomials with symmetrical coefficients are preferred. Hence, we will put emphasis on this type of VLSI RS en- coder. As an example, we will design a VLSI encoder chip for a 255- symbol, 8-bit per symbol, 16-error-correcting, RS code with an in- terleaving level of 5. The primitive polynomial used is X8+X4+X3+X2+ 1. 

### PDF 第 2 页

143 g(X) = J (x-a i) i=112 where a = 2. The encoder logic structure for the above RS code pa- rameter is identical to the one shown in Fig. 4, except now I = 5. There are several ways of partitioning the RS encoder into four sections. One way which requires a minimum of input/output pins is to include four rows of logic shown in Fig. 4 into one section. Each section is then realized by a universal VLSI RS encoder chip. The logic structure of this universal chip is shown in Fig. 5. The entire VLSI encoder system, which consists of four identical VLSI RS encoder chips cascaded and properly interconnected together is shown in Fig. 6. Each VLSI RS encoder chip has 24 pins. A detailed description of the VLSI RS encoder chip and the entire VLSI encoder system is described as follows. 

### PDF 第 2 页

Since a generator polynomial g(x) with symmetrical coefficients is used, the coefficients of x° is always 1. Hence, there is no need for a multiplier to operate on this coefficient (see Fig. 4). Consequently, if the new generator polynomial is used, then one only needs E/N multipliers on each VLSI chip, where E is the error correcting ca- pability of the code and N is the total number of chips required in a VLSI encoder system. In the design example, E = 16 and N = 4. Hence, four multipliers are used on each VLSI RS encoder chip. To make the VLSI chip universal, all distinct coefficients except 1 of the 

### PDF 第 3 页

Fig. 3. Code array structure and order of symbol transmission for type B interleaving, where interleaving level = I. 

### PDF 第 3 页

generator polynomial are stored in a read-only memory on the chip. In general, an E X J-bit table is needed. In the design example E = 16, J = 8. Hence, a 16 X 8-bit table is selected. The outputs of an E X J-bit table is fed into N, E/N-to-one multiplexors. The outputs of the multiplexors are selected by log2N input pins called the "chip select" or "G select" pins. These outputs are then fed into the inputs of the E/N multipliers. In the design example two "G select" pins (pins 22 and 23) and four, four-to-one multiplexors are used. The 16 X 8 table and the multiplexors can easily be implemented by four, 4 X 8 ROM, with G select signals as the address control lines of each ROM. The coefficients ofg(x) selected on each chip are shown in Fig. 6. 

### PDF 第 3 页

minimize the number of input/output pins used, a linear feedback shift register type of multiplier \[10\] rather than a ROM table look-up type of multiplier \[4\] is adopted. The multiplier used is of a serial- parallel type. The logic structure of the multiplier is shown in Fig. 7. The J-bit generator polynomial coefficient is read out from the E X J-bit ROM table and fed into the multiplier J-bit in parallel whereas the other input, generated by the feedback input (pin 2) "AND'ed" with the feedback enable (pin 1), is fed into the multiplier bit-by-bit in serial. The output of the multiplier is loaded into an 8-bit shift register in parallel at the end of every 8th bit clock (I symbol clock time). The parallel data are serialized by this shift register. The most significant bit (MSB) output of this shift register is added with the MSB of the 40-bit shift register, which is either on the same chip or on a different chip, and the resulting data are shifted into the least significant bit (LSB) of the next 40-bit shift register. The adder is implemented by 

### PDF 第 4 页

Fig. 4. A block diagram of a (255, 223) RS encoder with interleaving level I and new generator polynomial. 

### PDF 第 4 页

The switch 1 shown in Fig. 4 is implemented by an AND gate on the chip with the bit-serial data input (pin 3) and the feedback input signal as the two inputs. The feedback enable signal is provided by an external modulo 255 counter which is given by a clock equal to the bit clock divided by 40 (see Fig. 6). This signal is true when the counter is counting from 1 to 223; otherwise it is false. The output of switch 1 is added with the MSB of the 40-bit shift register S5 output on the same chip to generate the feedback output signal (pin 5). This signal- is redundant in all but the first chip (see Fig. 6). The switch 2 shown in Fig. 4 is implemented by an AND gate on the chip with the feedback enable and feedback input signals as the two inputs. The feedback input signals on all chips (pin 2) are con- nected to the feedback output signal (pin 5) on the first VLSI chip. The output of switch 2 is fed into all multipliers on the chip bit-by-bit 

### PDF 第 4 页

There are eight input/output lines on each chip. Of these eight lines, four lines (pins 8, 9, 11, 17) are input lines and the remaining 

### PDF 第 4 页

are output lines (pins 6, 7, 10, 13). Pin 8 is normally connected to pin 6 on the same chip except for the last chip, where pin 8 is grounded. Pins 7 and 9 are normally connected to pins 17 and 13, respectively, 

### PDF 第 4 页

on the next chip except for the last chip, where pin 7 is connected to pin 11 on the same chip and pin 9 is connected to pin 4 on the first chip. Thus, one has a railroad type of data connections between chips. The reason for connecting pin 4 on the first chip to pin 9 on the last chip is a consequence of an inherent 8-bit multiplier delay. To replace the multiplier on the xo position by the switch 1 output, one needs to delay this output also by 8 bits to lineup the bits. For other chips be- sides the first chip, the 8-bit register outputs are not used. The encoder output is taken 8 bits earlier from the MSB of the last 40-bit shift register on the first chip. This is because when the last bit of the last symbol in the information part of the code is shifted into the encoder, the contents of each multiplier are loaded into the 8-bit output shift registers waiting to be added with the MSB of the 40-bit shift registers. These 8-bit symbols in the multiplier output registers are actually belong to the fifth codeword in the interleaved code array. However, the parity-check of the first codework is already being computed and now sitting 8 bits from the MSB's of each 40-bit shift registers. Hence, the 32-bit output (pin 14) of the last 40-bit shift register on the last chip is the output of the VLSI RS encoder system. This output is taken when the external modulo 255 counter is counting from 224 to 255. Since at these time switches 1 and 2 are turned off, the entire VLSI encoder system is behaving like an I X 2E X J-bit (e.g., 5 X 32 X 8-bit in the design example) shift register. Thus, the 5 X 32, 8-bit parity-check symbols are read out from the VLSI RS encoder bit-by-bit in serial and appended to the 5 X 223, 8-bit in- formation symbols. Another way to partition the RS encoder shown in Fig. 4 into four sections is to include 8 rows of logic in each column into one section. 

### PDF 第 5 页

Each section is then realized by a universal VLSI RS encoder chip. The logic structure of this chip is very similar to the one shown in Fig. 5, except now one has to provide output pins to all multipliers and input pins to all adders on the chip. Hence, this chip uses 6 more input/output pins than the one shown in Fig. 5. The interchip con- nections between adders and multipliers are similar to the pyramid type of connections shown in Fig. 2. 

### PDF 第 5 页

custom RAM and ROM cells to implement the 40-bit static shift registers and the 16 X 8 table and 7 ,Am standard cell design for the rest of the logic, then it is possible to have a one-chip design. Of course, the entire RS encoder chip design can easily be put on a smaller chip if a VLSI technology (say 3 ,um standard cell approach) is used. 

### PDF 第 5 页

For design verification, both the shift register version and the RAM version of the VLSI RS encoder chip and VLSI RS encoder system are implemented using discrete CMOS IC's and are now operational. The throughputs of these two versions are 800K bits/s for the shift 

### PDF 第 6 页

register version and 200K bits/s for the RAM version. These throughputs are expected to go much higher if the actual VLSI en- coder chips are used. 

### PDF 第 6 页

VI. CONCLUSIONS We have just shown the logic structure of a symbolic-slice VLSI RS encoder chip and the VLSI RS encoder system built by these chips. A design example has been given for a (255, 223) VLSI RS encoder chip and VLSI RS encoder system. It has been shown that an RS encoder consists of four identical CMOS VLSI RS encoder chips connected together may replace around 40 CMOS IC's required by an encoder design optimized for discrete IC's. Besides the size advantage, the VLSI RS encoder also has the potential advantages of requiring less power and having a higher reliability. The symbol- sliced logic structure presented in this correspondence could also be applied to design VLSI RS decoder \[12\]. A separate paper on this subject will be provided. 

### PDF 第 6 页

\[1\] I. S. Reed and G. Solomon, "Polynomial codes over certain finite fields," J. Soc. Ind. Appl. Math., vol. 8, pp. 300-304. \[2\] G. D. Forney, Concatenated Codes. Cambridge, MA: MIT Press, 1966. \[3\] J. P. Odenwalder, "Optimum decoding of convolutional codes," Ph.D. dissertation, Dep. Syst. Sci., Univ. of California, Los Angeles, 1970. \[4\] J. P. Odenwalder et al., "Hybrid coding system study," submitted to NASA-Ames Res. Cen. by Linkabit Co., San Diego, CA, Final Rep. Contract NAS-2-6722, Sept. 1972. \[5\] R. F. Rice, "Channel coding and data compression system considerations for efficient communication of planetary imaging data," Jet Propulsion Lab., Pasadena, CA, Tech. Memo. 33-695, June 1974. \[61 - , "Potential end-to-end imaging information rate advantages of various alternative communication systems," Jet Propulsion Lab., Pasadena, CA, Pub. 78-52, June 15, 1978. \[71 A. Hauptschein, "Practical, high performance concatenated coded spread spectrum channel for JTIDS," in Proc. Nat. Telecommun. Conf, 1977, pp. 35:4-1-4-8. \[81 K. Y. Liu and J. Lee, "An experimental study of the concatenated Reed-Solomon/Viterbi channel coding system performance and its impact on space communications," Jet Propulsion Lab., Pasadena, CA, Pub. 81-58, Aug. 15, 1981; also in Proc. Nat. Telecommun. Conf., 1981. \[9\] K. Y. Liu and K. T. Woo, "The effects of receiver tracking phase error on the performance of the concatenated Reed-Solomon, Viterbi channel coding system," in Proc. Nat. Telecommun. Conf., 1980, pp. 51.5.1- 51.5.5; also Jet Propulsion Lab., Pasadena, CA, Rep. 81-62. \[10\] W. W. Peterson and E. J. Weldon, Jr., Error Correcting Codes. Cambridge, MA: MIT Press, 1972. 

### PDF 第 6 页

The Haar transform set of functions is a complete set of ortho- normal rectangular basis functions. In this it is similar to the better known Walsh function set. The Haar functions were originally de- scribed in a paper by the Hungarian mathematician A. Haar in the year 1910 \[11, preceding the definition of Walsh functions by some 14 years. These types of function systems with rectangular basis functions are of great interest today due to the increasing usage of computers and digital logic in various equipment. Rectangular functions are much easier to define and use in these cases than are the traditional sin/cos basis set. The Haar basis functions are of special interest because they exhibit the unique characteristic of having both global and local function properties. In this correspondence we will discuss a new algorithm for imple- mentation of the fast Haar transform (FHT). In Section IV the 

### PDF 第 6 页

Manuscript received October 19, 1980; revised July 1, 1981. This work was supported by the Natural Sciences and Engineering Research Council of Canada under Grant A4427. The authors are with the Department of Systems Design, Faculty of En- gineering, University of Waterloo, Waterloo, Ont., Canada. 

