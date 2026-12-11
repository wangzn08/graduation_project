# Low-energy configurable syndrome/chien search multi-channel Reed Solomon decoder

[PDF](../../../references/RS/R129-2010.pdf) · SHA-256 3e8cd687a09c3fe20dbea7fcff5b4f0517da298ea3dbacc7506b2559d2a9e165

共 5 个表格区域、52 行、126 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R129-P005-F01 · PDF 第 5 页 · Table I

Table I shows a comparison between different architec-

[原表](R129-P005-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R129-P005-F01-R001 | Figure 8. Multi-channel RS Decoder |
| R129-P005-F01-R002 | Table I shows a comparison between different architec- |
| R129-P005-F01-R003 | tures of RS(255, 239) decoders. The Modiﬁed Euclidean |
| R129-P005-F01-R004 | (ME) algorithm is used in \[10\]. The results show that \[10\] |
| R129-P005-F01-R005 | made a modiﬁcation to the euclidean algorithm to have an |
| R129-P005-F01-R006 | area efﬁcient architecture so its area is lower than our ar- |
| R129-P005-F01-R007 | chitecture. But it has higher latency and lower throughput. |
| R129-P005-F01-R008 | The Degree Computationless Modiﬁed Euclidean (DCME) |
| R129-P005-F01-R009 | architecture is used in \[8\] and \[11\] to reduce the gate count |
| R129-P005-F01-R010 | compared to ME \[7\]. However, pDCME \[8\] has a larger |
| R129-P005-F01-R011 | area compared to our proposal and also higher maximum |

## R129-P005-F02 · PDF 第 5 页 · Table II

Table II shows a comparison between dlfferent archltec-

[原表](R129-P005-F02.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R129-P005-F02-R001 | While the area of \[11\] is lower than our proposal, but it |
| R129-P005-F02-R002 | has lower throughput and higher latency. The Euclidean |
| R129-P005-F02-R003 | Algorithm is used in \[9\]. It uses the same architecture but |
| R129-P005-F02-R004 | it is implemented on different technology and it has lower |
| R129-P005-F02-R005 | area and lower latency and throughput. The Modiﬁed |
| R129-P005-F02-R006 | Berlekamp-Massey (MBM) algorithm is used in \[13\]. This |
| R129-P005-F02-R007 | algorithm is used to reduce the latency in clock cycles |
| R129-P005-F02-R008 | and also to reduce the power consumption (68.5mW at |
| R129-P005-F02-R009 | 84MHz ), which is lower then our power per channel |
| R129-P005-F02-R010 | which is 108 mW But this architecture has higher latency |
| R129-P005-F02-R011 | than our our proposal in ns which make our proposal has |
| R129-P005-F02-R012 | lower energy per symbol. |
| R129-P005-F02-R013 | Table II shows a comparison between different architec- |
| R129-P005-F02-R014 | ture of 16 channel RS(255, 239) decoders. The proposed |
| R129-P005-F02-R015 | architecture compromise between the Pipelined recursive |
| R129-P005-F02-R016 | Modiﬁed Euclidean (PrME) \[15\], ME \[7\], and ME \[14\] in |
| R129-P005-F02-R017 | throughput. But our proposal has least area and latency. |
| R129-P005-F02-R018 | V. CONCLUSION |
| R129-P005-F02-R019 | This paper presents an architecture for a low en- |
| R129-P005-F02-R020 | ergy area efﬁcient conﬁgurable syndrome/Chien search |

## R129-P006-F01 · PDF 第 6 页 · Table I

Table I

[原表](R129-P006-F01.png) · 提取方式 pdf_text

| 行号 | Architecture | IMPLEMENTATION Technology (µm) | RESULTS OF Total # of Gates | Table I SINGLE CHANNEL Clock Rate (MHz) | RS(255,239) DECODERS Latency (clocks) | Latency (ns) | Throughput (Mb/s) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R129-P006-F01-R001 | Proposed | 0.13 | 49,000 | 500 | 146 | 294 | 8,000 |
| R129-P006-F01-R002 | ME \[7\] | 0.13 | 115,500 | 770 | 355 | 461 | 6,160 |
| R129-P006-F01-R003 | pDCME \[8\] | 0.13 | 53,200 | 660 | 355 | 537.9 | 5,300 |
| R129-P006-F01-R004 | EA \[9\] | 0.13 | 44,700 | 300 | 287 | 956.7 | 2,400 |
| R129-P006-F01-R005 | ME \[10\] | 0.18 | 20,614 | 400 | 512 | 1280 | 3,200 |
| R129-P006-F01-R006 | DCME \[11\] | 0.25 | 42,213 | 200 | 288 | 1440 | 1,600 |
| R129-P006-F01-R007 | EA \[12\] | 0.25 | 55,240 | 75 | 321 | 4280 | 600 |
| R129-P006-F01-R008 | BM \[13\] | 0.25 | 32,900 | 84 | 192 | 2285.7 | 2,500 |

## R129-P006-T01 · PDF 第 6 页 · Table II

Table II

[原表](R129-P006-T01.png) · 提取方式 pdf_text

| 行号 | Architecture | IMPLEMENTATION Technology (µm) | RESULTS OF Total # of Gates | Table I SINGLE CHANNEL Clock Rate (MHz) | RS(255,239) DECODERS Latency (clocks) | Latency (ns) | Throughput (Mb/s) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R129-P006-T01-R001 | Proposed | 0.13 | 49,000 | 500 | 146 | 294 | 8,000 |
| R129-P006-T01-R002 | ME \[7\] | 0.13 | 115,500 | 770 | 355 | 461 | 6,160 |
| R129-P006-T01-R003 | pDCME \[8\] | 0.13 | 53,200 | 660 | 355 | 537.9 | 5,300 |
| R129-P006-T01-R004 | EA \[9\] | 0.13 | 44,700 | 300 | 287 | 956.7 | 2,400 |
| R129-P006-T01-R005 | ME \[10\] | 0.18 | 20,614 | 400 | 512 | 1280 | 3,200 |
| R129-P006-T01-R006 | DCME \[11\] | 0.25 | 42,213 | 200 | 288 | 1440 | 1,600 |
| R129-P006-T01-R007 | EA \[12\] | 0.25 | 55,240 | 75 | 321 | 4280 | 600 |
| R129-P006-T01-R008 | BM \[13\] | 0.25 | 32,900 | 84 | 192 | 2285.7 | 2,500 |

## R129-P006-T02 · PDF 第 6 页 · Table II

Table II

[原表](R129-P006-T02.png) · 提取方式 pdf_text

| 行号 | Architecture | Technology (µm) | IMPLEMENTATION RESULTS Total # of Gates | Table II OF MULTI-CHANNEL Clock Rate (MHz) | RS DECODERS Latency (clocks) | Latency (ns) | Throughput (Gb/s) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R129-P006-T02-R001 | 8-Two parallel channels | 0.13 | 200,000 | 500 | 146 | 294 | 64 |
| R129-P006-T02-R002 | 16-Serial channels | 0.13 | 200,000 | 500 | 274 | 548 | 64 |
| R129-P006-T02-R003 | PrME \[15\] | 0.13 | 393,000 | 625 | 522 | 830 | 80 |
| R129-P006-T02-R004 | ME \[7\] | 0.13 | 589,000 | 625 | 355 | 570 | 80 |
| R129-P006-T02-R005 | ME \[14\] | 0.16 | 364,000 | 112 | 168 | 1500 | 40 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—This paper presents a low-energy conﬁg- urable syndrome/chien search pipelined Reed–Solomon RS(255, 239) decoder architecture using Euclidean algo- rithm. The conﬁgurable structure enables the syndrome and Chien search blocks to work either in serial mode which needs 255 clock cycle to ﬁnish, or in two parallel mode which needs 128 clock cycle to ﬁnish. The Euclidean algorithm block can be shared with 8 or 16 channels based on the required rate per channel. In serial mode, the conﬁgurable cells enable the Euclidean algorithm block to be shared between 16 channels each channel takes rate up to 4 Gbps. In two parallel mode, the conﬁgurable cells enable the Euclidean algorithm block to be shared between 8 channels each channel takes rate up to 8 Gbps with latency reduction of 47 % and power reduction of 27 % relative to using two serial channels in parallel. The 16 channel RS(255, 239) decoder has been implemented by 0.13µm CMOS IBM standard cells with a gate count of 200K and area of 20mm2, simulation results show this approach can work successfully at the data rate 64Gbps . 

### PDF 第 1 页

DUE to the increase of the speed of many commu- nication systems, the detection and correction of errors in digital information has become very important. In communication systems, Reed-Solomon (RS) codes have a widespread use to provide error protection especially for burst errors as This feature has been one of the important factors in adopting RS code in many practical applications such as digital audio and video \[1\], magnetic and optical recording \[2\], computer memory, cable modem \[3\], xDSL \[4\], wireless and optical communications \[14\] systems. The general decoding steps for Reed-Solomon decoder are illustrated in Fig. 1. The syndrome calculator generates a set of syndromes from the received message. From the syndromes, solving the key equation which produces the error locator polynomial and the error evaluator poly- nomial from the syndrome polynomial, which can be used by the Chien Search and the error value evaluator (Forney algorithm) to determine the error locations and error values, respectively. The output of this block is the corrected received message, which is read out of the decoder. In addition, a First-In-First-Out (FIFO) memory is used to buffer the symbols received while the decoder 

### PDF 第 1 页

The techniques frequently used to solve the key equa- tion include the Berlekamp-Massey algorithm \[5\], and the Euclidean algorithm \[6\], the Euclidean algorithm is considered more efﬁcient in speed but the Berlekamp- Massey algorithm is more efﬁcient in area. 

### PDF 第 1 页

2 clock cycles to ﬁnish depending on the required throughput. This decoder can work over 8 two parallel channels, or 16 serial channels and that based on the number of channels needed and their throughputs. 

### PDF 第 1 页

The organization of this paper is as follows: Section 2 describes the conﬁgurable syndrome/Chien search decoder architecture, then section 3 describes the multichannel de- coder. Finally, section 4 and section 5 give the simulation results, comparisons and the conclusion respectively. 

### PDF 第 2 页

where i = 1, 2, . . . , 2t. If all 2t syndromes are zero, then the received poly- nomial R(x) is a valid codeword C(x), that is, no errors have occurred. So from Eq.3 the syndrome polynomial can be computed in n clock cycles as the received codeword enters serially to syndrome block. But it can be computed in n 

### PDF 第 2 页

2 clock cycles if the received codeword enters two symbols by two symbols but this needs a modiﬁcation to Eq. 3 as follows: 

### PDF 第 2 页

From Eq. 4 it is clear, the odd symbols are multiplied by αi, the even symbols are multiplied by one except r254 is multiplied by (αi)2, and the result of the summation is multiplied by (αi)2. Fig. 2(b) shows the conﬁgurable syndrome cell. If sel1 and sel2 are low, the received codeword enters serially through Ra , the latency of syndrome block is n clock cycles, but if sel1 is high and sel2 is low for the ﬁrst clock cycle, then both of them are high for the remaining clock cycles, and the received codeword enters two symbols by two symbols through Raand Rb , the latency will be n 

### PDF 第 2 页

2 clock cycles. Fig. 2(a) shows total Syndrome block. 

### PDF 第 3 页

1) Euclidean Algorithm: The algorithm is summarized as follows. Initially , R−1 = x2t, R0 = S(x), B−1 = 0 , B0 = 1. In i-th iteration, compute Ri = Ri−2 −Ri−1Qi−1 and Bi = Bi−2 −Qi−lBi−l, until the degree of Ri, is less than t. Ri−1 = RiQi + Ri+1 is the Euclidean division of Ri−1 by Ri; Qi is the quotient and Ri+1 is the remainder. At each step, we have S(x).Bi = Ri mod X2t. For all i = 1, 2, ..., k, we have deg(Ri+1) < deg(Ri), and deg(Qi) = deg(Ri−1)−deg(Ri). Therefore, the algorithm always ﬁnishes in less than t steps. Finally we have Bk ̸= 0, σ(x) = Bk(x)/Bk(0) and W(x) = Rk(x)/Bk(0) \[9\]. The Euclidean algorithm block consists of Euclidean divider module and Euclidean multiply module, as shown in Fig. 3. 

### PDF 第 3 页

2) Euclidean Divider Module: An Euclidean divider module shown in Fig. 4(a) performs the division Ri−2 Ri−1 in each iteration. It generates the quotientQi−1 and stores the new remainder Ri. The quotient Qi−1 is used in the Euclidean multiply module to compute Bi = Bi−2 − Qi−1Bi−1. These polynomial division steps are repeated until deg(Ri−1(x)) > t and deg(Ri(x)) < t. This polyno- mial division architecture includes two major components, the EAdivA and EAdivB modules as shown in Fig. 4(b), 4(c) respectively. 

