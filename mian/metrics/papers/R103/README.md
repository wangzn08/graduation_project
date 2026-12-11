# Architecture for VLSI Design of Reed-Solomon Decoders

[PDF](../../../references/RS/R103-1984.pdf) · SHA-256 c596161676a002d4af2a99c583b64c07320fca65fb5ce92b5cedabbac6446f10

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

R ECENTLY Reed-Solomon (RS) codes have found many applications in space, spread spectrum, and data communications \[1\]-\[6\]. These codes can correct both random and burst errors over a communication channel. The complexity of RS encoders and decoders is proportional to the error-correcting capability of the code, the speed of the decoding, and the interleaving depth used \[5\]. For reliable communication there is a need to use RS codes with large error-correcting capability and large inter- leaving level \[1\]-\[6\]. Hence, one is especially interested in minimizing the complexity of RS encoders and decoders for communication applications. Toward this end, there is a considerable interest in VLSI (very large scale integration) RS encoders and decoders which have the potential advan- tages of significant savings in size, weight, and power consumption while at the same time providing higher re- liability over RS encoders and decoders implemented in discrete logic circuits. In \[7\] the author presented a symbol-slice logic structure for RS encoders which is suitable for VLSI implementation. In Section II of this paper, the known procedures of decoding RS codes are exploited and modified so as to obtain a repeti- tive and recursive decoding technique which is particularly suitable for VLSI implementation and pipeline processing. Based on this technique, the VLSI RS decoder architectures of two basic building blocks for VLSI RS decoder systems are shown in detail in Sections III-VI. The symbol-slice approach is also used in these chip architectures. Finally, in Section VII, the size and performance assessment of the proposed VLSI RS decoders are given. 

### PDF 第 1 页

Manuscript received March 9, 1982; revised December 1, 1982, and August 29, 1983. The author was with the Department of Electrical Engineering, National Taiwan University, Taipei, Taiwan, Republic of China. He is now with the Jet Propulsion Laboratory, California Institute of Technology, Pasadena, CA 91109. 

### PDF 第 1 页

An RS code has a codeword length N = - 1 symbols, where each symbol has J bits. Of the (2J-1) symbols there are (2J - 1 - 2E) information symbols and 2E check sym- bols, where E is the number of symbols an RS code is able to correct. If one treats (2J - 1 - 2E) information symbols as the coefficients of the polynomial 

### PDF 第 1 页

where k is a specified number, a is a primitive element of the Galois field GF (2'), and gj's are the coefficients of g(x) with gm = 1. The generator polynomial defined above does not have symmetrical coefficients, i.e., 

### PDF 第 2 页

where Yj is the njth error magnitude and Xj = aPj is the njth error location. Since f(x) is a multiple of g(x), by (4) 

### PDF 第 2 页

Hence, by (6) and (7), Si in (3) can be written as 

### PDF 第 2 页

where v c E and o-'s are elementary symmetric functions \[10\] of Xj. Since 

### PDF 第 2 页

Summing (11) from j = 1 to j = v and using (6) and (8), one has 

### PDF 第 2 页

to obtain the error pattern, where (N)-1 is the inverse of N. 5) Subtract the error pattern ej from the received code vector rj in the buffer memory to obtain the corrected codeword. Note that in steps 1, 4, and 5, the processing time is proportional to N x J, while in steps 2 and 3 the processing time is proportional to 2E x J and (N - 2E) X J, re- spectively. Hence, a nature partition for pipeline processing 

### PDF 第 3 页

Fig. 2. Timing chart for high-speed decoding of RS codes using pipeline and overlap processing. 

### PDF 第 3 页

is to divide the decoding system into three pipeline stages such that stage 1 is used to perform step 1, stage 2- is used to perform steps 2-4, and stage 3 is used to perform step 5. To obtain a uniform throughput of one decoded symbol per sym- bol clock cycle, each pipeline stage is required to complete its computations inN symbol clock cycles. The throughput of the system is of course determined by the slowest stage in the pipeline. The RS decoder architecture using the above pipeline decoding technique is shown in Fig. 1. The timing chart of the decoder is shown in Fig. 2. In Figs. 1 and 2, note that the first 2E input symbols of the inverse transform, which are SO, Si, *= *, S2-1, can be processed parallel to the Berlekamp/Massey LFSR synthesis. The remaining N - 2E input symbols of the inverse transform are obtained from the remaining transform. Each of these N - 2E input symbols is processed by the inverse transform circuit immediately after its generation. In stage 3, the buffer memory is read out symbol-by-symbol and "EXCLUSIVE-oR'ed" with the output of the inverse transform. A triple-buffered memory is required to store the three active codewords in the pipeline. 

