# SUBQUADRATIC BINARY FIELD MULTIPLIER IN DOUBLE POLYNOMIAL SYSTEM

[PDF](../../../references/POLY_GF/R039-2007.pdf) · SHA-256 aff733a95249cb20c5b420140828bbbfa6ac843bad889be28b9227940b83af2a

共 5 个表格区域、34 行、37 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R039-P002-T01 · PDF 第 2 页 · Table 1

Table 1: Elements of F24 in B.

[原表](R039-P002-T01.png) · 提取方式 pdf_text

| 行号 | sion of | each element Table | in F24. 1: Elements of F24 | in B. |
| --- | --- | --- | --- | --- |
| R039-P002-T01-R001 | A(t) | 0 | t2 t3 +t2 | +t +1 t3 +t |
| R039-P002-T01-R002 |  | 0 | (t +1)Y 2 Y +1 | Y 2 +t +1 |
| R039-P002-T01-R003 | A(t) | 1 | t2 +1 t3 +t2 | +t t3 +t +1 |
| R039-P002-T01-R004 |  | 1 (t | +1)Y 2 +1 Y | Y 2 +t |
| R039-P002-T01-R005 |  | t Y | 2 +Y +1 Y +t | Y 2 |
| R039-P002-T01-R006 | A(t) | t +1 | t2 +t +1 t3 +t2 | +1 t3 |
| R039-P002-T01-R007 |  | t +1 | Y 2 +Y Y +t | +1 Y 2 +1 |

## R039-P003-T01 · PDF 第 3 页 · Table 2

Table 2: DPS multiplication trace.

[原表](R039-P003-T01.png) · 提取方式 pdf_text

| 行号 | Table 2: DPS Operations A B | multiplication Results tY 2 +tY (t +1)Y | trace. +t |
| --- | --- | --- | --- |
| R039-P003-T01-R001 | M | tY 2 +Y +t | +1 |
| R039-P003-T01-R002 | M′ | (1+t)Y 2 | +(1+t)Y +1 |

## R039-P007-T01 · PDF 第 7 页 · Table 3

Table 3: Complexity of multipliers modulo m1 and m2.

