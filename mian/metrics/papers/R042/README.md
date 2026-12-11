# Subquadratic Space Complexity Binary Field Multiplier Using Double Polynomial Representation

[PDF](../../../references/POLY_GF/R042-2010.pdf) · SHA-256 47654e365bc2054d7ad3c67af503ed0f1a65866a1a5bccda0f017c211463456a

共 5 个表格区域、10 行、16 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R042-P010-F01 · PDF 第 10 页 · Table 1

TABLE 1

[原表](R042-P010-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 |
| --- | --- | --- | --- | --- |
| R042-P010-F01-R001 | TRANSACTIONS ON COMPUTERS, | VOL. 59, | NO. 12, | DECEMBER 2010 |

## R042-P010-F02 · PDF 第 10 页 · Table 2

TABLE 2

[原表](R042-P010-F02.png) · 提取方式 pdf_text

| 行号 | zm 1ð Þ The complexity of to Z, the ADPS (cf. Section 3.2). We polynomial in and that deg cð Þ is small | zm 2ð Þ the semireduction representation assume here has degree 0 in relatively to | z0ð Þ is thus related of r, and to cð Þ that Z is sparse as . We also assume r. Consequently, in |
| --- | --- | --- | --- |
| R042-P010-F02-R001 | the matrix M, the zi | are equal to 0 | or 1 and the matrix |
| R042-P010-F02-R002 | coefficients are equal | to 1, to cð Þ, | or to 0. Thus, for |

## R042-P011-F01 · PDF 第 11 页 · Table 3

TABLE 3

[原表](R042-P011-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R042-P011-F01-R001 | BAJARD ET AL.: SUBQUADRATIC SPACE COMPLEXITY BINARY FIELD MULTIPLIER USING DOUBLE POLYNOMIAL REPRESENTATION 1595 |
| R042-P011-F01-R002 | TABLE 3 |
| R042-P011-F01-R003 | Complexity Comparison of Multiplication in GFð2nÞ |
| R042-P011-F01-R004 | FH ¼ \[6\], where for binary n ¼ 2t, for ternary n ¼ 3t. |

## R042-P011-F02 · PDF 第 11 页 · Table 4

TABLE 4

[原表](R042-P011-F02.png) · 提取方式 pdf_text

| 行号 | 6.2.1 Asymptotic In this part, we asymptotic assumption order to construct a rm and r m=3, where implies that n p ﬃﬃﬃﬃﬃ | Complexity in n consider that ¼ m that simplifies DPS-FFT multiplier, n is the degree m2=3, and the | which is a the formulations. we must have of the field IF2n. best n are such | correct In n This that |
| --- | --- | --- | --- | --- |
| R042-P011-F02-R001 | m ﬃ 3n . In Table 3, | we give the | complexity for this | case |
| R042-P011-F02-R002 | (we suppose that | HWðZÞ 3 and deg | cð Þ 6 and | N 2, |

## R042-P012-F01 · PDF 第 12 页 · Table 5

TABLE 5

[原表](R042-P012-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 |
| --- | --- | --- | --- | --- |
| R042-P012-F01-R001 | 1596 | IEEE TRANSACTIONS ON COMPUTERS, VOL. 59, | NO. 12, | DECEMBER 2010 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—This paper deals with binary field multiplication. We use the bivariate representation of binary field called Double Polynomial System (DPS) presented in \[11\]. This concept generalizes the composite field representation to every finite field. As shown in \[11\], the main interest of DPS representation is that it enables to use Lagrange approach for multiplication, and in the best case, Fast Fourier Transform approach, which optimizes Lagrange approach. We use here a different strategy from \[11\] to perform reduction, and we also propose in this paper, some new approaches for constructing DPS. We focus on DPS, which provides a simpler and more efficient method for coefficient reduction. This enables us to avoid a multiplication required in the Montgomery reduction approach of \[11\], and thus to improve the complexity of the DPS multiplier. The resulting algorithm proposed in the present paper is subquadratic in space Oðn1:31Þ and logarithmic in time. The space complexity is 33 percent better than in \[11\] and 18 percent faster. It is asymptotically more efficient than the best known method \[6\] (specifiably more efficient than \[6\] when n  3;000). Furthermore, our proposal is available for every n and not only for n a power of two or three. 

### PDF 第 1 页

FFICIENT finite field arithmetic in IF2n is one of the challenges in implementing cryptographic cryptosys- tem like elliptic curve cryptography or cryptosystems based on DLP in finite fields. A binary field IF2n can be seen as the set of binary polynomials with degree <n. Multiplication and addition in IF2n are done modulo a degree n irreducible polynomial P. In order to get efficient reduction modulo P, NIST recommends \[3\], \[15\] to use P with trinomial (or pentano- mials if there are no irreducible trinomials of degree n) form. In this case, the architecture is dedicated to only one P, which is not fine for circuit makers. In this paper, the approach proposed is available for every P. There are two types of binary field multipliers. The first ones are called sequential multipliers, their hardware space complexity is OðnÞ, and their critical path have a delay of Oð1Þ or OðlogðnÞÞ (see, for example, \[24\], \[25\], a complete multiplication is done after n clock cycles using the same hardware, thus the time complexity is in OðnÞ or Oðn logðnÞÞ. The second kind of multipliers are the parallel multipliers, they are faster: their time complexity is OðlogðnÞÞ, but their space complexity is for the best one subquadratic Oðn1þÞ \[6\]. The approach proposed in this paper belongs to this second category, and is asymptotically better that the former ones found in the literature. 

### PDF 第 1 页

1.1 State of the Art on Parallel Multiplier In his PhD \[19\], Mastrovito expresses the finite field IF2n multiplication as a product of an n  n matrix by a vector. He gives an algorithm for constructing this n  n matrix, and shows that trinomials and pentanomials offer efficient implementations. This approach is used in many other works concerning multiplication in IF2n \[14\], \[13\]. This strategy is improved by Doche in \[4\]. He proposes to use redundant trinomials, when the field cannot be defined by an irreducible trinomial. Fan and Hasan \[6\] compute the product of two field elements using a matrix-vector product as proposed by Mastrovito. They propose to use a divide and conquer approach to perform efficiently this matrix-vector product. Their method is available for n such that n is a power of two or three. As the square operation appears in the addition formulas of two points of an elliptic curve,1 Massey and Omura \[18\] proposed to represent the field in a normal basis. In this case, the evaluation of the square is reduced to a cyclic shift, but the multiplication (in an arbitrary normal basis) can be very costly. In \[21\], Mullin et al. show that some normal bases can be optimal for the multiplication. But optimal normal bases do not exist for every field IF2n. For such a case, the best known method has been proposed by Fan and Hasan. In \[7\], they successfully adapt their method \[6\] initially proposed for polynomial representation to optimal normal basis. The Fan and Hasan’s divide and conquer approach \[6\], \[7\] provides a multiplier for n a power of two or three with Oðn1:58Þ gates for the space complexity and OðlogðnÞÞ in time. A new system of representation called the Double Polynomial System (DPS) is introduced in \[16\] and \[11\]. It is a variant of the polynomial representation inspired from the adapted bases for the modular arithmetic \[2\]. They 

### PDF 第 1 页

Manuscript received 14 Dec. 2008; revised 16 Oct. 2009; accepted 27 Jan. 2010; published online 10 June 2010. Recommended for acceptance by P. Montuschi. For information on obtaining reprints of this article, please send e-mail to: tc@computer.org, and reference IEEECS Log Number TC-2008-12-0615. Digital Object Identifier no. 10.1109/TC.2010.141. 1. The exact formula can be found, for example, in \[3\]. 

### PDF 第 10 页

#AND 0 52 1

### PDF 第 10 页

0 #XOR 2 5 丿 og3 一 丿 / 3 一 4 / 5 3 （ 2 / 3 ） + 1

### PDF 第 10 页

Fig. 2 Ternary FFT circuit.

### PDF 第 10 页

We now evaluate the complexity 0f this archltecture block

### PDF 第 10 页

产 ' ／ 3 ' / 3 and if Of

### PDF 第 10 页

（ + + 1 " = = ' 3 》 " is a power 同 同

### PDF 第 10 页

three, then we can use the mulfiplier 0f Fan and

### PDF 第 10 页

complexity (cf. TabIe 1 ） 0f these blocks is easily /

### PDF 第 10 页

polynomial 0 and has degree 0111 a. We also assume

### PDF 第 10 页

0 Com内以磊y ofFFT blocks. The FFT blocks are designed

### PDF 第 10 页

the matnx M, the are equal tO 0 or 1 and the matrix

### PDF 第 10 页

（ 31 ） and （ 32 ）

### PDF 第 10 页

corresponds t0 the parallel bmary tree of XOR, and

### PDF 第 10 页

We, finally, can deduce the complexity 0f the

### PDF 第 11 页

BAJARD ET AL 、 ： SUBQUADRATIC SPACE COMPLEXITY BINARY FIELD MULTIP 凵 ER USING DOUBLE POLYNOMIAL REPRESENTATION 1595

### PDF 第 11 页

6 2 OveraII Complexity 0 the MuItipIier multipher. But, the Fan-Hasan approach is available only

### PDF 第 11 页

We first the number 0f operatmg blocks. Their general and is avallable for all “

### PDF 第 11 页

corresponding complexity is denoted by 5 and their ln TabIe 5 we give for different field sizes, a correspond-

### PDF 第 11 页

time complexity is denoted by 刀 Thus, the complexity ing ADPS. We constructed such ADPS usmg the method 0f

### PDF 第 11 页

is given by: Section 4 2 These ADPSs admit an FFT multiplier. We dO

### PDF 第 11 页

Similarly, the critical path 0f this architecture the ln each field, a satisfies 丿 0 ） = 0

### PDF 第 11 页

delay 0f ln this table, we also give the correspondmg complexity

### PDF 第 11 页

With the preuous expression 0f the complexlty of FFT

### PDF 第 11 页

block and RedCoeff and 3 000 is to constant in We

### PDF 第 11 页

find the 0f the number of XOR could get better complexlty if we could the

### PDF 第 11 页

and where is the 0f the field This For a pracåcal use Of ADPS mulfiplicaåon, some addifional

### PDF 第 11 页

that 2 and the best such that operations could be llke conversion tO classical

### PDF 第 11 页

()e that HW(Z) 孓 3 and dega c(a) 孓 6 and N 孓 2 squaring, inversion, etC VVe present here several methods tO

### PDF 第 11 页

We also gwe TabIe 3 the complexity 0f the best known

### PDF 第 11 页

method, regardmg ace and time complexlty, t0 perform ．

### PDF 第 11 页

the smaller space complexity. We also give the complexity 0f e { 0 1 } TO compute 4 = 02 we use the well-known

### PDF 第 11 页

the complexlty of \[ 23 \] and \[1\], whlch also present subqua- the

### PDF 第 11 页

． have t0 reduction modulo 的 and

### PDF 第 11 页

The mulfiplier 0f Fan and Hasan has sp ace complexity

### PDF 第 11 页

Re quire: One ADPS (a r 0 m and one element Of

### PDF 第 11 页

#AND 0 52 （ 4m 一 3 ） / og3 ．

### PDF 第 11 页

#XOR （ 10m 一 7 5 一 26 / 3 " m 一 16 / 5m + 8 / 3 " + 12 / 5 sq 咽 ．

### PDF 第 12 页

corresponding complexity is equal t0 the ace Ensure: 05 （ X ） the representation 0f 0 in S.

### PDF 第 12 页

complexity 0f the reduction modulo ,L3m 一 c(a) plus the

### PDF 第 12 页

complexity of RedCoeff. for = “ 一 1 to 0 do

### PDF 第 12 页

c(a), and, at most m/ 2 additions Of coefficients Of

### PDF 第 12 页

space 0f (deg c(a))(2r 一 1 ） XOR gates and a cost

### PDF 第 12 页

during a computafion: let 05 and Vs be two elements

### PDF 第 12 页

expressed S, are they equal? 05 and could be two

### PDF 第 12 页

XOR for the space complexity and N(log2(HVV(Z)) +

### PDF 第 12 页

(N + 1 ） log2(degc(a) + 1 ） 7 in time. When dega c(a) and

### PDF 第 12 页

HVV(Z) are small, i.e., 0f order 0 （ 1), the complexity be basis extracted from ADPS S. ln this basis, each

### PDF 第 12 页

is O(rm) XOR and the tlme complexlty is equal to 0 （ 1 ） T element IF2n has a unique expression. Spec1fically, for

### PDF 第 12 页

ing standard polynomial expression 巛 天 ） and 0 （ 天 ）

### PDF 第 12 页

The complexity 0f this method is equal t0 “ calls 0f

### PDF 第 13 页

We have presented in this paper a new multiplication algorithm in the double polynomial system presented in \[11\]. We use a different approach for coefficient reduction. Specifically, using a sparse ADPS representation of r, the coefficient reduction becomes really simple and efficient. We avoid one multiplication used in the Montgomery strategy of \[11\]. We also give some method to construct ADPS which admits a sparse r. We give also algorithm for other operations: e.g., squaring, comparison, etc. We have presented an architecture for this algorithm using the Lagrange and FFT approach. The resulting architecture is better than the multiplier of \[11\] by 33 percent in space and 18 percent in time. ADPS offers an interesting alternative to other approaches (see Table 3), with a complexity close to best known methods without restriction on n. We compare our approach with the best known subquadratic multiplier for small field: the multiplier of Fan and Hasan \[6\]. We show that our multiplier is asymptoti- cally better than Fan and Hasan, and in practical uses, this is true when 243 < n  673. 

### PDF 第 13 页

\[1\] J.-C. Bajard, L. Imbert, and G.A. Jullien, “Parallel Montgomery Multiplication in GF(2k) Using Trinomial Residue Arithmetic,” Proc. IEEE Symp. Computer Arithmetic (ARITH ’05), pp. 164-171, 2005. \[2\] J.-C. Bajard, L. Imbert, and T. Plantard, “Modular Number Systems: Beyong the Mersenne Family,” Proc. Int’l Workshop Selected Areas in Cryptography (SAC ’04), pp. 159-169, 2005. \[3\] M. Brown, D. Hankerson, J. Lo´pez, and A. Menezes, “Software Implementation of the NIST Elliptic Curves over Prime Fields,” Topics in Cryptology—CT-RSA, pp. 250-265, Springer, 2001. \[4\] C. Doche, “Redundant Trinomials for Finite Fields of Character- istic 2,” Proc. Australasian Conf. Information Security and Privacy (ACISP ’05), pp. 122-133, 2005. \[5\] E. DeWin, A. Bosselaers, S. Vandenberghe, P. DeGersem, and J. Vandewalle, “A Fast Software Implementation for Arithmetic Operations in GF(2n),” Advances in Cryptology—Asiacrypt ’96, pp. 65-76, Springer, 1996. \[6\] H. Fan and A. Hasan, “A New Approach to Subquadratic Space Complexity Parallel Multipliers for Extended Binary Fields,” IEEE Trans. Computers, vol. 56, no. 2, pp. 224-233, Feb. 2007. \[7\] H. Fan and M.A. Hasan, “Subquadratic Computational Complex- ity Schemes for Extended Binary Field Multiplication Using Optimal Normal Bases,” IEEE Trans. Computers, vol. 56, no. 10, pp. 1435-1437, Oct. 2007. \[8\] S.T.J. Fenn, M. Benaissa, and D. Taylor, “GF(2m) Multiplication and Division Over the Dual Basis,” IEEE Trans. Computers, vol. 45, no. 3, pp. 319-327, Mar. 1996. \[9\] J. von zur Gathen and J. Gerhard, Modern Computer Algebra. Cambridge Univ. Press, 1999. \[10\] J. von zur Gathen and J. Gerhard, “Polynomial Factorization over IF2,” Math. Computation, vol. 71, no. 240, pp. 1677-1698, 2002. \[11\] P. Giorgi, C. Negre, and T. Plantard, “Subquadratic Binary Field Multiplier in Double Polynomial System,” Proc. Int’l Conf. Security and Cryptography (SECRYPT ’07), 2007. \[12\] J. Guajardjo and C. Paar, “Efficient Algorithms for Elliptic Curve Cryptosystems,” Advances in Cryptology—Crypto ’97, pp. 342-356, Springer, 1997. \[13\] J. Guajardo, T. Gneysu, S.S. Kumara, C. Paar, and J. Pelzl, “Efficient Hardware Implementation of Finite Fields with Appli- cations to Cryptography,” J. Acta Applicandae Mathematicae, vol. 93, nos. 1-3, pp. 75-118, Sept. 2006. \[14\] A. Halbutogullari and C.K. Koc, “Mastrovito Multiplier for General Irreducible Polynomials,” IEEE Trans. Computters, vol. 49, no. 5, pp. 503-518, May 2000. 

### PDF 第 13 页

\[15\] D. Hankerson, J. Lo´pez Hernandez, and A. Menezes, “Software Implementation of Elliptic Curve Cryptography over Binary Fields,” Proc. Int’l Workshop Cryptographic Hardware and Embedded Systems (CHES ’01), 2001. \[16\] J.-C. Bajard, C. Negre, and T. Plantard, “Double Polynomial Basis Representation for Binary Field Arithmetic,” Technical Report 5, Team DALI/Lab. ELIAUS, Univ. of Perpignan, July 2005. \[17\] J.-C. Bajard, L. Imbert, and C. Negre, “Arithmetic Operations in Finite Fields of Medium Prime Characteristic using Lagrange Representation,” IEEE Trans. Computers, vol. 55, no. 9, pp. 1167- 1177, Sept. 2006. \[18\] J.L. Massey and J.K. Omura, “Computational Method and Apparatus for Finite Field Arithmetic,” US Patent 4,587,627, May 1986. \[19\] E.D. Mastrovito, “VLSI Architectures for Computations in Galois Fields,” PhD thesis, Dept. of Electrical Eng., Linkoping Univ., 1991. \[20\] P.L. Montgomery, “Modular Multiplication without Trial Divi- sion,” Math. Computation, vol. 44, no. 170, pp. 519-521, Apr. 1985. \[21\] R.C. Mullin, I.M. Onyszchuk, S.A. Vanstone, and R.M. Wilson, “Optimal Normal Bases in GF(pn),” Discrete Applied Math., vol. 22, no. 2, pp. 149-161, 1989. \[22\] A. Schonhage, “Schnelle Multiplikation von Polynomen u¨ber Ko¨rpern der Charakteristik 2,” Acta Informatica, vol. 7, pp. 395-398, 1977. \[23\] B. Sunar, “A Generalized Method for Constructing Subquadratic Complexity GF(2k) Multipliers,” IEEE Trans. Computers, vol. 53, no. 9, pp. 1097-1105, Sept. 2004. \[24\] L.A. Tawalbeh, A.F. Tenca, S. Park, and C.K. Koc, “An Efficient Hardware Architecture of a Scalable Elliptic Curve Crypto- Processor over GF(2m),” Proc. SPIE Conf., pp. 216-226, Aug. 2005. \[25\] L.A. Tawalbeh and A.F. Tenca, “An Algorithm and Hardware Architecture for Integrated Modular Division and Multiplication in GF(p) and GF(2n),” Proc. IEEE Int’l Conf. Application-Specific Systems, Architectures and Processors (ASAP ’04), pp. 247-257, 2004. 

### PDF 第 13 页

Jean-Claude Bajard received the PhD degree in computer science from the Ecole Normale Supe´rieure de Lyon (ENS), France, in 1993. He is currently a professor at the Universite´ Paris 6, France, and a member of the LIP 6. He taught mathematics in high school from 1979 to 1990 and served as a research and teaching assistant at the ENS in 1993. From 1994 to 1999, he was an assistant professor at the Universite´ de Provence, Marseille, France. From 1999 to 2009, he was a professor at the University Montpellier 2, and was a member of the ARITH Team of the LIRMM. His research interests include computer arithmetic and cryptography. 

### PDF 第 13 页

Christophe Negre received the MS degree in mathematics and the PhD degree in computer science from the Universite´ Montpellier 2, France, in 2001 and 2004, respectively. Since September 2004 , he has been an assistant professor in the DALI Team at the Universite´ de Perpignan, France. His research interests include computer arithmetic and cryptography. 

### PDF 第 13 页

Thomas Plantard received the MS and PhD degrees in computer science from the Universite´ de Bordeaux in 2002 and the Universite´ Mon- tpellier 2, France, in 2005, respectively. Since September 2006, he has a postdoctoral position at the University of Wollongong, Australia. His research interests include cryptography and lattice theory. 

### PDF 第 13 页

BAJARD ET AL.: SUBQUADRATIC SPACE COMPLEXITY BINARY FIELD MULTIPLIER USING DOUBLE POLYNOMIAL REPRESENTATION 1597 

