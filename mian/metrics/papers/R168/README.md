# A Low-Latency Hardware Architecture Design for Five-Error-Correcting Reed--Solomon Decoder

[PDF](../../../references/RS/R168-2026.pdf) · SHA-256 fc5e1fcb411a67732e34bcd4fe2e4dc15873da0b4ca38a0cee8fde2c4e433ca5

共 2 个表格区域、23 行、72 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R168-P004-T01 · PDF 第 4 页 · Table I

TABLE I

[原表](R168-P004-T01.png) · 提取方式 ocr

| 行号 | 列1 | TABLEI OMPARISONOFCOMPUTATIONALCOMPLEXITYANDAREAFOR PROPOSEDKESMODULEBEFOREANDAFTEROPTIMIZATION Adders | Multipliers | Area(μm²) | Gatest |
| --- | --- | --- | --- | --- | --- |
| R168-P004-T01-R001 | DirectComputation ofEq.(4) | 359 | 345 | 38948 | 103037 |
| R168-P004-T01-R002 | OptimizationviaAlg.1 | 203 | 210 | 24550 | 64947 |
| R168-P004-T01-R003 | Reduction | 43.5% | 39.1% | 37.0% | 37.0% |

## R168-P005-T01 · PDF 第 5 页 · Table II

TABLE II

[原表](R168-P005-T01.png) · 提取方式 ocr

