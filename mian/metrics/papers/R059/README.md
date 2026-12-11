# Decomposition of the Hadamard matrices and fast Hadamard transform

[PDF](../../../references/RM/R059-1997.pdf) · SHA-256 2d7c6296feffa92219f7a9e074c5c999078f1a5d1ca8506be022f441cbe73567

共 1 个表格区域、7 行、42 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R059-P007-F01 · PDF 第 7 页 · Table 1

Table 1

[原表](R059-P007-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | No | n | k | 581 Table 1 N | D | D1 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R059-P007-F01-R001 |  | 1 | 12 | 2 | 16 | 72 | 64 |
| R059-P007-F01-R002 |  | 2 | 24 | 4 | 32 | 168 | 160 |
| R059-P007-F01-R003 |  | 3 | 48 | 8 | 64 | 384 | 384 |
| R059-P007-F01-R004 |  | 4 | 96 | 16 | 128 | 864 | 896 |
| R059-P007-F01-R005 |  | 5 | 192 | 32 | 256 | 1920 | 2048 |
| R059-P007-F01-R006 |  | 6 | 384 | 64 | 512 | 4224 | 4608 |
| R059-P007-F01-R007 |  | 7 | 768 | 128 | 1024 | 9216 | 10240 |

## 正文指标与公式原文

### PDF 第 1 页

Institute for Informatics and Automation Problems NAS,  P.Sevak 1, 375044, Yerevan, Republic of Armenia,  Tel. (3742) 28 20 62, Fax: (3742) 28 58 12,  E-marl: hakop@ipia.sci.am  

### PDF 第 1 页

Abstract. It is well known, that the classical algorithm of the Walsh-  Hadamard fast transform needs only n log 2 n additions moreover n is a  power of two. A problem of decomposition of Hadamard matrices of ar-  bitrary order n, n - O(mod4) by orthogonal (-1, +l)-vectors of size k is  investigated in this paper. An algorithm of the Hadamard fast transform  which needs only nlog 2 k + n( *~¥ - 1) addition operations and in some  cases is more efficient than the classical algorithm is proposed.  

### PDF 第 1 页

n - O(mod4). The inverse problem has not been yet solved \[1\].  It is known that the Kronecker product of two Hadamard matrices of orders  n and m is a Hadamard matrix of order mn. According to muttiplicative theorem  of Agayan and Sarukhanyan \[1-3\] there exists also Hadamard matrix of order  ,~n. Later in \[4\], starting with four Hadamard matrices of orders m, n, p and q  the existence of Hadamard matrix of order ~  is proved. In \[5\] for any natural  number k, k > 4 the existence of Hadamard matrices of order a~nv..~ where  --  2 ~  ,  ni are orders of Hadamard matrices, is proved.  The analysis of the given results shows that they all are particular solutions  of the following problem: what conditions must satisfy (0, - 1, + 1) - and (- 1, + 1) -  matrices A~ and Xi, i = 1, 2,..., k with sizes Pl × p2 and ql × q2 correspondingly,  moreoverplql =P2q2 = n-  0(rood4), for the matrixH = ~k  X~ xAi be  i=1  Hadamard matrix of order n.  Below we will consider a particular case of this problem, when X~ are the  orthogonal (-1, +1)-vectors of size k. Such Hadamard matrices we will catt  Hadamard matrices of type A(n, k) or simply A(n, k)-matrices.  Theorem 1. Matrix Hn of order n is A(n, k)-matrix if and only if there exist  (0,-1, +1)- matrices A~, i = 1, 2,..., k of size n × ~, satisfying the following  conditions:  

### PDF 第 2 页

where * is Hadamard product \[1\].  Proof. Prove the theorem for k = 4. Let H, be A(n,4)-matrix, i.e. Hn  represents as: H~ = (+ + ++) × A1 + (+ + --) x A2 + (+ - -+) x A3 +  (+  -  +-) x A4, where the sign + means +1, the sign - means -1, and x is a  Kronecker product. From definition of A(n, 4)-matrices it just follows the first  tree conditions of (2). Further, from the conditions (1) we obtain a system of  equations in the unknowns ATAj, i,j = 1, 2,3,4. The solution of this system  gives two last conditions of (2). The sufficiency is proved by direct verifying the  definition of A(n, 4)-matrices  Note. Any Hadamard matrix of order n is A(n, 2)-matrix.  Theorem 2. Let there exist A(n, k)-matrix and Hadamard matrix of order  ra (m = O(mod k)). Then there also exists Hadamard matrix of order ~-~.  Proof. Represent Hadamard matrix H~ of order ra as follows:  

### PDF 第 2 页

m  where P~ are (-1, +l)-matrices of size T- x m. It is not difficult to show that  k  the matrix ~i::=:1 Pi × Ai is Hadamard matrix of order ~-2-, where matrices Ai  satisfy the conditions (2).  The following theorem is correct.  Theorem 3. Let there exist Hadamard matrix of order m and A(n, k)-  matrix. Then for any even numbers r such that m,n = O(modr), there exist  (0, -1, +l)-matrices Bi,j, i = 1, 2,..., ~,  j = 1, 2, ..., k of size -7--'~ x --~-~, sat-  isfying the following conditions:  

### PDF 第 3 页

Now we can show that these matrices satisfy to the conditions (3).  Some useful corollaries follow from this theorem.  Corollary 1. (Agayan-Sarukhanyan \[1\]). If there exist Hadamard ma-  trices of order m and n then there exists Hadamard matrix of order ~-~.  Really, according to theorem 3: for k = r = 2 there exist (0,-1,+l)-matrices  B1,I and B1,2 satisfying conditions (3). Now it is not difficult to show that  (++) × BI,1 + (+-) x B1,2 is a Hadamard matrix of order ~-~.  From theorem 3 it follows also  

### PDF 第 4 页

Corollary 2. (Craigen-Seberry-Zhang \[1,4\]). If there exist Hadamard  matrices of order m, n, p, and q, then there exist Hadamard matrix of order  mnpq  16  Direct and inverse Hadamard  transforms of vector-column  f = {/i}~n=i are  

### PDF 第 4 页

I H  F=7~  ~f  and  f=H~F,  (4)  

### PDF 第 4 页

For Walsh-Hadamard transform, i.e. when Hn is Hadamard matrix of or-  der n = 2 k, there is developed a fast algorithm using only n log 2 n addition  operations I6,71.  Below there is proposed the Hadamard transform fast algorithm for the cases,  when Hadamard matrix order is not a power of two.  Let H.~ = vl x A1 + -.- + vk x Ak be A(n,k)-matrix. According to the  theorem 1 matrices Ai satisfy to the conditions (2) and vi are the orthogo-  nal (-1, +l)-vectors of length k. Represent vector-column f as follows f =  

### PDF 第 4 页

i=t xi × P~, where xi is a vector -column of the form: xi =  {fk(i-1)+j}j=l,  and Pi is a vector-colmnn of length ~ whose i-th element is equal to 1, and the  other elements are zero.  Now the direct Hadamard transform of vector f is represented as follows  (normalizing coefficient 1/n is omitting).  

### PDF 第 4 页

From condition (2) and definition of the matrices P~ it follows that AiPj is  j-th column of the matrix Ai which has ~ non-zero entries. The product vixj x  AiFj means that i-th element of the Walsh-Hadamard transform of vector xj is  located in ~ positions of j-th column of the matrix Ai. Hence, the calculation  of all elements of n-dimensional vector (5) needs k log 2 k addition operations.  Note that the expression (5) is the sum of ~ vectors of the form (6). Hence, only  D = n log 2 k + n(~ - 1) addition operations are required to compute transform  of the form (5) by A(n, k)-matrix. Now it follows that for n = k the estimate D  coincides with the estimate for the fast Walsh-Hadamard transform ( n is the  power of two).  Note that when in practice there arises a problem of image or signal process-  ing whose dimension is not a power of two, we have to reduce or increase image  dimension up to the nearest power of two. This leads to the loss of information  in the first case and to the slowing of processing in the second case.  Denote by D1 -- N log~ N a number of operations for the fast Walsh-Hadamard  transform. (Here N is a power of two). In Table i there are given some values of  n, k, the nearest orders equal to powers of two and the corresponding numbers  of addition operations for classic and new algorithms of the transform.  

### PDF 第 5 页

Fig. 1. Vector zl transform and sending diagram R~(j,k)  

### PDF 第 6 页

From table it follows that new algorithm is more efficient than the classic  one already for n = 96.  Give the graph of the fast Hadamard transform for the matrix of order 12.  Consider the Hadamard matrix of order 12 of the form: H12 = vl x A1 +v2 x A2,  where vl = (++), v2 = (+-), and A1 and A2 are block-circulant matrices whose  first block-rows represent as: (R0, R1, R1) and (To, T1, T1), where  

### PDF 第 6 页

of the form vix j x A1Pj + v2xj × A2Pj are given m figure 1.  From graphs mentioned above it is not difficult to calculate that the number  of additions is 72.  Introduce the notations: R~ (j, k) is i-th diagram of sending of the compo-  nents with number j and k (for example, R1 (1, 2) corresponds to the first graph  in figure 1), FHT(xi) is the fast Walsh-Hadamard transform of the vector xi,  and FHT(xi)j is j-th component of the transformed vector xi.  Now give the general algorithm of the Hadamard transform for the vector f  of the length 6 • 2 k. Denote the rows of the Walsh-Hadamard matrix of order  2 k by v~, i = 1, 2,..., 2 k. Then Hadamard matrix of order 12 will represent as:  H12 = v~ x A~ + v~ x d~, where A15, A~ as above.  

### PDF 第 6 页

2 ~  It is possible to show that H6.2~ = )-~=1 v~ x A~ is Hadamard matrix of  order 6-2 k, where A~_~ = A~ × P~, A~ = A~ × P~, i = 1, 2,..., 2 ~-~. Here P, i~  vector-column of the length 2 k whose i-th element is equal to 1, and the other  elements are equal to zero.  From the starting vector f we form six vector-columns by the following for-  k  {f2~  } 2~  mula:x~ -  (~-l)+j j=1'i=1'2"'"6"  

