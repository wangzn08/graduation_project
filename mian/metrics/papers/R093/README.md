# A new fast Reed-Solomon decoding algorithm without Chien search

[PDF](../../../references/RS/R093-0.pdf) · SHA-256 e39c30d28dee335aa1ea83ba4e4428a09ce870b4fd134d62cdca806521b10f90

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

1.Compute ‘‘s-e’’  from received codewords.  2.Compute an error locator polynomial and an error evaluator  rr  olve for the roots of error locator polynomial which are the er-  ror locators.  4. Use error evaluation p o l y n d  to calculate error values and  com errors by adding error values to the erroneous symbols.  The error locator and evaluation polynomials are computed with  an amount d camputation roptional to the amount of redun-  dancy in a codeward. In a&it~oll, all the decoders use a Chien  search circuit to find error locations (111).  It is an objective of this paper to present a Reed-Solomon decod-  ing algorithm over finite fields with an infinite element so that the  Chien search is completely eliminated and thus reduce decode  time significantly. It is another objective ofthis algorithm that the  time spent on the decoding procedure is proportional to the ac-  tual corrected number of symbol errors in a received code-  word. In addition, since this algarithm is based on a new syn-  drome generation method 111. it also bypasses the traditional  power-sum syndrome generation.  The rest of this pa  is structured as follows. In section 1. we de-  fine extended fie1cEL all the notation used in this paper. ~n  sec-  tion 2, we introduce the key equation which will bypass the pow-  er-sum syndrome computation. In section 3. we present our first  decoding algarithm based on the extended fdds. In section 4. a  parallel version of the first decoding algaithm is presented. In  section 5. a demdiq algorithm which eliminates the (321ien search  is desuibed. In sect~on 6. a general decoding algorithm which in-  cludes erasures is presented. In section 7. we compare this new al-  gorithm with three.pqndar RS decoding algorithms. The canclu-  

### PDF 第 1 页

1. Extended Fields and Notation  We extend an arbitrary field F by adjoining one “infinite element”  boted by the  symbol-^. Let F* = F u IQ)}. then forevery x E F  define  

### PDF 第 1 页

(\[l\]) and Welch-Berlekamp algorithm (\[2\]):  

### PDF 第 1 页

Key equation: For a RS code with F(z) and ry d e f d  as in Section  1, there exist two polynomials W(y) and N(y) such that  y”r,P(y)W(y)  = N(y) for each unerased check location y. where  

### PDF 第 1 页

If the weight of r(x) 5 R12. then v(x) + r(x) is the decoded  codeword, output v(x) + r(x) and the decoding procedure is  

### PDF 第 1 页

t2 = (x2 - XI) 8 ((XI - xo) 8 (y2 - 4))) - tl I....  If 5 = 00, for some j. make switches 3 <--> xj+k and yj <-->  

### PDF 第 1 页

J J   replaced with Xjk and yj+k, tj * 00. If n0 such k exists, got0 4.  

### PDF 第 2 页