| 行号 | Decoder | TABLEⅡI SYNTHESIS RESULTS Proposed | CS-RiBM \[7\] | mePiBM\[15\] |
| --- | --- | --- | --- | --- |
| R168-P005-T01-R001 | SC | 10,500 | 10,500 | 10,500 |
| R168-P005-T01-R002 | KES | 24,550 | 20,604 | 15,983 |
| R168-P005-T01-R003 | Area CSEE | 52,752 | 70,173 | 84,056 |
| R168-P005-T01-R004 | (μm²) FIFO | 12930 | 41,951 | 41,951 |
| R168-P005-T01-R005 |  | 100,732 | 143,370 | 152,631 |
| R168-P005-T01-R006 |  | -29.7% | +0.0% | +6.5% |
| R168-P005-T01-R007 | Total Gates | 266,487 | 379,286 | 403,785 |
| R168-P005-T01-R008 | (#NAND gates) | -29.7% | +0.0% | +6.5% |
| R168-P005-T01-R009 | MaxFrequency | 826 | 855 | 752 |
| R168-P005-T01-R010 | fmax (MHz) | -3.4% | +0.0% | -12.1% |
| R168-P005-T01-R011 |  | 4 | 12 | 12 |
| R168-P005-T01-R012 |  | -66.7% | +0.0% | +0.0% |
| R168-P005-T01-R013 |  | 4.84 | 14.04 | 15.96 |
| R168-P005-T01-R014 |  | -65.6% | +0.0% | +13.7% |
| R168-P005-T01-R015 |  | 846 | 875 | 770 |
| R168-P005-T01-R016 |  | -3.4% | +0.0% | -12.0% |
| R168-P005-T01-R017 | AreaEfficiency | 8,398 | 6,103 | 5,045 |
| R168-P005-T01-R018 | (Gbps/mm2) | +37.6% | +0.0% | -17.3% |
| R168-P005-T01-R019 |  | 6.2 | 9.2 | 9.3 |
| R168-P005-T01-R020 |  | -32.6% | +0.0% | +1.1% |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—Reed–Solomon (RS) codes are widely used in modern communication and storage systems. However, conventional iteration- based RS decoder architectures are struggling to meet the stringent demands of emerging latency-critical applications. Although noniterative architectures have been proposed for t ≤4 RS codes with low latency and low complexity, the design of such architectures remains largely unexplored for ﬁve-error-correcting RS codes. Motivated by this gap, we extend the Peterson–Gorenstein–Zierler (PGZ) algorithm to directly com- pute the error locator polynomial for t = 5 RS codes, thereby eliminating the need for iterative computation in the circuit. Then, a systematic three- step optimization method is further proposed to mitigate the hardware complexity increase caused by PGZ, which signiﬁcantly decreases the required number of multipliers. Besides, given the prohibitive complexity of noniterative root-ﬁnding algorithms for t = 5 RS codes, we instead adopt a hybrid PGZ-Chien search (PGZ-CS) architecture for the whole decoder. Based on the proposed methods, a low-latency and area-eﬃcient t = 5 RS decoder is ﬁnally developed and implemented under the example RS(255, 245, and 5) code. Synthesized under 28-nm CMOS technology, the proposed decoder reduces decoding latency by 65.6%, overall area by 29.7%, and power consumption by 32.6% compared to the compensated simpliﬁed reformulated inversionless Berlekamp–Massey (CS-RiBM) decoder. 

### PDF 第 1 页

I. INTRODUCTION Reed–Solomon (RS) codes are widely used in communication standards (e.g., ITU-T G.975.1 and UniﬁedBus1) \[1\], \[2\] and storage systems \[3\], \[4\], due to their robust error-correcting capability and eﬃcient hardware implementation. Over the past several decades, the majority of RS decoder archi- tectures have centered on iterative key-equation solving algorithms, such as the reformulated inversionless Berlekamp–Massey (riBM) algorithm, the degree computationless modiﬁed Euclid (DCME) algorithm, the compensated simpliﬁed riBM algorithm (CS-RiBM), and the enhanced parallel inversionless Berlekamp–Massey algorithm (ePiBM) \[5\], \[6\], \[7\], \[8\]. However, the rise of latency-critical appli- cations, notably short-reach interconnects within high-performance computing (HPC) and artiﬁcial intelligence (AI) clusters, has created a growing demand for low-latency decoding solutions tailored to high-rate RS codes \[9\]. For RS decoders, the latency bottleneck lies in the iterative computation of the error locator polynomial and the error evaluator 

### PDF 第 1 页

Received 30 January 2026; revised 1 April 2026; accepted 21 April 2026. Date of publication 11 May 2026; date of current version 11 June 2026. This work was supported in part by the National Natural Science Foundation of China under Grant 62304103, in part by Guangdong Basic and Applied Basic Research Foundation under Grant 2025A1515010161, and in part by Shenzhen Science and Technology Program under Grant RCBS20231211090610015. (Haobin Xu and Zichuan Qiu contributed equally to this work.) (Corresponding author: Suwen Song.) Haobin Xu, Zichuan Qiu, Suwen Song, and Zhongfeng Wang are with the School of Integrated Circuits, Sun Yat-sen University, Shenzhen 518107, China (e-mail: songsw5@mail.sysu.edu.cn). Liyang Zhou is with the Network Technology Laboratory, Huawei Tech- nologies Company Ltd., Shanghai 201700, China (e-mail: zhouliyang@ huawei.com). Digital Object Identiﬁer 10.1109/TVLSI.2026.3689157 1Trademarked. 

### PDF 第 1 页

polynomial. To address this, noniterative algorithms with low com- plexity and low latency have been proposed for RS codes that correct double-symbol and triple-symbol errors \[10\], \[11\]. More recently, for quadruple-error-correcting (t = 4) RS codes, the Peterson–Gorenstein–Zierler (PGZ) algorithm has been employed to directly compute the error locator polynomial \[12\], \[13\]. The error locations are then determined by ﬁnding the roots of the error locator polynomial via direct computing methods, including the auxiliary equation method \[12\] and the aﬃne polynomial method \[13\], which avoids the traversal operations in Chien search (CS). These approaches signiﬁcantly reduce the overall decoder latency and complexity for t ≤4 RS codes. While quadruple-error-correcting RS codes are adopted in current AI interconnects, per-lane rates above 100 Gb/s may cause signal degradation, making t = 4 insuﬃcient. Although t = 5 RS codes provide higher coding gain and reliability, they also incur higher decoding latency, which motivates a low- latency architecture. However, for ﬁve-error-correcting RS codes, the auxiliary equa- tion method does not provide a feasible solution for root ﬁnding. Alternatively, the application of the aﬃne polynomial method may generate pseudoroots that necessitate additional elimination steps, consequently increasing decoding latency. At the same time, the complexity of computing the error locator polynomial for ﬁve-error- correcting RS codes also exhibits a marked increase when using the PGZ algorithm. Until now, low-latency and area-eﬃcient decoding architectures tailored for t = 5 RS codes have received scant attention, and no practical implementation has been demonstrated despite their increasing potential in AI cluster interconnects, in which latency is the paramount performance metric. To address the issues, this brief makes the following contributions for ﬁve-error-correcting RS codes. 

### PDF 第 1 页

1) To eliminate the iterative computation in the circuit, we extend the PGZ algorithm to directly calculate the error locator polynomial. For eﬃcient hardware implementation of PGZ, a systematic optimization method is proposed, including precom- puting expressions, reusing computation terms, and combining like terms. Compared to the nonoptimized PGZ-based module, the number of adders and multipliers is reduced by 43.5% and 39.1%, respectively. 2) To avoid the prohibitive complexity of noniterative root-ﬁnding algorithms, we adopt a hybrid PGZ-Chien search (PGZ-CS) architecture to eﬃciently ﬁnd error locations and error values. Based on the proposed architecture, an RS(255, 245, 5) decoder is implemented with an end-to-end decoding latency of four clock cycles (CCs). Synthesized under 28-nm CMOS tech- nology, the proposed decoder achieves a decoding latency of 4.84 ns, representing a 65.6% reduction compared to the CS- RiBM decoder, while the overall area is reduced by 29.7% simultaneously. 

