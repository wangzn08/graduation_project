# Efficient architecture for Reed-Solomon decoder

[PDF](../../../references/RS/R142-2012.pdf) · SHA-256 f772798227cdc7adfb6ff837f8357fc8b8f2ef56a15c0fdcb30e443b9417351f

共 2 个表格区域、10 行、56 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R142-P004-F01 · PDF 第 4 页 · Table I

TABLE I

[原表](R142-P004-F01.png) · 提取方式 pdf_text

| 行号 | which has a COMPARISON | core size of OF HARDWARE LATENCY OF KES \[4\] | about TABLE COMPLEXITY, UNIT FOR \[5\] | 0.72×0.72 I CRITICAL RS(255,239) \[6\] | mm2. PATH DECODERS \[8\] | DELAY, AND Ours |
| --- | --- | --- | --- | --- | --- | --- |
| R142-P004-F01-R001 | Multipliers | 64(a) | 4(a) | 4 | 36 | 4 |
| R142-P004-F01-R002 | Adders | 64 | 2 | 2 | 18 | 2 |
| R142-P004-F01-R003 | DFFs | 628 | 170 | 64 | 36 | 61 |
| R142-P004-F01-R004 | Muxs | 322 | 30 | 4 | 36 | 5 |

## R142-P004-F02 · PDF 第 4 页 · Table II

TABLE II

[原表](R142-P004-F02.png) · 提取方式 pdf_text

| 行号 | (a) 3-stage pipelined PERFORMANCE | multiplier. COMPARISON \[4\] | TABLE WITH DESIGNS \[5\] | II VARIOUS \[6\] | RS(255,239) \[7\](a) | DECODER \[8\] | Ours |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R142-P004-F02-R001 | Technology | (μm) 0.13 | 0.13 | 0.18 | 0.16 | 0.09 | 0.18 |
| R142-P004-F02-R002 |  | 115500 | 24600 | 20614 | 38500 | 19700 | 12668 |
| R142-P004-F02-R003 | Clock rate (MHz) | 770 | 625 | 400 | 112 | 400 | 425 |
| R142-P004-F02-R004 | Latency (cycles) | 355 | 522 | 502 | 168 | 271 | 483 |
| R142-P004-F02-R005 |  | 6160 | 5000 | 3200 | 40 | 3200 | 3400 |
| R142-P004-F02-R006 | AT complexity | 104 | 27.3 | 27.9 | 193.4 | 49.25 | 14.9 |

## 正文指标与公式原文

### PDF 第 1 页

Department of Electrical Engineering, National Cheng-Kung University   No.1, University Road, Tainan City 701, Taiwan (R.O.C.)     Email: shiehm@mail.ncku.edu.tw        Abstract—An efficient Reed-Solomon (RS) decoder design based  on the reformulated inversionless Berlekamp-Massey (RiBM)  algorithm is presented in this paper. Applying the developed  control scheme and the simplified boundary cell, the resulting  design can significantly reduce the hardware complexity and  have a high throughput rate. Compared with the related works,  the proposed design has the advantage of area-time complexity.  With TSMC 0.18μm process, the simulation results reveal that  the developed RS(255,239) decoder can operate up to 425MHz  and achieve a throughput rate of 3.4Gbps with a total gate count  of 12,668.  

### PDF 第 1 页

Reed-Solomon (RS) codes possess powerful correcting  capability of burst errors, and have been widely applied in  many storage and digital communication systems. An RS  decoder generally contains three main blocks: the syndrome  computation (SC) unit, the key equation solver (KES) unit,  and the Chien search and error evaluation (CSEE) unit.  Among the three building blocks, the KES unit employed to  find out both the error locator and the error evaluator  polynomials is the most critical part on the design of RS  decoders. The Euclidean \[2-7\] and the Berlekamp-Massey  (BM) algorithms \[1\]\[8-11\] are the commonly used algorithms  to solve the key equation. In general, the architectures  designed based on the Euclidean algorithm for solving key  equation are regular. Compared with the Euclidean algorithm,  the computational complexity of the BM algorithm is lower,  but the corresponding architecture is less regular and has a  longer critical path delay. Fortunately, the reformulated  inversionless Berlekamp-Massey (RiBM) algorithm \[11\] has  greatly relaxed the criticism on the irregular architecture and  longer timing based on the BM algorithm.  

### PDF 第 1 页

