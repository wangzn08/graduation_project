# VLSI Reed Solomon Decoder Design

[PDF](../../../references/RS/R106-1986.pdf) · SHA-256 8f36856d5463995f2eeb8f240d5deaac1c02c06e899ba655c70c14cd9b76a277

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

A Reed Solomon code is a highly efficient error correcting code that NASA will use in future space communication missions. A VLSI implementation of the decoder is presented that accepts data rates of 8OMbits/second. A total of 7 chips are needed and operate with the symbol clock being the system clock for the chip set. Approximately 1.65 billion Galois Field opera- tions per second are achieved with this chip set. 

### PDF 第 1 页

A Reed Solomon (RS) code has been selected by both the European Space Agency (ESA) and NASA \[1\] as the outer code in a concatenated coding scheme. The Reed Solomon code is a (N,N-32) block code of 8-bit symbols capable of correcting up to 16 symbol errors: N assumes values less than or equal to 255. When N < 255, a shortened code is generated which is desirable for some applications. 

### PDF 第 1 页

Several VLSI implementations of the decoder have been presented in the literature. The first by Liu \[2\] required 40 VLSI chips with 100 support chips and operated at a 2.5 Mbit/second rate. Another VLSI implementation was suggested by Shao et. al. \[3\] with no performance data given. Both of these designs utilized systolic arrays. The design presented in this paper does not utilize systolic arrays but rather is a set of custom architectures for each module. More- over, the architecture is invariant for any RS code defined over GF(28). 

### PDF 第 1 页

The design presented in this paper achieves a data rate of 80 Mbits/second with 4 VLSI chips and 3 support chips. Note that the comparison between a custom design versus a systolic array design is 7 chips that operate at 80 Mbits/second compared to 140 chips operating at 2.5 Mbits/second. 

### PDF 第 1 页

For the code under consideration, q is 8 and t is 16. 

### PDF 第 1 页

where s is an offset and P is another primitive element of the field equal to a'. The second form is the form used by NASA and ESA; specifically p = a11 and s = 112. Symmetrical coefficients of G(x) are a consequence of an offset of 112 \[1\]. 

### PDF 第 1 页

Moreover, ±t is possible to allow the code to be described in a dual basis \[5\]. A dual basis is actually just another representation of the original field. If v is a q bit symbol in the original representation of the field, it can be represented by the vector v' in the dual basis. The relationship between v and v ' is art = Tv and v - Tlv' where T is a linear operator in the field. Any operator L in the original 

### PDF 第 2 页

The error location and error magnitude polyno- mials can be obtained by using Euclid's greatest common divisor algorithm \[6\], which is a recur- sive operation. The algorithm is described later. 

### PDF 第 2 页

a constant and x is a variable; the general multipler performs the operation xl.x2 on variables xl and x2. 

### PDF 第 2 页

Addition in the Galois Field is the bit- wise exclusive-or of the field elements. Multi- plication is more complex. It has been shown that multiplication by a constant in GF(28) can be performed by an array of exclusive-or gates \[7\]. Fig. 1 depicts the general structure used here to implement a constant multiplier. The register is 

### PDF 第 2 页

a storage element to contain the result of the multiplication. Cells in the array are XOR (which performs the exclusive-or operation) and ZERO (which pass data and perform no operation). Placement of XOR and ZERO cells define the con- stant that multiplies the variable data input to the array. Cells UP and DOWN perform the pull up and pull down operation normally found in CMOS domino logic design \[8\]. 

### PDF 第 2 页

where A'(x) is the first derivative of A(x) with respect to x. For more details and examples, the reader is referred to Clark and Cain \[6\]. 

### PDF 第 3 页

Message i: Syndrome Generator Message i-1: Eucid Multiply and Euclid Divide Message i-2: Polynomial Solver and Correction Message i-3: Data Output from Correction Module 

### PDF 第 3 页

Therefore, the latency of this system is 4. 

### PDF 第 3 页

The general operation can be described as follows: the received polynomial, R(x), is input from a fast serial to parallel module to both the FIFO for storage and to the syndrome calculator. The 32 syndromes are passed to the Euclid Divide/Multiply module which generates Q(x) and A(x). These polynomials are passed to Polynomial Solver. Polynomial Solver evaluates Q(x), A(x), and A'(x) at x = pi where i takes on the values (255, 254, . (255-N)) where 255-N is the amount that the code has been shortened. If p' is a root of A(x), then a signal Zero-Found is passed to the Error Correction Module. Both A'(x) and D(x) are evaluated for x = p' and these results are also presented to the Error Correc- tion Module. The Error Correction Module deter- mines the error magnitudes: if Zero Found is true for x = pi, then the magnitude for location -i mod(2q_1) is given by Eq. 6; otherwise there is no error at that location. Since the Polynomial Solver calculates both Q(x) and A'(x), Error Correction only has to divide these two values. Finally the error magnitudes are exclusive-ored with the original information symbols and output. 

