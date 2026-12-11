# Scalable interpolation architecture for soft-decision Reed-Solomon decoding

[PDF](../../../references/RS/R122-2008.pdf) · SHA-256 b1dea5bd85b2c48fd5ae1a5915c4d573adb38ad297f2b4dbed58efca743f6580

共 3 个表格区域、8 行、22 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R122-P004-F02 · PDF 第 4 页 · Table II

TABLE II

[原表](R122-P004-F02.png) · 提取方式 pdf_text

| 行号 | area M1 72XOR+48AND+120Mux M2 72XOR+48AND+120Mux PD 144XOR+96AND BC 640XOR+432AND+14OR+576Mux Total 928XOR+624AND+14OR+816Mux INTERPOLATION | TABLE III ARCHITECTURE P=32 | COMPARISON P=16 | critical path 7XOR+1AND+4Mux 7XOR+1AND+4Mux 7XOR+1AND 7XOR+1AND+5Mux N/A RESULTS P=8 |
| --- | --- | --- | --- | --- |
| R122-P004-F02-R001 | Throughput | (normalized) 1 | 0.75 | 0.35 |
| R122-P004-F02-R002 | area (normalized) | 1.84 | 1.34 | 1 |
| R122-P004-F02-R003 | efﬁciency (normalized) | 0.95 | 1 | 0.60 |

## R122-P004-F03 · PDF 第 4 页 · Table III

TABLE III

[原表](R122-P004-F03.png) · 提取方式 pdf_text

| 行号 | area M1 72XOR+48AND+120Mux M2 72XOR+48AND+120Mux PD 144XOR+96AND BC 640XOR+432AND+14OR+576Mux Total 928XOR+624AND+14OR+816Mux INTERPOLATION | TABLE III ARCHITECTURE P=32 | COMPARISON P=16 | critical path 7XOR+1AND+4Mux 7XOR+1AND+4Mux 7XOR+1AND 7XOR+1AND+5Mux N/A RESULTS P=8 |
| --- | --- | --- | --- | --- |
| R122-P004-F03-R001 | Throughput | (normalized) 1 | 0.75 | 0.35 |
| R122-P004-F03-R002 | area (normalized) | 1.84 | 1.34 | 1 |
| R122-P004-F03-R003 | efﬁciency (normalized) | 0.95 | 1 | 0.60 |

## R122-P004-F01 · PDF 第 4 页 · Table I

TABLE I

[原表](R122-P004-F01.png) · 提取方式 pdf_text

| 行号 | After g2(x, y) is to g′ 0(x, y) and g′ 1(x, V. HARDWARE Table I lists the gate in the LO interpolation P = 32. All the gates refer to 1-bit 2:1 | constructed and y), the basis conversion REQUIREMENT AND count and critical architecture for a in this table are multiplexors. Employing | j∈A∪B(x−αj) is multiplied back of g2(x, y) starts. LATENCY ANALYSES path of each building block (255, 239) RS code with 2-input gates, and the Muxes composite ﬁeld arithmetic, |
| --- | --- | --- | --- |
| R122-P004-F01-R001 | a GF(28) multiplier | can be implemented | by 64 XOR gates and 48 |
| R122-P004-F01-R002 | AND gates with 6 XOR | gates and 1 AND | gate in the critical path. |

## 正文指标与公式原文

### PDF 第 1 页

Jiangli Zhu and Xinmiao Zhang Case Western Reserve University 10900 Euclid Avenue, Cleveland, OH 44106-7071 e-mails: jiangli.zhu@case.edu, xinmiao.zhang@case.edu 

### PDF 第 1 页