### PDF 第 1 页

1063-8210 © 2026 IEEE. All rights reserved, including rights for text and data mining, and training of artiﬁcial intelligence and similar technologies. Personal use is permitted, but republication/redistribution requires IEEE permission. See https://www.ieee.org/publications/rights/index.html for more information. 

### PDF 第 2 页

II. CONVENTIONAL RS DECODING ALGORITHM RS code RS (n, k, t) is a type of linear block code deﬁned over Galois ﬁeld GF(2m), where the k symbols are encoded into the n symbols and n ≤2m −1. Hard-decision decoding algorithms of RS codes are capable of correcting t = ⌊(n −k)/2⌋errors, as typically shown in Fig. 1. In the syndrome computation (SC) stage, the syndrome polynomial is deﬁned as S (x) = P2t i=1 S ixi−1 and computed according to the received codeword. In the Chien search and error evaluator (CSEE) stage, error locations in the received codeword are identiﬁed by examining whether αi is a root of the error locator polynomial Λ(x) from the key-equation solver (KES) stage for 0 ≤i < n −1, and α is the primitive element in GF(2m). Subsequently, error values are computed via (1) \[14\], where 0 ≤i < n −1, Λ′(x) is the derivative of Λ(x) and Ω(x) is the error evaluator polynomial 

### PDF 第 2 页

For the existing RS decoders, the KES stage is the bottleneck that determines the overall decoding latency. Most traditional KES architectures are based on riBM \[5\], which simultaneously solves Λ(x) and Ω(x). These architectures beneﬁt from regular data ﬂow and straightforward hardware implementations, with a critical path consisting of only one multiplier and one adder. CS-RiBM \[7\] has been proven to remove unnecessary operations in riBM with simple compensation, resulting in a simpliﬁed KES architecture. Taking a diﬀerent approach through algebraic reformulation, ePiBM \[8\] introduces the Horiguchi–Koetter formula to reformulate the computation of Λ(x) and Ω(x), thereby further reducing the hardware complexity of the KES module. In addition, an early stop termination is introduced to reduce power consumption. Based on ePiBM, the modiﬁed ePiBM (mePiBM) \[15\] precomputes z deﬁned in \[8\] for simpliﬁed computation of the CSEE module. However, these iterative architectures require 2t iterations. For a t = 5 RS code, this requires 10 CCs, severely limiting low-latency performance. 

### PDF 第 2 页

A. Calculating Error Locator Polynomial Λ(x) As described in \[16\], the relationship between the syndrome polynomial S (x) and the error locator polynomial Λ(x) = 1 + Λ1x + · · · + Λexe satisﬁes the following: 2 

### PDF 第 2 页

where 1 ≤e ≤t, and the symmetric matrix composed of syndromes on the left-hand side of (2) is denoted as Ae. In particular, if the received codeword contains exactly e errors, Ae and all its principal submatrices Ai (for 1 ≤i < e) are nonsingular \[14\]. The error locator polynomial coeﬃcients can be obtained as follows: Λe, Λe−1, . . . , Λ1 T = A−1 e S e+1, S e+2, . . . , S 2e T . (3) 

### PDF 第 2 页