### PDF 第 3 页

The calculation of the syndromes is given in Eq. 1. The calculation rip, (k's) is evaluated for all r. and each k in (0,1,2,...2t-1) and i in (0,1,2,...,n-l) (the number of input symbols in the message). A well known logic circuit for calculting syndrome Sk is shown in Fig. 3 \[6\]. The multiplier is a constant multiplier with the k+s constant P/ s. A CMOS version of this circuit is implemented here with a constant multiplier simi- lar to that shown in Fig. 1. With N input ri symbols, a total of N clock pulses are needed to calculate a syndrome. All 32 syndromes are cal- culated simultaneously with 32 circuits operating in parallel. 

### PDF 第 3 页

Since one of the design constraints placed on the syndrome generator is that the system clock be equal to the symbol clock, it is neces- sary to calculate 32 syndromes in N clock pulses. A common means to configure 32 circuits depicted in Fig. 3 is to first calculate 32 syndromes and then reconfigure the registers into a shift register and shift the syndromes out. However, this would require N + 32 clock pulses to calcu- late and shift out the syndromes, which is unacceptable. 

### PDF 第 3 页

Let the registers depicted in Fig. 3 be called Syndrome registers. Let another register be defined as part of the register stack be called Shift and serve as a shift regiser. With the system clock being the symbol clock, if the contents of Syndrome are transferred to Shift after N clock pulses (N input symbols), the contents of Shift can be shifted out while the next set of syndromes are being calculated. 

### PDF 第 3 页

The NASA specification requires that the decoder be capable of decoding dual basis RS code words. It is necessary to transform the dual basis code words into regular field code words; this is accomplished by operating on each received word by T' as defined above and can be implemented with an array of XOR and ZERO cells. An extra feature is added to the syndrome genera- tor to operate in both the regular field or the dual basis. An input signal DUAL is provided such that if DUAL is 1, then each input symbol is multiplied by T' (translation into regular field); if DUAL = 0, then the input symbols are not affected. Fig. 4 depicts this operation. 

### PDF 第 3 页

The Syndrome engine is implemented on a single 3 micron CMOS chip with 6900 microns on a side. There are approximately 20,000 transistors with only 5% of the area devoted to interconnect. With 32 additions and 32 multiplications occuring every 100 ns, the operation rate is 640 MOPS. 

### PDF 第 3 页

The Euclid divide/multiply module decom- poses the Syndrome polynomial into the error location polynomial A(x) and the error magnitude polynomial 0(x). The relationship between the three polynomials was given in Eq. 6. The algo- rithm used to get Q(x) and A(x) is the recursive application of the following 2 equations \[6\]: 

### PDF 第 4 页

The circuitry for Eq. 8, the Euclid Divide engine, consists of a linear array of 2t computa- tional cells and a special cell to calculate the quotients. Each computational cell consists of a general multiplier/adder, two 8 wide registers, and two 8 wide 2 to 1 multiplexers. A functional diagram of the hardware developed to perform these operations is shown in Fig. 5. This organization minimizes interconnect, and when implemented with the general multiplier, can calculate the Error Magnitude Polynomial very rapidly. 

### PDF 第 4 页

The circuitry for Eq. 9, the Euclid Multi- ply engines, consists of a linear array of t+l processors. Each processor consists of a general multiplier/adder, two 8 wide registers, and two 8 wide 2 to 1 multiplexers. This is the same circuitry used to implement the Euclid Divide Circuit. It is, however, connected differently. A functional diagram of this architecture is shown in Fig. 6. Note the similarities to the Euclid Divide Engine. 

### PDF 第 4 页

The Euclid Divide/Multiply engines will be implemented on a single 3 micron CMOS chip, with the Euclid divide engine roughly twice as big as the Euclid Multiply engine. Even though there are approximately 70,000 transistors in the device, it is only about 7400 microns on a side. The extraordinary density is achievable because: 1) The general multiplier can be drawn exceed- ingly dense when domino logic design methodolo- gies \[8\] are employed, and 2) The given architec- ture is highly regular and requires virtually no interconnect. These two characteristics make it ideal for VLSI implementation. 

### PDF 第 4 页

The version implemented for NASA finds the Location and Magnitude polynomials in less than 228 clock cycles. A more aggressive design using the same architecture could require half of this number of clock cycles. 

### PDF 第 4 页