The RS(255,239) code, adopted for the submarine fiber- optic system \[12\], has a well coding gain for error correction.  To fit the requirement of optical systems, several RS(255,239)  decoder designs used pipelined multipliers to reduce the  critical path delay and applied parallel architectures to obtain a  higher throughput rate \[4\]. However, such architecture is not  cost-effective and requires a larger number of clock cycles to  solve the key equation. In addition, two area-efficient  architectures based on the Euclidean algorithm were presented  in \[5\]\[6\]. The authors employed the pipelined recursive and  the pre-computation method, respectively, to gain high  

### PDF 第 1 页

throughput rates with the folded architectures. To reduce the  hardware complexity, a truncated BM architecture \[8\] is  proposed to remove the redundant processing elements of the  KES unit. In this paper, we present an area-efficient RS  decoder based on the RiBM algorithm, which can retain the  throughput rate of the original RiBM architecture. Together  with the boundary cell simplification, the proposed RS  decoder reduces the hardware requirement by about 38% and  has a higher operating speed than that in \[6\]. Simulation  results shows that the proposed RS(255,239) decoder can  operate up to 425 MHz with a total gate count of 12,668 based  on the TSMC 0.18μm process.  

### PDF 第 1 页

This section first gives a brief review of the notation and  decoding of RS codes. We then describe the decoding of RS  codes and summarize the RiBM architecture developed in  \[10\], which forms the basis of this work.  

### PDF 第 1 页

A. RS Codes Decoding  A primitive (n, k) RS code is defined over GF(2m), where  n=2m1 and k are the codeword and information length,  respectively, with each symbol being m-bit wide. The error- correcting capability of the code is t = (nk)/2. Let S(x) = s0 +  s1x + … + s2t-1x2t-1  denote the syndrome polynomial, where si,  0≤i≤2t-1, are the computed syndrome values. Given S(x), the  error locator polynomial Λ(x) and the error evaluator  polynomial Ω(x) can be obtained using the Euclidean  algorithm or the BM algorithm to solve the key equation:  

### PDF 第 2 页

B. RiBM Architecture  The proposed architecture is based on the RiBM algorithm.  For completeness, we briefly review the RiBM algorithm \[11\]  below. The basic idea of the RiBM algorithm is to remove the  data dependency in the iterative loop at the cost of increased  computation complexity so that the critical path can be  reduced. Figure 1(a) shows the RiBM architecture with its  initial values indicated in rectangular boxes inside the  processing element, denoted as PE1, whose detailed circuit  design is depicted in Fig. 1(b). The overall RiBM architecture  is in correspondence with the polynomial  i t 

### PDF 第 2 页

The key features of the RiBM architecture are summarized as  follows: (i) it can operate in very high speed with the critical  path delay equal to Tmult + Tadd, where Tmult and Tadd,  respectively, represent the delays of the finite-field multiplier  and adder; (ii) the coefficient updates of polynomials, Λ(x)  and Ω(h)(x), where Ω(h)(x) is the new error evaluator  polynomial after reformulation, are computed simultaneously  using a single array of 3t+1 PE1 cells; (iii) the coefficients of  Λ(x) shift left (from the right-hand side of the array) as the  iterations proceed. Note that in Fig. 1(a), the variables ωi (h) and  λi denote coefficients of the new error evaluator Ω(h)(x) and  Λ(x), respectively. For more detailed information, please refer  to the reference \[11\].  

### PDF 第 2 页

Assume that both the SC and the CSEE units of the  pipelined designs are operated in a serial manner. This implies  that 255 clock cycles are needed to complete their tasks for an  RS(255,239) code. In contrast, the KES unit solves the key  equation in 2t=16 clock cycles just as the original RiBM  architecture does. Compared with the SC and the CSEE units,  the KES unit contains a large amount of idle time; therefore,  employing a folded RiBM architecture instead of the original  RiBM architecture can improve the utilization of the KES unit.  

### PDF 第 2 页

