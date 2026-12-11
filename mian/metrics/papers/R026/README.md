# Efficient Hardware Architecture for SHA3 Hash Function Implementation in CRYSTALS-Kyber Encryption

[PDF](../../../references/HASH/R026-2025.pdf) · SHA-256 705af66849acf660cd353a4596363b8e74780bf008bba2e25efeb30d55eea794

共 7 个表格区域、43 行、88 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R026-P002-F01 · PDF 第 2 页 · Table I

TABLE I

[原表](R026-P002-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | CONFIGURATION SHA-3 Function H(pk) H(c) | MAPPING OF SHA-3 MODES MODE | AND FUNCTIONS FUNC r | r/64 |
| --- | --- | --- | --- | --- | --- |
| R026-P002-F01-R001 | SHA3 | 256 | 01 | – 1088 | 17 |
| R026-P002-F01-R002 | SHA3 | 512 G(m∥h) | 00 | – 576 | 9 |
| R026-P002-F01-R003 |  | SHAKE-128 XOF | 10 | – 1344 | 21 |
| R026-P002-F01-R004 | SHAKE- | 256 KDF | 11 | 01 1088 | 17 |

## R026-P003-T01 · PDF 第 3 页 · Table II

TABLE II

[原表](R026-P003-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R026-P003-T01-R001 | cessingonebyte. |
| R026-P003-T01-R002 | TABLE IⅡI |
| R026-P003-T01-R003 | RT DESCRIPTION OF THEPROPOSEDSHA-3CORE |
| R026-P003-T01-R004 | Description |
| R026-P003-T01-R005 | Clock |
| R026-P003-T01-R006 | Asynchronous reset |
| R026-P003-T01-R007 | Input data |
| R026-P003-T01-R008 | Input valid |
| R026-P003-T01-R009 | Number of valid bytes in the last input data |
| R026-P003-T01-R010 | Last input |
| R026-P003-T01-R011 | SHA-3 mode |
| R026-P003-T01-R012 | Function mode |
| R026-P003-T01-R013 | CRYSTALS-KYBERk |
| R026-P003-T01-R014 | Buffer is full ornot |
| R026-P003-T01-R015 | Out data |
| R026-P003-T01-R016 | Output valid |
| R026-P003-T01-R017 | When set to 1, the system is ready to receive data |

## R026-P003-F01 · PDF 第 3 页 · Table III

TABLE III

[原表](R026-P003-F01.png) · 提取方式 pdf_text

| 行号 | val bytelen last MODE FUNC K buffer full out data out ready | 3 1 Last 2 2 2 1 Buffer 64 Out 1 Output | Number of valid bytes in the last input data input SHA-3 mode Function mode CRYSTALS-KYBER k is full or not data valid |
| --- | --- | --- | --- |
| R026-P003-F01-R001 | hash ready | 1 When | set to 1, the system is ready to receive data |

## R026-P004-F03 · PDF 第 4 页 · Table VI

TABLE VI

[原表](R026-P004-F03.png) · 提取方式 pdf_text

| 行号 | CRYSTALS-KYBER computation time. HARDWARE References | flow and TABLE COMPARISON OF SHA-3 \[12\] | improve VI SHA-3 CORE core \[10\] | the overall DESIGNS This work |
| --- | --- | --- | --- | --- |
| R026-P004-F03-R001 | Tech(nm) | 65 | 65 | 40 |
| R026-P004-F03-R002 | Freq(MHz) | 312.5 | 400 | 400 |
| R026-P004-F03-R003 | Area(𝛍𝛍𝒎𝒎𝟐𝟐) | 340048 | 130069 | 59167 |
| R026-P004-F03-R004 | Area(GEs) | – | 67.7K | 65.2K |
| R026-P004-F03-R005 | Round | 24 | 24 | 24 |
| R026-P004-F03-R006 | k | 3 | 3 | 2,3,4 |

## R026-P004-F04 · PDF 第 4 页 · Table VII

TABLE VII

[原表](R026-P004-F04.png) · 提取方式 pdf_text

| 行号 | CRYSTALS-KYBER computation time. HARDWARE References | flow and TABLE COMPARISON OF SHA-3 \[12\] | improve VI SHA-3 CORE core \[10\] | the overall DESIGNS This work |
| --- | --- | --- | --- | --- |
| R026-P004-F04-R001 | Tech(nm) | 65 | 65 | 40 |
| R026-P004-F04-R002 | Freq(MHz) | 312.5 | 400 | 400 |
| R026-P004-F04-R003 | Area(𝛍𝛍𝒎𝒎𝟐𝟐) | 340048 | 130069 | 59167 |
| R026-P004-F04-R004 | Area(GEs) | – | 67.7K | 65.2K |
| R026-P004-F04-R005 | Round | 24 | 24 | 24 |
| R026-P004-F04-R006 | k | 3 | 3 | 2,3,4 |

## R026-P004-F01 · PDF 第 4 页 · Table IV

TABLE IV

[原表](R026-P004-F01.png) · 提取方式 pdf_text

| 行号 | in SHA-3. COMPARISON OF References | TABLE REJECTION Rejection Tech(nm) | IV SAMPLING UNIT Sampling (q=3329) Freq(MHz) | IMPLEMENTATIONS Area(GEs) |
| --- | --- | --- | --- | --- |
| R026-P004-F01-R001 | \[11\]* | 28 | 300 | 325K |
| R026-P004-F01-R002 | \[12\] | 65 | 200 | 13K |
| R026-P004-F01-R003 | \[13\] | 65 | 50 | 4.19K |
| R026-P004-F01-R004 | This work | 40 | 400 | 10.4K |

## R026-P004-F02 · PDF 第 4 页 · Table V

TABLE V

[原表](R026-P004-F02.png) · 提取方式 pdf_text

| 行号 | optimization. COMPARISON References | OF KECCAK-f Tech(nm) | TABLE V \[1600\] Keccak-f \[1600\] Freq(MHz) | HARDWARE Area(GEs) | IMPLEMENTATIONS Round |
| --- | --- | --- | --- | --- | --- |
| R026-P004-F02-R001 | \[11\] | 28 | 300 | 26K | 24 |
| R026-P004-F02-R002 | \[12\] | 65 | 200 | 24K | 24 |
| R026-P004-F02-R003 | \[14\] | 40 | 72 | 34.5K | 24 |
| R026-P004-F02-R004 | This work | 40 | 400 | 22.5K | 24 |
| R026-P004-F02-R005 | This work | 40 | 400 | 47K | 12 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—As quantum computing advances rapidly, post-  quantum cryptography (PQC) has gained significant attention.  Among the proposed schemes, the lattice-based CRYSTALS-  KYBER algorithm has been selected by NIST in 2022 as the  standard key encapsulation mechanism scheme. In CRYSTALS-  KYBER, the SHA-3 hash function, particularly the Keccak  permutation core, dominates both computational complexity  and execution time. To improve efficiency, this paper proposes a  SHA-3 hardware architecture customized for CRYSTALS- KYBER, supporting multiple security levels and integrating a  rejection sampling mechanism to meet the functional  requirements of the Scalable Output Function (XOF).  Implemented in Verilog RTL and synthesized using a TSMC 40  nm process technology, the proposed architecture achieves a  frequency of 400 MHz. The experimental results demonstrate  that the design achieves an optimal balance between area and  performance, with a reduced gate equivalent (GE) count  compared to existing works.  

### PDF 第 1 页

In 2012, the National Institute of Standards and  Technology (NIST) began a public evaluation to standardize  post- quantum public-key encryption algorithms. Lattice- based algorithms gradually became the leading candidates due   to  their strong security and performance. In 2022, NIST  selected CRYSTALS-KYBER as the first standardized post- quantum key encapsulation mechanism scheme.  

### PDF 第 1 页

Reference \[1\] describes the architecture of CRYSTALS-  KYBER as part of the third round submission to the NIST  standardization process. CRYSTALS-KYBER supports three  security levels: Kyber-512, Kyber-768, and Kyber-1024. The  primary difference among these levels is the choice of the  parameter k, which directly affects the number of required  polynomial vectors. These security levels are based on the  polynomial ring  𝑅𝑅𝑅𝑅 =  𝑍𝑍𝑍𝑍 \[𝑋𝑋\] / (𝑋𝑋𝑛𝑛+ 1) , where in  CRYSTALS- KYBER, q = 3329 and n =  256.  The  functions   PRF,  XOF, H, G, and KDF used in CRYSTALS-KYBER are  instantiated according to the FIPS-202 \[2\] SHA-3 standard. In  the CRYSTALS-KYBER scheme, Keccak is the most time-  consuming part due to its use of the SHA-3 hash function. To  improve performance, a dedicated SHA-3 hardware design  has been developed for use in the CRYSTALS-KYBER    system.  

### PDF 第 1 页

The primary objective of this work is to design a SHA-3  hardware circuit tailored specifically to the requirements of  CRYSTALS-KYBER, aiming to enhance the computational  efficiency in hardware implementations and address the  

### PDF 第 1 页

CRYSTALS-KYBER on SHA-3 primitives and  implemented support for Kyber-512, Kyber-768, and  Kyber-1024, corresponding to different security  levels.  2. Introduced a rejection sampling technique compliant  

### PDF 第 1 页

Keccak  implementation  to  enhance  circuit  performance.  4. Optimized the circuit area by reducing the round  

### PDF 第 1 页

constant size from 64-bits to 7-bits.  This paper aims to enhance the hardware performance of  CRYSTALS-KYBER by improving the efficiency of SHA- 3, which constitutes a critical component of the system in  terms of execution time and resource  utilization.  

### PDF 第 1 页

Over the years, numerous studies have focused on the  hardware design of the SHA-3 algorithm, aiming to enhance  its throughput and reduce hardware area. For example,  in  \[3\], researchers proposed a high-throughput and low-area  SHA-3 design. In addition, related works such  as \[4\] and \[5\]  concentrate on improving the processing speed of SHA-3  through high-performance pipeline architectures. Studies \[6\]  and \[7\] implemented circuit design architectures for  SHA3-512. Reference \[8\] explored hardware acceleration of  SHA-3 on FPGA platforms and proposed several methods to  enhance the computational efficiency of SHA3-512 in  multimodal biometric authentication applications, including  a Synchronized Padder Block and a pipelined Dual-f  architecture to improve SHA-3 performance on FPGA.  

### PDF 第 1 页

2025 IEEE Asia Pacific Conference on Circuits and Systems (APCCAS) | 979-8-3315-8907-3/25/$31.00 ©2025 IEEE | DOI: 10.1109/APCCAS67402.2025.11377382 

### PDF 第 2 页

mains the development of standalone SHA-3 implementations  aimed at achieving faster computation and higher   efficiency.  

### PDF 第 2 页

Reference \[9\] presents a SHA-3 hardware architecture de-  signed for Kyber-768, where each module employs a finite  state machine with datapath (FSMD) structure. The required  mode information is stored in separate ROMs, and the control  signals are managed by a dedicated controller. Implemented  using Synopsys 65 nm technology, the design achieved a    frequency of 312.5 MHz and an area of 340,048 µ𝑚𝑚2 .   However, this architecture lacks flexibility in its padding  mechanism, making it difficult to adapt to varying input    lengths.  

### PDF 第 2 页

Similarly, \[10\] also presented a SHA-3 hardware design  for Kyber-768, employing a divider-based architecture to  allow the padding mechanism to dynamically accommodate  different input lengths. This design, implemented using  Synopsys 65 nm technology, achieved a frequency of 400  MHz, an area of 130,069 µ𝑚𝑚2, and 67.7 kGE (where GE  represents the size  of a standard NAND gate).  

### PDF 第 2 页

However, neither of these works includes an architecture   for rejection sampling. In the cryptographic operations of  CRYSTALS-KYBER, the sampling mechanism is crucial for  ensuring both security and computational efficiency.  Especially in the computation of the Module-LWE (Learning  With Errors) problem, the quality of random sampling directly  impacts the system’s security and resistance to attacks.  Therefore, our work further integrates Rejection Sampling  into the SHA-3 hardware architecture to enhance the overall  performance  of  CRYSTALS-KYBER  in  hardware   implementations.  

### PDF 第 2 页

SHA-3 is a secure hash algorithm based on the Keccak  algorithm. Keccak utilizes a sponge function. Fig. 1 presents  the structure of the sponge function, which constitutes the   core computational framework in SHA-3. After the input  message is processed with the appropriate suffix and padding,  it undergoes a bitwise XOR operation with the r-bit input  blocks. The result is then concatenated with the c-bit and  passed through the permutation function f. The output is  subsequently truncated to obtain the desired number of bits.    If the required output length is not met, the permutation  function f is reapplied, and the output is truncated again. This  process is repeated until the output length satisfies the specified  requirement.  

### PDF 第 2 页

This section introduces the SHA-3 scheme  proposed  in   this paper, which is specifically  designed  and  constructed  for CRYSTALS-KYBER, as shown in TABLE I. ”FUNC”  represents the functions in CRYSTALS-KYBER that utilize  

### PDF 第 2 页

TABLE I  CONFIGURATION MAPPING OF  SHA-3 MODES AND   FUNCTIONS    

### PDF 第 2 页

The proposed circuit architecture is shown in Fig. 2,  which consists of two main modules: Data Process and SHA- 3 Permutation. TABLE II describes the external input and  output ports of the proposed hardware design. The Data  Process module is responsible for handling the input string.  The input string is provided in 64-bit segments, which are  collected and padded by the Data Process module before  being passed to the SHA-3 Permutation module. The SHA- 3 Permutation module performs the Keccak computation  along with Rejection Sampling on the padded data.  

### PDF 第 2 页

The padding logic fills input messages that do not reach  the full r-bit length to ensure alignment with the SHA-3  specification. The proposed architecture supports dynamic  padding by appending 64-bit segments per cycle until a  complete r-bit block is formed. As shown in Table III, the  val_bytelen signal indicates the number of valid bytes in  the final input data. Fig. 3 illustrates the padding mechanism  

### PDF 第 3 页

Based on the selected pad_mode, each multiplexer  selects the proper padding value and uses   the control signals  pad_head and pad_byte to identify whether the byte  corresponds to the start of the padding or a zero-filled  segment. A logic low indicates the required padding header  specified by SHA-3 (such as 0x06 or 0x1F), while one  indicates an 8-bit zero. Additionally, a final padding bit with  the value one is appended at the end of the message to comply  with the hash or SHAKE block termination rule.  

### PDF 第 3 页

Keccak is the core computation unit of the SHA-3  algorithm. It corresponds to the function f in the sponge  function shown in Fig. 1 and operates on a 1600-bit state. This  state is composed of an r-bit message portion and a c-bit  capacity portion. In SHA-3, the Keccak-f function performs  permutations through five sequential steps: θ, ρ, π, χ, and ι,  repeated over 24 rounds to ensure mixing, diffusion, and   nonlinearity.  

### PDF 第 3 页

To  optimize storage and logic complexity in the Iota step   of SHA-3, the 64-bit round constants (RCs) are compressed  into 7-bit representations by leveraging the observation that  

### PDF 第 3 页

only bit positions 0, 1, 3, 7, 15, 31, and 63 are ever set.  This  approach reduces memory usage and minimizes XOR  operations without affecting functional correctness.  

### PDF 第 3 页

In the CRYSTALS-KYBER encryption scheme, rejection  sampling is employed during the generation of matrix A,  whose elements are uniformly distributed random coefficients  over a finite field. Since the CRYSTALS-KYBER  specification requires that each coefficient be a 12-bit integer  strictly less than where q = 3329, the design extracts 12-bit  segments from the SHAKE128 output and evaluates them  through the lower3329 module. Valid values are retained,  while those that do not satisfy the condition are discarded, and  the system proceeds to evaluate the next candidate.  

### PDF 第 3 页

In conventional designs, if the result obtained from the  hash operation does not fall within the valid range less  than the prime q, the central processor must issue additional  computation requests to the IP and re-execute the hash   function until the returned result satisfies the algorithmic  requirements. This repeated interaction leads to significant  overhead due to frequent interruptions and data transfers. In  our proposed design, such overhead is completely eliminated  by integrating the rejection sampling mechanism directly into  the SHA-3 hardware architecture, thereby enhancing the  overall performance in hardware implementations.  

### PDF 第 4 页

In this section,  we  compare  the  implementation  results   of the proposed design with related works reported in the  open  literature. The proposed architecture is implemented in  Verilog RTL and synthesized using Synopsys Design  Compiler with TSMC 40nm process technology. Due to  differences in technology nodes, design scopes, and  optimization objectives among studies, achieving a fully fair  and representative comparison is inherently challenging. To  provide a meaningful and informative comparison, we  compare the implemented components of the proposed design  with available ASIC synthesis results from the literature. The  comparison covers key metrics such as the rejection sampling  unit, the Keccak-f \[1600\] core, and the overall SHA-3 core    architecture.  

### PDF 第 4 页

As shown in Table IV, the comparison of the proposed  Rejection Sampling module with those reported in previous  works demonstrates that our design achieves a smaller gate  equivalent (GE) count than those presented in \[11\] and \[12\].  Although the area reported in \[13\] is smaller than ours, it  should be noted that the implementation in \[13\] focuses solely  on the comparison logic for values less than q and does not  incorporate the signal control logic related to the Keccak core  in SHA-3.  

### PDF 第 4 页

In the Keccak-f implementation results shown in Table V,  our design achieves the best area and frequency performance  among the listed works. This is primarily due to the adoption  of a 7-bit round constant representation, which effectively  reduces hardware resource usage and leads to area  optimization.  

### PDF 第 4 页

The ASIC implementation results based on the TSMC  40nm process are summarized in Table VI. Compared to \[9\]  and \[10\], our design achieves a smaller gate equivalent (GE)  count.  

### PDF 第 4 页

  Moreover, while the implementations in \[9\] and \[10\]  only support the Kyber-768 security level (parameter k=3),   the proposed design in this work is applicable to Kyber-512,  Kyber-768, and Kyber-1024. In addition, as shown in the  Table VII, we also implemented versions that include  rejection sampling and reduced the number of Keccak-f  rounds reduced from 24 to 12. Although these configurations  result in area increases of 28.53% and 65.6%, respectively,  they significantly enhance the completeness of the  CRYSTALS-KYBER flow and improve the overall  computation time.  

### PDF 第 4 页

SHA-3 core  References  \[12\]  \[10\]  This work  Tech(nm)  65  65  40  Freq(MHz)  312.5  400  400  Area(𝛍𝛍𝒎𝒎𝟐𝟐)  340048  130069  59167  Area(GEs)  –  67.7K  65.2K  Round  24  24  24  Rejection Sampling  X  X  X  k  3  3  2,3,4    

### PDF 第 4 页

Freq(MHz)  500  400  400  400  

### PDF 第 4 页

Area(𝛍𝛍𝒎𝒎𝟐𝟐)  60396  59167  76080  98420  

### PDF 第 4 页

Area(GEs)  66.5K  65.2K  83.8K  108K  

### PDF 第 4 页

This paper presents a high-performance SHA-3  hardware core that supports SHA-3 primitives as well as  Kyber-512, Kyber-768, and Kyber-1024, with integrated  rejection sampling functionality. In future work, we will  implement the   full CRYSTALS-KYBER algorithm and  further optimize the SHA-3 primitives to meet growing  security and efficiency requirements in applications such as  IoT.  

### PDF 第 4 页

This work was supported in part by the Industrial  Technology Research Institute, Taiwan, and in part by the  National Science and Technology Council, Taiwan, under  grant numbers 112-2221-E-033-050-MY3 and 114-2640-E- 008-001.  

### PDF 第 4 页

\[1\] R. Avanzi, J. Bos, L. Ducas, E. Kiltz, T. Lepoint, V.  Lyubashevsky, J. M. Schanck, P. Schwabe, G. Seiler, and D.  

### PDF 第 5 页

Stehlé,  “Algorithm  Speciﬁcations  And  Supporting  Documentation.”  \[2\] M. J. Dworkin, “SHA-3 Standard: Permutation-Based  Hash and Extendable-Output Functions,” National Institute  of Standards and Technology, NIST FIPS 202, Jul. 2015.  \[3\] A. Sideris, T. Sanida, and M. Dasygenis, “Hardware  acceleration design of the SHA-3 for high throughput and low  area on FPGA,” J. Cryptogr. Eng., Aug. 2023.  \[4\] F. Kahri, H. Mestiri, B. Bouallegue, and M. Machhout,  “High Speed FPGA Implementation of Cryptographic  KECCAK Hash Function Crypto-Processor,” J. Circuits Syst.  Comput., vol. 25, no. 04, p. 1650026, Apr. 2016.  \[5\] A. Sideris, T. Sanida, and M. Dasygenis, “A Novel  Hardware Architecture for Enhancing the Keccak Hash  Function in FPGA Devices,” Information, vol. 14, no. 9, p.  475, Aug. 2023.  \[6\] S. E. Moumni, M. Fettach, and A. Tragha, “High  frequency implementation of cryptographic hash function  Keccak-512 on FPGA devices.”  \[7\] A. Arshad, D.-S. Kundi, and A. Aziz, “Compact  implementation of SHA3-512 on FPGA,” in 2014  Conference on Information Assurance and Cyber Security  (CIACS), Rawalpindi, Pakistan, 2014, pp. 29–33.  \[8\] M. M. Sravani and S. A. Durai, “On Efficiency  Enhancement of SHA-3 for FPGA-Based Multimodal  Biometric Authentication,” IEEE Trans. Very Large Scale  Integr. VLSI Syst., vol. 30, no. 4, pp. 488–501, Apr. 2022.  \[9\] A. Dolmeta, M. Martina, and G. Masera, “Hardware  architecture  for  CRYSTALS-Kyber  post-quantum  cryptographic SHA-3 primitives,” in 2023 18th Conference  on Ph.D Research in Microelectronics and Electronics  (PRIME), Valencia, Spain, 2023, pp. 209–212.  \[10\] M. M. Hoang and T. Hoang, “Advancing Cryptographic  Security: A Study on SHA-3 Implementation within  CRYSTAL-KYBER  Key-Encapsulation  Mechanism  Hardware,” in 2024 Tenth International Conference on  Communications and Electronics (ICCE), Danang, Vietnam,  2024, pp. 131–136.  \[11\] G. Xin, J. Han, T. Yin, Y. Zhou, J. Yang, X. Cheng, and  X. Zeng, “VPQC: A Domain-Specific Vector Processor for  Post-Quantum Cryptography Based on RISC-V Architecture,”  IEEE Trans. Circuits Syst. Regul. Pap., vol. 67, no. 8, pp.  2672–2684, Aug. 2020.  \[12\] M. Bisheh-Niasar, R. Azarderakhsh, and M. Mozaffari- Kermani, “Instruction-Set Accelerated Implementation of  CRYSTALS-Kyber,” IEEE Trans. Circuits Syst. Regul. Pap.,  vol. 68, no. 11, pp. 4648–4659, Nov. 2021.  \[13\] Y. Wang, H. Zhang, Y. Zhang, H. Wei, P. Wang, T.  Yuan, and C. Wang, “High-Performance Rejection Sampling  Hardware Circuit Design for Kyber,” in 2023 IEEE 15th  International Conference on ASIC (ASICON), Nanjing,  China, 2023, pp. 1–4.  \[14\] U. Banerjee, T. S. Ukyab, and A. P. Chandrakasan,  “Sapphire:  A  Configurable  Lattice  Crypto-Processor  (Extended Version).”    

