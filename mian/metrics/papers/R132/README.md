# High-Speed Low-Complexity Architecture for Reed-Solomon Decoders

[PDF](../../../references/RS/R132-2010.pdf) · SHA-256 b91c65b1998af90b56dafe7b408d97cd5d6815c72222ddbeeb13a5c1e132f322

共 5 个表格区域、24 行、130 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R132-P003-T01 · PDF 第 3 页 · Table 1

Table 1

[原表](R132-P003-T01.png) · 提取方式 ocr

| 行号 | Table 1 k | Example for showing iterations of the ME-R algorithm. (@(x) (b(x) 1 (x'xxxxxxx) (xxxxxxx) |
| --- | --- | --- |
| R132-P003-T01-R001 | 1 | 1 (α²,α4,α²,α,0,0,1,0) (α,02,0,0,0,1,0) |
| R132-P003-T01-R002 | 2 | 1 (α²,α4,α²,α,0,0,1,0) (α,α,α²,0,α,α4,0) |
| R132-P003-T01-R003 | 3 | 2 (α,0,α,0,α,α4,0,0) (0,α,α,α,1,α,0) |
| R132-P003-T01-R004 | 4 | 2 (α,α,α²,0,α²,α4,0,0) (α,α²,α4,α,α3,0,0) |

## R132-P005-T01 · PDF 第 5 页 · Table 2

Table 2

[原表](R132-P005-T01.png) · 提取方式 ocr

| 行号 | Table 2 KESarchitecture Criticalpathdelay | Latency Multipliers Adders | Comparison of time and area complexities of various KES designs using the ME algorithm. Time Registers MUXs complexity(1) | chitecturehasashorterlatencyandfewerbasiccells Area complexity(l) | AT complexity | tha AT improvement |
| --- | --- | --- | --- | --- | --- | --- |
| R132-P005-T01-R001 | ME-R(proposed) Tmut+Txor2) | 2t-1 6t-2 3t-1 | 6t 5t+1 7.72 | 12684 | 97921 |  |
| R132-P005-T01-R002 | ME-T \[7\] Tmult+Txor2 | 2t 8t+4 4t+2 | 8t+4 4t+2 7.72 | 18224 | 140689 | 30.4% |
| R132-P005-T01-R003 | ME \[8\]3) 3Tor2+Txnor2+Tmux2 | 10t 8t 8t | 78t+4 40t+2 5.59 | 47736 | 266844 | 63.3% |
| R132-P005-T01-R004 | pDCME \[9\](3) Tinv+Tand2+3Tmux2 | 10t 8t 4t | 54t 20t 4.16 | 35792 | 148895 | 34.2% |
| R132-P005-T01-R005 | DCME \[10\] Tmux4+Tmult+Txor2 | 2t 6t+4 3t+2 | 6t+4 18t+12 9.25 | 16016 | 148148 | 33.9% |
| R132-P005-T01-R006 | S-DCME \[11\] Tmux2+Tmult+Txor2 | 2t 6t 3t | 6t 2t-1 8.71 | 12720 | 110791 | 11.6% |
| R132-P005-T01-R007 | E-DCME \[12\] Tmux2+Tmult+Txor2 | 2t-1 6t 3t | 6t 6t 8.71 | 13248 | 115390 | 15.1% |

## R132-P006-T01 · PDF 第 6 页 · Table 3

Table 3

[原表](R132-P006-T01.png) · 提取方式 ocr

| 行号 | Table3 | 2-input AND |  2-input XOR | 2-input OR | Normalized delay and area of employed standard cells. 2-input XNOR |  2-to-1 MUX | 4-to-1 MUX | DFF | INV |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R132-P006-T01-R001 | delayratio | 1 | 1.12 | 1.16 | 1.12 | 0.99 | 1.53 | 1.54 | 0.19 |
| R132-P006-T01-R002 | arearatio | 1 | 2 | 1 | 2 | 2 | 5 | 4.25 | 0.5 |

## R132-P006-T02 · PDF 第 6 页 · Table 5

Table 5

[原表](R132-P006-T02.png) · 提取方式 ocr

| 行号 | Table5 ME-R architecture and relative BM-based architectures. KES architecture ME-R Critical path delay Tmult+Txor2 | Comparison of time and area complexities of the proposed RiBM \[4\] Tmult+Txor2 | iBM(I) (Blahut) >2(Tmult+Txor2) | 1829 iBM(1) (Berlekamp) >2(Tmult+Txor2) |
| --- | --- | --- | --- | --- |
| R132-P006-T02-R001 | Latency 2t-1 | 2t | 3t | 2t |
| R132-P006-T02-R002 | Time complexity 7.72 | 7.72 | >15.44 | >15.44 |
| R132-P006-T02-R003 | Areacomplexity 12684 | 13400 | 7458 | 11746 |
| R132-P006-T02-R004 | AT complexity 97921 | 103448 | >115152 | >181358 |

## R132-P006-T03 · PDF 第 6 页 · Table 4

Table 4

[原表](R132-P006-T03.png) · 提取方式 ocr

| 行号 | Fig.3 Table 4 KES architecture | ME \[8\] | pDCME \[9\] | Layout view of the proposed RS decoder. Performance comparison with other RS(255,239) decoders. DCME \[10\] | S-DCME \[11\] | E-DCME \[12\] | ME-R (Proposed) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R132-P006-T03-R001 | Technology (μm) | 0.13 | 0.13 | 0.25 | 0.25 | 0.18 | 0.18 |
| R132-P006-T03-R002 | #Gates in KES unit | 102500 | 46200 | 21760 | 17800 | 18000 | 21338 |
| R132-P006-T03-R003 |  | 115500 | 53200 | 42213 |  |  | 27271 |
| R132-P006-T03-R004 | Clock rate (MHz) | 770 | 660 | 200 | 200 | 200 | 375 |
| R132-P006-T03-R005 | Throughput (Mbps) | 6160 | 5280 | 1600 | 1600 | 1600 | 3000 |
| R132-P006-T03-R006 |  | 80 | 80 | 16 | 16 | 15 | 15 |
| R132-P006-T03-R007 |  | 0.060 | 0.114 | 0.141 | 0.173 | 0.123 | 0.195 |

## 正文指标与公式原文

### PDF 第 1 页

SUMMARY This paper presents a high-speed, low-complexity VLSI architecture based on the modiﬁed Euclidean (ME) algorithm for Reed- Solomon decoders. The low-complexity feature of the proposed architec- ture is obtained by reformulating the error locator and error evaluator poly- nomials to remove redundant information in the ME algorithm proposed by Truong. This increases the hardware utilization of the processing ele- ments used to solve the key equation and reduces hardware by 30.4%. The proposed architecture retains the high-speed feature of Truong’s ME algo- rithm with a reduced latency, achieved by changing the initial settings of the design. Analytical results show that the proposed architecture has the smallest critical path delay, latency, and area-time complexity in compari- son with similar studies. An example RS(255,239) decoder design, imple- mented using the TSMC 0.18 μm process, can reach a throughput rate of 3 Gbps at an operating frequency of 375 MHz and with a total gate count of 27,271. key words: channel decoder, modiﬁed Euclidean algorithm, Reed-Solomon codes, VLSI architectures 

### PDF 第 1 页

Reed-Solomon (RS) code possesses an excellent capability of correcting both random and burst errors and is widely used in digital communication and storage systems \[1\], \[3\]. Many RS decoding algorithms and architectures have been proposed \[3\]–\[14\]. A syndrome-based RS decoder generally consists of three main blocks: the syndrome computation (SC) unit, the key equation solver (KES) unit, and the Chien search and error evaluation (CSEE) unit. The KES unit used to ﬁnd the error locator and error evaluator polynomials is the most critical part in the de- sign of RS decoders. The key equation is generally solved by employing the Berlekamp-Massey (BM) algorithm \[2\]– \[4\], \[18\] or the modiﬁed Euclidean (ME) algorithm \[5\]–\[14\]. Compared to the architecture derived based on the ME al- gorithm, the BM architecture is conventionally thought of as being irregular and having a longer critical path delay, although it uses simpler computations to ﬁnd the error lo- cator polynomial. Criticisms of the irregular architecture and longer delay of the BM algorithm have recently sub- sided due to the development of the reformulated inversion- less BM (RiBM) architecture \[4\]. For a t-error-correcting RS code, the RiBM architecture is made up of 3t + 1 identi- cal basic cells with a critical path delay of Tmult+Tadd, where Tmult and Tadd denote the delays of the ﬁnite-ﬁeld multiplier 

### PDF 第 1 页

(FFM) and adder, respectively. The architecture based on the conventional ME algo- rithm \[5\] is regular, but the hardware cost is high due to the required degree computation and comparison circuit. High- speed ME architectures using pipelined multipliers to re- duce the critical path delay were presented in \[8\] and \[9\]. However, the architectures are not area-eﬃcient and require a larger number of clock cycles to solve the key equation. Truong et al. \[6\] presented a fast decoding algorithm based on the ME algorithm together with the BM algorithm to re- move the need for degree computation. The corresponding architecture \[7\] has a simple control circuit and can operate at high data rates with a critical path delay of Tmult + Tadd. The main drawback of this architecture is its high hard- ware requirement of 4t + 2 basic cells. Recently, Baek and Sunwoo presented a low-complexity architecture using the degree computationless modiﬁed Euclidean (DCME) al- gorithm \[10\]. Their following studies \[11\], \[12\] further re- duced the hardware requirement to 3t basic cells and short- ened the latency to 2t −1 clock cycles for solving the key equation. However, there is an extra 2-to-1 multiplexer de- lay in the critical path, which is longer than that presented in \[7\]. In this work, we reformulate Truong’s ME algorithm in \[6\] and then propose a high-speed, low-complexity archi- tecture for the RS decoder design. The hardware complex- ity is reduced by improving the hardware utilization of the basic cells using the reformulated ME algorithm. With the proposed high-utilization arrangement scheme, we can re- duce the number of required basic cells in \[7\] from 4t + 2 to 3t −1. Compared to the results in \[12\], the proposed architecture has a simpler control circuit and can achieve a higher clock rate with a shorter critical path delay of Tmult + Tadd. Moreover, we change the initial settings in the proposed architecture to save one iteration when solving the key equation. One fewer iteration potentially lowers the hardware requirement for some speciﬁc applications, such as the area-eﬃcient design in \[14\]. Note that the proposed architecture can operate at a speed comparable to that of the RiBM architecture, with one fewer iteration and lower hardware requirements. Experimental results show that the prototype circuit, targeting RS(255,239) decoder, can oper- ate at 375 MHz with a total gate count of 27,271 based on the TSMC 0.18 μm process. The rest of this paper is organized as follows. Section 2 reviews the background information and describes the re- formulated Truong’s ME algorithm. Section 3 presents the 

### PDF 第 1 页

Copyright c⃝2010 The Institute of Electronics, Information and Communication Engineers 

### PDF 第 2 页

LU and SHIEH: HIGH-SPEED LOW-COMPLEXITY ARCHITECTURE FOR REED-SOLOMON DECODERS 1825 

### PDF 第 2 页

proposed high-speed, low-complexity RS decoder design. The performance evaluation and comparisons with related work are shown in Sect. 4. Section 5 concludes this work. 

### PDF 第 2 页

2. Background and Reformulated ME Algorithm 

### PDF 第 2 页

This section gives a brief review of the fast ME algorithm presented by Truong et al. \[6\], which is denoted as the ME-T algorithm hereafter. Then, we describe how to reformulate the ME-T algorithm to reduce the hardware resources and change the initial settings to shorten the latency required for solving the key equation. 

### PDF 第 2 页

Let S (x) = s0 + s1x + . . . + s2t−1x2t−1 denote the syndrome polynomial, where si, 0 ≤i ≤2t −1, are the computed syndrome values. Given S (x), the error locator polynomial Λ(x) and the error evaluator polynomial Ω(x) can be ob- tained using the ME algorithm or the BM algorithm to solve the key equation: 

### PDF 第 2 页

The proposed architecture is based on the reformulated ME-T algorithm described later. For completeness, we brieﬂy review the ME-T algorithm \[6\] below. Based on the ME algorithm, Truong et al. presented a new decoding al- gorithm by combining the mechanism of the BM algorithm to avoid polynomial division and ﬁeld element inversion in conventional Euclidean \[1\] and BM \[2\] algorithms, respec- tively. Given an additional variable l, which is used in the BM algorithm, the ME-T algorithm is stated as follows: 

### PDF 第 2 页

If u  0 and 2l ≤k, then Ω(a)(x) = Ω(b)(x), Λ(a)(x) = Λ(b)(x), l = k+1−l; (6) Ω(b)(x) = Ω(c)(x), Λ(b)(x) = Λ(c)(x); (7) 

### PDF 第 2 页

In the algorithm, the superscripts a and b denote the pre- vious and current states of polynomials, respectively. For example, Ω(a)(x) is the dividend polynomial and Ω(b)(x) is the corresponding divisor polynomial in each iteration. The superscript c in (5) represents the intermediate result of the polynomial. The variables u and v are the (2t)th coeﬃcients, 

### PDF 第 2 页

i.e., leading coeﬃcients, of Ω(b)(x) and Ω(a)(x), respectively. The basic idea of this algorithm is to produce a zero coeﬃ- cient at the x2t term of Ω(c)(x) by performing (3), (4), and (5) in each iteration. As a result, the ME-T algorithm elim- inates the degree computation and comparison in conven- tional ME algorithms \[5\], \[8\]. Note that the condition u  0 and 2l ≤k is checked in (6) to avoid producing leading zero coeﬃcients for both Ω(a)(x) and Ω(b)(x) in the next iteration. This implies that the zero polynomial will not appear when performing (5). After 2t iterations, the desired Ω(b)(x) and Λ(b)(x) are obtained simultaneously. 

### PDF 第 2 页

From the ME-T algorithm, the length of consecutive zero coeﬃcients of Ω(b)(x) grows incrementally, starting from the constant term, as the iterations proceed. Since the zero co- eﬃcients are not used in later iterations, they can be dis- carded. Before describing how to reformulate the ME-T algorithm for eﬃcient hardware implementation, we intro- duce two properties, which are helpful for removing the re- dundant zero coeﬃcients. For clarity, we use the notations ˜Ω(x) and ˜Λ(x) here- after to denote the error evaluator and error locator poly- nomials, respectively, in the conventional ME algorithm \[5\] to distinguish them from those in the ME-T algorithm. As stated in \[5\] and \[15\], the following two properties hold dur- ing the iterations of the conventional ME algorithm. Note that except the ﬁrst leading zero coeﬃcient of the polyno- mials, the following zero coeﬃcients, if any, are reserved for the next iteration; therefore, only one leading zero coef- ﬁcient is removed in each iteration. 

### PDF 第 2 页

Property 1: Since the sum of the degrees of ˜Ω(a)(x) and ˜Ω(b)(x) is decreased by one at each iteration, the following equation holds at the beginning of the k-th iteration: 

### PDF 第 2 页

Property 2: The sum of the degrees of ˜Ω(a)(x) and ˜Λ(b)(x) remains constant during the iterations of the conventional ME algorithm. It was stated in \[15\] that: 

### PDF 第 2 页

From the ME-T algorithm, one can show that the degrees of Ω(b)(x) and Λ(b)(x) are 2t −1 and k, respectively, at the beginning of the k-th iteration for 0 ≤k ≤2t. Together with Properties 1 and 2, we can derive the following equation: 

### PDF 第 2 页

This implies that the left-shift operation (3) has the same ef- fect on both Ω(b)(x) and Λ(b)(x) during the iterations of the ME-T algorithm. That is, Ω(b)(x) and Λ(b)(x) can be repre- sented as: 

### PDF 第 2 页

Ω(b)(x) = xp(k) ˜Ω(b)(x) and Λ(b)(x) = xp(k) ˜Λ(b)(x), (11) 

### PDF 第 3 页

where p(k) ≥0. Thus, Ω(b)(x) consists of p(k) consecutive zero coeﬃcients, starting from the constant term, at the be- ginning of the k-th iteration. The p(k) terms can be treated as redundant information, which can be removed with no information loss. The degree of ˜Λ(b)(x) is no more than t during each iteration because it is a non-decreasing value and is equal to t at the end of 2t iterations \[5\]. This implies that p(k) ≥k −t; therefore, we can derive the following equation: 

### PDF 第 3 页

Note the value of p(2t) is equal to t. Knowing that there are p(k) consecutive zero coeﬃcients, we deﬁne a new poly- nomial ˆΩ(*)(x) as the concatenation of the two polynomials Ω(*)(x) and Λ(*)(x): 

### PDF 第 3 页

The notation ˆΩ(*)(x) is used to represent ˆΩ(a)(x) or ˆΩ(b)(x) when appropriate. According to (12), one can show that the useful information of Ω(b)(x) and Λ(b)(x), i.e, ˜Ω(b)(x) and ˜Λ(b)(x), respectively, does not overlap during iterations. In other words, the coeﬃcients of Ω(b)(x) overwritten by those of Λ(b)(x) in the reformulated algorithm are the redundant zero coeﬃcients mentioned above. Therefore, the concate- nated polynomial ˆΩ(x) is enough to ﬁnd the error locator and error evaluator polynomials. From (13), the degrees of ˆΩ(a)(x) and ˆΩ(b)(x) are 3t + 1 and 3t, respectively, because deg(Ω(a)(x)) = 2t and deg(Ω(b)(x)) = 2t −1. Since the syndrome polynomial S (x) is available be- fore performing the ME-T algorithm, we can use the com- puted results of the ﬁrst iteration as its initial settings to save one iteration. This implies that the total number of iterations required to solve the key equation can be reduced from 2t to 2t −1. The beneﬁt of reducing the number of iterations by one is described later in the performance evaluation. Using the deﬁned concatenated polynomial ˆΩ(x) together with the initial settings, the reformulated ME-T algorithm, denoted as the ME-R algorithm, is proposed below: 

### PDF 第 3 页

ˆΩ(b)(x) = x ˆΩ(b)(x); (15) u = ˆΩ(b) 3t+1, v = ˆΩ(a) 3t+1; (16) ˆΩ(c)(x) = u ˆΩ(a)(x) + v ˆΩ(b)(x); (17) If u  0 and 2l ≤k, then ˆΩ(a)(x) = ˆΩ(b)(x), l = k + 1 −l; (18) ˆΩ(b)(x) = ˆΩ(c)(x); (19) 

### PDF 第 3 页

Note that the symbol s2t−1 is the leading coeﬃcient of the syndrome polynomial S (x), and that the initial settings in (14) can be easily obtained in the hardware implementa- tion. At the end of the ME-R algorithm, the coeﬃcients of the output ˆΩ(b) i for t ≤i ≤2t and 2t+1 ≤i ≤3t, respectively, represent the desired error locator and error evaluator poly- nomials, which are the same as the useful information of Λ(b)(x) and Ω(b)(x) derived from the ME-T algorithm. Com- pared to the original ME-T algorithm, the presented ME-R algorithm signiﬁcantly reduces the corresponding hardware requirement without degrading the operation speed, as de- scribed later. Moreover, a simple example is given below to demonstrate the proposed ME-R algorithm. 

### PDF 第 3 页

Example: Consider a 2-error-correcting RS(7,3) code over GF(23), which is constructed by the primitive polynomial x3 + x + 1 with a primitive element α. Let the generator polynomial and the transmitted information polynomial be G(x) = x4 + α3x3 + x2 + αx + α and D(x) = α2x2 + α5x + α2, respectively. According to the systematic encoding, the corresponding codeword C(x) can be derived as C(x) = α2x6 + α5x5 + α2x4 + α3x3 + α5x2. Assume the error poly- nomial is E(x) = α5x5 + αx3, the received word can be ex- pressed as R(x) = C(x) + E(x) = α2x6 + α2x4 + x3 + α5x2. Then, we can calculate the syndrome polynomial S (x) = α3x3 + α4x2 + α3x + α6. Table 1 shows the initial conditions and the computed values in each iteration of the proposed ME-R algorithm. In this table, we use the n-tuple repre- sentation to denote a polynomial with degree n −1. For instance, (α4, α3, α6, 0, 0, 1, 0) represents the coeﬃcients of ˆΩ(b)(x) scanning from the high-order term. After 3 itera- tions, i.e., k = 4, the error locator polynomial and the error evaluator polynomial are computed as α4x2 + α5x + α3 and α3x + α2, respectively. Finally, we can ﬁnd the error lo- cations α3 and α5 by the Chien search and use the Forney algorithm to obtain the corresponding error values α and α5, respectively. 

### PDF 第 3 页

3. Proposed High-Speed, Low-Complexity Architec- ture 

### PDF 第 4 页

LU and SHIEH: HIGH-SPEED LOW-COMPLEXITY ARCHITECTURE FOR REED-SOLOMON DECODERS 1827 

### PDF 第 4 页

3.1 Basic Cell Design and Boundary Cell Simpliﬁcation 

### PDF 第 4 页

From (15)–(19) of the ME-R algorithm, the basic cell design is shown in Fig. 1 (a), in which ˆΩi denotes the coeﬃcient of the i-th term of ˆΩ(x); u and v are the leading coeﬃcients of ˆΩ(b)(x) and ˆΩ(a)(x), respectively. The control signal w is used to determine the previous state ˆΩ(a)(x) for the next iteration, as shown in (18). The critical path delay of the basic cell is equal to Tmult + Tadd, which is independent of t. Since ˆΩ(c) 3t+1 in (17) is always reduced to zero, there is no need to store this value. As a result, the circuit used to up- date ˆΩ(b) 3t+1 can be removed and the basic cell is further sim- pliﬁed to include only one register and one multiplexer for updating ˆΩ(a) 3t+1. Figure 1 (b) depicts the simpliﬁed boundary 

### PDF 第 4 页

Fig. 1 (a) Basic cell (PE). (b) SBC0: Simpliﬁed basic cell combined with the control circuit. (c) SBC1: Simpliﬁed cell for storing and updating ˆΩ(a) 1 and ˆΩ(b) 1 . 

### PDF 第 4 页

cell, denoted as SBC0, which includes the simpliﬁed basic cell to ﬁnd ˆΩ(a) 3t+1, the (3t + 1)th term of ˆΩ(a)(x), and the con- trol circuit adopted to check whether the conditions u  0 and 2l ≤k are satisﬁed. The control unit includes a counter for the variable k and a circuit for checking the conditions. When the conditions u  0 and 2l ≤k are satisﬁed, the control signal w is set to 1; otherwise w = 0. Techniques such as those used in \[4\] and \[16\] can be employed to de- sign the control unit so that it does not dominate the overall critical path delay of decoders for RS codes of practical in- terest. Hence, the circuit of checking these two conditions is simpler than those designed with the ﬁnite state machines presented in \[9\] and \[19\]. Moreover, using the new initial settings in (14), the constant terms ˆΩ(a) 0 and ˆΩ(b) 0 remain zero at each iteration; therefore, the cell for updating and storing ˆΩ(a) 0 and ˆΩ(b) 0 can be eliminated. The condition that ˆΩ(a) 0 = ˆΩ(b) 0 = 0 always holds can be further applied to simplify the circuit for updating ˆΩ(a) 1 and ˆΩ(b) 1 , described as follows: First, ˆΩ(b) 0 = 0 implies that ˆΩ(b) 1 = u ˆΩ(a) 1 in each iteration. From (18), the updated value of ˆΩ(a) 1 for the next iteration can thus be assigned as w ˆΩ(b) 0 + ¯w ˆΩ(a) 1 = ¯w ˆΩ(a) 1 , where ¯w denotes the complement of the 1-bit control signal w. Secondly, the data width of the associated register and multiplexer required for updating ˆΩ(a) 1 is only one bit as the initial value of ˆΩ(a) 1 is either 0 or 1, depending on whether s2t−1 is zero or not. This in turn indicates that the circuit used to update ˆΩ(b) 1 can be also simpliﬁed because of ˆΩ(b) 1 = u ˆΩ(a) 1 . Thirdly, the hardware requirement of this simpliﬁed cell is much smaller than that of the basic cell because no multiplier is needed for updating ˆΩ(a) 1 and ˆΩ(b) 1 . Figure 1 (c) shows the corresponding simpliﬁed cell, denoted as SBC1, in which the symbol ˆΩ(a) 1,LSB denotes the least signiﬁcant bit (LSB) of ˆΩ(a) 1 . 

### PDF 第 4 页

3.2 High-Speed, Low-Complexity Architecture 

### PDF 第 4 页

Figure 2 depicts the proposed architecture with its initial val- ues indicated in rectangular boxes inside the basic cells, de- noted as PE for short. The architecture consists of 3t −1 basic cells together with two boundary cells, as shown in Fig. 1 (b) and Fig. 1 (c). The values in parentheses within the upper registers of PEs are the initial settings of ˆΩ(a)(x) for s2t−1  0 and those outside the parentheses are for s2t−1 = 0, 

### PDF 第 5 页

as deﬁned in (14). The three control signals, u, v, and w, are broadcasted to all the PE cells. Note that global control signals are inevitable in this kind of KES design. As the iterations proceed, the coeﬃcients of ˆΩ(a)(x) and ˆΩ(b)(x) are shifted to the left and updated based on the values of control signals. After 2t −1 iterations, the desired error locator and error evaluator polynomials are obtained in PEi for t −2 ≤i ≤2t −2 and 2t −1 ≤i ≤3t −2, respectively, at the same time. The results can be directly used in the Forney algorithm \[1\] to compute the error values. The ar- chitecture designed based on the proposed ME-R algorithm can operate at very high speeds with a signiﬁcant reduction in the number of building cells. One iteration is saved as compared to that in \[7\] developed from the original ME-T algorithm \[6\]. 

### PDF 第 5 页

4. Performance Evaluation and Comparison 

### PDF 第 5 页

This section shows the performance evaluation of our devel- opment and comparisons with related work. For the analyt- ical results, we used the RS(255,239) decoder, one of the most popular designs in practical applications, as the exam- ple design to demonstrate the eﬀectiveness of the proposed work. 

### PDF 第 5 页

4.1 Complexity Analysis 

### PDF 第 5 页

Table 2 lists the area and time complexities of various KES designs derived from the ME algorithm. From Table 2, the proposed architecture has the smallest critical path delay (Tmult + Txor2) and latency (2t −1 clock cycles) as compared with those of related studies \[7\], \[10\]–\[12\]. Note that the symbol Txor2 represents the delay time of a 2-input XOR gate, which is the same as the delay time Tadd of ﬁnite-ﬁeld addition. The reduced critical path delays in \[8\] and \[9\] were obtained using pipelined multipliers, which result in the highest hardware complexity and latency. Excluding the control circuit, the proposed ME-R architecture consists of 6t −2 multipliers, 3t −1 adders, 6t registers, and 5t + 1 mul- tiplexers (3t multiplexers are used with the control signal w 

### PDF 第 5 页

Table 2 Comparison of time and area complexities of various KES designs using the ME algorithm. 

### PDF 第 5 页

(1) The values are estimated in ﬁnite ﬁeld GF(28) constructed from the primitive polynomial x8 + x4 + x3 + x2 + 1. Note that t = 8 is used to calculate the area complexity. (2) TGn notes the delay time of a logic cell G with n inputs. Note that Txor2 is equal to Tadd. (3) Designs using pipelined multipliers to reduce the critical path delay. 

### PDF 第 5 页

to determine ˆΩ(a) i , one multiplexer is employed in SBC1 cell to update ˆΩ(b) 1 , and the remaining 2t multiplexers are used for initializing the upper register in the leftmost 2t cells, as indicated in Fig. 2). Compared to the design in \[11\], the pro- posed design can operate faster with comparable hardware requirement. Note that the hardware requirement of a mul- tiplier is much higher than that of a multiplexer. To further verify the eﬀectiveness of the proposed de- sign, we used the cell library information in \[17\] to analyze the resulting area and time complexities of the various KES designs in GF(28), assuming that a widely used primitive polynomial x8 + x4 + x3 + x2 + 1 is adopted to construct the ﬁeld. For simplicity, the cell delay and area require- ment of each cell are normalized with respect to those of the 2-input AND gate as given in Table 3. The compiled results including the area-time (AT) complexity and improvement are shown in the right half of Table 2. The AT improve- ment is deﬁned as (AT2 −AT1)/AT2, where AT2 and AT1 denote the AT complexity of the related work and ours, re- spectively. For a fair comparison, we used the same kind of parallel FFM, as presented in \[8\], for each design. Note that Lee \[8\] further pipelined the parallel FFM into 3 stages to reduce the critical path delay, with an over- head of 23 pipelined ﬂip-ﬂops. Since his following study \[9\] did not show the detailed structure of the 2-stage pipelined FFM, we suppose that the same kind of FFM was used, but with only 15 pipelined ﬂip-ﬂops. The critical path delay and the area requirement of the non-pipelined FFM, em- ployed in the proposed architecture, can be estimated as Tmult = Tand2 + 5Txor2 and Amult = 64Aand2 + 77Axor2, re- spectively. Note that the widths of ﬁnite-ﬁeld adders, reg- isters, and multiplexers listed in Table 2 are 8 bits, and the value of t is set to 8 for area complexity estimation of prac- tical applications (0 ≤t ≤8). From Table 2, we can see that the proposed architecture greatly reduces the derived AT complexity compared to those of the related works. In particular, the proposed architecture provides a 30.4% im- provement in AT complexity compared to the design in \[7\], which uses the ME-T algorithm. Note that the proposed ar- chitecture has a shorter latency and fewer basic cells than 

### PDF 第 6 页

LU and SHIEH: HIGH-SPEED LOW-COMPLEXITY ARCHITECTURE FOR REED-SOLOMON DECODERS 1829 

### PDF 第 6 页

Table 3 Normalized delay and area of employed standard cells. 

### PDF 第 6 页

4.2 Experimental Results and Comparisons 

### PDF 第 6 页

Based on the proposed architecture, an RS(255,239) de- coder was coded in Verilog language and synthesized us- ing Synopsys tools based on TSMC 0.18 μm 1.8 V CMOS technology. The post-layout simulation shows that our de- coder design can operate at 375 MHz with a total gate count of 27,271. The layout view of the proposed RS(255,239) decoder designed with a ﬁrst-in ﬁrst-out (FIFO) buﬀer for storing input symbols is shown in Fig. 3, which has a core size of about 0.68 × 0.68 mm2. Table 4 shows comparisons between our design and those of related studies. To con- sider the scaling eﬀect of fabrication technology, we adopt the deﬁnition of technology scaled normalized throughput rate (TSNT) in \[14\] as 

### PDF 第 6 页

Table 5 Comparison of time and area complexities of the proposed ME-R architecture and relative BM-based architectures. 

### PDF 第 6 页

(1) The hardware complexity and path delay are estimated in \[4\]. (2) A multiplexer has much smaller hardware complexity than a multiplier does. 

### PDF 第 6 页

TSNT = (Throughput rate)×(Tech./0.13 μm)/# Gates. 

### PDF 第 6 页

As can be seen from the table, the proposed design has the best TSNT for the KES unit. Compared with the latest de- sign \[11\], the proposed design can achieve about 12.7% im- provements in the TSNT index. Note that the comparison of the total gate counts of decoders was made by excluding the FIFO required to buﬀer input symbols for error correction. In addition, the total gate count of the SC and CSEE units in \[8\] and \[9\] are slightly more than ours since their designs need extra pipelined registers and a pipelined multiplier in the CSEE unit to operate at higher clock rates. Compared to the RiBM architecture, the proposed ME-R architecture possesses one fewer iteration and lower hardware requirement with the same critical path delay, as shown in Table 5. The main diﬀerences between these two architectures are the opposite data ﬂow and diﬀerent initial settings. The opposite data ﬂow comes from the fact that the ME algorithm processes the polynomials starting from the term with the highest degree, while the RiBM algorithm is from the one with lowest degree. More importantly, the new initial values of the ME-R algorithm can be manipu- lated to reduce the number of iterations and to further sim- plify the boundary cells of the corresponding architecture. In contrast, the number of iterations of the RiBM algorithm is hard to directly reduce to 2t −1 because complicated op- erations are required for computing the new initial setting, which will result in high area overhead. Even though the boundary cell in the RiBM architecture could be simpli- ﬁed, the total required basic cells are more than those of the ME-R architecture. In consequence, the proposed ME-R algorithm leads to a high-speed, low-complexity architec- ture. For completeness, Table 5 lists the information of area and time complexities of related architectures developed by applying the concept of the inversionless BM (iBM) algo- rithm in \[20\] to the typical BM algorithms in \[21\] and \[22\]. Note that the hardware complexity and the path delay esti- mation of these two iBM architectures were derived in \[4\]. We choose the two iBM architectures because their design 

### PDF 第 7 页

constraints are similar to ours. Although the two iBM ar- chitectures take a smaller hardware resource than ours, they demand a much larger critical path delay and longer latency for solving the key equation. Table 5 reveals that the pro- posed ME-R architecture has the shortest latency and the smallest AT complexity. Since the proposed architecture is a regular array struc- ture, we can apply the folding technique to develop an area- eﬃcient architecture, which consist of about ⌈(6t −2)/f⌉ multipliers, ⌈(3t −1)/f⌉adders, 6t registers, and 2t + 2 + ⌈(3t−1)/f⌉multiplexers, where ⌈⌉denotes the ceiling func- tion and f is the folding factor. Compared with the architec- ture in \[14\] which requires ⌈8t/f⌉multipliers, ⌈4t/f⌉adders, 8t registers, and ⌈8t/f⌉multiplexers, the proposed folded architecture has lower hardware complexity with a compa- rable operating speed. The proposed folded architecture is also more cost-eﬀective than the pipeline recursive struc- tures in \[13\] and \[19\] if the pipelined multipliers used in their work are also employed in our design. 

### PDF 第 7 页

This paper presented a high-speed, low-complexity VLSI ar- chitecture based on the proposed ME-R algorithm and eval- uated its performance for an RS(255,239) decoder design. The proposed architecture can reduce hardware by 30.4% as compared to that developed using the original ME-T al- gorithm without sacriﬁcing throughput. We also showed how to shorten the latency when solving the key equa- tion using the proposed architecture. Experimental results demonstrated the eﬀectiveness of the developed algorithm and VLSI architecture. The proposed architecture is well suited for high-speed low-complexity RS decoder design. 

### PDF 第 7 页

\[1\] S.B. Wicker and V.K. Bhargava, Reed-Solomon Codes and Their Applications, IEEE Press, New York, 1994. \[2\] J.L. Massey, “Shift-register synthesis and BCH decoding,” IEEE Trans. Inf. Theory, vol.IT-15, no.1, pp.122–127, Jan. 1969. \[3\] H.C. Chang, C.B. Shung, and C.Y. Lee, “A Reed-Solomon product- code (RS-PC) decoder chip for DVD applications,” IEEE J. Solid- State Circuits, vol.36, no.2, pp.229–238, Feb. 2001. \[4\] D.V. Sarwate and N.R. Shanbhag, “High-speed architectures for Reed-Solomon decoders,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol.9, no.5, pp.641–655, Oct. 2001. \[5\] H.M. Shao, T.K. Truong, L.J. Deutsch, J.H. Yuen, and I.S. Reed, “A VLSI design of a pipeline Reed-Solomon decoder,” IEEE Trans. Comput., vol.C-34, no.5, pp.393–402, May 1985. \[6\] T.K. Truong, J.H. Jeng, and T.C. Cheng, “A new decoding algorithm for correcting both erasures and errors of Reed-Solomon codes,” IEEE Trans. Commun., vol.51, no.3, pp.381–388, March 2003. \[7\] Y.W. Chang, T.K. Truong, and J.H. Jeng, “VLSI architecture of modiﬁed Euclidean algorithm for Reed-Solomon code,” ELSEVIER J. Inform. Sciences, vol.155, pp.139–150, May 2003. 

### PDF 第 7 页

\[8\] H. Lee, “High-speed VLSI architecture for parallel Reed-Solomon decoder,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol.11, no.2, pp.288–294, April 2003. \[9\] S. Lee, H. Lee, J. Shin, and J.S. Ko, “A high-speed pipelined degree-computationless modiﬁed Euclidean algorithm architecture for Reed-Solomon decoder,” Proc. IEEE Int. Symp. Circuits Syst. (ISCAS’2007), pp.901–904, May 2007. \[10\] J.H. Baek and M.H. Sunwoo, “New degree computationless mod- iﬁed Euclidean algorithm and architecture for Reed-Solomon de- coder,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol.14, no.8, pp.915–920, Aug. 2006. \[11\] J.H. Baek and M.H. Sunwoo, “Simpliﬁed degree computationless modiﬁed Euclid’s algorithm and its architecture,” Proc. IEEE Int. Symp. Circuits Syst. (ISCAS’2007), pp.905–908, May 2007. \[12\] J.H. Baek and M.H. Sunwoo, “Enhanced degree computationless modiﬁed Euclid’s algorithm for Reed-Solomon decoders,” IET Elec- tronics Letter, vol.43, no.3, pp.175–176, Feb. 2007. \[13\] H. Lee, “A high-speed low-complexity Reed-Solomon decoder for optical communications,” IEEE Trans. Circuits Syst. II, Express Briefs, vol.52, no.8, pp.461–465, Aug. 2005. \[14\] H.Y. Hsu, A.Y. Wu, and J.C. Yeo, “Area-eﬃcient VLSI design of Reed-Solomon decoder for 10 GBase-LX4 optical communication systems,” IEEE Trans. Circuits Syst. II, Express Briefs, vol.43, no.4, pp.1019–1027, Nov. 2006. \[15\] R.J. McEliece, The Theory of Information and Coding: A Math- ematical Framework for Communication, Addison-Wesley, MA, 1977. \[16\] C.H. Wu, C.M. Wu, M.D. Shieh, and Y.T. Hwang, “High-speed, low-complexity systolic designs of novel iterative division algo- rithms in GF(2m),” IEEE Trans. Comput., vol.53, no.3, pp.375–380, March 2004. \[17\] Artisan Components, TSMC 0.18-μm Process 1.8-Volt SAGE-XTM 

### PDF 第 7 页

Standard Cell Library Databook, Sunnyvale, CA, 2003. \[18\] W. Liu, J. Rho, and W. Sung, “Low-power high-throughput BCH error correction VLSI design for multi-level cell NAND ﬂash mem- ories,” Proc. IEEE Workshop on Signal Process. Syst. (SIPS ’06), pp.303–308, Oct. 2006. \[19\] B. Yuan, Z.F. Wang, L. Li, M.L. Gao, J. Sha, and C. Zhang, “Area-eﬃcient Reed-Solomon decoder design for optical communi- cations,” IEEE Trans. Circuits Syst. II, Express Briefs, vol.56, no.6, pp.469–473, June 2009. \[20\] I.S. Reed, M.T. Shih, and T.K. Truong, “VLSI design of inverse- free Berlekamp–Massey algorithm,” Proc. Inst. Elect. Eng., pt. E, vol.138, pp.295–298, Sept. 1991. \[21\] R.E. Blahut, Theory and Practice of Error-Control Codes, Reading, Addison-Wesley, MA, 1983. \[22\] E.R. Berlekamp, Algebraic Coding Theory, McGraw-Hill, New York, 1968. (revised ed.—Laguna Hills, Aegean Park, CA, 1984). 

### PDF 第 7 页

Yung-Kuei Lu received the B.S. and M.S. degree in electrical engineering from Na- tional Cheng Kung University, Taiwan, in 2000 and 2005 respectively. He is pursuing his Ph.D. degree in National Cheng Kung Univer- sity, Taiwan, since 2005. His research inter- ests include VLSI implementation in digital sig- nal processing architectures and error control coding. 

### PDF 第 8 页

LU and SHIEH: HIGH-SPEED LOW-COMPLEXITY ARCHITECTURE FOR REED-SOLOMON DECODERS 1831 

### PDF 第 8 页

Ming-Der Shieh received the B.S. degree in electrical engineering from National Cheng Kung University, in 1984, the M.S. degree in electronic engineering from National Chiao Tung University, Taiwan, in 1986, and the Ph.D. degree in electrical engineering from Michigan State University, East Lansing, in 1993. From 1988 to 1989, he was an engineer at United Mi- croelectronic Corporation, Taiwan. From 1993 to 2002, he was with the faculty of Department of Electronic Engineering, National Yunlin Uni- versity of Science & Technology. He received the teaching award from NYUST in 1998 and was the department chairman from 1999 to 2002. Since 2002, he has been with the Department of Electrical Engineering, National Cheng Kung University, where he is currently a professor. His research interests include VLSI design and testing, VLSI for signal pro- cessing, digital communication, and computer-aided design. He was a gen- eral co-chair and program co-chair of Asian Test Symposium in 2004 and 2009, respectively, and is the chair of Tainan Chapter of IEEE Circuits and Systems from 2009 to 2010. 