Fig. 2. Flowchart of the M update. (a) In the ﬁrst iteration, the elements (in red) are selected to extract RCTs, (b) new row and column are added with updated results (in green/blue), and the reusable elements (in red) are selected for the next iteration, and (c) matrix is updated similarly as in (b). 

### PDF 第 2 页

where ad j(Ae) denotes the adjugate matrix of Ae and |Ae| denotes the determinant of Ae. Let Ae∗ ij denote the element in the ith row and jth column of ad j(Ae), where 1 ≤i, j ≤e. Since Ae is a symmetric matrix, Ae∗ ij = Ae∗ ji . Consequently, ad j(Ae) is given by 

### PDF 第 2 页

and the determinant |Ae| is computed by |Ae| = Pe k=1 S kAe∗ 1k. To deter- mine the error locator polynomial Λ(x) and the error number of the received codeword, it is necessary to compute all Ae∗ ij of the adjugate matrix ad j(Ae), where 2 ≤e ≤t and 1 ≤i ≤j ≤e. However, cal- culating Ae∗ ij involves several multiplications, and existing reductions mainly rely on empirical observation rather than a systematic and general method. To address this, a three-step optimization method is proposed, including precomputing expressions, reusing computation terms, and combining like terms. Step 1 (Precomputing Expressions): Initially, we precompute the expressions of all required syndrome products for all Ae∗ i j and elimi- nate the unnecessary calculation terms. As an example, A5∗ 11 containing ten syndrome products is given as follows: 

### PDF 第 4 页

Fig. 5. Architecture of the e = 5 and e = 4 error mode calculation module. 

### PDF 第 4 页

The overall architecture of the KES module is shown in Fig. 3, consisting of the Λ(x) calculation module and the Ω(x) calculation module. 

### PDF 第 4 页

A. Λ(x) Calculation Module The Λ(x) calculation module is designed to process a set of S i to calculate the coeﬃcients of Λ(x), where 1 ≤i ≤10. Λe i denotes the ith coeﬃcient of Λ(x) in the error mode e. Let Λe = Λe e, Λe e−1, . . . , Λe 1  , where 1 ≤e ≤5. This module adopts parallel computation to simultaneously obtain the Λe in various error modes. As illustrated in Fig. 4, the architecture of the Λ(x) calculation module consists of three error mode calculation modules and an error mode recognition module. The error mode recognition module receives the outputs |A1|, |A2|, |A3|, |A4|, and |A5| from the error mode calculation modules to determine the current error mode. In particular, the error mode is determined as e provided that |Ak| , 0 for 1 ≤k ≤e. The module then generates the error mode signal err mode and selects the corresponding result from Λ1 to Λ5 by err mode. The error mode calculation module is to compute the correspond- ing Λe and |Ae|. Given that the error mode calculation module for e = 4 is capable of reusing the calculation results generated by the error mode calculation module for e = 5, the two modules are integrated. Similarly, the modules for e = 2 and e = 3 follow the same design principles. For simplicity, only the error mode calculation module for e = 4 and e = 5 is discussed, as the architectures of the 

### PDF 第 4 页

other modules are similar. The module is depicted in Fig. 5, where the component x−1 denotes the inversion operation, implemented using a 256×8-bit lookup table. The ad j(A5) calculation module is designed according to Section III-A. For instance, A5∗ 11 is designed according to (9). The Λ5 5 calculation module is implemented with six multipliers and one adder, and the same architecture is implemented for the other Λ5 i calculation modules, where 1 ≤i ≤4, based on (3) and (4). As shown in Fig. 5, the Λ4 calculation module consists of one inversion and four multipliers based on (10) and (11). Since the proposed architecture is feedforward and fully combi- national, pipelining can be easily implemented by inserting registers to improve the throughput of the decoder. The blue line in Figs. 3–6 indicates the position of the inserted pipeline. 

### PDF 第 4 页

B. Ω(x) Calculation Module The hardware architecture of the Ω(x) calculation module is shown in Fig. 6. The coeﬃcients of Ω(x) are calculated according to (12), which consists of ten multipliers and ﬁve adders. The output coeﬃcients are selected by err mode between 0 and the calculated Ωi, where 0 ≤i ≤4. 

### PDF 第 4 页

