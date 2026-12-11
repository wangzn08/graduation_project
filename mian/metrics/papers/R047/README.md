# Low-Hardware Digit-Serial Sequential Polynomial Basis Finite Field GF(2$$^m$$) Multiplier for Trinomials

[PDF](../../../references/POLY_GF/R047-2021.pdf) · SHA-256 f412eb6e1e089c2ff070603478a55f9deb43cc0f0ac1ea7c46341a7ae88a3ad1

共 3 个表格区域、11 行、45 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R047-P009-T01 · PDF 第 9 页 · Table 1

Table 1 Comparison of area complexities for GF(2m)

[原表](R047-P009-T01.png) · 提取方式 pdf_text

| 行号 | Low-Hardware Digit-Serial Table 1 Comparison of Design | Sequential Polynomial area complexities for XOR | … GF(2m) AND | 列4 | 409 Register |
| --- | --- | --- | --- | --- | --- |
| R047-P009-T01-R001 | \[4\] | lm + 3l | lm | 2m | + l |
| R047-P009-T01-R002 | \[7\] | 69/20mlog6 4 − | mlog6 4 | 2m | −1 |
| R047-P009-T01-R003 | \[8\] | lm + l2/2 + 3l/2 | −1 lm | 2m |  |

## R047-P009-T02 · PDF 第 9 页 · Table 2

Table 2 Comparison of time complexities for GF(2m)

[原表](R047-P009-T02.png) · 提取方式 pdf_text

| 行号 | \[Proposed\] lm + (2l Table 2 Comparison of time Design \[4\] \[5\] \[6\] | −1) lm complexities for GF(2m) Critical path TA + (⌈log2l+1 ⌉)TX 2 TA + (⌈logl 2⌉+ 2)TX TA + (⌈logl 2⌉+ 2)TX | 2m Latency (clock cycles) s + 2 s s + 1 |
| --- | --- | --- | --- |
| R047-P009-T02-R001 | \[7\] | TA + (1 + 3 logm )TX | s + 1 |

## R047-P009-T03 · PDF 第 9 页 · Table 3

Table 3 Area and time complexities comparison for GF(2409) over x409 + x87 + 1 with l = 8

[原表](R047-P009-T03.png) · 提取方式 pdf_text

| 行号 | \[Proposed\] | 列2 | TA + (⌈logl | 2⌉+ 2)TX | s | 列6 |
| --- | --- | --- | --- | --- | --- | --- |
| R047-P009-T03-R001 | Table 3 Area | and time | complexities | comparison for GF(2409) | over x409 + x87 | + 1 with l = 8 |
| R047-P009-T03-R002 | \[4\] | 13,780 | 54 | 0.27 | 14.58 | 200,913 |
| R047-P009-T03-R003 | \[5\] | 13,804 | 52 | 0.23 | 11.96 | 165,096 |
| R047-P009-T03-R004 | \[6\] | 13,804 | 53 | 0.23 | 12.19 | 168,271 |
| R047-P009-T03-R005 | \[7\] | 23,299 | 53 | 0.59 | 31.27 | 728,560 |
| R047-P009-T03-R006 | \[8\] | 13,788 | 53 | 0.23 | 12.19 | 168,076 |
| R047-P009-T03-R007 | \[Proposed\] | 13,732 | 52 | 0.23 | 11.96 | 164,235 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract Finite ﬁeld GF(2m) multipliers are employed in practical applications such as elliptic curve cryptography (ECC) and Reed-Solomon encoders. Digit-level ﬁnite ﬁeld multipliers are best suitable for applications that require low-hardware imple- mentation while operating at speeds that conform to today’s high data rates. With the emergence of Internet of Things (IoT), many resource-constrained devices such as IoT edge devices came into proliferate usage. To secure these constrained devices, ECC must be implemented in these devices with low-hardware complexity. Hence, it requires to design efﬁcient digit-serial ﬁnite ﬁeld multipliers since the performance of ECC greatly depends on the performance of the ﬁnite ﬁeld multiplier employed. Many efﬁcient designs for digit-serial ﬁnite ﬁeld multipliers are presented in the literature to achieve better area and time complexities. In this paper, we present an area-efﬁcient sequential digit-serial ﬁnite ﬁeld multiplier for trinomials. The hard- ware and time complexities of the proposed multiplier are estimated for GF(2409) and compared with the similar multipliers available in the literature. The comparison shows that the proposed multiplier achieves lower hardware complexity. Therefore, the proposed multiplier is attractive for cost-effective high-speed applications such as IoT edge devices. 

### PDF 第 1 页

