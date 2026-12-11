# A High Speed KECCAK Coprocessor for Partitioned NSP Architecture on FPGA Platform

[PDF](../../../references/HASH/R009-2017.pdf) · SHA-256 d4a73b40008eb625b9aa64930dec73e74436b805d8a2b1118b9465ba0e8844de

共 3 个表格区域、42 行、241 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R009-P009-T01 · PDF 第 9 页 · Table 1

Table 1. DMA addresses & control signals

[原表](R009-P009-T01.png) · 提取方式 pdf_text

| 行号 | Master Key Generation, Table 1. Proc name DMA DMA TxAddr RxAddr | Encryption and DMA addresses & MUX en MUX | Hash. control hash RSA | signals en SHA | en AES | en | MKM | w¯r:ad(1:0) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R009-P009-T01-R001 | Pre master key × Pre master | 1 0 | 1 | 0 | 0 | × | × | × |
| R009-P009-T01-R002 | Master key gen Pre master × | × 1 | 1 | 0 | 0 | 1 | 0 | 0 |
| R009-P009-T01-R003 | (cl wr mac key, Pre master × | × 1 | 1 | 0 | 0 | 1 | 0 | 1 |
| R009-P009-T01-R004 | ser wr mac key, Pre master × | × 1 | 1 | 0 | 0 | 1 | 1 | 0 |
| R009-P009-T01-R005 | cl wr key Pre master × | × 1 | 1 | 0 | 0 | 1 | 1 | 1 |
| R009-P009-T01-R006 | Encryption Plain text Cipher | text 0 0 | 0 | 0 | 1 | 0 | 0 | 0 |
| R009-P009-T01-R007 | Hash Plain text Hash text | 0 0 | 1 | 0 | 0 | 0 | 1 | 0 |

## R009-P009-T02 · PDF 第 9 页 · Table 1

Table 1. DMA addresses & control signals

[原表](R009-P009-T02.png) · 提取方式 pdf_text

| 行号 | TxAddr RxAddr | 列2 | 列3 | 列4 | 列5 | 列6 | 列7 | w¯r:ad(1:0) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R009-P009-T02-R001 | × Pre master 1 | 0 | 1 | 0 | 0 | × | × | × |
| R009-P009-T02-R002 | Pre master × × | 1 | 1 | 0 | 0 | 1 | 0 | 0 |
| R009-P009-T02-R003 | Pre master × × | 1 | 1 | 0 | 0 | 1 | 0 | 1 |
| R009-P009-T02-R004 | Pre master × × | 1 | 1 | 0 | 0 | 1 | 1 | 0 |

## R009-P010-T01 · PDF 第 10 页 · Table 2

Table 2. Comparison table

[原表](R009-P010-T01.png) · 提取方式 pdf_text

| 行号 | Paul and S. K. Name | Shukla Table 2. Throughput Gbps | Comparison Platform | table # clock | Clock MHz | # Slices |
| --- | --- | --- | --- | --- | --- | --- |
| R009-P010-T01-R001 | Proposed Folded | 16.492 | Artix 7 | 24 | 390.53 | 4188 |
| R009-P010-T01-R002 | Proposed LU2 | 19.99 | Artix 7 | 12 | 234.97 | 7139 |
| R009-P010-T01-R003 | Proposed PPL2LU2 | 39.98 | Artix 7 | 6 | 234.97 | 8459 |
| R009-P010-T01-R004 | \[1\] | 5.70 | Virtex 5 | 25 | 258 | 2573 |
| R009-P010-T01-R005 | DSP V1 \[1\] | 1.16 | Virtex 5 | 25 | 58 | 3176 |
| R009-P010-T01-R006 | DSP V2 \[1\] | 0.43 | Virtex 5 | 384 | 334 | 3009 |
| R009-P010-T01-R007 | Pipelined \[1\] | 3.12 | Virtex 5 | 49 | 306 | 2326 |
| R009-P010-T01-R008 | Sync \[1\] | 5.56 | Virtex 5 | 25 | 278 | 2517 |
| R009-P010-T01-R009 | \[13\] | 0.07 | Virtex 5 | 5160 | 265 | 444 |
| R009-P010-T01-R010 | \[2\] | 0.08 | Virtex 6 | 2112 | 285 | 188 |
| R009-P010-T01-R011 | \[3\] | 10.25 | Virtex 6 | 24 | 231 | 1043 |
| R009-P010-T01-R012 | \[4\] | 6.07 | Virtex 4 | 25 | 143 | 2024 |
| R009-P010-T01-R013 | \[5\] | 10.54 | Virtex 5 | 20 | 242.77 | 482 |
| R009-P010-T01-R014 | \[7\] 512 | 2.473 | Spartan 3 | 33 | 95.45 | 3362 |
| R009-P010-T01-R015 | \[7\] 512 | 4.795 | Virtex 4 | 33 | 185.05 | 3622 |
| R009-P010-T01-R016 | \[7\] 512 | 3.550 | Virtex 5 | 33 | 137.01 | 1647 |
| R009-P010-T01-R017 | \[7\] 512 | 6.522 | Virtex 6 | 33 | 251.70 | 1181 |
| R009-P010-T01-R018 | \[7\] 512 | 8.023 | Kintex 7 | 33 | 309.69 | 1416 |
| R009-P010-T01-R019 | \[6\] | 9.370 | Virtex 7 | - | 206.70 | 2495 |
| R009-P010-T01-R020 | \[6\] | 0.125 | Virtex 7 | - | 152.23 | 264 |
| R009-P010-T01-R021 | \[8\] DCC | 1.636 | Zed Board | - | 110.74 | 2891 |
| R009-P010-T01-R022 | \[8\] DCCL | 0.25 | Zed Board | - | 104 | 2923 |
| R009-P010-T01-R023 | \[3\] | 13.67 | Virtex 6 | 24 | 301.57 | 915 |
| R009-P010-T01-R024 | \[3\] | 12.49 | Virtex 5 | 24 | 275.56 | 133 |
| R009-P010-T01-R025 | \[9\] | 11.84 | Virtex 6 | - | - | 1165 |
| R009-P010-T01-R026 | \[9\] | 12.77 | Virtex 5 | - | - | 1395 |
| R009-P010-T01-R027 | \[10\] | 0.843 | Virtex 6 | - | 159 | 393 |
| R009-P010-T01-R028 | \[11\] | 0.152 | Virtex 5 | - | 248 | 134 |
| R009-P010-T01-R029 | \[12\] | 27.07 | Virtex 4 | 6 | 282 | 12870 |
| R009-P010-T01-R030 | \[12\] | 34.272 | Virtex 5 | 6 | 357 | 4632 |
| R009-P010-T01-R031 | \[12\] | 37.632 | Virtex 6 | 6 | 392 | 4117 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract. The messages in the latest security protocols such as IPSec, TLS and SSL must be handled by high-speed crypto systems. Cur- rent computationally extensive cryptographic implementations on dif- ferent platforms such as software, Application Speciﬁc Integrated Cir- cuit (ASIC) and Field Programmable Gate Array (FPGA) without ade- quate optimization achieve lesser throughput than should be possible. In the paper we consider a cryptographic hashing algorithm KECCAK and its implementations. To achieve better throughput, the proposed imple- mentations of KECCAK explores FPGA design spaces. In this paper three diﬀerent architectures for KECCAK coprocessor are implemented in Artix-7 (XC7A100T, CSG324) FPGA platform. The Processing Ele- ment (PE) handles all communication interfaces, data paths and control signals hazards of Network Security Processor (NSP). A partitioned area in the system ensures that the processor data path is completely isolated from secret key memory. The memory to KECCAK core communication is done by Direct Memory Access Controller (DMA). The performances of the implemented KECCAK are better in terms of throughput and resource usage than the existing work reported in the literature. 

### PDF 第 1 页

Hash functions are used for data integrity and authentication purposes. As there are various vulnerabilities in widely-used MD-5, SHA-1 and SHA-2 hash algo- rithms, the US NIST had initiated the SHA-3 contest in order to select a suitable replacement. In 2009, KECCAK was selected as the winner of the contest and in august 2015, NIST announced that KECCAK became a new hashing standard. In the coming few years, it is expected that KECCAK will become mandatory cryptographic hash algorithm for all mainstream and future network security protocols along with existing standards such as TLS, SSL, SET, IPSec, and PKI. The tremendous growth of high-speed communication technology demands high throughput crypto hardware. Hence, many initiatives are taken to optimize the throughput of KECCAK crypto core. 

### PDF 第 2 页

508 R. Paul and S. K. Shukla 

### PDF 第 2 页

Article \[1\] proposed a KECCAK hardware in Virtex-5 FPGA device which includes the usage of DSP blocks to minimize the consumption of traditional user logic such as look-up tables (LUTs). Authors claimed that incorporating Xilinx DSP48E block in their pipelined design increased the timing performance of the design but the result shows that they achieved only 5.71 Gbps throughput. The DSP blocks have many functions such as SIMD based multiply-accumulator, multiply-adder, and a one- or n-step counter etc., which makes the DSP48E more expensive than normal LUT based Slices. Hence, the achievement of few Gbps throughput with expensive DSP conﬁgured AND, XOR, MOD, NOT operation in KECCAK algorithm cannot be a good solution. The Virtex-5 and Virtex-6 FPGA-based KECCAK hardware in article \[2\] consumed 88 clock cycle for one KECCAK round. The total 24 rounds required 88 × 24 = 2112 clock cycles. The 5 sequential functions of KECCAK rounds such as θ, ρ, π, χ and ι are very primitive in nature, nevertheless this implementation folded each function and split their logic load into several clock cycles which increase total latency unnecessarily. Articles \[3\] and \[4\] are the 1 clock 1 round folded KECCAK architectures where θ, ρ, π, χ and ι functions are placed into a single clock cycle. Article \[4\] incorporated a 3 stages pipeline concept based on multi-message hashing hardware where new input arrives at every clock cycle. In the 1st pipeline stage θ is computed. The ρ and π step are implemented in the 2nd stage. The ﬁnal stage combines χ and ι steps. At each clock cycle, the result of the cyclic shift operation is stored in a register. Articles \[5\] and \[6\] stated KECCAK might be an alternative of AES for some speciﬁc applications. Article \[5\] implemented KECCAK in Virtex-4 FPGA for securing Precision Time Protocol (PTP) standardized by IEC 61850 family for substation communication network applications. They unroll KECCAK by dif- ferent unrolling factor and attempted to show without compromising with secu- rity and latency, KECCAK may become a substitute of AES-128 for HMAC type applications. Article \[6\] implemented diﬀerent cipher mode KECCAK in Virtex- 7 FPGA Board and showed it is more eﬃcient in terms of resource throughput than AES. Article \[7\] explored the KECCAK implementation in diﬀerent FPGAs of Xil- inx and Altera. They achieved 8.023 Gbps maximum throughput for KECCAK- 256 in Kintex 7 Xilinx board. They claimed loop unrolled technique cannot increase KECCAK throughput, but we ﬁnd that the loop unrolled factor by two can double the throughput of normally folded KECCAK architecture. Article \[8\] implemented hardware/software co-design based KECCAK for HMAC and PRNG security functions in ZYNQ SoC FPGA platform where the capacity parameter of KECCAK is conﬁgurable. Articles \[9\] and \[10\] implemented all candidates of SHA-3 ﬁnalist in Xilinx and Altera FPGA platform and tried to ﬁnd out the most eﬃcient SHA-3 in terms of slices and throughput. \[9\] claimed only three candidates, KECCAK, Luﬀa, and CubeHash, have the better throughput to area ratio than the current standard SHA-256. Of the three algorithms, Keccak and Luﬀa have achieved very 

### PDF 第 3 页

high throughputs, while CubeHash outperformed other candidates in terms of minimal resource usage. Article \[10\] achieved only 0.843 Gbps throughput which implies very less throughput/slice ratio of their architecture. Article \[11\] is a very light weight FPGA implementation using only Shift Register and Lookup Tables. The implementation consumed very fewer silicon spaces but compromises with very less throughput. Article \[12\] implemented fastest KECCAK in FPGA. They changed the num- ber of pipeline stages and studied various circuit issues of FPGA hardware. The presented implementations in three Virtex FPGA families performed better with respect to throughput by 250% than previous publications. The contribution of the paper is stated below 

### PDF 第 3 页

– We implemented 3 architectures of KECCAK in FPGA platform such as (i) Folded (FL), (ii) Loop Unrolled Folded (LU2) and (iii) Pipelined Loop unrolled Folded (PPL2-LU2) architecture. To the best of our knowledge, the PPL2-LU2 achieved the highest throughput in existing literature. – We propose three partitions in NSP architecture such as a processor area, a crypto area and a conﬁdential area. The KECCAK is implemented as a coprocessor placed in the crypto area and the master secret keys are stored in a diﬀerent conﬁdential portion of the FPGA to prevent all software related attacks from processor area. – We propose a complete hardware ﬂow of security protocols where crypto applications are implemented as a coprocessor. The parallel execution of mas- ter Processing Element (PE) and coprocessor along with DMA make the sys- tem more eﬃcient in NSP environment. 

### PDF 第 3 页

The organization of the paper is as follows. In Sect. 2, a details discussion about three KECCAK architecture is presented concerning the parallelism issues of the design. The system architecture and system ﬂow are stated in Sects. 3 and 4, respectively. Implementation of our design and analysis of its results are briefed in Sect. 5. The paper is concluded in Sect. 6. 

### PDF 第 3 页

The implemented KECCAK\[r, c, d\] has bit rate r = 1088, capacity c = 512 and data word size d = 64 \[13\] which iterates 24 rounds to produce 256 bits digest. For each round one Round Count RCi is generated to address a Round Constant RConi. For each round ﬁve consecutive functions such as θ, ρ, π, χ and ι modify a value RIi which comes from 1600 bit state register SRi. The RCi starts from 0 and ends in 23. It is to be noted that the detail algorithmic description of KECCAK is avoided intentionally due to hard page restriction. In our proposal KECCAK architecture is implemented in 3 diﬀerent approaches, (i) Folded (FL), (ii) Loop Unrolled Folded (LU2) and (iii) Pipelined Loop unrolled Folded (PPL2- LU2) architecture. The FL, LU2 and PPL2-LU2 iterate 24 rounds in 24, 12 and 6 clocks respectively. The hardware architectures of KECCAK is described in next two sections. 

### PDF 第 4 页

510 R. Paul and S. K. Shukla 

### PDF 第 4 页

Count Generator. The Count Generator generates round counts RCi from 0 to 23 for Round Constant ROM block. In the folded architecture the RCi of Count Generator is incremented by one in rising edge of each clock. 24 clocks are required for 24 iterations. In the loop unrolled architecture two round counts RCi and RCi+1 count from 0 to 23 for 24 KECCAK rounds in 12 clocks cycles. In the Pipe-lined Loop unrolled architecture two LU2 Count Generators is used to generate 4 RCis. One Count Generator counts 0 to 11, while other one counts 12 to 23 using 6 clocks cycles. Hence, parallel counts of RCi and RCi+1 in 2 LU2 Count Generator complete 24 iterations in 6 clocks. 

### PDF 第 4 页

Round Constant ROM. The round Round Constant ROM intakes round value RCi and produces a 64 bit Round Constant RConi. The map- ping between RCi and RConi is based on computational look up table as stated in KECCAK data sheet \[13\]. One RCi of the folded architecture can address only one RConi in one clock cycle, whereas two round counts RCi and RCi+1 of the Loop Unrolled architecture can address two Round constants RConi and RConi+1 in a single clock. In the Pipe lined architecture, four Round constants RConi, RConi+1, RConi+12 and RConi+13 can be addressed by four round counts RCi, RCi+1, RCi+12 and RCi+13 in a single clock. 

### PDF 第 4 页

Round Map Block. The Round Map Block executes 5 sequential functions θ, ρ, π, χ and ι. The 32 bit width DMA master port S AXIS TDATA sends 34 data word into 1600 bit width State Register SRi. In each round the SRi is updated by 5 consecutive operations θ, ρ, π, χ and ι. After 24 rounds the 256 bit hash value is derived from SRi+23. In the folded architecture only one ROi can be calculated from Rii in single clock whereas for the LU2 architecture two Round Outs ROi and ROi+1 can be generated from initial Round In RIi−1. In the Pipelined architecture two Round Map Blocks are used to generate four Round Outs ROi, ROi+1, ROi+12 and ROi+13. 

### PDF 第 5 页

The internal functions of Round Map Block are θ, ρ, π, χ and ι which are calculated by Eqs. 2 and 3. 

### PDF 第 5 页

Folded architecture requires 24 clock cycles to iterate 24 rounds. The data words in Round State Register SRi is collected from DMA slave port S AXIS TDATA. The hardware architecture of folded design is shown in Fig. 1. 

### PDF 第 5 页

Loop Unrolled Architecture (LU2). In the Loop Unrolled architecture two loops are unrolled to calculate SRi+1 directly from SRi−1. In the previous archi- tecture, one RCi was needed to address one RConi, whereas in Loop Unrolled approach two RCis are required to address a pair of RConis. These two RCis are incremented by two in each clock. In 1st clock RCi and RCi+1 are initialized by 0 and 1 respectively. In 2nd clock RCi becomes 2 and RCi+1 becomes 3, and so on at a 12th clock they both reach to 22 and 23. Hence, for the ith loop RCi+1 can be derived from RCi−1 using Eqs. 4 and 5. 

### PDF 第 6 页

512 R. Paul and S. K. Shukla 

### PDF 第 6 页

As shown in Fig. 2, the RConi and RConi+1 are addressed by RCi and RCi+1 respectively are used in Round Map Block to compute ROi+1 directly from RIi which is stated in Eq. 6. 

### PDF 第 6 页

Inside Round Map Block ρi, χi and ROi are calculated using Eqs. 2 and 3. The ROi+1 is generated using Eqs. 7 and 8 

### PDF 第 6 页

Here it may to be noted that in Loop unrolled architecture we double the logic load of each clock to reduce the required number of clock from 24 to 12, which increases the critical path of the architecture. 

### PDF 第 6 页

round to 11th round in 6 clock cycles and in 2nd pipeline stages another LU2 Round Map Block executes 12th round to 23rd round in the next 6 clock cycles. 

### PDF 第 6 页

1st Pipeline Stage: At the 1st clock of the 1st Pipeline stage RCi and RCi+1 are initialized by 0 and 1 respectively. After passing the 1st 6 clocks in Count Generator RCi and RCi+1 reach to 10 and 11, respectively and LU2 Round Map Block −1 transforms the state of register SR −1 from SRi−1 to SRi+11. Then SR −1 sends his state SRi+11 to SR −2. 

### PDF 第 6 页

2nd Pipeline Stage: For the next 6 clocks 2 operations are executed parallely. In the 7th clock of 1st operation Count Generator re-initializes RCi and RCi+1 

### PDF 第 7 页

to 0 and 1 respectively and starts same counting sequence as stated above. The LU2 Round Map Block−1 grabs a new data word in SR−1 and execute pipeline stage-1. At the 7th clock of 2nd operation RCi+12 and RCi+13 start their count from 12 and 13 respectively. By increasing 1 in both RCi+12 and RCi+13 counts in each clock cycle they reach to 22 and 23 at 12th clock. The state register SR−2 in LU2 Round Map Block−2 simultaneously changes state from SRi+11 to SRi+23 and produces a 256 bit has value at the 23rd clock. The PPL2-LU2 design allows a ﬁrst block at output after 12 clock cycles and it can process a new input block in every six clock cycles. The pictorial presentation of (PPL2-LU2 is shown in Fig. 3. 

### PDF 第 7 页

The processors oﬀer ﬂexibility, but it weakens the implementation level secu- rity of crypto algorithms. In order to avoid side-channel attacks \[14\], the secret keys must be manipulated regularly using a key management protocol. When a processor accesses and manipulates conﬁdential secret keys, the keys comes in processor registers or in the cache memory, which exposed conﬁdential data for software attacks. We propose an NSP architecture which is partitioned \[15\] in 3 diﬀerent areas such as a processor area, a crypto area and a conﬁdential area as shown in Fig. 4. The processor area consists PE, local memory, bus, bus interconnect, DMA, bus streamer between DMA and coprocessor, Data Path Controller (DPC) to set data path connections of coprocessors and other memo- ries. The crypto area consists a Random Number Generator (RNG), Encryption Block, SHA-3 Block and a shared memory shared between PE and coprocessor 

### PDF 第 8 页

514 R. Paul and S. K. Shukla 

### PDF 第 8 页

Let us assume that for an instant, we have a combination of RSA Key Exchange, AES encryption and SHA-3 hash algorithm. A typical security protocol uses several steps for key exchange, encryption and hashing processes. 

### PDF 第 8 页

1. Alice generates a random number named as client hello (32 bytes). 2. Alice sends client hello to Bob. 3. Bob sends his certiﬁcate, public Key and a random number named server hello (32 bytes). 4. Alice generates another random number from RNG block placed in the crypto area. 5. Alice encrypts the random number using Bob’s public key using RSA algo- rithm mounted in encryption block of the crypto area. The encrypted random number named pre master key is sent to Bob. 6. Bob receives pre master key. The KECCAK HMAC algorithm in the crypto area generates a master key (48 bytes) using pre master key, client hello and server hello. Four master keys are generated in this process, such as client write MAC key, server write MAC key, client write key and server write key. Here the MAC keys are for the authentication and integrity, write keys are for the symmetric encryption. Two more keys client write IV and server write IV are only generated for implicit nonce in Authenticated Encryption with Associated Data (AEAD) cipher. 

### PDF 第 9 页

The four master keys are stored in the four consecutive addresses of Master Key Memory (MKM). The MKM is an isolated memory space placed inside the conﬁdential area of NSP. The PE has an access in the address line of MKM but the proposed partitions ensure that no physical data line is established between the processor area and the conﬁdential area, which enforces a prevention from all processor related attacks. DPC is a custom IP connected as slave component of PE through AXI bus. The PE has an access into 8-bit slave register of DPC named as DPC SREG(7:0). The least three signiﬁcant bit of DPC SREG(2:0) are connected with Mas- ter Key Memory (MKM). The MKM(2) is 1 for memory writing opera- tion and 0 for memory reading operation. MKM(1:0) decides the address of four keys such as 00 for client write MAC key, 01 for client write key, 10 for server write MAC key, and 11 for server write key. DPC SREG(3), DPC SREG(4) and DPC SREG(5) are connected to the enable line of RSA block, SHA block and AES block respectively. DPC SREG(6) connected with the selecting input of MUX hash to decide whether the hash value will be stored into master key memory for master key gen process or into shared memory for Hash process. The DPC SREG(7) is connected with the selecting input of MUX en to decide whether data input of encryption block comes from RNG block for pre masterkey gen process or from shared memory for encryption process. In Table 1 the DMA addresses and the value of DPC SREG(7:0) are shown for 4 diﬀerent operations such as Pre master key Generation, Master Key Generation, Encryption and Hash. 

### PDF 第 9 页

5 Implementation and Results 

### PDF 第 9 页

The proposed KECCEAK architectures are implemented in Artix-7 (XC7A100T, CSG324) FPGA platform using Vivado 2015.2 design Suite. The folded archi- tecture achieves 16.49 Gbps throughput which becomes almost double for LU2 architecture. The Folded and LU2 KECCAK achieves better throughput than \[1–11,13\]. Table 2 shows, the two stages pipeline adopted in PP2-LU2 archi- tecture achieved better throughput than fastest KECCAK till date proposed in 

### PDF 第 10 页

516 R. Paul and S. K. Shukla 

### PDF 第 10 页

DSP V1 \[1\] 1.16 Virtex 5 25 58 3176 

### PDF 第 10 页

DSP V2 \[1\] 0.43 Virtex 5 384 334 3009 

### PDF 第 10 页

article \[12\]. The timing diagram for KECCAK core is shown in Fig. 5 where DMA sends 34 word through S AXIS TDATA keeping the S AXIS TV ALID high for 34 clock. The S AXIS TLAST indicates 34th word and starts KECCAK core. The Folded KECCAK takes 24 clock cycles and produces 256 bit hash data which passed to DMA while master port M AXIS TV ALID keeps high. As shown in Fig. 5, the whole computation process are divided into 3 ﬁnite states. Memory reading by DMA takes 34 clocks, hashing process takes 24 clock cycles and memory writing takes 8 clock cycles. The timing diagram of LU2 and PP2- LU2 is selfsame with Fig. 5, except the hashing time. LU2 and PP2-LU2 consume 12 and 6 clock cycles respectively. The power consumption of Folded, LU2 and PPL2-LU2 architecture are 166.959 w, 701.979 w and 1754.825 w respectively. 

### PDF 第 11 页

This paper proposes 3 high-speed architectures for KECCAK hash algorithm. The loop unrolled and pipelined approaches create a major acceleration in PPL2- LU2 architecture. The high-speed KECCAK ﬁnds applications mainly in NSP based platform. The security protocol running in proposed partitioned NSP uses KECCAK for hashing and master Key generation purposes. The isolated key memory prevents leakage of key information. DMA provides a smart data trans- fer between main memory to crypto coprocessor keeping the processor free for control signal generation, data interface hazards, and data path setup tasks. 

### PDF 第 11 页

1. Provelengios, G., Kitsos, P., Sklavos, N., Koulamas, C.: FPGA-based design approaches of keccak hash function. In: 2012 15th Euromicro Conference on Digital System Design, pp. 648–653, September 2012 2. Kerckhof, S., Durvaux, F., Veyrat-Charvillon, N., Regazzoni, F., de Dormale, G.M., Standaert, F.-X.: Compact FPGA implementations of the ﬁve SHA-3 ﬁnalists. In: Prouﬀ, E. (ed.) CARDIS 2011. LNCS, vol. 7079, pp. 217–233. Springer, Heidelberg (2011). https://doi.org/10.1007/978-3-642-27257-8 14 3. Latif, K., Rao, M.M., Mahboob, A., Aziz, A.: Novel arithmetic architecture for high performance implementation of SHA-3 ﬁnalist keccak on FPGA platforms. In: Choy, O.C.S., Cheung, R.C.C., Athanas, P., Sano, K. (eds.) ARC 2012. LNCS, vol. 7199, pp. 372–378. Springer, Heidelberg (2012). https://doi.org/10.1007/978- 3-642-28365-9 34 4. Akin, A., Aysu, A., Ulusel, O.C., Sava¸s, E.: Eﬃcient hardware implementations of high throughput sha-3 candidates keccak, luﬀa and blue midnight wish for single- and multi-message hashing. In: Proceedings of the 3rd International Conference on Security of Information and Networks, SIN 2010, pp. 168–177. ACM, New York (2010) 5. Moreira, N., Astarloa, A., Kretzschmar, U., L´azaro, J., Molina, E.: Securing IEEE 1588 messages with message authentication codes based on the keccak crypto- graphic algorithm implemented in FPGAs. In: 2014 IEEE 23rd International Sym- posium on Industrial Electronics (ISIE), pp. 1899–1904, June 2014 

### PDF 第 12 页

518 R. Paul and S. K. Shukla 

### PDF 第 12 页

6. Yalla, P., Homsirikamol, E., Kaps, J.P.: Comparison of multi-purpose cores of kec- cak and AES. In: 2015 Design, Automation Test in Europe Conference Exhibition (DATE), pp. 585–588, March 2015 7. Honda, T., Guntur, H., Satoh, A.: FPGA implementation of new standard hash function keccak. In: 2014 IEEE 3rd Global Conference on Consumer Electronics (GCCE), pp. 275–279, October 2014 8. Ahmed, K.E., Farag, M.M.: Hardware/software co-design of a dynamically con- ﬁgurable sha-3 system-on-chip (soc). In: 2015 IEEE International Conference on Electronics, Circuits, and Systems (ICECS), pp. 617–620, December 2015 9. Gaj, K., Homsirikamol, E., Rogawski, M., Shahid, R., Sharif, M.U.: Comprehensive evaluation of high-speed and medium-speed implementations of ﬁve SHA-3 ﬁnalists using xilinx and altera FPGAs. IACR Cryptology ePrint Archive 2012, p. 368 (2012) 10. Jungk, B., Apfelbeck, J.: Area-eﬃcient FPGA implementations of the sha-3 ﬁnal- ists. In: 2011 International Conference on Reconﬁgurable Computing and FPGAs, pp. 235–241, November 2011 11. Winderickx, J., Daemen, J., Mentens, N.: Exploring the use of shift register lookup tables for keccak implementations on xilinx FPGAs. In: 2016 26th International Conference on Field Programmable Logic and Applications (FPL), pp. 1–4, August 2016 12. Michail, H.E., Ioannou, L., Voyiatzis, A.G.: Pipelined sha-3 implementations on FPGA: architecture and performance analysis. In: Proceedings of the Second Work- shop on Cryptography and Security in Computing Systems, CS2 2015, pp. 13:13– 13:18. ACM, New York (2015) 13. Peeters, M., Bertoni, G., Daemen, J., Van Assche, G.: Keccak sponge function family main document, April 2009. http://keccak.noekeon.org 14. Standaert, F.-X., van Oldeneel tot Oldenzeel, L., Samyde, D., Quisquater, J.-J.: Power analysis of FPGAs: how practical is the attack? In: Y. K. Cheung, P., Constantinides, G.A. (eds.) FPL 2003. LNCS, vol. 2778, pp. 701–710. Springer, Heidelberg (2003). https://doi.org/10.1007/978-3-540-45234-8 68 15. Gaspar, L., Fischer, V., Bossuet, L., Fouquet, R.: Secure extension of FPGA general purpose processors for symmetric key cryptography with partial reconﬁguration capabilities. ACM Trans. Reconﬁgurable Technol. Syst. 5(3), 16:1–16:13 (2012) 

