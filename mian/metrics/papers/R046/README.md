# Fast polynomial arithmetic for Somewhat Homomorphic Encryption operations in hardware with Karatsuba algorithm

[PDF](../../../references/POLY_GF/R046-2016.pdf) · SHA-256 c94e3f9ed7b073f4d9472da1e27d12144e3829e11c017ef06566688b99457764

共 1 个表格区域、14 行、49 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R046-P004-T01 · PDF 第 4 页 · Table I

TABLE I: Implementations results compared to FFT implementation from \[1\], where (A) refers to the polynomial multiplication

[原表](R046-P004-T01.png) · 提取方式 pdf_text

| 行号 | TABLE I: Implementations and (B) the relinearization/key Setup (n, log2 q) | results compared to FFT switching. | implementation from \[1\], Our design (2560, 125) | where (A) refers to the polynomial multiplication FFT \[1\] (4096, 125) |
| --- | --- | --- | --- | --- |
| R046-P004-T01-R001 | Hardware Karatsuba recursions | 3 | 4 | 5 |
| R046-P004-T01-R002 | ALM | 29,718 | 62,202 | 124,978 69,058 |
| R046-P004-T01-R003 | Registers | 76,730 | 155,299 | 309,416 144,747 |
| R046-P004-T01-R004 | Embedded memory | 4,131 | 12,638 | 101,380 8,031,568 |
| R046-P004-T01-R005 | DSPs | 100 | 200 | 400 144 |
| R046-P004-T01-R006 | fmax | 334 MHz | 330 MHz | 321 MHz 100 MHz |
| R046-P004-T01-R007 | Software pre-computation | 531 µs | 385 µs | 270 µs |
| R046-P004-T01-R008 | Hardware accelerator | 583.2 µs | 388.8 µs | 259.2 µs |
| R046-P004-T01-R009 | Software post-computation | 1.35 ms | 931 µs | 710 µs |
| R046-P004-T01-R010 | Total | 2.46 ms | 1.704 ms | 1.24 ms 1.96 ms |
| R046-P004-T01-R011 | Software pre-computation | 343 µs | 212 µs | 135 µs |
| R046-P004-T01-R012 | Hardware accelerator | 583.2 µs | 388.8 µs | 259.2 µs |
| R046-P004-T01-R013 | Software post-computation | 1.35 ms | 931 µs | 710 µs |
| R046-P004-T01-R014 | Total | 2.28 ms | 1.53 ms | 1.104 ms 4.79 ms |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—Somewhat Homomorphic Encryption (SHE) schemes allow to carry out operations on data in the cipher domain. In a cloud computing scenario, personal information can be processed secretly, inferring a high level of conﬁdentiality. Most practical Somewhat Homomorphic Encryption (SHE) schemes require the implementation of fast polynomial arithmetic, that is why hardware accelerators usually target the FFT/NTT algorithm. This paper proposes a co-design hardware/software approach to accelerate SHE using Karatsuba algorithm. Depending on the needs, Karatsuba algorithm allows to implement additional computations to the hardware in order to reduce software computation time. Our accelerator is designed to speed up arithmetic on degree 2560 polynomials with 125 bits coefﬁcients. We provide 3 different approaches: An area efﬁcient design, a balanced design, and a performance-oriented design. Our accelerator performs a polynomial multiplication in respectively 2.46 ms, 1.70 ms and 1.24 ms, and a relinearization operation in 2.28 ms, 1.53 ms and 1.1 ms, while a functionally equivalent design using the FFT \[1\] performs the multiplication in 1.96 ms and the relinearization in 4.79 ms for hardware resources consumption equivalent to the balanced design. 

### PDF 第 1 页