© Springer Nature Singapore Pte Ltd. 2021 T. Laxminidhi et al. (eds.), Advances in Communications, Signal Processing, and VLSI, Lecture Notes in Electrical Engineering 722, https://doi.org/10.1007/978-981-33-4058-9_36 

### PDF 第 2 页

402 S. R. Pillutla and L. Boppana 

### PDF 第 2 页

Internet of Things (IoT) connects many physical things that are quite different from conventional computing systems to the network. These physical things are equipped with constrained devices, namely, IoT end-devices/IoT edge devices, to enable them to participate in communication over the network. These constrained IoT devices must be cost-effective while suitable for today’s high data speed appli- cations. Enabling security in IoT edge devices is crucial to thwarting many network- based attacks \[1\]. Some of the security features can be achieved by using public key cryptosystems such as elliptic curve cryptography (ECC) and RSA (Rivest-Shamir- Adleman). ECC with its relatively shorter key-size and relatively less computational requirements is best suitable for constrained devices (IoT edge devices) to imple- ment security services such as digital signature and key-exchange \[2\]. Since arith- metic operations in ECC heavily involve over ﬁnite ﬁelds GF(2m), efﬁcient ﬁnite ﬁeld arithmetic implementations, particularly multiplication, result in a considerable performance improvement in ECC \[3\]. Hence, the performance of applications that employs ECC for security implementation can be enhanced by designing an efﬁcient ﬁnite ﬁeld multiplier. For IoT edge devices, designing a bit-serial multiplier results in low cost. However, this multiplier is too slow for today’s high data speed appli- cations. Designing a parallel multiplier requires very high hardware that results in more cost, which is not desirable for IoT end-devices/IoT edge devices since a typ- ical domestic application needs tens of IoT devices. Digit-serial multipliers, which inherently provide area-delay trade-off and can also make use of full available data bus width of an IoT device, are best suitable for IoT edge devices. A ﬁnite ﬁeld GF(2m) has 2m elements, where the ﬁeld elements can be represented using various bases such as dual basis, normal basis, polynomial basis, and redundant basis. Polynomial basis is one of the bases recommended by many standard institutes such as National Institute of Standards and Technology (NIST), and designs based on this basis are more regular and modular. In polynomial basis representation, every ﬁeld element is a reduced modulo an irreducible polynomial. There are various types of irreducible polynomials such as trinomials, pentanomials, all one polynomials, and general irreducible polynomials. Standard institutes recommend sparse polyno- mials such as trinomials and pentanomials as they result in low-hardware and time complexities. Hence, ﬁelds deﬁned over trinomials are more suitable for constrained devices. Many digit-level ﬁnite ﬁeld multipliers over trinomials are proposed in the liter- ature to achieve better area and time complexities. In \[4\], two digit-level multipli- ers based on most signiﬁcant bit (MSB)/least signiﬁcant bit (LSB) ﬁrst algorithms were presented. In this paper, the authors have shown that irreducible polynomials that have low hamming weight and low second highest degree result in complexity reduction. In \[5\], a bit-parallel word serial multiplier for GF(2233) over trinomials was presented. This multiplier has a parallel partial product generator followed by an accumulation unit. In \[6\], a high-throughput hardware efﬁcient digit-serial archi- tecture was presented. In this multiplier, by using T ﬂip ﬂops in the accumulation 

### PDF 第 3 页

unit authors achieved lower critical path delay as well as low-hardware complexity. In \[7\], a shifted polynomial basis (SPB) digit-serial multiplier using the proposed (b, 2)-way Karatsuba decomposition was presented to achieve sub-quadratic space complexity. A digit-serial area-efﬁcient multiplier employing a new factoring tech- nique was proposed in \[8\] to achieve power reduction. In our paper, we propose a new area-efﬁcient polynomial basis digit-level multiplier whose structure comprises of a parallel multiplier followed by an accumulation unit. The parallel multiplier is based on the approach proposed in \[9\] for a parallel multiplier for all trinomials. This approach when applied for a class of trinomials, xm + xn + 1 where n ≤m/2, gives low-hardware implementation \[10\]. This class of trinomials also includes two of the ﬁve NIST recommended irreducible polynomials suggested for ECC. The proposed area-efﬁcient digit-serial multiplier is suitable for edge devices used in IoT applications. The organization of the paper is as follows. Section2 gives preliminaries regarding polynomial basis digit-serial multiplication. Section3 introduces the mathematical formulations for the proposed digit-serial multiplication and presents the proposed architecture. In addition, a comparison of area and time complexities of the proposed multiplier with the existing similar multipliers is also presented in this section. Con- clusions are presented in Sect.4. 

### PDF 第 3 页