### PDF 第 3 页

After the KES block, the error locator polynomial σ(x) and the error value polynomial W(x) are fed into the Chien search block \[9\], which calculates the roots of the error locator polynomial. The Error Value Evaluator block 

### PDF 第 4 页

works in parallel with the Chien search block to calculate the magnitude of the error symbol at each error location. 1) Conﬁgurable Chien Search Block: Let the error locator and evaluator polynomials are be deﬁned 

### PDF 第 4 页

where the coefﬁcients for σi ∈GF (2m) for 0 ≤i ≤t . It is well known that Chien search algorithm can be used to determine the roots of an error locator polynomial of degree t in GF (2m) , where t is the maximum number of errors that can be corrected in the RS code by substituting in Eq.5 by αi , where i = 1, 2, . . . , n, so the serial Chien search block needs n clock cycles to ﬁnish n symbols. But the latency can be reduced to n 

### PDF 第 4 页

2 by using conﬁgurable Chien search block. The conﬁgurable Chien search block computes σ(α1) and σ(α2) simultaneous at the ﬁrst clock cycle, then σ(α253) and σ(α254) are calculated at 127th 

### PDF 第 4 页

clock cycle. At the next clock cycle,σ(α255) is obtained . Figure 6(b) shows the conﬁgurable Chien search cell. To make the cell work in the two parallel mode with latency equals to n 