### PDF 第 4 页

where Sn is the partial sum at the nth step with S-1 = 0 and SN- = Si. The recursive relationship shown in (15) together with the independent nature in the computation of Si for 

### PDF 第 4 页

i = 0, 1, 2, * * *, 2E - 1 suggested that a symbol-slice type of VLSI chip, each one consisting of a fixed portion of the syndrome generator, may be connected to the input sym- bol to form a complete syndrome generator system. As an example, we will design an 8-stage VLSI syndrome generator chip. The logic structure of this chip is shown in Fig. 3. The entire VLSI syndrome generator system for an E = 8 RS code using such chips is shown in Fig. 4. A detailed descrip- tion of the VLSI syndrome generator chip and the entire syndrome generator system is given as follows. In Fig. 3, the input RS symbol rj is fed to 8 stages in parallel. Each stage on the chip consists of the follow- ing circuits: 1) A finite field adder which is implemented by an EXCLUSIVE-OR gate \[8\]. 2) A J-bit shift register which is served as an accumulator. 3) A finite field multiplier \[8\]. 4) A feedback enable switch which is implemented by an AND gate. 5) An output data selection switch which is implemented by a two-to-one multiplexer. 6) A selectable multiplication constant a k+i+l which is stored in an on-chip read-only memory (ROM) table, where 

### PDF 第 4 页

i is the ith chip in the cascade and 1 is the Ith stage in that chip. The above circuits are used to implement the multiply-and- accumulate operation given in (15). The feedback enable switch in each stage is controlled by an external "Feedback Enable" signal. This signal is gener- ated by an external modulo (2J - 1) counter which is driven by the symbol clock (see Fig. 4). The "Feedback Enable" signal is false when the first RS symbol rN_ I enters each stage to clear the accumulator. The output selection multiplexer has two inputs; one is the J-bit shift register output (input A) and the other is the multi- plier output (input B). It will be shown in Section VI that the syndrome generator chip can also be used as an inverse trans- form chip. Consequently, the selection of inputs A or B de- pends on the operating mode of the chip. When the chip is used as a syndrome generator chip, the "Mux Select" is set to such a way that after the last received RS symbol ro has entered the system, the syndromes So to S15 are read out from the shift register outputs in parallel and stored into the syn- drome register. The output of the syndrome register is then fed to the Berlekamp/Massey LFSR synthesis circuit as well as to the inverse transform circuit. 

### PDF 第 4 页

Several sets of multiplication constants are stored in an on-chip ROM table. The selection of which set to be used by a particular chip is determined by the "Chip Selection" sig- nals. For example, in Fig. 4, the "Chip Selection" signals for chips 1 and 2 are set to equal "00" and "01", respectively, so that two different sets of constants, (a k, a ,Ok+7) and (ak+a. *. * k+lS) are used by chips 1 and 2, respectively. 

### PDF 第 5 页

The Berlekamp/Massey LFSR synthesis algorithm and its associated circuit were given in \[10\], \[11\], and \[13\]. The basic working principle of the LFSR synthesis is described as follows. A linear feedback shift register (LFSR) of length 1 operates by initially loading all its I registers with SO, S * * *, Si_I and then computing a new element SI based on its feedback con- nections -C1, -C2, * * *, -Cl as 

### PDF 第 5 页

Thus, a LFSR is completely specified by its length and con- nection polynomial. We shall use the notation \[C(D), 1\] in 

### PDF 第 5 页

\[13\] to denote a LFSR with length I and connection poly- nomial C(D). Now use the notation \[A(D)\]' for an arbitrary polynomial A(D) as \[13\] 

### PDF 第 5 页