A ﬁnite ﬁeld GF(2m) has 2m elements where each element is represented with a polynomial of degree at most (m −1) over GF(2). An mth degree polynomial over which the ﬁeld GF(2m) is deﬁned is called the irreducible polynomial P(x) of the ﬁeld, given by P(x) = xm + 1 j=m−1 p jx j + 1, where all the p j ∈GF(2). The poly- nomial basis can be deﬁned with the set (xm−1, xm−2, . . . , x2, x, 1), where x is the root of the irreducible polynomial P(x) of the ﬁeld. Let A and B be two arbitrary ﬁeld elements, given by 

### PDF 第 4 页

404 S. R. Pillutla and L. Boppana 

### PDF 第 4 页

where all a j and b j ∈GF(2). Let D(x) be the product of A(x) and B(x). Conven- tionally, D(x) is obtained by ﬁrst multiplying the two polynomials A and B followed by modulo reduction using irreducible polynomial P(x). Thus, 

### PDF 第 4 页

2 	 , be an irreducible trinomial polyno- mial over which the ﬁeld GF(2m) is deﬁned. Let A(x) = m−1 j=0 a jx j and B ′(x) = l−1 j=0 b ′ jx j be two elements, where l ≤m. Let C(x) denote the product of polynomi- 

### PDF 第 5 页

als A and B ′ as C(x) = m+l−2 j=0 c jx j = AB ′. This product expression C(x) = AB ′ 

### PDF 第 5 页

The product polynomial C(x) includes the terms whose degree is more than m −1 and these terms can be modulo reduced using the identity xm = xn + 1. From this identity we can have xm+i = (xn + 1)xi = xn+i + xi, where the range of i is assumed to be in the range 0 ≤i ≤(l −2). Also, assume l ≤  m/2 	 , then we have n + i ≤n + l −2 ≤m/2 +  m/2 	 −2 < m.Thuseachtermintheproductpolyno- mial C(x) whose degree is (m + i) can be reduced to a polynomial of at most degree (m −1) with two terms, xn+i + xi. By this modulo reduction, each (m + i)th row of matrix M for 0 ≤i ≤(l −2) is added to the ith and (n + i)th rows of it. Let Q be a m × l matrix which is obtained from the matrix M, after the modulo reduction process applied. Let matrix Q be decomposed into the sum of three m × l matrices X, Y, and Z, such that Q = X + Y + Z. These three matrices X, Y, and Z can be deﬁned as follows. 

### PDF 第 6 页

406 S. R. Pillutla and L. Boppana 

### PDF 第 6 页

Matrix Z is equivalent to a matrix that can be obtained by shifting matrix Y down by n rows and ﬁlling the ﬁrst n rows with zeros. By employing similar method presented in \[9\], any ith row of matrix Q can be obtained with simple rewiring of the nth row, Qn, of the matrix Q. The row Qn can be computed as 

### PDF 第 6 页

To compute Qn, it requires (l −1) two-input XOR gates, and a delay of TX, where TX is a delay of a two-input XOR gate. Since Q is an m × l matrix, Q · B ′ 

### PDF 第 6 页

needs lm AND gates, (l −1)m XOR gates, and TA +  logl 2 	 TX delays, where B ′ = (b0, b1, . . . , bl−1)t. After formulating this method of computing the multiplication forC(x)ofanm-bitelementwithal-bitelementwherel ≤  m/2 	 ,themultiplication of any two arbitrary ﬁeld elements is considered now as follows. Let A(x) = m−1 i=0 aixi and B(x) = m−1 i=0 bixi be two arbitrary ﬁeld elements. Let D(x) = m−1 i=0 dixi = AB mod P(x) be the product of the elements A and B. The computation of D(x) can be performed as follows. 

### PDF 第 7 页

The computation of Ti can be performed using the procedure shown to compute C(x). In the computation of C(x), note that the value of digit-size, l, is taken at most half the value of ﬁeld order, m. It is acceptable for the constrained devices since the data bus width of these devices is typically 8/16/32 bits only. As per today’s security requirements, a ﬁeld order of at least 233 is required. Hence, the selected l range is quite applicable to today’s security requirements for Wireless Sensor Network (WSN) nodes and IoT end-nodes/edge devices. 

### PDF 第 8 页

408 S. R. Pillutla and L. Boppana 

### PDF 第 8 页

Based on the proposed formulations, a conceptual block diagram of the digit-serial multiplier is shown in Fig.1. The structure shown in Fig.1 realizes the expression given in Eq.8. Node M1 is a partial parallel m × l multiplier that multiplies an m-bit element with anl-bit element. It realizes the computation of Ti as given in Eq.9. Node A1 performs the additions that are involved in the computation of the expression in Eq.8. Similarly, Node M2 performs the interleaved multiplications of partial output product with xl that are involved in the computation of the expression in Eq.8. The multiplicand A is made available throughout the computation, while multiplier B enters the structure digit-wise starting from most signiﬁcant digit (MSD). The structure produces the required multiplication result after a delay of s clock cycles. 