### PDF 第 4 页

2 clock cycles, set sel1, sel2, and sel3 to low in 1st clock cycles then set them to high, but to make the cell work in serial mode with latency equals to n clock cycles, set sel1 to low in 1st clock cycles then set it to high, sel2 and sel3 are always low. Note that cells C1 ~ C8 in ﬁgure 6(a) are all the same as the Chien search cells in ﬁgure 6(b). The Chien’s search block gets also the value of W(x) at the ﬁeld elements, i.e, W(α), W(α2), W(α3), . . . , W(α255). The only difference is the loaded coefﬁcients, they are w0 ∼w7 instead of σ0 ∼σ8. 2) Conﬁgurable Error Value Evaluator Block: Error Value Evaluator used for calculating the error value, there are two popular methods, namely the transform decoding process in the frequency domain and the Forney algorithm in the time domain. Although the transform decoding process does not need any FFI and Chien search, it requires t variable–variable FFMs and n constant–variable FFMs. While n and t are large, the Forney algorithm is preferred because of its lower circuit complexity. Let Xl = αml and Yl = eml. Eq(6) is transformed to Eq. 7, where Xl and Yl are the possible error location and the possible error values, respectively. ”σ(α1) = 0” means that r254 is corrupted by errors. At ﬁrst α1 is putted into σ(x) because the ﬁrst symbol of received codeword is r254. In Eq. 11, σ′(x) is the derivative of σ(x). Rewriting σ(x) as the sum of the even terms σeven(x) and the odd terms σodd(x), we have σodd(x) = x . σ′(x). For division in Eq. 11, the inverse element of the divisor is derived, and it is then multiplied with the element of the dividend. A straight forward approach for computation of the inverse of a nonzero element in is to use a simple look-up table composed of 255 words of 8-bits, in which inverse of the 

