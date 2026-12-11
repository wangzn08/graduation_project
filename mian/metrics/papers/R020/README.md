# High Throughput of Image Processing with Keccak Algorithm using Microprocessor on FPGA

[PDF](../../../references/HASH/R020-2022.pdf) · SHA-256 06f5234cb18c3eceee002b99a9a8e394d1b397e9987d9b9e192e7d170005dfe8

共 5 个表格区域、34 行、40 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R020-P002-F01 · PDF 第 2 页 · Table I

Table I that are used in the ι operation.

[原表](R020-P002-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R020-P002-F01-R001 | Fig. 2. The Pipelined Method of the Keccak. |
| R020-P002-F01-R002 | There is a multiplexer 2-to-1 for the feedback at the be- |
| R020-P002-F01-R003 | ginning of the round. Using the pipelined method, we input |
| R020-P002-F01-R004 | each register independently. Between 2 areas, the ﬁrst register |
| R020-P002-F01-R005 | is situated π and χ to cut the essential path’s isolation in |
| R020-P002-F01-R006 | half. At the conclusion of the round, immediately before the |
| R020-P002-F01-R007 | feedback unit, the second register is added. The two registers |
| R020-P002-F01-R008 | are controlled by the clock and reset signals. The Round |
| R020-P002-F01-R009 | Constant Generator generated the round constants shown in |
| R020-P002-F01-R010 | Table I that are used in the ι operation. |

## R020-P003-T01 · PDF 第 3 页 · Table I

TABLE I

[原表](R020-P003-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R020-P003-T01-R001 | TABLE I |
| R020-P003-T01-R002 | THE RC IN IOTA OPERATION |
| R020-P003-T01-R003 | RC0 0x0000000000000001 RC12 0x000000008000808B |
| R020-P003-T01-R004 | RC1 0x0000000000008082 RC13 0x800000000000008B |
| R020-P003-T01-R005 | RC2 0x800000000000808A RC14 0x8000000000008089 |
| R020-P003-T01-R006 | RC3 0x8000000080008000 RC15 0x8000000000008003 |
| R020-P003-T01-R007 | RC4 0x000000000000808B RC16 0x8000000000008002 |
| R020-P003-T01-R008 | RC5 0x0000000080000001 RC17 0x8000000000000080 |
| R020-P003-T01-R009 | RC6 0x8000000080008081 RC18 0x000000000000800A |
| R020-P003-T01-R010 | RC7 0x8000000000008009 RC19 0x800000008000000A |
| R020-P003-T01-R011 | RC8 0x000000000000008A RC20 0x8000000080008081 |
| R020-P003-T01-R012 | RC9 0x0000000000000088 RC21 0x8000000000008080 |
| R020-P003-T01-R013 | RC10 0x0000000080008009 RC22 0x0000000080000001 |
| R020-P003-T01-R014 | RC11 0x000000008000000A RC23 0x8000000080008008 |

## R020-P003-T02 · PDF 第 3 页 · Table II

TABLE II

[原表](R020-P003-T02.png) · 提取方式 pdf_text

| 行号 | IMAGES’ Images | TABLE HASH This Study | II ENTROPIES Ref \[4\] | Ref \[5\] |
| --- | --- | --- | --- | --- |
| R020-P003-T02-R001 | Lena | 7.9912 | - | 7.990 |
| R020-P003-T02-R002 | Peppers | 7.9921 | 7.991 | - |
| R020-P003-T02-R003 | Boat | 7.9972 | 7.991 | 7.991 |
| R020-P003-T02-R004 | Baboon | 7.9943 | 7.992 | 7.992 |

## R020-P004-T01 · PDF 第 4 页 · Table III

TABLE III

[原表](R020-P004-T01.png) · 提取方式 pdf_text

| 行号 | THE Images | NPCR AND This NPCR | THE Study UACI | TABLE III UACI METRICS Ref \[4\] NPCR | OF UACI | HASHED IMAGES Ref \[5\] NPCR | UACI |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R020-P004-T01-R001 | Lena | 99.604 | 33.443 | 99.603 | 33.432 | 99.55444 | 33.39281 |
| R020-P004-T01-R002 | Cameraman | 99.644 | 33.562 | 99.641 | 33.498 | 99.59870 | 33.53431 |
| R020-P004-T01-R003 | Boat | 99.631 | 33.530 | - | - | 99.62959 | 33.52958 |
| R020-P004-T01-R004 | Baboon | 99.641 | 33.503 | 99.600 | 33.428 | 99.61586 | 33.40222 |

## R020-P004-T02 · PDF 第 4 页 · Table IV

TABLE IV

[原表](R020-P004-T02.png) · 提取方式 pdf_text

| 行号 | THE RESULTS FOR Design Proposed design with 2-staged | EFFICIENCY Area (Slices) | TABLE IV AND Frequency (MHz) | THROUGHPUT OF OUR Throughput (Gbps) (r = 1088) | 2 SCENARIOS Efﬁciency (Mbps/Slices) (r = 1088) |
| --- | --- | --- | --- | --- | --- |
| R020-P004-T02-R001 |  | 2522 | 340 | 20.551 | 8.14 |
| R020-P004-T02-R002 | pipelined | 2624 | 378 | 27.821 | 10.62 |

## 正文指标与公式原文

### PDF 第 1 页

Argyrios Sideris, Theodora Sanida, Antonios Chatzisavvas, Michael Dossis and Minas Dasygenis Department of Electrical & Computer Engineering University of Western Macedonia Kozani, 50131, Greece asideris@uowm.gr, thsanida@uowm.gr, achatzisavvas@uowm.gr, mdossis@uowm.gr, mdasyg@ieee.org 

### PDF 第 1 页

Abstract—Transmitting images between people has been a crucial aspect of daily communication in our digital world. Therefore, methods are needed to check the integrity and accuracy of the transmitted data. The most famous and secure way today is hashing. This paper focuses on the Keccak algorithm for hashing image sizes 256×256 pixels utilizing our specialized FPGA implementations. Our experiments were performed on the FPGA Intel DE2-115 (EP4CE115F29C7) and the Nios II microprocessor. Additionally, research on computational metrics like throughput, entropy, NPCR, and UACI demonstrates how the Keccak algorithm is specialized, secure, and has a wide range of potential applications for hashing images. Finally, we propped our method using the Block Floating Point Hardware 2 (FP2). We contrasted the outcomes of our analysis with other recent optimization techniques used by other researchers, and the results demonstrate our advantages. 

### PDF 第 1 页

Cryptographic hashing procedures maintain the integrity of transferred images and other transmitted data. In today’s digital communications environment, cryptographic hash operations are essential. They are a necessary procedure to protect the data’s integrity when transmitted over the internet. Image data protection is crucial nowadays, especially in ﬁelds like the military, meteorology, intelligent robotics, medicine, and commerce. Thus, creating an image hashing method is now part of the cryptographic society’s new mission \[1\]. Watermarking is one method of preventing modiﬁcations or deterioration of digital images and video. Image watermarking and scope authentication applications can beneﬁt signiﬁcantly from using hash operations. An image hash function would also make research much more accessible. Additionally, hash- ing is used for comparisons in large databases where there may be several identical image formats \[2\], \[3\]. In this study, the renowned Keccak algorithm was created and implemented in the DE2-115 FPGA board. In our spe- ciﬁc system, we offer a system based on the Floating Point Hardware 2 (FP2) element. We compare the 2 techniques we designed with additional comparable designs using the traditional assessment metrics throughput, efﬁciency, Uniﬁed 

### PDF 第 1 页

• We presented the 2-stage pipelined technique for the famous Keccak algorithm for images with 256 × 256 pixel, improving the acceleration and performance of FPGA devices. We chose the Keccak with an output size of 256 bits because it shows increased protection. 

### PDF 第 1 页

• We furnish a method on the FP2 element in our technique, which supplies a lowly cycle count. The remaining sections of this document are structured as follows: In the next Section II, we present some study works like ours. In Section III, we provide a detailed description of our concept for 256 × 256 pixel Keccak algorithm imple- mentation on an FPGA device. In Section IV, we show our work’s evaluation of the experiment’s performance. Finally, we summarize the results of our study and future research in Section 6 V. 

### PDF 第 1 页

We choose two comparable works from the publication’s study to compare. We selected the particular publications be- cause they present cutting-edge uses of the Keccak technique for hashing images. The writers of \[4\] offer a Keccak, double chaotic maps, and an auto-updating technique for chaotic picture encryption. The control parameter and starting condition of a logistic map are created by Keccak using the hash values. The complete permutation is applied in the following to exchange pixels between an image’s columns and rows. As a result, the rec- ommended technique may effectively defend against known- plaintext assaults. In \[5\], an effective and secure image encryption technique is proposed, and Keccak hashing and double 2-dimensional chaotic maps of Arnold are combined. In the permutation phase, a conventional encryption method is provided with four random shufﬂing controls to reduce time consumption in the sorting process for the pixel location index. According to numerical results, the suggested encryption technique can enhance security and digital picture transmission. In contrast to other studies, we developed and implemented two Keccak-256 techniques using the Nios II/fast microproces- sor. A 2-stage pipeline is used in the ﬁrst case, and a technique 979-8-3503-9858-8/22/$31.00 ©2022 IEEE 

### PDF 第 1 页

2022 7th South-East Europe Design Automation, Computer Engineering, Computer Networks and Social Media Conference (SEEDA-CECNSM) | 979-8-3503-9858-8/22/$31.00 ©2022 IEEE | DOI: 10.1109/SEEDA-CECNSM57760.2022.9932909 

### PDF 第 2 页

This section analyses each feature of the approach that we used for the Keccak algorithm. Our tool of choice is Quartus II ver. 18.3 Standard Edition (SE) and the Intel DE2-115 FPGA board in our experiments. 

### PDF 第 2 页

The soft-core Nios II microprocessor is entirely imple- mented in the FPGA. It offers ﬂexibility and real-time functionality for cost-sensitive. It is rated suitable for the majority of embedded applications. Three different Nios II microprocessor designs are available: Nios II/economy, Nios II/standard, and Nios II/fast. Nios II/economy is reasonable for a modest version, and Nios II/standard is geared for enhanced performance. The Nios II/fast is designed for maximum perfor- mance, which can be changed by using accelerator hardware, custom elements, and improved bandwidth switch fabrics. We use the NIOS II/fast microprocessor in our research. Custom elements, a 6-stage pipeline to obtain the highest DMIPS/MHz, an external controller, and necessary hardware to enhance arithmetic performance are processed to create its main features \[6\]. 

### PDF 第 2 页

The ﬂoating point element may be dropped if Nios II does not utilize ﬂoating point region since it uses more resources overall. Our code can be periodically revised to condense or eliminate divided methods. We can compute the inverse and perform a multiplication operation at the essential speed of our code, for example, if our algorithm demands division by a particular amount. The implementations of custom elements offer negate, absolute, minimum, maximum, and comparisons. As it offers a low clock cycle computation, more appropriate acceleration, and a smaller footprint device, Intel recommends FP2 over the FPH1 legacy. Furthermore, although accurate rounding is not an IEEE 754-established rounding mode, the FP2 element maintains FPH1 functions and them \[7\]. 

### PDF 第 2 页

FP2 is supported by the Nios II microprocessor. Imple- mentations with a meagre cycle count are offered via the FP2 element. The basic level of ﬂoating-point custom ele- ments consists of functions for subtraction, addition, square root integer to ﬂoat conversion, ﬂoat to integer conversion, multiplication, and division. Figure 1 depicts our Keccak- 256 approach design. Architecture components include a Zero State, the bitrate Xor Input, a Control Unit, a Counter, and a Keccak Round. The original zero states, which are kept in the Zero State component, are appropriate for the ﬁrst iteration of the Keccak. 

### PDF 第 2 页

Each of the 24 permutation rounds in the Keccak consists of theta, rho, pi, chi, and iota, ﬁve successive phases, signiﬁed as θ, ρ, π, χ and ι equally. Keccak uses the state array for each step and updates it after performing the relevant state operation. The 2-stage pipelined structure of the Keccak Round is seen in Figure 2. 

### PDF 第 2 页

There is a multiplexer 2-to-1 for the feedback at the be- ginning of the round. Using the pipelined method, we input each register independently. Between 2 areas, the ﬁrst register is situated π and χ to cut the essential path’s isolation in half. At the conclusion of the round, immediately before the feedback unit, the second register is added. The two registers are controlled by the clock and reset signals. The Round Constant Generator generated the round constants shown in Table I that are used in the ι operation. 

### PDF 第 3 页

The original image is grayscale and has a pixel size of 256× 256 pixels. The SDRAM memory needs to store the input block.After that, the block is passed as input to the Keccak-256 core. The SDRAM memory serves as the Keccak-256 core’s output block storage, and each component was developed in VHDL. We used several test benches to independently assess each VHDL ﬁle and conﬁrm its accuracy and functionality. Each VHDL ﬁle was subjected to all tests using the ModelSim 10.6d simulator and legitimate input instances provided by NIST for the Keccak-256 algorithm in \[8\]. Additionally, we implemented and planed the block dia- grams for every single VHDL ﬁle in the top module. Further, we used the accurate input benchmarks for the Keccak-256 algorithm supplied by NIST to simulate the top module using ModelSim 10.6d in \[9\]. We advanced the design of the Nios II microprocessor to validate the simulation ﬁndings in ModelSim 10.6d. 

### PDF 第 3 页

A clock, PLL, DDR4 SDRAM controller, peripheral ID system, performance counter, on-chip RAM, JTAG-UART, and Keccak-256 are among the implemented components of the microprocessor architecture. On-chip RAM serves as the operating memory for the Nios II CPU. Figure 3 shows our strategy’s entire system as it was implemented using the Nios II microcontroller. 

### PDF 第 3 页

The experiments were made using the FPGA Intel DE2-115. With the FP2 element and a 2-stage pipelined conﬁguration, we created a 2-stage pipelined structure. 

### PDF 第 3 页

An image’s entropy, a statistical measurement, is used to show how random the ciphered image is. Additionally, it describes the speciﬁc data from an image original. Equation (1) is used to compute the Entropy ENTROPY (X), where X displays the test image, xi represents the potential value in X, and Pr(xi) shows the likelihood of X = xi. 

### PDF 第 3 页

Several hashed images’ entropies were measured. Table II presents the ﬁndings and demonstrates that the hashed images’ entropies are near 8. log2(256) = 8 is the highest possible entropy for a 256 grayscale image. The provided image hashing design is therefore resistant to entropy assaults. 

### PDF 第 3 页

We are using the UACI and NPCR measurements to de- termine the impact of changing one pixel in both the plain and hashed images \[10\]. The UACI determines the average intensity, whereas the NPCR counts the number of distinct pixels in the two images. Equation (2) is used to calculate the NPCR, where W signiﬁes the bipolar state with equivalent size as the hashed image and authentic image, and X × Z deﬁne the image size. 

### PDF 第 3 页

Equation (3) is used to calculate the UACI, where Q1 represents the authentic image, Q2 is the hashed image and X × Z deﬁne the image’s pixel resolution size. 

### PDF 第 4 页

C. Image Hashing Efﬁciency / Throughput Metrics The throughput (TR) is calculated using Equation (4). In Equation (4), the Number of bits is the bitrate size r; frequency is the maximum frequency reported by the tool. The Number of clock cycles denotes the latency of the circuit. Clock cycles symbolise the number of resumptions needed for the ﬁve functions θ, ρ, π, χ and ι to generate the hash value. 

### PDF 第 4 页

Number of clock cycles (4) 

### PDF 第 4 页

Area (5) 

### PDF 第 4 页

Table IV displays the results of our two designs for the Keccak-256 algorithm. The number of clock cycles for the ﬁve functions when implementing a 2-stage pipelined conﬁgura- tion is 18, but the number of clock cycles when implementing a 2-stage pipelined strategy using the element FP2 is 14. The utilization Area is determined by the number of slices. Each Intel DE2-115 slice has eight storage components and four Logic utilization (measured in ALMs). 

### PDF 第 4 页

TABLE IV THE RESULTS FOR EFFICIENCY AND THROUGHPUT OF OUR 2 SCENARIOS 

### PDF 第 4 页

Throughput (Gbps) (r = 1088) 

### PDF 第 4 页

Efﬁciency (Mbps/Slices) (r = 1088) Proposed design with 2-staged pipelined architecture 

### PDF 第 4 页

Proposed design with 2-staged pipelined architecture and FP2 

### PDF 第 4 页

Because fewer clock cycles are used and the greatest clock frequency is raised, the 2-stage pipelined design with FP2 el- ement used in the described method has the highest efﬁciency 

### PDF 第 4 页

and throughput. In implementing a 2-staged pipelined design, with the element FP2, the area (slices) improved by 10.40%, but also increased the maximum clock frequency by 11.11%, and the number of clock cycles by 12.85%, which led to an increase in throughput of 13.53% and efﬁciency by 13.04%. 

### PDF 第 4 页

This article demonstrates our study on the optimal perfor- mance of hashing image size 256×256 pixels with the use of the Keccak-256 algorithm with the Nios II/fast microprocessor in the Intel DE2-115. Because the Keccak algorithm provides the maximum safety and performance at the same time, we employ it with an output size of 256 bits. Our experiments with the suggested implementation of the 2-staged pipelined architecture and the custom FP2 element have shown increased throughput by 13.53% and efﬁciency by 13.04% of the Keccak algorithm. At the same time, we succeeded in the minimum increase in the area (slices) by 10.40%, the max clock frequency by 11.11%, and the number of clock cycles by 12.85%. The presented algorithm presents an excellent speed, performance, and protection combination, resulting in the most suitable solution for hashing images size 256 × 256 pixels. Future research will concentrate on image hashing in Kec- cak using Tree Hashing and a more straightforward architec- ture with 12 rounds instead of 24. 

### PDF 第 4 页

\[1\] S. Agarwal, “Secure image transmission using fractal and 2d-chaotic map,” Journal of Imaging, vol. 4, no. 1, p. 17, 2018. \[2\] V. Monga, A. Banerjee, and B. L. Evans, “A clustering based approach to perceptual image hashing,” IEEE Transactions on Information Forensics and Security, vol. 1, no. 1, pp. 68–79, 2006. \[3\] A. Swaminathan, Y. Mao, and M. Wu, “Robust and secure image hashing,” IEEE Transactions on Information Forensics and security, vol. 1, no. 2, pp. 215–230, 2006. \[4\] G. Ye and X. Huang, “A secure image encryption algorithm based on chaotic maps and SHA-3,” Security and Communication Networks, vol. 9, no. 13, pp. 2015–2023, 2016. \[5\] G. Ye, H. Zhao, and H. Chai, “Chaotic image encryption algorithm using wave-line permutation and block diffusion,” Nonlinear Dynamics, vol. 83, no. 4, pp. 2067–2077, 2016. \[6\] A. Sideris, T. Sanida, and M. Dasygenis, “High throughput imple- mentation of the keccak hash function using the nios-ii processor,” Technologies, vol. 8, no. 1, p. 15, 2020. \[7\] Intel®FPGA, “Nios II custom instruction user guide,” online https://www.intel.com/content/www/us/en/programmable/ documentation/cru1439932898327.html, (accessed on 20 May 2022). \[8\] NIST, “Cryptographic standards and guidelines,” online https://csrc.nist. gov/Projects/Cryptographic-Standards-and-Guidelines, (accessed on 25 May 2022). \[9\] CSDITL, “Example values - cryptographic standards and guidelines,” online https://csrc.nist.gov/projects/ cryptographic-standards-and-guidelines/example-values, 2014. \[10\] Y. Wu, J. P. Noonan, S. Agaian et al., “NPCR and UACI randomness tests for image encryption,” Cyber journals: multidisciplinary journals in science and technology, Journal of Selected Areas in Telecommuni- cations (JSAT), vol. 1, no. 2, pp. 31–38, 2011. 