A. Boundary Cell Simplification  In fact, for a t-error-correcting capability RS(n,k) decoder,  the increased cycles by applying the folding technique will not  result in performance degradation as long as the constraint  2×t×f ≤ n holds, where f denotes the folding factor. Since the  code RS(255,239) has the capability of correcting 8 errors, the  number of PE1 cells required in the corresponding architecture  is 25. Using a straightforward method, we might design the  KES unit with f = 5 to obtain a balanced folded structure with  ten multipliers, which is not efficient in our opinion. Instead,  we can choose f = 13 to get a cost-effective solution for the  target RS(255,239) decoder. However, such an arrangement  will result in an unbalanced folded structure and has  potentially redundant execution time. To solve this problem,  we observe the coefficient  24 ~δ of the highest term of  ) ( ~ x Δ  and  find  ) ( 25 ~ r δ = 0 for all values of r; therefore, the update equation  (2) can further be expressed as:  

### PDF 第 2 页

In addition, since the initial value  1 ~ ) 0 ( 24 = θ , the boundary cell  PE124 can be simplified to contain only one 8-bit register, one  8-bit multiplexer, one 1-bit register and one 2-input AND gate  for updating  24 ~δ , as shown in Fig. 2. As a result, no multiplier  is required in this boundary cell. Excluding this boundary cell,  the number of PE1 cells required in RS(255,239) decoder  design can be thought of 24. In this manner, we obtain a low- complexity architecture with f = 12. The proposed architecture  only contains 4 multipliers, which is exactly the same number  as the design with f = 13.  

### PDF 第 3 页

B. Folded RiBM (FRiBM) Architecture  Figure 3 shows the proposed folded architecture with its  initial values indicated in the folded PE (FPE) cells. The  architecture consists of 2 FPE cells together with a boundary  cell. More specifically, each FPE cell is derived from a folding  structure of 12 PE1 cells, in which the 12 pairs of registers in  each FPE cell share the same arithmetic resources. In Fig. 3,  three extra registers, denoted as Di for 0 ≤ i ≤ 5, are employed  to reduce the critical path delay, and the signal SEL is  introduced to control the folded dataflow. Hence, (12+2) clock  cycles are needed to complete the operations in each iteration.  

### PDF 第 3 页

At the end of the 16-th iteration, we can obtain both the  coefficients of Ω(h)(x) and Λ(x) at the positions of  0 ~δ  to  7 ~δ  and  

### PDF 第 3 页

8 ~δ  to  16 ~δ , respectively. The total number of clock cycles  needed to calculate Ω(h)(x) and Λ(x) is 16×(12+2) = 224. As  described above, the increased cycle counts resulting from  adopting the folding scheme do not lead to performance  degradation. The architecture designed based on the proposed  folding scheme can efficiently handle the data flow, and can  operate at high speeds with a significant hardware reduction as  compared to conventional parallel architectures.  

### PDF 第 3 页

C. Hardware Utilization  Figure 4 depicts the overall architecture of the proposed  RS decoder, in which the FIFO is employed to compensate for  the delays of the three main blocks. Since the total number of  clock cycles spent in the KES unit is 224, which is less than  the codeword length 255, there is no performance degradation  in the proposed FRiBM architecture. Figure 5 draws the  timing relationship among the three units of the RS(255,239)  decoder. Compared with the original RiBM architecture, the  idle time of the developed KES unit could be greatly reduced.  This implies that the hardware utilization of the proposed  decoder can be improved with the pipelining strategy, and the  proposed decoder has the advantage of low area requirement.  

### PDF 第 3 页

From the proposed architecture, a low-complexity  RS(255,239) decoder has been coded in Verilog hardware  description language and synthesized using the Design  Compiler from Synopsys. Simulation results show that the  proposed design can operate up to 425MHz with a total gate  count of 12,668 when implemented in the TSMC 0.18μm  technology. To show the effectiveness of the proposed FRiBM  architecture, Table I lists the complexity analysis of related  works. From this table, one can see that the proposed FRiBM  architecture possesses the lowest hardware complexity as  compared with the related studies, and has a lower critical path  

### PDF 第 4 页

delay than the design in \[6\]. To have a better feel of the  comparison, Table II lists the performance of various  RS(255,239) decoder designs. Although the results in \[4\] and  \[5\] show faster throughput rates than ours, their designs reveal  much higher hardware complexities because of the use of  pipelined multipliers to reduce the critical path delays.  Compared with the results in \[6\], the proposed design exhibits  a reduction of about 38% in the hardware requirement and can  also operate at a higher frequency for obtaining a higher  throughput. For a fair comparison, we define the area-time  (AT) complexity as follows:  

### PDF 第 4 页

AT = (# Gates / Clock rate) × (0.09μm / Technology).  

### PDF 第 4 页

Compared with all the designs listed in Table II, the proposed  RS decoder consumes the least gate count and has the smallest  AT complexity. Note that the comparison of the total gate  counts of decoders was conducted by excluding the effect of  the FIFO used to buffer the received input symbols. The  layout view of the proposed RS(255,239) decoder designed  with FIFO for buffering input symbols is shown in Fig. 6,  which has a core size of about 0.72×0.72 mm2.  

### PDF 第 4 页

TABLE I  COMPARISON OF HARDWARE COMPLEXITY, CRITICAL PATH DELAY, AND  LATENCY OF KES UNIT FOR RS(255,239) DECODERS  

### PDF 第 4 页

Critical path  delay  3Tor2+Txnor2 +Tmux2  3Tor2+Txnor2 +Tmux2  Tmux2+Tmult +Txor2  Tmux3+Tmult +Txor2  Tmult  

### PDF 第 4 页

Latency of KES  80  255  255  16  224  

### PDF 第 4 页

# Gates of Decoder  (w/o FIFO)  115500  24600  20614  38500  19700  12668  

### PDF 第 4 页

Clock rate (MHz)  770  625  400  112  400  425  

### PDF 第 4 页

Latency (cycles)  355  522  502  168  271  483  

### PDF 第 4 页

Throughput  (Mbps)  6160  5000  3200  40  3200  3400  

### PDF 第 4 页

AT complexity  104  27.3  27.9  193.4  49.25  14.9  

### PDF 第 4 页

In this paper, we described the design of a low-complexity  RS(255,239) decoder based on the proposed FRiBM  architecture for optical communication systems. Simulation  results reveal that the throughput rate of the proposed RS  

### PDF 第 4 页

  Technology TSMC 0.18 μm   Clock rate  425MHz    Throughput  3400Mbps    Gate count  33164    Core size  0.72×0.72 mm2 

### PDF 第 4 页

\[1\] S. B. Wicker and V. K. Bhargava, Reed-Solomon Codes and Their  Applications, New York: IEEE Press, 1994.  \[2\] H. M. Shao, T. K. Truong, L. J. Deutsch, J. H. Yuen, and I. S. Reed, “A  VLSI Design of a Pipeline Reed-Solomon Decoder,” IEEE Trans.  Comput., vol. C-34, no. 5, pp. 393-402, May 1985.  \[3\] J. H. Baek and M. H. Sunwoo, “New Degree Computationless  Modified Euclidean Algorithm and Architecture for Reed-Solomon  Decoder,” IEEE Trans. VLSI Syst., vol. 14, no. 8, pp. 915-920. Aug.  2006.  \[4\] H. Lee, “High-Speed VLSI Architecture for Parallel Reed-Solomon  Decoder,” IEEE Trans. VLSI Syst., vol. 11, no. 2, pp. 288-294, Apr.  2003.  \[5\] H. Lee, “A High-speed Low-complexity Reed-Solomon Decoder for  Optical Communications,” IEEE Trans. Circuits Syst. Part II, vol. 52,  no. 8, pp. 461-465, Aug. 2005.  \[6\] H. Y. Hsu, A. Y. Wu and J. C. Yeo,  “Area-efficient VLSI Design of  Reed-Solomon Decoder for 10GBase-LX4 Optical Communication  Systems,” IEEE Trans. Circuits Syst. Part II, vol. 43, no. 4, pp. 1019- 1027, Nov. 2006.  \[7\] L. Song, M.-L. Yu, and M. S. Shaffer, “10 and 40-Gb/s Forward error  correction devices for optical communications,” IEEE J. Solid-State  Circuits, vol. 37, no. 11, pp. 1565–1573, Nov. 2002.  \[8\] H. Lee, “Area-efficient truncated Berlekamp-Massey architecture for  Reed-Solomon decoder,” IET Electronics Letters, vol. 47, no. 4, pp.  241-243, Feb. 2011.  \[9\] J. L. Massey, “Shift-register Synthesis and BCH Decoding,” IEEE  Trans.  Inform. Theory, vol. IT-15, no. 1, pp. 122-127, Jan. 1969.  \[10\] M. D. Shieh, Y. K. Lu, S. M. Chung, and J. H. Chen, “Design and  implementation of efficient Reed-Solomon decoders for multi-mode  applications,” in Proc. IEEE Int. Symp. Circuits Syst., May 2006, pp.  289-292.  \[11\] D. V. Sarwate and N. R. Shanbhag, “High-speed Architectures for  Reed-Solomon Decoders,” IEEE Trans. VLSI Syst., vol. 9, no. 5, pp.  641-655. Oct. 2001.  \[12\] Telecommunication Standardization Section, International Telecom.  Union, “Forward Error Correction for Submarine Systems,” ITU,  Geneva, Switzerland, ITU-T Recommendation G.975, Oct. 2000.  