Then we shall say that \[C(D), 1\] generates \[A(D)\]o if and only if when the LFSR is initially loaded with the I lowest order coefficients ofA(D), the remaining L - I + 1 coefficients of A(D) can be generated by the LFSR. Note that (16) is equiva- lent to that the coefficient of D' in C(D)S(D) is zero, where S(D) is defined as 

### PDF 第 5 页

Using the above fact, the register \[C(D), 1\] generates \[S(D)\]o if and only if 

### PDF 第 6 页

4n is the length of the LFSR and polynomial at the nth step given 1 

### PDF 第 6 页

be the actual coefficient general dn = Sn - Sn is the difference betN values and the value generated by increased by 1 and Cn(D) remains u a correction term is added to Cn(D) Cn+ I(D) will generate the correct proceeds until n = 2E - 1. At thi siied results ar1, or2, 

### PDF 第 6 页

Cn+i(D) and ln+1 are given by 

### PDF 第 6 页

where dn is given in (22) and dk, i 

### PDF 第 6 页

v'such that (20) is satisfied. The LFSIk synthesis circuit and algorithm \[101, \[ 1\], ng \[a(D), v\] ofthe smallest \[13\] are shown in Figs. 5 and 6, respectively. In Fig. 5, LFSR synthesis algorithm Register S contains \[S(D)\]g. Register B contains the cor- generates \[S(DY1\]n-, where rection term DnknCkn(D) given in (25). Register C contains 

### PDF 第 6 页

I Cn(D) is the connection the coefficients, C, l, Cn,2,.* ,of Cn(D). d* is the register which contains dk. The syndrome Si for 0 S i s 2E - 1 enters Register S in the LFSR one-by-one at each symbol Cn 2D2 + (21) clock time starting from So. It was shown in \[1 1\] that In+ > In if and only if In < n/2'and dn # 0. Thus, one canusen > 21n in\] also.generates \[S(D)\]go to see if kn and In need to be changed. Thus, when dn # 0 and hie coefficient ofD n is zero fln > 2in, the switch is put on the "ON" position to interchange ity called the next discrep- the quantity Cn+1(D), which is equal to Cn(D) in Register C added with the result of D n-knC (D) in Register B multiplied by -(dn/d*) generated from the feedback, with Cn(D). If Cn iSn-i (22) dn # 0 and n ; 2in, then the switch is put on the "OFF" 

### PDF 第 6 页

position so that Cn+f(D) becomes the sum of Cn(D) plus the - 1 are the known syn contents ofRegisterB multiplied by -(dn/d*). If dn = 0, the switch is put on the "OFF" position and the contents of Reg- isters B and C are not changed by the feedback signal dn. At 

### PDF 第 6 页

,e (2E - 1)th step; the de- shown in Fig. 7. The entire VLSI LFSR synthesis system for equal to the coefficients an E = 8 RS code using such chips is shown in Fig. 8. A ctively. detailed description of the VLSI LFSR synthesis chip and the :ermined by \[Cn(D), In\] and entire LFSR synthesis system is given as follows. kn K n. The integerln\] is In Fig. 7, Registers B, C, and S are corresponding to Reg- isters B, C, and S, respectively, in Fig. 5. The first stage of Register S in Fig. 5 is implemented by an external J-bit shift if In = In-I register. The switch in Fig. 5 is implemented by a two-to-one 

### PDF 第 6 页

if In > in-l. (24) multiplexer. In Fig. 7, there are four sets of input/output data lines for interchip coitmunication. The "Register B Output" and the "Register S Output" lines of a chip are normally connected to the "Register B Input" and the "Register S 

### PDF 第 6 页

if dn = 0 nected to the control circuit which outputs a field element, "0" or "1"' depending on the value of dn and n (see Figs. 6 *)\] if dn # 0 (26) and 8). Also in the first chip, the "Register S Input" lines are 

### PDF 第 7 页

