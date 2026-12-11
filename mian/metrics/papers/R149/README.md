# Advanced hardware architecture for soft decoding Reed-Solomon codes

[PDF](../../../references/RS/R149-2014.pdf) · SHA-256 9867385f6f67f539d38fc56f10a4ea83e7ddc688be158b43e42c991e697da17c

共 1 个表格区域、4 行、19 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R149-P005-T01 · PDF 第 5 页 · Table I

TABLE I

[原表](R149-P005-T01.png) · 提取方式 pdf_text

| 行号 | COMPARISON Decoder (Algorithm) | OF RS(255,239) FPGA | STATE-OF-THE-ART LUTs | TABLE I WITH GAIN FFs | SOFT > 0.5 dB TP \[Mbit/s\] | DECODERS FOR THE gain over HDD @FER=10−4 |
| --- | --- | --- | --- | --- | --- | --- |
| R149-P005-T01-R001 | ABP \[12\] | Stratix II | 43.7k | n/a | 4 | 0.75 dB |
| R149-P005-T01-R002 | OSD \[14\] | Virtex 5 | 13.7k | 41.8k | 805 | 0.75 dB |
| R149-P005-T01-R003 | Chase \[13\] | Virtex 5 | 117k | 143k | 50 | 0.7 dB |
| R149-P005-T01-R004 | proposed | Virtex 5 | 32.4k | 70.2k | 300 | 1.3 dB |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—Soft decision decoding of Reed-Solomon codes im- proves decoding performance considerably in comparison to hard decision decoding. In this paper, we propose an advanced architecture based on information set decoding for processing soft information. The architecture features efﬁcient order-2 reprocess- ing and handling of multiple information sets. Complexity and performance of the architecture for the widely used RS(255,239) are evaluated on a Virtex 5 FPGA. A communications gain of 1.3 dB is achieved, which outperforms to our best knowledge all other state-of-the-art implementations by more than 0.5 dB. 

### PDF 第 1 页

I. INTRODUCTION Reed-Solomon (RS) codes are widely used for forward error correction in communication systems. The application of RS codes ranges from wireless and wired communications to coding for storage devices. An example for a frequently applied RS code is the RS(255,239) (DVB, optical ﬁber etc.). Traditionally, RS codes are decoded with an algebraic hard decision decoder (HDD). This decoder exploits the algebraic structure of the codes and has very low complexity. However, it does not make use of the received bit probabilities, called soft information, that is readily available in modern systems (and utilized e.g. by LDPC and Turbo decoders). Using soft information in the decoder can largely improve the error correction capabilities as was demonstrated extensively in literature. Numerous soft decision decoding algorithms for RS codes have been proposed in the past. Soft decoding the RS(255,239) seems to be exceptionally challenging, because of its compar- atively large block length. Examples for algorithms suitable for decoding the RS(255,239) code are algebraic soft decision \[1\], \[2\], Chase decoding \[3\], adaptive belief propagation \[4\], \[5\] and information set decoding \[6\]–\[8\]. Some of these algorithms have already been implemented in hardware for the RS(255,239), demonstrating their hardware complexity and achievable data throughput (TP). Hardware implementations of soft decoders, that feature low complexity and high throughput, can be found in \[9\]–\[11\]. However, these implementations exhibit only little gain of less than 0.5 dB over HDD in frame error rate (FER). Implementations with larger FER gain can be found in \[12\]–\[14\]. They provide gains of approximately 0.75 dB. Due to the fact, that the maximum possible gain for the RS(255,239) can be expected slightly above 2 dB \[8\], it is worth to investigate hardware architectures and implementations that feature larger gains. 

### PDF 第 1 页

In this paper, we present a new hardware architecture for soft decision decoding of RS codes. The architecture is based on a low complexity variant of information set decoding \[15\], which we have improved for better FER and lower complexity. To evaluate the actual hardware complexity and performance, we have implemented the design on a Xilinx Virtex 5 FPGA. The new architecture and implementation provides, to our best knowledge, an unmatched gain in FER. For the RS(255,239) the gain is 1.3 dB, while achieving a throughput of 300 Mbits/s at FER = 10−4. 

### PDF 第 1 页

A Reed-Solomon code is a non-binary code deﬁned over GF(q = 2P ). It can be represented as a binary linear code using the binary image expansion \[5\]. It has N code bits and K information bits. The number of redundant bits is denoted as M = N −K, the code rate is R = K 

### PDF 第 1 页

N . The code is deﬁned by a binary parity check matrix H of dimension M × N. hij denotes the bit in the ith row and the jth column, hi denotes the ith column vector of H. A valid codeword is denoted by x = (x0, x1, ..., xN−1). The considered transmission system uses BPSK modulation over an additive white Gaussian noise (AWGN) channel. After demodulation on the receiver side the received bits are described as a vector of log likelihood ratios (LLRs) y = (y0, y1, ..., yN−1), yi ∈R, with yi = ln  p(xi=0) p(xi=1)  

