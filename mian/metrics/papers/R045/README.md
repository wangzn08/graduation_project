# Reconfigurable Galois Field multiplier

[PDF](../../../references/POLY_GF/R045-2014.pdf) · SHA-256 cd943b2a3ecaec26c632fb1c6a74b74a456d8f4228745178ccf98564a0c22f2e

共 3 个表格区域、16 行、47 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R045-P001-T01 · PDF 第 1 页 · Table 1

Table 1 Primitive polynomial.

[原表](R045-P001-T01.png) · 提取方式 pdf_text

| 行号 | 列1 | Table 1 Primitive m | 列3 | polynomial. | Polynomial | 列6 | 列7 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R045-P001-T01-R001 |  | 4 | 8 | 9 | 1 | 9 | 14 |
| R045-P001-T01-R002 |  | 5 | 8 | 9 | 1- | 9 | 13 |

## R045-P003-F01 · PDF 第 3 页 · Table 2

Table 2  Comparisons of delay time(ns)

[原表](R045-P003-F01.png) · 提取方式 pdf_text

| 行号 | Table 2 Comparisons Device | for m = 8. of delay time(ns) \[5\] Xilinx-Virtex -V100FG256 | \[6\] Xilinx-Virtex -V100FG256 | \[9\] Xilinx-Virtex -V100FG256 |
| --- | --- | --- | --- | --- |
| R045-P003-F01-R001 | !"#$% | 12.341 | 12.794 | - |
| R045-P003-F01-R002 | !"#'% | 14.475 | 17.962 | 13.2 |
| R045-P003-F01-R003 | !"#(% | 14.781 | 18.101 | - |
| R045-P003-F01-R004 | !"#)% | 16.915 | 22.460 | 14.3 |
| R045-P003-F01-R005 | !"#&% | 17.516 | 24.311 | - |
| R045-P003-F01-R006 | !"#*% | 20.401 | 28.746 | 15.1 |
| R045-P003-F01-R007 | !"#+'% | 26.158 | 34.723 | 19.2 |

## R045-P003-T01 · PDF 第 3 页 · Table 3

Table 3  Comparisons of slices

[原表](R045-P003-T01.png) · 提取方式 pdf_text

| 行号 | of | slices \[5\] Xlinx-Virtex -V100FG256 | \[6\] Xlinx-Virtex -V100FG256 | \[9\] Xlinx-Virtex -V100FG256 |
| --- | --- | --- | --- | --- |
| R045-P003-T01-R001 |  | 6 | 9 | - |
| R045-P003-T01-R002 |  | 10 | 15 | 10 |
| R045-P003-T01-R003 |  | 15 | 22 | - |
| R045-P003-T01-R004 |  | 22 | 33 | 19 |
| R045-P003-T01-R005 |  | 30 | 43 | - |
| R045-P003-T01-R006 |  | 37 | 52 | 32 |
| R045-P003-T01-R007 |  | 105 | 153 | 83 |

## 正文指标与公式原文

### PDF 第 1 页

Galois Field (GF) is widely used in digital signal processing,  cryptography and channel coding. In the fields every GF stands  alone and GF multiplication is inconvenient operation in   different GF. Therefore a particular circuit is designed  according to different GF lengths. In order to reduce the time of designing but increase applicability, this paper proposes the  Reconfigurable Galois Field multiplier (RGFMUL) which is  applicable in various GF.  RGFMUL has currently used a combination logic circuit and  sequential logic circuit \[1\]-\[4\], while this paper provides a  RGFMUL only using combinational logic circuits that is  important because the circuit can reduce delay time and gate  count.  This work provides the RGFMUL architecture is similar to  the implementation presented in \[5\]-\[7\]. But the RGFMUL of  this paper reduces the area and easier extend requirement of  operation. This work provides a special cell which calculates  general multiplication and Linear Polynomial Reduction (LPR)  at the same time.  

### PDF 第 1 页

In principle the arithmetic of GF is different from general  arithmetic, GF addition and GF multiplication can be viewed as  Exclusive-or gate and multiplication modulo p(x). Example  two symbols a multiply b then mod primitive polynomial \[8\].GF multiplication is calculated by AND gate and products X are added which is similar to general multiplication as shown  below: 

### PDF 第 1 页

2014 International Symposium on Biometrics and Security Technologies 

### PDF 第 1 页

2014 International Symposium on Biometrics and Security Technologies (ISBAST)    

### PDF 第 2 页

This paper proposes that RGFMUL is applicable at any  length GF multiplication by change primitive polynomial for  different GF. In theory, RGFMUL consists of AND gates and  special cells, which includes product and reduction. The special cell calculates partial product and partial reduction at the same  time which is similar to binary product and division such as  +,-. / 01,-.023405,-.. 

### PDF 第 2 页

Figure 1 shows a special cell that receives 2 multipliers, precedent result (pr), primitive polynomial (pp), quotient (q), and produces an output which can be written as equation 1. 

### PDF 第 2 页

RGFMUL for ;<,=&. is composed of 4 AND gates and 12  special cells, which has rows that are similar to LPR and the  dash line is quotient to use in the next row as shown in Fig. 2.  Special cells are according to a relationship of wiring, for  example equation 1 can be written as below: 

