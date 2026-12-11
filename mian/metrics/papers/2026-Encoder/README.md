# Area-Time Efficient Hardware Implementation of HQC Encoder with Selectable Security Levels

[PDF](../../../2026/2026-Encoder.pdf) · SHA-256 7f8a1fa373426aa50b316ae563ca2afa138939dd128531f98f4cf86e89ea5094

共 5 个表格区域、25 行、96 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2026-Encoder-P002-T01 · PDF 第 2 页 · Table 1

Table 1:

[原表](2026-Encoder-P002-T01.png) · 提取方式 pdf_text

| 行号 | Table 1: els (Gaborit Level | Encoding et al., k | 2025). n1 | Parameters Parity | for f | HQC n1n2 | Security Lev- n |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-Encoder-P002-T01-R001 | HQC-128 | 16 | 46 | 30 | 3 | 17,664 | 17,669 |
| 2026-Encoder-P002-T01-R002 | HQC-192 | 24 | 56 | 32 | 5 | 35,840 | 35,851 |
| 2026-Encoder-P002-T01-R003 | HQC-256 | 32 | 90 | 58 | 5 | 57,600 | 57,637 |

## 2026-Encoder-P003-T01 · PDF 第 3 页 · Table 2

Table 2: Architectural Feature Comparison.