### PDF 第 1 页

Information set decoding is a well known technique for decoding linear block codes \[6\]. It basically selects K received bits, called the information set and treats them as information bits of the considered code. Using a diagonalized (or Gaussian eliminated) parity check matrix, the remaining M bits can be 

### PDF 第 1 页

2014 8th International Symposium on Turbo Codes and Iterative Information Processing (ISTC) 

### PDF 第 2 页

The large number of re-encoding operations and the ﬁnal list decoding contributes largely to the complexity of information set decoding. To overcome this complexity, we employ an algorithm proposed in \[15\], that uses the syndrome and its weight to perform re-encoding efﬁciently and avoids complex list decoding. The soft information is then solely required for determining the information set. The remaining parts of the decoding process is executed mainly with bit level operations, which greatly simpliﬁes complexity. The algorithm relies on the simple decoding strategy of OSD and performs order-1 or order-2 reprocessing, which ex- hibits a very good performance in FER. A (slightly simpliﬁed) description of the algorithm in \[15\] can be found in Fig. 1. 

### PDF 第 2 页

We have further improved FER and complexity of the low complexity algorithm of \[15\] by employing 

### PDF 第 2 页

• partial order-2 reprocessing (reduces complexity) We propose to execute the original algorithm several times, each time with a differently chosen information set. Doing so, the chance of a smaller number of errors in the information set increases and therefore FER improves. Note, that this technique has also been applied to similar algorithms in literature \[4\], \[16\]. The additional HDD improves the FER at high SNRs, which is a typical weakness of OSD. Furthermore, the HDD counters a potential error ﬂoor behaviour due to partial order- 2 reprocessing. The HDD codeword is only output, if OSD fails. Failure of OSD can be detected reliably if the (updated) syndrome weight before step 5 in Fig. 1 is still greater than the threshold Θ. Order-2 reprocessing exhibits a very good FER, but also has a large complexity, especially for long codes like the RS(255,239). Therefore, we propose to perform order-2 re- processing only on a fraction of the information set bits. 

### PDF 第 2 页

Fig. 1. Low Complexity OSD based on \[15\] 

### PDF 第 2 页

These bits are chosen to be the least reliable bits in the information set, we call fair reliable bit positions (FRPs). The remaining information set bits are treated by order-1 reprocessing only. Simulations show that the number of bits for order-2 reprocessing of the RS(255,239) can be reduced from 1912 to 250 without any signiﬁcant loss in FER. This leads to a reduction of the number of order-2 re-encodings by a factor of approximately 60 (from 1.8 · 106 to 3.1 · 104). This partial order-2 reprocessing determines two erroneous positions m and n and can be described as (compare with Fig. 1 step 4) (m, n) = argmin i=0,...,N−1 j∈{F RP s} wgt  ˆs ⊕ˆhi ⊕ˆhj  

### PDF 第 2 页

Our modiﬁed algorithm, that is the basis for the hardware architecture and includes the treatment of multiple information sets, partial order-2 reprocessing and an additional HDD, is shown in Fig. 2. 

### PDF 第 2 页

In this section, we propose a hardware architecture for the above developed improved low complexity algorithm. The basic architecture relies on the one introduced for OSD in \[14\]. However, the multiple information sets and the time 

### PDF 第 2 页

2014 8th International Symposium on Turbo Codes and Iterative Information Processing (ISTC) 

### PDF 第 5 页

Decoder FPGA LUTs FFs TP gain over HDD (Algorithm) \[Mbit/s\] @FER=10−4 

### PDF 第 5 页

In the Sorting Unit 8 parallel lanes are implemented. The parallelism in the Fast Order-2 Reprocessing Unit is chosen to be 6. In the design a clock frequency of 110 MHz is achieved. The decoder throughput (TP) is dependent on the required order of reprocessing. Order-1 and 2 reprocessing is much slower than order-0 reprocessing only. In practice order-0 reprocessing is in most cases sufﬁcient. For a realistic case of FER = 10−4 the typical TP is 300 Mbit/s. For lower error rates an even higher throughput is obtained. The FER of the presented implementation is shown in Fig. 9. For the RS(255,239) a gain of 1.3 dB over HDD has been achieved, which outperforms state-of-the-art decoders by more than 0.5 dB. Details on the hardware complexity and resource consump- tion in terms of FPGA look-up tables (LUTs) and ﬂipﬂops (FFs) can be found in Tab. I (BRAMs: 9x18k and 8x36k). Compared with \[14\] it shows the additional effort required to achieve the improved FER. However, the presented ar- chitecture still outperforms the solution based on the Chase algorithm in \[13\] in both throughput and complexity. 

### PDF 第 5 页

Fig. 9. FER performance of the proposed soft decoder and other state-of- the-art implementations for the RS(255,239) vs hard decision decoding 

### PDF 第 5 页

