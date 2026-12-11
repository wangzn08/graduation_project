# Fully-pipelined efficient architectures for FPGA realization of discrete Hadamard transform

[PDF](../../../references/RM/R062-2008.pdf) · SHA-256 45f27250f96e57aeea61ad1951112e3301174b742d6463d9e2df4ddafda16d41

共 1 个表格区域、9 行、45 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R062-P005-F01 · PDF 第 5 页 · Table 1

Table 1. Implementation Results for Different

[原表](R062-P005-F01.png) · 提取方式 pdf_text

| 行号 | Table 1. FPGA device | Platforms length N | Implementation proposed area (slices) | Results BAF (MHz) | for structure area (slices) | Different of \[13\] BAF (MHz) |
| --- | --- | --- | --- | --- | --- | --- |
| R062-P005-F01-R001 |  | 4 | 32 | 179 | 82 | 127 |
| R062-P005-F01-R002 | Virtex-E | 8 | 96 | 203 | 162 | 115 |
| R062-P005-F01-R003 |  | 16 | 256 | 205 | 335 | 67 |
| R062-P005-F01-R004 |  | 4 | 32 | 294 | 83 | 204 |
| R062-P005-F01-R005 | Virtex-II P | 8 | 96 | 283 | 163 | 183 |
| R062-P005-F01-R006 |  | 16 | 256 | 288 | 377 | 100 |
| R062-P005-F01-R007 |  | 4 | 32 | 294 | 82 | 227 |
| R062-P005-F01-R008 | Virtex-4 | 8 | 96 | 471 | 163 | 212 |
| R062-P005-F01-R009 |  | 16 | 256 | 418 | 358 | 121 |

## 正文指标与公式原文

### PDF 第 1 页

P. K. Meher and J. C. Patra School of Computer Engineering Nanyang Technological University, Singapore-639798 email: {aspkmeher, aspatra}@ntu.edu.sg 

### PDF 第 1 页

Fully-pipelined simple modular structures are presented in this paper for efﬁcient hardware realization of discrete Hadamard transform (HT). From the kernel matrix of HT, we have derived four different pipelined modular designs for transform length N = 4. It is shown further that the HT of transform-length N = 8 can be obtained from two 4-point HT modules, and similarly, the HT of transform- length N=16 can be obtained from four 4-point HT mod- ules. Long-length transforms may, however, be computed from these short-length modules as N-point transforms can be computed from 2M number of M point HT-modules, where M = N 1/2. The proposed architectures are coded in VHDL, simulated by Xilinx ISE tool for validation and testing; and synthesized thereafter to be implemented in different FPGA devices, e.g., Virtex-E, Virtex-II Pro and Virtex-4. From the synthesis result, it is found that the pro- posed designs involve considerably less number of slices and provide signiﬁcantly higher best-achievable-frequency compared with the existing architectures for FPGA imple- mentation of HT. 

### PDF 第 1 页

The Hadamard transform (HT) is one of the frequently encountered discrete orthogonal transforms (DOT) \[1–6\]. It belongs to the class of rectangular real-valued DOT, which can be used for various basic digital signal processing (DSP) operations including the computation of the discrete Fourier transform (DFT), implementation of digital ﬁlters and spectral estimation \[2\]. It is considered as an important tool for speech processing and error control coding \[3, 4\]. Not only is it used frequently for audio and video process- ing, but also has a lot of other applications in signal and image processing \[7,8\]. The 2-dimensional (2-D) HT based on its 1-D counterpart is well known for its application in 

### PDF 第 1 页

lossless image compression \[3\]. The simplicity and orthog- onality of the HT has been utilized for efﬁcient generation of pseudo noise sequences for code division multiple access (CDMA) technique in spread spectrum communication sys- tems \[9, 10\]. Recently, it is also found to have application in quantum information processing and quantum cryptogra- phy, where HT is used as a quantum gate \[5\]. Several other applications of HT and its variations may be found in \[2\]. Apart from its wide application domain, HT is popular for the simplicity and regularity of its kernel matrix con- sisting only of 1s and -1s. The simplicity of kernel of HT leads to reduced arithmetic-complexity and efﬁciency of hardware and software implementations compared with other sinusoidal DOTs like DFT, discrete cosine transform (DCT) and discrete sine transform (DST). Unlike the sinu- soidal DOTs, it does not involve any multiplication opera- tions, and can be computed by additions and subtractions only. In order to reduce the number of additions, several fast algorithms have been proposed in \[2\] and \[11\]. Along with the growing commercial interest in integrating various signal and image processing systems for high-volume ap- plications, there has been a considerable interest to design dedicated circuits for hardware implementation of HT. Field programmable gate array (FPGA) devices are becoming in- creasingly popular in the last a few years, not only due to their lower cost compared with the application speciﬁc inte- grated circuits (ASIC) but also for their scope for reusability as programmable device and increasing transistor density available in it to implement various complex algorithms in signal processing, image processing and communication. In recent years, we therefore observe a growing interest for ef- ﬁcient implementation of various computation-intensive al- gorithms including the HT in FPGA platform \[10, 12, 13\]. In this paper, we propose simple and efﬁcient pipelined de- signs for implementation of HT for transform length N=4, 8 and 16, which can be used to generate HT of higher transform-lengths. The rest of the paper is organized as follows. The algo- rithms of FPGA implementation of HT are derived in Sec- 

