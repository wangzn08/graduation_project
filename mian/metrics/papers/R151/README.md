# Hardware implementation of a Reed-Solomon soft decoder based on information set decoding

[PDF](../../../references/RS/R151-2014.pdf) · SHA-256 8470a8db9d3852723242e62a7679747d6ef17efb11e915465b31ca1246dd966e

共 2 个表格区域、9 行、26 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R151-P005-T01 · PDF 第 5 页 · Table I

TABLE I.

[原表](R151-P005-T01.png) · 提取方式 pdf_text

| 行号 | TABLE I. IMPLEMENTATION RS(63,55) FOR A | RESULTS VIRTEX 7 DEVICE (NUMBER ARCHITECTURE 2) RS(255,239) | FOR THE RS(255,239) AND IN BRACKETS ARE RS(63,55) |
| --- | --- | --- | --- |
| R151-P005-T01-R001 | LUTs | 15.9k | 3100 |
| R151-P005-T01-R002 | FFs | 41.7k | 7480 |
| R151-P005-T01-R003 | BRAMs (36K/18K) | 7/8 (7/6) | 1/5 (1/3) |
| R151-P005-T01-R004 | fmax | 280 MHz | 300 MHz |
| R151-P005-T01-R005 | throughput | 1190 (200) MBit/s | 690 (170) MBit/s |
| R151-P005-T01-R006 | gain | 0.75 dB | 1.4 dB |

## R151-P006-T01 · PDF 第 6 页 · Table II

TABLE II.

[原表](R151-P006-T01.png) · 提取方式 pdf_text

| 行号 | TABLE II. implementation (algorithm) | COMPARISON IMPLEMENTATIONS FPGA | FOR LUTs | WITH OTHER RS(255,239) FFs | SOFT ON FPGA throughput (MBit/s) | DECODER gain over HDD (FER=10−4) |
| --- | --- | --- | --- | --- | --- | --- |
| R151-P006-T01-R001 | \[15\] (ABP) | Stratix II | 43.7k | n/a | 32 | 0.75 dB |
| R151-P006-T01-R002 | \[12\] (Chase) | Virtex 5 | 117k | 143k | 50 | 0.7 dB |
| R151-P006-T01-R003 | new proposed | Virtex 5 | 13.7k | 41.8k | 805 | 0.75 dB |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—Soft decision decoding of Reed-Solomon codes can largely improve frame errors rates over currently used hard decision decoding. In this paper, we present a new hardware implementation for soft decoding of Reed-Solomon codes based on information set decoding. To our best knowledge this is the ﬁrst hardware implementation of information set decoding for long Reed-Solomon codes. We propose a reduced complexity version of the decoding algorithm, that is optimized for efﬁcient hardware implementation and enables high throughput. The decoder was implemented on a Virtex 7 FPGA, achieving a gain of 0.75 dB compared to conventional hard decision decoding and a throughput of up to 1.19 GBit/s for the widely used RS(255,239). This gain in FER is achieved with less complexity and more than 15x larger throughput than other state-of-the-art architectures. 

### PDF 第 1 页

Forward error correction is an essential component of today’s communication systems. In many applications and communication standards Reed-Solomon (RS) codes are uti- lized, either as a standalone channel code or in concatenation with convolutional codes, e.g. \[2\]. In this paper, we will put our main focus on the RS(255,239) code, because of its capital importance for real world communication systems. 

### PDF 第 1 页

Soft decoding for block codes gained a lot of attraction in the last 20 years driven by Turbo and LDPC codes \[11\]. These codes have previously demonstrated the advantage of soft decoding. RS codes are mainly hard decoded with HDD, because the decoding heuristics for Turbo and LDPC codes can not directly be applied to RS codes (due to the dense struc- ture of RS codes). However recently soft decoding heuristics have been proposed using different approaches, that exhibit very different FER and complexity. A selection of interesting algorithms can be found in \[5\], \[6\], \[8\], \[9\], \[14\], \[16\], \[19\]. 

### PDF 第 1 页

Up to now, few hardware implementations on ASICs and FPGAs have been proposed for soft decoding of the RS(255,239) code. One trend becoming apparent are imple- mentations based on Chase decoding \[6\], especially the closely related low-complexity chase (LCC) algorithm \[5\]. These hardware implementations feature low hardware complexity \[4\] \[10\] \[13\]. However, this low complexity comes at the expense of a rather poor FER. Implementations based on LCC provide only little FER gain over HDD in the order of 0.3−0.4 dB. 

### PDF 第 1 页

