# Stochastic chase decoder for reed-solomon codes

[PDF](../../../references/RS/R141-2012.pdf) · SHA-256 8072258534bd4cc8c9d3dee71b2d3e18a3ee6ba38d25d698c33f10def91d74d3

共 1 个表格区域、5 行、18 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R141-P004-T01 · PDF 第 4 页 · Table I

TABLE I

[原表](R141-P004-T01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | This work | 列4 | \[16\] |
| --- | --- | --- | --- | --- | --- |
| R141-P004-T01-R001 | Ns | 1 | 8 | 16 | - |
| R141-P004-T01-R002 | τ | 64 | 512 | 1024 | - |
| R141-P004-T01-R003 | fclk(MHz) | 100 | 100 | 100 | 320 |
| R141-P004-T01-R004 | T(Mb/s) | 800 | 100 | 50 | 2560 |
| R141-P004-T01-R005 | Coding gain (dB) at FER=10−4 | 0.45 | 0.65 | 0.70 | 0.33 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—This paper presents a hardware implementation of a soft-decision Reed-Solomon (RS) decoder, based on the stochastic Chase algorithm. This decoder achieves a coding gain of at least 0.45 dB at FER=10−4 for the well-known RS(255,239) code. To the best of our knowledge this is the highest reported coding gain for a hardware implementation of soft-decision RS(255,239) decoder. The decoder is implemented on a Virtex-5 FPGA and works at 800 Mb/s. The proposed decoder has a ﬂexible architecture and is well suited for applications requiring different throughputs and decoding performance. 

### PDF 第 1 页

Reed-Solomon (RS) codes are error correcting codes of choice in many digital communications and storage systems, including optical communications, digital video broadcasting, deep-space communications, and computer hard drives. To date, RS decoders implement Berlekamp-Massey (BM) hard- decision decoding algorithm \[1\] \[2\] because of its tractable complexity and potential high-speed operation. However, hard- decision decoding can correct at most d 

### PDF 第 1 页

2 errors, d being the minimum distance of the code. This limited decoding perfor- mance can be improved by using soft-decision decoders which take advantage of the reliability of the channel information. Different soft-decision decoders have been proposed. A ﬁrst family of algorithms is Algebraic Soft-Decision (ASD) decod- ing algorithms \[3\] \[4\] which provide signiﬁcant coding gain by using soft information in the algebraic interpolation process \[5\] \[6\]. Despite their good performance, these algorithms have yet to be implemented in hardware due to their high complexity. A simpliﬁed version of ASD \[7\] allows a complexity reduction \[8\] but has a limited performance gain compared to hard- decision decoding. A second set of soft-decision algorithm is based on the Chase algorithm \[9\] \[10\] in which the least reliable bits are identiﬁed and used to generate a set of test vectors. These algorithms have a reasonnable complexity but they require a large number of test vectors to achieve good performance. In terms of hardware complexity, the least reliable bits selection and the test vector construction take a non-negligible part of the decoder. In \[11\], a stochastic version of the Chase algorithm was proposed. It allows the number of test vectors to be reduced and the least reliable bits selection to be replaced by independent stochastic units. In this paper, we propose a hardware architecture for a Stochastic Chase (SC) decoder for the widely used RS(255,239). The remainder of the paper is organized as follows. Section II gives a description of the SC algorithm. The SC decoder architecture is introduced in Section III and 

### PDF 第 1 页

Let C(n, k, d) be a Reed-Solomon code of size n, with dimension k and minimum distance d. By deﬁnition in a Reed-Solomon code each symbol is mapped to q0 = ⌈log2 n⌉ bits. A binary information vector U = (u1, u2, ..., ukq0) is encoded to a codeword X = (x1, x2, ..., xnq0) ∈C. We assume here that each bit xi is transmitted over an Additive White Gaussian Noise (AWGN) channel using Binary Phase Shift Keying (BPSK) modulation. At the receiver side, the soft input of the decoder is computed from the received sequence Y = (y1, y2, ..., ynq0). The soft input can either be represented in the probability domain P = (p1, p2, ..., pnq0) with: 

### PDF 第 2 页

Step 1 saturates the most reliable input according to some threshold Θ. It prevents the most reliable bits from being ﬂipped in Step 2. The parameter β is a positive constant that has to be optimized for the code. This factor is equivalent to the Noise Dependent Scaling (NDS) used in stochastic decoding of LDPC codes \[12\], which improves the decoding performance. This parameter reduces the average value of |pi−0.5|, and consequently the number of identical test vectors decreases. Furthermore, similar to the NDS, the soft input is independent from the noise power σ2. Therefore, the noise power estimation is not required. In Step 2, τ test vectors are generated bit-wise in such a way that unreliable bits are more likely to be ﬂipped. The generated test vector Y m is then decoded with a hard-decision decoder (HDD) using the Berlekamp-Massey algorithm. Then, the soft distance between the generated codeword Xm and the received vector Y H is computed. Step 3 determines which candidate codeword is most likely by selecting the one with the minimal soft distance. In \[11\], it was shown that this algorithm provides better performance with a reduced number of test vectors compared to the Chase algorithm. From a hardware implementation perspective, Step 2 can be implemented by using a single decoding unit and reusing it for each test vector. This architecture has a low complexity while having higher latency. An alternative aproach is to implement τ HDD decoders, so test vectors are processed independently in parallel and latency is reduced. A trade-off between speed and complexity can be found by using an intermediate number of decoding units. 

### PDF 第 2 页

Figure 1 depicts the different constituent blocks of the decoder. Step 1 of the algorithm is performed only once on the received sequence Y made up of 8-bit code symbols. However, the test vectors processing (Step 2) requires τ independent iterations. We propose to perform Step 2 in a semi-parallel way by implementing Np test vector processing units and reusing them Ns times. For implementation convenience, the parameter Np should be a power of 2, then the number of test vectors is τ = Np × Ns. Figure 1 shows an example for Np = 2. The parameter Ns is programmable dynamically while the decoder is actually running. For a given Np value, this allows us to easily explore the trade-offs between decoding performance and throughput. Large Ns values adversely affect the throughput but improve the coding gain because more test vectors are generated. On the contrary, low Ns values allow higher throughput but limit the potential coding gain. Our 

### PDF 第 2 页

This unit implements Step 1 of the algorithm. Since RS(255,239) symbols are represented with 8 bits, eight con- verters are implemented in parallel to process one code symbol per clock cycle. Each LLR is converted to a probability by using a lookup-table (LUT) which contains the precomputed values. This LUT contains a maximum of 2qr qp-bits values, where qr and qp are the number of bits used for LLRs and probabilities, respectively. The number of stored probabilities can be reduced by noticing that saturated probabilities (the one corresponding to |ri| > Θ), do not need to be stored, and that non-saturated values need to be stored only once because of the symmetry with respect to zero, which reduce the LUT size by more than 50%. In our design, the ﬁnal LUT has a size of 10200 bits. Parameters qr, qp and Θ were selected by using a C-model of the decoder together with Monte-Carlo simulations, so that no signiﬁcant performance loss is observed. LLRs are stored in a memory used by the soft distance calculation unit. Converted probabilities are also stored in a memory and are used by the stochastic units. 

### PDF 第 2 页

The stochastic test vector generation unit implements Step 2.1. There are Np generation units implemented in parallel and each processes 8 probabilities in parallel. For each probability, a Linear Feedback Shift Register (LFSR) generates the random value si. Then a comparator is used to generate ym i by comparing si and pi. The size of the LFSR is determined by the maximum number of test vectors considered. For an RS(255,239) code, simula- tions showed that LFSR of length 8 + r provides sufﬁciently 

### PDF 第 3 页

is decoded by an HDD. In the proposed SC decoder, there are as many HDDs as test vector generation units: Np. In order to show the portability of our solution, we use a Xilinx IP block \[13\] to implement the hard-decision decoder. This demonstrates that the performance of an existing HDD can be easily enhanced by using extra hardware without modifying the HDD itself. The latency of the HDD is 255 + 7 clock cycles. 

### PDF 第 3 页

The soft distance computation unit evaluates the soft dis- tance between each candidate codeword Xm generated by the HDD and the received sequence Y H. One soft distance computation unit is associated with each HDD. For each bit of the current symbol, if xm i ̸= yh i then |ri| is added to the soft distance. This symbol contribution is computed by an adder tree. A register accumulates the results for each symbol of the current test vector as shown in Figure 2. If the HDD fails in decoding Y m, the soft distances computation units forces the soft distance to its maximum value so this non-decodable test vector is not selected in the subsequent decision stage. The received LLRs |ri| are stored in a memory of size qr ×n×q0 which is shared between all soft distance computation units. 

### PDF 第 3 页

A Perl-generated VHDL description of the semi-parallel SC decoder enables us to generate decoders for any Np, qr and qp. In order to validate our architecture, we implemented the SC decoder on an FPGA device for Np = 64, qr = 5 and qp = 6. We used the HAPS-52 development board \[14\] which includes two Xilinx Virtex-5 FPGAs (XC5VLX330). The prototype structure is depicted in Figure 3. The whole prototype is clocked at f=100MHz. The FPGA-A is the interface with the personal computer (PC). FPGA-A contains an LFSR-based Pseudo Random Generator (PRG) which produces 8 bits per clock cycle. These sequentially generated RS symbols are then encoded by an RS encoder. An Additive White Gaussian Noise hardware emulator \[15\] is used to add noise to the BPSK- mapped symbols. These noisy data are sent to the FPGA-B in LLR format. The FPGA-B only contains the SC decoder which sends back the decoded codeword, one RS symbol at a time. Decoded symbols are then compared to the transmitted ones so that the BER and FER values can be updated. The user can dynamically specify the SNR at which the system should work. One can also change the Ns value on the ﬂy to explore the trade-off between the decoding performance and the throughput. Finally, the BER and FER are transmitted to the PC so that the error rate versus SNR curves can be plotted in real time. 

### PDF 第 3 页

In the SC-RS decoder, the critical paths are located at the output of the memories. In fact, memories have to load Np modules in parallel. This causes a high fan out and limit the speed. Despite these long paths, our decoder is clocked at f = 100MHz on a FPGA target. The throughput of the SC- RS decoder can be calculated as 

### PDF 第 3 页

where LHDD = 262 is the latency of the HDD, L = 8 is the latency of the soft distance computation unit and the 

### PDF 第 4 页

This work \[16\] Ns 1 8 16 - τ 64 512 1024 - LUT 117,283 - Flip-Flops 142,572 - fclk(MHz) 100 100 100 320 T(Mb/s) 800 100 50 2560 Coding gain (dB) at FER=10−4 0.45 0.65 0.70 0.33 

### PDF 第 4 页

TABLE I PERFORMANCE THROUGHPUT TRADE-OFF FOR Np = 64 

### PDF 第 4 页

decision unit. Latencies are expressed in terms of number of clock cycles. As mentionned in section III-A, Ns parameter allows to explore the trade-off between throughput (decreasing with Ns) and decoding performance (increasing with Ns). Table I provides the coding gain at FER=10−4 and the associated throughput for different Ns values and Np = 64. The throughput and FER performance were measured directly on the prototype by dynamically changing the Ns value. The reported results shows how our decoder can easily explore the trade-off between speed and decoding performance. We compare our results with the only implemented soft- decision RS(255,239) decoder \[16\]. This decoder was im- plemented in ASIC standard cells technology. If we assume that our decoder can be clocked at f = 320MHz on an ASIC, 0.12dB extra coding gain can be achieved with the same thoughput. One should notice that improving the coding gain at such a high rate is a real challenge. For applications where throughput is not a constraint, we can increase Ns to improve the coding gain. We pushed Ns value up to 16. The corresponding coding gain is then 0.7dB, which is, to the best of our knowledge, the highest reported coding gain for a hardware implementation of a RS(255,239) soft-decision decoder. In this paper, we apply our stochastic method to HDD- RS decoders. The proposed stochastic method can be easily enhanced by replacing HDD by soft decision decoders, similar to what is done in \[17\]. In future work, instead of using the BM-HDD-RS decoder as a core decoder, low complexity de- coders such as \[16\],\[18\] will be associated with our stochastic generation unit in order to improve even further the efﬁciency of the decoder. 

### PDF 第 4 页

V. CONCLUSION In this paper, we proposed a hardware implementation of the Stochastic Chase decoding algorithm for the soft-decision decoding of the (255,239) Reed-Solomon code. We exploited the parallelism of the algorithm and explored the trade-off be- tween performance and throughput. The resulting decoder was implemented on an FPGA target, and it provides a measured coding gain of 0.7dB at FER=10−4 in comparison with hard- decision decoding which, to the best of our knowledge, is the highest reported coding gain for a hardware implementation of a soft-decision RS(255,239) decoder. 

### PDF 第 4 页

\[2\] J. L. Massey, “Shift-register synthesis and BCH decoding,” IEEE Trans. on Inform. Theory, vol. IT-15, pp. 122–127, Jan. 1969. \[3\] R. Koetter and A. Vardy, “Algebraic soft-decision decoding of Reed- Solomon codes,” IEEE Trans. on Inform. Theory, vol. 49, no. 11, pp. 2809–2825, Nov. 2003. \[4\] Jing Jiang and K.R. Narayanan, “Algebraic Soft-Decision Decoding of Reed-Solomon Codes Using Bit-Level Soft Information,” IEEE Transactions on Information Theory, vol. 54, no. 9, pp. 3907 –3928, Sept. 2008. \[5\] Sudan M., “Decoding of Reed-Solomon codes beyond the error correction bound,” Journal of complexity, vol. 12, pp. 180–193, 1997. \[6\] V. Guruswami and M. Sudan, “Improved decoding of Reed-Solomon and algebraic-geometry codes,” IEEE Transactions on Information Theory, vol. 45, no. 6, pp. 1757 –1767, Sept. 1999. \[7\] J. Bellorado and A. Kavcic, “A Low-Complexity Method for Chase- Type Decoding of Reed-Solomon Codes,” in IEEE International Symposium on Information Theory, July 2006, pp. 2037 –2041. \[8\] Xinmiao Zhang, “High-speed VLSI architecture for low-complexity chase soft-decision Reed-Solomon decoding,” in Information Theory and Applications Workshop, Feb. 2009, pp. 422 –430. \[9\] D. Chase, “Class of algorithms for decoding block codes with channel measurement information,” IEEE Trans. on Inform. Theory, vol. 18, no. 1, pp. 170–182, Jan. 1972. \[10\] G. D. Forney Jr., “Generalized minimum distance decoding,” IEEE Trans. on Inform. Theory, vol. 12, no. 2, pp. 125–131, April 1966. \[11\] C. Leroux, S. Hemati, S. Mannor, and W.J. Gross, “Stochastic Chase Decoding of Reed-Solomon Codes,” IEEE Communications Letters, vol. 14, no. 9, pp. 863 –865, Sept. 2010. \[12\] S. ShariﬁTehrani, W.J. Gross, and S. Mannor, “Stochastic decoding of LDPC codes,” IEEE Commun. Lett., vol. 10, pp. 716–718, Oct. 2006. \[13\] “Xilinx Reed-Solomon Decoder IP Core,” http://www.xilinx.com/ support/documentation/ip documentation/rs decoder ds252.pdf. \[14\] “HAPS52 Virtex-5 Motherboard,” http://www.synopsys.com/cgi-bin/sld/ pdfdla/pdfr1.cgi?ﬁle=HAPS52-Virtex5-Motherboard-ds.pdf. \[15\] E. Boutillon, J.L. Danger, and A. Ghazel, “Design of High Speed AWGN Communication Channel Emulator,” in Analog Integrated Circuits and Signal Processing. 2003, pp. 133–142, Kluwer Press. \[16\] H.C. Chang C.H. Hsu, Y.M Lin and C.Y. Lee, “A 2.56 Gb/s soft RS (255,239) decoder chip for optical communication systems,” in Proceedings of the ESSCIRC, Sept. 2011, pp. 79 –82. \[17\] F. Leduc-Primeau, S. Hemati, S. Mannor, and W.J. Gross, “Dithered Belief Propagation Decoding,” Accepted for publication in IEEE Trans. on Comm., 2012. \[18\] F. Garcia-Herrero, J. Valls, and P. Meher, “High-Speed RS(255, 239) Decoder Based on LCC Decoding,” Circuits, Systems, and Signal Processing, vol. 30, pp. 1643–1669, 2011. 

