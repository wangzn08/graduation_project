# A New Algorithm for Decoding Reed-Solomon Codes

[PDF](../../../references/RS/RS-Gao.pdf) · SHA-256 2fa6f291d279b0f86c25cb7db4799ba3ddf5b556cdd9928c0d0a846e659a938e

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Abstract. A new algorithm is developed for decoding Reed-Solomon codes. It uses fast Fourier transforms and computes the message symbols directly without explicitly ﬁnding error locations or error magnitudes. In the decoding radius (up to half of the minimum distance), the new method is easily adapted for error and erasure decoding. It can also detect all errors outside the decoding radius. Compared with the Berlekamp-Massey algorithm, discovered in the late 1960’s, the new method seems simpler and more natural yet it has a similar time complexity. 

### PDF 第 1 页

Reed-Solomon codes are the most popular codes in practical use today with applications ranging from CD players in our living rooms to spacecrafts in deep space exploration. Their main advantage lies in two facts: high capability of correcting both random and burst errors; and existence of eﬃcient decoding algorithm for them, namely the Berlekamp-Massey algorithm, discovered in the late 1960’s \[1, 9\]. The Berlekamp-Massey algorithm ﬁrst ﬁnds the syndromes and then the error locations and error magnitudes. It has a quadratic running time and is eﬃcient in practice. Possibly due to this reason, the Berlekamp-Massey approach has since become a prototype for decoding many other linear codes. 

### PDF 第 1 页

We ﬁx the following notations throughout the paper: q a prime power, Fq the ﬁnite ﬁeld of q elements, n, k, d integers with 1 ≤k < n ≤q and d = n −k + 1. 

### PDF 第 1 页

Date: January 31, 2002. The author was supported in part by National Science Foundation (NSF) under Grant DMS9970637, National Security Agency (NSA) under Grant MDA904-00-1-0048, Oﬃce of Naval Research (ONR) under Grant N00014-00-1-0565 in the DoD Multidisciplinary University Research Initiative (MURI) program, and South Carolina Commission on Higher Education under a Research Initiative Grant. 1 

### PDF 第 2 页

When the information symbols take all the values in Fq, we get qk codewords of length n. It is straightforward to see that these codewords form a linear code over Fq with minimum distance d = n −k + 1 (which is best possible for any (n, k) linear code). This code was discovered by Reed and Solomon \[11\], so called an (n, k, d) Reed-Solomon code. 

### PDF 第 2 页

The encoding (2) was the original approach of Reed and Solomon, and it is not systematic in the sense that the information symbols do not appear directly as part of the codeword c. This approach fell out favor after Gorenstein and Zierler \[8\] discovered that Reed-Solomon codes (for n = q −1) are special cyclic codes and can be encoded via generator polynomials. Note that (2) is in fact a discrete Fourier transform in ﬁnite ﬁelds. We shall see below that our decoding algorithm uses the inverse Fourier transform. In many cases fast algorithms are available for computing a Fourier transform and its inverse, as described in Section 5. Hence, the nonsystematic encoding in (2) is advantageous for our approach. 

### PDF 第 2 页

Note that g0 is known for many cases. For example, g0 = xq −x when n = q, and g0 = xn −1 when n | q −1 and a1, a2, . . . , an form a multiplicative group in Fq. To decode b, we proceed as follows. 

### PDF 第 3 页

DECODING REED-SOLOMON CODES 3 Step 1: (Interpolation) Find the unique polynomial g1(x) ∈Fq\[x\] of degree ≤n −1 such that g1(ai) = bi, 1 ≤i ≤n. Step 2: (Partial gcd) Apply the extended Euclidean algorithm to g0(x) and g1(x). Stop when the remainder, say g(x), has degree < 1 

### PDF 第 3 页

where deg r(x) < deg v(x). If r(x) = 0 and f1(x) has degree < k then output f1(x), otherwise output “Decoding failure” (which means that more than (d −1)/2 errors have occurred). 

### PDF 第 3 页

where ri ̸= 0, 1 ≤i ≤m, and rm+1 = 0, and simultaneously computes 

### PDF 第 3 页

It is easy to prove by induction that gcd(r0, r1) = rm (made monic if necessary) and that 

### PDF 第 3 页

