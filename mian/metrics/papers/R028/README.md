# An Efficient Keccak-Based FPGA Architecture for 5G Authentication and Key Agreement Protocol

[PDF](../../../references/HASH/R028-2026.pdf) · SHA-256 fbcf7352fbf7cf1998ce0a354f09d2b4cfa68932a1532b77bbda27ba9f35e1f6

共 7 个表格区域、59 行、42 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R028-P002-T01 · PDF 第 2 页 · Table 1

TABLE 1: 5G AKA Functions

[原表](R028-P002-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R028-P002-T01-R001 | In Table 1, the function parameters implemented by |
| R028-P002-T01-R002 | are presented. |
| R028-P002-T01-R003 | TABLE 1: 5G AKA Functions |
| R028-P002-T01-R004 | MAC ← F1(k, SQN, AMF, RAND ⊕ DHK) |
| R028-P002-T01-R005 | RES ← F2(k, RAND ⊕ DHK) |
| R028-P002-T01-R006 | CK ← F3(k, RAND ⊕ DHK) |
| R028-P002-T01-R007 | IK ← F4(k, RAND ⊕ DHK) |
| R028-P002-T01-R008 | AK ← F5(k, RAND ⊕ DHK) |

## R028-P004-F01 · PDF 第 4 页 · Table 3

TABLE 3: Rotate Values

[原表](R028-P004-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R028-P004-F01-R001 | TABLE 3: Rotate Values |
| R028-P004-F01-R002 | Rotation Bits |
| R028-P004-F01-R003 | R1 64 bits |
| R028-P004-F01-R004 | R2 0 bits |
| R028-P004-F01-R005 | R3 32 bits |
| R028-P004-F01-R006 | R4 64 bits |
| R028-P004-F01-R007 | R5 96 bits |
| R028-P004-F01-R008 | The main components that were implemented and constitute |
| R028-P004-F01-R009 | the core of the system are, the ΚMAC-Keccak, which |

## R028-P004-F02 · PDF 第 4 页 · Table 4

TABLE 4: Mode Select Values

[原表](R028-P004-F02.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R028-P004-F02-R001 | Fig. 9. Structure of OPc Computation. |
| R028-P004-F02-R002 | IV. PROPOSED ARCHITECTURE AND IMPLEMENTATION |
| R028-P004-F02-R003 | From the structural diagrams of the five basic functions, it |
| R028-P004-F02-R004 | was observed that 90 percent of them are identical. Therefore, |
| R028-P004-F02-R005 | it was proposed that the final architecture be unified, and each |
| R028-P004-F02-R006 | function can be selected via Mode Select signals. Thus, the |
| R028-P004-F02-R007 | following diagram of the final architecture and the selection |
| R028-P004-F02-R008 | signals for each function of the system arises. The selection |
| R028-P004-F02-R009 | Signal values are described in Table 4. |
| R028-P004-F02-R010 | TABLE 4: Mode Select Values |
| R028-P004-F02-R011 | Operation Logic Vector Values |
| R028-P004-F02-R012 | F1 100 |
| R028-P004-F02-R013 | F2 000 |
| R028-P004-F02-R014 | F3 001 |
| R028-P004-F02-R015 | F4 010 |
| R028-P004-F02-R016 | F5 011 |
| R028-P004-F02-R017 | The proposed architecture of the Authentication and Key |
| R028-P004-F02-R018 | Agreement architecture is illustrated in Fig. 10. The numbers |

## R028-P004-T01 · PDF 第 4 页 · Table 2

TABLE 2: Constant Values

[原表](R028-P004-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R028-P004-T01-R001 | describes in hex in Table 2 while the rotation values |
| R028-P004-T01-R002 | in Table 3. |
| R028-P004-T01-R003 | TABLE 2: Constant Values |
| R028-P004-T01-R004 | Value |
| R028-P004-T01-R005 | 0x0 |
| R028-P004-T01-R006 | 0x1 |
| R028-P004-T01-R007 | 0x2 |
| R028-P004-T01-R008 | 0x4 |
| R028-P004-T01-R009 | 0x8 |
| R028-P004-T01-R010 | 0xCDC202D5123E20F62B6D676AC72CB318 |

## R028-P007-F01 · PDF 第 7 页 · Table 5

TABLE 5: Hardware Resources Zynq 7020

[原表](R028-P007-F01.png) · 提取方式 pdf_text

| 行号 | TABLE Site Type | 5: Hardware Resources Used | Zynq 7020 Available | Util% |
| --- | --- | --- | --- | --- |
| R028-P007-F01-R001 | LUT | 7806 | 53200 | 14.67 |
| R028-P007-F01-R002 | Slice Registers | 7678 | 106400 | 7.22 |
| R028-P007-F01-R003 | MUXFX | 0 | 50800 | 0 |
| R028-P007-F01-R004 | IO | 512 | 512 | 100 |

## R028-P007-F02 · PDF 第 7 页 · Table 6

TABLE 6: Implementation Comparison

[原表](R028-P007-F02.png) · 提取方式 pdf_text

| 行号 | architecture, those of the | its implementation previous FPGA | results were compared with implementation on the same Zynq- |
| --- | --- | --- | --- |
| R028-P007-F02-R001 | 7020 device | \[9\]. Table 6 | summarizes the resource utilization of |
| R028-P007-F02-R002 | LUT | 25,377 | 7,806 |
| R028-P007-F02-R003 |  | 17,290 | 7,678 |
| R028-P007-F02-R004 | MUXFX | 6,096 | 0 |
| R028-P007-F02-R005 | IO | 512 | 512 Same |

## R028-P007-F03 · PDF 第 7 页 · Table 7

TABLE 7: Timing Report

[原表](R028-P007-F03.png) · 提取方式 pdf_text

| 行号 | proposed throughput. output bits are Function | architecture e.g. the The Zedboard equal to 256 TABLE 7: Time | completion FPGA clock is bits. Timing Report # Clocks | time, and the output 100 MHz and the Throughput (Mbps) |
| --- | --- | --- | --- | --- |
| R028-P007-F03-R001 | F1 | 1,55 μs | 155 | 165,16 |
| R028-P007-F03-R002 | F2 | 1,55 μs | 155 | 165,16 |
| R028-P007-F03-R003 | F3 | 1,55 μs | 155 | 165,16 |
| R028-P007-F03-R004 | F4 | 1,55 μs | 155 | 165,16 |
| R028-P007-F03-R005 | F5 | 1,55 μs | 155 | 165,16 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— The increasing demand for secure and high-performance  authentication mechanisms in 5G networks has intensified the need  for efficient hardware acceleration techniques. Among the  cryptographic primitives employed in modern communication  systems, the Keccak algorithm — the basis of the SHA-3 standard —  plays a critical role in ensuring data integrity, authentication, and  secure key generation. This paper presents the design and  implementation of a novel FPGA-based Keccak core optimized for  5G Authentication and Key Agreement (AKA) procedures. The  proposed architecture focuses on improving throughput, reducing  latency, and enhancing resource efficiency through parallel  processing  and  optimized  hardware  design  techniques.  Furthermore, the paper evaluates the integration of the proposed  Keccak core within a 5G security framework, analyzing its  performance, scalability, and suitability for next-generation mobile  communication infrastructures. Experimental results demonstrate  that the proposed implementation achieves significant improvements  in processing efficiency while maintaining the flexibility and  reconfigurability required by modern 5G systems.  

### PDF 第 1 页

Keywords—5G networks, Authentication and Key Agreement  Protocol, KMAC-SHA3, FPGA, Keccak Core;  

### PDF 第 1 页

I.  INTRODUCTION  The fifth generation of mobile communication networks  (5G) has transformed modern telecommunications by enabling  ultra-high data rates, massive device connectivity, and ultra- reliable low-latency communication (URLLC) \[1\]. These  capabilities support a wide range of emerging applications,  including Internet of Things (IoT) infrastructures, autonomous  vehicles, industrial automation, smart cities, and mission- critical services \[2\]. As a result, security has become one of the  most critical aspects of 5G systems, since any vulnerability may  compromise sensitive data, communication integrity, and  service availability \[3\].  

### PDF 第 1 页

To address these challenges, the 3rd Generation Partnership  Project (3GPP) introduced an enhanced security architecture  for 5G networks. A fundamental component of this architecture  is the 5G Authentication and Key Agreement (5G-AKA)  protocol, which provides mutual authentication between the  User Equipment (UE), the Serving Network (SN), and the  Home Network (HN), while also establishing cryptographic  session keys for secure communication. Compared to previous  generations such as LTE and 4G-AKA, the 5G-AKA protocol  incorporates significant improvements in subscriber identity  protection and resistance against man-in-the-middle attacks.  

### PDF 第 1 页

Despite  these  enhancements,  recent  studies  have  demonstrated that 5G-AKA still suffers from important security  and privacy limitations. One of the most critical weaknesses is  the absence of Perfect Forward Secrecy (PFS), \[4\] meaning that  the compromise of long-term cryptographic keys may expose  previously transmitted communications. This issue becomes  even more significant in the emerging era of quantum  computing, \[5\] where future quantum-capable adversaries may  be able to break conventional public-key cryptographic  mechanisms currently used in communication systems.  Additionally, the increasing deployment of cloud-native  architectures, edge computing, network slicing, and massive  IoT connectivity has considerably expanded the attack surface  of modern 5G infrastructures, creating new requirements for  stronger, faster, and more scalable cryptographic solutions.  

### PDF 第 1 页

Among modern cryptographic primitives, the Keccak  algorithm, which forms the basis of the SHA-3 standard, has  attracted significant interest due to its strong security  properties,  sponge-based  architecture,  flexibility,  and  resistance against known cryptanalytic attacks. Keccak  supports efficient hashing, authentication, and key generation  mechanisms, making it highly suitable for next-generation  secure communication systems, including 5G and Beyond-5G  networks.  Furthermore,  symmetric-key  cryptographic  approaches based on SHA-3 and Keccak are considered more  resilient against post-quantum threats compared to traditional  public-key infrastructures.  

### PDF 第 1 页

However, software-based implementations of cryptographic  algorithms often introduce latency and throughput limitations,  particularly in real-time authentication procedures such as 5G- AKA. To overcome these constraints, hardware acceleration  techniques have become increasingly important. Field- Programmable Gate Arrays (FPGAs) provide an ideal platform  for cryptographic acceleration due to their inherent parallelism,  reconfigurability,  and  capability  for  hardware-level  optimization. FPGA-based cryptographic accelerators can  significantly improve throughput, reduce authentication  latency, and enhance energy efficiency while maintaining  flexibility for future security upgrades.  

### PDF 第 1 页

In this work, a novel Keccak-based FPGA core optimized for  5G-AKA environments is presented. The proposed architecture  focuses on efficient hardware implementation of the Keccak  permutation function, aiming to improve authentication  performance and reduce computational overhead in 5G security  

### PDF 第 2 页

procedures. The design emphasizes low-latency operation,  optimized resource utilization, and scalability for integration  into modern 5G infrastructures. Experimental evaluation  demonstrates that the proposed Keccak core achieves enhanced  performance and efficiency, making it a suitable solution for  secure and high-speed authentication mechanisms in next- generation communication systems.  

### PDF 第 2 页

•  Optimization of the Keccak architecture for low- latency 5G-AKA operations.  •  Efficient hardware resource utilization and high- throughput processing.  •  Investigation of FPGA-based acceleration for  secure 5G authentication procedures.  •  Evaluation of the proposed implementation in terms  of performance, scalability, and suitability for  Beyond-5G security environments.  

### PDF 第 2 页

User Equipment and Home Network authenticate each other  via a challenge-response method and establish anchor keys  together with Serving Network SN. A key idea is that we set a  Diffie–Hellman public key Y as a random challenge RAND,  and a Diffie–Hellman key (DHK) is used as a key material for  forward secrecy. This phase uses a series of ΚMAC Keccak  cryptographic key derivation functions F1, F2, F3, F4, F5 as  specified by TS 33.501 combined TS 35.232 \[6\] (Fig. 1).      

### PDF 第 2 页

RES: The expected response from the UE, typically between  32 and 128 bits in length.  

### PDF 第 2 页

CK: A 128-bit Ciphering Key used for the encryption of user  data and signaling.  

### PDF 第 2 页

Keccak is a versatile cryptographic function. Best known as  a hash function, it nevertheless can also be used for  authentication, (authenticated) encryption and pseudo-random  number generation. Its structure is an extremely simple sponge  construction and internally it uses the innovative Keccak-f  cryptographic permutation. Keccak has been standardized in  3GPP TS 35.232 for mobile telephony (TUAK), and in NIST  standards FIPS 202 and SP 800-185 \[8\]. Consequently, it has  received extensive public scrutiny and third-party cryptanalysis.  

### PDF 第 2 页

For the purposes of the proposed design, a simplified KMAC  system was implemented with emphasis on the correct  formatting of the message and key data, ensuring full  compatibility with the specifications of the system’s Keccak  core.  The  design  follows  the  SP800-185  formatting  requirements and focuses on efficient integration with the  underlying cryptographic architecture. Nevertheless, through  structural modifications of the Keccak core, the proposed  KMAC system can be extended into a more flexible and  dynamic cryptographic module supporting variable-length keys  and variable-length messages.  

### PDF 第 3 页

The security of modern communication systems relies  heavily on cryptographic functions that process highly sensitive  subscriber data, with the Authentication Key (K) being one of  the most critical parameters. In the proposed implementation of  the F1* function for network identity authentication, the  Sequence Number (SQN) is utilized as a core security  parameter. The SQN is maintained independently by both the  Home Service Network and the Mobile Station, while remaining  unique for each subscriber. The F1* procedure generates a  Message  Authentication  Code  (MAC),  ensuring  the  authenticity, integrity, and uniqueness of the authentication  process. The primary inputs of the algorithm are the parameters  SQN, RAND, AMF, and K.  

### PDF 第 3 页

Initially, the SQN and AMF values are combined into a  single 256-bit input block. To ensure compatibility with the  KMAC-Keccak  architecture,  an  appropriate  padding  mechanism is applied according to the formatting requirements  of the cryptographic core. The resulting block is then XORed  with the subscriber-specific key OPc, which has been pre- encrypted using the KMAC-Keccak algorithm. This operation  enhances the uniqueness and security of the authentication  process. Subsequently, the modified block undergoes a 64-bit  rotation, followed by an additional XOR operation with a 256- bit constant value c1 and the encrypted RAND value. The final  block produced by these operations serves as the input message  to the KMAC-Keccak system, where it is combined with the  subscriber’s secret key K to generate the authentication output.  Finally, the generated output is XORed with the encrypted OPc  value of the subscriber, producing the final MAC output.  

### PDF 第 3 页

overall security of the authentication procedure by introducing  increased cryptographic complexity, stronger data diffusion, and  improved resistance against attacks. The architecture of the  proposed F1* implementation is illustrated in Fig. 4.  

### PDF 第 3 页

In addition to F1*, the F2 algorithm is implemented to  provide subscriber identity authentication through the  generation of the Response (RES) value, which acts as the  subscriber authentication token during the 5G-AKA procedure.  The inputs of the F2 algorithm include the random challenge  RAND, the subscriber secret key K, and the subscriber-specific  identifier OPc.  

### PDF 第 3 页

The F2 authentication procedure begins with the encryption  of both the OPc and RAND values using the KMAC-Keccak  algorithm with the subscriber key K. The two encrypted outputs  are then combined through an XOR operation, generating an  intermediate data block. A zero-bit rotation is subsequently  applied, effectively preserving the block structure while  maintaining compatibility with the authentication flow. The  resulting block is then XORed with a predefined constant value  c2 and re-encrypted using the KMAC-Keccak cryptographic  core and the subscriber key K. Finally, the encrypted output is  XORed once more with the encrypted OPc value, producing the  final RES authentication value.  

### PDF 第 3 页

The same stages and steps are executed for the F5 function,  which generates the AK (Anonymity Key). The main difference  lies in the rotation of the block before the final encryption.  

### PDF 第 4 页

Instead of a 0-bit rotation as in F2, a 96-bit rotation is applied as  in F5 (see Table 3). Additionally, after the rotation, an XOR  operation is performed with the constant C5 (see Table 2). The  architecture of F2 and F5 is illustrated in Fig. 5.  

### PDF 第 4 页

Fig. 5. Structure of F2 and F5 in 5G-AKA-FS.    

### PDF 第 4 页

The processes for F3 and F4 are identical to those of F2 and F5.  The key difference lies in the rotation of the block before the  final encryption (see Table 3). Additionally, after the rotation,  an XOR operation is performed with the constants C3 and C4,  respectively (see Table 2). Fig. 6 shows the F3 function.   

### PDF 第 4 页

Fig. 6. Structure of F3 in 5G-AKA-FS.    And finally, the structure of F4 is depicted in Fig. 7.   

### PDF 第 4 页

TABLE 3: Rotate Values  Rotation  Bits  R1  64 bits  R2  0 bits  R3  32 bits  R4  64 bits  R5  96 bits    The main components that were implemented and constitute  the core of the system are, the ΚMAC-Keccak, which  incorporates the basic Keccak Core module, and the OP  Computation, which integrates KMAC-Keccak. The structure  of these two main components is analyzed in the following  diagrams. The KMAC-Keccak is depicted in Fig. 8.   

### PDF 第 4 页

From the structural diagrams of the five basic functions, it  was observed that 90 percent of them are identical. Therefore,  it was proposed that the final architecture be unified, and each  function can be selected via Mode Select signals. Thus, the  following diagram of the final architecture and the selection  signals for each function of the system arises. The selection  Signal values are described in Table 4.  

### PDF 第 4 页

TABLE 4: Mode Select Values  Operation  Logic Vector Values  F1  100  F2   000  F3  001  F4  010  F5  011    The proposed architecture of the Authentication and Key  Agreement architecture is illustrated in Fig. 10. The numbers  on the interfaces indicate the amount of information transferred  in bits.  

### PDF 第 5 页

  Fig. 10. shows the Complete Structural Block Diagram and their interconnection.    The datapath (with green lines) of the functions is shown in    the below figures (Fig. 11 to Fig. 15).     

### PDF 第 7 页

LUT  7806  53200  14.67  

### PDF 第 7 页

LUT  25,377  7,806  69.2% fewer  

### PDF 第 7 页

LUTs  Slice  Registers  17,290  7,678  55.6% fewer  

### PDF 第 7 页

The comparison demonstrates a significant reduction in the  required FPGA resources. More specifically, the proposed  architecture reduces the LUT utilization from 25,377 to 7,806,  corresponding to a 69.2% reduction. Similarly, the number of  Slice Registers is reduced from 17,290 to 7,678, representing a  55.6% reduction. In addition, the proposed implementation  completely eliminates the use of MUXFX resources, whereas  the previous implementation required 6,096 MUXFX elements.  Overall, the proposed architecture achieves substantially higher  hardware efficiency than the previous implementation while  preserving the same functionality. The considerable reduction in  logic resource utilization leaves a significant amount of  programmable logic available for integrating additional  cryptographic modules or application-specific functionality  without requiring a larger FPGA device.  

### PDF 第 7 页

  Finally, Table 7 describes the time characteristics of the  proposed architecture e.g. the completion time, and the output  throughput. The Zedboard FPGA clock is 100 MHz and the  output bits are equal to 256 bits.  

### PDF 第 7 页

(Mbps)  F1  1,55 μs  155  165,16  

### PDF 第 7 页

  A throughput of 165,16 Mbps at 100 MHz is achieved for all  functions. The I/O limitation observed in the current  implementation is mainly related to the direct connection of the  internal signals of the architecture to the FPGA external pins.  This approach increases the number of required I/O resources  and limits the scalability of the design when additional modules  or functionalities need to be integrated. This limitation can be  effectively addressed by adapting the system interconnection  scheme and adopting appropriate interface configurations. The  conversion of the proposed architecture into a reusable IP block  can provide significant advantages in I/O management by  replacing direct external connections with standardized on-chip  communication interfaces, such as AXI. This approach reduces  the number of required FPGA pins, improves system  integration, and increases the flexibility and portability of the  design. Furthermore, an IP-based implementation enables easier  integration with embedded processors or other hardware  accelerators within the Zynq processing system, allowing the  proposed architecture to be efficiently reused in different  application scenarios without modifying the core design.  

### PDF 第 7 页

    This work presents the implementation of a secure 5G system  on FPGA platforms, highlighting notable improvements in both  data protection and processing efficiency. Exploiting the high  performance and reconfigurability of FPGAs, the proposed  architecture  effectively  addresses  modern  security  requirements while offering a scalable foundation for future  developments in next-generation 5G communication systems.  

### PDF 第 7 页

This article describes work undertaken in the context of the  SAND5G project, “Security Assessments for Networks anD  services in 5G” which has received funding from the European  Union’s Digital Europe programme under grant agreement No  101127979 and is supported by European Cybersecurity  Competence Center. Views and opinions expressed are  however those of the author(s) only and do not necessarily  reflect those of the European Union. Neither the European  Union nor the granting authority can be held responsible for  them.  

### PDF 第 7 页

\[1\] N. Panwar, S. Sharma, A.K. Singh, A survey on 5G: The next generation of  mobile communication, Phys. Commun. 18 (2016) 64–84.  \[2\] O.O. Erunkulu, A.M. Zungeru, C.K. Lebekwe, M. Mosalaosi, J.M. Chuma,  5G mobile communication applications: A survey and comparison of use cases,  IEEE Access 9 (2021) 97251–97295.  \[3\] T.S.G. Services, S.A. (SA3), TS 33.501: Security architecture and  procedures fo 5G system (release 16). Technical specification, 3rd generation  partnership project (3GPP), 2020.  \[4\] A. Braeken, M. Liyanage, P. Kumar, J. Murphy, Novel 5G authentication  protocol to improve the resistance against active attacks and malicious serving  networks, Ieee Access 7 (2019) 64040–64052.  \[5\] M. Mehic, L. Michalek, E. Dervisevic, P. Burdiak, M. Plakalovic, J.  Rozhon, N. Mahovac, F. Richter, E. Kaljic, F. Lauterbach, et al., Quantum  cryptography in 5G networks: a comprehensive overview, IEEE Commun.  Surv. & Tutorials (2023).  \[6\] 3GPP. Security Architecture and Procedures for 5G System TS 33.501  v18.2.0. Technical Report, 3rd Generation Partnership Project, 2023.  \[7\] ETSI SAGE Task Force for 3GPP Authentication Function Algorithms.  Specification of The Milenage Algorithm Set: An Example Algorithm Set for  

### PDF 第 8 页

3GPP Authentication and Key Generation Function F1, F2, F3, F4, F5, and F5*.  November 2000.  \[8\] 3GPP TS 35.232: "3G Security; Specification of the Tuak Algorithm Set: a  Second example algorithm set for the 3GPP authentication and key generation  functions f1, f1*, f2, f3, f4, f5 and f5*  \[9\] M. Papadopoulos, K. Lampropoulos and P. Kitsos, "An FPGA Architecture  for Authentication and Key Agreement Protocol for 5G Networks," 2025 28th  Euromicro Conference on Digital System Design (DSD), Salerno, Italy, 2025,  pp. 191-197.  \[10\] F. Alotaibi, A. Aziz, and M. Abdallah, “Hardware Implementation of  Lightweight AKA Protocol for 5G Using FPGA,” in Proc. IEEE Int. Conf. on  Communications (ICC), Dublin, Ireland, pp. 1–6, Jun. 2020.  \[11\] Wang, Y.; Zhang, Z.; Xie, Y. "Privacy-Preserving and Standard- Compatible AKA Protocol for 5G." In Proceedings of the 30th USENIX  Security Symposium (USENIX Security ’21), Online, August 11–13, 2021;  USENIX Association: Vancouver, BC, Canada, 2021; pp. 3595–3612.  \[12\] 3GPP. Authentication and Key Management for Applications (AKMA)  Based on 3GPP Credentials in the 5G System (5GS) TS 33.535 (Release 18).  Technical Report, 3rd Generation Partnership Project, 2023.  \[13\] GSMA. European 5G Performance Trails its International Peers. GSMA  Membership Resources. Accessed: April 13, 2025.  \[14\] 3GPP. 3GPP System Architecture Evolution (SAE)—Security  Architecture (Release 17) TS 33.401 V17.4.0. Technical Report, 3rd  Generation Partnership Project, 2023.  \[15\] Arkko, J.; Norrman, K.; Mattsson, J. P. "Forward Secrecy for the  Extensible Authentication Protocol Method for Authentication and Key  Agreement (EAP-AKA’ FS)." Internet-Draft draft-ietf-emu-aka-pfs-11,  Internet Engineering Task Force (IETF), 2023.  \[16\] Xiao, Y.; Wu, Y. "5G-IPAKA: An improved primary authentication and  key agreement protocol for 5G networks." Information, 2022, 13, 125.    