### PDF 第 8 页

3.3 Area and Time Complexities 

### PDF 第 8 页

In this section, the area and time complexities of the proposed multiplier are obtained and compared with the existing similar multipliers. The node M1 which computes Ti performs a similar computation presented for computing Q · B ′. Hence, it requires lm AND gates and (l −1)(m + 1) XOR gates. The node A1 requires m XOR gates while the node M2 requires l XOR gates. The structure also requires two m-bit registers, one at the input to register multiplicand A while another as output register, Reg. The delays of the nodes M1, A1, and M2 are TA + (  logl 2 	 + 1)TX, TX, and TX, respectively. The critical path of the structure is TA + (  logl 2 	 + 2)TX. The area and time complexities for the proposed multiplier and the other similar multipliers \[4–8\] are presented in Tables1 and 2, respectively. The analytical comparisons presented in Tables1 and 2 can be better understood by considering a speciﬁc ﬁeld order m and a speciﬁc digit-size l. By selecting the 

### PDF 第 9 页

Table 1 Comparison of area complexities for GF(2m) 

### PDF 第 9 页

Table 3 Area and time complexities comparison for GF(2409) over x409 + x87 + 1 with l = 8 

### PDF 第 9 页

ﬁeld to be GF(2409) over an irreducible polynomial x409 + x87 + 1 with a digit-size l = 8, the complexities presented in Tables1 and 2 are computed and presented in Table3. We have 65 nm standard library statistics to estimate the time and area require- ments. With this technology, the NAND gate equivalents for XOR gate, AND gate, and register are assumed to be 2, 1.25, and 3.75 \[11\]. The delays for XOR gate and AND gate are assumed to be 0.04 and 0.03 \[11\]. It is observed from Table3, the proposed multiplier requires marginally less hardware when compared with other 

### PDF 第 10 页

410 S. R. Pillutla and L. Boppana 

### PDF 第 10 页

similar multipliers. It is also observed that the proposed multiplier achieves low area-delay product as well. Hence, the proposed digit-serial sequential multiplier is suitable for IoT edge devices which typically have a bus width of 8/16/32 bits. 

### PDF 第 10 页

1. Li S, Da Xu L, Zhao S (2015) The internet of things: a survey. Inform Syst Front 17(2):243–259 2. Suárez-Albela M, Fraga-Lamas P, Fernández-Caramés T (2018) A practical evaluation on RSA and ECC-based cipher suites for IoT high-security energy-efﬁcient fog and mist computing devices. Sensors 18(11):3868 3. Lim CH, Hwang HS (2000) Fast implementation of elliptic curve arithmetic in GF(pn). In: International workshop on public key cryptography. Springer, pp 405–421 4. Song L, Parhi KK (1998) Low-energy digit-serial/parallel ﬁnite ﬁeld multipliers. J VLSI Signal Process Syst Signal Image Video Technol 19(2):149–166 5. Tang W, Wu H, Ahmadi M (2005) VLSI implementation of bit-parallel word-serial multiplier in GF(2233). In: The 3rd international IEEE-NEWCAS conference. IEEE, pp 399–402 6. Meher P (2007) High-throughput hardware-efﬁcient digit-serial architecture for ﬁeld multi- plication over GF(2m). In: 2007 6th international conference on information, communications and signal processing. IEEE, pp 1–5 7. Lee CY, Yang CS, Meher BK, Meher PK, Pan JS (2014) Low-complexity digit-serial and scalable SPB/GPB multipliers over large binary extension ﬁelds using (b, 2)-way Karatsuba decomposition. IEEE Trans Circuits Syst I Regul Pap 61(11):3115–3124 8. Namin SH, Wu H, Ahmadi M (2016) Low-power design for a digit-serial polynomial basis ﬁnite ﬁeld multiplier using factoring technique. IEEE Trans Very Large Scale Integr (VLSI) Syst 25(2), 441–449 9. Sunar B, Koc CK (1999) Mastrovito multiplier for all trinomials. IEEE Trans Comput 48(5):522–527 10. Choi Y, Chang KY, Hong D, Cho H (2004) Hybrid multiplier for GF(2m) deﬁned by some irreducible trinomials. Electron Lett 40(14):852–853 11. El-Razouk H, Reyhani-Masoleh A (2015) New bit-level serial GF(2m) multiplication using polynomial basis. In: 2015 IEEE 22nd symposium on computer arithmetic. IEEE, pp 129–136 