### PDF 第 4 页

Figure 7 shows the conﬁgurable error corrector block. which can work either in serial mode and take both σ(x) and W(x) from single branch (branch (a)) to correct one symbol in each clock cycle or in the two parallel mode and take both σ and W from branch (a,b) to correct two symbols in parallel in each clock cycle. In the ﬁnal step, each error value is simply added (XORing in binary) to the received symbol fetched from a FIFO to produce the corrected symbol. At the locations where there are no errors, the error values are zero and the received polynomial is not changed at those locations when added. 

### PDF 第 5 页

As the data rates for the optical communications starts from 10-Gb/s which is very large. Therefore, the proposed RS decoder using conﬁgurable Syndrome/Chien search and Euclidean algorithm blocks can be used in a multiple channel conﬁguration to satisfy the desired throughput. The proposed RS decoder is a fully pipelined structure, taking advantage of the low-complexity and high-speed of the proposed 8-Gb/s RS decoder single channel using conﬁgurable cells. Fig. 8 shows the 16-channels RS de- coder, 8-channels used conﬁgurable syndrome and error corrector cells, and the remaining 8-channels used the serial syndrome and error corrector cells. with capability to handle 64-Gb/s data processing rates, which can be distributed on 8-channels or 16-channels . The proposed 16-channels RS decoder has sixteen RS decoders working independently with respect to the core decoder logic or 8- channel with the double rates, but sharing the controllers. A conﬁgurable syndrome and error corrector cells have the advantage of saving 27 % of the power needed from two serial cells, and the latency of the conﬁgurable cell is 128, but if we used two serial cells to support same throughput the latency will be 255, which make our proposal needs lower energy per symbol than the regular multi channel. 