### PDF 第 3 页

The HT of a 4-point sequence {x(0), x(1), x(2), x(3)} can be obtained from (1) and (2) as 

### PDF 第 3 页

Since the HT kernel given by (12) involves only 1s and -1s, it would be possible to design simple adder-based modules for computing the 4-point HT shown in Figs.1-4. The single-array structure of Fig.1 consists of 3 PEs, where each PE either performs an addition (for tag=1 ) or a subtraction (for tag=0). The function of each PE is described in Fig.1(b); and design of a tag-bit generator is shown in Fig.1(c). The tag-bits may be fed to the individual PEs through 4-bit shift-registers. But, it is more efﬁcient to use a tag-bit generator to obtain the necessary tag-bits for the PEs. Each of the PEs is fed with the input sam- ple in a staggered manner to maintain the necessary data- dependence requirement. It will yield the ﬁrst output after three cycles, and it will produce a throughput of 1 output in every cycle, thereafter. The duration of cycle period of the PEs is T = TA, where TA is the time required for an addition operation. To have higher throughput a 2-dimensional (2-D) struc- ture for the computation of 4-point HT \[shown in Fig.2\] can be used instead of linear array design of Fig.1. The 2-D structure of Fig.2 consists of 6 adder cells (AC) and sub- tracter cells (SC), arranged in four rows and three columns. The function of AC and SC are shown in Figs.2(b) and (c), respectively. The proposed 2-D structure yields its ﬁrst out- put three cycles after the ﬁrst input arrives at the structure and yields four output during every cycle after the horizon- tal and vertical pipelines are ﬁlled in the ﬁrst seven cycles. The duration of cycle period of the 2-D structure is T = TA, 

### PDF 第 3 页

Based on the two-stage algorithm of (13) and (14) two pipelined structures \[shown in Figs.3 and 4\] are derived for four-point HT. The transverse pipelined structure for 4- point HT is shown in Fig.3; and the forward pipelined de- sign is shown in Fig.4. The transverse pipelined structure of Fig.3 consists of an addition module (AM), subtraction module (SM) and a pair of add-subtract module (AS). The function of AM, SM and AS are shown in Figs.3(b), 3(c) and 3(d), respectively. AM consists of two adders, while SM consists of two subtractors. Each AS module consists of an adder and a subtractor. During every cycle the 4-point 

### PDF 第 4 页

structure of Fig.3 takes 4 input values and feeds them to the AM and SM in the same cycle. The pair of output from AM and SM are latched out to their respective AS module in each cycle. The pair of AS modules yield a 4-point HT output in very cycle of duration T = TA, after a latency of two cycles.The forward pipelined design for 4-point HT is shown in Fig.4. It consists of two add/subtract modules AS-1 and AS-2 working in two pipelined stages. Each of AS-1 and AS-2 consists of two adders and two subtractors and perform the computation as depicted in the ﬁgure. Like the transverse pipelined design, this structure also produces four components of 4-point HT output in very cycle period of duration T = TA, after a latency of two cycles. The pipelined design of Figs.3 and 4 produce the same through- put as the 2-D systolic design of Fig.2, but involve less num- 

### PDF 第 4 页

3.2 Structure for 8-Point and 16-Point HT The HT of a 8-point sequence {x(n), for 0 ≤n ≤7} can be obtained from (1) and (2) as ⎡ 

### PDF 第 5 页

The proposed structure for implementation of 8-point HT according to (16) and (17) is shown in Fig.5. Two 4- point input sequences a(i) and b(i) for 0 ≤i ≤3 are de- rived from the input sequence x(i) for 0 ≤i ≤7 by an input add/subtract unit and latched to two 4-pint HT mod- ule which produces the deisred output after two cycles of duration T = TA. Similarly, using (9) we ﬁnd that a 16- point HT can be computed from four modules of 4-point HT along with two add/subtract units to generate the input for the 4-point modules. It can further be derived from (2) that for N = M 2 and M = 2n, the N-point transform can be computed in two stages, where in the ﬁrst stage M number of M-point HT can be computed to ﬁnd an inter- mediate matrix of size M × M; and in the second stage again M number of M-point HT of the transposed inter- mediate matrix are performed to obtain the desired N-point HT components. The proposed structures for 16-point HT is shown in Fig.6. In the structure of Fig.6(a), 16-point HT is ob- tained from four number of 4-point HT modules using two pipelined-stages of add/subtract unit. The structure of Fig.6(b), consists of two-pipelined stages. Stage-1 consists of four 4-point HT modules and similarly, stage-2 consists of four 4-point HT module. Both these structures yield all the 16 output values per cycle, after a latency of 4 cycles. The duration of cycle period of the structure is T = TA, which is the same as that of the 4-point and 8-point designs. 