architecture. Its actual hardware complexity has been demon- strated with a FPGA implementation, featuring an unmatched gain of 1.3 dB over HDD with reasonable complexity. 

### PDF 第 5 页

\[1\] R. Koetter and A. Vardy, “Algebraic soft-decision decoding of Reed- Solomon codes,” IEEE Transactions on Information Theory, vol. 49, no. 11, pp. 2809–2825, 2003. \[2\] J. Bellorado and A. Kavcic, “A Low-Complexity Method for Chase- Type Decoding of Reed-Solomon Codes,” in Proc. IEEE Int Information Theory Symp, 2006, pp. 2037–2041. \[3\] D. Chase, “Class of algorithms for decoding block codes with channel measurement information,” IEEE Transactions on Information Theory, vol. 18, no. 1, pp. 170–182, 1972. \[4\] J. Jiang and K. R. Narayanan, “Iterative Soft-Input Soft-Output Decod- ing of Reed–Solomon Codes by Adapting the Parity-Check Matrix,” IEEE Transactions on Information Theory, vol. 52, no. 8, pp. 3746– 3756, 2006. \[5\] M. El-Khamy and R. J. McEliece, “Iterative algebraic soft-decision list decoding of Reed-Solomon codes,” IEEE Journal on Selected Areas in Communications, vol. 24, no. 3, pp. 481–490, 2006. \[6\] B. Dorsch, “A decoding algorithm for binary block codes and J-ary output channels (Corresp.),” IEEE Transactions on Information Theory, vol. 20, no. 3, pp. 391–394, 1974. \[Online\]. Available: http://ieeexplore.ieee.org/stamp/stamp.jsp?arnumber=1055217 \[7\] M. P. C. Fossorier and S. Lin, “Soft-decision decoding of linear block codes based on ordered statistics,” IEEE Transactions on Information Theory, vol. 41, no. 5, pp. 1379–1396, 1995. \[8\] J. Wenyi and M. Fossorier, “Towards Maximum Likelihood Soft Deci- sion Decoding of the (255,239) Reed Solomon Code,” IEEE Transac- tions on Magnetics, vol. 44, no. 3, pp. 423–428, 2008. \[9\] W. An, “Complete VLSI Implementation of Improved Low Complex- ity Chase Reed-Solomon Decoders,” Ph.D. dissertation, Massachusetts Institute of Technology, September 2010. \[10\] F. Garca-Herrero, J. Valls, and P. Meher, “High-Speed RS(255, 239) Decoder Based on LCC Decoding,” Circuits, Systems, and Signal Processing, vol. 30, pp. 1643–1669, 2011. \[Online\]. Available: http://dx.doi.org/10.1007/s00034-011-9327-4 \[11\] C.-H. Hsu, Y.-M. Lin, H.-C. Chang, and C.-Y. Lee, “A 2.56 Gb/s soft RS (255,239) decoder chip for optical communication systems,” in Proc. ESSCIRC (ESSCIRC), 2011, pp. 79–82. \[12\] M. Kan, S. Okada, T. Maehara, K. Oguchi, T. Yokokawa, and T. Miyauchi, “Hardware implementation of soft-decision decoding for Reed-Solomon code,” in Proc. 5th Int Turbo Codes and Related Topics Symp, 2008, pp. 73–77. \[13\] R. Heloir, C. Leroux, S. Hemati, M. Arzel, and W. Gross, “Stochastic chase decoder for reed-solomon codes,” in New Circuits and Systems Conference (NEWCAS), 2012 IEEE 10th International, june 2012, pp. 5 –8. \[14\] S. Scholl and N. Wehn, “Hardware Implementation of a Reed-Solomon Soft Decoder based on Information Set Decoding,” in Proc. Design, Automation and Test in Europe DATE ’14, 2014. \[15\] A. Ahmed, R. Koetter, and N. R. Shanbhag, “Performance analysis of the adaptive parity check matrix based soft-decision decoding algorithm,” in Proc. Conf Signals, Systems and Computers Record of the Thirty-Eighth Asilomar Conf, vol. 2, 2004, pp. 1995–1999. \[16\] M. Fossorier and S. Lin, “Reliability-based information set decoding of binary linear codes,” in Information Theory, 1998. Proceedings. 1998 IEEE International Symposium on, 1998. \[17\] S. Lin and D. C. Jr, Error Control Coding 2nd. Upper Saddle River, New Jersey, USA: Prentice Hall PTR, 2004. \[18\] “Xilinx LogiCORE IP Reed-Solomon Decoder,” http://www.xilinx.com/products/intellectual-property/DO-DI-RSD.htm, March 2013. \[19\] S. Scholl, C. Stumm, and N. Wehn, “Hardware Implementations of Gaussian Elimination over GF(2) for Channel Decoding Algorithms,” in Proc. IEEE AFRICON 2013, September 2013. 

### PDF 第 5 页

2014 8th International Symposium on Turbo Codes and Iterative Information Processing (ISTC) 

