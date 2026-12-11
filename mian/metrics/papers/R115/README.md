# Architecture for a low complexity rate-adaptive Reed-Solomon encoder

[PDF](../../../references/RS/R115-1995.pdf) · SHA-256 33bc02217f5528abf8a3e615ecb987b0238ef0da501e69a4d6f1043f8343f987

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

\[I41 G.S. Taylor, ”Compatible hardware for division and square root,” Proc.  Fifh IEEE Computer Arithmetic Symp., pp. 127-134. 1981.  \[ 151 G.S. Taylor, “Radix-I6 SRT dividers with overlapped quotient selection  stages,” Prac. Seventh IEEE Computer Arithmetic Symp., pp. 64-73,  1985.  \[I61 T.D. Tocher, ’Techniques of multiplication and division for automatic  binary computers.” Quarter 1. Mech. App. Math., vol. 2, pt. 3, pp. 364-  384,1958.  \[I71 T.E. Williams and M.A. Horowitz, “SRT division diagrams and their  usage in custom integrated circuit design for division:’ Stanford Univ.,  Technical Report CSL-TR-87-326,1986.  \[I81 T.E. Williams and M.A. Horowitz, “A zero-overhead self-timed 160-11s  54-b CMOS divider,” IEEE J. Solid-State Circuits, vol. 26, pp. 1,651-  1,661, 1991.  \[I91 D. Zuras and W. McAllister, “Balanced delay trees and combinatorial  division in VLSL” IEEE J. Solid-State Circuits, vol. 21, pp. 814-819.  1986.  

### PDF 第 1 页

A Reed-Solomon (RS) code is a multiple-error-correcting code. It  is also a maximum distance code: No code having the same block  length and code rate can have a larger minimum distance than an RS  code \[2\]. The multiple-error-correcting capability of RS codes has  been used in many practical applications. Examples of important  practical applications include magnetic and optical storage systems,  space and mobile communications, etc.  An (n, k) RS code with symbols from a finite field consists of k  data symbols and n - k parity symbols, and can correct a maximum of  

### PDF 第 1 页

In (l), yis a primitive nth root of unity in GF(2”’) and b is an integer  constant.  The calculation of the parity symbols requires multiplications in the  field GF(2’”). The complexity of an RS encoder depends mainly on the  associated multiplication circuitry. A parallel-type multiplier usually  requires O(m*) two-input AND gates and XOR gates; however, the  circuit complexity of a bit-serial multiplier is only O(m) \[3\], \[4\], \[5\].  Using Berlekamp’s bit serial multiplication algorithm an RS encoder  has been developed by Hsu et al. \[6\]. The encoder results in RS codes  with a fixed error correcting capability. A designer usually considers the  worst possible channel condition to determine this capability. However,  in many applications the channel remains in its worst state for only a  small fraction of the total time of use. Thus it is advantageous to have  an option to vary the number of redundant symbols.  In this article, we present a rate-adaptive RS encoder using a tri-  angular basis multiplication algorithm. The encoder can provide code  rates from unity to a minimum value determined by the associated  hardware circuitry. The encoder is of low circuit complexity and  suitable for VLSI implementation.  

### PDF 第 1 页

Manuscript received Feb. IO, 1993; revised Mar. 21. 1994.  M.A. Hasan is with the Department of Electrical and Computer Engineer-  

### PDF 第 2 页

The organization of this article is as follows. In Section 11, we  B. Multiplication in GF(2'")  consider &ngular basis and multiplication in GF(2'"). In Section 111,  PRoPosrrroN  u,  E GF(2m) and  be an  matrix with  a scheme for forming generator polynomials of RS codes is given and  a structure for a rate-adaptive RS encoder is presented. Finally, in  and  *Ow vectors U B 3  G B ,   "') e:-'. Then  is a  

### PDF 第 2 页

Again, the calculation of the Hankel matrix constants can be im-  'I'  BAS'S AND MULTIPL'CATIoN  plemented using an m stage LFSR initially loaded with L, since  IN GF(2")  

### PDF 第 2 页

over GF(2) so that GF(2'") = GF(2)\[x\]/f(x). Then GF(2") can be  viewed as a vector space of dimension m over GF(2) and any ordered  basis A = (A", AI, ..., A,I)  is a vector A over GF(2"') (or an m X m  matrix over GF(2) if each Ai is a column vector). B =AM is the vec-  tor of another basis B iff the basis transformation matrix M is an  

### PDF 第 2 页

k-1  with ho = 1 and hk =  

### PDF 第 2 页

where a satisfiesf(a) = 0. Then, field element representation with  respect to the corresponding triangular basis has the feature:  -  a', =  tj+z,..., ti+,)  with to = 1, tI = ... = tmI = 0, and  

### PDF 第 2 页

Given  and b,  the product uv can be computed using the follow-  ing steps which apply triangular basis and require O(m2) arithmetic  operations over the prime field GF(2).  

### PDF 第 2 页

EXAMPLE 1. Letf(x) be 1 + x' + x4, & = (I, 1, 1, 1) and a = (0, 1, 1,  1). Then ?is= (1,0, I, 0) which is the 0th row of the corresponding  Hankel matrix U. Using (6), L14 = 1, Us = 1, and C/a = 0. Then  = kB)'  = (1,0,0, 0)' and a back transformation using (4)  

### PDF 第 2 页

Note that 4  is required at Step 1 and a at Step 3. This feature  may reduce hardware cost in applications where several (say, s) mul-  tiplications are to be performed simultaneously with one factor com-  mon to all the multiplications; because s of each of Steps 3 and 4, but  only one of each of Steps 1 and 2 are to be implemented. Further-  more, at the output of Step 3 each product is available with respect to  B. If these s products are to be added to obtain a single result, the  addition operation can be performed with respect to B at Step 3 and  then the resultant sum can be transformed to the A basis coordinates  at Step 4. Consequently, the total number of Step 4 reduces from s to  1. This idea can be applied to develop area efficient architecture for  VLSI design of RS encoder.  C. Triangular and Dual Bases  

### PDF 第 2 页

The following theorem gives a condition under which the canonical  and its triangular bases are dual to each other. The concept of dual basis  has been efficiently used to obtain finite field multipliers \[3\].  

### PDF 第 2 页

THEOREM 1. Let A be the canonical basis, and B, its triangular basis  as defined above. Then A and B are dual bases iff m is even and  

### PDF 第 2 页

m T r ( 4  = O  means m iseven. Tr(2) =Tr(a) = OforO < I <  m - 2  gives hz+lm = 0 form < 2t c 2m-2, and h,  = b= 1 which lead to (7).  

### PDF 第 3 页

Examples of irreducible polynomials, for which the canonical and  itstriangularbasesaredual,are 1 +x+x4, 1 +x+x6, 1 + x + 1 + x 6   + g6, etc. To obtain a low complexity basis transformation circuitry,  if an irreducible trinomial is chosen then the type of trinomial which  results such canonical and triangular bases is 1 + x + 1.  This type of  irreducible trinomial does exist for certain m \[7\] and the correspond-  ing triangular basis is (a-l, a*’, aW3,  .. ., I).  

### PDF 第 3 页

A rate-adaptive RS encoder can be seen as a fixed-rate RS encoder  capable of changing generator polynomials to provide variable re-  dundancy in codewords. A structure for obtaining different generator  polynomials will be discussed in the next subsection. Here we con-  sider a fixed-rate RS encoder which supports pipeline and bit-serial  operations. Fig. 1 shows such an encoder using the triangular basis  multiplication algorithm. More on its structure, complexity, and  comparison can be found in \[I\]. As an informal description of how it  works, note that the data sequence (Do,  D,, ..., Dk-1) is shifted bit-  by-bit into the encoder circuit and simultanwusly into the communi-  cation channel with the switches SI and S2 at position P1. The in-  coming bit stream is first buffered into the m - 1 stage shift register  before a block of m bits is loaded into the LFSR. The loading opera-  tion corresponds to the formation of the 0th row of the Hankel matrix  in the multiplication algorithm. The other rows are generated by the  LFSR in the subsequent clock cycles. Module M, (0 S i S 2t - 1)  performs an inner product of two input vectors to implement Step 3  of the algorithm. As soon as the complete data sequence has entered  the encoder, both switches are placed at position P2. Over the next  2cm clock cycles, the parity check symbols are transmitted by shifting  the contents of the registers.  

### PDF 第 3 页

Denote r, E (0, 1, 2. ..., r )  and C(i, x) as the redundancy and  generator polynomial of the codeword @(i  = 0, 1, . . .). Let the en-  

### PDF 第 3 页

clock cycles and mn > T;+l- F;+l 2 w;+l. The value of w;+l depends on  how the encoder forms G(i + 1, x). The latter, in this article, is  

### PDF 第 3 页

For the sake of simplicity we take b = 1 and y= a in (I), where a is a  root  of  the  polynomial  defining  the  field.  Because  

### PDF 第 3 页

Equations (10) and (11) give a sequential scheme to obtain C(i + 1, x).  When Ai-;= I ,  the coefficients of G(Z + 1, x) are obtained using only the  coefficients of G(i, x). On the other hand, when Ari = -1, the coeffi-  cients of G(i + 1, x) are obtained using the next higher order coefficients  of both G(i + 1, x) and G(i, x). Whether Ari = 1 or -1, a maximum of  one finite field multiplication and one addition is involved in obtaining  a coefficient of G(i + 1, I).  

### PDF 第 3 页

A structure for obtaining C(i + I, x) is shown in Fig. 2. It is di-  vided into three main units-Root Generation Unit, Coefficient Up-  dating Unit, and Coefficient Waiting Unit which are briefly described  below.  

### PDF 第 4 页

If Ari = 0, the LFSR is not clocked. Also if Ari > 0 (respectively  Ari< 0) the LFSR is clocked at F,,, \[respectively m(r + 1) cycles  after F,+l\].  

### PDF 第 4 页

COEFFICIENT  UPDATING UNIT. Depending on the position of the  switch, this unit performs the multiplication and addition opera-  tions of (10) and (11) in bit-serial fashion. It consists of an adder  and one pipeline bit-serial triangular basis multiplier with a la-  rency of m clock cycles. The inputs to the multiplier are the ca-  nonical basis coordinates of the generator polynomial coefficients  and g y  generated by the Root Generation Unit.  

### PDF 第 4 页

coordinates of Cq - j ( i )  for j = 0, 1, . . ., ri and I = 0, 1.2, . . .. Regis-  

### PDF 第 4 页

ters &, RI, . . ., R, and the Coefficient Updating Unit form a unidi-  rectional ring. To obtain C(i + 1, x), the register contents are circu-  lated once along the ring in a bit-serial manner starting one clock  cycle after Fi+,. The circulation takes m(r + 1) clock cycles. The  new coefficients wait in this unit until a next update is required  (the earliest update can strut at Fi+* if Ari+l # 0), and prior to the  time instant Ti+' the outputs of Ro, RI, ..., R,-, are down loaded to  the buffers which hold the generator polynomial coefficients.  

### PDF 第 4 页

MODE 1. (Ari > 0) At the instant Fi+l, the switch is placed at position  P3 and the output of the Root Generation Unit is updated from  aq to a++"  = aq .a which is done in one clock cycle. From the  

### PDF 第 4 页

next cycle, the contents of the coefficient registers b,  RI, ..., R,  are shifted m(r+ 1) times to obtain G(i+l, x )  = (x+a';")C(i, x ) .   

### PDF 第 4 页

output of the Root Generation Unit is left unchanged.  MODE 2. (Ari = 0) The coefficient registers are not shifted and the  

### PDF 第 4 页

MODE 3.(Ari < 0) At the instant F,,,, the switch is placed at position  P4. From the next cycle, the contents of the coefficient registers  aresbiftedm(r+ 1)times toobtain G(i+l,x)=(x+a';)-'G(i,x).  

### PDF 第 4 页

Among the three modes, Mode 3 requires the maximum number of  clock cycles for its execution and determines wi+l which is  m ( r + l ) + l f o r z = O , l , . . .  .  

### PDF 第 4 页

Although only b i t m =   1 has been considered so far, the structure  can also be used for higher values of IArJ -,  in which case if Ar, is  greater (resp. less) than zero, then the structure of Fig. 2 operates in  Mode 1 (resp. Mode 3) for Ari times, and witl = (m(r + 1) + l)lArilmw  Because of the constraint from pipeline operation, the value of lAril,-  is, however, bounded as follows:  

### PDF 第 4 页

Given that the redundancy in a codeword does not need to be more  than r, (1 2) enables the encoder to addremove the required number  of redundant symbols without sacrificing its pipeline operation.  Instead of the structure presented bere, a straightforward approach  to obtain the coefficients of all possible generator polynomials'  would be to store them in a ROM and down load the appropriate  coefficients into the buffers holding the generator polynomial coeffi-  cients. This approach requires a total ROM size of about +mr2 bits.  

### PDF 第 4 页

On the other hand, the structure presented here mainly requires  m(r + 5) - 2 flip flops, m + 4(Wf- 2) two-input XOR gates, and m  two-input AND gates. Since m is usually less than 10 and the circuit  complexity of the proposed structure is only linearly proportional to  r, for applications where the value of r is even moderately large (say  IO), the use of the structure for the generator polynomial formation,  in conjunction with the fixed-rate RS encoder as shown in Fig. I,  would result in an area efficient rate-adaptive RS encoder.  

### PDF 第 4 页

In this article, a triangular basis has been considered. Transforma-  tions from a primal basis to its triangular basis and vise versa can be  implemented using shift registers. A class of irreducible polynomials  has been given, for which the canonical and its triangular bases are  dual. A structure for rate-adaptive RS encoding over GF(2'") is pre-  sented. The structure can be easily extended for RS codes with differ-  ent values of m and f. Also, if a different primitive polynomial is  chosen to define the field GF(2"), then the proposed structure can be  readily modified to incorporate this change without any pre-algebraic  manipulation. Moreover, the encoder is of low circuit complexity;  thus it is well suited for use in applications where silicon area is a  prime concem such as satellites and pocket size wireless terminals.  

### PDF 第 4 页

1. For a fixed pair of h and yin (I) there are r + I generator polynomials  

### PDF 第 5 页

M.A. Hasan and V.K. Bhargava, “A VU1 architecture for a low com-  plexity rate-adaptive Reed-Solomon encoder,” Proc. 16th Bienniul  Symp. Communications, Kingston, Ontario, pp. 331-334, May 1992.  R. Lid1 and H. Niederreiter, Introduction to Finite Fields and Their  Applications. Cambridge: Cambridge Univ. Press, 1986.  E.R. Berlekamp, “Bit-serial Reed-Solomon encoder,” IEEE Trans.  Information Theory, vol. 28. pp, 869-874, Nov. 1982.  M.Z. Wang and I.F. Blake, “Bit serial multiplication in finite fields.”  SlAM J. Disc. Math., vol. 3, pp. 140-148, Feb. 1990.  M.A. Hasan and V.K. Bhargava, “Division and bit-serial multiplication  over GF(q”),” IEEE Proc. Part E, vol. 139, pp. 230-236, May 1992.  1.3. Hsu, LS. Reed, T.K. Truong, K. Wang, C.S. Yeh, and L.J. Deutsch,  “The VLSI implementation of a Reed-Solomon encoder using Ber-  lekamp’s bit-serial multiplier algorithm,” IEEE Trans. Computers,  vol. 33, pp. 96911, Oct. 1984.  N. Zierler and J. Brilluart, ‘*On primitive trinomials (mod 2);’ Inform.  and Contr., vol. 13, pp. 541-554, 1968.  

### PDF 第 5 页

Manuscript received July 31, 1992; revised Nov. 20, 1994.  E. Dekker is with the Faculty of Applied Physics, Technical University  of Delft, Lorentzweg 1.2628 CY Delft, The Netherlands.  L. Dekker is with the Faculty of Technical Mathemtics and Compuer Sci-  ence, Technical University of Delft, Mekelweg 4, 2628 CD Delft, The Nether-  1and.S.  IEEECS Log Number C95058.  

