# VLSI array architecture for Reed-Solomon decoding

[PDF](../../../references/RS/R112-1991.pdf) · SHA-256 d1f14635888814aa6af08529e33261d4ec17fc62302f6c00f36675ba27233deb

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

B. Arambepola * and S .  Choomchuay **  ** Department of Electrical Engineering  Imperial College of Science, Technology and Medicine  Exhibition Road, London SW7 2BT England.  * GEC-Marconi Research Centre  West Hanningfield Road, Great Baddow  Chelmsford, Essex CM2 8HN, England.  

### PDF 第 1 页

Reed-Solomon code'is the most popular algebraic block  code \[ 13 for correcting random or burst errors introduced by  noisy communication channels. This is a non-binary multiple-  error correcting BCH code with the symbols and the error-  locator in the same field. It is customary to select the field as  GF\[2"\] since each symbol of the resulting code is an n-tuple  of binary bits.  RS(N,I) notation is used for a Reed-Solomon code of  block length N symbols containing I information symbols  and r=N - I redundant sytpbols. Such a code can correct any  patterns of up to t = rl2 errors.  Decoding a Reed-Solomon code is usually more  complicated than encoding. The decoding can be carried out in  the time or frequency domain. The latter involves the use of  the Fourier transform defined in a Galois field. Frequency  domain decoding is particularly attractive when the block  length is composite, since the transform can then be mapped  into low-order transforms using the prime factor algorithm.  Irrespective of whether the decoding is carried out in  time or frequency domain, the basic operations involved are  obtaining the syndromes from received data, deriving the  error locator polynomial and then correcting the errors in  received data. The most complex part of the decoder is  obtaining the error locator polynomial from the syndromes  and hence this problem is addressed in this paper.  

### PDF 第 1 页

The main operation of a Reed-solomon decoder is  solving the "key" equation to obtain the coefficients of the  error locator polynomial, roots of which define the error  locations. Systolic arrays have been developed for this  purpose \[2\],\[3\]. They have been based on the Euclidean  algorithm and the architecture proposed by Brent and Kung  141 for obtaining the Greatest Common Divisor of two  

### PDF 第 1 页

for r = 1,2.. . 2t, where 6(r) = 1 if Ar f 0 and 2L(r-l)S  r-1. Otherwise 6(r) = 0. A('), is the coefficient of xj of the  polynomial A(r)j(x).  

### PDF 第 1 页

The polynomial A(2t)(x) is the error locator. with Ao(x)  = Bo(x) = 1. Here Ar is the discrepancy computed at rth  iteration. To implement equation (1) directly, it is necessary to  multiply two polynomials by Ar and Ar-1. Furthermore, the  inverse of Ar is required to update the polynomials in the  iteration in which Ar is computed. To reduce the complexity,  we re-write the polynomial updating equation as (2), replacing  B(')(x) with the polynomial E(')(x) and increasing the state-  space to three variables by introducing the scalar $r).  

### PDF 第 2 页

The fully pipelined version of the architecture (figure 1)  consists of an array of 2t identical cells, one for each iteration  given by equation (2). The 2t syndrome inputs are  sequentidy clocked into the. array and the t coefficients of the  error locator polynomial are clocked out from the array in t  clock cycles.  To maximise the cell utilization efficiency and to  improve the throughput, the array is designed such that the t  coefficients of the error locator polynomial for data block (i)  immediately folfow those for block (i-l), i.e an e m  locator  polynomial is generated every t clock cycles. However, note  that there are 2t syndrome values for each data block. Hence,  it is  to enter the syndmnc over two pardel paths as  shown m figure 1. The syndromes S2t to St+i for the block  (i) axe entered into the may through port S2 in parallel with  syndromes St to Si for block (i -1) on port S1.  A 1-bit control signal is clocked through the array for  timing purposes. A bit value of "1" on the control wire  signifies the beginning of a new set of syndromes. This bit  also aligned with the First coefficient of the error locator  polynomial at the output. The separation of 1's in the control  path is t cycles.  Now the data organization in the array is described with  reference to Figures 1,2 and 3. The data input to the array are  the 2t syndromes, which are clocked in sequentially as  described earlier. The discrepancy Ar, is calculated in each  cell from a window of t syndromes. The positioning of this  window in the syndrome sequence is fixed for each cell in the  array, but shifted by ohe position from cell to cell. Hence the  position of the window slides over the syndrome sequence as  the syndromes flow from the left to the right of the array.  Obviously 2t syndromes can support only t complete sliding  windows. Since there are 2t cells in the array, we assume the  availability of 3t syndromes, with the t additional syndromes  are taken as zero. This is the reason for having the third  syndrome input port SO (figure 2). with its left array edge tied  