Lattice-based cryptography is gaining interest since it has been demonstrated by C. Gentry in 2009 that it can be used to construct a Fully Homomorphic Encryption (FHE) scheme. With the help of FHE, one can compute any algorithms in the cipher domain. To reduce the size of operands, one can bound the number of achievable multiplications on one ciphertext, and use a Somewhat Homomorphic Encryption (SHE) scheme instead. Most practical encryption schemes are based on related problem, like the Approximate-Great Common Divi- sor (a-GCD) problem \[2\]\[3\], NTRU problem \[4\]\[5\] and Ring- Learning With Error (R-LWE) problem \[6\]\[7\]\[8\]\[9\]\[10\]\[11\]. Due to the relative ﬂexibility of NTRU and R-LWE, re- cent software and hardware implementations target associated schemes. Based on a ring of polynomials, both software and hardware approaches implement fast polynomial arithmetic using the FFT/NTT algorithm \[12\]. Two operations are usually performed by hardware accelerators: the polynomial multipli- cation and the relinearization/key switching. For simple homomorphic algorithms, size of polynomials can 

### PDF 第 1 页

• A complete study of 3 variants of the hardware ac- celerator, an area efﬁcient one, a balanced one and a performance-oriented one. 

### PDF 第 2 页

Karatsuba algorithm is an improvement of the standard polynomial multiplication algorithm which reduces the num- ber of sub-products. Input polynomials A and B of degree n −1 are split into two parts of equivalent size, that is to say n 2 coefﬁcients. Let AH and AL be two polynomials composed respectively by the coefﬁcients of highest degree of A and lowest degree of A. By the same way, one constructs BH and BL. Input polynomials can be expressed as A = AL + AHxn/2 and B = BL + BHxn/2. When multiplying A and B using Karatsuba, the resulting decomposition is given by: 

### PDF 第 2 页

Because ALBL and AHBH are already computed, Karatsuba requires 3 sub-polynomial multiplications instead of 4 in the standard case. To further reduce the polynomial multiplication complexity, Karatsuba can be applied to ALBL, AHBH and (AH + AL)(BH + BL), and so on. The number of times Karatsuba algorithm has been applied recursively is called number of Karatsuba recursions. After several Karatsuba recursions, one has to perform many low degree polynomials multiplication instead of a large polynomial. 

### PDF 第 2 页

The relinearization/key switching operation is a central bottleneck of SHE schemes and is required during each homo- morphic multiplication due to a malformation of the ciphertext after the multiplication. One has to select a parameter ω and split the polynomial to be relinearized/key switched into lw,q = ⌈log2 q/ log2 ω⌉parts. The ﬁrst polynomial is con- structed with the ﬁrst lw,q bits of each coefﬁcient, the second with the following lw,q bits and so on. If we note A ∈Rlw,q q the vector of the sub-polynomials and γ the vector containing the relinearization/key switch keys. The relinearization/key 

### PDF 第 2 页

The complete implementation relies on a hardware/software co-design approach. Figure 2 provides a high level ﬂowchart for the proposed accelerator. Our design has been implemented to work as soon as sub- polynomials are sent to the FPGA. Thus, the transfer la- tency between the software and the hardware is completely hidden by the hardware computations. The accelerator can run into two modes: A standard mode for the polynomial multiplication, and a relinearization/key switch mode for re- linearization/key switching. For this second conﬁguration, the 

### PDF 第 3 页

Fig. 3: Spacial organization of sub-polynomials after 3 Karat- suba pre-recursions, and the link with the spacial organization of sub-polynomials in the previous recursion. 

### PDF 第 3 页

relinearization key is required and must be sent at the same time than the polynomial to be relinearized/key switched. To use embedded resources at their maximum frequency, and especially the DSPs, we set the datapath to 27 bits. Because coefﬁcients are larger than 27 bits, namely 125 bits, each coefﬁcient is split into 5 elements of 27 bits each and are sent one after the other. That implies that all elementary operations, including adders, subtractors and multipliers, are serialized. In the following, we implement Karatsuba with 9 recursions. we propose 3 Karatsuba hardware implementations: an area ef- ﬁcient design with 3 recursions in hardware called Karatsuba- 3; a balanced implementation with 4 recursions in hardware called Karatsuba-4, and a performance-oriented design with 5 recursions in hardware called Karatsuba-5. 

### PDF 第 3 页