These are error values at comsponding locations zi’s. Make  corrections on these locations.  Note that f(xi)qm in Step 2 and (ziT(zi))(-’) in Step 6 can be pre-  calculated.  DISCUSSION  1. This decoding algorithm is aremaindex based procedure - it op  erates directly on the normalized remainders produced by a Reed-  SolutnonRe-enwder (RSR). One advantage ofthis method is that  a Reed-Solomon error correction system must have a Reed-So-  lamon encoder(RSE). and this is essentially the same circuit as a  RSR.  2. In the next section, we will reorganize steps 3 and 4 by using  parallel processors.  3. In step 4, for each of the 2e iterations (two for each symbol er-  ror), two and only two polynomials are refined and the dew of  W(z) and N(z) are at most e; while in the WB RS decoding dgo-  rithm \[61, four polynomials are needed for each iteration and the  degrees of these four polynomials could be as large as 2e.  HEURISTIC EXPLANATION OF THE DECODING PRO-  CEDURE A  The step 3 in the above algorithm will end up with either  Case A: to #QO. tl += ...., h-l f ~ ~ , o r   

### PDF 第 2 页

some integer M.  First, it is easy to show (by tedious induction) why, in step 4. we  always end up With two polynomials WM. NM and  

### PDF 第 2 页

(1) &g(NM)  deg(wM)  (2) WM is the polynomial of the least degree so that  (l/yj) W,(xi)  = NM(xi), for all i.  If i < M, (2) can be easily verified by direct substitution. For the  case i > M, we wiU work out two cases (M = 1 and M = 2) and  show that for all pairs x ~ + ~ .   Y,+~, k > 0, we always have  

### PDF 第 2 页

In other words, these x,+~, y,,  pairs are “don’t care pairs”. As  an immediate result from this fact, we can save a lot of computa-  tion time in step 4 and 5 ,  if the total number of symbol errors in a  codeword is small. We need a Lemma:  Lemmal.Foralla,c,dEFandb E Fu{=} ,b+O.If  

### PDF 第 2 页

1  -!-  = d then - (cd + a) =d.  b-c  b  proof:  case (i) d is zero:  Then b - c must be infinite. Since c is not infinite, b = infinite and  (l/b) (a + cd) = (l/w)(cd + a) = 0 = d.  case (ii) d is not zero:  Then b and hence b c  is not infinite, hence a = (b - c)d = bd - cd.  Therefore, (l/b)(cd + a) = d and this finishes the proof.  

### PDF 第 2 页

We now show that (2) is true when M = 1:  Calculate W1 and N1 as follows:  W . ~ = ~ , N . ~ = O . ~ = ~ ~ , W ~ = Y O , N ~ = ~ .   Therefore Wl(z) = z - xg + totl and Nl(z) = tl. Suppose b. tl are  

### PDF 第 2 页

not infinite butt;? is infinite. We show that the “don’t care” pair x2.  y2 satisfies W1 and N1; i.e.. (1/y2)(b tl + (x2 - xg)) = tl  

### PDF 第 2 页

- XO, b = y2. c = andd = tl. we get (l/b)(a +cd) = d. and hew  

### PDF 第 2 页

This shows that x2 and y2 are a “don’t c m   pair” for W1 and N1.  (l/YZ)(to tl + (x2 + xo>> = tl.  

### PDF 第 2 页

Now for the case when M = 2:  Suppose b. tl and t2 are not infinite. t3 = infinite. We show that  the “don’t care” pair x3 y3 satisfies W2. N2. i.e.,  

### PDF 第 2 页

($) tl  < (x3 xd,  calculate W2 and N2  follows:  tl(x3 - XI)) = tl t;? + (x3 XI)  

### PDF 第 2 页

Since x3 + XO. we always have (y3 - b) / (x3 - xg) E F. and thus  

### PDF 第 2 页

Hence this finishes the proof.  By using parallel processors. we can operate step 3 and step 4 si-  multaneously. We explore this idea in the next section:  

### PDF 第 3 页

4. DECODING PROCEDURE B  1. Calculate the remainder polynomial r(x). If the weight of r(x) 5  R/2, then v(x) + r(x) is the decoded codeword; output v(x) + dx)  and the decoding procedure is finished.  2. calculate normalized syndrome: yi = (~(xJ  qm  R,)(-’?. i from  0 toR-1.  3. Decoding loop:  Initializatim: W-2(~)=0, W-~(Z)= 1. N.2(~)=1, N.1(~)4, K&)=l.  Fori = O t o  i = R - 1, Ti = Yjo for Somej, where Yjo # =. If no  such j exists, go to 4. Yjo = * (disabled), d(i) = j,.  Do the following in parallel:  for each j. Yj # =, *; Yj = (Xj - X,)/(Yj - Ti)  Do the following in parallel:  kk:J  ~  p - 2 ( ~ )  w i - l ( z j  pi:\]  

### PDF 第 3 页

K 2 ( 4  Ni-I (2)  where KJz) = z - &(i-l). if i > 0.  4. Use Chien w a d  to find roots of W(Z). Declare “unundecod-  able”, if ((# of roots of W(z)) # (i+l)/2).  5. compute error values:  For each k> R. if W(&) = 0.  vk = vk + N(&)/(f(ak) @W(&)).  6. & = & +vk, ifw(&) = 0.  Discussion:  1. This decoding algorithm has a unique structure. As soon as the  tap half chooses a 4. the bottom half (calculation of Wi and Ni)  

### PDF 第 3 页

2. Another usage of this special structute is that we can complete-  ly eliminate the bottom half in step 3 and need only to compute  the top half of step 3. For example, suppose R = 4, then after we  have computed al 4’s. we can calculate W(z) and N(z) as follows:  W(z) = btlt2t3 + (t2+ + @1)t3 + (toti + xo)X2 +  

### PDF 第 3 页

((b + k)t3 + btl ++)z + z2  (1)  N(z) = (tikt3 + xlt3 + tlxd + (ti+t3)~  (2)  These two functions can be computed with four Galois feld mul-  tipliers in two cycles. We also note that if there is one and only one  symbol e minthe codeword, thenb = t3 = x2= x3 = Oand (1)  and (2) reduce to (btl + xo)z + z2 and tlz. respectively. Therefore.  for tk one error case we have W(z) = (l)/z and N(z) = (2)/z.  3. Another crucial observation is that we can apply “error  trapping” at any time unit i in step 3. For example, suppcse in  step 3, w k n i =  2 wehave yl = y2= y3 = y4 andy5 +yl. Thedore,  in the next iteration. yj’s must have more infinities than ncm-infin-  ities (3 infinties and 1 non-infiite). A plying the erraf trapping  principle for inverse syndromes in step !, we know that dl the er-  ror locations must be at these xi’s where the corresponding  yi’s # =. Thus for this special example, step 3 can finish at i = 2.  

### PDF 第 3 页

5. DECODING PROCEDURE C (WITHOUT CHIEN  SEARCH)  1. Calculate the remainder polynomial r(x). If the weight ofr(x) S  Rf2. then v(x) + r(x) is the decoded codewor& output v(x) + r(x)  and thedecodingprocedure is-.  2. Calculate normalized syndrome: yi = ( ~ ( x J  3” R$-’?. i from  0 to R-1.  

### PDF 第 3 页

Exam le:  Considks the RS  of-lengt$63 wi$ ge-ator  polynomial  a x )  =(x - l)(x-a1)(x-aL)(x-a3)(x-a~(x-a’)  = (01)x6 + (3f)x5 + (32)x4 + (2f)X3 + (2b)x2 + (20)~  +28.  wkre a i s  a mot ofx6 + x + 1 in GF\[641. This code has distance  7 and thus can correct up to 3 symbol errors in one codeword.  Let the check positions be at locations ai, i is from 0 to R-1; i.e..  f(x) = (x-l)(x-a 1 2 3   )(x-a )(x-a )(x-a?(x-a5) and f‘(x) = (3f)x4 +  

### PDF 第 3 页

(2f)x2 + 20.  Let the all-zeros codeword be transmitted, and assume the re-  ceived codeword polynomial is ~ ( x )   = (1c)xX + (w)xlb +  3  5  4  (02)x . T k n  tk remaindex polynomial is R(x) = (0C)x + (13)x  + (29)~ + (2b)x + (2b)x + 21 and remainders ~ I E   R, = 21, RI =  2b, R2 = 2b. R3 = 29, % = 13 mdR5 = OC. The malized ~yn-  

### PDF 第 3 页

dromes are computed as follows: yo = &, f(a4 a?-’ = 17, y1=  (Rl f(al) a?-’ = 17. y2 = (R2 f(a2) a?-’= 01. y3 = (R3 f(a3) a?-  ’ = 07, y4 = (% f(a4) a?-’ = 3c, y5 = ( R 5  f(a5) a?-’ = Ob.  We next use apply step 3 to find the error locator polynomial W(z)  and the error evaluation polynomial N(z). The iterative steps ~ I E   summarized in Diagram 1 and the following table:  

### PDF 第 4 页

W(08) = W(0e) = W(l6) = 0. therefm. the error locations are at  08 = ao3,  Oe = alband 16 = au.  Error value at message position alb : N(&)/(f(Oe)W’(Oe)) = 09.  Error value at message position au : N(16)/(f(16)W’(16)) = IC.  Error value at message position am : N(08)/(f(08)W’(08)) = 02.  Discussion:  1.At i = 2 (Diagram 1). we chose T2 = Ofand D2 = 3; a better path  would be to choose T2 = 0 and D2 = 1 instead (Diagram 2). In this  situation, a simpler updating prooedure can be executed by using  the mor trapping algaithm (see 3. of the discussion after the de-  coding procedure B). A further simplification is to note that if i =  io for some io. Yj, -  (in step 3). then Yj, must be 0 for the next  iteration.  2. This ideal of sideste ping the Chien Search is very flexible in  terms d hardware impLentation. It can be p a r t i t i d  into par-  allel/&  work in several ways to be adapted to various hardwm  requimnents.  6. DECODING PROCEDURE D (WITH  ERASURES)  We now present a more general RS decoding algorithm which in-  cludes er8sufes.  m: number of messages erased.  c: numbex of checks erased.  1. Let R(x) be the remainder polynomial af the received codeword  V(X).  2. Calculate normalized syndromes for each unerased check p i -   tion yi = f (%) qm R, h(%). for each unerased check location %.  3. Decoding loop:  Mesage erasure loop:  Initialization: Wm_2(z)=0. Wmml(z)= 1. N_l(z)=O. KJz)=l. K,  (z)=z-q.0 Si S R -  l-c,whereziareunerasedcheckpitions.  

### PDF 第 4 页

5. correct error values:  For each k L R, if W(ak)=O, R, = R, + N(ak)/(f(ak) a’””h(ak)-  W’(ak)).  For each k L R, if h(ak)=O. & = Rk + N(ak)/(f(ak) ak”h‘(ak)-  W(&.  Discussion:  We can also update the value of W(z) and N(z) at each ak instead  of computing the coefficients of these polynomials (see decoding  

### PDF 第 4 页

procedurec).  7. Comparison of machine cycles for various decod-  ing algorithms  We assume that the decoderhasR ALUs and each ALU can per-  form one finite field multiplication (or division) and one finite  field addition To generate the syndromes, WB algorithm and our  algorithm takes only N+l cycles compared with N+R cycles for  Berlekamp or Euclidean method. To solve the wmtc8se key  equation, the WB algaithm takes 6*R cycles while out algorithm  or Euclidean algorithm takes d y  3*R cycles. By paying more  hardware. our  orithm can completely eliminate the Chien  

### PDF 第 4 页

8. Conclusion  A novel RS decoding algorithm based on finite fElds with an in-  finite element was presented. This new al orithm outperforms ex-  ;sting RS decoding dgdthms in the fofowing three ways corn-  bined: 1. it bypasses the power-=  syndrame computations 2. it  takes three machine c cles per check to solve the key equation 3.  it can eliminate the &n  s e d .  AS a res~lt.  this new algorithm  takes N+5R cycles to decode a RS0V.N-R) code ”pared  with  2N+7R cycles for the Euclidean algorithm and 2N+9R cycles for  the WB algorithm to decode the same code if R Galois field mul-  tiplicatiddivision units are used.  Acknowledgment  The author would like to thank Dr. Elwyn Berlekamp and Dr.  Lloyd Welch for their encouragement during the preparation of  this paper.  REFERENCES  \[I\] ReedJ.S. and G. Solomon “Polynomial Codes over Certain fite  fields”, J. SIAM, 8,300-304 (1%0).  \[2\] Peterson, W. W. “Error-Correcting Codes”. MIT Ress, Cambridge,  MA,1%1.  \[3\] Berlekamp, E. R. “Algebraic Coding Theory”. McGraw-Hill, New  York, chap. 7.1961.  \[4\] Sugiyama Y. etc. “A method for solving key equation for detection  

### PDF 第 4 页

151 $re. W. “Transmining B  Symbols wlth Reed-Solomon Codes”.  Report 73-5, The John H o p h T i v .  E.E. department, 1973.  \[a\] Welch, L. R. and Berlekamp, R. E.. “Error-Correction for Al-  gebraic Block Codes”. US patent No.4633470, issued Dec. 30,1986.  