Lemma 3.1. Let r0 and r1 be two nonzero polynomials over Fq. Suppose the extended Euclidean algorithm performs the computation as described above. Then 

### PDF 第 4 页

The next lemma is the key to our decoding algorithm. Lemma 3.2. Let g0(x) = w0(x) · r0(x) + ϵ0(x) and g1(x) = w0(x) · r1(x) + ϵ1(x), with gcd(r0(x), r1(x)) = 1 and 

### PDF 第 4 页

Suppose d0 satisﬁes deg w0(x) ≥d0 > ℓ+ t. Apply the extended Euclidean algorithm (EEA) to g0(x) and g1(x), and stop whenever the remainder g(x) has degree < d0. Suppose that at termination we have 

### PDF 第 4 页

Proof. We prove that EEA computes the same quotient sequence for the pair r0 and r1 as for g0 and g1. More precisely, suppose 

### PDF 第 4 页

where rm+1 = 0 and rm ∈Fq \ {0} (as gcd(r0, r1) = 1). Let 

### PDF 第 4 页

Then ri = uir0 + vir1, 0 ≤i ≤m + 1, and deg ui ≤deg r1 ≤t, deg vi ≤deg r0 ≤t. By Lemma 3.1, um+1 = (−1)m+1r1/rm, vm+1 = (−1)mr0/rm. (5) 

### PDF 第 5 页

and deg gm+1 = deg(um+1ϵ0 + vm+1ϵ1) ≤ℓ+ t. By our assumption above, the degrees of r1, . . . , rm decrease strictly, so do the degrees of g1, . . . , gm+1. This means that the quotient sequence of g0 and g1, up to step m, is exactly q1, . . . , qm, the same as that of r0 and r1. This in turn implies that the u and v sequences for g0 and g1 are also the same. Also, the step m is the ﬁrst time that the remainder gm+1 has degree < d0 and at this step 

### PDF 第 5 页

where um+1 and vm+1 are as in (5). This proves the lemma. □ 

### PDF 第 5 页

Proof. Suppose the received vector b = (b1, b2, . . . , bn) has distance t ≤(d −1)/2 from a (unique) codeword c = (c1, c2, . . . , cn) deﬁned by f(x) as in (1) and (2). Deﬁne the error locator polynomial to be w(x) = Y 

### PDF 第 5 页

Then gcd(w(x), ¯w(x)) = 1, and 

### PDF 第 5 页

as both sides have degrees less than n and have the same value bi when evaluated at ai for 1 ≤i ≤n. 

### PDF 第 6 页

6 SHUHONG GAO Then by Lemma 3.2, we have u(x) = −α ¯w(x) and v(x) = αw(x) for some α ∈Fq \ {0}. Hence, g(x) = u(x)g0(x) + v(x)g1(x) = v(x)f(x). This means that in Step 3 of Algorithm 1 the remainder should be zero and the quotient f1(x) is equal to f(x) (which has degree < k) as expected. 

### PDF 第 6 页

where w(x) is the error locator polynomial. The polynomials u(x) and v(x) computed in Step 2 are actually −α ¯w(x) and αw(x), respectively, for some nonzero α ∈Fq. Hence, 

### PDF 第 6 页

The message polynomial f(x) is hidden in g1(x), yet “visible” to our algorithm, and we can go straight after it. 

### PDF 第 6 页

Alternatively, we observe from Lemma 3.2 that u(x) and v(x) can be computed from only the higher parts of the coeﬃcients of g0 and g1. In fact, the polynomials ϵ0(x) and ϵ1(x) (the lower parts) can be arbitrary, so not aﬀecting the computation leading to u(x) and v(x). Hence, we may simply ignore the coeﬃcients at the lower parts. We need the degree ℓ(of ϵi(x)) to satisfy n −ℓ> ℓ+ t, implying that ℓ≤n −2t −1. As 2t + 1 ≤d, we can take ℓ= n −d. At the start of Step 2, we can rewrite g0(x) and g1(x) as 

### PDF 第 7 页