Figure 1 provides the high-level view of the architecture of Karatsuba-3. The pre-computation unit is responsible to perform the re- maining 3 pre-computations. Figure 3 shows the outputs of the pre-computation unit. Each rectangle refers to a given sub- polynomial of Karatsuba. As one can see, many outputs are not very efﬁciently used, especially the 8th with only 1 polynomial instead of 8 compared to the best case. To address this issue, the pre-crossbar is responsible to schedule more efﬁciently the sub-polynomials. In our design, the scheduling divides by 2 the number of outputs. Then, the serial polynomial multiplier performs a multiplication on sub-polynomials using the stan- dard multiplication algorithm. For the post-computation, due to the pre-crossbar, one needs to reorder sub-polynomials. To reduce memory usage, instead of implementing a large post- crossbar and then a large post-computation unit, a succession of small post-crossbars and post-computations is implemented, 1 per recursion. 

### PDF 第 3 页

Figure 3 presents the spacial organization of sub- polynomials after 3 Karatsuba pre-recursions, and the link with 

### PDF 第 3 页

the spacial organization of sub-polynomials in the previous recursion. As one can see, to determine the spacial organiza- tion of sub-polynomials for the next recursion, one has just to duplicate twice the spacial organization of sub-polynomials: one time in the same outputs, and one in new outputs. Thus, we generate the Karatsuba pre-crossbar for Karatsuba-4 by reusing the pre-crossbar of Karatsuba-3 two times. As one can see in Figure 3, the south-west area is free of sub-polynomials, which means that the second pre-crossbar will not run half of the time. That is why compared to the Karatsuba-3 schedule, DSPs are used 25% less. For 3 Karatsuba recursions, the DSPs usage is of 84.38%, it decreases to 63.29% for 4 recursions, and 47.46% for 5 recursions. To counterbalance, the post- crossbar for the 4th and 5th iterations are very simple. Figure 4 provides the architecture of Karatsuba-4 design. We do not provide architecture for Karatsuba-5 because it follows the same approach than Karatsuba-4. Instead of just using the pre-crossbar of Karatsuba-3 for Karatsuba-4 and implementing all units, we dupli- cate Karatsuba-3 and then implement additional small units around. Because the pre-computation must be executed in the same entity due to its recursive architecture, we implement all pre-computation in one large unit and then implement the Karatsuba-3 designs without the pre-computation. The addi- tional post-computation is constructed by the same approach than for Karatsuba-3, that is to say a succession of post- crossbars and post-computations. 

### PDF 第 3 页

Table I provides implementation results for the Catapult platform from Microsoft embedding a powerful Altera Stratix V. Our designs are compared to a functionally equivalent design using FFT, that is to say of size 4096 with 125 bits coefﬁcients. In an homomorphic scenario using FV scheme, this set allows to compute small algorithms secretly, that is to say circuits with depth up to 4. The area efﬁcient design with 3 Karatsuba recursions in hardware halves the hardware resources consumption compared to FFT and is two times faster for the relinearization/key switching operation. However, FFT is still better for the polynomial multiplication. For the 

### PDF 第 4 页

TABLE I: Implementations results compared to FFT implementation from \[1\], where (A) refers to the polynomial multiplication and (B) the relinearization/key switching. 

### PDF 第 4 页

Our design FFT \[1\] Setup (n, log2 q) (2560, 125) (4096, 125) Hardware Karatsuba recursions 3 4 5 

### PDF 第 4 页

ALM 29,718 62,202 124,978 69,058 Registers 76,730 155,299 309,416 144,747 Embedded memory 4,131 12,638 101,380 8,031,568 DSPs 100 200 400 144 fmax 334 MHz 330 MHz 321 MHz 100 MHz 

### PDF 第 4 页

balanced design with 4 recursions in hardware, FFT and Karatsuba have equivalent resources consumption, but Karatsuba becomes much more faster, even for the polynomial multiplication. The relinearization/key switching step is 3 times faster and polynomial multiplication 10% faster. For the performance-oriented design with 5 recursions in hardware, area consumption of Karatsuba is twice larger than FFT, but the computation time is further improved. The realinearization/key switching becomes 4 times faster than the FFT solution, and the polynomial multiplication 40% faster. 

