# AT2-optimal galois field multiplier for VLSI

[PDF](../../../references/POLY_GF/R036-1986.pdf) · SHA-256 ad574d5ed68180a9df02055442700585c441e832fb8acfb5e35b129a5d55b0eb

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

The most important practical case is p=2. Circuits and chips have been  

### PDF 第 2 页

Here we use the AT2-opti~al integer multipliers and dividers \[Prepa-  

### PDF 第 2 页

n). These two steps are described in sections 3 and 4. Before, we  

### PDF 第 2 页

and \[Knuth 81\]) - based on DFT - can be adapted to fast multiplication  

### PDF 第 2 页

they can be interpreted as elements of Zp\[X\]/x2k+l. For k a power of  

### PDF 第 3 页

DEFINITION:  An element ~ of a commutative ring with unity is a  T  principal T-th root of unity if  1. ~ $ 1  2. ~  : 1  and  T~I  3.  ~  ~Jq : 0 for l<q<T.  j:o  

### PDF 第 3 页

PROPOSITION: Let T be a positive power of 2, ~ a positive power of x~  

### PDF 第 3 页

For all these q, there is an i6{0,...,~-1}  such that TI2i+lq and  

### PDF 第 3 页

and  T-1  

### PDF 第 3 页

transform (with respect to ~) and its inverse exist in Zp\[X\]/(~T/2+l).  

### PDF 第 3 页

the ring Zl\[X\]/(xlk+xk+l).  In Zl\[X\] , the gcd of x3k-1 and its deriva-  2k  tive 3k x 3k-1 is 1 for k odd. Therefore x3k-1 and its divisor x  +xk+l  

### PDF 第 4 页

(~ is a root of the T-th cyclotomic polynomial) implies  T  TI3  = 1  and  ~ 1 modulo all pj(x).  

### PDF 第 4 页

the following algorithm (for T  a power of 3, k the smallest odd  k/T  multiple of T/3 not less than n/T, ~=x  and arithmetic modulo  2k  x  +xk+l).  

### PDF 第 4 页

transform (FFT) is due to Sch~nhage.) The arithmetic modulo x2k+xk+l  

### PDF 第 4 页

The parameter T can be any positive power of 3 (for p=2) or 2 (for p~2)  

### PDF 第 4 页

time 0(T) and chip aera 0(n2/T2). First we assume p to be a fixed  

### PDF 第 4 页

In VLSI the sequence ao,...,aT_ 1 and its Fourier transform ~o,...,~T_l  

### PDF 第 5 页

have been used in \[Preparata 83\] and \[Mehlhorn & Preparata 83\] for the  

### PDF 第 5 页

0(T). For binary integers, VLSi layouts for such multipliers with area  

### PDF 第 5 页

0(n2/T 2) can be found in \[Luk & Vuillemin 83\] and \[Lengauer & Mehlhorn  

### PDF 第 5 页

83\]. They are based on the divide-and-conquer  multiplication method  

### PDF 第 5 页

recursively by 3 single precision multiplications  and som~additions.  

### PDF 第 5 页

0(n) others and has thus an area ~(n2). We need to perform much better  

### PDF 第 5 页

(q(x)) -1=  ~  cjx j, p(x)(q(x)) -1 = ~  d.x j  and we compute the first  j=-n  j=n-1 ~  "  n terms c n,C_n_l,...,C_2n+ 1 and dn_l,...d  of these formal Laurent  n21  series. We "round" p(x)(q(x))-lto  s(x) =  ~ d.x j and obtain the remain-  j:o J  

### PDF 第 6 页

adapt the VLSI algorithms of \[Mehlhorn 84\] and \[Mehlhorn & Preparata  

### PDF 第 6 页

85\] for division of integers and reals. Both yield AT2-optimal algo-  

### PDF 第 6 页

C_n ,...,c_2n+ 1 of (q(x))-lcan be preprocessed, and together with the  

### PDF 第 6 页

ding the chip in two pieces A 1 and A 2 such that approximately half of  

### PDF 第 7 页

6. EXTENSIONS AND OPEN PROBLEMS  

### PDF 第 7 页

THEOREM 3:  Every GF\[p n) multiplier  needs AT 2 = ~(Cn log p)2), and for every  

### PDF 第 7 页