Another trend are implementations, that provide larger gains in FER. In \[15\] a FPGA implementation of a soft decoder for a (shortened) RS(255,239) was presented based on the adaptive belief propagation (ABP) algorithm \[14\]. It features 0.75 dB gain (@FER = 10−4) and a throughput of 32 MBit/s on a Stratix II FPGA. Another implementation based on the stochastic Chase algorithm in \[12\] features 0.7 dB gain (@FER = 10−4) at a throughput of 50 MBit/s on a Virtex 5 FPGA. Although the implementations based on ABP \[15\] and the stochastic Chase algorithm \[12\] feature a comparatively large gain in FER, they achieve only small throughputs. So it is desirable to look for new algorithms, that provide a more efﬁcient approach and lead to implementations with a large FER gain and high throughput. Hardware implementations that provide larger gains in FER and high throughput are yet not known. 

### PDF 第 1 页

In this paper, we present a new hardware implementation based on a different algorithmic approach, that was so far not considered for RS codes. We implement a decoder based on information set decoding \[7\] called ordered-statistics decoding (OSD) \[9\] in a reduced complexity version (a modiﬁcated ver- sion of \[3\]). To our best knowledge this is the ﬁrst implementa- tion of information set decoding for long Reed-Solomon codes. Instead of implementing the OSD algorithm straightforward, we consider a simpliﬁed version, which considerably reduces the hardware complexity. We present a FPGA implementation for the RS(255,239) and RS(63,55) code. For the RS(255,239) we achieve a gain of 0.75 dB at a throughput of 1.19 GBit/s. For the RS(63,55) code FER gain is 1.4 dB at a throughput of 690 MBit/s. 

### PDF 第 3 页

After ﬂipping the MRP error bit at j, the syndrome is calcu- lated again and the remaining LRIPs errors are corrected by performing OSD(0). 

### PDF 第 3 页

We have to point out, that the syndrome weight based OSD does not exactly perform OSD, but merely approximates OSD behaviour. The crucial part is the decision for OSD(0) (only LRIP errors) or OSD(1) (MRP and LRIP errors), which can not always be accomplished correctly by the syndrome weight. However, as can be seen in Fig. 3, this approach works well for the RS(255,239) code and considerably reduces the complexity of OSD. For more detailed information on the syndrome weight OSD please refer to \[3\]. 

### PDF 第 3 页

HDD OSD(1) OSD(1), HDD aided reduced complexity algorithm 

### PDF 第 3 页

3) list decoding: Since OSD is a list decoding algorithm, it is usually required to calculate the sum in Eq. 1 for every candidate code word. The candidate code words include the OSD(0) and the HDD code word as well as K code words from OSD(1). Calculating Eq. 1 is very costly in costly both in time and hardware resources. However here the calculation is avoided by evaluating syndrome weights. In OSD(1) the syndrome weights after the bit ﬂips are immediately evaluated. Among all K OSD(1) candidates the one with the smallest weight is selected (Step 4 in Fig. 4). If ﬁnally the syndrome weight falls below the weight threshold Θ additional OSD(0) is assumed to be successful, otherwise OSD is declared as decoding error and the HDD solution is output (Step 5 in Fig. 4). Since the syndrome weight is a sum of M 1 bit values, it is much less complex than evaluating the sum of N (ﬁxed point) LLRs values in Eq. 1. 

### PDF 第 3 页

The reduced complexity OSD algorithm for our hardware implementation is summarized in Fig. 4. An evaluation of the FER performance is shown in Fig. 3. 

### PDF 第 3 页

3) calculate the syndrome ˆs = ˆH¯yT and its binary weight wgt (ˆs) 

### PDF 第 3 页

update the syndrome ˆs = ˆs⊕ˆhj and wgt (ˆs), goto 5 

### PDF 第 3 页

5) If wgt (ˆs) ≤Θ: /* only LRIP errors remaining */ For all ˆsi = 1, ﬂip the LRIP l, for which ˆhil = 1 output OSD result, terminate else perform HDD on ¯y and output HDD result, terminate 

### PDF 第 3 页

Fig. 4. Reduced complexity OSD(1) based on the syndrome weight, that we have implemented 

### PDF 第 6 页

elimination utilizes approximately 10.5k out of 15.9k LUTs and 35.7k out of 41.7k FFs. 

### PDF 第 6 页

implementation (algorithm) FPGA LUTs FFs throughput (MBit/s) gain over HDD (FER=10−4) 

### PDF 第 6 页

In terms of FER gain, our architecture is comparable to the state-of-the-art implementations (gain of 0.7-0.75 dB). However our decoder achieves this FER gain with signiﬁcantly higher throughput and considerably less resource utilization. 

### PDF 第 6 页