### PDF 第 2 页

The discrepancy Ar in cell rth is computed by  multiplying the syndromes in the path connected to SO with  the coefficient of A(')(x) and accumulating the result in t  cycles (Multiplier M1 and and adder A1 of figure 2. Also the  accumulator is pre-loaded with one syndrome from path Sl).  However, if not for the multiplexers MUX 0-2 in the paths  SO, S1 and S2, the results of multiplication will always be  zero. The multiplexers are switched for each syndrome shift-  register to receive a syndrome other than one from its own  path, when the control bit C is a "1". This occurs just once  every t clock cycles. At all other times the syndrome shift-  registers SREGO, SREGl and SREG2 are connected to their  own input ports SO, S1 and S2. Also note that the length of  the syndrome shift-registers is t+2, whilst that of the shift-  register delaying the control bit C is only t+Z. Hence the net  

### PDF 第 2 页

syndmmc vector in the three paths is shown in figure 3.  For error locator computation, there is no need to re-  cycle the syndromes in path SO back to S2. However, the  computations in the decoder which follows the array shown in  figure 1 may rely on the availability of 2t s ndrome values.  

### PDF 第 2 页

Hence t+Z multiply-accumulations are needed in every cell.  However, we know that the coefficient of xo is 1. Hence we  pre-load the accumulator with a value from syndrome from  path S1 and avoid one multiplication. Furthermore,we do not  store (or pass from cell to cell) the coefficient of xo of both  polynomials A(~)(x) and E(r)(x). Internally, the cell of figure  2 is designed to take these coefficients as unity. Also, the  polynomial A@)(,) and R(o)(x) are set to zero by tying the  carrcsponding ports in the left edge of the m y  to m  (figure  l), although the algorithm states these should be initialid to  1.  Since Ar computation in each cell takes t clock cycles  and since Ar is needed for updating the coefficients of  A(r)(x), a t cycle delay is introduced in the path of  The delay in path E(r)(x) is (t+Z) to enable the multiplication  of E(r)(x) by x, in accordance with equation (2). The  Multiplier M2 and Adder A2 implements the Fist row of  matrix computation of equation (2) to obtain the updated  A@)(,).  The multiplexers MUX3 and MUX4 implement the  second row of equation (2a) and equation (2b), to obtain the  updated E(r)(x) and y(r). These multiplexers are switched  using the 1-bit signal 6@), which is generated by comparing  L, r and Ar. The comparison circuitry is very simple and  hence is not shown.  The data flow in the array is uni-directional. All the  algebra is performed in the Galois field GF\[2n\]. GF\[2nl  adders are simply XOR gates with no carry propagation. The  two Galois field multiplier of figure 2 can be designed either  using bit-parallel or bit-serial techniques, A bit-parallel  realization as been assumed in figure 2.  It should be noted that AI- has to be inverted. However,  with the algorithm organized as in equation (2), Ar-l is not  used for polynomial updating in the cell in which Ar is  computed. Hence we have t clock cycles (the period taken for  polynomial updating) to generate the inverse of Ar. It is  possible to include a slow bit-serial inversion unit in each cell  (this may be appropriate for some applications). The better  solution is to share a ROM (containing the Galois field  inverses) between cells in the array. For Galois field \[2"\]  arithmetic, a (2" x n)-bit ROM is needed. For a relatively long  code with n = 8, the ROM size is only (256 x 8) bits. In order  that cells share ROM, we must ensure that no two cells need  to access ROM in the same clock period. Hence we have  made the latency in each cell (r+Z) clock cycles. (The control  bit C is delayed by (t+l).) If the ROM access time matches up  with the delay in a multiplier then t cells can share a single  ROM. Since there are t clock cycles to generate the inverse of  Ar in each cell, the Ar inversion path can be pipelined to any  degree to prevent address/data-bus wiring delays affecting the  throughput.  

### PDF 第 3 页

The array of 2r identical cells discussed above and  shown in figure 1 provide an error locator polynomial of  degree r, every t clock cycles. This throughput is too high for  many applications. It is possible to use fewer than 2t physical  cells and make one physical cell carry out the logical functions  of several cells. For example, if the throughput required is  only half of that obtainable from a 2r-cell array, then a r cell  array can be used with the output of cell t connected to the  input of the fiist cell through a suitable multiplexing  arrangement. This is shown in figure 4. In the extreme case,  it is possible to use just one cell and make this perform the  function of all 2t cells by re-cycling output back to input.  Hence this architecture permits tradeoffs between hardware  complexity and throughput.  The value of t i n  each cell easily be made user-  programmable. Hence the same cell design can be used in a  variety of applications to correct different numbers of errors.  

### PDF 第 3 页

A systolic array architecture for solving the key  equation in Reed-Solqmon decoding has been developed.  The advantages and disadvantage of the proposed  architecture are illustrated below by comparing it with the  systolic array structure given in references \[2\] and \[3\].  The systolic array of references \[2\],\[3\] and the one  given here both have 2t cells. However, throughput of the  array in references \[2\],\[3\] is 2t clock cycles per error locator  polynomial. Since the architecture given here generates an  error locator polynomial every t clock cycles, it has the double  the throughput of the array in references 121 and \[3\].  The basic cell of the proposed architecture has only two  multipliers while that of references {2\] and \[3\] has four  multipliers.  

### PDF 第 3 页

The array structure described here needs an additional  component namely a (2" x n)-bit ROM, to be shared by t  cells. This is not a serious drawback, since for the typically  long code with n = 8, the ROM size is only 256x8.  The systolic array of references \[2\] and \[3\] also  generates the error evaluator polynomial. The array given here  produces only the error locator polynomial. The error  evaluator polynomial is the product modulo x2t of the error-  locator and syndrome polynomial. However. a frequency  domain Reed-Solomon decoder does not require the error  evaluator polynomial.  

### PDF 第 3 页

Blahut, R.E :"Theory andpractice of error control  coding", Addison-Wesley, 1983.  Shao, H.M, Troung, T.K, Deutsch, L.J. and Reed, I.S.:  "A VLSI design of a pipeline Reed-Solomon decoder",  IEEE Trans. compurers, Vol. C-34, No. 5, May 1985,  

### PDF 第 3 页

Shao, H.M. and Reed, I.S.: "On the VLSI design of a  pipeline Reed-Solomon decoder using systolic arrays".  IEEE Trans. computers, Vo1.37, No. 10. October 1988,  

### PDF 第 3 页

Massey, J.L.: "Shift -Register Synthesis and BCH  Decoding", IEEE Trans. Info. Theory, Vol. IT-15,  No. 1, January 1969, pp. 122-127.  

### PDF 第 4 页

D(t): t stage shift registex  AI&!:  finite field adders (XOR)  MI,MZ: finite field rnultiplidGF 2*)  To shared ROM  MUX:  2-input multiplexer.  F m   shared ROM  

### PDF 第 4 页

NOTE: The weftidents offlof the polynomials A('(x) and d v x )  are always unity. Hence these two welfidents are not loaded to the cell in figumi. pso.  zgrv?  generate these ?wu coefficients. For the calculations, every cell inplicitly takes these two wefficients as unity. The weffidents of  '(x)  x) are loaded into cell sequentidly wifh the coefficients of 2 first The output coeffidents are also generatedin the same order.  

### PDF 第 4 页

0.. . . .o  0.. . . .o  s2  s1  Figure 4: An array will approximately half the throughput as  figure 1. using only t cells and recycling the partial  results.  St+l * .  . . Szt  s i - * - *   St  so  e..  . . .AY  4 x 1   c:) Input to cell t+l.  s2  0 . .  . . .o  s1  Sl. . . . *st  

### PDF 第 4 页

Figure 3: Alignment of error locator polynomial and the  syndrome values of a data block, at several points  in the array.  

