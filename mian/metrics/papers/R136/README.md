# A Reed-Solomon architecture for soft-core implementation

[PDF](../../../references/RS/R136-2011.pdf) · SHA-256 377c370829ba50649ceed0d8acfd317c11ed31765d38cd99338a87f4274cee4f

共 5 个表格区域、23 行、50 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R136-P003-T01 · PDF 第 3 页 · Table I

TABLE I

[原表](R136-P003-T01.png) · 提取方式 pdf_text

| 行号 | OF CODES FOR | TABLE I VARIOUS RS CODES 2 ∗2m + n Minimum Memory | (MINIMUM MEMORY Rate of the code |
| --- | --- | --- | --- |
| R136-P003-T01-R001 | RS(7, 3) | 23 | 0.4 |
| R136-P003-T01-R002 | RS(7, 5) | 23 | 0.7 |
| R136-P003-T01-R003 | RS(15, 7) | 47 | 0.5 |
| R136-P003-T01-R004 | RS(15, 9) | 47 | 0.6 |
| R136-P003-T01-R005 | RS(15, 11) | 47 | 0.7 |
| R136-P003-T01-R006 | RS(15, 13) | 47 | 0.9 |
| R136-P003-T01-R007 | RS(31, 23) | 95 | 0.7 |

## R136-P003-F01 · PDF 第 3 页 · Table III

TABLE III

[原表](R136-P003-F01.png) · 提取方式 pdf_text

| 行号 | same area, the number RS(7, 5). | of clock TABLE II APPROXIMATE CLOCK RS(7, 5) | cycles is much lower for the CYCLES RS(15, 11) |
| --- | --- | --- | --- |
| R136-P003-F01-R001 | Encoding | 1080 | 3420 |
| R136-P003-F01-R002 | Decoding | 2380 | 13450 |
| R136-P003-F01-R003 | Total | 3460 | 16870 |

## R136-P003-T02 · PDF 第 3 页 · Table II

TABLE II

[原表](R136-P003-T02.png) · 提取方式 pdf_text

| 行号 | APPROXIMATE | TABLE II CLOCK RS(7, 5) | CYCLES RS(15, 11) |
| --- | --- | --- | --- |
| R136-P003-T02-R001 | Encoding | 1080 | 3420 |
| R136-P003-T02-R002 | Decoding | 2380 | 13450 |
| R136-P003-T02-R003 | Total | 3460 | 16870 |

## R136-P003-T03 · PDF 第 3 页 · Table IV

TABLE IV

[原表](R136-P003-T03.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R136-P003-T03-R001 | TABLE IV |
| R136-P003-T03-R002 | RS BER = 10−3 BER |
| R136-P003-T03-R003 | USING CODES AT AND |
| R136-P003-T03-R004 | BER 10−3 10−7 |
| R136-P003-T03-R005 | RS(7, 5) 1.5484\[dB\] 2.4919\[dB\] |
| R136-P003-T03-R006 | RS(15, 11) 1.8750\[dB\] 3.5444\[dB\] |

## R136-P004-T01 · PDF 第 4 页 · Table V

TABLE V

[原表](R136-P004-T01.png) · 提取方式 pdf_text

| 行号 | BER | RS GAIN | FOR RS(7, 10−3 | TABLE V 5) AND | RS(15, | 11) 10−7 | 列7 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R136-P004-T01-R001 | n | 2 | 3 | 4 | 2 | 3 | 4 |
| R136-P004-T01-R002 | RS(7, 5) | 19.51% | 12.62% | 9.32% | 33.23% | 21.08% | 15.42% |
| R136-P004-T01-R003 | RS(15, 11) | 24.09% | 15.48% | 11.40% | 50.39% | 31.26% | 22.63% |
| R136-P004-T01-R004 | Difference | 4.58% | 2.86% | 2.08% | 17.16% | 10.18% | 7.21% |

## 正文指标与公式原文

### PDF 第 1 页

Thullyo D. C. R. Ferreira, Lu´ıs H. C. Ferreira, Robson L. Moreno and Tales C. Pimenta Federal University of Itajub´a, Itajub´a, 37500-903, Brazil (e-mail: thullyod@gmail.com; luis@unifei.edu.br). 

### PDF 第 1 页

Abstract—This work presents a Reed-Solomon architecture for soft-core implementation, which is able to provide a robust communication in noisy links. It offers low power consumption by using a software oriented implementation in PicoBlaze that also reduces the used area of the logical device in FPGA. The implementation improves the BER performance and thus increase the communication range (up to 50%) and can be used in applications such as remote monitoring Wireless Sensor Network (up to 15% in noisy indoors) and medical applications (up to 31% in indoors with BER = 10−7). Index Terms—Reed-Solomon channel coding, soft-core, wire- less sensor network, medical application, bit error rate, power reduction, PicoBlaze. 

### PDF 第 1 页

In 1948, Claude E. Shannon published his work on codiﬁ- cation theory and proved the existence of codes that can min- imize the probability of erroneous decoding. One of the basic postulates is that information can be treated like a measurable physical quantity, such as density or mass \[1\]. In 1960 Irving S. Reed and Gustave Solomon developed and published the Reed-Solomon - RS code \[2\], so powerful that can be found today in many applications, from compact disc players to deep- space communications \[3\]. The RS codes provide powerful burst error correction capability, thus beneﬁting real time applications and real time transmissions. The RS is an Error Correction Code - ECC that allows the recovery of a certain amount of error during data transmission without having to resend the data itself, thus increasing the communication links and providing power gain \[4\]. Two applications of ECC are highlighted in this article. The ﬁrst is remote monitoring using Wireless Sensor Network - WSN for medical, security, surveillance, and industrial appli- cations \[5\]. The second is biomedical implantable electronic devices that require power and data to be transferred by inductive coupling \[6\]. The main constraints of such systems are reliability, area, timing and efﬁciency, however the main issue is power consumption \[7\]. The ECC is used to reduce the power consumption in those applications. The RS codes reduce the amount of energy per bit during the transmission of the information while maintaining the same Bit Error Rate - BER. This energy save allows the increase of communication range. Nevertheless it is important to observe whether the power savings can be achieved at the expense of power consumption in the encoding/decoding stages. This article proposes an implementation using a simple soft-core processor, like PicoBlaze by Xilinx R⃝, to reduce power consumption in these stages since a simple soft-core 

### PDF 第 1 页

requires a small number of logic components, thus reducing the system power consumption. The article focuses on a software implementation of an RS coding on a simple 8-bit microcontroller (PicoBlaze). Even though the soft-core processor has a simple architecture, it is capable of running RS codes, thus implementing the encoder and decoder. It was used the Peterson-Gorenstein-Zierler - PGZ \[8\] algorithm as the error-locator polynomial since it provides the simplest implementation for error-correction ca- pability less than 4. The system was designed for applications in remote monitoring ﬁeld and implantable medical devices. 

### PDF 第 1 页

II. RS CODE AND PGZ REVIEW The RS code is one of the most popular and it has been a long-time industry-standard ECC that has found numerous applications in communication systems, such as the NASA space communication RS(255, 233), digital storage on CD and DVD, HDTV transmissions and wireless communications. It is widely used because it offers great capacity of correcting both random and burst errors \[4\]. Reed-Solomon is a non-linear non-binary cyclic block code, usually denoted as RS(n, k) where n indicates the total number of symbols of m bits in a coded block and k indicates the number of symbols in the original message. The RS code is capable of correction t errors where t = (n −k)/2 \[3\]. The RS code was developed based on abstract algebra and uses ﬁnite Field theory, known as Galois Field - GF. The GF is implemented according to a primitive polynomial. The polynomial must be primitive, so that all of its roots are primitive elements \[9\]. 

### PDF 第 1 页

The codeword is generated using a generator polynomial g(x) given by Eq. (2) \[9\], so the roots of the generator polynomial must also be the roots of the codeword. The polynomial p(x) is the remainder of the division between xn−km(x) and g(x). 

### PDF 第 2 页

To correct the corrupted codeword each value of error ejl and its location xjl where l = 1, 2, ..., ν, must be determined. If S(x) ̸= 0, it means that de data received contains errors. Therefore it is necessary to ﬁnd the error locations. We have used the PGZ algorithm to obtain the error locator polynomial, σ(x), that includes two main steps. Solving Newton Identity is the ﬁrst step \[8\]: 

### PDF 第 2 页

In order to avoid malfunction of the PGZ algorithm, it was implemented the technique presented in \[10\]. After forming the error locator polynomial of Eq. (8) and the error value polynomial of Eq. (10)it is used the Chien’s search and the Forney’s method to form the error polynomial of Eq. (6). By using Eq. (3), the correct codeword can be obtained from 

### PDF 第 2 页

A soft-core processor is a microprocessor fully described in Hardware Description Language - HDL, and can be synthe- sized in programmable devices, such as Field-Programmable Gate Array - FPGA. A soft-core processor implemented in FPGA is ﬂexible because its parameters can be changed at any time by reprogramming the device \[11\]. The PicoBlaze is a cost-free 8-bit microcontroller architec- ture. It was chosen to implement the RS coding proposed in this paper due to its small size: approximately 130 slices (2%) of a Spartan-3E XC3S500E, where each slice is comprised of two Look-Up Tables - LUT and two D Flip-Flops. It runs at 113.666 MHz or 56.833 Million Instructions per Second - MIPS \[12\]. It was implemented the algorithm described in Section II, but the amount of elements needed depends on its variables n and k. Since the PicoBlaze is a small microcontroller, the memory available to store of these elements is limited to 64 locations, thus reducing the number of possible implementa- tions. According to Table I, the maximum value for n is 15, since any higher value requires more memory than available by the PicoBlaze. It was used the rate k/n, presented in the 

### PDF 第 3 页

third column of Table I, as a comparison between the available codes. It was chosen the value 0.7, so that both RS(7, 5) and RS(15, 11) can be implemented and compared. They have the same area and the same rate of code, changing only the number of clock cycles. By using the available tools, both codes were simulated and the approximate numbers of clock cycles are shown in the Table II. This table shows that at the same code rate and same area, the number of clock cycles is much lower for the RS(7, 5). 

### PDF 第 3 页

TABLE III RS(7, 5) AND RS(15, 11) COMPARISON 

### PDF 第 3 页

Latency 21μs 118.3μs 

### PDF 第 3 页

The RS symbol-error decoding probability, PE, in terms of the channel symbol-error probability, p, can be described using the discrete probability distribution called Bernoulli trial and can be described as \[3\] 

### PDF 第 3 页

The bit-error probability PB can be up bounded by the symbol-error probability for speciﬁc modulation types. For Multiple Frequency-Shift Keying - MFSK modulation with M = 2m, the relationship between PB and PE is \[13\] 

### PDF 第 3 页

Figure 2 shows PB versus Eb/N0 for both uncoded and coded system using a speciﬁc modulation over an Additive White Gaussian Noise - AWGN channel. 

### PDF 第 3 页

Fig. 2. BER versus Eb/N0 performance of RS(7, 5) and RS(15, 11), t- error correcting RS coding systems with speciﬁc modulation over an AWGN channel 

### PDF 第 3 页

The coding gain of the RS code is usually calculated by setting the desired BER of both uncoded and coded systems for a speciﬁc modulation and then measuring the difference between their Signal-to-Noise Ratios - SNR \[7\]. For the two applications mentioned above was chosen two values of BER, 10−3 and 10−7. It was chosen BER equals 10−3 for a channel coding WSN of a remote patient monitoring \[7\]. This high value considers a very noisy channel. It was also chosen BER equals 10−7 for an implantable medical device using a Binary Phase Shift Keying- BPSK modulation \[6\]. Table IV shows their gains, by observing the values of Fig. 2. 

### PDF 第 3 页

TABLE IV GAINS USING RS CODES AT BER = 10−3 AND BER = 10−7 

### PDF 第 4 页

The required transmission power PT X necessary to achieve a minimum SNR power S/N on the receiver at a distance d can be modelled by \[14\] 

### PDF 第 4 页

where ηu is the spectral efﬁciency, N is the Signal Noise, λ is the transmitted wavelength and n is the path loss exponent (n = 2 is for free space, n = 3 is for indoors, and n = 4 is for indoors with many obstacles). Assuming that the same channel and transmitter, then Eq. 14 can be simpliﬁed to   Eb 

### PDF 第 4 页

where dRS is the distance between the transmitter and receiver using RS coding and dU is the distance without using it. Eq. (15) and the values shown in Table IV can used to obtain the distance dRS as a function of dU. Table V shows the those gains for the both BER at all environments, as a function of dU. 

### PDF 第 4 页

TABLE V RS GAIN FOR RS(7, 5) AND RS(15, 11) 

### PDF 第 4 页

Therefore, by using the same rate of the code, it is possible to increase the communication range up to 15.48% in a noise indoor environment with RS(15, 11). For implantable medical devices, it is possible to increase the communication range up to 31.26% in an indoor environment by using the same RS coding. It could mean the difference of placing the implantable device in a more suitable location while having the reader in a more convenient position. According to the last line of Table V, the gain difference between the two implementations is not signiﬁcant for a BER = 10−3, in addition to an almost six times higher latency, as shown in Table III. Nevertheless, the gain difference between the two implementations using (BER = 10−7) justiﬁes its implementation, mainly for implantable devices. 

### PDF 第 4 页

\[1\] C. E. Shannon, “A mathematical theory of communication,” Bell system Technical Journal, vol. 27, pp. 379–423, 1948. \[2\] I. S. Reed and G. Solomon, “Polynomial codes over certain ﬁnite ﬁelds,” Journal of the Society for Industrial and Applied Mathematics, vol. 8, pp. 300–304, 1960. \[3\] B. Sklar, Digital Communications: Fundamentals and Applications, 2nd ed. Prentice Hall, 2001. \[4\] R. H. Morelos Zaragoza, The Art of Error Correcting Coding. Wiley, Sep. 2006. \[5\] K. R¨omer and F. Mattern, “The design space of wireless sensor networks,” IEEE Wireless Communications, vol. 11, no. 6, pp. 54–61, December 2004. \[6\] Y. Hu and M. Sawan, “A fully integrated low-power bpsk demodulator for implantable medical devices,” Circuits and Systems I: Regular Papers, IEEE Transactions on, vol. 52, no. 12, pp. 2552 – 2562, dec. 2005. \[7\] R. McSweeney, C. Spagnol, E. Popovici, and L. Giancardi, “Implemen- tation of source and channel coding for power reduction in medical application wireless sensor network,” in Sensor Technologies and Appli- cations, 2009. SENSORCOMM ’09. Third International Conference on, june 2009, pp. 271 –276. \[8\] S.-F. Wang, H.-Y. Hsu, and A.-Y. Wu, “A very low-cost multi-mode reed-solomon decoder based on peterson-gorenstein-zierler algorithm,” in Signal Processing Systems, 2001 IEEE Workshop on, 2001, pp. 37 –48. \[9\] T. Barbosa, R. Moreno, T. Pereira, and L. Ferreira, “Fpga implemen- tation of a reed-solomon codec for otn g.709 standard with reduced decoder area,” in Wireless Communications Networking and Mobile Computing (WiCOM), 2010 6th International Conference on, sept. 2010, pp. 1 –4. \[10\] A. Dur, “Avoiding decoder malfunction in the peterson-gorenstein-zierler decoder,” Information Theory, IEEE Transactions on, vol. 39, no. 2, pp. 640 –643, mar 1993. \[11\] F. Plavec, “Soft-core processor design,” Master’s thesis, University of Toronto, 2004. \[12\] Picoblaze documentation Xilinx corporation web site. \[Online\]. Available: http://www.xilinx.com/ \[13\] J. Odenwalder, “Error control coding handbook,” Linkabit Corporation, Tech. Rep., 1976. \[14\] S. L. Howard, C. Schlegel, and K. Iniewski, “Error control coding in low-power wireless sensor networks: When is ecc energy-efﬁcient?” EURASIP Journal on Wireless Communications and Networking, pp. 74 812: 1 – 14, 2006. 

