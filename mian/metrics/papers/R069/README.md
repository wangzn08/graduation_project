# An Efficient VLSI Architecture for Discrete Hadamard Transform

[PDF](../../../references/RM/R069-2016.pdf) · SHA-256 a3c862eca31223b19bd34e84930aad1729b9b9f01d5fcaa0e6fac0a1235f4586

共 3 个表格区域、17 行、71 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R069-P004-T01 · PDF 第 4 页 · Table I

Table I

[原表](R069-P004-T01.png) · 提取方式 pdf_text

| 行号 | Figure 5. Proposed STAGES IN WORST PATH Conventional \[5\] | 4-point 1D-discrete OF DIFFERENT No. of CLA 2(log2N) | Hadamard Table I N-POINT stages | transform architecture 1D-DHT ARCHITECTURES WITH No. of CSA stages Others - - |
| --- | --- | --- | --- | --- |
| R069-P004-T01-R001 | Linear systolic array \[6\] | 2(log2N) | −2 | 2 - |

## R069-P005-T01 · PDF 第 5 页 · Table II

Table II

[原表](R069-P005-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R069-P005-T01-R001 | Table II |
| R069-P005-T01-R002 | NUMBER OF CLOCK CYCLES FOR DIFFERENT ARCHITECTURES FOR |
| R069-P005-T01-R003 | 1D/2D DHT WITH INPUTS OF n-BITS WIDE |
| R069-P005-T01-R004 | N-point 1D DHTN × N-point 2D DHT |
| R069-P005-T01-R005 | Conventional \[5\] 1 2N |
| R069-P005-T01-R006 | Linear systolic array \[6\] 1 2N |
| R069-P005-T01-R007 | Distributed arithmetic \[8\] n 2Nn |
| R069-P005-T01-R008 | Proposed 1 2N |

## R069-P006-T01 · PDF 第 6 页 · Table III

Table III

[原表](R069-P006-T01.png) · 提取方式 pdf_text

| 行号 | 1D/2D DHT architecture | PERFORMANCE Worst delay (ps) | ANALYSIS OF pathFrequencyTotal (MHz) | Table III DIFFERENT (μm2) | ARCHITECTURES areaTotal no. of cells | FOR Net power (nw) | DHT Switching power | Leakage (nw)power | Energy per (nw)operation (fJ) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R069-P006-T01-R001 | 8-point 1D Conventional | \[5\] 1778.7 | 562.20 | 23359 | 18732 | 1063478.98 | 3624992.59 | 1279402.25 | 8723.45 |
| R069-P006-T01-R002 | 8-point 1D Linear systolic | array \[6\] 1378.2 | 725.58 | 19486 | 15178 | 906461.72 | 3157993.38 | 1089286.41 | 5853.6 |
| R069-P006-T01-R003 | 8-point 1D Distributed arithmetic | \[8\] 959.5 | 1042.2 | 21827 | 16688 | 146608.74 | 496817.94 | 1077166.9 | 1510.25 |
| R069-P006-T01-R004 | 8-point 1D Proposed | 798 | 1253.1 | 16606 | 11519 | 925368.27 | 3352081.11 | 1019842.23 | 3488.79 |
| R069-P006-T01-R005 | 8 X 8-point 2D Conventional | \[5\] 2366.4 | 426.6 | 41592.4 | 25772 | 890730.2 | 3047381.5 | 2019256.9 | 11989.6 |
| R069-P006-T01-R006 | 8 X 8-point 2D Linear systolic | array \[6\] 1678.4 | 595.8 | 35392.7 | 19834 | 702322.2 | 2575086.6 | 1722929.2 | 7213.7 |
| R069-P006-T01-R007 | 8 X 8-point 2DDistributed arithmetic | \[8\] 2382.8 | 419.7 | 36164.3 | 20777 | 423275.6 | 1578799.8 | 1649671.1 | 7692.8 |
| R069-P006-T01-R008 | 8 X 8-point 2D Proposed | 1165.2 | 858.2 | 32317.9 | 16023 | 688887.9 | 2622005.9 | 1615466.9 | 4937.5 |

## 正文指标与公式原文

### PDF 第 1 页

Indian Institute of Information Technology Design and Manufacturing Kancheepuram, Chennai 600127. 

### PDF 第 1 页

Indian Institute of Information Technology Design and Manufacturing Kancheepuram, Chennai 600127. 

### PDF 第 1 页

Abstract—This paper proposes an efﬁcient VLSI architecture for discrete Hadamard transform, which is used in real time digital signal processing applications like image coding, MPEG, and CDMA etc. The proposed N-point Hadamard transform architecture consists of signed carry save adder tree. So the depth of the architecture falls within the bounds of O(log2 N). The same proposed architecture is implemented for 2D-discrete Hadamard transform, where the hardware utilization is full. In other words, row/column processing of 2D-transform is carried with same 1D-hardware. The performance results show that the proposed architecture gives better performance compared with existing architectures using 45 nm CMOS TSMC library. The proposed 8-point 1D-DHT achieves an improvement of 55.14% and 42.07% in worst path delay over conventional and linear systolic array based 1D-DHT architectures respectively. Similarly proposed 8 × 8-point 2D-DHT achieves an improve- ment of 50.7%, 21.7%, and 51.1% in worst path delay over conventional, linear systolic array, and distributed arithmetic based 2D-DHT architectures respectively. 

### PDF 第 1 页

Digital signal processors (DSPs) are essential for real- time processing of real-world digitized data to perform high-speed numeric calculations used for a broad range of applications from basic consumer electronics to sophisti- cated industrial instrumentation. The discrete transform \[1\] is used to change the representation of a signal from one domain to another for reducing the complexity of a particular digital signal processing application. The discrete Hadamard transform (DHT) is a real discrete orthogonal transform (DOT), which can be widely used in CDMA \[2\] and MPEG \[3\] applications. In image processing, DHT is used for an efﬁcient implementation of image compression and coding \[4\]. The equation (1) represents the 1D-forward discrete Hadamard transform of N-point input signal sample values (X), where Y is represented as N-point output signal sample values and HN is N × N-point discrete Hadamard co-efﬁcient matrix. Here the given input vector is multiplied with matrix (HN). 

### PDF 第 1 页

The equations (2), (3), and (4) represent 2, 4, and 8- point discrete Hadamard co-efﬁcient matrices respectively. The general N-point discrete Hadamard co-efﬁcient matrix can be derived from N 

### PDF 第 1 页

2 -point Hadamard co-efﬁcient matrix, which is represented in equation (5). Figure 1 represents 1D- conventional architecture \[5\] of 8-point discrete Hadamard transform, where x and y are input and output signal values respectively. Here log2N stages of addition will be involved and each stage consists of N numbers of signed adders. Therefore, total number of signed adders in N-point 1D- DHT architecture is Nlog2N. 

### PDF 第 1 页

Another VLSI architecture for 1D-DHT is proposed in \[6\], where N-point DHT can be obtained by using carry save addition based 4-point DHTs. Here, the given N-point 1D- DHT is started with signed adders and ended with 4-point 

### PDF 第 1 页

2016 29th International Conference on VLSI Design and 2016 15th International Conference on Embedded Systems 

### PDF 第 1 页

2016 29th International Conference on VLSI Design and 2016 15th International Conference on Embedded Systems 

### PDF 第 1 页

2016 29th International Conference on VLSI Design and 2016 15th International Conference on Embedded Systems 

### PDF 第 2 页

carry save adders. Since the carry save addition used in the architecture, delay for \[6\] is less than \[5\]. Therefore, \[6\] is faster than \[5\]. Distributed arithmetic based 1D-DHT architectures are proposed in \[7\] and \[8\], where look up table based matrix-vector multiplication is proposed. The 2D- DHT architectures are explained in \[10\] and \[11\]. Usually, 2D transform can be implemented by using 1D architecture. If the input signal sample values are represented as N × N matrix, then N numbers of N-point 1D-DHTs will be performed during row process. Here, 1D-DHT for each row of input signal matrix will be carried. In the next step, transpose will be taken for the matrix obtained from row process. In the last step (column process), N numbers of N-point 1D-DHTs will be performed for each row of transposed row process matrix. 

### PDF 第 2 页

The objective of this work is to improve the performance of DHT architecture for DSP applications. In general, per- formance of a circuit depends on circuit delay, circuit area, and net power requirement. The circuit delay is deﬁned as the path from input to output with largest (worst path) delay in the circuit. The careful optimization in these parameters will ensure the highest performance. In this work, circuit delay is considered as the primary objective. The proposed N-point Hadamard transform architecture is designed with signed carry save adder (CSA) tree. So the depth of the architecture falls within the bounds of O(log2 N). The same proposed architecture is implemented for 2D-discrete Hadamard transform, where row/column processing is car- ried with same hardware. Therefore, the hardware utilization is full. The performance results show that the proposed architecture gives better performance compared with existing architectures. 

### PDF 第 2 页

The rest of the paper is organized as, section II explains the motivation for the proposed design and section III states the proposed architecture for 1D and 2D-DHTs. Design modeling, implementation, and results are stated in section IV, followed by a section V as conclusion. 

### PDF 第 2 页

In the conventional design of N-point 1D-DHT \[5\], worst (critical) path includes 2(log2N) number of CLAs. Since signed addition is considered, each stage includes 2 CLAs (one for taking 2’s complement according to hadamard co- efﬁcient and an another for addition of 2 input values, which is shown in Figure 2. The total number of signed addition stages in conventional design is log2N. Therefore, the critical path of conventional design contains 2(log2N) number of recursive doubling based carry look ahead adders (CLAs). 

### PDF 第 2 页

includes 2 carry save stages and one CLA. Therefore, the total number of CLA and CSA stages in critical path of \[6\] is 2(log2N) −2 and 2 respectively. In case of distributed arithmetic based architecture \[8\], ﬁrst and last stages consist of signed additions. The middle (second) stage includes look up table, where look up table contents are ﬁlled with signed additions. Therefore, the critical path in \[8\] includes, 4 CLAs and look up table (T(LUT)). Since the N-point discrete Hadamard co-efﬁcients belong to {−1, 0, 1}, T(LUT) represents the time complexity for adding N 

### PDF 第 2 页

2 numbers of −1 and/or +1 and/or 0. If the input sample values are n-bits wide then, \[8\] requires n-clock cycles to produce ﬁnal outputs. This is the main draw back with distributed arithmetic based circuit design. 

### PDF 第 2 页

Figure 3 shows the distributed arithmetic based 8-point 1D-DHT architecture, where x1, x2, ...x8 are n-bit input values and y1, y2, ...y8 are n-bit output values. The discrete Hadamard co-efﬁcients are represented as h(i, j), where i and j will be varied from 0 to 7. Here least signiﬁcant bits (lsb) of (x1+x2), (x3+x4), (x5+ x6) ,and (x7+ x8) are sent to look up table, where the corresponding signed added value of Hadamard co-efﬁcient is obtained. In ﬁnal stage, co-eff value obtained from look up table is left shifted and the shifted value is added with previous result. During each clock cycle, (x1+x2), (x3+x4), (x5+x6), and (x7+x8) 

### PDF 第 3 页

are one bit position right shifted. Therefore, it requires n clock cycles to produce the 1D-DHT outputs. The 4-to-16 decoder is used to obtain the corresponding co-eff from look up table. The number of left shifts for co-eff will be incremented during each clock cycle. This architecture can produce odd output values y1, y3, y5, and y7. Similarly even output values y2, y4, y6, and y8 can be obtained by using another architecture with (x1 −x2), (x3 −x4), (x5 −x6), and (x7−x8). So, eight architectures are required to get all the 8 outputs in parallel. 

### PDF 第 3 页

Since CLAs play a major role than CSAs in critical path, the objective of the proposed design is to reduce the number of CLAs in critical path and which will reduce the time delay. The proposed architecture follows signed carry save addition. Figure 4(a) shows the addition of 4, -6, 7, and -3 using signed carry save addition. Here 6th bit of R will act as carry. Since four 3-bit values (Ex: 4, -6, 7, and -3) are added, the maximum possible output is 28 (7+7+7+7=28 which is 11100 in binary). Therefore, maximum possible bits of resultant R is 5. So 6th bit of R will be the carry. Figure 4(b) shows the addition of -4, -6, 7, and -3 using signed carry save addition. In signed CSA, negative number can be accessed by taking 2’s complement. During each addition, sign extension should be considered. The carry save adder needs 3 inputs to produce 2 outputs (sum and carry). Therefore, M input values can be added with O(log2M) carry save stages. The ﬁnal addition can be done by using recursive doubling based carry look ahead adder (CLA). The ﬁnal carry (Carry) is used to ﬁnd the resultant number (Result) is positive or negative. Figure 4(c) shows the carry save adder tree structure for 8 inputs (p0, p1, ...p7), which follows the Wallace tree multiplier \[9\] architecture. 

### PDF 第 3 页

The proposed 4-point 1D-DHT architecture is shown in Figure 5, where 4 inputs are x0, x1, x2, and x3. Their 

### PDF 第 3 页

corresponding sign bits are x0s, x1s, x2s, and x3s respec- tively. In the ﬁrst stage, inverters and CLAs are used to take 2’s complement of input values. In the second stage, 2-to-1 multiplexers are used to select appropriate value from input values or 2’s complemented input values. This selection will be based on the sign bits of input values. In the third stage, the outputs from appropriate 2-to-1 multiplexers are added with signed carry save reduction tree. This selection of output from particular 2-to-1 multiplexer is based on discrete Hadamard co-efﬁcient matrix. For example, 4-point discrete Hadamard co-efﬁcients for ﬁrst row are 1, 1, 1, 1 and which is shown in equation (3). Therefore z0, z1, z2, and z3 are sent to signed carry save reduction tree 1. 

### PDF 第 3 页

Similarly 4-point discrete Hadamard co-efﬁcients for sec- ond row are 1, -1, 1 and -1. Therefore z0, z1r, z2, and z3r are sent to signed carry save reduction tree 2. The signed carry save addition is explained in Figure 4. In the last stage, CLA is used to add sum and carry from carry save reduction tree. In the next step, carry1 is used to select the proper output (positive or negative). If carry1 = 1, then output is negative number otherwise output is positive. The carry1 will act as sign of resultant values y0, y1, y2, and y3. Table I shows number of n-bit CLA/CSA stages in worst path of different N-point 1D-DHT architectures, where inputs are considered as n-bits wide. The table clearly shows the proposed architectures requires less number of CLAs in critical path compared to other existing techniques. 

### PDF 第 3 页

Figure 7 shows proposed 4 × 4-point 2D-discrete Hadamard transform architecture, where the proposed 1D- DHT architecture is used. In general, 2D orthogonal discrete transform can be found in 2 steps, they are row process and column process. Here the input/output signal sample values and Hadamard co-efﬁcients are represented as N ×N matrices. During the row process, each row of input signal matrix is 1D transformed and the results are stored in N ×N buffer. After completing all the N rows of input signal matrix, transpose matrix of the buffer is taken for column 

### PDF 第 4 页

No. of CLA stages No. of CSA stages Others Conventional \[5\] 2(log2N) - - Linear systolic array \[6\] 2(log2N) −2 2 - Distributed arithmetic \[8\] 4 - T(LUT) Proposed 2 log2N - 

### PDF 第 4 页

process. In column process, each row of transposed buffer matrix is 1D transformed and results are the required 2D- transformed values. Figure 6 shows the 4×4-point 2D-DHT. During row process, each row of 4 × 4-input matrix is 1D transformed and the results are stored in each row of 4 × 4- buffer. During column process, each column of 4 × 4-buffer matrix is 1D transformed and the results are the required 2D-DHT values. 

### PDF 第 4 页

In general, two 1D-DHT’s are used for row and column processes. Here one of the 1D-DHT will be idle during each process (row or column). So hardware utilization for each 1D-DHT is 50% during the entire process. This problem can be solved by using only one 1D-DHT hardware for both row and column processes. In this case, hardware utilization of 1D-DHT will be always full. In Figure 7, sel is used to select row or column process. During row process, inputs are taken from input signal matrix (input ports), which are represented as x(i, 0), x(i, 1), x(i, 2), and x(i, 3). Here i is varied from 0 to 3. During column process, inputs are taken form transposed 4 × 4 buffer matrix (feedback ports), which are represented as z(0, i), z(1, i), z(2, i), and z(3, i). The outputs of 4 × 4-proposed 1D-DHT are y(i, 0), y(i, 1), y(i, 2), and y(i, 3). During ﬁrst clock cycle, y(0, 0) will be sent to the ﬁrst row of transpose buffer. During second, third, and fourth clock cycles, y(0, 1), y(0, 1), and y(0, 3) will be 

### PDF 第 4 页

Figure 6. Example for row and column process of 4 × 4-point 2D-DHT 

### PDF 第 4 页

sent to the second, third, and fourth rows of transpose buffer respectively. Therefore a column of 4-to-1 multiplexers are used to receive the outputs from 1D-DHT. The 2-bit select line for all the 4-to-1 multiplexers will be incremented during each clock cycle by 2-bit up counter. The ﬁrst four cycles are used to complete the four 1D-DHT’s (1D-DHTs of four rows) of input matrix. Therefore, 8 clock cycles are required to complete 4 × 4-2D DHT. In general, 2N clock cycles are required to complete N ×N-2D DHT, where ﬁrst N clock cycles are used for row process and second N clock cycles are used for column process. So the same proposed 1D-DHT hardware can be used to ﬁnd 2D-DHT and the hardware utilization for proposed 1D-DHT is 100% during 

### PDF 第 5 页

sel=0 for row process and sel=1 for column process 

### PDF 第 5 页

row and column processes. An another important thing with proposed 2D-DHT is that, the feasibility of 1D and 2D, which means that the proposed 2D-DHT architecture can act as 1D or 2D by making sel = 0 or 1 respectively. In Figure 7, hardware registers are represented as shaded boxes. 

### PDF 第 5 页

All the existing and proposed designs are modeled in Verilog HDL. These Verilog HDL models are simulated and veriﬁed using Xilinx ISE simulator. The timing, area, and power analysis of this implementation are done with Cadence 6.1 ASIC design tool. All the designs are imple- mented for CMOS TSMC 45 nm technology library, where tcbn45gsbwpbc088 ccs.lib is used as library. Here the op- erating voltage is 0.88 v. Table III shows the comparison of worst path delay, total area, net power, and power delay product (PDP) or energy per operation \[12\] between various 8-point 1D and 8×8-point 2D discrete Hadamard transform architectures. In this implementation, all the input signal sample values are considered as 32-bits wide. 

### PDF 第 5 页

for delay optimization, 55.14%, 42.07%, and 17.77% of im- provement in worst path delay can be achieved by proposed 8-point 1D-DHT over conventional, linear systolic array, and distributed arithmetic based 1D-DHT architectures respec- tively. Here, distributed arithmetic based 1D-DHT architec- ture requires less delay then other existing techniques but it needs n-clock cycles to produce the output, where n-is the number of bits for input signal sample values. The number of clock cycles required for conventional, linear systolic array, and proposed 1D-DHT architectures is 1. Similarly proposed 8 × 8-point 2D-DHT achieves an improvement of 50.7%, 21.7%, and 51.17% in worst path delay over conven- tional, linear systolic array, and distributed arithmetic based 2D-DHT architectures respectively. In case of distributed arithmetic based 2D-discrete Hadamard transform \[8\], the feedback includes 1D-DHT (which includes accumulator) architecture along with counter for column process and this causes the worst path delay of distributed arithmetic based 2D-DHT to be higher than others. Here the number of clock cycles required for conventional, linear systolic array, and proposed N × N-point 2D-DHT architectures is 2N. In case of distributed arithmetic based N × N-point 2D-DHT architecture, the number of clock cycles is 2nN. Table II shows the number of clock cycles for different architectures for 1D/2D DHT. Figure 8 shows the layout diagram for proposed 8 × 8-point 2D-DHT architecture using 45-nm technology. 

### PDF 第 6 页

Worst pathFrequencyTotal areaTotal no. Net power Switching Leakage Energy per 1D/2D DHT architecture delay (ps) (MHz) (μm2) of cells (nw) power (nw)power (nw)operation (fJ) 8-point 1D Conventional \[5\] 1778.7 562.20 23359 18732 1063478.98 3624992.59 1279402.25 8723.45 8-point 1D Linear systolic array \[6\] 1378.2 725.58 19486 15178 906461.72 3157993.38 1089286.41 5853.6 8-point 1D Distributed arithmetic \[8\] 959.5 1042.2 21827 16688 146608.74 496817.94 1077166.9 1510.25 8-point 1D Proposed 798 1253.1 16606 11519 925368.27 3352081.11 1019842.23 3488.79 8 X 8-point 2D Conventional \[5\] 2366.4 426.6 41592.4 25772 890730.2 3047381.5 2019256.9 11989.6 8 X 8-point 2D Linear systolic array \[6\] 1678.4 595.8 35392.7 19834 702322.2 2575086.6 1722929.2 7213.7 8 X 8-point 2DDistributed arithmetic \[8\] 2382.8 419.7 36164.3 20777 423275.6 1578799.8 1649671.1 7692.8 8 X 8-point 2D Proposed 1165.2 858.2 32317.9 16023 688887.9 2622005.9 1615466.9 4937.5 

### PDF 第 6 页

Figure 8. Layout chip diagram for proposed 8 × 8-point 2D-DHT with core area as 35549.7μm2, die space around core as 5μm, and total chip area as 39420.7μm2 using 45 nm technology. 

### PDF 第 6 页

form, where row/column processing is carried with same 1D-DHT hardware. The proposed 8-point 1D-DHT achieves an improvement of 55.14% and 42.07% in worst path delay over conventional and linear systolic array based 1D-DHT architectures respectively. Similarly, the proposed 8×8-point 2D-DHT achieves an improvement of 50.7%, 21.7%, and 51.1% in worst path delay over conventional, linear systolic array, and distributed arithmetic based 2D-DHT architectures using 45 nm CMOS TSMC library respectively. 

### PDF 第 6 页

ACKNOWLEDGMENT This work is funded under the SMDP-C2SD project by Department of Electronics and Information Technology (DeitY), Govt. of India. 

### PDF 第 6 页

\[1\] Steven W. Smith, “The Scientist and Engineers Guide to 

### PDF 第 6 页

\[2\] Jin-il Flyun, Jin-Jong Cha, In Kang, Jaeseok Kim, and 

### PDF 第 6 页

Kyungsoo Kim , “Reverse Link Demodulator ASIC for CDMA Cellular System”, IEEE International Symposium on Circuits and Systems, vol. 4, pp. 276-279, May 1996. 

### PDF 第 6 页

\[3\] Ihab Amer, Wael Badawy, and Graham Jullien , “A VLSI Pro- 

### PDF 第 6 页

totype for Hadamard Transform with Application to MPEG-4 Part 10 ”, IEEE International Conference on Multimedia and Expo, vol. 3, pp. 1523-1526, June 2004. 

### PDF 第 6 页

\[4\] Pratt, W. Kane, J. and Andrews, “Hadamard transform image 

### PDF 第 6 页

\[5\] Jialiang Liu, Xinhua Chen, Yibo Fan and Xiaoyang Zeng, “A 

### PDF 第 6 页

Full-mode FME VLSI Architecture Based on 8x8/4x4 Adap- tive Hadamard Transform For QFHD H.264/ A VC Encoder”, IEEE International Conference on VLSI and System-on-Chip, pp. 434-439, Oct. 2011. 

### PDF 第 6 页

\[6\] P. K. Meher and J. C. Patra, “Fully-Pipelined Efﬁcient 

### PDF 第 6 页

Architectures for FPGA Realization of Discrete Hadamard Transform”, IEEE International Conference on Application- Speciﬁc Systems, Architectures and Processors, pp. 43-48, July 2008. 

### PDF 第 6 页

\[7\] A. Amira, A. Bouridane and P. Milligan, “Novel Archi- 

### PDF 第 6 页

tecture for Walsh Hadamard Transforms Using Distributed Arithmetic Principles”, IEEE International Conference on Electronics, Circuits and Systems, vol. 1, pp. 182-185, Dec. 2000. 

### PDF 第 6 页

\[8\] A. Amira and S. Chandrasekaran, “Power Modeling and Ef- 

### PDF 第 6 页

\[10\] Tu-Chih Wung, Yu- Wen Huang. Hung-Chi Fang, and Liang- 

### PDF 第 6 页

Gee Chen , “Parallel 4X4 2D transform and inverse transform architecture for MPEG-4 AVC/H. 264”, IEEE International Symposium on Circuits and Systems, vol. 2, pp. II-800-II- 803, May 2003. 

### PDF 第 6 页

\[11\] Basant Kumar Mohanty, Pramod Kumar Meher, and Subodh 

### PDF 第 6 页

Kumar Singhal, “Efﬁcient Architectures for VLSI Implemen- tation of 2-D Discrete Hadamard Transform”, IEEE Interna- tional Symposium on Circuits and Systems, pp. 1480-1483, May 2012. 

### PDF 第 6 页

\[12\] Ricardo Gonzalez, Benjamin M. Gordon, and Mark A. 

### PDF 第 6 页

Horowitz, “Supply and Threshold Voltage Scaling for Low Power CMOS”, IEEE Journal of Solid State Circuits, vol. 32, no. 8, pp. 1210-1216, Aug. 1997. 