[原表](2026-Encoder-P003-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| 2026-Encoder-P003-T01-R001 | Table 2: Architectural Feature Comparison. |
| 2026-Encoder-P003-T01-R002 | Feature This Work LTE (Tu et al., 2024) (Antognazza et al., 2024) |
| 2026-Encoder-P003-T01-R003 | RS→RM Interface Direct Shift Reg. Buffer |
| 2026-Encoder-P003-T01-R004 | RM Processing 128-bit/cyc 128-bit/cyc 32-bit/cyc |
| 2026-Encoder-P003-T01-R005 | Security Levels All three Single Single |
| 2026-Encoder-P003-T01-R006 | Configuration Runtime Design-time Design-time |

## 2026-Encoder-P004-T01 · PDF 第 4 页 · Table 3

Table 3: Measured End-to-End Encoding Throughput at

[原表](2026-Encoder-P004-T01.png) · 提取方式 pdf_text

| 行号 | Table 3: 250 MHz. Level | Measured Twall (cyc) | End-to-End Encoding Time (µs) | Throughput at Throughput (Mbit/s) |
| --- | --- | --- | --- | --- |
| 2026-Encoder-P004-T01-R001 | HQC-128 | 600 | 2.40 | 7,360 |
| 2026-Encoder-P004-T01-R002 | HQC-192 | 1,178 | 4.71 | 7,604 |
| 2026-Encoder-P004-T01-R003 | HQC-256 | 1,892 | 7.57 | 7,610 |

## 2026-Encoder-P005-T01 · PDF 第 5 页 · Table 4

Table 4: Post-Synthesis Comparison of RS-Stage Latency, Resource Utilization, and LUT-ADP across HQC Security Levels.

[原表](2026-Encoder-P005-T01.png) · 提取方式 pdf_text

| 行号 | Table 4: Post-Synthesis Comparison of Security Level Design | RS-Stage Latency, Resource RS Latency (Cycles) | Utilization, Freq. (MHz) | and LUT | LUT-ADP FF | across HQC BRAM | Security Levels. LUT-ADP |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-Encoder-P005-T01-R001 | This Work | 47 | 249 | 951 | 664 | 2 | 179.5 |
| 2026-Encoder-P005-T01-R002 | LTE (Tu et al., 2024) | 62 | 228 | 680 | 617 | 2 | 184.9 |
| 2026-Encoder-P005-T01-R003 | (Antognazza et al., | 2024) 148 | 374 | 532 | 620 | 2 | 210.5 |
| 2026-Encoder-P005-T01-R004 | This Work | 57 | 249 | 951 | 664 | 2 | 217.7 |
| 2026-Encoder-P005-T01-R005 | LTE (Tu et al., 2024) | 80 | 235 | 906 | 845 | 2 | 308.4 |
| 2026-Encoder-P005-T01-R006 | (Antognazza et al., | 2024) 290 | 394 | 570 | 644 | 2 | 419.3 |
| 2026-Encoder-P005-T01-R007 | This Work | 91 | 249 | 951 | 664 | 2 | 347.6 |
| 2026-Encoder-P005-T01-R008 | LTE (Tu et al., 2024) | 112 | 236 | 1205 | 1329 | 2 | 571.9 |
| 2026-Encoder-P005-T01-R009 | (Antognazza et al., | 2024) 460 | 386 | 743 | 854 | 2 | 885.1 |

## 2026-Encoder-P006-T01 · PDF 第 6 页 · Table 5

Table 5: Post-Synthesis Hierarchical Resource Utilization

[原表](2026-Encoder-P006-T01.png) · 提取方式 pdf_text

| 行号 | Table 5: Post-Synthesis Breakdown. Module | Hierarchical LUT | Resource FF | Utilization BRAM |
| --- | --- | --- | --- | --- |
| 2026-Encoder-P006-T01-R001 | RS Encoder | 916 | 509 | 0 |
| 2026-Encoder-P006-T01-R002 | RM Encoder (incl. buffer) | 35 | 155 | 2 |
| 2026-Encoder-P006-T01-R003 | Asymmetric RAM (included | above) 2 | 0 | 2 |
| 2026-Encoder-P006-T01-R004 | Total (hqc encoder top) | 951 | 664 | 2 |

## 正文指标与公式原文

### PDF 第 1 页

¨Omer ¨Ust¨un1 and Muhammed C¸ elik2 

### PDF 第 1 页

Abstract: Hamming Quasi-Cyclic (HQC) is a code-based post-quantum cryptography (PQC) scheme selected by NIST for standardization as a key encapsulation mechanism (KEM). Efficient hardware implementation of HQC is important for deployment in resource-constrained devices. This paper presents an area-efficient standalone HQC encoder that supports all three HQC security levels through a unified datapath with runtime parameter selection. The architecture combines a configurable Reed-Solomon encoder with a single-cycle Reed-Muller stage and a direct stage interface that avoids intermediate buffering. Because a single unified instance replaces three separate encoder cores, the design reduces aggregate resources by up to 2.9× compared to deploying one fixed-level encoder per parameter set. On a per-level basis, experimental post-synthesis results show LUT-ADP comparable to the best prior standalone encoder at HQC-128—where the unified datapath is over- provisioned relative to a dedicated design—and up to 1.65× better at HQC-256, with improvements up to 2.55× over single-level encoder components extracted from full-KEM implementations. 

### PDF 第 1 页

Large-scale quantum computers threaten the public- key infrastructure based on integer factorization and discrete logarithms, since Shor’s algorithm can solve these problems efficiently on a sufficiently capable quantum computer (Shor, 1994). The NIST post- quantum cryptography process therefore selected new cryptographic standards resistant to classical and quantum attacks (National Institute of Standards and Technology, 2016). Hamming Quasi-Cyclic (HQC), a code-based key encapsulation mechanism (KEM) derived from the McEliece/Niederreiter line of work (McEliece, 1978; Niederreiter, 1986), was se- lected for standardization as an additional KEM and is currently progressing toward FIPS 207 (Gaborit et al., 2025; National Institute of Standards and Technology, 2025). Hardware acceleration is important for HQC de- ployments in constrained and real-time systems be- cause encapsulation and decapsulation involve long binary-polynomial operations and a concatenated error-correcting code. Existing HQC hardware has mostly targeted complete KEM accelerators or fixed- security-level encoder blocks (Aguilar-Melchor et al., 

### PDF 第 1 页

2023; Sch¨offel et al., 2022; Deshpande et al., 2024; Li et al., 2023; Antognazza et al., 2024; Tu et al., 2024). This is inconvenient for crypto-agile sys- tems, where a protocol or device may need to switch among HQC-128, HQC-192, and HQC-256 without re-synthesizing the FPGA image (Barker et al., 2023; Ras et al., 2025). Although a recent full-KEM ac- celerator supports all three levels (Antognazza et al., 2025), it does not report isolated encoder metrics. This paper presents a standalone HQC encoder IP with runtime security-level selection. The main ar- chitectural contribution is a direct Reed-Solomon-to- Reed-Muller (RS-to-RM) pipeline: RS output sym- bols are fed to a single-cycle RM encoder while the RS Linear Feedback Shift Register (LFSR) contin- ues updating, eliminating the intermediate shift reg- ister or buffering used in prior encoder designs (Tu et al., 2024; Antognazza et al., 2024). This direct cou- pling reduces RS-stage latency, while a unified datap- ath sized for HQC-256 reuses the same hardware for all three NIST parameter sets. We focus specifically on the encoder because it is a reusable cryptographic IP block within every HQC KEM accelerator. Encoding is not merely data for- matting: it performs both RS and RM computation, 

### PDF 第 1 页

Üstün, Ö. and Çelik, M. Area-Time Efﬁcient Hardware Implementation of HQC Encoder with Selectable Security Levels. DOI: 10.5220/0015165600004103 Paper published under CC license (CC BY-NC-ND 4.0) In Proceedings of the 23rd International Conference on Security and Cryptography (SECRYPT 2026) - Volume 1, pages 351-357 ISBN: 978-989-758-858-7; ISSN: 2184-7711 Proceedings Copyright © 2026 by SCITEPRESS – Science and Technology Publications, Lda. 

### PDF 第 2 页

affects codec area budgeting, and determines when the encoded message is available to the rest of the encapsulation datapath. Isolated encoder metrics are therefore useful for SoC integration even when the fi- nal product is a complete KEM accelerator. The contributions are: • A direct RS-to-RM encoder pipeline that reaches n1 +1 RS-stage cycles, the lowest latency among the compared encoder implementations. • A unified standalone encoder supporting HQC- 128, HQC-192, and HQC-256 through runtime configuration, replacing three single-level en- coder instances. • Post-synthesis Artix-7 results showing LUT-ADP comparable to the best prior standalone encoder at HQC-128 and up to 1.65× better at HQC- 256; compared with encoder components ex- tracted from a full-KEM implementation, the im- provement reaches 2.55×. 

### PDF 第 2 页

2 BACKGROUND AND RELATED WORK 

### PDF 第 2 页

HQC combines a code-based KEM with a concate- nated error-correcting code. The encoder first applies a shortened systematic Reed-Solomon (RS) code over F28 and then maps every RS byte to a duplicated first- order Reed-Muller (RM) codeword (Gaborit et al., 2025; Lin and Costello, 2004). The RM(1,7) base code has length 128 and dimension 8, so it naturally consumes one RS symbol per invocation. Each RM output is duplicated f times; the resulting n1 ×128f- bit word is padded to the ring dimension n. The RS parity symbols are the remainder of xn1−km(x) divided by g(x) = ∏n1−k i=1 (x+αi), where α is the primitive element of F28 (Gaborit et al., 2025). Equivalently, 

### PDF 第 2 页

Early HQC hardware used HLS or HW/SW co- design (Aguilar-Melchor et al., 2023; Sch¨offel et al., 2022). Later RTL accelerators improved complete KEM latency through optimized sparse polynomial multiplication, decoding, and codec datapaths (Desh- pande et al., 2024; Li et al., 2023; Antognazza et al., 2024; He et al., 2024). The full-KEM design of Antognazza et al. (Antognazza et al., 2024) is rel- evant because it reports per-component RS-RM en- coder metrics. Their subsequent unified RTL accel- erator supports all three HQC levels in one full-KEM datapath (Antognazza et al., 2025), but it does not iso- late the encoder resource/latency tradeoff. The LTE encoder (Tu et al., 2024) is the closest standalone baseline: it provides efficient fixed-level RS-RM en- coding, but requires a different synthesized instance for each security level. 

### PDF 第 2 页

Figure 1 illustrates the top-level architecture of the proposed HQC encoder. The design consists of two main processing blocks—the RS Encoder and the RM Encoder—connected through a simple valid/symbol interface. Both encoders receive a 2-bit configuration signal (i conf sec level) that selects the active se- curity level at runtime. 

### PDF 第 2 页

SECRYPT 2026 - 23rd International Conference on Security and Cryptography 

### PDF 第 3 页

RS encoder buffers incoming 32-bit words in a single register and processes them byte-by-byte, simultane- ously feeding each symbol to both the internal LFSR (for parity computation) and the RM encoder. This parallel data flow eliminates the need for intermedi- ate shift registers between the two encoding stages—a key differentiator from prior designs (Tu et al., 2024; Antognazza et al., 2024). The RM encoder receives 8-bit symbols from the RS encoder and produces 128-bit RM codewords in a single clock cycle. These codewords are written to an asymmetric dual-port RAM and subsequently read out with the appropriate multiplicity factor through a 32-bit AXI4-Stream output interface. 

### PDF 第 3 页

The RS encoder uses a unified 58-stage LFSR, sized for the HQC-256 parity length and reused for the lower levels by selecting the active feedback tap and generator-coefficient set at runtime. The coefficient ROM stores 30, 32, and 58 coefficients for HQC-128, HQC-192, and HQC-256, respectively; unused stages receive zero coefficients for the lower levels. Figure 2 shows the resulting parallel feedback network. During message processing, each incoming byte is XORed with the last active parity register (R29, R31, or R57) to form the feedback value. The same symbol is also sent directly to the RM encoder in that cycle. Af- ter all k message bytes are consumed, one wait cycle allows the final LFSR update to settle, and the n1 −k parity bytes are streamed to the RM encoder. This schedule is the source of the n1 + 1 RS-stage latency used in Section 3.6. Each LFSR stage contains one GF(28) multiplier, an 8-bit parity register, and an XOR with the pre- vious stage. Multiplication uses schoolbook poly- nomial multiplication followed by reduction modulo the HQC primitive polynomial 1 + α2 + α3 + α4 + α8 (Gaborit et al., 2025). We use dynamic multipli- ers rather than single-level constant-coefficient mul- tipliers because the active coefficient set changes at runtime. 

### PDF 第 3 页

The RM encoder implements RM(1,7) as a single- cycle combinational mask-and-XOR network. It computes all 128 output bits for one RS byte in paral- lel, then writes the codeword to an asymmetric dual- port RAM with a 128-bit write port and a 32-bit read port. The output controller implements the HQC du- plication factor by re-reading each stored codeword 

### PDF 第 3 页

f times rather than storing multiple copies. Thus the RM memory footprint is independent of f, while the output stream remains compatible with a 32-bit AXI4-Stream interface. Our stored generator-row basis matches the HQC reference implementation (Gaborit et al., 2025). In particular, rows G\[5\] and G\[6\] store complemented evaluation vectors, so the final mask uses b5⊕b6⊕b7: 

### PDF 第 3 页

Expanding xi = 1 ⊕xi shows that the extra b5 and b6 constant terms cancel, producing the standard RM(1,7) codeword. 

### PDF 第 3 页

Relative to the LTE encoder (Tu et al., 2024), the pro- posed design removes the RS-to-RM shift register and makes security-level selection a runtime configuration rather than a synthesis-time choice. Relative to the encoder component in (Antognazza et al., 2024), it uses full-width 128-bit RM generation rather than 32- bit-at-a-time RM processing. The tradeoff is a uni- fied RS datapath sized for HQC-256, which increases LUT use at the lower levels but avoids three separate encoder instances. 

### PDF 第 3 页

For a fixed public security level, the encoder control flow is independent of the message: the RS stage al- ways takes n1 + 1 cycles and the RM stage performs one combinational encoding per byte. The total time differs across HQC-128/192/256 because the selected security level changes public parameters, not because of secret data. This addresses timing leakage, but not physical leakage. Recent work shows that HQC RM encoding can leak through power side channels (Jeon et al., 2026); adding masking to the RM and RS data- paths is therefore left as future work. 

### PDF 第 3 页

3.6 Latency Analysis 

### PDF 第 3 页

The RS-stage latency determines when the last sym- bol is delivered to the RM stage: LRS = n1 +1 clock cycles (3) 

### PDF 第 4 页

Figure 2: Reed-Solomon encoder architecture with a 58-stage LFSR and runtime-selectable GF(28) generator coefficients. 

### PDF 第 4 页

Figure 3: Reed-Muller encoder architecture with single- cycle 128-bit encoding and asymmetric RAM-based output serialization. 

### PDF 第 4 页

This consists of k message cycles, one final LFSR- update cycle, and n1 −k parity cycles. The end-to- end wall-clock time also includes the 32-bit output readout of the duplicated RM codewords: 

### PDF 第 4 页

Twall = (n1 +1)+4fn1 +1 clock cycles (4) 

### PDF 第 4 页

The latency metric in Table 4 is the RS-stage latency, since it captures the datapath effect of direct RS-to- RM coupling. LTE first completes k RS cycles and then loads the codeword through an intermediate shift register, giving k + n1 RS-stage cycles; our direct in- terface removes that loading phase. The wall-clock 

### PDF 第 4 页

Table 3: Measured End-to-End Encoding Throughput at 250 MHz. 

### PDF 第 4 页

Level Twall (cyc) Time (µs) Throughput (Mbit/s) HQC-128 600 2.40 7,360 HQC-192 1,178 4.71 7,604 HQC-256 1,892 7.57 7,610 

### PDF 第 4 页

time in Table 3 is dominated by RM readout, so ef- fective throughput approaches 32Fmax for all levels. The distinction between RS-stage latency and wall-clock throughput is important for interpreting the results. RS-stage latency is the metric that re- flects the architecture of the encoder datapath and de- termines when an upstream KEM controller can treat the RS/RM computation as complete. Wall-clock throughput, in contrast, is constrained mainly by the 32-bit output interface and multiplicity re-reading. The LUT-ADP improvements in Section 4 are there- fore driven primarily by the reduced RS-stage latency rather than by a wider external output stream. 

### PDF 第 4 页

This section compares the proposed encoder with the LTE standalone encoder (Tu et al., 2024) and the encoder component of the full HQC implementation in (Antognazza et al., 2024), whose component-level breakdown is reported in Table IV of that work. 

### PDF 第 4 页

The architecture was implemented in SystemVer- ilog and evaluated with Xilinx Vivado 2024.1 tar- geting an Artix-7 xc7a200tfbg484-3 FPGA. Latency and throughput were confirmed by repeated top-level XSIM runs. To align with prior encoder papers, Ta- 

### PDF 第 4 页

SECRYPT 2026 - 23rd International Conference on Security and Cryptography 

### PDF 第 5 页

Table 4: Post-Synthesis Comparison of RS-Stage Latency, Resource Utilization, and LUT-ADP across HQC Security Levels. 

### PDF 第 5 页

ble 4 and Table 5 report clean post-synthesis figures; the constrained post-route implementation closes tim- ing at 250 MHz. Functional correctness was verified against the of- ficial HQC reference C implementation using NIST KAT vectors for all three security levels, an inde- pendently written Python model following the HQC specification (Gaborit et al., 2025), and directed all- zero/all-one corner cases. Post-route power was also estimated at 250 MHz. Vivado reported 0.274 W total on-chip power, includ- ing 0.142 W dynamic power and 0.131 W device static power. Because this estimate used vectorless activity propagation and Vivado reported low overall confidence, we treat it only as indicative and do not use it for cross-work comparison. For fair comparison, we report LUT Area-Delay Product (LUT-ADP). All compared designs use 2 BRAMs for codeword buffering, so a BRAM-to-LUT conversion would add the same memory term to ev- ery row. The compared 7-series designs are also LUT- limited rather than flip-flop-limited: 

### PDF 第 5 页

Fmax (MHz) (5) 

### PDF 第 5 页

4.2 Results and Comparison 

### PDF 第 5 页

Table 4 compares RS-stage latency, resource utiliza- tion, and LUT-ADP. The “This Work” rows use one unified post-synthesis encoder instance: 951 LUTs, 664 flip-flops, 2 BRAMs, and 249 MHz estimated maximum frequency. The final constrained imple- mentation closes at 250 MHz after place and route; the critical path traverses the RS feedback multiplexer network. The coefficient ROM occupies distributed LUT memory, while both BRAMs are used by the RM output buffer. 

### PDF 第 5 页

LTE is a single-level design, so each LTE row repre- sents a different synthesized instance, while all “This Work” rows use the same hardware. The unified data- path is larger than LTE at HQC-128 and HQC-192 be- cause it is sized for HQC-256, but the lower RS-stage latency gives comparable LUT-ADP at HQC-128 and 1.42×/1.65× improvement at HQC-192/HQC-256. For a system requiring all three levels, three LTE in- stances would require 2,791 LUTs, 2,791 FFs, and 6 BRAMs, versus 951 LUTs, 664 FFs, and 2 BRAMs for the unified encoder. 

### PDF 第 5 页

Against the single-level encoder components reported by Antognazza et al. (Antognazza et al., 2024), our LUT-ADP improves by 1.17×, 1.93×, and 2.55× for HQC-128/192/256, respectively. These gains are primarily latency-driven: that design reaches higher frequency, but its 32-bit-at-a-time RM processing in- creases the RS-RM encoder latency. 

### PDF 第 5 页

Beyond area, runtime selectability lets a protocol or SoC controller change the HQC level through a 2- bit configuration signal without FPGA re-synthesis, while keeping one fixed encoder IP interface for sys- tem integration. 

### PDF 第 5 页

Table 5 shows the post-synthesis hierarchical resource utilization, consistent with the totals reported in Ta- ble 4. The RS encoder dominates the logic footprint, consuming 96.3% of the total LUTs and 76.7% of the flip-flops, which is expected given its 58 parallel 

### PDF 第 6 页

Module LUT FF BRAM RS Encoder 916 509 0 RM Encoder (incl. buffer) 35 155 2 Asymmetric RAM (included above) 2 0 2 Total (hqc encoder top) 951 664 2 

### PDF 第 6 页

GF(28) multipliers and parity register chain. The RM encoder remains compact (35 LUTs, 155 FFs, includ- ing the output buffer control), confirming that single- cycle 128-bit encoding is achievable with minimal combinational logic. The two Block RAMs reside en- tirely within the RM encoder’s asymmetric dual-port output buffer. 

### PDF 第 6 页

The main limitation is the cost of sizing the datap- ath for HQC-256. The unified encoder uses more LUTs than LTE at HQC-128 and HQC-192, and its 249 MHz post-synthesis frequency is lower than the 374–394 MHz reported for (Antognazza et al., 2024) because of the longer feedback-multiplexer path. This tradeoff is unfavorable if a device will only ever sup- port one level, but beneficial when one reusable en- coder must support all three HQC parameter sets. We also report FPGA-only results; ASIC area and mea- sured power characterization remain outside the scope of this encoder-focused study. The same observation motivates a complementary design direction: an ultra-compact fixed-level HQC- 128 encoder for IoT-class deployments where area is the dominant constraint and the security parameter is fixed at deployment. Such a design would intention- ally trade runtime security-level agility for a lower LUT and memory footprint. 

### PDF 第 6 页

This paper presented a security-level-selectable stan- dalone hardware encoder for HQC, supporting all three NIST parameter sets through a unified RS/RM datapath with runtime configuration. The main architectural result is that this selectabil- ity incurs minimal overhead and achieves a core RS- stage latency of n1 +1 clock cycles, the lowest among the compared standalone implementations. For stage-aligned post-synthesis comparison on a Xilinx Artix-7 FPGA, the best standalone result uses 951 LUTs, 664 flip-flops, 2 Block RAMs, and an es- timated maximum frequency of 249 MHz; the con- strained implementation closes timing at 250 MHz af- ter place and route. The design achieves LUT-ADP 

### PDF 第 6 页

comparable to the best prior standalone encoder (Tu et al., 2024) at HQC-128 and up to 1.65× better at HQC-256, with improvements of 1.17–2.55× over the single-level encoder components reported in (An- tognazza et al., 2024). Because the generator polynomial coefficients and counter widths are stored in ROM and parameterized by the configuration signal, the design can accom- modate future parameter updates (e.g., from the fi- nal FIPS 207 standard (National Institute of Standards and Technology, 2025)) by updating the coefficient ROM contents and counter bounds without modify- ing the datapath logic. Future work will extend the encoder into a com- plete HQC-KEM accelerator with runtime security- level selection and investigate the HQC decoder, with the longer-term goal of a fully security-level- selectable HQC codec. A second direction is the fixed-level HQC-128 encoder discussed above, target- ing IoT deployments where minimum area is more important than post-deployment parameter agility. 

### PDF 第 6 页

This work has received partial funding from the European Union’s Horizon Europe research and innovation programme under grant agree- ment No. 101308630 (project QUASAR – Post- QUAntum Side-Channel Secure and Fault-Resistant Architectures for RISC-V Platforms), funded un- der the call HORIZON-CL3-2025-02-CS-ECCC (HORIZON-RIA action). 

### PDF 第 6 页

Aguilar-Melchor, C., Deneuville, J.-C., Dion, A., Howe, J., Malmain, R., Migliore, V., Nawan, M., and Nawaz, K. (2023). Towards Automating Cryptographic Hard- ware Implementations: A Case Study of HQC. In Code-Based Cryptography – CBCrypto 2022, volume 13839 of Lecture Notes in Computer Science, pages 62–76. Springer. Antognazza, F., Barenghi, A., and Pelosi, G. (2025). An efficient and unified RTL accelerator design for HQC- 128, HQC-192, and HQC-256. IEEE Transactions on Computers, 74(7):2306–2320. Antognazza, F., Barenghi, A., Pelosi, G., and Susella, R. (2024). A high efficiency hardware design for the post-quantum KEM HQC. In 2024 IEEE Interna- tional Symposium on Hardware Oriented Security and Trust (HOST), pages 431–441. Barker, W., Polk, W., and Souppaya, M. (2023). Migra- tion to post-quantum cryptography. Technical Report 

### PDF 第 6 页

SECRYPT 2026 - 23rd International Conference on Security and Cryptography 

### PDF 第 7 页

NIST CSWP 26, National Institute of Standards and Technology. Deshpande, S., Xu, C., Nawan, M., Nawaz, K., and Sze- fer, J. (2024). Fast and Efficient Hardware Implemen- tation of HQC. In Carlet, C., Mandal, K., and Ri- jmen, V., editors, Selected Areas in Cryptography – SAC 2023, volume 14201 of Lecture Notes in Com- puter Science, pages 298–324. Springer. Gaborit, P., Aguilar-Melchor, C., Aragon, N., Bettaieb, S., Bidoux, L., Blazy, O., Deneuville, J.-C., Persichetti, E., Z´emor, G., Bos, J., Dion, A., Lacan, J., Robert, J.-M., V´eron, P., Barreto, P. L., Ghosh, S., Gueron, S., G¨uneysu, T., Misoczki, R., Richter-Brokmann, J., Sendrier, N., Tillich, J.-P., and Vasseur, V. (2025). Hamming Quasi-Cyclic (HQC). Specification, NIST PQC Standardization. He, P., Tu, Y., Bao, T., Koc¸, C¸ . K., and Xie, J. (2024). HSPA: High-throughput sparse polynomial multipli- cation accelerators for code-based post-quantum cryp- tography. ACM Transactions on Embedded Comput- ing Systems, 24(1):1–24. Jeon, J., Kim, D., Lee, S., and Kim, Y.-S. (2026). Reed- Muller Encoding Leakage Enables Single-Trace Mes- sage Recovery in HQC. Cryptology ePrint Archive, Paper 2026/071. Li, C., Song, S., Tian, J., Wang, Z., and Koc¸, C¸ . K. (2023). An efficient hardware design for fast implementation of HQC. In 2023 IEEE 36th International System-on- Chip Conference (SOCC), pages 1–6. Lin, S. and Costello, Jr., D. J. (2004). Error Control Cod- ing: Fundamentals and Applications. Computer ap- plications in electrical engineering series. Pearson- Prentice Hall. McEliece, R. J. (1978). A Public-Key Cryptosystem Based on Algebraic Coding Theory. DSN Progress Report 42-44, Jet Propulsion Laboratory. Deep Space Net- work Progress Report. National Institute of Standards and Technology (2016). Submission requirements and evaluation criteria for the post-quantum cryptography standardization pro- cess. National Institute of Standards and Technology (2025). FIPS 207: HQC-KEM (Initial Public Draft). Federal Information Processing Standard (Draft). Initial pub- lic draft released 2025. Niederreiter, H. (1986). Knapsack-type cryptosystems and algebraic coding theory. Problems of Control and In- formation Theory, 15(2):159–166. Ras, A., Loiseau, A., Carmona, M., Ponti´e, S., Renault, G., Smith, B., and Valea, E. (2025). PHOENIX: Crypto-Agile Hardware Sharing for ML-KEM and HQC. Cryptology ePrint Archive, Paper 2025/601. Sch¨offel, M., Feldmann, J., and Wehn, N. (2022). Code- based Cryptography in IoT: A HW/SW Co-Design of HQC. In 2022 IEEE 8th World Forum on Internet of Things (WF-IoT), pages 1–6, Yokohama, Japan. Shor, P. W. (1994). Algorithms for quantum computation: Discrete logarithms and factoring. In Proceedings 35th Annual Symposium on Foundations of Computer Science, pages 124–134. IEEE. 

### PDF 第 7 页

Tu, Y., He, P., Chang, C.-H., and Xie, J. (2024). LTE: Lightweight and time-efficient hardware encoder for post-quantum scheme HQC. IEEE Computer Archi- tecture Letters, 23(2):187–190. 