The LFSR synthesis system is operated as follows. At the leading edge of the Register S shift clock, a new syndrome symbol. enters the external J-bit shift register, starting from SO. At the same time, the Register S in all chips are right-shi.fted one symbol position and the contents of the external J-bit shift register are shifted into the first stage of Register S in the first chip. The contents of Registers C and S are multiplied stage-by-stage and the results are siinimed by the adder tree to yield d,. d1 is then multiplied by the output of an externAl look-up table, which stores the - (d*j)-. The resulting dat? are broad- cast to the "-(d,/d*) Input" lines of all LFSR synthesis chips..- (dn/d*) is then multiplied by the contents of Rtegis- ter B and the results are added to the contents of Register C and then fed to the inputs of Register C. At the leading edge of the Registei C loading clock, new contents are loaded into the Registers B and C and, at the same time, the Register S shift clock also goes true to load in new syndrome. If d4 = 0, then - (dl/d*) = 0. Hence the.contents of Reg- ister C are not changed by the Register C loading clock. The 2: 1 MUX between two stages of the Register B is set to select the outputs of the previous Register B stage. The "Register B Input" lines are set to equal to the field elemrient "0"T Hence at the leading edge of, the Register C loading clock, the Register B in all chips are right-shifted by one sy'mbbl posi- tion with "0" entering the, first stage in the first chip. If dti # 0 and n ' 21, then the contents of Register C in- 

### PDF 第 7 页

puts are loaded into the Register C at the leading edge of the Register Cloading clock. The 2: 1 MUX between two stages of the Register B is set to select the outputs of the previous Rbgister C stage. The "Register B Input" lines are set to equal to the field element "1". Hence, at the leading edge of the aegister C loading, clock, the old Register C contents right- shifted by one symbol positioni are loaded into the Register P and, at the same time, a "1" is loaded into the first stage of Register B in the first chip. The values of dtn and n - I + 1 are stored into, thle Registers d* and 1, respectively, at the leading edge of the Register S shift clock. If dn # Oa0nd n < 21, then the contents of Register C in- puts are loaded into the Register C at the leading edge of the Register C loading clock. New contents of the Register B are determined in the same way as that given for the dn = 0 case. 

### PDF 第 7 页

where Ek+i =S-i- for 0 . i - 1 < 2E - 1. From Figs. 5 and 6, ohe can see that when the LFSR synthesis process is completed, Register C will contain the desired values 

### PDF 第 8 页

tain the syndromes, and the J-bit external shift register will contain S2E1, S2E-2,...SE-1E Thus, with -a slight modi- 

### PDF 第 8 页

shift clock will load S2E-1, S2E2,*, SE into the Register S. The outputs of Register S are multiplied by the outputs of Register C and the results are summed-by the adder tree to generate -Ek+j. The ad4r tree input data in the first chip are 

### PDF 第 8 页

to the external J-bit shift register and the inverse transform circuit simultaneously. The above operation continues until the last transform symbol Ek+N1I is generated. The n counter is allowed to count up from 2E toN - 1 after the LFSR synthesis process. When n = N - 1, all remaining transforms are generated. 

### PDF 第 10 页

part of ej and then multiply the results by \[(N)-fa(k)j\], which could be precomputed and stored in a ROM on the chip. From the- above discussions one can see that it is possible to use the syndrome generator chip given in Fig. 3 to compute 

### PDF 第 10 页

