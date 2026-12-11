# Novel Arithmetic Architecture for High Performance Implementation of SHA-3 Finalist Keccak on FPGA Platforms

[PDF](../../../references/HASH/R001-2012.pdf) · SHA-256 3c1d54af5eb97808ce2e3c8dfcf272653eeb27d53fd4950ad627d47eb3f16306

共 2 个表格区域、6 行、12 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R001-P005-T01 · PDF 第 5 页 · Table 1

Table 1. Results for Keccak. ܨ௠௔௫ in MHz, ܣݎ݁ܽ in Slices, ܶܲ in Gb/s and ܶܲܣ in Mbps/Slice.

[原表](R001-P005-T01.png) · 提取方式 pdf_text

| 行号 | single Table Device | 1. | message Results ࡺࢉ࢒࢑ | block. for Keccak. ࡮࢒࢕ࢉ࢑ ࡿ࢏ࢠࢋ | ܨ ௠௔௫ ࡲ࢓ࢇ࢞ | in MHz, Keccak-256 ࡭࢘ࢋࢇ | ܣݎ݁ܽ ࢀࡼ | in Slices, ࢀࡼ࡭ | ܶܲ in ࡮࢒࢕ࢉ࢑ ࡿ࢏ࢠࢋ | Gb/s and ࡲ࢓ࢇ࢞ | ܶܲܣ Keccak-512 ࡭࢘ࢋࢇ | in ࢀࡼ | Mbps/Slice. ࢀࡼ࡭ |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R001-P005-T01-R001 | Virtex | 6 | 24 | 1088 | 301.57 | 915 | 13.67 | 14.94 | 576 | 291.21 | 1015 | 6.99 | 6.89 |

## R001-P005-T02 · PDF 第 5 页 · Table 2

Table 2. Comparison of Keccak Implementations. ܨ௠௔௫ in MHz, ܣݎ݁ܽ in Slices, ܶܲ in Gbps

