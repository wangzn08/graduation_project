# A systolic Reed-Solomon encoder

[PDF](../../../references/RS/R110-1991.pdf) · SHA-256 4f93c7387aa5e431f01e347e6c9cff8a7cefcb33791c05ef150eea542314babf

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Abstract -An architecture for a Reed-Solomon encoder is presented,  consisting of r + 1 systolic cells, where r is the redundancy of the code.  The systolic encoder has the following properties: It is systematic, it does  not contain any feedback or other global signals, its systolic cells are of  low complexity, and it is easily reconfigurable for variable redundancy  and changes in the choice of generator polynomial of the code. The  encoding algorithm is based on the Cauchy representation of the genera-  tor matrix of the code. This architecture is suitable for very high-speed  applications, where global signals (such as the feedback line present in  the traditional RS encoder design), and the need for global synchroniza-  tion may pose restrictions on the achievable switching speed of the  encoder.  

### PDF 第 1 页

The usual implementation of an ( n ,  k )  Reed-Solomon (RS)  encoder consists of an r-stage feedback-shift register (FSR),  where r = n - k is the redundancy of the code \[l, Ch. 51, \[2, ch.  71. A diagram for such an encoder is shown in Fig. 1. The  quantities go, g , ;  . ., g, are the coefficients of the generator  polynomial g(x)= C:=oglx‘ of the code (we assume g, = 1).  The implementation shown in Fig. 1 is in wide use. It is  simple, and it meets the requirements for most applications.  However, in some very high speed applications, the presence of  a global feedback signal imposes constraints on the switching  speed of the encoder. The fact that the inputs to all r stages  depend on the feedback signal forces the r stages to be syn-  chronous, hence imposing the use of a global clock. The need to  distribute the global clock and the feedback signal to all stages  of the encoder might restrict the maximum switching speed  achievable in a practical implementation.  A systolic array is an array of computing cells with a regular  interconnection pattern in which every cell communicates only  with physically adjacent cells. In a systolic array, a given cell  needs only be synchronous with those cells it communicates  with. Hence, the clock that governs the systolic computation can  be propagated from cell to adjacent cell along with the data,  rather than being globally distributed. This clocking scheme  (which has also been termed hypersystolic \[4\]) allows for higher  switching speeds than those achievable in architectures with  global clocking.  In this correspondence, we present an architecture for a  systolic Reed-Solomon encoder that does not use any feedback  or other global signals. This architecture is suitable for very  high-speed applications, in the Gigabit/second-order of magni-  tude. An RS decoder architecture with similar systolic cell  structure has also been designed, implemented in hardware, and  run at data rates in excess of 820 Mbits/s, and will be the  subject of a forthcoming paper \[4\].  We begin with the usual RS definitions. Consider an RS code  C of length n = q - 1 and redundancy r < n over the finite field  

### PDF 第 1 页

where u ( x )  = Cf::u,x’.  This encoder is readily implementable  in a systolic array without global feedback signals. However, it  has the disadvantage of being nonsystematic, and of requiring k  (usually >> r )  systolic cells.  An alternative approach (suggested by P. Tong \[6\]) for the  elimination of the global feedback signal is to modify the FSR  encoder of Fig. 1, “pipelining” the feedback path so that the  feedback signal goes through one delay unit before it is fed back  to each shift register stage. This architecture is shown in Fig. 2.  While this is a feasible solution for the problem at hand, it  should be noted that the resulting encoded stream is interleaved  2 : 1. This is readily verified by observing that, after applying  some simple delay “sliding” transformations, the circuit in Fig. 2  is equivalent to a traditional encoder like the one shown in Fig.  1, but with each delay element doubled. Clearly, the output of  the pipelined encoder will be interleaved as long as the input is  interleaved. This interleaving may not be desirable in certain  applications, especially in those where latency delays are critical.  Also, the pipelined feedback architecture preserves a “back-  ward” path, which poses harder timing constraints than a purely  “feed-forward’’ architecture. The encoder described in this pa-  per is systematic, noninterleaved, and uses only “forward” data  paths. It is based on the special form of the systematic generator  matrix of an RS code, which is discussed in the following  section.  

### PDF 第 2 页

for some elements ao, a1;  * .,an- 1, vo, v1; * ., vn-l of F (the ai  must be distinct, and the vi nonzero) \[2, ch. IO\], \[3\].  In the case of the RS code C, we have  

### PDF 第 2 页

where Z is an identity matrix of order k, and A is a k x r  matrix. It follows from the results of \[3\] that the entries A,, of  A can be expressed in the form  

### PDF 第 2 页

Combining these equations with (1) and (2), we obtain, for C,  

### PDF 第 3 页

The proposed encoder will consist of  r Cauchy cells  C,,C,; . . , C r P l ,   each computing one of the check digits accord-  ing to (8). Cell C, computes wj. It contains the constants y j  and  d, stored in registers2 that can be either "hard-wired,'' or  initialized once at encoder setup time (before processing the  first codeword). C, also contains a register that holds the value  of xi = -  . The contents of this register are initialized to  xo = -a"-'  at the beginning of each code block, and are  multiplied by the constant a-' at every clock cycle. Let wj =  w j / d j .  C, computes wi during the first k clock cycles of a code  block. In every one of those cycles, Cj receives an input of the  form u f c j ,  computes uic, /(xi + y,), and adds the result to a  register where wj is accumulated. The basic structure of Cj is  shown in Fig. 3, and the way these cells are connected to form a  basic Cauchy encoder is shown in Fig. 4. (We assume that U, = 0  for k I i I n - 1, and that U ;  with i < 0 corresponds to message  digits of a previous block. Also, indices for the sequence of  constants {ci} are computed modulo n.)  Figs. 3 and 4, and the preceding discussion, show the basic  computing structure of the Cauchy encoder. We now address  some input/output issues, and show how the incoming message  stream U ;  is transformed into an outgoing encoded stream.  Computation ofuic,: The encoder contains an additional cell,  Cprer that generates the constants ci and premultiplies the input  stream ui by the stream c,, producing uici. The constants ci are  generated using a recursion described in Section IV.  Computation of wj: To obtain w,, we need to multiply the  computed w,! by dj. Since the computation of wj takes k clock  cycles out of the n cycles required to process a codeword, the  product w,!dj can be computed in the k + 1st cycle. We also note  that, by storing d1r1 instead of d,, we can compute wj = wj/d1T1  using the idle divider already present in the cell.  Generation of the Encoded Output Stream: To generate the  output stream, the encoder must reproduce the message stream  uO,ul;.  during the first k cycles of a code block, and  produce the check stream w0,wI;.  .,wr-  during the last r  cycles. This is achieved by running an "output stream" line  through the cells of the encoder. Each cell will propagate the  stream ui on its output line during the first k cycles of the  block, insert its computed check digit during the k + 1st cycle,  and propagate results from previous cells (delaying them by one  clock cycle) during the remaining r - 1 cycles. The circuitry for  

### PDF 第 3 页

the output stream is shown in Fig. 5. Switch S1 is in position A  for the first k cycles of a block, in position B during the k + 1st  cycle, and in position C for the remaining cycles. Let D,,, denote  the value at the output line of C,,O I j I r - 1, at the ith cycle  of a code block, 0 1 i 1  n - 1  (the cycle index i is counted  according to the local clock of C,). Also, define Or,, as the value  at the output line of Cpre at the ith cycle of a code block. Let  0,  =\[D,,,D,,, . . . D1,"-,\], 0 I j I  r. Then, we have  

### PDF 第 3 页

Cycle - 1:  Cycles 0 to k - 1:  

### PDF 第 3 页

Cycles k to n - 1:  

### PDF 第 3 页

initialize w,' = 0, x, = xo.  compute u,c, /(x, + y,), and accumulate  into w i , O i i i k - l .   compute w, = wi/d,-'; insert w, in out -  put stream.  propagate results from previous cells.  (Cycle n - 1 is the same as cycle - 1 of  the next block).  

### PDF 第 3 页

This computation is synchronized by propagating a binary timing  signal Ti through the cells. T, can be generated at the prepro-  cessing cell Cpre, so that  = 1 for 0 I i I k - 1, and Ti = 0 for  k I i I n - 1. This enables the Cauchy cells to recognize the  beginning, the k + 1st cycle, and the end of a code block. T, goes  through one delay unit at each Cauchy cell. The complete  Cauchy encoder is shown in Fig. 6.  The Cauchy encoder can be greatly simplified if the constants  ci and dj are set to 1. In this case, the resulting code is not the  original RS code, but a GRS code with the same error-correc-  tion capabilities. The simplified encoder does not require the  preprocessing cell Cpre, the circuitry for transforming wj into w,,  or a second set of data lines (since the streams ui and uici are  identical in this case).  Another interesting property of the Cauchy encoder is that it  is easily reconfigurable for variable redundancy: Any redun-  dancy r ' I  r can be accommodated by forcing the last r - r'  cells of the encoder to be in "message propagation" mode  (switch S 1  at position A) all the time, and by initializing the  values of the constants d j  and y j  in each cell according to  

### PDF 第 4 页

(4147) for the desired redundancy value. The set of roots of the  code is also easily reconfigured by changing the values of d j  and  yj, as well as the value of the integer U in the initial preprocess-  ing cell.  

### PDF 第 4 页

- ( n -  l-i)0  n  fffl-l-‘l ’  O < t < k - 1   f f i   

### PDF 第 4 页

It follows from (6) and (9) that  

### PDF 第 4 页

Starting with initial value cO, the sequence ci can be generated  using the recursion in (10). The value of c, + is obtained from ci  using one division, one full multiplication, one constant multipli-  cation, and two constant additions.  

### PDF 第 4 页

\[l\] E. R. Berlekamp, Algebraic Coding Theory. Laguna Hills, C A   Aegean Park Press, 1984.  \[2\] F. J. MacWilliams and N. J. A. Sloane, The Theory of Error-Cor-  recfing Codes. Amsterdam: North-Holland, 1977.  \[31 R. M. Roth and G. Seroussi, “On generator matrices of MDS  codes,” IEEE Trans. Inform. Theory, vol. IT-31, no. 6, pp. 826-830,  Nov. 1985.  

### PDF 第 4 页

\[4\] E. R. Berlekamp, G. Seroussi, and P. Tong, “Hypersystolic Reed-  Solomon decoder,” U.S. Patent 4 958 348, issued Sept. 1990.  \[5\] G. Seroussi, “Hypersystolic Reed-Solomon encoder,” US. Patent  4 835 775, issued May 1989.  \[6\] P. Tong, private communication.  

### PDF 第 4 页

It is well known (\[l\], Theorem 2.35), that every finite exten-  sion F,, of a finite field F has a normal basis over F. It is also  known that F,, has a self-complementary (in short, SC) basis  over F if and only if q(q - n )  is even \[2\]. Recently \[3\], it was  shown that F,, has a self-complementary normal (in short, SCN)  basis if and only if IZ is odd or n = 2 (mod4) and q is even.  In this correspondence, we present explicit formulas for sets  of p elements forming a SCN basis of F, over F; where p is the  characteristic of F. This result leads to a straightforward con-  