Reed-Solomon (RS) codes are widely used in digital communi- cations and data storage. Algebraic soft-decision decoding (ASD) \[1\]–\[3\] of RS codes incorporates the probability information from the channel into an algebraic interpolation process. As a result, signiﬁcant coding gain can be achieved with a complexity that is polynomial with respect to the codeword length. One of the major steps in ASD algorithms is the interpolation. Previously, the Nielson’s algorithm \[4\] was considered the only interpolation algorithm that is suitable for hardware implementations. Despite that many efforts have been devoted to simplifying the interpolation architecture based the Nielson’s algorithm \[5\]–\[9\], its hardware complexity is still very high. Recently, Lee and O’Sullivan proposed a new interpolation algorithm \[10\]. Applying the transfor- mations in \[11\], the complexity of the Lee-O’Sullivan (LO) algorithm can be greatly reduced. In our previous paper \[12\], it has been shown that the interpolation architectures based on the LO algorithm can achieve higher efﬁciency than those based on the Nielson’s algorithm when the maximum interpolation multiplicities are small. The LO algorithm consists of two steps: generator polynomial con- struction and basis conversion. Since these two steps can be pipelined, the overall latency of the interpolation is decided by the maximum latency of these two steps. The latency of the generator construction can be reduced by applying higher level of parallelism, while the latency of the basis conversion depends on the number of coefﬁcients updated in parallel. Therefore, the overall interpolation latency can be decided by the number of coefﬁcients updated simultaneously in the basis conversion. In this paper, schemes with different numbers of coefﬁcients updated in parallel are studied. To increase the hardware utilization efﬁciency, optimized computation units and scheduling schemes are developed for each case. For a (255, 239) RS code, the scheme with 32 coefﬁcients updated simultaneously can achieve the highest throughput, while updating 8 coefﬁcients simultaneously requires the least hardware. In terms of speed/area ratio, the scheme with 16 coefﬁcients updated in parallel is the most efﬁcient. 

### PDF 第 1 页

In this paper, a primitive (n, k) RS code constructed over ﬁnite ﬁeld GF(2q) is considered, where n = 2q −1. ASD algorithms include three steps: multiplicity assignment, interpolation and factor- ization. ASD algorithms are different in the multiplicity assignment and share the same interpolation and factorization steps. The mul- tiplicity assignment decides the interpolation points and their mul- tiplicities according to the reliability information from the channel. The interpolation step constructs a nontrivial bivariate polynomial Q(x, y) with minimum (1, k −1) weighted degree that passes each interpolation point with at least its associated multiplicity. Then the factorization step computes all factors of Q(x, y) in the form of y −f(x) with the degree of f(x) less than k. These f(x) consist of all possible message polynomials in the list as a subset. Popular ASD algorithms include the Koetter-Vardy (KV) algorithm \[1\], low- complexity Chase \[2\], and bit-level generalized minimum distance (BGMD) decoding algorithm \[3\]. It has been shown in \[12\] that the BGMD decoding with one iteration and maximum multiplicity two can achieve similar or higher coding gain than the KV algorithm with maximum multiplicity four. In addition, the complexity of the interpolation step dominates that of the overall decoder. Hence, we focus on the interpolation step of the BGMD decoding in this paper. The interpolation step can be carried out by the LO algorithm. This algorithm ﬁrst constructs a set of generators for the module induced from the ideal of the polynomials passing through all interpolation points with their respective multiplicities. Then the generators are converted to a Gr¨obner basis, in which the polynomial with the minimum weighted degree can be found \[10\]. Complexity-reducing transformations proposed in \[11\] can be employed to reduce the computations involved in the LO algorithm. Denote the set of the indexes of the k most reliable code positions by R. After applying the transformations, the interpolation only needs to be carried out over the points with indexes not in R. Using the BGMD multiplicity assignment with maximum multi- plicity two, the generators in LO algorithm can be built as \[12\] 

### PDF 第 4 页

Fig. 6. Scheduling of the computations (P=8). cause additional delay. Hence, one more multiplier is employed in the PD architecture to compute hj(x)βj. After ˆh(0)(x) is computed, g′ 0(x, y) and g′ 1(x, y) are ready and the basis conversion of g′ 1(x, y) can start. The updating of g′ 1(x, y) takes at most 6(n −k). After the updating process is completed, the common factor  