To our best knowledge we presented the ﬁrst soft decoder for long RS codes based on information set decoding. We implemented a reduced complexity version of ordered-statistics decoding, that simpliﬁes the implementation and improves FER. The decoder has been implemented on a Xilinx Virtex 7 FPGA. The decoder’s FER performance is state-of-the-art. This is achieved with more than 15x higher throughput and less resource consumption than state-of-the-art solutions. It shows, that information set decoding is an efﬁcient approach for hardware implementations of soft decision RS decoding. 

### PDF 第 6 页

\[1\] Xilinx LogiCORE IP Reed-Solomon Decoder. http://www.xilinx.com/products/intellectual-property/DO-DI-RSD.htm, March 2013. \[2\] IEEE 802.16. Local and metropolitan area networks; Part 16: Air Interface for Fixed and Mobile Broadband Wireless Access Systems; Amendment 2:Physical and Medium Access Control Layers for Com- bined Fixed and Mobile Operation in Licensed Bands. \[3\] A. Ahmed, R. Koetter, and N. R. Shanbhag. Performance analysis of the adaptive parity check matrix based soft-decision decoding algorithm. In Proc. Conf Signals, Systems and Computers Record of the Thirty-Eighth Asilomar Conf, volume 2, pages 1995–1999, 2004. \[4\] Wei An. Complete VLSI Implementation of Improved Low Complexity Chase Reed-Solomon Decoders. PhD thesis, Massachusetts Institute of Technology, September 2010. \[5\] J. Bellorado and A. Kavcic. A Low-Complexity Method for Chase- Type Decoding of Reed-Solomon Codes. In Proc. IEEE Int Information Theory Symp, pages 2037–2041, 2006. \[6\] D. Chase. Class of algorithms for decoding block codes with channel measurement information. IEEE Transactions on Information Theory, 18(1):170–182, 1972. \[7\] B. Dorsch. A decoding algorithm for binary block codes andJ-ary output channels (Corresp.). IEEE Transactions on Information Theory, 20(3):391–394, 1974. \[8\] M. El-Khamy and R. J. McEliece. Iterative algebraic soft-decision list decoding of Reed-Solomon codes. IEEE Journal on Selected Areas in Communications, 24(3):481–490, 2006. \[9\] M. P. C. Fossorier and Shu Lin. Soft-decision decoding of linear block codes based on ordered statistics. IEEE Transactions on Information Theory, 41(5):1379–1396, 1995. \[10\] F. GarcÃa-Herrero, J. Valls, and P.K. Meher. High-Speed RS(255, 239) Decoder Based on LCC Decoding. Circuits, Systems, and Signal Processing, 30:1643–1669, 2011. \[11\] K. Gracie and M.-H. Hamon. Turbo and Turbo-Like Codes: Principles and Applications in Telecommunications. Proceedings of the IEEE, 95(6):1228–1254, June 2007. \[12\] R. Heloir, C. Leroux, S. Hemati, M. Arzel, and W.J. Gross. Stochastic chase decoder for reed-solomon codes. In New Circuits and Systems Conference (NEWCAS), 2012 IEEE 10th International, pages 5 –8, june 2012. \[13\] Chih-Hsiang Hsu, Yi-Min Lin, Hsie-Chia Chang, and Chen-Yi Lee. A 2.56 Gb/s soft RS (255,239) decoder chip for optical communication systems. In Proc. ESSCIRC (ESSCIRC), pages 79–82, 2011. \[14\] Jing Jiang. Advanced Channel Coding Techniques using Bit-Level Soft Information. Dissertation, Texas A&M University, August 2007. \[15\] M. Kan, S. Okada, T. Maehara, K. Oguchi, T. Yokokawa, and T. Miyauchi. Hardware implementation of soft-decision decoding for Reed-Solomon code. In Proc. 5th Int Turbo Codes and Related Topics Symp, pages 73–77, 2008. \[16\] R. Koetter and A. Vardy. Algebraic soft-decision decoding of Reed-Solomon codes. IEEE Transactions on Information Theory, 49(11):2809–2825, 2003. \[17\] S. Lin and D.J. Costello Jr. Error Control Coding 2nd. Prentice Hall PTR, Upper Saddle River, New Jersey, USA, 2004. \[18\] S. Scholl, C. Stumm, and N. Wehn. Hardware Implementations of Gaussian Elimination over GF(2) for Channel Decoding Algorithms. In Proc. IEEE AFRICON 2013. \[19\] Jin Wenyi and M. Fossorier. Towards Maximum Likelihood Soft Decision Decoding of the (255,239) Reed Solomon Code. IEEE Transactions on Magnetics, 44(3):423–428, 2008. 