[原表](R001-P005-T02.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R001-P005-T02-R001 | Table 2. Comparison of Keccak Implementations. Fmax in MI |
| R001-P005-T02-R002 | and TPA in Mbps/Slice |
| R001-P005-T02-R003 | Keccak-256 |
| R001-P005-T02-R004 | Author(s) Device |
| R001-P005-T02-R005 | AreaTP TPA |

## 正文指标与公式原文

### PDF 第 1 页

National University of Sciences and Technology (NUST) H-12 Islamabad, Pakistan  {kashif,mrao,athar}@pnec.edu.pk, arshad@nust.edu.pk  

### PDF 第 1 页

Abstract. We propose high speed architecture for Keccak using Look-Up Table  (LUT) resources on FPGAs, to minimize area of Keccak data path and to  reduce critical path lengths. This approach allows us to design Keccak data path  with minimum resources and higher clock frequencies. We show our results in  the form of chip area consumption, throughput and throughput per area. At this  time, the design presented in this work is the highest in terms of throughput for  any of SHA-3 candidates, achieving a figure of 13.67Gbps for Keccak-256 on  Virtex 6. This can enable line rate operation for hashing on 10Gbps network  interfaces.  

### PDF 第 1 页

Cryptographic hash algorithms are used in digital signatures, message authentication  codes (MACs) and many other information security applications. Vulnerabilities  found in a number of hash functions in recent years, including SHA-0, SHA-1, SHA- 2, RIPEMD and MD5 led to the rendering of long-term security of these algorithms  suspect \[1-3\]. To ensure the long-term robustness of applications that use hash  functions National Institute of Standards and Technology (NIST) has announced a  public competition in the Federal Register Notice published on November 2, 2007 \[4\]  to develop a new cryptographic Hash algorithm called SHA-3. This competition is  now in the final round with 5 candidates. Five short listed candidates are BLAKE,  Grøstl, JH, Keccak and Skein. The tentative time-frame for the end of this  competition and selection of official SHA-3 is in 4th quarter of 2012 \[5\].   This paper describes high throughput efficient hardware implementation of Keccak.  The remainder of this paper is organized as follows. Section 2 gives brief description  of Keccak. In section 3 we present the efficient hardware implementation of   Keccak, elaborating our novel architectural approach using LUT resources. In section 4  we give the results of our work and compare it with the other reported efficient  implementations of Keccak in section 5. Finally, we provide some conclusions in  Section 6.  

### PDF 第 2 页

Keccak is a family of sponge functions with members Keccak \[r, c\] characterized by  two parameters, bitrate r and capacity c. The sum r + c determine the width of the  Keccak-f permutation used in the sponge construction and is restricted to values in  {25, 50, 100, 200, 400, 800, 1600} \[6\]. For SHA-3 proposal Keccak team proposed  the Keccak \[1600\] with different r and c values for each desired length of hash output  \[6\]. The 1600-bit state of Keccak \[1600\] consists of 5x5 matrix of 64-bit words. Each  compression step of Keccak consists of 24 rounds. Let us denote the state matrix  with ܣ. Each round then consists of following five steps:  

### PDF 第 2 页

In above listed equations all operations within indices are done modulo 5. ܣ denotes  the complete permutation state array and ܣሾݔ, ݕሿ denotes a particular 64-bit word in  that state. ܤሾݔ, ݕሿ, ܥሾݔሿ and ܦሾݔሿ are intermediate variables. The symbol ⊕ denotes  the bitwise XOR, ܱܰܶ the bitwise complement and ܣܰܦ the bitwise AND  operation. Finally, ܴܱܶሺܹ, ݎሻ denotes the bitwise cyclic shift operation, moving the  bit at position ݅ into position ݅ ൅ ݎ (modulo 64). The constants ݎሾݔ, ݕሿ and ܴܥ are  cyclic shift offset and round constant respectively, and are defined in \[6\].   

### PDF 第 2 页

We have implemented the 256-bit and 512-bit variants of Keccak on Xilinx Virtex 5 and  Virtex 6 FPGAs. We have extensively used the Xilinx specific library resources in the  design of Keccak data path. Xilinx LUT primitives are used to implement Keccak single  round. This round then iterative number of times to achieve Keccak compression function.  The use of primitives makes our design much efficient with minimum area, high speed  and high throughput per area as compared to other reported work for Keccak.   

### PDF 第 2 页

The data path implemented for Keccak is shown in Fig. 1. The A_Reg represents the  ܣ matrix register, on which processing of Keccak algorithm takes place. Keccak data  path is fully parameterized, such that the design may be synthesized for any value of r  (bitrate) and c (capacity). For this reason, the width of each net is highlighted as r, c  or r + c in Fig. 1. The length of A_Reg also varies according to r and c and it is  defined as r + c (bits). For Keccak-256, r is specified as 1088-bits and c as 512-bits.  For Keccak-512, r is specified as 576-bits and c as 1024-bits. Accordingly A_Reg     

### PDF 第 3 页

will be of 1600-bits. In beginning of every hash process A_Reg is initialized with all  zeros. First message block is directly copied to A_Reg after concatenating it with c  wide stream of 0’s. The Concat block in Fig. 1 represents the concatenation  operation. Compression function of Keccak consists of five steps. In Fig. 1 each step  is denoted by the symbol as specified in Keccak specifications. These steps are  ߠ, ߩ, ߨ, ߯ and i. We have combined these steps during implementation, wherever  possible. We have implemented ߩ and  ߨ as a single step. The round constants (RC)  are stored in ROM using 24x64 bit single port distributed ROM. Respective round  constant is addressed during each round using round number as ROM address.   

### PDF 第 3 页

Theta (ࣂ) Step: There are three equations in ߠ step. Equation (1) is implemented  using LUT5 primitive for XOR logic as shown in Fig. 2(a). The INIT value in  hexadecimal, shown under attributes in Fig. 2(a), configures the LUT to perform   

### PDF 第 4 页

Fig. 2. LUT primitives from Xilinx Library used to implement Keccak’s round steps  

### PDF 第 4 页

XOR operation at its inputs. The INIT value is derived by laying down the truth table  for all possible combinations of LUT inputs. To XOR 5 64-bit operands of equation  (1), LUT5 primitive is instantiated 64 times. For complete implementation of equation  (1), 5x64 LUT5 are required. We can combine equation (2) with equation (3) as  follows:  

### PDF 第 4 页

For implementation of equation (7), LUT3 primitive is used for XOR logic as shown  in Fig. 2(b). The one bit rotation in last operand of equation (7) is implemented  through rewiring. To implement the complete logic, 25x64 instantiations of LUT3  primitive are required.  

### PDF 第 4 页

Chi (࣑ሻ Step: In ߯ step three logical operations XOR, NOT and AND are used.  These are implemented using LUT3 primitive as shown in Fig. 2(c). In order to  accomplish the ߯ step, LUT3 with ߯ logic is instantiated 25x64 times.  

### PDF 第 4 页

Iota (࢏): The i step involves simple XOR of round constant with least significant 64  bits of A_Reg, i.e. ܣሾ0,0ሿ. It is implemented using LUT2 primitive as shown in Fig.  2(d). LUT2 is instantiated 64 times for i step.    These five steps or a single round of Keccak algorithm are accomplished in one clock  cycle. Therefore 24 clock cycles are required to complete 24 rounds of Keccak  algorithm. After completion of 24 rounds on a message block, resulting r-bits of state  of A_Reg are XORed with next message block and same round sequence is repeated  

### PDF 第 4 页

LUT5 

### PDF 第 4 页

(a) 5-bit XOR used in θ step  (b) 3-bit XOR used in θ step  

### PDF 第 4 页

LUT3 

### PDF 第 4 页

LUT3 

### PDF 第 4 页

(d) 2-bit XOR used in i step  

### PDF 第 4 页

LUT2 

### PDF 第 5 页

The design has been implemented on Xilinx Virtex 5 and Virtex 6. The resulting  clock frequencies and area utilization after place and route are reported. Table 1  shows achieved area consumption (ܣݎ݁ܽ), clock frequency ( ܨ௠௔௫), throughput (ܶܲ)  and throughput per area (ܶܲܣ) for implemented designs. The ܤ݈݋ܿ݇ ܵ݅ݖ݁ is the block  size of message in bits and ܰ௖௟௞ is the number of clock cycles required for hash of a  single message block.  

### PDF 第 5 页

Table 1. Results for Keccak. ܨ௠௔௫ in MHz, ܣݎ݁ܽ in Slices, ܶܲ in Gb/s and ܶܲܣ in Mbps/Slice.  

### PDF 第 5 页

Table 2 shows the comparison of results with previously reported implementations in  terms of throughput, area and throughput per area. E. Homsirikamol et al. \[12\]  discussed and reported their results for various architectures of Keccak using   

### PDF 第 5 页

Table 2. Comparison of Keccak Implementations. ܨ௠௔௫ in MHz, ܣݎ݁ܽ in Slices, ܶܲ in Gbps  and ܶܲܣ in Mbps/Slice  

### PDF 第 6 页

pipelining, folding and loop unrolling approaches. For performance comparison, we  considered the results of architecture based on basic iterative approach. However, our  results in terms of throughput per area are exceeding all of their results. Our results  for Virtex 6 and Virtex 5 are far ahead from all previously reported work in terms of  throughput per area, except for Keccak-512 on Virtex 5. We show best results of our  work in bold font in Table 2.  

### PDF 第 6 页

In this work we have presented high throughput hardware implementation of SHA-3  finalist: Keccak. Look-Up Table (LUT) resources on FPGAs are used to enhance the  hardware performance of Keccak in terms of both speed and area. We reported the  implementation results of Keccak-256 and Keccak-512 on Xilinx Virtex 6 and Virtex 5.  We reported the performance figures of our implementation in terms of area, throughput  and throughput per area and compared it with previously reported implementation  results. Results achieved in this work are exceeding the implementations reported so far.  We compared and contrasted the performance figures of Keccak-256 and Keccak-512  on Virtex 5 and Virtex 6. This work serves as performance investigation of Keccak on  most up-to-date FPGAs. Moreover, our design can be used for latest gigabit wire speed  communication networks such as 10Gbps Ethernet.  

### PDF 第 6 页

1. Xiaoyun Wang, X.L., Feng, D., Yu, H.: Collisions for hash functions MD4, MD5,  HAVAL-128 and RIPEMD. Cryptology ePrint Archive, Report 2004/199, pp. 1–4 (2004),   http://eprint.iacr.org/2004/199  2. Szydlo, M.: SHA-1 collisions can be found in 263 operations. CryptoBytes Technical  Newsletter (2005)  3. Stevens, M.: Fast collision attack on MD5. ePrint-2006-104, pp. 1–13 (2006),   http://eprint.iacr.org/2006/104.pdf  4. Federal Register / Vol. 72, No. 212 / Friday, November 2 (2007), / Notices,   http://csrc.nist.gov/groups/ST/hash/documents/  FR_Notice_Nov07.pdf  5. National Institute of Standards and Technology (NIST): Cryptographic Hash Algorithm  Competition, http://www.nist.gov/itl/csd/ct/  6. Bertoni, G., Daemen, J., Peeters, M., Assche, G.V.: The Keccak SHA-3 Submission  version 3, pp. 1–14 (2011),   http://keccak.noekeon.org/Keccak-submission-3.pdf  7. Strömbergson, J.: Implementation of the Keccak Hash Function in FPGA Devices, pp. 1–4  (2008), http://www.strombergson.com/files/Keccak_in_FPGAs.pdf  8. Baldwin, B., Hanley, N., Hamilton, M., Lu, L., Byrne, A., Neill, M., Marnane, W.P.:  FPGA Implementations of the Round Two SHA-3 Candidates. In: 2nd SHA-3 Candidate  Conference, Santa Barbara, August 23-24, pp. 1–18 (2010)    

### PDF 第 7 页

9. Matsuo, S., Knezevic, M., Schaumont, P., Verbauwhede, I., Satoh, A., Sakiyama, K., Ota,  K.: How Can We Conduct Fair and Consistent Hardware Evaluation for SHA-3  Candidate? In: 2nd SHA-3 Candidate Conference, Santa Barbara, August 23-24, pp. 1–15  (2010)  10. Akin, A., Aysu, A., Ulusel, O.C., Savas, E.: Efficient Hardware Implementations of High  Throughput SHA-3 Candidates Keccak, Luffa and Blue Midnight Wish for Single and  Multi-Message Hashing. In: 2nd SHA-3 Candidate Conference, Santa Barbara, August 23- 24, pp. 1–12 (2010)  11. Gaj, K., Homsirikamol, E., Rogawski, M.: Comprehensive Comparison of Hardware  Performance of Fourteen Round 2 SHA-3 Candidates with 512-bit Outputs Using Field  Programmable Gate Arrays. In: 2nd SHA-3 Candidate Conference, Santa Barbara, August  23-24, pp. 1–14 (2010)  12. Homsirikamol, E., Rogawski, M., Gaj, K.: Comparing Hardware Performance of Round 3  SHA-3 Candidates using Multiple Hardware Architectures in Xilinx and Altera FPGAs. In:  ECRYPT II Hash Workshop 2011, Tallinn, Estonia, May 19-20, pp. 1–15 (2011)  