Polynomial Solver evaluates three polyno- mials simultaneously: the error location polyno- mial A(x), error magnitude polynomial D(x), and the first derivative of the error location poly- nomial A'(x). The architecture of the Polynomial Solver consists of three register stacks as shown in Fig. 7. One stack, the A(x) stack, searches for the zeros of the error location polynomial. An adjacent register stack evaluates the deriva- tive of the error location polynomial. The A(x) register stack shares the same input bus as error location, but only loads the odd coefficients of the location polynomial. The third register stack receives the error magnitude polynomial from the Euclid module. The Q(x) register stack has a data path totally separate from the other two register stacks. 

### PDF 第 4 页

With N symbols in the received polynomial, there are N possible symbol errors. The zero's of the error location polynomial A(x) specify the location of the symbol errors as defined in Eq. 6 and restated here: If pi' is a zero of A(x) (i.e. A(fil) = 0), then the location of the error is in location -i mod(2q_1), i = 0, 1, ..., n-l. Find- ing the zero's of A(x) involves a search of the elements in the field. If the number of zero's of A(x) is equal to the degree of A(x), then the 

### PDF 第 5 页

For shortened codes and with the constraint that the system clock is equal to the symbol clock, searching through 255 elements cannot be permitted. However, for N < 255, there are possible error message locations N-1, N-2, .... 1, 0. To determine if an error occurred in one of the locations as above, field elements p255 254 255-N la 25 

### PDF 第 5 页

. . I 18 respectively must be evaluated in A(x). Any zero of A(x) for x = pi, i < 255-N, would correspond to a nonexistant message symbol. To evaluate A(x) for only N field elements and hence require only N clock pulses, it is neces- sary to search the field in the order defined above, which is done in the Polynomial Solver module. 

### PDF 第 5 页

The error magnitude and first derivative of the error location polynomials are evaluated at the same time and for the same field elements as the error location polynomial. The correction module is interested in the evaluation of D(x) and A'(x) only for those field elements where A(x) - 0. Even though it is not necessary to evaluate D(x) and A'(x) at every field element, it does no harm. However, from a speed of opera- tion point of view, there is a great advantage in parallel evaluation of all polynomials for each field element. When A(x) = 0, the value of D(x) and A'(x) at the field element which forced A(x) to 0 has already been calculated. The error cor- rection module simply divides these two values as defined in Eq. 3. 

### PDF 第 5 页

In the register stack calculation of l(x) and A(x), there are 16 additions and 16 multipli- cations that occur at a 10 Mhz rate; in A'(x) there are 8 additions and 8 multiplications at the 10 Mhz rate. Therefore, the operation rate is 800 MOPS. 

### PDF 第 5 页

The inputs from Polynomial Solver are signals: Zero-found 1 bit Error magnitude evaluation 8 bits Derivative of error location 8 bits The essential calculation of this module is given in Eq. 7. Since all the data values to make this calculation are input from the polynomial solver, determing the error magnitude is straight for- ward. A ROM is inserted in the data path between the chips to provide the inverse of the deriva- tive of the error location polynomial. Then the division specified by Eq. 7 becomes a multiplica- tion and a general multiplier can be utilized to determine the error magnitude. 

### PDF 第 5 页

When Zero-found is true, the error magni- tude is calculated and stored in a Register file along with the location of the error. The regis- ter file is unchanged when Zero-found is false. Since a maximum of 16 errors can be corrected, the register file needs to be 16 registers deep, each register containing the location and magni- tude of the error. The number of errors is counted and an uncorrectable error condition is noted. 

### PDF 第 5 页

A decoder has been presented that corrects up to 16 symbol errors for a Reed Solomon code at a 80 Mbit/second data rate. The output consists of the corrected information symbols and a status word. The status word, which is inserted in symbol location 31 (location of the first check symbol), contains the number of errors found and an uncorrectable error flag. If the message is uncorrectable, the information symbols are un- changed. The operation rate of the decoder chip set as a whole exceeds 1.65 BOPS 

### PDF 第 5 页

1. H. F. A. Reefs and A. R. Best, "Concatencated coding on a spacecraft-to-ground telemetry channel performance," Proc. ICC-81, 1981. 

### PDF 第 6 页

4. G. K. Maki, P. A. Owsley, K. B. Cameron, and J. C. Shovic, "A VLSI Reed Solomon Encoder: An Engineering Approach," IEEE Custom Inte- grated Circuit Conference, pp. 177-181, May 1986. 

### PDF 第 6 页

5. M. Perlman and J. Lee, "Reed - Solomon Encoders: Conventional vs Berlekamp Archi- tectures," JPL Publication 71-82, December 1982. 

### PDF 第 6 页

6. George C. Clark and J. Bibb Cain, "ERROR - CORRECTING CODING FOR DIGITAL COMMUNICATION," New York, NY, Plenum Press, 1981. 

### PDF 第 6 页

8. Neil Weste and Kamran Eshraghian, "PRINCIPLES OF CMOS VLSI DESIGN," Reading, MA, Addison- Wesley, 1985. 