### PDF 第 2 页

6>? 7 @+AB?0/01AB>C080@5AB? 0/06>B)D)C08006>B)D?E) (2) where m is GF length, i and j are row and column. 

### PDF 第 2 页

In order to arbitrarily calculate different GF multiplication,  one way is to add an extra GF length controller as show in Fig.  3. The GF length controller makes GF multiplier structure  receive various primitive polynomials. The GF length controller is composed of Memory and MUX which receives a  signal ctrl, and outputs the primitive polynomial as show in  Fig.4. 

### PDF 第 2 页

The memory of GF length controller presets primitive  polynomials and connects MUX to choose a primitive  polynomial. The signal ctrl is the selecting of MUX which  connects the desired input to the output. GF multiplier structure modifies the data path according to primitive polynomial. In  Fig. 4, the user adds the primitive polynomial to the memory according to the need of GF length, while the GF multiplier structure extends to the largest GF length. For example when  the length of the GF is m = 8 it can calculate any GF  multiplication that is m F08. The memory presets primitive  polynomial as shown in the following table1 m=4 to m=8 and  The GF multiplier structure extends to 8x8 as shown in Fig. 5. 

### PDF 第 3 页

The result is the comparison of the RGFMUL of this paper,  compared with other RGFMUL with close circuit structures \[5\],  \[6\], \[9\] and other recent RGFMUL \[10\] which is indicated in  Table 2 and 3. The results of \[9\] and \[10\] are provided by \[9\]  and \[10\], while the researchers use Verilog HDL to obtain the  results on a Xilinx FPGA device of \[5\], \[6\], and the RGFMUL  of this work. In order to compare \[10\] with the RGFMUL of  this work, the results are listed the different device, which  Altera- Stratix II and Xlinx-Virtex4 have close performance  \[11\].  

### PDF 第 3 页

The results include the number of the Slices and the  Maximum combinational path delay, respectively as shown in  tables 2 and 3. Both Table 2 and Table 3 have an item  reconfiguration which is RGFMUL with controller for  !"#$% ~  !"#&% and can replace  !"#$% ~  !"#&%. 

### PDF 第 3 页

The maximum combinational path delay of the RGFMUL in  this paper is faster than \[5\], \[6\] and \[10\]. The RGFMUL with  controller increases the number of data paths so that the  Maximum combinational path delay of reconfiguration rises as  shown in table 2.ġThe slices of the RGFMUL in this paper are  more than \[9\] but less than \[5\] and \[6\]. The reconfiguration in  this work uses 47 slices.  !"#$% to the sum of  !"#&% is 80  slices. The reconfiguration replaces  !"#$% ~  !"#&% which can  reduce the number of slices by 33 slices. Table 2  Comparisons of delay time(ns)  

### PDF 第 4 页

\[1\] L. Song and K.K. Parhi, “Efficient finite field serial/parallel  multiplication,” Proc. of International Conf. on Application Specific  Systems, Architectures and Processors, Chicago, pp. 72-82, 1996.  \[2\] C.W. Chiou, C.Y. Lee and J. M. Lin, “ Finite  eld polynomial multiplier  with linear feedback shift register,”J. Sci. Eng., 2007, 10, (3), pp. 253– 264.  \[3\] T.H. Kim, S.C. Kim, C.H. Kim, C. P. Hong, “ Scalable Montgomery  Multiplier for Finite Fields  !"#$ and  !"%&$,”IEEE DELTA 2008, pp.  458-461.  \[4\] D. Pamula and A. Tisserand, “  !"%&$ finite-field multipliers with  reduced activity variations,” In 4th International Workshop on the  Arithmetic of Finite Fields, volume 7369 of LNCS, pp. 152-167, Bochum,  Germany, July 2012.  \[5\] M. Matsumoto and K. Murase, “Multiplier in a galois field, ” U.S. Patent,  No. US4918638 A, 1990.  \[6\] N. Iliev, J.E. Stine and N. Jachimiec, “Parallel Programmable Finite Field   !"%&$ Multipliers,” In Proc. IEEE Comp. Soc. Annual Symp. VLSI  Emerging Trends (ISVLSI'04), pp. 299-302, Feb. 2004. \[7\] J. Garcia and M. J. Schulte, “A combined 16-bit binary and dual Galois  field multiplier,” in Proceedings of the IEEE International Symposium on Circuits and Systems, pp. 63–68, 2002.  \[8\] C. K. P. Clarke, “Reed-Solomon error correction,” BBC R&D White Paper, WHP 031, July 2002.  \[9\] Imaña, J.L “Reconfigurable Implementation of Bit-Parallel Multipliers  over  !"%&$ for Two Classes of finite Fields,” In: ICFPT 2004, pp. 287– 290, 2004.  \[10\] H. Yi, S. Tang, and L. Xu, "A Versatile Multi-Input Multiplier over Finite  Fields." IACR Cryptology ePrint Archive 2012: 545.  \[11\] Altera, “Stratix II vs. Virtex-4 Performance Comparison,” White Paper, ver. 2.0 , Altera, Inc, September 2006.  