### PDF 第 5 页

The proposed conﬁgurable syndrome/Chien search ar- chitecture is modeled in VHDL and simulated to verify its functionality. After complete veriﬁcation of the design functionality, it was then synthesized using appropriate time and area constraints. Both simulation and synthesis steps were carried out on 0.13µm CMOS technology and optimized for a 1.35V supply voltage, we used this technology to make our comparison fair with the previously published architectures. The total number of gates is 49, 000 from the synthesized results excluding the FIFO memory, and the clock frequency is 500 MHz. The total power dissipation for the multi-channel decoder is 568.4 mW. The latency of the architecture is 249 ns which leads to an energy per symbol of 8.84 nJ. 

### PDF 第 5 页

Table I shows a comparison between different architec- tures of RS(255, 239) decoders. The Modiﬁed Euclidean (ME) algorithm is used in \[10\]. The results show that \[10\] made a modiﬁcation to the euclidean algorithm to have an area efﬁcient architecture so its area is lower than our ar- chitecture. But it has higher latency and lower throughput. The Degree Computationless Modiﬁed Euclidean (DCME) architecture is used in \[8\] and \[11\] to reduce the gate count compared to ME \[7\]. However, pDCME \[8\] has a larger area compared to our proposal and also higher maximum frequency, but it has higher latency and lower throughput. While the area of \[11\] is lower than our proposal, but it has lower throughput and higher latency. The Euclidean Algorithm is used in \[9\]. It uses the same architecture but it is implemented on different technology and it has lower area and lower latency and throughput. The Modiﬁed Berlekamp-Massey (MBM) algorithm is used in \[13\]. This algorithm is used to reduce the latency in clock cycles and also to reduce the power consumption (68.5mW at 84MHz ), which is lower then our power per channel which is 108 mW But this architecture has higher latency than our our proposal in ns which make our proposal has lower energy per symbol. Table II shows a comparison between different architec- ture of 16 channel RS(255, 239) decoders. The proposed architecture compromise between the Pipelined recursive Modiﬁed Euclidean (PrME) \[15\], ME \[7\], and ME \[14\] in throughput. But our proposal has least area and latency. 

### PDF 第 5 页

This paper presents an architecture for a low en- ergy area efﬁcient conﬁgurable syndrome/Chien search RS(255, 239) decoder. In our proposal conﬁgurable syn- 

### PDF 第 6 页

Architecture Technology (µm) Total # of Gates Clock Rate (MHz) Latency (clocks) Latency (ns) Throughput (Mb/s) Proposed 0.13 49,000 500 146 294 8,000 ME \[7\] 0.13 115,500 770 355 461 6,160 pDCME \[8\] 0.13 53,200 660 355 537.9 5,300 EA \[9\] 0.13 44,700 300 287 956.7 2,400 ME \[10\] 0.18 20,614 400 512 1280 3,200 DCME \[11\] 0.25 42,213 200 288 1440 1,600 EA \[12\] 0.25 55,240 75 321 4280 600 BM \[13\] 0.25 32,900 84 192 2285.7 2,500 

### PDF 第 6 页