DECODING REED-SOLOMON CODES 7 That is, s0(x) and s1(x) are nothing but the higher part of the coeﬃcients g0(x) and g1(x), respectively. For example, s0(x) = xd−1 when g0 = xq −x or xn −1. By Lemma 3.2, we can apply the Euclidean algorithm directly to s0(x) and s1(x) to get u(x) and v(x). Here s1(x) has degree at most d −2 (the d −1 higher coeﬃcients of g1) and serves as the “syndrome” of the received word. Algorithm 1 can thus be modiﬁed as follows. 

### PDF 第 7 页

Step 2: (Partial gcd) Form the polynomials s0(x) and s1(x) as in (9) and (10) from g0(x) and g1(x). Apply the extended Euclidean algorithm to s0(x) and s1(x). Stop when the remainder, say g(x), has degree < (d + 1)/2. Suppose we have at this time 

### PDF 第 7 页

Step 3: (Division and multiplication) Divide g0(x) by v(x), say 

### PDF 第 7 页

4. Decoding with errors and erasures 

### PDF 第 7 页

It is easy to adapt our algorithm to decoding with erasures. This is desirable in practice as it is often possible to have information about some of the error locations and making use of this information will greatly enhance the performance of codes \[10\]. 

### PDF 第 8 页

8 SHUHONG GAO If we ignore the positions in S in the original RS codewords, then we obtain another RS code with length n −s, dimension k and distance d = n −s −k + 1. To decode b, we could simply ignore the positions in S and apply Algorithm 1 or 1a to the truncated word. More precisely, in Algorithm 1 or 1a, one only needs to replace n by n −s, d by d −s, g0(x) by g0(x)/s(x), and to require in the interpolation step that g1(x), degree ≤n −s −1, be such that g1(ai) = bi for all i ̸∈S. This works since all the above arguments still apply for the truncated code (an RS code). The detailed modiﬁcation of the algorithms is left to the reader. 

### PDF 第 8 页

Our decoding algorithm needs eﬃcient algorithms for evaluation, interpolation, gcd, mul- tiplication and division of polynomials. Fortunately, all these operations can be computed via fast Fourier transforms (FFT) (see for instance \[7\]). In this section, we give a brief survey of the best algorithms and their time complexities available, including some recent work of the author. 

### PDF 第 8 页

where and whereafter we identify a polynomial f = f0 + f1x + · · · + fn−1xn−1 ∈F\[x\] of degree < n with its coeﬃcient vector (f0, f1, . . . , fn−1). Hence, DFT is a bijection on Fn q . The interpolation is the inverse transform, called the inverse discrete Fourier transform, denoted by DFT−1. By a fast Fourier transform (FFT), we mean any fast algorithm that computes DFT of length n with time complexity O(n(log n)ℓ) for some small constant ℓ. 

### PDF 第 8 页

Over an arbitrary ﬁnite ﬁeld Fq, multiplication and division of polynomials of degree < n can be computed using O(n log n loglog n) operations in Fq, and gcd using O(n log2 n loglog n) operations. For arbitrary points a1, a2, . . . , an, DFT and DFT−1 can be computed using O(n log2 n loglog n) operations in Fq. The details of these algorithms can be found in Chap- ters 8–11 in \[7\]. The FFTs work well for large n, but may not be practical for small n (say n < 1000). 

### PDF 第 8 页

More eﬃcient FFTs are possible if n is a product of small factors and the points ai’s have special structures, say form a group of order n. The most useful case is n being a power of 2 or a power of 3. The usual FFT requires that the n points ai’s form a multiplicative group of order n, that is, the polynomial xn −1 has n distinct roots in the underlying ﬁeld. In this case we say that the ﬁeld supports FFT, and we call such an FFT multiplicative. A multiplicative FFT has time complexity O(n log n) and can be implemented in parallel time O(log n), where the implicit constants are small. 

### PDF 第 9 页