ej, except now the "Mux Select" is set to select the multiplier output to become ej when the last transform Ek-I has entered the system. This last multiplication is needed to carry out the second part of the ej computation. Also, in this case the ROM table on the chip stores both constants, ai and \[(N)-la (k-i)f, for j = 0, 1, 2, * *, (N - 1)/m, where m is the number of syndrome generator chips used in the system. As an example, we will use the 8-stage VLSI syndrome generator chip to design an inverse transform system for a 

### PDF 第 10 页

(31, 15) RS code where N = 31 and E = 8. This system is shown in Fig. 10. The operations of this system are very similar to that of the syndrome generator. The output of this system is fed into the error pattern register and then added with the stored code vector in the buffer register to obtain the corrected codeword. IfN is large, then the ROM table may be too big to put on the chip. In this case, one may wish to personalize the ROM table to fit the needs of each VLSI chip and not to use the chip select feature discussed in Section III. Another method is to use an on-chip RAM table to store the required constants for each chip. These constants are loaded in from off-chip through an I/O port. Another problem when N is large is the long connection line which is used to transfer Ek+i into each chip. To remedy this problem, other alternatives may be used. The first alter- native is to use the systoltic architecture for discrete Fourier transform \[14\] to implement the syndrome generator and the inverse transform circuit. Hence, again we only need to use two types of VLSI chips. This approach is applicable for moderate large N cases. The second alternative is to use the fast Fourier transform (FFT) over finite field \[15\], \[16\] to implement the syndrome generator and the inverse transform circuit. This technique requires the use of many types of VLSI chips. Also, none of these chips has a repetitive logic structure. Furthermore, this approach is only applicable for those cases which have a highly composite N. The third alternative is to use the Chien search \[17\] and the error magnitude computation method \[8\], \[13\] instead of the remaining transform generation and the inverse trans- form. Since the Chien search circuit also has a repetitive logic structure \[17\], one can use another building block chip, called the Chien search chip, to perform the Chien search. 

### PDF 第 11 页

FROM SYNDROME REG. AND REMAINING TRANSFORM GENERATOR,Ek + iFOR i = 0, 1, ---, 30 

### PDF 第 11 页

Fig. 10. Inverse transform system for a (31, 15) RS code with N = 31 and E = 8. 

### PDF 第 11 页

This chip consists of several recursive multiplication stages, an adder tree, and a ROM table for storing multi- plication constants. The error magnitude computation uses \[13\] 

### PDF 第 11 页

where ej is the error pattern, A(D) \[of(D)S(D)\]gE-1 is a polynomial of degree v - 1 which is generated during the LFSR synthesis process \[13\], and o-'(D) is the derivative of o(D). A(D) can be obtained using an extra set of LFSR synthesis chips in which only the upper logic is activated. The computation of A(a-1) and o&'(ca-J) can be accomplished using two sets of Chien search chips. ej can be obtained using two look-up tables for \[o-'(acz)\]-f and aCXl-k), respectively, and a multiplier which performs the required multiplications given in (31). In the third approach, the decoding system needs to per- form the LFSR synthesis, the Chien search, and the error magnitude-computation in stage 2 of the pipeline within N symbol cycles. Other pipeline stages are identical to that described in Section II. From the above discussions, one can 

### PDF 第 11 页

plus r log2 E 1 + 2 finite field adders within a symbol cycle. Hence, a bit-parallel implementation \[7\], \[19\], \[20\] is desired for the LFSR synthesis chip. Also, note that both the syndrome generation and the inverse transform have a delay of one finite field multiplier, one AND gate, and one finite field adder within a symbol clock cycle. Hence, a bit-serial implementation \[8\] is desired for the syndrome generation chip. 

### PDF 第 11 页

It is estimated that if a bit-serial and a bit parallel imple- mentation are used for the syndrome generator and the LFSR synthesis chips, respectively, then both chips use around 4000 MOS logic gates (- 12 000 transistors) for a (255, 223) RS code. The number of pins required are 24 and 64 pins for the syndrome generator and the LFSR synthesis chips, re- spectively. The throughput of the decoding system is around 4 Mbits/s. It is also estimated that it requires 8 VLSI decoder chips plus around 40 SSI, MSI, and memory chips to implement 

### PDF 第 11 页

a (31,15) RS decoder. For a (255,223) RS code, the above number becomes 40 VLSI decoder chips plus around 100 SSI, MSI, and memory chips. In both cases, the VLSI RS decoders require only around l/io of the chip count versus their counterparts implemented using SSI and MSI IC's. Because of the size as well as power advantages of a VLSI RS decoder system, the decoding speed can easily be in- creased by using a distributed processing scheme. In this scheme several decoders are operated in parallel at the same time and each decoder is operated in a pipeline fashion. 

### PDF 第 12 页

\[1\] R. F. Rice, "Channel coding and data compression system considerations for efficient, communication of planetary imaging data," Tech. Memo. 33-695, Jet Propulsion Laboratory, Pasadena, CA, June 1974. \[2\] A. Hauptschein, "Practical, high performance concatenated coded spread spectrum channel for JTIDS," in Proc. Nat. Telecommun. Conf., 1977, p. 35:4-1 to 4-8. \[3\] K. Y. Liu and J. Lee, "An experimental study of the concatenated Reed-Solomon/Viterbi channel coding system performance and its im- pact on space communications," in Proc. Nat. Telecommun. Conf., 1981. \[4\] K. Y. Liu and K. T. Woo, "The effects of receiver tracking phase error-on the performance of the concatenated Reed-Solomon Viterbi channel coding system," in Proc. Nat. Telecommun. Conf., 1980, pp. 51.5.1-51.5.5. \[5\] J. P. Odenwalder et al., "Hybrid coding system study," submitted to NASA Ames Research Center, Linkabit Co., San Diego, CA, Final Rep., Contract NAS-2-6722, Sept. 1972. \[6\] E. R. Berlekamp, "Technology of error-correcting codes," Proc. IEEE, vol. 68, May 1980, pp. 567-593. \[7\] K. Y. Liu, "Architecture for VLSI design of Reed-Solomon encoders," IEEE Trans. Comput., vol. C-31, pp. 170-175, Feb. 1982. \[8\] W. W. Peterson and E. J. Weldon, Jr., Error Correcting Codes. Cambridge, MA: MIT Press, 1972. \[9\] E. R. Berlekamp, "Bit-serial Reed-Solomon encoders," IEEE Trans. Inform. Theory, vol. IT-28, pp. 869-874, Nov. 1982. \[10\] , Algebraic Coding Theory. New York: McGraw-Hill, 1968. \[11\] J. L. Massey, "Shift-register synthesis and BCH decoding," IEEE Trans. Inform. Theory, vol. IT-15, pp. 122-127, Jan. 1969. \[12\] W. C. Gore, "Transmitting binary symbols with Reed-Solomon code," Johns Hopkins Univ., Baltimore, MD, EE Rep. 73-75, Apr. 1973. \[13\] R. G. Gallager, Information Theory andReliable Communication. New York: Wiley, 1968. \[14\] H. T. Kung and C. Leiserson, "Algorithms for VLSI processor arrays," Introduction to VLSI Systems, C. Mead and L. Conway, Eds. Reading, MA: Addison-Wesley, 1980. 

### PDF 第 12 页

\[15\] J. M. Pollard, "The fast Fourier transform in a finite field," Math. Comput., vol. 25, pp. 365-374, 1971. \[16\] A. Michelson, "A fast transform in some Galois fields and an application to decoding Reed-Solomon codes," in Proc. IEEE Int. Symp. Inform. Theory, 1976, p. 49. \[17\] R. T. Chien, "Cyclic decoding procedures for Bose-Chaudhuri- Hocquenghem codes," IEEE Trans. Inform. Theory, vol. IT-1, pp. 357-363, Oct. 1964. \[18\] D. Mandelbaum, "On decoding of Reed-Solomon codes," IEEE Trans. Inform. Theory, vol. IT-17, pp. 707-712, 1971. \[19\] T. C. Bartee and D. l. Schneider, "Computation with finite fields," Inform. Contr., vol. 6, pp. 79-98, Mar. 1963. \[20\] B. A. Laws, Jr. and C. K. Rushforth, "A cellular-array multiplier for GF(2')," IEEE Trans. Comput., vol. C-20, pp. 1573-1578, Dec. 1971. 

### PDF 第 12 页

Kuang Yung Liu (M'75-S'76-M'77) was born in Szechwan, China, on June 6, 1945. He received the B.S. degree in mechanical engineering from the Na- tional Taiwan University, Taipei, Taiwan, Republic of China, in 1966 and the M.S. and Ph.D. degrees in electrical engineering from University of Southern California, Los Angeles, in 1969 and i 01\1977, respectively. From 1969 to 1972 he was with the National Cash Register Co., Hawthorne, CA, where he was in- volved in computer system design. From 1972 to 1975 he was with the Varian Data Machines Co., Irvine, CA, where he participated in the design of several minicomputers systems. From 1977 to 1978 he was with the Space and Defense Division of TRW, Inc., Redondo Beach, CA, where he worked on satellite communication systems analysis and design. Since 1978 he has been with the Jet Propulsion Laboratory, California Institute of Technology, Pasadena, CA, where he is involved in space communication and radar signal processing systems analysis and design. From 1982 to 1983 he was a visiting associate professor with the Department of Electrical Engineering, the National Taiwan University, teaching courses on digital signal processing, phase-locked loops, spread spectrum communication systems, and radar signal design and processing. His research interests include digital signal processing, communication systems, computer systems, VLSI system design, and radar systems. 

