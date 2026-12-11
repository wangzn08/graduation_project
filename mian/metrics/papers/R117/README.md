# A new scalable VLSI architecture for Reed-Solomon decoders

[PDF](../../../references/RS/R117-1999.pdf) · SHA-256 3b7339bca4e9b1e4b480c61ac71f79260c5f25c36731affbb2d3e5c3b84c2ca0

共 2 个表格区域、5 行、4 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R117-P004-F01 · PDF 第 4 页 · Table I

TABLE I

[原表](R117-P004-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R117-P004-F01-R001 | WILHELM: SCALABLE VLSI ARCHITECTURE FOR RS DECODERS 391 |
| R117-P004-F01-R002 | TABLE I |
| R117-P004-F01-R003 | COMPARISON OF GATE COMPLEXITIES FOR FFD/FFI ARCHITECTURES |

## R117-P008-F01 · PDF 第 8 页 · Table II

Table II were scaled quadratically and the data rates

[原表](R117-P008-F01.png) · 提取方式 pdf_text

| 行号 | has been The silicon Table II were to a 0.5- m comparison. For time-sharing | compared with areas of the scaled quadratically technology in Mbit/s and factor of , | realizations published in the past. reference examples collected in and the data rates linearly order to allow an appropriate due to the reachable the proposed decoder archi- |
| --- | --- | --- | --- |
| R117-P008-F01-R001 | tecture requires | 10 FFM’s and | can be implemented on 1.1 |
| R117-P008-F01-R002 | mm of silicon | with 49 000 | transistors. In order to support |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— A very-large-scale integration architecture for Reed–Solomon (RS) decoding is presented that is scalable with respect to the throughput rate. This architecture enables given system speciﬁcations to be matched efﬁciently independent of a particular technology. The scalability is achieved by applying a systematic time-sharing technique. Based on this technique, new regular, multiplexed architectures have been derived for solving the key equation and performing ﬁnite ﬁeld divisions. In addition to the ﬂexibility, this approach leads to a small silicon area in comparison with several decoder implementations published in the past. The efﬁciency of the proposed architecture results from a ﬁne granular pipeline scheme throughout each of the RS decoder components and a small overhead for the control circuitry. Implementation examples show that due to the pipeline strategy, data rates up to 1.28 Gbit/s are reached in a 0.5-m CMOS technology. 

### PDF 第 1 页

I. INTRODUCTION C HANNEL coding leads to an improved quality of data transmission in digital communication systems. At the cost of an increased bandwidth, it enables the signiﬁcant reduction of either the probability of bit errors or the required signal-to-noise ratio. Most commonly, a concatenation of Reed–Solomon (RS) and convolutional codes is used for error correction (\[1\]). With the advances in very-large-scale integration (VLSI) technology, commercial interest in integrating RS decoders in high-volume applications is steadily increasing. For exam- ple, it is highly desirable to have an efﬁcient and scalable RS decoder architecture that covers different requirements according to the digital video broadcast (DVB) standard for terrestrial, satellite, or cable transmission. Furthermore, this architecture should be suitable for requirements concerning fast asynchronous transfer mode (ATM) network applications with data rates as speciﬁed by the synchronous digital hierar- chy standard. While data rates according to DVB applications below 80 Mbit/s vary depending on the channel bandwidth and the modulation scheme, the data rates for fast ATM networks are speciﬁed by 155 Mbit/s, 622 Mbit/s, or even higher. An RS code is deﬁned over the ﬁnite ﬁeld Each code block of length includes parity symbols. The decoding process uses this parity information to identify and correct up to errors that are introduced during data transmission or to mark the code block as uncorrectable. 

### PDF 第 1 页

Manuscript received August 12, 1998; revised October 22, 1998. The author is with the Department of Electrical Engineering and Computer Systems, University of Technology, Aachen 52062 Germany. Publisher Item Identiﬁer S 0018-9200(99)01645-5. 

### PDF 第 1 页

The ﬁnite ﬁeld arithmetic and the RS coding theory are beyond the scope of this paper. For a detailed introduction to this subject, please refer to \[2\]. This paper is focused on the challenge to ﬁnd a scalable RS decoder architecture that provides an efﬁcient tradeoff between throughput rate and silicon area in order to cover a broad range of application requirements. A time-domain decoder architecture essentially consists of three components (e.g., \[3\]). In the ﬁrst component, a syndrome polynomial is computed, which is used in the second component for solving the key equation. In the third component, the location and magnitude of a given error are calculated according to the Chien Search and Forney algorithm. Additionally, a buffer DRAM is used in order to delay the received symbols according to the latency of these components. The efﬁciency of the new time-domain decoder architecture presented in this paper results from a two-step optimiza- tion strategy. In the ﬁrst step, pipelined architectures are derived for performing the elementary operations of ﬁnite ﬁeld multiplication and division. For a certain circuit concept in a given technology, the efﬁciencies of these architectures are optimized for a dedicated level of pipelining that leads to a throughput rate of Typically, the symbol rate is signiﬁcantly smaller than Thus, in the second step, the application of a time-sharing technique that has been successfully applied to several ﬁnite impulse response ﬁlter applications \[4\] allows a signiﬁcant reduction of the number of either ﬁnite ﬁeld multipliers (FFM’s) or processing elements at bit level according to the maximum reachable time-sharing factor of .1 This time-sharing technique enables at the level of the signal ﬂow graph (SFG) description the systematic realization of desired features at the circuit and the layout level like, e.g., a desired degree of pipelining. Resulting from this optimization strategy, a generic archi- tecture is proposed here, suited for an automated, datapath generator-aided \[5\] design of RS decoders that are parame- terizable concerning the code length, the underlying , and the error-correction capability. The architecture is scalable relative to the throughput and allows a maximum data rate of 1.28 Gbit/s in a 0.5- m CMOS technology. This architecture is part of a growing library of generic architectures for the ef- ﬁcient implementation of building blocks for high-throughput digital signal processing with full custom performance at a small design effort \[5\]. Based on an existing library of full- 

### PDF 第 1 页

1d e; b c denote the ceiling and the ﬂoor function, respectively. 

### PDF 第 2 页

A multiplication over of two elements and with binary coefﬁcients and from is performed modulo where denotes the primitive polynomial of the The most regular FFM architecture requires one leaf cell with two NAND and two XOR gates (e.g., \[6\]). For a given usually the modulo correction is considered by a hard-wired implementation of the coefﬁcients from Fig. 1 shows the ﬁrst two rows of a 3 3 array multiplier for with including latches in order to show the pipeline scheme proposed here. The latches are controlled by the complementary two-phase clock signals and An implementation of the FFM for the most commonly used with reaches a throughput rate of 1.28 Gbit/s under worst case conditions in a 0.5- m CMOS technology. This high throughput rate results from high-speed XOR functions based on transmission gates \[7\] and from the proposed ﬁne granular pipeline scheme. Due to the precalculated partial product (see \[8\]) in particular, the broadcast line connected to the partial product gates does not contribute to the time-critical path. Large time-sharing factors for the decoder components can thereby be achieved, leading to compact layouts. 

### PDF 第 2 页

A ﬁnite ﬁeld division (FFD) can be decomposed into an inversion (FFI) and a multiplication. Efﬁcient FFI architectures are based on the Euclidean algorithm (EA). The method presented in \[9\] allows the mapping of the EA on a regular array of stages. The main idea is to subdivide each iteration step into four different tasks and to determine the task assigned to a dedicated row dynamically via a control node in each row. By exploiting the fact that not every task can be succeeded by any other task, a more adequate state-coding of the different tasks leads to circuit simpliﬁcations in the control nodes. Slight modiﬁcations at the algorithmic level lead to an SFG with diagonal edges of uniform direction. This uniform direction is mandatory for deriving an efﬁcient multiplexed architecture for large time- sharing factors Fig. 2 illustrates the resulting array-structured SFG for computing the inverse of in , where are the coefﬁcients of the primitive polynomial. The least signiﬁcant coefﬁcient of results at the output of the processing element in the th column from the right of the last row. A signiﬁcant reduction of the transistor complexity is achieved by eliminating the local control circuitry generating the signals and for the detection of the end of an iteration step. Instead, the control nodes are extended by a circuit that optionally performs an incrementation or a decrementation for a word length of bit. One stage of the improved and pipelined architecture is depicted in Fig. 3 for Based on this pipeline scheme, a bit- parallel implementation with that contains stages reaches a throughput rate of 1.28 Gbit/s in a 0.5- m CMOS technology. The application of the mapping technique as described in \[4\], for example, leads to the architecture shown in Fig. 4 for (160 Mbit/s). This multiplexed architecture 

### PDF 第 3 页

Fig. 3. One stage of a pipelined FFI architecture for GF(23) without local control circuitry. 

### PDF 第 3 页

Fig. 4. Multiplexed FFI architecture for m = 8 and N = 8. 

### PDF 第 3 页

is composed of a pipelined core region with stages. Multiplexers and data-select latches are placed at the boundary. The ﬁrst row of the SFG for the FFI algorithm can be eliminated by shifting the input signal one column to the left. For example, time-sharing factors of (640 Mbit/s), (430 Mbit/s), (320 Mbit/s), and (260 Mbit/s) lead to similar architectures with eight, ﬁve, four, and three stages, respectively. Apart from the number of stages within the datapath, these architectures differ only in the latency and the time partition for data selection at the output. Thus, based on two leaf cells for multiplexing and data selection, three leaf cells for the control circuit, and one leaf cell for the datapath, throughput rate can be efﬁciently traded for silicon area. In Fig. 5, implementations for several time-sharing factors are shown in order to demonstrate the scalability of this architecture. Some bit-parallel and several bit-serial FFI architectures based on the EA have been presented in the past. For a fast pipelined bit-parallel division and a slow multiplexed inversion 

### PDF 第 3 页

time-shared by the gate complexities required by the proposed architecture and those architectures presented in \[10\] and \[11\] are listed in Table I. As the silicon areas were not given for the implementations presented in \[10\] and \[11\], only a comparison by gate complexities is possible. Regarding the table entries, it becomes obvious that the architecture proposed here yields the lowest gate complexities. In order also to cover time-sharing factors larger than as they will be reached for typical DVB requirements, in general a two-dimensional assignment of nodes in the SFG for the FFI to processing elements is necessary. The subsequent vertical and horizontal mapping steps can be performed systematically following the rules for efﬁcient multiplexed architectures given in \[4\]. Besides architectures based on the EA, most commonly an -bit ROM lookup table is used to perform the FFI requiring a transistor complexity of A ROM-based architecture with pipelined address decoding for fast read access requires a smaller amount of silicon area only for the highest throughput rates. Thus, assuming a ROM-based architecture will be preferred for applications with 

### PDF 第 3 页

By delaying the ﬁrst product term by one symbol cycle before adding the next received symbol , a second product term can be built from the resulting sum, and so forth. Thus, simple recursive multiply-accumulate circuits (MAC’s), as shown in Fig. 6(a), render it possible to compute the syndromes within symbol periods (e.g., \[12\]). Assuming 

### PDF 第 4 页

Fig. 6. Syndrome computation by (a) 2t MAC’s and (b) one multiplexed MAC for N = 2t. 

### PDF 第 4 页

modules, each containing a MAC and a look-ahead component, to a common modiﬁed module in the multiplexed architecture leads to the required number of pipeline registers for each multiplier. Fig. 7 shows the resulting architecture for the example of and The look-ahead component required to compute is highlighted in this ﬁgure. Alternate sampling and different delaying of the data in both paths of this component lead to the correct input sequence for the MAC component, thus computing eight DFT coefﬁcients. Fig. 8 shows a timing diagram for the signals and within this look-ahead component. As can be seen from Fig. 7, the ﬁrst symbol is fed directly to the FFM’s of 

### PDF 第 4 页

Fig. 7. Syndrome computation for t = 8 and N = 4. 

### PDF 第 4 页

Fig. 8. Timing diagram of a look-ahead component for t = 8 and N = 4. 

### PDF 第 4 页

both MAC’s via an additional multiplexer in order to enable an alternated distribution of into both paths of each look-ahead component. In this example, eight constant factors or are re- spectively fed to the FFM’s. These factors are cyclically read from 8-byte ROM’s, which are controlled by a pointer signal realized as a 1-bit shift register. 

### PDF 第 5 页

since Fig. 9(a) shows both iteration steps. Herein, each dividend is multiplied deg times with the leading coefﬁcient of the divisor in order to avoid ﬁnite ﬁeld inversions. Since addition and subtraction over ﬁnite ﬁelds are identical, the recursion schemes for and are of the same form. Therefore, this algorithm can be mapped on oper- ations applied to two polynomials and with orders In the ﬁrst row of the example in Fig. 9(b), these polynomials are initialized with and According to the degrees of the quotients and two computation steps 

### PDF 第 5 页

The algorithm described above can be mapped to a regular SFG composed of a core region and one column of boundary cells. One processing element (PE) of the core region contains two multipliers, one adder, and three multiplexers in order to enable the exchange of the components of and The exchange operations for the ﬁrst column in Fig. 9(b) can be performed in the boundary cells. A signal that controls the exchange operation is also generated in these boundary cells in the same way as for the FFI. Additionally, a signal has to be generated in order to check whether the leading coefﬁcient of is equal to zero. Fed by the syndromes, within this SFG the required values are processed in parallel. As the syndrome polynomial is updated every th symbol period, a time-sharing factor of is achievable for this component. Performing vertical mapping ﬁrst and horizontal mapping afterwards, the sched- uling can be systematically derived according to \[4\]. Thus, the complete core is mapped to multiplexed core modules. Assuming and the resulting architecture shown in Fig. 10 contains one multiplexed core module for and two modules for Again, a ﬁne granular pipeline architecture for high through- put rates is achieved by distributing the registers in Fig. 10(c) over the datapath. The architecture of the PE depends on only. The number of additional registers outside the PE’s resulting from the time-sharing approach has to be adapted according to and The registers in the multiplexed core modules are necessary in order to store the partial results of modules from different columns in the initial SFG. The registers in the feedback path of the control module have been replaced by a single register. This optimization is applicable if the signal that controls the exchange of the leading coefﬁcients for the control module is reset one clock cycle after being updated. 

### PDF 第 6 页

Fig. 10. Block diagrams of the component for solving the key equation for t = 8 and (a) N  2, (b) N = 1 with (c) the architecture of one processing element. 

### PDF 第 7 页

Fig. 11. Block diagram and timing diagrams of a partial IDFT component for two examples. 

### PDF 第 7 页

be implemented on a module that contains a multiplier with its output fed back to the input via a register and a multiplexer. Assuming a time-sharing factor of modules are assigned to a common multiplexed module with registers in the feedback path, which sufﬁce to realize the required pipeline scheme for the multiplier. In the resulting architecture, different parts of the IDFT sum are calculated by multiplexed components. The ﬁnal addition of the outputs of these partial IDFT components leads to one IDFT coefﬁcient per sample period. In Fig. 11, the architecture of a partial IDFT component is depicted, and the timing behavior of the circuit is illustrated for two examples. Assuming the recursive computation of four elements of the IDFT sum is executed in part A. The elements belonging to the same partial sum appear alternately at the output of part A and are accumulated in part B. Except for a latency of eight clock cycles, the partial IDFT sum can be correctly sampled at the output of the component. To avoid that the time-critical path of the architecture is determined by the feedback path and the multiplexer, the ﬁrst multiplier stage has been replaced by a stage simply composed of partial product gates. With decreasing , the number of registers in part A must not be reduced below the required minimum number of four pipeline registers. Therefore, the recursion scheme for computing the IDFT has to be modiﬁed if For example, in the case of two independent recursions can be performed in two components instead of one for calculating one element for the odd and for the even indexes separately 

### PDF 第 7 页

Due to this parallelization, instead of components are again assigned to common multiplexed components according to the time-sharing factor of In the ﬁrst computation step of the IDFT, the coefﬁcients are initially multiplied with factors In the following computation steps, cyclic multiplications with factors are performed. The timing diagrams in Fig. 11 illustrate the calculation of a partial IDFT for both examples. As an example, Fig. 12 illustrates the complete architecture for the Chien search and Forney algorithm for and the time-sharing factor of Input and output signals of the IDFT components and the FFD component change every th clock cycle. Therefore, a register outside these components in Fig. 12 represents a delay of one symbol period instead of one clock period. 

### PDF 第 8 页

Fig. 12. Block diagram of the Chien search and Forney component for t = 8 and N = 4. 

### PDF 第 8 页

The RS decoder depicted in Fig. 13(a) is time-shared by a factor of The silicon area amounts to 0.78 mm This implementation matches typical throughput requirements, e.g., for digital VCR’s \[13\] or broadband ISDN via satellite transponders. Assuming Fig. 13(b) shows the relative silicon areas of decoder implementations for various sample-rate require- ments. The implementation examples belonging to this ﬁgure demonstrate the scalability of the RS decoder architecture. For several decoder parameters, the proposed architecture has been compared with realizations published in the past. The silicon areas of the reference examples collected in Table II were scaled quadratically and the data rates linearly to a 0.5- m technology in order to allow an appropriate comparison. For Mbit/s and due to the reachable time-sharing factor of , the proposed decoder archi- tecture requires 10 FFM’s and can be implemented on 1.1 mm of silicon with 49 000 transistors. In order to support erasure corrections and to allow encoding like the realization 

### PDF 第 8 页

Fig. 13. RS-decoder implementations for t = 8 in GF (28). (a) Layout example for N = 8. (b) Relative silicon area versus relative throughput rate (1/N). 

### PDF 第 8 页

presented in \[14\], the required silicon area and transistor complexity increases to the values given in Table II for the ﬁrst example. In addition to the scalability, Table II shows the small silicon areas of the proposed RS decoders even for the requirements of fast ATM network applications. 

### PDF 第 9 页

\[1\] D. Luthi, A. Mogre, N. Ben-Efraim, and A. Gupta, “A single-chip concatenated FEC decoder,” in Proc. IEEE Custom Integrated Circuits Conf., 1995, pp. 285–288. \[2\] S. B. Wicker, Error Control Systems for Digital Communication and Storage. Englewood Cliffs, NJ: Prentice-Hall, 1995. \[3\] H. M. Shao and I. Reed, “On the VLSI design of a pipeline Reed- Solomon decoder using systolic arrays,’ IEEE Trans. Comput., vol. 37, pp. 1273–1280, Oct. 1988. \[4\] W. Wilhelm and T. Noll, “A new mapping technique for automated design of highly efﬁcient multiplexed FIR digital ﬁlters,” in Proc. IEEE Int. Symp. Circuits and Systems, vol. 4, June 1997, pp. 2252–2256. \[5\] M. Gansen, F. Richter, O. Weiss, and T. Noll, “A datapath generator for full-custom macros of iterative logic arrays,” in Proc. IEEE ASSAP‘97, 1997, pp. 438–447. \[6\] J.-Y. Chang and C. Shung, “A high speed Reed Solomon codec chip using lookforward architecture,” in Proc. IEEE APCCAS‘94, Dec. 1994, pp. 212–217. \[7\] J.-M. Wang, S.-C. Fang, and W.-S. Feng, “New efﬁcient designs for XOR and XNOR functions on the transistor level,” IEEE J. Solid-State Circuits, vol. 29, pp. 780–786, July 1994. \[8\] T. Noll, “Carry-save architectures for high-speed digital signal process- ing,” J. VLSI Signal Process., vol. 3, pp. 121–140, 1991. 

### PDF 第 9 页

\[9\] Y.-J. Jeong and W. Burleson, “VLSI array synthesis for polynomial GCD computation and application to ﬁnite ﬁeld division,” IEEE Trans. Circuits Syst., vol. 41, pp. 891–896, Dec. 1994. \[10\] J. Guo and C. Wang, “Systolic array implementation of Euclid’s algorithm for inversion and division in GF (2m);” in Proc. IEEE ISCAS‘96, vol. 2, 1996, pp. 481–484. \[11\] H. Brunner, A. Curiger, and M. Hofstetter, “On computing multiplicative inverses in GF(2m),” IEEE Trans. Comput., vol. 42, pp. 1010–1015, Aug. 1993. \[12\] P. Tong, “A 40-MHz encoder-decoder chip generated by a Reed- Solomon code compiler,” in Proc. IEEE Custom Integrated Circuits Conf., May 1990, pp. 13.5.1–13.5.4. \[13\] S. Kwon, and H. Shin, “An area-efﬁcient VLSI architecture of a Reed- Solomon decoder/encoder for digital VCR’s,” IEEE Trans. Consumer Electron., pp. 1019–1027, Nov. 1997. \[14\] S. Whitaker, J. Canaris, and K. Cameron, “Reed Solomon VLSI codec for advanced television,” IEEE Trans. Circuits Syst. Video Technol., vol. 1, pp. 230–236, June 1991. 

### PDF 第 9 页

Wolfgang Wilhelm was born in Cologne, Germany, on August 15, 1966. He received the diploma degree in electrical engineering from the University of Technology, Aachen, Germany, in 1992, where he currently is pursuing the Ph.D. degree in electrical engineering. Since 1992, he has been with the Department of Electrical Engineering and Computer Systems, University of Technology. His research interests include LSI circuit design of optimized building blocks for high-throughput digital signal processing. 