For each of these primes p, ω = 3 is a primitive element in Fp. Fermat conjectured that Fi is prime for all i, but he was completely wrong, since it is now known to be composite for all 5 ≤i ≤32. In fact, the next number 225 + 1 = 641 · 6700417, and complete factorization of Fi is known for all i ≤11. Currently i = 33 is the smallest for which the compositeness of Fi is unknown (by August 29, 2001; see http://www.prothsearch.net/fermat.html). 

### PDF 第 9 页

is divisible by n = 2k+1. So one can apply FFT over Fp2. Since p ≡3 (mod 4), we know x2 + 1 is irreducible over Fp and 

### PDF 第 9 页

where i2 = −1. For explicit construction of elements of order n = 2k+1 in Fp2, see Blake, et al. \[3\]. It should be remarked that these ﬁelds Fp2 also support 4-adic FFTs which are more eﬃcient than the usual binary FFTs. 

### PDF 第 9 页

For all of the above ﬁelds, we can take n to be a power of 2 with n | (q −1) and ai all the roots of xn −1. Then an FFT and its inverse at these points can be computed using O(n log n) operations in Fq. By using FFTs, polynomial multiplication and division can also be computed using O(n log n) operations, and gcd using O(n log2 n) operations. The implicit constants in all these running times are very small, so these algorithms are practical for n ≥256. 

### PDF 第 10 页

10 SHUHONG GAO Additive FFT. Unfortunately multiplicative FFTs are not supported by many ﬁnite ﬁelds, especially ﬁelds of characteristic two which are preferred in practical implementation of error- correcting codes. Cantor (1989) ﬁnds a way to use the additive structure of the underlying ﬁeld to perform an FFT over a ﬁnite ﬁeld of order pm where m is a power of p. This method is generalized by von zur Gathen and Gerhard (1996) to arbitrary m. Their additive FFTs (for p = 2) use O(n log2 n) additions and O(n log2 n) multiplications in Fq. 

### PDF 第 10 页

For ﬁelds of characteristic two and for n = 2m, Gao \[5\] recently improves on Can- tor’s method. When m is a power of 2, the above time complexity can be improved to O(n log n loglog n). For arbitrary m, there is an additive FFT using O(n log2 n) additions and O(n log n) multiplications in Fq. These FFTs are highly parallel and can be imple- mented in parallel time O(log2 n). Since all the implicit constants are very small, these additive FFTs are suitable for practical implementation of RS codes. 

### PDF 第 10 页

\[1\] E.R. Berlekamp, Algebraic Coding Theory, McGraw-Hill, New York, 1968. (Revised edition, Laguna Hills: Aegean Park Press, 1984.) \[2\] R. E. Blahut, “Decoding of cyclic codes and codes on curves,” in Handbook of Coding Theory, Vol. II (Eds. V. S. Pless, W. C. Huﬀman and R. A. Brualdi), Elsevier, 1998, 1569–1633. \[3\] I.F. Blake, S. Gao and R.C. Mullin, “Explicit factorization of x2k + 1 over Fp with prime p ≡3 (mod 4),” App. Alg. in Eng., Comm. and Comp. 4 (1993), 89–94. \[4\] D.G. Cantor, “On arithmetical algorithms over ﬁnite ﬁelds,” J. of Combinatorial Theory A 56 (1989), 285-300. 

### PDF 第 11 页

\[5\] S. Gao, “Additive fast Fourier transforms over ﬁnite ﬁelds,” in preparation. \[6\] J. von zur Gathen and J. Gerhard, “Arithmetic and factorization of polynomials over F2,” in Proc. ISSAC’96, Z¨urich, Switzerland, 1996, ACM press, 1–9. \[7\] J. von zur Gathen and J. Gerhard, Modern computer algebra, Cambridge University Press, New York, 1999. \[8\] D. Gorenstein and N. Zierler, “A class of error-correcting codes in pm symbols,” J. Soc. Indust. Appl. Math. 9 (1961), 207–214. \[9\] J. L. Massey, “Shift-register synthesis and BCH decoding,” IEEE Trans. Information Theory IT-15 1969 122–127. \[10\] M. B. Pursley, “Reed-Solomon codes in frequency-hop communications,” in Reed-Solomon Codes and Their Applications (Eds. S. B. Wicker and V. K. Bhargava), IEEE Press, 1994, 150–174. \[11\] I. S. Reed and G. Solomon, “Polynomial codes over certain ﬁnite ﬁelds,” SIAM J. Appl. Math. 8 (1960), 300–304. \[12\] Y. Sugiyama, M. Kasahara, S. Hirasawa, and Toshihiko Namekawa, “A method for solving key equation for decoding Goppa codes,” Information and Control 27 (1975), 87–99. 