### PDF 第 5 页

To study the performance of the proposed architectures for FPGA implementation of the HT, the proposed designs are coded in VHDL and simulated by using Xilinx ISE tool. The word-length of both input and the output words are taken to be 8-bit wide. The latching between the differ- ent pipelined stages are performed by one D ﬂip-ﬂop per bit. The proposed designs are synthesized for implemen- tation in Virtex-E, Virtex-II Pro and Virtex-4 devices. The area-complexity of the proposed design in terms of number of slices are obtained from the synthesis results for N=4, 8 and 16. The speed-performance of the structures in terms of best-achievable-frequency (BAF) are obtained after per- forming place-and-route by using the place-and-route tool available in the Xilinx ISE package. The area and timing results for the structures of Figs.4, 5, and 6(a), for N=4, 8 and 16, respectively, are listed in Table-I along with those of the recently published results of \[13\]. It is found that the proposed structures involve signiﬁcantly less number of slices and offer higher BAF for in all the devices for HT of different lengths. The number of slices required by the proposed structures are found to the same in different de- vices, but the BAF is found to change with the devices in accordance with the general expectation. 

### PDF 第 6 页

length N = 4. It is shown that the HT of transform-length N = 8 can be obtained from two 4-point HT modules and the HT of transform-length N = 16 can be obtained from four 4-point HT modules. Higher length transforms may however be computed from these short-length modules as N-point transforms can be computed from 2M number of M point HT-modules, where M = N 1/2. The proposed architectures are coded in VHDL, simulated by Xilinx ISE tool for validation, and synthesized for different FPGA de- vices, e.g., Virtex-E, Virtex-II Pro and Virtex-4. From the synthesis result, it is found that the proposed designs in- volve considerably fewer slices and provide signiﬁcantly higher best-achievable-frequency compared with the exist- ing architectures for FPGA implementation of HT for all the transform-sizes and different platforms of implementation. 

### PDF 第 6 页

\[1\] K. R. Castleman. Digital Image Processing. Prentice-Hall, Englewood Cliffs, NJ, 1996. \[2\] M. H. Lee and M. Kaveh. Fast Hadamard transform based on a simple matrix factorization. IEEE Trans. Acoust., Speech Signal Process., 34(6):1666–1667, Dec. 1986. \[3\] K. G. Beauchamp. Applications of Walsh and Related Func- tions. Academic, New York, 1984. \[4\] F. J. MacWilliams and N. J. A. Sloane. The Theory of Error-Correcting Codes. North-Holland, T. Amsterdam, The Netherlands, 1992. \[5\] M. Lukac and M. Perkowski. Evolving quantum circuits using genetic algorithm. In Proceedings NASA/DoD Conf. Evolvable Hardware, pages 177–185, May 2002. 

### PDF 第 6 页

\[6\] L. W. Chang and M. C. Wu. A bit level systolic array for Walsh-Hadamard transforms. Signal Process., 31(3):341– 347, Apr. 1993. \[7\] A. Amira, A. Bouridane, P. Milligan, and M. Roula. NTSC component separation via Hadamard transform. IEE Proceedings-Vision, Image and Signal Processing,, 141(1):27–32, Feb. 1994. \[8\] Y.-W. Huang, B.-Y. Hsieh, T.-C. Chen, and L.-G. Chen. Hardware architecture design for H.264/AVC intra frame coder. In Proceedings 2003 International Symposium on Circuits and Systems, (ISCAS ’03), volume 2, pages 269– 272, May 2004. \[9\] J. Flyun, J.-J. Cha, I. Kang, J. Kim, and K. Kim. Reverse link demodulator ASIC for CDMA cellular system. In Proc. 1996 IEEE International Symposium on Circuits and Sys- tems, (ISCAS ’96), ’Connecting the World’,, volume 4, pages 276–279, May 1996. \[10\] S. K. Bahl. Design and prototyping a fast Hadamard trans- former for WCDMA. In Proceedings 14th IEEE Int. Work- shop on Rapid Systems Prototyping, pages 134–140, June 2003. \[11\] A. Elnaggar and M. Aboelaze. A new recursive formulation for 2-D WHT. In Proceedings 2003 International Sympo- sium on Circuits and Systems, (ISCAS ’03), volume 4, pages 484–487, May 2004. \[12\] A. Amira, A. Bouridane, P. Milligan, and M. Roula. Novel FPGA implementations of walsh-hadamard transforms for signal processing. IEE Proceedings-Vision, Image and Sig- nal Processing, 148(6):377–383, Mar. 2001. \[13\] A. Amira and S. Chandrasekaran. Power modeling and ef- ﬁcient FPGA implementation of FHT for signal processing. IEEE Trans. Very Large Scale Integration (VLSI) Systems, 15(3):286–295, Mar. 2007. 