Architecture Technology (µm) Total # of Gates Clock Rate (MHz) Latency (clocks) Latency (ns) Throughput (Gb/s) 8-Two parallel channels 0.13 200,000 500 146 294 64 16-Serial channels 0.13 200,000 500 274 548 64 PrME \[15\] 0.13 393,000 625 522 830 80 ME \[7\] 0.13 589,000 625 355 570 80 ME \[14\] 0.16 364,000 112 168 1500 40 

### PDF 第 6 页

2 clock cycles to ﬁnish which double the rate of the serial mode and decrease the energy per symbol. We used the Euclidean algorithm as a KES to give our decoder a chance to serve 16 channels to have higher throughput. The conﬁgurable cells makes the decoder works over 16 or 8 channels by duplication of the throughput of each channel without extra hardware which saves the area. Our architecture has high throughput with low power consumption and optimum area. 

### PDF 第 6 页

\[1\] S. Whitaker, J. Canaris, and K. Cameron, “Reed-Solomon VLSI codec for advanced television,” IEEE Trans. Circuits System Video Technol., vol. 1, pp.230-236, June 1991 \[2\] H.C. Chang, C.B. Shung, “A (208,192;8) Reed-Solomon decoder for DVD application,” IEEE International Conference, pp. 957-960, vol. 2, 1998. \[3\] “Annex B to ITU-T Recommendation J.83, Digital multi- programme systems for television sound and data services for cable distribution,” Oct. 1995. \[4\] Y. Chen, “DSL: Simulation Techniques and Standards Develop- ment for Digital Subscriber Line Systems,” Macmillan Technical Publishing, Indianapolis, 1998. \[5\] J. L. Massey, “Shift-register synthesis and BCH decoding,” IEEE Trans. Inform. Theory, vol. IT-15, pp. 122–127, 1969. \[6\] Y. Sugiyama, M. Kasahara, S. Hirasawa, and T. Namekawa, “A method for solving key equation for decoding Goppa codes,” Information and Control, vol. 27, pp. 87–99, Jan. 1975 \[7\] H. Lee, “High-Speed VLSI Architecture for Parallel Reed-Solomon Decoder,” IEEE Trans. on VLSI Systems, vol. 11, no. 2, pp. 288- 294, April. 2003. \[8\] S.Lee, H. Lee, J. Shin and J. Ko ”A High-Speed Pipelined Degree- Computationless Modiﬁed Euclidean Algorithm Architecture for Reed- Solomon Decoders” 2007 IEEE International symposium on Circuits and System (ISCAS 2007), pp. 901-904, May 2007. \[9\] H. Lee, “An Area-Efﬁcient Euclidean Algorithm Block for Reed- Solomon Decoder,” Proceedings of the IEEE Symposium on VLSI, 2003. pp. 209–210. 

### PDF 第 6 页

\[10\] H. Yi Hsu, A. Yeu (Andy) Wu, and J. Yeo”Area-Efﬁcient VLSI Design of Reed–Solomon Decoder for 10GBase-LX4 Optical Com- munication Systems”, IEEE Trans. on Circuits and Systems—II: express briefs, vol. 53, no. 11, Nov. 2006. \[11\] J. H. Baek and M. H. Sunwoo, “New Degree Computationless Modiﬁed Euclidean Algorithm and Architecture for Reed-Solomon Decoder”, IEEE Trans. on VLSI Systems, vol. 14, no. 8, pp 915- 920, Aug. 2006. \[12\] H. Lee, M.-L. Yu, and L. Song, “VLSI design of Reed–Solomon decoder architectures,” in Proc. IEEE Int. Symp. Circuits and Syst., Geneva, Switzerland, May 28–31, 2000, pp. v-705–v-708. \[13\] H. Chang, C. Ching Lin and C. Yi Lee ”A low-power Reed- Solomon decoder for stm-16 optical communications”2002 IEEE Asian-Pasiﬁc Conference on ASIC 2002 (pp.351-354). \[14\] L. Song, M-L. Yu and M. S. Shaffer, “10 and 40-Gb/s Forward Error Correction Devices for Optical Communications,” IEEE Journal of Solid-State Circuits, vol. 37, no. 11, pp. 1565-1573,Nov. 2002. \[15\] H. Lee, “Ultra High-Speed Reed-Solomon Decoder”, 2005. ISCAS 2005. IEEE International Symposium on Circuits and Systems 

