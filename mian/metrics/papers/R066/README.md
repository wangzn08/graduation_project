# Fully pipelined DCT/IDCT/Hadamard unified transform architecture for HEVC Codec

[PDF](../../../references/RM/R066-2013.pdf) · SHA-256 cfd0a516fe40346a08feee4b10b3fcdedc07d7a852ec1946db39a349c4d7b796

共 3 个表格区域、23 行、73 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R066-P003-F01 · PDF 第 3 页 · Table I

TABLE I

[原表](R066-P003-F01.png) · 提取方式 pdf_text

| 行号 | additional N 2/4 saving performance Matrix Multiplier | multiplexers. of our MAA TABLE HARDWARE Hardware Saved Saved Adder | Table.I presents the design. I SAVING IN MAA Saved(at least) | detailed hardware Additional Cost Multiplexer cost |
| --- | --- | --- | --- | --- |
| R066-P003-F01-R001 | R4/2 (20bit × | 7bit) × 4 | (27bit) × 2 | (27bit) × 4 |
| R066-P003-F01-R002 | R8/2 (19bit × | 7bit) × 16 | (26bit) × 12 | (26bit) × 16 |
| R066-P003-F01-R003 | R16/2 (18bit × | 7bit) × 64 | (25bit) × 56 | (25bit) × 64 |
| R066-P003-F01-R004 | R32/2 (17bit × | 7bit) × 256 | (24bit) × 240 | (24bit) × 256 |

## R066-P004-F02 · PDF 第 4 页 · Table III

TABLE III

[原表](R066-P004-F02.png) · 提取方式 pdf_text

| 行号 | HARDWARE | TABLE III COMPARISONS WITH | PREVIOUS | WORK |
| --- | --- | --- | --- | --- |
| R066-P004-F02-R001 | Design | Proposed 1 | Proposed 2 | Shen \[4\] |
| R066-P004-F02-R002 | Process(nm) | 90 |  | 130 |
| R066-P004-F02-R003 | Max Speed (MHz) | 311 |  | 350 |
| R066-P004-F02-R004 | Hardware Gates(k) | 412.3 | 320.0 | 218.4 |
| R066-P004-F02-R005 | Cost SRAM(bit) | 0 | 16384 | 21504 |
| R066-P004-F02-R006 | Power (mW) | 30.5 | 35.4 | not given |
| R066-P004-F02-R007 | Normalized Design Efﬁciency | 6.01 | 6.33 | 1 |
| R066-P004-F02-R008 | 32 × 32 | 9.72 |  | 1.37 |
| R066-P004-F02-R009 | 16 × 16 | 19.4 |  | 5.47 |
| R066-P004-F02-R010 | 8 × 8 | 38.9 |  | 21.9 |
| R066-P004-F02-R011 | Throughput(M) 4 × 4 | 77.8 |  | 87.5 |
| R066-P004-F02-R012 | 8 × 8 | 155.1 |  | not supported |
| R066-P004-F02-R013 | 4 × 4 | 622.2 |  | not supported |

## R066-P004-F01 · PDF 第 4 页 · Table II

TABLE II

[原表](R066-P004-F01.png) · 提取方式 pdf_text

| 行号 | In this Section, implementations of Thereafter, the in Table III. Finally, design are discussed. STRUCTURE | the detailed our two comparisons with the advantages TABLE DETAILS OF | power and proposals are the previous and II PROPOSED | hardware illustrated work are application of the ARCHITECTURE | analysis of the in Table II. presented proposed |
| --- | --- | --- | --- | --- | --- |
| R066-P004-F01-R001 | Designs | Proposed | 1 | Proposed | 2 |
| R066-P004-F01-R002 | 2× 1D DCT&IDCT | 2× 117.7 | 33.9 | 2× 117.7 | 33.9 |
| R066-P004-F01-R003 | Hadamard SA(T)D | 34.3 | 2.64 | 34.3 | 2.64 |
| R066-P004-F01-R004 | Register Transpose | 126.0 | 25.2 | - | - |
| R066-P004-F01-R005 | SRAM Transpose | - | - | 108.1 | 51.4 |
| R066-P004-F01-R006 | Total | 403.5 | 61.5 | 383.1 | 89.4 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— Great amount of two-dimensional (2D) discrete cosine transforms and Hadamard transforms are executed in HEVC. Upon the end of real-time UHDTV Codec, the full pipeline variable block size 2D transform engine with the efﬁcient hardware utilization is proposed to handle the DCT/IDCT and Hadamard transforms. The efﬁciency comes from two aspects. First, the hardware for small-size transforms is fully reused by other larger-size transform processing. Second, we devise the uniﬁed architecture for IDCT and DCT through the algorithm optimization. The maximum clock speed of our design is 311MHz under 90nm technology. Experiments demonstrate that, at 47MHz clock frequency, one proposed engine provides the throughput for 8K-UHDTV real-time decoding, and it also fully supports the real-time encoding of HDTV1080p@20fps with 311MHz clock speed. 1 