### PDF 第 4 页

V. CONCLUSION In this paper, we demonstrate that for homomorphic encryp- tion with multiplicative depth up to 4, Karatsuba algorithm can be a good alternative to FFT/NTT. The study provides 3 architectures for speeding up degree 2560 polynomials multiplication and the relinearization/key switching with co- efﬁcients up to 135 bits, with a software/hardware co-design approach. Proposed architectures perform respectively 3, 4 and 5 Karatsuba pre- and post-recursions, plus the sub-polynomials multiplication. For the ﬁrst design with 3 recursions, the accelerator can per- form a polynomial multiplication in 2.46 ms and a relineariza- tion/key switching in 2.28 ms, which is already competitive compared to FFT/NTT implementation in \[1\] due to the poor ﬂexibility to efﬁciently perform the relinearization/key switch- ing. Remaining Karatsuba implementations keep reducing the computational time, at a cost of doubling hardware resources between each additional recursion. For 5 recursions in hard- ware, the polynomial multiplication is performed in 1.24 ms and the relinearization/key switching in 2.34 ms, which halves computation times compared to the ﬁrst Karatsuba design. Future work will consist on developing a complete demonstra- tor using the provided Karatsuba implementation. 

### PDF 第 4 页

\[1\] T. P¨oppelmann, M. Naehrig, A. Putnam, and A. Macias, “Accelerating homomorphic evaluation on reconﬁgurable hardware,” in Proc. of Cryp- tographic Hardware and Embedded Systems – CHES 2015. Springer, pp. 143–163. \[2\] M. van Dijk, C. Gentry, S. Halevi, and V. Vaikuntanathan, “Fully homomorphic encryption over the integers,” in Proc. of Advances in Cryptology – EUROCRYPT 2010. Springer, pp. 24–43. \[3\] J.-S. Coron, T. Lepoint, and M. Tibouchi, “Scale-invariant fully homo- morphic encryption over the integers,” in Proc. of Public-Key Cryptog- raphy – PKC 2014. Springer, pp. 311–328. \[4\] J. W. Bos, K. Lauter, J. Loftus, and M. Naehrig, “Improved security for a ring-based fully homomorphic encryption scheme,” in Proc. of Cryptography and Coding: 14th IMA International Conference – IMACC 2013. Springer, pp. 45–64. \[5\] Y. Dor¨oz and B. Sunar, “Flattening ntru for evaluation key free ho- momorphic encryption,” Cryptology ePrint Archive, Report 2016/315, 2016. \[6\] Z. Brakerski, C. Gentry, and V. Vaikuntanathan, “(leveled) fully ho- momorphic encryption without bootstrapping,” in Proc. of the 3rd Innovations in Theoretical Computer Science Conference – ITCS 2012, pp. 309–325. \[7\] Z. Brakerski, “Fully homomorphic encryption without modulus switch- ing from classical gapsvp,” in Proc. of Advances in Cryptology – CRYPTO 2012. \[8\] J. Fan and F. Vercauteren, “Somewhat Practical Fully Homomorphic Encryption,” Cryptology ePrint Archive, Report 2012/144, 2012. \[9\] C. Gentry, A. Sahai, and B. Waters, “Homomorphic encryption from learning with errors: Conceptually-simpler, asymptotically-faster, attribute-based,” in Proc. of Advances in Cryptology – CRYPTO 2013, pp. 75–92. \[10\] Z. Brakerski and V. Vaikuntanathan, “Lattice-based fhe as secure as pke,” in Proc. of the 5th Conference on Innovations in Theoretical Computer Science – ITCS 2014. ACM, pp. 1–12. \[11\] A. Khedr, G. Gulak, and V. Vaikuntanathan, “Shield: Scalable homo- morphic implementation of encrypted data-classiﬁers,” Accepted to IEEE Transactions on Computers, 2015. \[12\] J. Pollard, “The Fast Fourier Transform in a Finite Field,” in Mathemat- ics of Computation, 1971, vol. 25, no. 90, pp. 365–374. 