V. HARDWARE IMPLEMENTATION RESULTS In this section, an (255, 245, and 5) RS decoder with the widely adopted block length of 255 based on the proposed architecture is Verilog-coded and synthesized under CMOS 28-nm technology. For a fair comparison, two RS decoders are reimplemented based on the CS-RiBM architecture (CS-RiBM) \[7\] and the mePiBM architecture (mePiBM) \[15\], with all reported synthesis data obtained at their respective maximum operating frequencies. To explicitly evaluate the eﬀectiveness of the proposed three-step optimization method, we compare the Algorithm 1-based optimized KES with the baseline obtained by directly computing (4). As shown in Table I, the number of adders and multipliers is reduced by 43.5% and 39.1%, respectively. Correspondingly, the area of the optimized PGZ module is signiﬁcantly alleviated, accounting for only 63.0% of the preoptimization one. In the following, we compare the proposed PGZ-CS decoder with CS-RiBM decoder. Fig. 7 illustrates the timing schedule of the proposed decoder and the CS-RiBM decoder. The tim- ing schedule of the mePiBM decoder is similar to that of the CS-RiBM decoder. Both SC and CSEE adopt 128-symbol paral- lelism, consuming 2 CCs. The proposed KES requires 2 CCs, whereas 

### PDF 第 5 页

Fig. 7. Timing schedule of the proposed decoder and the CS-RiBM decoder. 

### PDF 第 5 页

the CS-RiBM module consumes ten CCs. To ensure that the CS- RiBM can work continuously, ﬁve CS-RiBM modules working in parallel are required. With the latency deﬁned as the time from the start of SC to the start of CSEE, the proposed decoder and CS-RiBM achieve latencies of 4 CCs and 12 CCs, respectively. As shown in Table II, after pipelining, the maximum frequency of the proposed decoder is 826 MHz, which is negligibly lower than that of the CS-RiBM decoder. Since the proposed decoder takes four CCs from input to output, the overall decoding latency is 4 × 1/(826 MHz) = 4.84 ns with the maximum through- put of 846 Gb/s. The throughput of the decoder is computed as θ = P × m × fmax, where P denotes the parallelism of the SC module and m denotes the symbol size of the RS code. On the contrary to CS-RiBM and mePiBM, the decoding latency of the proposed decoder is reduced by 65.6% and 69.6%, respectively, with their crit- ical paths located in the CSEE module. In terms of area, the reduced decoding latency of the proposed architecture relaxes buﬀering requirements, enabling a signiﬁcantly reduced FIFO depth compared to CS-RiBM decoder. Moreover, as indicated by (13), the CSEE module in the proposed decoder obviates the need for the additional ROMs and multipliers required by CS-RiBM, directly reducing the area overhead. Therefore, although the PGZ-based KES module is slightly larger than the CS-RiBM-based KES module, the overall area of the proposed decoder is reduced by 29.7% compared to CS-RiBM. Consequently, despite a slightly lower maximum frequency compared to CS-RiBM, the proposed decoder achieves a 37.6% increase in area eﬃciency thanks to its signiﬁcantly reduced area. In terms of power, the proposed decoder is reduced by 32.6% compared to CS-RiBM. Overall, the proposed decoder is a highly promising candidate for latency-critical applications while also maintaining an advantage in complexity. 

### PDF 第 5 页

VI. CONCLUSION In this brief, a low-latency and area-eﬃcient PGZ-CS decod- ing architecture is proposed for ﬁve-error-correcting RS codes. By extending the PGZ algorithm, the proposed design computes the error locator polynomial noniteratively. To further reduce the computa- tional complexity of the PGZ-based module for eﬃcient hardware implementation, a three-step optimization method is systematically proposed. Under CMOS 28-nm technology, the synthesis results for the (255, 245, and 5) RS code demonstrate that the proposed decoder achieves a decoding latency of 4.84 ns and an overall decoder area of 100 732 µm2. Compared to the traditional CS-RiBM architecture for the whole decoder, the proposed decoder reduces decoding latency by 65.6%, overall area by 29.7%, and power consumption by 32.6%. In future work, we plan to investigate the applicability of the proposed architecture to short-reach optical interconnects. 

### PDF 第 5 页