### PDF 第 1 页

Variable block-size (VBS) Discrete Cosine Transform (DCT) and Hadamard Transform are adopted to fulﬁll the emerging video coding standard, High Efﬁciency Video Coding (HEVC), which is being jointly developed by ISO/IEC Moving Picture Experts Group (MPEG) and ITU-T Video Coding Experts Group (VCEG) \[1\]. For the excellent energy compaction, 4× 4 and 8× 8 integer DCT/IDCT were adopted in H.264/AVC. In contrast, to meet the goal of 50% higher rate cost saving, HEVC introduces VBS from 4×4 to 32×32 DCT/IDCT. Simultaneously, 4 × 4 and 8 × 8 Hadamard transform SA(T)D \[2\] is used in HEVC encoding procedure to estimation the coding cost of each prediction mode. In consequence, the computa- tional cost of 2D transforms in HEVC is sharply increased. A primitive 2D DCT/IDCT or Hadamard transform is to decom- pose it to two 1D transforms, because a N × N matrix can be viewed as a N2 × 1 vector. The solution of 1D large point integer DCT/IDCT architecture appears hard because of the extending scale. Chen’s fast algorithm for DCT is recommended, which can reuse smaller point’s hardware when calculating the larger point DCT/IDCT \[3\]. Shen utilizes the structure to perform 2D integer VBS IDCT, by dividing the 1D IDCT in 5-stages pipeline while taking use of SRAM for the intermediate matrix memorizing and transposing \[4\]. The proposed design achieves the goal of high frequency and low power dissipation. However, the area saved by reusing adder tree is cancelled by the additional multiplexers. Moreover, though the applied on-chip SRAM is area efﬁcient, its limited throughput becomes the bottle-neck, especially for large size transforms. Other proposed architectures, either only dealt with 8× 8/4× 4 block sizes \[5\] , or was based on ﬂoating-point operations \[6\]. In 2D transform processing, the critical procedure is the N × N row-column transposition, which dilates with the increase of N. Thus, Shen turns to SRAM for saving area cost. However, the proposed SRAM data mapping schemes in \[4\] drawbacks the throughput, especially for large block size. For example, it takes 256 cycles for 32 × 32 IDCT transforms. In this paper, we provide two approaches to improve the throughput of row-column transposition engine. The ﬁrst area efﬁcient scheme applies the twiddle addressing of SRAM to avoid the bottleneck\[7\]. The second approach is based on the ﬂip- ﬂop and clock-gating techniques to save the power dissipation. As 

### PDF 第 1 页

1This work is supported by Nature Science Foundation of China un- der Grant No. 60833004, the National 863 High-Tech Program of China (No.2012AA010905), and TNList cross-discipline foundation. 

### PDF 第 1 页

compared with the original design, the proposed architectures realized the fully pipelined, and latency was reduced to 38. On the other hand, the computation intensity of DCT/IDCT in HEVC is much higher than the predecessors. For example, the 32×32 DCT introduces 372 additions and 344 multiplications. To improve the utilization, our proposed architecture reduces the area cost via the hardware sharing schemes. First, the mathematical analysis reveals that the DCT and IDCT in HEVC possess the same multipliers and butterﬂy operations. Therefore, the uniﬁed engine is shared by DCT and IDCT procedure, which merely requires additional 340 16-bit multiplexers; Secondly, the sixteen 4×4 Hadamard transform engines are completely integrated in the eight 8 × 8 Hadamard transform engines; Thirdly, the circuits of small size DCT/IDCT are fully reused by the larger size DCT/IDCT transform engines; Fourthly, the 32 × 32 2D transpose memory is shared by the parallel Hadamard all variable block size DCT/IDCT transforms. Finally, to make a trade-off between the delay and the chip area, we adopt the 3-stage pipelined 1D DCT/IDCT transform architecture. As compared with the 5-stage design \[4\], the maximum throughput is raised by 610% for 32 × 32 transform. The rest of this paper is organized as follows. In Section II, the proposed architecture is introduced with the detailed description of each component, including the hardware reusing 1D DCT/IDCT engine and the row-column transpose memories. Section III illustrates the experimental results of our VLSI implementations based on 90nm technology, along with some comparisons with previous works. Finally, the conclusions are drawn in Section IV. 

### PDF 第 1 页