GF(p n) with pn~2m. Then a prime p and an irreducible polynomial q(x)  

### PDF 第 7 页

cation in time O(TI and area A = OIm2/T 2) on a single chip for any p  and n with pn~2m.  

### PDF 第 8 页

1. What are the parallel and VLSI complexities (T and AT 2 measures)  

### PDF 第 8 页

REMARK:  C GF(pn) x implies ~ pn-1  n-2  -1  = 1, and therefore ~P  = ~  . This yields  

### PDF 第 8 页

Abelson, H. and Andreae, P. (1980), Information transfer and area-  time tradeoffs for VLSI multiplication, Comm. ACM 23, No. 1, 20-22.  

### PDF 第 8 页

Aho, A.V., Hopcroft, J.E. and Ullman, J.D. (1974), "The Design and  Analysis of Computer Algorithms", Addison-Wesley, Reading, Mass.  

### PDF 第 8 页

Beame, P.W., Cook, S.A. and Hoover, H.J. (1984), Log Depth Circuits  for Division and Related Problems, 25th FOCS,(IEEE Symp.), 1-6.  

### PDF 第 8 页

Brent, R.P. and Kung, B.T. (1981), The chip complexity of binary arith-  metic, J. Assoc. Comput. Mach. 28, 521-534.  

### PDF 第 8 页

Kannan, R., Miller, R. and Rudolph, L. (1984), Sublinear Parallel  Algorithm for Computing the Greatest Common Divisor of Two  Integers, 25th FOCS, 7-11.  

### PDF 第 8 页

Karazuba, A. and Ofman, Y. (1962)~ Multiplication of multidigit numbers on  automata, Dokl. Akad. Nauk SSSR 145, 293-294.  

### PDF 第 8 页

Lengnauer, T. and Mehlhorn, K. (1983), VLSI complexity theory,  efficient VLSI algorithms and the HILL design system, in "The  International Professorship in Computer Science: Algorithmics  for VLSI" (Trullemans, Ed.), Academic Press, New York, in press.  

### PDF 第 9 页

Luk, W.K. and Vuillemin, J.E. (1983), "Recursive Implementation of  Optimal Time VLSI Integer Multipliers", VLSI 83, Trondheim, Norway  September.  

### PDF 第 9 页

MacWilliams, F.J. and Sloane, N.J.A. (1978), "The Theory of Error-  Correcting Codes", North-Holland, Amsterdam.  

### PDF 第 9 页

Mehlhorn, K. (1984), AT2-optimal VLSI Integer Division and Integer  Square Rooting, Integration 2, 163-167.  

### PDF 第 9 页

Mehlhorn, K. and Preparata, F.P. (1983), Area-Time Optimal VLSI Inte-  ger Multiplier with Minimum Computation Time, Information and  Control 58, 137-156.  

### PDF 第 9 页

Mehlhorn, K. and Pre~arata, F.P. (1985), Area-Time Optlmal D!vision  1+e  "  "  for T =  (log n)  ), TR05/1985, Sonderforschungsbericht, Univ. of  Saarbr~cken.  

### PDF 第 9 页

Preparata, F.P. (1983), An Area-Time Optimal Mesh-Connected Multiplier  of Large Integers, IEEE. Trans. Comput. C-32, No. 2, 194-198.  

### PDF 第 9 页

Preparata, F.P. and Vuillemin, J. (1981a), The Cube-Connected-Cycles:  A Versatile Network for Parallel Computation, Comm. ACM 24,  No. 5, 3OO-3O9.  

### PDF 第 9 页

Preparata, F.P. and Vuillemin, J. (1981b), Area-Time Optimal VLSI  Networks for Computing Integer Multiplication and Discrete  Fourier Transform, in "Proceedings, I.C.A.L.P., Haifa, Israel",  29-40.  

### PDF 第 9 页

Sch~nhage, A. and Strassen V., (1971), Schnelle Multiplikation gros-  ser Zahlen, Computing 7, 281-292.  

### PDF 第 9 页

Wang, C.C., Truong, T.K., Shao, H.M., Deutsch, L.J., Omura, J.K. and  Reed, I.S. (1985), VLSI Architectures for Computing Multiplica-  tions and Inverses in GF(2m)~ !EEE Transaction on Computers,  C-34, 709-717.  