### PDF 第 4 页

j∈A∪B(x−αj) needs to be multiplied back to the updated g′ 0(x, y) and g′ 1(x, y). At the end of g′ 1(x, y) updating, the sum of the maximum x-degree in a′ i0(x) and that in a′ i1(x) is at most (n −k) for both i = 0 and i = 1. Hence, multiplying  

### PDF 第 4 页

j∈A∪B(x −αj) back takes at most 2(n −k)NM2 clock cycles in the M2 architecture. Therefore, the maximum NM2 can be used is 16. After h(1)(x) is derived, a20(x) = ˆh(0)(x) × ˆh(1)(x) can be computed. Different from the previous scheme, computing a20(x) by M2 here will cost additional delay or extra hardware. Since the M1 architecture has enough idle time, a20(x) can be computed by reusing the 16-folded M1 architecture. Although a 16-to-1 multiplexor needs to be added to the input of the multiplier in M1, reusing the M1 architecture leads to higher efﬁciency. This computation takes 16(n −k) clock cycles. After g2(x, y) is constructed and  

### PDF 第 4 页

j∈A∪B(x−αj) is multiplied back to g′ 0(x, y) and g′ 1(x, y), the basis conversion of g2(x, y) starts. 

### PDF 第 4 页

V. HARDWARE REQUIREMENT AND LATENCY ANALYSES Table I lists the gate count and critical path of each building block in the LO interpolation architecture for a (255, 239) RS code with P = 32. All the gates in this table are 2-input gates, and the Muxes refer to 1-bit 2:1 multiplexors. Employing composite ﬁeld arithmetic, a GF(28) multiplier can be implemented by 64 XOR gates and 48 AND gates with 6 XOR gates and 1 AND gate in the critical path. The total number of registers required in our design is 720. Since the maximum number of coefﬁcients for each aij(x) is 32, a memory of 32 × 3 × 3 = 288 bytes is required. Each AND gate or OR gate occupies 3/4 of the area of an XOR, each memory cell and Mux has the same area as an XOR, and each register requires about three times of the area of an XOR. Taking this into account, the hardware requirement is equivalent to 11311 XOR gates. This gate number does not include those required for control. From Table I, the critical path of the architecture with P = 32 has 12 gates. The average latency of the interpolation is max(164, 12(n −k)) = 192 clock cycles. TABLE I GATE COUNTS AND CRITICAL PATHS (P=32) 

### PDF 第 4 页

area critical path Multiplier 64XOR+48AND 6XOR+1AND Adder 8XOR 1XOR M1 288XOR+192AND+32Mux 7XOR+1AND+1Mux M2 288XOR+192AND+128Mux 7XOR+1AND+1Mux PD 320XOR+192AND 9XOR+1AND BC 2368XOR+1584AND+14OR+1792Mux 7XOR+1AND+4Mux Total 3264XOR+2160AND+14OR+1952Mux N/A For the architecture with P = 8, the gate count and critical path of each building block is shown in Table II. The total number of registers required is 536 and the same amount of memory is used for storing coefﬁcients. Hence, the hardware requirement is equivalent to 6135 XOR gates. From Table II, the critical path consists of 13 gates. 

### PDF 第 4 页

TABLE II GATE COUNTS AND CRITICAL PATHS (P=8) 

### PDF 第 4 页

area critical path M1 72XOR+48AND+120Mux 7XOR+1AND+4Mux M2 72XOR+48AND+120Mux 7XOR+1AND+4Mux PD 144XOR+96AND 7XOR+1AND BC 640XOR+432AND+14OR+576Mux 7XOR+1AND+5Mux Total 928XOR+624AND+14OR+816Mux N/A TABLE III INTERPOLATION ARCHITECTURE COMPARISON RESULTS 