The top block diagram of proposed 2D DCT/IDCT/Hadamard transform architecture is illustrated as Fig.1(a), which implements one 4×4/8×8/16×16/32×32 DCT/IDCT, or four 8×8 Hadamard transforms, or eight 4 × 4 Hadamard transforms. Our design is mainly composed of three components, i.e., row-wise transform engine, transpose memory, and column-wise transpose engine. It can be observed that all transform operations share the same 32 × 32 transpose memory. The proposed design is fully pipelined. That is, for N ×N transform, N ×1 row-wise data can be processed in each cycle. The processing latency of 1D DCT/IDCT transform engine is 3-cycle, and the 1-D Hadamard transform engine has 1-cycle latency. Therefore, the overall latency of N ×N DCT/IDCT is (N +6)-cycle, and the whole latency of N × N Hadamard transform is (N + 2)- cycle. The input bus is 32 × 16-bit width. For N × N DCT/IDCT, the most signiﬁcant N × 16 bits represents the residues or coefﬁcients, and other unused signals are always kept constant to reduce the dynamic power. According to the required function, we enable the corresponding process engines, and save the power of the idle engine with the clock-gating and data-gating techniques. For example, when processing DCT transforms, the clock signal of Hadamard transform engine is disable, and the input data of Hadamard transform engine are also set constant. The hardware reusing DCT/IDCT engine is 

### PDF 第 3 页

4 × 4 multiplier array whlle the right shows 4 adder trees.) A1ming t0 the hlgh throughput, two

### PDF 第 3 页

bus 0 showed in Fig.3. Eight input buses are dispatched from top and

### PDF 第 3 页

柿 、 07 the N × N memory array needs N cycles. Outputting these data

### PDF 第 3 页

the power of clock tree. Exper1ments reveal that the reglster based

### PDF 第 3 页

4 sesses the advantage terms Of area. The transpose memory is

### PDF 第 3 页

8 composed of 32 blocks of dual-port SRAM, and each one has 32 16 一

### PDF 第 3 页

cycle. The example for 4 × 4 transposition, whlch works in column

### PDF 第 3 页

Our ID transform structure can one 32 / 16 / 8 / 4 point DCT and row modes in turn is illustrated as Fig.4. The column mode

### PDF 第 3 页

or IDCT with 3-cycles latency. When executing the N-point DCT mappmg algorithm is expressed as 02a ） and the mapping Of row

### PDF 第 3 页

input the N integers tO ports .fN on left side and mode is written as 02a ）

### PDF 第 3 页

it takes 3 cycles tO get the output at ports 丆 丆

### PDF 第 4 页

to row mode. Left graph shows the coefﬁcients (Yij) of one block occupy the whole memory. After reading the ﬁrst column of Yij, the ﬁrst row coefﬁcients (Y ′ 0j) of the following block will occupy the empty entries. It takes four cycles to fetch all Yij, and then the transpose memory transfers to row-wise work mode, as shown by Fig. 4(b).The data storage and access methods of N × N SRAM based transpose memory can be traced by analogy. It can be observed that all DCT/IDCT/Hadamard transforms can share the 32 dual-port 32 × 16-bit SRAM blocks. As compared with the register based design, SRAM has the advantage in frequency and area. However, our experiments reveal that the register based design is more power saving when applying the clock-gating technique. 

### PDF 第 4 页

Designs Proposed 1 Proposed 2 XXXXXXX X Component Feature Hardware Cost Power Hardware Cost Power (k gates) (mW) (k gates) (mW) 2× 1D DCT&IDCT 2× 117.7 33.9 2× 117.7 33.9 Hadamard SA(T)D 34.3 2.64 34.3 2.64 Register Transpose 126.0 25.2 - - SRAM Transpose - - 108.1 51.4 Total 403.5 61.5 383.1 89.4 

### PDF 第 4 页

The designs are described with Verilog HDL and synthesized with Design Compiler using Milkway library of TSMC90nm technology. All primary components, including transpose memory, DCT/IDCT, and Hadamard transform with its SA(T)D accumulation, are listed in Table II with their hardware cost and power dissipation statistics. The maximum work frequency is 311MHz. The critical delay path lies on the 16-operand adder trees of R32/2 in DCT/IDCT engine. It can be observed that, as compared with the register based transpose memory, the SRAM based implementation saved 17.9k gates area, however, it consumed 26.2mW more power at 300MHz. The comparisons in terms of hardware cost, power consumption and throughputs of the proposed architectures and the previous work are exhibited in Table III. Our proposals possess the following merits. First, the proposed design can cope with VBS DCT, IDCT and Hadamard transforms, which can be used in both encoding and decoding applications. Second, because of the proposed DCT/IDCT hardware reusing scheme, the hardware utilization is improved. The value of Design Efﬁciency (DE is deﬁned in\[4\]) of our design is raised by 501% as compared with \[4\]. Finally, as the high throughput transpose memory is applied, our design is fully pipelined, and the processing latency is reduced from 256-cycles to 38-cycles, as compared with the literature \[4\]. One proposed transform engine can support the 4:2:0 format 4096 × 2048@30fps video decoding at the working frequency of 47 MHz. In contrast, the previous work requires 191MHz clock speed. When facing the encoding applications, our designs working with 311MHz clock-speed can support the real-time processing of 4:2:0 format 1920 × 1080@20fps video sequences. 