### PDF 第 6 页

In these notations the Hadamard transform of the vector f represents as:  H6.2~ f = ~e ~  .  k  ~:~ E~=~ ~S × AsPs.  From this formula it follows that to compute H6.2k f it is necessary to fulfil  the fast Walsh-Hadamard transforms for six vectors of the length 2 k, and then  

### PDF 第 6 页

to form vectors of the form Ri  FHT(xi)2(~-I)+J}J=I  r=l '  and to add them. One can compute that the general number of additions will  equal to 6.2~(k + 5).  

### PDF 第 7 页

1. Seberry J., Yamada M. Hadamard matrices, sequences and block designs. Surveys in  Contemporary Designs Theory, Wiley-Interscience Series in Discrete Mathematics.  Jhon Wilay, New York, 1992.  2. Agaian S.S., Sarukhanian A.G. Recurrent formulae of the construction Wiltiamson  type matrices. Math. Notes, vol. 30, No. 1, 1981, p. 603-617.  3. Agaian S.S., Hadamard matrices and their applications, Lecture Notes in Math.,  Springer--Verlag, Berlin, Heidelberg, New York, Tokyo, No. 1168,1985, p. 227.  4. Craigen R., Seberry J., Zhang X. Product of four Hadamard matrices. J. Comb.  Theory, set. A, 59, 1992, p. 318-320.  5. Agayan S.S., Sarukhanyan H.G. Hadamard matrices representation by (-1,+1)-  vectors, int. conference dedicated to Hadamard problem centenary, Australia, 1993,  lp.  6. Beauchamp K.R. Walsh functions and their applications. Academic Press, London,  New York, Francisco, 1975.  7. Ahmed N., Rao K.R. Orthogonal transforms for digital signal processing. Springer-  Vertag, BerIin, Heidelberg, New York, 1975.  