\[1\] I. Union, ITU-T Recommendation G. 975.1, document, Union, IT, 2004. \[2\] UniﬁedBus (UB) Base Speciﬁcation, rev. 2.0 ed., Huawei Technologies, Shenzhen, China, Dec. 2025. \[3\] Z. Gao, J. Shi, Q. Liu, A. Ullah, and P. Reviriego, “Reliability evaluation and fault tolerance design for FPGA implemented Reed Solomon (RS) erasure decoders,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 31, no. 1, pp. 142–146, Jan. 2023. \[4\] Y. Moon, S. Ho Shin, S. Jang, D. Won, and S. Kang, “A novel prediction- based two-tiered ECC for mitigating SWD errors in HBM,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 33, no. 2, pp. 488–498, Feb. 2025. \[5\] D. V. Sarwate and N. R. Shanbhag, “High-speed architectures for Reed–Solomon decoders,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 9, no. 5, pp. 641–655, Oct. 2001. \[6\] J. H. Baek and M. H. Sunwoo, “New degree computationless modiﬁed euclid algorithm and architecture for Reed–Solomon decoder,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 14, no. 8, pp. 915–920, Aug. 2006. \[7\] Z. Liang and W. Zhang, “Eﬃcient berlekamp-massey algorithm and architecture for Reed–Solomon decoder,” J. Signal Process. Syst., vol. 86, no. 1, pp. 51–65, Jan. 2017. \[8\] Y. Wu, “New scalable decoder architectures for Reed–Solomon codes,” IEEE Trans. Commun., vol. 63, no. 8, pp. 2741–2761, Aug. 2015. \[9\] H.-M. Ou, G. Lee, and N. Shanbhag, “Forward error correction require- ments for data center connectivity,” in Proc. IEEE Custom Integr. Circuits Conf. (CICC), Apr. 2025, pp. 1–3. \[10\] Okano and Imai, “A construction method of high-speed decoders using ROM’s for bose–chaudhuri–hocquenghem and reed–solomon codes,” IEEE Trans. Comput., vol. C-36, no. 10, pp. 1165–1171, Oct. 1987. \[11\] Z. Yan, J. Lin, and Z. Wang, “A low-complexity RS decoder for triple- error-correcting RS codes,” in Proc. IEEE Comput. Soc. Annu. Symp. VLSI (ISVLSI), Jul. 2019, pp. 489–494. \[12\] Z. Yan, W. Li, J. Lin, and Z. Wang, “Fast and low-complexity decoding algorithm and architecture for quadruple-error-correcting RS codes,” in Proc. IEEE Asia–Paciﬁc Conf. Circuits Syst. (APCCAS), Chengdu, China, Oct. 2018, pp. 191–194. \[13\] F. Garcia-Herrero, G. McGuire, M. F. Flanagan, A. Sanchez-Macian, and J. A. Maestro, “Decoding algorithm for quadruple-error-correcting Reed–Solomon codes and its derived architectures,” IEEE Trans. Cir- cuits Syst. II, Exp. Briefs, vol. 68, no. 4, pp. 1438–1442, Apr. 2021. \[14\] X. Zhang, VLSI Architectures for Modern Error-Correcting Codes. Boca Raton, FL, USA: Taylor & Francis, 2020. \[15\] G. Perrone, J. Valls, V. Torres, and F. Garc´ıa-Herrero, “Reed–solomon decoder based on a modiﬁed ePIBMA for low-latency 100 Gbps communication systems,” Circuits, Syst., Signal Process., vol. 38, no. 4, pp. 1793–1810, Apr. 2019. \[16\] D. Gorenstein and N. Zierler, “A class of error-correcting codes in pm symbols,” J. Soc. Ind. Appl. Math., vol. 9, no. 2, pp. 207–214, 1961. \[17\] E. R. Berlekamp, Algebraic Coding Theory—Revised Edition. Hacken- sack, NJ, USA: World Scientiﬁc, 2015. \[18\] Y. Lee, H. Yoo, and I.-C. Park, “Low-complexity parallel Chien search structure using two-dimensional optimization,” IEEE Trans. Circuits Syst. II, Exp. Briefs, vol. 58, no. 8, pp. 522–526, Aug. 2011. \[19\] Y. J. Tang and X. Zhang, “Low-complexity parallel Chien search architecture based on Vandermonde matrix decomposition,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 32, no. 9, pp. 1744–1748, Sep. 2024. 