### PDF 第 4 页

In this paper, a full pipeline varialbe block-size 2D DCT/IDCT and Hadamard transform engine is proposed with the efﬁcient hardware 

### PDF 第 4 页

Design Proposed 1 Proposed 2 Shen \[4\] Process(nm) 90 130 Max Speed (MHz) 311 350 Hardware Gates(k) 412.3 320.0 218.4 Cost SRAM(bit) 0 16384 21504 Power (mW) 30.5 35.4 not given Normalized Design Efﬁciency 6.01 6.33 1 

### PDF 第 4 页

Normalized Design Efﬁciency is deﬁned in \[4\], there the DE is slightly amended to remove process impact. Throughput there refers to that how many blocks’ computations are done per second. 

### PDF 第 4 页

utilization. By optimizing algorithm, we make the integer DCT and IDCT operations share the same hardwares resources. Compared to the previous work supporting DCT and IDCT separately, this sharing design saves 33.7% gate account. Two transpose memory module designs based on registers and SRAM are proposed, which possess the advantages in terms of power and area, respectively. Parallel Hadamard transform and SA(T)D calculation in our design share the transpose memory with DCT/IDCT. To further improve hard- ware efﬁciency, we apply the reusing methodology to all proposed components, making the smaller point transforms fully embedded in the larger ones. The proposed architecture supports the real-time encoding of 4:2:0 format 1920 × 1080@20fps video sequence with 311MHz clock speed, or the real-time decoding of 4:2:0 format 7680 × 4320@30fps video sequence with 47MHz clock speed. 

### PDF 第 4 页

\[1\] K. McCann et al., “Samsung’s response to the call for proposals on video compression technology,” Dresden, DE, 2010, JCTVC-A124. \[2\] K. McCann, B. Bross, S. Sekiguchi, and W. Han, “High Efﬁciency Video Coding (HEVC) Test Model 2 (HM 2) Encoder Description,” Doc. JCT- VC-E602, Geneva, March, vol. 20, 2010. \[3\] W. Chen, C. Smith, and S. Fralick, “A fast computational algorithm for the discrete cosine transform,” Communications, IEEE Transactions on, vol. 25, no. 9, pp. 1004–1009, 1977. \[4\] S. Shen, W. Shen, Y. Fan, and X. Zeng, “A Uniﬁed 4/8/16/32-Point Integer IDCT Architecture for Multiple Video Coding Standards,” in Multimedia and Expo (ICME), 2012 IEEE International Conference on. IEEE, 2012, pp. 788–793. \[5\] K. Wang, J. Chen, W. Cao, Y. Wang, L. Wang, and J. Tong, “A reconﬁgurable multi-transform VLSI architecture supporting video codec design,” Circuits and Systems II: Express Briefs, IEEE Transactions on, vol. 58, no. 7, pp. 432–436, 2011. \[6\] A. Ahmed, M. Awais, M. Maurizio, and G. Masera, “VLSI implementa- tion of 16-point DCT for H. 265/HEVC using walsh hadamard transform and lifting scheme,” in Multitopic Conference (INMIC), 2011 IEEE 14th International. IEEE, 2011, pp. 144–148. \[7\] Z.-Y. Liu et al., “HDTV1080p H.264/AVC Encoder Chip Design and Performance Analysis,” IEEE J. Solid-State Circuits, vol. 44, no. 2, pp. 594–608, Feb. 2009. \[8\] A. K. Jain, “Samsung’s response to the call for proposals on video compression technology,” Dresden, DE, 2010, JCTVC-A124. \[9\] Z. Liu, J. Zhou, D. Wang, and T. Ikenaga, “Register Length Analysis and VLSI Optimization of VBS Hadamard Transform in H. 264/AVC,” Circuits and Systems for Video Technology, IEEE Transactions on, vol. 21, no. 5, pp. 601–610, 2011. \[10\] N. Ahmed, T. Natarajan, and K. Rao, “Discrete cosine transform,” Computers, IEEE Transactions on, vol. 100, no. 1, pp. 90–93, 1974. 