[原表](R039-P007-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R039-P007-T01-R001 | m1(t) and m2(t). |
| R039-P007-T01-R002 | Complexity of multipliers modulo m1 and m2. |
| R039-P007-T01-R003 | Mulm1 |
| R039-P007-T01-R004 | Space Time |
| R039-P007-T01-R005 | 3nlog3(6) 1 |
| R039-P007-T01-R006 | 72 nlog3(6) −9n−7/5 |
| R039-P007-T01-R007 | 3log3(n)+3 |
| R039-P007-T01-R008 | 5 |
| R039-P007-T01-R009 | Mulm2 |

## R039-P007-T02 · PDF 第 7 页 · Table 3

Table 3: Complexity of multipliers modulo m1 and m2.

[原表](R039-P007-T02.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R039-P007-T02-R001 | Table 3: Complexity of multipliers modulo m1 and m2. |
| R039-P007-T02-R002 | Mulm1 |
| R039-P007-T02-R003 | Space Time |
| R039-P007-T02-R004 | #AND 3nlog3(6) 1 |
| R039-P007-T02-R005 | 72 nlog3(6) −9n−7/5 |
| R039-P007-T02-R006 | #XOR 3log3(n)+3 |
| R039-P007-T02-R007 | 5 |
| R039-P007-T02-R008 | Mulm2 |
| R039-P007-T02-R009 | Space Time |
| R039-P007-T02-R010 | 1 |
| R039-P007-T02-R011 | #AND 2nlog3(6) 1 |
| R039-P007-T02-R012 | 36 −n/5+n−1 |
| R039-P007-T02-R013 | #XOR 15nlog3(6) 3log3(n) |

## R039-P008-T01 · PDF 第 8 页 · Table 4

Table 4: Complexity comparison.

[原表](R039-P008-T01.png) · 提取方式 pdf_text

| 行号 | Method # AND | Table 4: Space | Complexity comparison. Complexity # XOR | Time Complexity TA TX |
| --- | --- | --- | --- | --- |
| R039-P008-T01-R001 | This paper 14.5k1.31 | 69.6k1.31 −31k | +k0.5(8log3(k)+39) | 8 16log3(k)+20 |
| R039-P008-T01-R002 | FH∗binary k1.58 | 5.5k1.58 −5k | −0.5 | 1 2log2(k)+1 |
| R039-P008-T01-R003 | FH∗ternary k1.63 | 4.8k1.63 −4k | −0.8 | 1 3log3(k)+1 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract: We propose a new space efﬁcient operator to multiply elements lying in a binary ﬁeld F2k. Our approach is based on a novel system of representation called Double Polynomial System which set elements as a bivariate polynomials over F2. Thanks to this system of representation, we are able to use a Lagrange representation of the polynomials and then get a logarithmic time multiplier with a space complexity of O(k1.31) improving previous best known method. 

### PDF 第 1 页

Efﬁcient hardware implementation of ﬁnite ﬁeld arithmetic, and speciﬁcally of binary ﬁeld F2k, is often required in cryptography and in coding the- ory (Berlekamp, 1982). For example in elliptic curve cryptosystem (Koblitz, 1987; Miller, 1986), the main operation is the scalar multiplication on the curve, which necessitates thousands of multiplications and additions over a ﬁnite ﬁeld. Similarly, hundreds of multiplications over a binary ﬁeld are required for the Difﬁe-Hellman Key exchange protocol (Difﬁe and Hellman, 1976). Previously to this work, several architectures have already been proposed to efﬁciently implement the arithmetic in F2k. These architectures are mostly ded- icated to the multiplication since this operation is ex- tensively used and is often the most expensive. Each of them takes advantage of a special representation of the ﬁeld. In particular, one of them uses polynomial basis or shifted polynomial basis (Mastrovito, 1991; Fan and Dai, 2005) while another uses normal ba- sis (Gao, 1993; Hasan et al., 1993). The latter pro- viding a really efﬁcient squaring in the ﬁeld since in this basis the squaring is just a cyclic shift of the co- efﬁcients. In these representations the main approach to per- form the multiplication consists to express the oper- 

### PDF 第 1 页

ation as a matrix-vector product with binary entries. Parallel architectures are thus capable to perform this product within logarithmic time. However, these ar- chitectures still achieve a space complexity of k2. Ac- cording to the recent improvements proposed in (Fan and Hasan, 2007), one can still perform the matrix- vector product in logarithmic time but with a space complexity of k1.56 or k1.63. This has been made pos- sible thanks to structured matrices such as Toeplitz ones and a divide-and-conquer approach for the prod- ucts. In this paper we propose a new approach which reduces the exponent in the space complexity to 1.31 while keeping a logarithmic time complexity. First, we introduce a novel system of representation, the Double Polynomial System. In this representation, elements of F2k are polynomials in two variables A(t,Y) = ∑n−1 i=0 ai(t)Y i where ai(t) have degree strictly less than r. Therefore, as in classical polynomial represen- tation, the multiplication can be performed in two steps: a polynomial multiplication, and then a reduc- tion phase to reduce the degrees in Y and in t. The reduction in Y is simple due to the deﬁnition of DPS. The same is not true for the reduction in t. Here, we use a Montgomery-like reduction approach in order to perform this reduction with few polyno- mial multiplications, this enabling us to easily use 

### PDF 第 1 页

229 Giorgi P., Nègre C. and Plantard T. (2007). SUBQUADRATIC BINARY FIELD MULTIPLIER IN DOUBLE POLYNOMIAL SYSTEM. In Proceedings of the Second International Conference on Security and Cryptography, pages 229-236 DOI: 10.5220/0002126102290236 Copyright c ⃝SciTePress 

### PDF 第 2 页

the Fast Fourier Transform. Therefore, our multiplier fully beneﬁts from the FFT process which is highly parallelizable and provides a subquadratic space com- plexity. Hence, we propose a binary ﬁeld multiplier which has a delay of (16log3(k)+20)TX +8TA and a space complexity of O(k1.31), where TX and TA correspond respectively to the delay of one XOR gate and one AND gate. 

### PDF 第 2 页

Let us brieﬂy give the outline of the paper. We ﬁrst introduce the DPS representation for binary ﬁelds F2k (Section 2). We present the DPS multiplication in Section 3 and discuss the problem of ﬁnding a suit- able polynomial to achieve our Montgomery-like co- efﬁcient reduction in Section 4. Then, we present in Section 5 a modiﬁed version of our multiplica- tion introducing Lagrange basis. We recall in Sec- tion 6 some basic facts on the architecture design of a ternary FFT. We ﬁnally conclude this paper by a de- tailed explanation of the complete architecture for our DPS-Lagrange multiplier and its complexity analysis and comparison (Section 7). 

### PDF 第 2 页

In particular, we can verify that if we evaluate (t + 1)Y 2 +1 in γ, we get (t +1)γ2 +1 = (t +1)(t3 +t2 + t)2+1 = t2+1 mod P, as expected. One can also see that degY((t + 1)Y 2 + 1) = 2 < 3 = n and degt((t + 1)Y 2 +1) = 1 < 2 = r. ♦ 

### PDF 第 2 页

Remark 1. The DPS can be seen as a generalization of the polynomial representation of double extensions F2rn. Such extensions are usually constructed ﬁrst as F2r = F2\[t\]/(P(t)) and then as F2rn = F2r\[Y\]/(Y n −λ) with λ ∈F2r, see (Guajardjo and Paar, 1997). How- ever, this construction is not possible when the degree k of the ﬁeld F2k is prime. DPS provides an alternative for double extension in this situation. 

### PDF 第 2 页

Remark 2. As in classical polynomial representa- tion, the addition in DPS is just a parallel bitwise XOR on the coefﬁcients. 

### PDF 第 2 页

SECRYPT 2007 - International Conference on Security and Cryptography 

### PDF 第 3 页

It is clear from the DPS system and from the multi- plication modulo a binomial Y n −λ that C has coef- ﬁcients ci(t) with degree in t bounded by 2(r −2) + degt λ. Therefore, these coefﬁcients must be reduced to get the result of the multiplication expressed in the DPS representation. 

### PDF 第 3 页

A straightforward method for the reduction phase in t of Algorithm 1 is to perform an Euclidean division C = Q × M + R where degt R < r. This reduction is only valid if M(t,Y) is monic in t and satisﬁes 

### PDF 第 3 页

Input : A,B ∈B = (P,γ,n,r,λ) with E = Y n −λ Data : M such that M(γ) ≡0 mod P, a polynomial m ∈F2\[t\] and M′ = −M−1 mod (E,m) Output: R such that R(t,γ) = A(t,γ)B(t,γ)m−1 mod P begin 

### PDF 第 3 页

In order to avoid monicity attached to a divi- sion strategy, we adapt the Montgomery trick (Mont- gomery, 1985) to our DPS system. The idea is to re- place the Euclidean division by few multiplications and one exact division. This corresponds to annihi- lating the lower part of the ci(t) instead of the higher ones. This method is given in Algorithm 2 assuming a polynomial M(t,Y) satisfying M(t,γ) ≡0 mod P(t) is given. 

### PDF 第 3 页

By deﬁnition of M, we have M(t,γ) ≡0 mod P and consequently 

### PDF 第 3 页

We now need to prove that the division by m is ex- act. This is equivalent to prove the following equiva- lence C + Q × M mod E ≡0 mod m. By deﬁnition, we have Q = C × M′ mod E and M′ = −M−1 mod (E,m). We consider R′ = C + Q × M mod (E,m), then the following equivalences hold 

### PDF 第 4 页

Theorem 1. Let B = (P,γ,n,r,λ) a Double Poly- nomial System, M be a polynomial of B such that M(γ) ≡0 mod P and σ = degt(M). Let A,B be two elements expressed in the DPS B. If r and the poly- nomial m satisfy 

### PDF 第 4 页

r > σ+degt(λ) and degt(m) > degt(λ)+r (3) 

### PDF 第 4 页

Proof. From the Deﬁnition 1, the polynomial R be- longs to the DPS B = (P,γ,n,r,λ) if degY R < n and if degt(R) < r. The fact that degY R < n is easy to see since all the computation in the Algorithm 2 are done modulo E = Y n −λ. Hence, we have only to prove that degt R < r. Since by deﬁnition degt A,degt B < r we have the fol- lowing inequalities 

### PDF 第 4 页

According to our hypothesis in the equation (3), we have both 2r + degt λ −degt m < r and σ + degt m + degt λ −degt m < r. Hence, we get degt(R) < r as required. 

### PDF 第 4 页

The result of this section uses mathematical structures involving module over the polynomial ring F2\[t\] in order to prove existence of a suitable polynomial M. The remaining of the paper is independent from this section and readers who are not familiar with such mathematical structure can skip this section without misunderstanding. Our goal is to construct a polynomial M such that M(t,γ) ≡0 mod P and degt M is small. This polyno- mial belongs to the set 

### PDF 第 4 页

Each of the polynomials V(t,Y) deﬁned by the rows of Ωsatisfy V(t,γ) ≡0, and any F2\[t\]-linear combina- tion of these polynomials satisﬁes also this property. Therefore, one way to construct M consists to com- pute a minimal basis of M ′ and deﬁne M as the basis element with the smaller degree in t. The notion of minimality is related to the degree in t of the basis elements. According to polynomial matrix properties, one can ﬁnd a minimal basis of Ωby computing its ma- trix reduced form called the Popov form (Mulders and Storjohann, 2003). In particular, the properties of the Popov form (Villard, 1996, §1.2) tell us that there ex- ists a minimal basis (f1, f2,..., fn) of M ′ which sat- isﬁes the following degree properties: 

### PDF 第 4 页

If we set M = f1 then the degree in t of M is min- imal and satisﬁes the degree bound 

### PDF 第 4 页

Indeed, according to equations (4) and (5), we have n × degt M < ∑n i=1 degt fi and since det(Ω) = P(t) we get the announced bound. Beside the fact that the calculation of M is only needed once at the construction of the DPS rep- resentation, one would need to efﬁciently compute such polynomial. This can be achieve within a com- plexity of O(n3k2) binary operations with Algorithm WeakPopovForm of (Mulders and Storjohann, 2003) or with an asymptotic complexity of O(n3klogk) bi- nary operations with Algorithm ColumnReduction of (Giorgi et al., 2003). 

### PDF 第 4 页

SECRYPT 2007 - International Conference on Security and Cryptography 

### PDF 第 5 页

Let R a ring, and R \[Y\] the polynomial ring over R . The Lagrange representation of a polynomial of de- gree n −1 in R \[Y\] is given by its values at n dis- tinct points. For us, these n points will be the roots of a polynomial E = ∏n i=1(Y −αi) ∈R \[Y\]. From an arithmetic point of view, this is related to the Chinese Remainder Theorem which asserts that the following application is an isomorphism 

### PDF 第 5 页

Deﬁnition 2 (Lagrange representation). Let A ∈R \[Y\] with degA < n, and α1,...,αn be the n distinct roots of a polynomial E(Y). 

### PDF 第 5 页

Let us go back to the Algorithm 2 and see how to use Lagrange representation to perform polynomial arith- metic in each step. The ﬁrst two steps can be done in Lagrange representation modulo m1(t) such that E split modulo m1(t): 

### PDF 第 5 页

The third step must be done modulo a second polynomial m2(t), which also splits E = ∏n i=1(Y − α′ i) mod m2(t), since the division by m1 cannot be performed modulo the polynomial m1(t). We then need to represent the polynomials A and B in Algorithm 2 with both their Lagrange represen- tations modulo m1(t) and m2(t). 

### PDF 第 5 页

Input : A,A,B,B Data : M such that M(t,γ) ≡0 mod P, M′ such that M′ = −M−1 (mod E,m1). Output: R,R such that R ∈B and R(t,γ) = A(t,γ)B(t,γ)m−1 1 mod P(t) begin 

### PDF 第 5 页

The operations to compute Q and R are performed in Lagrange representation and then can be easily par- allelized. It consists of n independent multiplications in F2\[t\]/(m1(t)) and F2\[t\]/(m2(t)). The major drawback of this algorithm is the con- versions between Lagrange representations modulo m1 and m2. It is necessary to perform these opera- tions efﬁciently in order to get a multiplier yielding our announced space complexity. 

### PDF 第 5 页

In order to provide an efﬁcient implementation of conversions between Lagrange representations mod- ulo m1 and m2, we rely on the binomial form of E = Y n −λ. Indeed, if µ1 = α1 is a root of E mod- ulo m1 then all others roots can be written 

### PDF 第 5 页

α j = µ1ωi 1 mod m1 where ω1 is a n-th primitive root of unity in F2\[t\]/(m1). This property comes from the fact that (α j/µ1)n = 1 mod m1 and thus there exists an inte- ger i such that αj/µ1 = ωi 1 mod m1. This is still true 

### PDF 第 6 页

As a consequence, the conversion has a cost of two Discrete Fourier Transforms. This can be done efﬁciently by using FFT algorithm (Gathen and Ger- hard, 1999, §8.2). 

### PDF 第 6 页

6 ARCHITECTURE FOR FFT COMPUTATION 

### PDF 第 6 页

We present an architecture to perform the FFT calcu- lation of a polynomial A(Y) ∈R \[Y\] of degree n −1, keeping in mind our targeted Lagrange conversion algorithm. We consider the ring R = F2\[t\]/(m(t)) where m(t) = t2n/3+tn/3+1 and n = 3s. Note that the FFT process needs to be performed using the ternary method since the binary one is not feasible over char- acteristic 2 rings (Schonhage, 1977). Let us denote ω a primitive n-th root of unity mod- ulo m(t) and θ = ωn/3 a 3rd root of unity. The ternary FFT process is based on the following three-way split- ting of A 

### PDF 第 6 页

Let bA\[i\] = A(ωi) be the i-th coefﬁcient of DFTm(A,n,ω). Let us also denote by ˆA1\[i\], ˆA2\[i\] and ˆA3\[i\] the coefﬁcients of the DFT of order n/3 of re- spectively A1,A2 and A3. The following relations can be obtained by evalu- ating A = A1 +YA2 +Y 2A3 in ωi,ωi+n/3 and ωi+2n/3 

### PDF 第 6 页

This operation is frequently called the butterﬂy operation. It can be performed efﬁciently if we com- pute modulo m(t)(tn/3 + 1) = tn + 1 instead of m(t). Indeed, in this case ω = t and a multiplication a(t)× ωi modulo tn +1 is a simple cyclic shift. The butterﬂy circuit (Figure 1) is a consequence of this remark and the relations given in (8). In Figure 1, the ≫blocks refer to a simple shift operations by the given value and the L blocks refer to XOR operator. When no value is given, then shift operation is not performed. Within the FFT, the computations of ˆA1, ˆA2 and ˆA3 are done in the same way. These polynomials are split in three parts and butterﬂy operations are applied again. This process is done recursively until constant polynomial are reached. If we entirely develop this recursive process we obtain the schematized architecture in Figure 2. Let us now evaluate the complexity of this archi- tecture. It is composed of log3(n) stages where each stage consists of n/3 butterﬂy operations. Each of these butterﬂy operations requires 6n XOR gates, and has a delay of 2TX, where TX is the delay of one XOR gate. Consequently, this architecture has a space com- plexity of 

### PDF 第 6 页

S(FFTm(t)) = (2nlog3(n)+n) XOR (9) 

### PDF 第 6 页

D(FFTm(t)) = (2log3(n)+1)TX. (10) 

### PDF 第 6 页

SECRYPT 2007 - International Conference on Security and Cryptography 

### PDF 第 7 页

Figure 2: Ternary FFT circuit. 

### PDF 第 7 页

7 ARCHITECTURE AND COMPLEXITY 

### PDF 第 7 页

We now present a hardware architecture associated to Algorithm 3 in the special case where m1 = t2n +tn + 1 and m2 = t2n/3 +tn/3 +1. This choice enables us to use the FFT circuit presented in the previous section. The architecture of our binary ﬁeld multiplier is given in Figure 3. It is constituted of FFT blocks and multi- pliers modulo m1(t) and m2(t). 

### PDF 第 7 页

Table 3: Complexity of multipliers modulo m1 and m2. 

### PDF 第 7 页

Mulm1 Space Time #AND 3nlog3(6) 1 #XOR 72 

### PDF 第 7 页

Mulm2 Space Time #AND 1 2nlog3(6) 1 #XOR 36 15nlog3(6) −n/5+n−1 3log3(n) 

### PDF 第 7 页

These multipliers are referenced by blocks Mulm1 and Mulm2 in our architecture. Because of the special form of m1(t) and m2(t) we can use the multiplier of Fan and Hasan (Fan and Hasan, 2007) to perform this operation. Therefore, the complexity (cf. Table 3) of these blocks are easily deduced from (Fan and Hasan, 2007, Table 1). The FFT blocks are designed using the ternary method presented in previous section. Therefore, their complexity are those given in (9) and (10). The complexity of our multiplier can be evaluated with re- spect to the numbers of each blocks and their cor- responding space complexity denoted S, and time complexity denoted D. For the space complex- ity this gives 4nS(Mulm1)+5nS(Mulm2)+2S(FFTm1)+ 

### PDF 第 7 页

FFTm1 

### PDF 第 7 页

FFTm1 

### PDF 第 7 页

FFTm2 

### PDF 第 7 页

FFTm2 

### PDF 第 7 页

2S(FFTm2) + 2n2/3 XOR. Similarly, the critical path of this architecture gives the delay 4D(Mulm1) + 4D(Mulm2)+2D(FFTm1)+2D(FFTm2)+TX. Using these expressions, (9),(10) and Table 3, we can compute the complexity with respect to the num- ber of XOR and AND gates and their corresponding delay TX and TA. Let r be the degree in t of the coefﬁcients in the DPS representation then degt(m2) must satisfy degt(m2) ≥r. Therefore, this implies that k ≤r×n = 2n2/3 and thus leads to use n ≈ √ 

### PDF 第 7 页

k, where k is the degree of the ﬁeld F2k. Finally, we obtain the complexity of the DPS- Lagrange multiplier stated in Table 4. We also give in this table the complexity of the best known method, regarding space and time complexity, to perform bi- nary ﬁeld multiplication. One can remark that our ap- proach decrease the space complexity from k1.58 to k1.31, while it is slower by a factor roughly equals to 5.3. 

### PDF 第 8 页

Table 4: Complexity comparison. 

### PDF 第 8 页

Space Complexity Time Complexity Method # AND # XOR TA TX This paper 14.5k1.31 69.6k1.31 −31k +k0.5(8log3(k)+39) 8 16log3(k)+20 FH∗binary k1.58 5.5k1.58 −5k −0.5 1 2log2(k)+1 FH∗ternary k1.63 4.8k1.63 −4k −0.8 1 3log3(k)+1 

### PDF 第 8 页

FH∗= (Fan and Hasan, 2007); 

### PDF 第 8 页

In this paper we have presented a novel algorithm to perform multiplication in binary ﬁeld, using a Dou- ble Polynomial System of representation. This system enables the use of Fast Fourier Transform in the mul- tiplication according to Lagrange representation. The resulting multiplier still achieves a logarithmic time complexity, but asymptotically improves the space complexity from O(k1.58) to O(k1.31), Our method is a ﬁrst approach to reduce the space complexity of binary ﬁeld multiplier. In particular, some optimizations can be done to reduce the con- stant factors in the complexity. For example, a lot of multiplications by a constant are counted as full mul- tiplication in the current complexity evaluation. Furthermore, one can also reduce the exponent in the space complexity by replacing Fan and Hasan multipliers with a quasi-linear approach (e.g. Schön- hage’s technique (Schonhage, 1977)). 

### PDF 第 8 页

Difﬁe, W. and Hellman, M. (1976). New directions in cryp- tography. IEEE Transactions on Information Theory, 24:644–654. 

### PDF 第 8 页

Fan, H. and Dai, Y. (2005). Fast bit-parallel GF(2n) mul- tiplier for all trinomials. IEEE Trans. on Comp., 54(4):485–490. 

### PDF 第 8 页

Fan, H. and Hasan, A. (2007). A new approach to subquadratic space complexity parallel multipliers for extended binary ﬁelds. IEEE Trans. Comput., 56(2):224–233. 

### PDF 第 8 页

Gathen, J. v. and Gerhard, J. (1999). Modern Computer Algebra. Cambridge University Press, New York, NY, USA. 

### PDF 第 8 页

Giorgi, P., Jeannerod, C.-P., and Villard, G. (2003). On the complexity of polynomial matrix computations. 

### PDF 第 8 页

Guajardjo, J. and Paar, C. (1997). Efﬁcient algorithms for elliptic curve cryptosystems. In Advances in Cryp- tology, Proceedings of Eurocrypt’97, volume 1233 of LNCS, pages 342–356. Springer-Verlag. 

### PDF 第 8 页

Hasan, M., Wang, M., and Bhargava, V. (1993). A Mod- iﬁed Massey-Omura Parallel Multiplier for a Class of Finite Fields. IEEE Transactions on Computeurs, 42(10):1278–1280. 

### PDF 第 8 页

Mulders, T. and Storjohann, A. (2003). On lattice reduction for polynomial matrices. Journal of Symbolic Compu- tation, 35(4):377–401. 

### PDF 第 8 页

Villard, G. (1996). Computing Popov and Hermite forms of polynomial matrices. In Proceedings of ISSAC’96, Zurich, Suisse, pages 250–258. ACM Press. 

### PDF 第 8 页

SECRYPT 2007 - International Conference on Security and Cryptography 