### PDF 第 4 页

P=32 P=16 P=8 Throughput (normalized) 1 0.75 0.35 area (normalized) 1.84 1.34 1 efﬁciency (normalized) 0.95 1 0.60 The average number of clock cycles required by the interpolation is max(451, 32(n −k)) = 512. In our previous paper \[12\], the scheme with P = 16 was studied. The hardware requirement of this architecture is equivalent to 8215 XOR gates and the critical path has 12 gates. The latency of the interpolation is 256 clock cycles on average. Table III lists some comparison results of the three interpolation architectures. The architecture with P = 32 can achieve the highest throughput, while the architecture with P = 8 requires the least hardware. In terms of speed/area ratio, the architecture with P = 16 is the most efﬁcient. Additionally, the architecture with P = 32 can also achieve high efﬁciency. Compared with the architecture with P = 16, it requires 37% more hardware and is 33% faster. 

### PDF 第 4 页

VI. CONCLUSION In this paper, interpolation architectures based on the newly proposed LO algorithm are studied. Computational units for the generator polynomial construction and basis conversion are presented. For schemes with different numbers of coefﬁcients updated in parallel in the basis conversion, optimized computation schedulings are devel- oped. Our results can help choose proper interpolation architectures to meet different application requirements. Future work will focus on developing more efﬁcient basis conversion architectures. REFERENCES \[1\] R. Koetter and A. Vardy, “Algebraic soft-decision decoding of Reed- Solomon codes,” IEEE Trans. Inform. Theory, vol. 49(11), pp. 2809-2825, Nov. 2003. \[2\] J. Bellorado and A. Kavcic, “A Low-Complexity Method for Chase-Type Decoding of Reed-Solomon Codes,” in Proc. ISIT, Seattle, Jul. 2006. \[3\] J. Jiang and K. Narayanan, “Algebraic soft decision decoding of Reed- Solomon codes using bit-level soft information,” in Proc. Allerton Con- ference on Communications, Control and Computing, 2006. \[4\] R. R. Nielson, List decoder of Linear Block Codes, Ph.D thesis, Technical University of Denmark, 2001. \[5\] W. J. Gross, F. R. Kschischang, R. Koetter and P. Gulak, “A VLSI architecture for interpolation in soft-decision decoding of Reed-Solomon codes,” in Proc. SiPS, San Diego, Oct. 2002, pp. 39-44. \[6\] R. Koetter and A. Vardy, “A complexity reducing transformation in algebraic list decoding of Reed-Solomon codes,” in Proc. ITW, Paris, France, Mar. 2003, pp. 10-13. \[7\] A. Ahmed, R. Koetter and N. Shanbhag, “VLSI architecture for soft- decision decoding of Reed-Solomon codes,” in Proc. ICC, Paris, France, Jun. 2004, pp. 2584-2590. \[8\] X. Zhang, “Reduced complexity interpolation architecture for soft- decision Reed-Solomon decoding,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 14, no. 10, pp. 1156-1161, Oct. 2006. \[9\] Z. Wang and J. Ma, “High-speed interpolation architecture for soft- decision decoding of Reed-Solomon codes,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 14, no. 9, pp. 937-950, Sep. 2006. \[10\] K. Lee and M. O’Sullivan, “An interpolation algorithm using Gr¨obner bases for soft-decision decoding of Reed-Solomon codes,” in Proc. ISIT, Seattle, Jul. 2006, pp. 2032-2036. \[11\] X. Zhang and J. Zhu, “Low-complexity interpolation architecture for soft-decision Reed-Solomon decoding,” in Proc. ISCAS, New Orlean, May 2007, pp. 1413-1416. \[12\] J. Zhu and X. Zhang, “Efﬁcient interpolation architecture for soft- decision Reed-Solomon decoding,” IEEE Trans. on Circuits and Systems- I, to appear 2008. 

