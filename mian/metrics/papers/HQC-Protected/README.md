# Area-Efficient Hardware Architecture of the Post-Quantum HQC Cryptosystem with Side-Channel Protection

[PDF](../../../references/HQC/HQC-Protected.pdf) · SHA-256 bc85a51704fe5e287b2b2f4d25a21575f2e84c3eb664f891bc1331a1af7898aa

共 4 个表格区域、26 行、171 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## HQC-Protected-P002-T01 · PDF 第 2 页 · Table I

TABLE I: HQC Parameter Set

[原表](HQC-Protected-P002-T01.png) · 提取方式 pdf_text

| 行号 | Instance | TABLE n1 | I: n2 | HQC n | Parameter w | Set wr = we | λ |
| --- | --- | --- | --- | --- | --- | --- | --- |
| HQC-Protected-P002-T01-R001 | HQC-128 | 46 | 384 | 17,669 | 66 | 75 | 128 |
| HQC-Protected-P002-T01-R002 | HQC-192 | 56 | 640 | 35,851 | 100 | 114 | 192 |
| HQC-Protected-P002-T01-R003 | HQC-256 | 90 | 640 | 57,637 | 131 | 149 | 256 |

## HQC-Protected-P007-T01 · PDF 第 7 页 · Table II

TABLE II: Estimated Dynamic Power Consumption and SNR

[原表](HQC-Protected-P007-T01.png) · 提取方式 pdf_text

| 行号 | TABLE II: Of Modules Module | Estimated used in LUT | Dynamic HQC FF | Power Design Clock MHz | Consumption Power (Pd) mW | and SNR SNR (Pd/Pn) |
| --- | --- | --- | --- | --- | --- | --- |
| HQC-Protected-P007-T01-R001 | RM-Decoder | 820 | 626 | 100 | 30 | 0.093 |
| HQC-Protected-P007-T01-R002 | RS-Decoder | 2162 | 1009 | 100 | 3 | 0.009 |
| HQC-Protected-P007-T01-R003 | RS-Encoder | 316 | 89 | 100 | 41 | 0.127 |
| HQC-Protected-P007-T01-R004 | RM-Encoder | 239 | 296 | 100 | 24 | 0.070 |
| HQC-Protected-P007-T01-R005 | Multiplier-Adder | 959 | 634 | 100 | 40 | 0.124 |

## HQC-Protected-P009-T01 · PDF 第 9 页 · Table III

TABLE III: Comparison of Proposed Design With The State-of-the-art Designs.

[原表](HQC-Protected-P009-T01.png) · 提取方式 pdf_text

| 行号 | SCA Design Protection | TABLE LUT | III: FF | Comparison DSP | of BRAM 36Kb | Proposed Freq. MHz | Design With Cycles 103 Keygen | The time (µs) | State-of-the-art Cycles | Designs. time (µs) Encap | Cycles Decap | 9 time (µs) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| HQC-Protected-P009-T01-R001 | \[16\] × | 33701 | 21806 | 0 | 148 | - | 3108.737 | - | 6302.661 | - | 11095.034 | - |
| HQC-Protected-P009-T01-R002 | \[13\] × | 26561 | 13636 | 0 | 28 | 143 | 5.557 | 39 | 11.440 | 82 | 18.304 | 128 |
| HQC-Protected-P009-T01-R003 | \[13\]* × | 18310 | 10989 | 0 | 27.5 | 151 | 4.530 | 30 | 11.939 | 79 | 17.969 | 119 |
| HQC-Protected-P009-T01-R004 | \[10\]* × | 15214 | 7293 | 8 | 24 | 178 | 16.020 | 90 | 23.140 | 130 | 37.380 | 210 |
| HQC-Protected-P009-T01-R005 | HQC-128 × | 11449 | 6707 | 4 | 16 | 139 | 93.442 | 672.245 | 211.819 | 1523.878 | 414.802 | 2984.187 |
| HQC-Protected-P009-T01-R006 | HQC-192 × | 11449 | 6707 | 4 | 16 | 139 | 271.070 | 1950.144 | 632.555 | 4550.755 | 1043.357 | 7506.165 |
| HQC-Protected-P009-T01-R007 | HQC-256 × | 11449 | 6707 | 4 | 16 | 139 | 549.451 | 3952.885 | 1279.065 | 9201.906 | 2107.811 | 15164.108 |
| HQC-Protected-P009-T01-R008 | HQC-128P ✓ | 11489 | 6785 | 4 | 16 | 139 | 93.442 | 672.245 | 211.819 | 1523.878 | 414.864 | 2984.633 |

## HQC-Protected-P009-T02 · PDF 第 9 页 · Table IV

TABLE IV: Breakdown of FPGA hardware resource usage by

[原表](HQC-Protected-P009-T02.png) · 提取方式 pdf_text

| 行号 | IV: Breakdown after Module | of FPGA post-implementation LUT | hardware on an FF | resource Artix-7 DSP | usage FPGA. BRAM |
| --- | --- | --- | --- | --- | --- |
| HQC-Protected-P009-T02-R001 | Hash Function | 4993 | 2747 | 0 | 0 |
| HQC-Protected-P009-T02-R002 | Multiplier-Adder | 959 | 634 | 0 | 0 |
| HQC-Protected-P009-T02-R003 | Encoder | 555 | 385 | 0 | 0 |
| HQC-Protected-P009-T02-R004 | Decoder | 2982 | 1635 | 0 | 0 |
| HQC-Protected-P009-T02-R005 | Sampler | 728 | 333 | 4 | 0 |
| HQC-Protected-P009-T02-R006 | Rejection K | 474 | 347 | 0 | 0 |
| HQC-Protected-P009-T02-R007 | Noise Generator Helper | 40 | 78 | 0 | 0 |
| HQC-Protected-P009-T02-R008 | Main Controller | 675 | 626 | 0 | 0 |
| HQC-Protected-P009-T02-R009 | Hardware API | 83 | 0 | 0 | 16 |
| HQC-Protected-P009-T02-R010 | Total | 11489 | 6785 | 4 | 16 |

## 正文指标与公式原文

### PDF 第 1 页

of Standards and Technology (NIST) for standardization as 4 

### PDF 第 1 页

power-based side-channel attacks (SCA). Countermeasures for 8 

### PDF 第 1 页

such SCAs primarily focus on masking and shuffling, which 9 

### PDF 第 1 页

hardware to generate dynamic power during decoding, the 15 

### PDF 第 1 页

proposed architecture scrambles secret-dependent power correla- 16 

### PDF 第 1 页

tions with less than 0.5% area overhead for the countermeasure 17 

### PDF 第 1 页

NIST security categories (HQC-128, HQC-192, and HQC-256). 19 

### PDF 第 1 页

maximum clock frequency of 139 MHz while consuming 11,489 21 

### PDF 第 1 页

LUTs, 6,785 FFs, and 4 DSPs. Functional correctness is verified 22 

### PDF 第 1 页

Encapsulation, and Decapsulation operations, and Test Vector 24 

### PDF 第 1 页

The National Institute of Standards and Technology (NIST) 30 

### PDF 第 1 页

on hardware and embedded devices remains highly vulner- 38 

### PDF 第 1 页

netic \[4\], and power side-channel attacks \[5\], \[6\], including 41 

### PDF 第 1 页

single-trace \[7\], \[8\], \[9\] and chosen-ciphertext techniques that 42 

### PDF 第 1 页

and decoding. Although authors did not target the hardware 44 

### PDF 第 1 页

Programmable Gate Arrays (FPGAs) and Application-Specific 46 

### PDF 第 1 页

The authors are with the College of Computing and Data Science, Nanyang Technological University, Singapore 639798 (e-mail: kamalraj@ieee.org; peizhou001@e.ntu.edu.sg; sayan005@e.ntu.edu.sg; anupam@ntu.edu.sg). 

### PDF 第 1 页

A critical architectural characteristic of HQC algorithms is 49 the distinct separation of operational phases between public- 50 key arithmetic and error-correction decoding. It uses concate- 51 nated Reed-Muller and Reed-Solomon encoders to encode 52 the message during encapsulation and their corresponding 53 decoders during decapsulation. As the decapsulation procedure 54 utilises a repeated RM decoder with small GF(256) arithmetic 55 operations to process the primary secret message during these 56 operations, this becomes a primary target for attackers lever- 57 aging side-channel leakage. 58 There are various hardware implementations of HQC, 59 ranging from high-performance \[10\] designs to area-efficient 60 designs; however, there is a lack of side-channel-protected 61 designs in the literature. Existing hardware countermeasures 62 against SCA attacks, such as Boolean or arithmetic masking, 63 rely on splitting the intermediate values into multiple random 64 shares. This requires additional hardware resources to split and 65 process the shares and may also require extra memory to store 66 the intermediate random shares. Applying masking techniques 67 to the HQC decoder increases the hardware area, BRAM, and 68 cycles required to decode the message. Additionally, modern 69 SCA attacks target the masked implementation and recover 70 the key \[11\]. 71 To address this problem, this paper outlines a hardware- 72 efficient SCA protection methodology for HQC’s hardware 73 implementation. During secret-dependent decoding, crypto- 74 graphic blocks such as the KECCAK permutation core re- 75 main idle; we leverage this idle hardware to protect secrets 76 from side-channel leakage. From a hardware perspective, the 77 KECCAK core is the largest and most power-hungry module 78 in the high-performance core implementation because of its 79 high-density bitwise operations across a 1600-bit permutation 80 state. 81 In HQC, KECCAK is treated purely as a computational 82 unit during key generation, encapsulation, and decapsulation, 83 and remains completely deactivated during error-correction 84 decoding, since the next operation cannot proceed until mes- 85 sage decoding is finished. However, this strict scheduling 86 leaves a quiet, low-noise, secret-dependent decoder operation 87 easily distinguishable in correlation power attacks. Using the 88 KECCAK core’s random switching activity as an active hiding 89 mechanism during these operations is an unexplored opportu- 90 nity for a resource-efficient side-channel countermeasure. 91 To bridge the gap between heavy, area-intensive side- 92 channel protections and the low-cost requirements of PQC de- 93 ployments, this work presents a constant-time, SCA-resistant 94 hardware architecture for HQC. By exploiting the KECCAK 95 core’s dynamic power signature during decoding, our design 96 achieves robust leakage suppression without dedicated mask- 97 

### PDF 第 2 页

protect the decoder against power SCA leakage. Our 101 

### PDF 第 2 页

with an overall area overhead of less than 0.5%, at the 103 

### PDF 第 2 页

cost of only a few tens of additional clock cycles. 104 

### PDF 第 2 页

2) By using a single-port BRAM, reusing the memory 105 

### PDF 第 2 页

address mapping, we reduced BRAM usage by up to 107 

### PDF 第 2 页

3) The proposed hardware is fully scalable and sup- 109 

### PDF 第 2 页

and HQC-256 without requiring additional hardware 111 

### PDF 第 2 页

changes, and all security categories are functionally 112 

### PDF 第 2 页

evaluation platform, and the Test-Vector Leakage As- 115 

### PDF 第 2 页

work, and existing side-channel attacks on HQC implementa- 121 

### PDF 第 2 页

architecture and the KECCAK-based hardware-reuse SCA 123 

### PDF 第 2 页

countermeasure. Section IV presents the security analysis and 124 

### PDF 第 2 页

sis results and compares them with state-of-the-art designs. 127 

### PDF 第 2 页

of three base algorithms: key generation, encapsulation, and 133 

### PDF 第 2 页

and a dense polynomial (h). These polynomials generate 141 

### PDF 第 2 页

and addition. Algorithm 1 presents the HQC key-generation 143 

### PDF 第 2 页

It takes the ekkem, and computes the shared secret key (K) 146 and ciphertext (cKEM). To perform the operation, three sparse 147 polynomials are sampled from the sampler. A ciphertext u 148 is computed by multiplying h with r2 and adding r1. The 149 ciphertext v is computed by multiplying s by r2 and adding 150 e and the encoded message. Algorithm 2 gives the HQC 151 encapsulation algorithm. 

### PDF 第 2 页

It takes the ciphertext and the secret key as input, recovers 154 the message bytes using the HQC decoder, and computes 155 the shared secret key. The recovered message is re-encrypted, 156 and the recomputed ciphertext is compared with the received 157 ciphertext. The rejection key is returned if there is a mismatch 158 between the computed ciphertext and the received ciphertext. 159 Algorithm 3 presents the HQC decapsulation algorithm. 160 

### PDF 第 2 页

There are multiple hardware implementations available fo- 162 cusing on different aspects such as performance and specific 163 optimisations. Deshpande et al. \[10\] implemented a high- 164 performance HQC design on an Artix-7 FPGA. Antognazza 165 et al. \[12\] implemented a high-performance HQC with opti- 166 mizations for polynomial multiplication and, in \[13\], extended 167 their work to separate the key generation, encapsulation, 168 and decapsulation hardware modules. Li et al. \[14\] imple- 169 mented HQC-128 on an Artix-7 FPGA with an efficient Reed- 170 Solomon (RS) and Reed-Muller (RM) decoder. Schoffel et 171 

### PDF 第 3 页

implementations focus on high performance and constant-time 174 

### PDF 第 3 页

use it as a plaintext-checking oracle and, by sending carefully 190 

### PDF 第 3 页

power and electromagnetic side-channel analysis using a 194 

### PDF 第 3 页

by the expand_and_sum and find_peaks routines and 198 

### PDF 第 3 页

3) Power Analysis Attacks: Goy et al. \[5\] presented a 200 

### PDF 第 3 页

during decoding and reconstruct the secret key. This attack 207 

### PDF 第 3 页

Velek et al. \[6\] presented a Simple Power Analysis (SPA) 211 

### PDF 第 3 页

observing the power consumption profile of a single execution 213 of the polynomial multiplier, they showed that secret key 214 bits could be directly distinguished because of operational 215 differences in the underlying arithmetic logic. This work shows 216 that without constant-time execution and side-channel counter- 217 measures, even core arithmetic operations such as polynomial 218 multiplication remain vulnerable to straightforward single- 219 trace power analysis. 220 

### PDF 第 3 页

4) Single-Trace Attacks: Goy et al. \[7\] presented a single- 221 trace side-channel attack on the HQC decapsulation algorithm 222 targeting the decoding process. Using Soft Analytical Side- 223 Channel Attacks (SASCA), they exploited side-channel leak- 224 age from a single decoder execution to recover the shared 225 secret key. This work demonstrated that HQC decoding is 226 highly vulnerable to single-trace power analysis, underscoring 227 the critical need for hardware-level countermeasures during 228 decoding. 229 Dong et al. \[8\] presented a single-trace key recovery attack 230 on HQC by combining power side-channel analysis with valid 231 and invalid ciphertexts. By feeding constructed ciphertexts into 232 the decapsulation process and observing power leakage during 233 execution, they showed that an adversary can exploit subtle 234 operational differences during decoding to recover the secret 235 key from a single trace. This demonstrated that HQC remains 236 vulnerable when power leakage is combined with chosen- 237 ciphertext strategies, further underscoring the need to secure 238 the decoding architecture against side-channel analysis. 239 Lai et al. \[9\] presented a ciphertext-independent, single- 240 trace passive side-channel attack on the HQC decapsulation 241 algorithm. Their approach demonstrates that an attacker need 242 not even manipulate input ciphertexts to extract secret key 243 information; observing power leakage during a single standard 244 decapsulation execution is sufficient to recover the secret key. 245 This result highlights that passive side-channel leakage during 246 the decoding phase poses an immediate threat, reinforcing the 247 need for continuous, autonomous hardware countermeasures. 248 

### PDF 第 3 页

5) Attack on Masked HQC: Jeon et al. \[11\] demonstrated 249 that applying codeword masking to HQC can actually intro- 250 duce new side-channel vulnerabilities under replay attacks. By 251 analyzing power leakage during the decapsulation phase when 252 identical or constructed ciphertexts are replayed, they showed 253 that attackers can bypass intermediate masked states in the 254 decoding pipeline to recover secret information. This work 255 highlights that traditional masking techniques for HQC are 256 not only resource-intensive but can also fail under active replay 257 scenarios, further underscoring the advantage of physical-layer 258 dynamic noise generation over pure algorithmic masking. 259 As the side-channel attacks above show, the HQC must 260 decode the message before completing decapsulation. This 261 decoding phase is mathematically and operationally distinct 262 from the rest of the cryptosystem because it relies on concate- 263 nated Reed-Muller (RM) and Reed-Solomon (RS) decoders 264 that perform fine-grained GF(256) arithmetic operations. Since 265 these specific operations are highly vulnerable to side-channel 266 power leakage, we propose a low-cost, hardware-efficient 267 countermeasure. The following section presents the details of 268 our proposed architecture and countermeasure. 269 

### PDF 第 4 页

To reduce side-channel leakage risk and meet area con- 271 

### PDF 第 4 页

straints in low-area applications, we adopted the hardware- 272 

### PDF 第 4 页

and-memory-resharing approach. Additionally, to maintain 273 

### PDF 第 4 页

the HQC algorithms, and generate the desired output. By 276 

### PDF 第 4 页

resource sharing, dedicated hardware address mapping, and 278 

### PDF 第 4 页

a low-area, power SCA-protected architecture. Fig. 1 shows 280 

### PDF 第 4 页

the proposed design’s hardware architecture with power SCA 281 

### PDF 第 4 页

signed hardware modules that accept parameter inputs, and 286 

### PDF 第 4 页

before processing, such as seed, public key, secret key, and 292 

### PDF 第 4 页

the external address and data buses to the internal address and 295 

### PDF 第 4 页

BRAM and the finite state machine (FSM) scheduler. This 304 

### PDF 第 4 页

module also generates all the constants required for the dif- 305 ferent parameter sets listed in TABLE I. By separating the 306 main controller from the other modules and keeping it as the 307 central module, we made it easier to centralize configuration 308 for updating the hardware with the different parameter sets, 309 and this also allows us to reuse the pre-designed hardware like 310 SHA-3 hardware, with minor changes, resulting in a significant 311 reduction in the time required to design the overall hardware. 312 3) Hash Function: The HQC algorithm uses the KECCAK 313 SHAKE-XOF to sample random vectors across all three 314 algorithms. It also uses the SHA-3 operation to compute 315 the ciphertext and secret key. The proposed design uses the 316 KECCAK permutation module from the official KECCAK 317 hardware implementation. This permutation module has a 318 1600-bit input-output port, and it computes one permutation 319 per clock cycle. This module serves as the base for designing 320 SHAKE-XOF and SHA modules, as well as the proposed 321 noise generator for SCA protection. 322 As shown in Fig. 2, the permutation module takes input 323 from the rate register, feeds the remaining bytes from the 324 state register back to the permutation circuit, and uses the 325 

### PDF 第 5 页

Fig. 3: Concatenated Reed-Muller and Reed Solomon Hard- ware Architecture. 

### PDF 第 5 页

and process the variable-length message digest. 329 

### PDF 第 5 页

enabling partial parallelism by avoiding writing and reading 333 

### PDF 第 5 页

weight sampling, uniform random sampling, and dense sam- 337 

### PDF 第 5 页

HQC uses both sparse and dense polynomials in the multipli- 346 

### PDF 第 5 页

cation operation, and using only dense multipliers can increase 347 

### PDF 第 5 页

the number of clock cycles. Even though a sparse polynomial 348 

### PDF 第 5 页

multiplier data-dependent and a non-constant-time operation 350 

### PDF 第 5 页

determine whether the inputs are zero and skip the operation. 356 

### PDF 第 5 页

To make it constant time, we decoupled multiplication and 357 

### PDF 第 5 页

and Reed-Solomon encoders to generate the ciphertext. The 361 

### PDF 第 5 页

are designed separately, and the operations are concatenated 365 

### PDF 第 5 页

Fig. 4: Keygen Scheduling and Memory Mapping. 

### PDF 第 5 页

The RS-Encoder takes the message bytes and generates the 368 codeword for the RM encoder. It requires the RS constant 369 polynomials, finite-field multiplier, and ex-or operations. Since 370 HQC uses a small RS encoder, the constants are directly 371 implemented in the logic gates. Also, the finite field size is 372 small, so we implemented the multiplier using a carry-less 373 array multiplier, which requires only XOR chains. The HQC 374 uses the repeated RM-Encoder, which is small and requires 375 only shift and XOR operations to encode the codeword output 376 by the RS encoder. 377 7) RM-RS Decoder: The proposed RM decoder design is 378 based on the HQC reference software implementation, which 379 uses find peaks, the Hadamard transform, and expand-and-sum 380 operations to decode the encoded message. All the modules 381 are designed separately and connected to the controller, which 382 generates an enable/read-write signal and an address to locate 383 and write data. 384 The proposed RS decoder is also based on the HQC refer- 385 ence software implementation; it consists of six operations: 386 compute syndromes, compute the error locator polynomial 387 and its roots, compute the Z-poly, find error values, and 388 correct errors. We use behavioral modeling to describe the RM 389 decoder design, enabling us to model the hardware directly 390 from the algorithm. Additionally, we replaced the FFT-based 391 root computation with the Chien search algorithm because the 392 FFT-based computation increases the complexity of designing 393 and modifying the root computation module with a fixed 394 memory structure. 395 8) Rejection K: To perform the final rejection-key opera- 396 tion during decapsulation, we designed a separate module to 397 format the data per the HQC specification, then compare the 398 ciphertext with the recomputed ciphertext so the hash-function 399 module can generate the final shared secret key. 400 

### PDF 第 5 页

B. Scheduling and Memory Mapping (SMM) 401 Because PQC algorithms require significantly more memory 402 than current public-key cryptosystems, reducing the memory 403 footprint is critical for low-area hardware, as the memory 404 needed to store intermediate values can exceed the hard- 405 ware core’s capacity. Therefore, careful memory planning can 406 significantly reduce the on-chip memory footprint. We use 407 a 64-bit data bus width to balance area and performance 408 requirements, and we use a fixed memory mapping for each 409 parameter, along with a memory-sharing method, to reduce 410 the overall BRAM requirement. The details of the memory 411 mapping are given as: 412 

### PDF 第 6 页

Fig. 5: Encap Scheduling and Memory Mapping. 

### PDF 第 6 页

Fig. 6: Decap Scheduling and Memory Mapping. 

### PDF 第 6 页

input so that it can expand it and generate the required encryp- 414 

### PDF 第 6 页

tion and decryption key. It consumes only 4 memory locations. 415 

### PDF 第 6 页

to store the dense polynomial, and the next 2N locations are 419 

### PDF 第 6 页

Overall, the design uses a maximum of 2854 BRAM 421 

### PDF 第 6 页

and scheduling operation. 424 

### PDF 第 6 页

message, salt, and public key inputs. The message uses 4 426 

### PDF 第 6 页

memory locations, the salt uses 2 memory locations, and the 427 

### PDF 第 6 页

public key uses (4 + N) locations, which contain the seed and 428 

### PDF 第 6 页

to store the dense polynomial, and the next 4N locations are 431 

### PDF 第 6 页

used by the encoder and the multiplier to store the temporary 432 

### PDF 第 6 页

outputs and partial results of the ciphertext (u, v). Overall, the 433 

### PDF 第 6 页

design uses up to 5428 BRAM memory locations across all 434 

### PDF 第 6 页

memory mapping and scheduling operation. 436 

### PDF 第 6 页

decryption key, sigma, salt, and the ciphertext. It reuses the 438 

### PDF 第 6 页

encapsulation address mapping to decode and compute the 439 

### PDF 第 6 页

same encapsulation address mapping to re-encrypt and gen- 441 

### PDF 第 6 页

the design uses up to 7044 BRAM memory locations across 444 all three security levels during decapsulation. Fig. 6 illustrates 445 the memory mapping and scheduling operation. 446 

### PDF 第 6 页

The proposed power side-channel countermeasure exploits 454 structural microarchitectural features to defeat modern power- 455 based attacks without dedicated hardware overhead. The de- 456 fense relies on three core architectural mechanisms: 457 1) Power Obfuscation via High-Entropy Diffusion: The 458 KECCAK hardware core operates on a 1,600-bit internal state 459 using dense, wide-state permutations (θ, ρ, π, χ, ι). Activating 460 the KECCAK core in parallel with HQC decoding forces 461 massive multi-bit switching activity on every clock edge. 462 Due to KECCAK’s near-ideal avalanche effect (∼50% flip 463 probability per cycle), it injects high-amplitude dynamic power 464 noise. This drastically reduces the global Signal-to-Noise 465 Ratio (SNR), preventing single-trace attack algorithms \[7\] 466 and Soft-Information Set Decoding (Soft-ISD) matrices \[8\] 467 from achieving the high-fidelity prior probabilities required 468 for statistical convergence. 469 2) State Register Randomization: By reseeding the KEC- 470 CAK core with a unique random state prior to each de- 471 capsulation run, the dynamic power profile varies non- 472 deterministically from cycle to cycle within a single execution 473 trace. This non-stationary background noise mitigates Hori- 474 zontal Side-Channel Attacks (HSCA) \[7\] by eliminating stable 475 temporal baselines. Furthermore, the non-deterministic power 476 floor degrades consistent hardware signatures that passive, 477 ciphertext-independent profiling models rely on \[9\]. 478 3) Architectural Parallelism and Temporal Collapse: Un- 479 like software implementations that execute decoding sequen- 480 tially on CPU microcontrollers, our FPGA architecture lever- 481 ages fully parallelized pipeline structures for Reed-Solomon 482 (RS) syndrome computation and polynomial arithmetic. Si- 483 multaneous execution collapses sequential Points of Inter- 484 est (POIs) into compressed temporal windows, preventing 485 

### PDF 第 7 页

and the low-cost countermeasure, we next evaluate the pro- 489 

### PDF 第 7 页

tation, specifically the HQC decoder, and to validate the 494 

### PDF 第 7 页

silicon dynamic power analysis and post-silicon empirical 496 

### PDF 第 7 页

hardware device and its external communication interface. 502 

### PDF 第 7 页

Channel Analysis (SCA) by capturing power consumption 506 

### PDF 第 7 页

traces along the primary power supply rail. To isolate eval- 507 

### PDF 第 7 页

to be constant-time and data-independent. Building on this 515 

### PDF 第 7 页

and used the AMD Vivado Power Analysis tool to estimate 517 

### PDF 第 7 页

the dynamic power consumption of various modules, including 518 

### PDF 第 7 页

our proposed noise generator at a 100 MHz clock frequency. 519 

### PDF 第 7 页

Parallel, randomized bit-flipping masks the power signature of 525 

### PDF 第 7 页

Module LUT FF Clock Power (Pd) SNR MHz mW (Pd/Pn) RM-Decoder 820 626 100 30 0.093 RS-Decoder 2162 1009 100 3 0.009 RS-Encoder 316 89 100 41 0.127 RM-Encoder 239 296 100 24 0.070 Multiplier-Adder 959 634 100 40 0.124 Hash Function Estimated Dynamic Power @ 100MHz (Pn) = 321mW. 

### PDF 第 7 页

4) Attack by Jeon et al.: \[11\] Defeated: The KECCAK core 539 runs concurrently throughout the entire decapsulation window, 540 flooding the power lines with 1600-bit-wide chaotic switching 541 current. This drops the SNR near zero, completely masking 542 the data-dependent signatures of the re-encryption arithmetic 543 blocks. 544 5) Attack by Velek et al.: \[6\] Defeated: Parallel architec- 545 ture removes the need for sequential software lookup table 546 loops. Additionally, the KECCAK noise core floods this initial 547 window with chaotic bit-flipping, reducing the SNR to the 548 point where fine-grained, data-dependent SPA signatures are 549 completely buried. 550 

### PDF 第 7 页

D. Post-Silicon Leakage Analysis 551 For post-silicon validation using Welch’s t-test (TVLA), 552 we implemented the proposed HQC architecture on the 553 SAKURA-X standard SCA evaluation platform. Fig. 8 il- 554 lustrates the complete experimental measurement setup. The 555 top-level HQC core is instantiated on the Kintex-7 target 556 FPGA (XC7K160T). To capture high-fidelity power traces, 557 an inline low-noise amplifier (LNA) conditions the signal 558 from the onboard power measurement SMA connector, while 559 a dedicated GPIO trigger line precisely frames the sensitive 560 decoding execution window during trace acquisition. 561 The UART is used as a hardware API to connect to the 562 HQC hardware core, allowing us to send desired inputs to 563 the HQC core’s BRAM and trigger the hardware to start or 564 restart the desired operation. To minimize external noise, the 565 control FPGA (Spartan-6) generates the UART module clock 566 and connects it to the Crypto FPGA via the interconnects. 567 

### PDF 第 8 页

Fig. 9: Comparison of power traces and TVLA of RM-Decoder under different conditions: (a) Countermeasure is turned off, (b) Countermeasure is turned on, (c) TVLA under SCA disabled, and (d) TVLA under SCA enabled. 

### PDF 第 8 页

works as expected and that the design contains no hidden logic 572 

### PDF 第 8 页

the hardware via the hardware API, and 40,000 traces are 575 

### PDF 第 8 页

ciphertexts and send them to the hardware to collect traces 580 

### PDF 第 8 页

(|t| > 4.5) and peaking at +30. In contrast, enabling the 586 

### PDF 第 8 页

statistical power correlations across the entire execution trace, 588 

### PDF 第 8 页

phase and confirming the physical security of the proposed 590 

### PDF 第 8 页

analysis, comparison with the state-of-the-art designs, and 594 

### PDF 第 8 页

A. Synthesis Results 597 The Verilog HDL source code was synthesized for an Artix- 598 7 FPGA using AMD Vivado 2025 with the default synthesis 599 constraints. TABLE IV shows the synthesis results. The Hash 600 function module occupies the most area due to the high- 601 performance KECCAK core. By using the sparse polynomial 602 multiplier, we significantly reduced the multiplier’s area. To 603 balance area and performance, we used single-index process- 604 ing instead of multiple indices, keeping overall area low while 605 leveraging sparse polynomial multiplication. 606 

### PDF 第 8 页

B. Performance Analysis 607 Although we used the sparse polynomial multiplier, it 608 remains the primary bottleneck because of the dense poly- 609 nomial’s large size. To further improve speed, increasing the 610 datapath size and the BRAM data bus can significantly reduce 611 execution time. Aside from this operation, key generation is 612 bottlenecked by fixed-weight sampling, which was recently 613 added to the HQC reference software implementation. Adding 614 this sampling forces index computation to be sequential be- 615 cause each index must be checked for duplicates. 616 

### PDF 第 9 页

Design SCA LUT FF DSP BRAM Freq. Cycles 103 time (µs) Cycles time (µs) Cycles time (µs) Protection 36Kb MHz Keygen Encap Decap \[16\] × 33701 21806 0 148 - 3108.737 - 6302.661 - 11095.034 - \[13\] × 26561 13636 0 28 143 5.557 39 11.440 82 18.304 128 \[13\]* × 18310 10989 0 27.5 151 4.530 30 11.939 79 17.969 119 \[10\]* × 15214 7293 8 24 178 16.020 90 23.140 130 37.380 210 Proposed HQC Design Without SCA Countermeasure HQC-128 × 11449 6707 4 16 139 93.442 672.245 211.819 1523.878 414.802 2984.187 HQC-192 × 11449 6707 4 16 139 271.070 1950.144 632.555 4550.755 1043.357 7506.165 HQC-256 × 11449 6707 4 16 139 549.451 3952.885 1279.065 9201.906 2107.811 15164.108 Proposed HQC-128 Design With SCA Countermeasure HQC-128P ✓ 11489 6785 4 16 139 93.442 672.245 211.819 1523.878 414.864 2984.633 * Considered maximum resource utilization for fair comparison. 

### PDF 第 9 页

Module LUT FF DSP BRAM Hash Function 4993 2747 0 0 Multiplier-Adder 959 634 0 0 Encoder 555 385 0 0 Decoder 2982 1635 0 0 Sampler 728 333 4 0 Rejection K 474 347 0 0 Noise Generator Helper 40 78 0 0 Main Controller 675 626 0 0 Hardware API 83 0 0 16 Total 11489 6785 4 16 

### PDF 第 9 页

the lowest-area designs, the proposed design uses 24.75% 620 

### PDF 第 9 页

fewer LUTs, 8% fewer FFs, 50% fewer DSPs, and 33.3% 621 

### PDF 第 9 页

fewer BRAMs. Although we reduce area, execution time 622 

### PDF 第 9 页

increases. For key generation, clock cycles are 4.6× higher, 623 

### PDF 第 9 页

encapsulation is 7.7× higher, and decapsulation is 9.7× higher 624 

### PDF 第 9 页

than the lowest-area design. The primary factors contributing 625 

### PDF 第 9 页

to this increased clock cycles are discussed below: 626 

### PDF 第 9 页

rithmic and reference software implementation updates, such 628 

### PDF 第 9 页

computational steps. To meet the latest specification and 630 

### PDF 第 9 页

extra cycles to the overall execution. 632 

### PDF 第 9 页

read//write to overcome the read-write bottleneck and reduce 636 

### PDF 第 9 页

cycle count, they add significant silicon and routing area 637 

### PDF 第 9 页

achieved substantial BRAM utilization. However, the memory 639 

### PDF 第 9 页

clock cycle count. 641 

### PDF 第 9 页

it can generate overlapping power signatures, including com- 645 

### PDF 第 9 页

bined power and EM side-channel leakage; this flattens peak 646 

### PDF 第 9 页

dynamic power consumption and reduces joint side-channel 647 

### PDF 第 9 页

for side-channel analysis in HQC. This reduces peak dynamic 652 power consumption per cycle, increasing the proposed noise 653 generator’s effectiveness in suppressing noise at the cost of a 654 higher observed clock-cycle count. 655 In constrained hardware accelerators, memory footprint is 656 the largest area consumer because PQC algorithms require 657 large amounts of memory, and multi-port RAM configurations 658 consume significant area and contribute to routing congestion. 659 Compared with traditional hardware-based hiding or masking 660 countermeasures, which require additional dedicated hardware 661 such as heavy noise generators that typically significantly 662 increase area, or masking-only hardware, which can double or 663 triple it, our proposed countermeasure increases area by less 664 than 0.5%. By adopting our architectural choices and operation 665 scheduling, we achieved an optimal balance among security, 666 area, and performance trade-offs. 667 

### PDF 第 9 页

Since constant-time execution is required to mitigate side- 669 channel attacks, we ensured that the operations are strictly 670 data-independent. To validate the constant-time behavior of the 671 hardware implementation, we use both simulation-based val- 672 idation and FPGA implementation. Our validation techniques 673 include initializing memory states with random numbers and 674 setting uninitialized memory states to all don’t-cares or all 675 zeros. Then we run the simulation and the FPGA hardware 676 and observe the time or clock cycles required to complete the 677 operation. We observe that the simulation produces the overall 678 done signal at the expected number of clock cycles or time, 679 regardless of the BRAM’s initial states or previously stored 680 values. 681 

### PDF 第 9 页

We functionally verified the proposed hardware implemen- 683 tation using the NIST KATs API from the official software 684 implementation. We first generated the KATs, converted them 685 to the desired memory-map format, and then verified them 686 across all three security levels using the automated verification 687 scripts. To speed up the KAT verification process, which is 688 bottle-necked by simulation, we also used the physical FPGA 689 implementation to verify the KATs. 690 

### PDF 第 10 页

VI. CONCLUSION AND FUTURE WORK 691 

### PDF 第 10 页

In this paper, we presented an area-efficient, side-channel 692 

### PDF 第 10 页

posed design supports key generation, encapsulation, and 694 

### PDF 第 10 页

decapsulation for NIST category HQC-128, HQC-196, and 695 

### PDF 第 10 页

to generate random noise and protect the sensitive variable 697 

### PDF 第 10 页

channel leakage in other parts of the operation and use the 699 

### PDF 第 10 页

HQC cryptosystem and investigate low-cost countermeasures. 702 

### PDF 第 10 页

\[1\] Philippe Gaborit, Carlos Aguilar-Melchor, Nicolas Aragon, and 704 

### PDF 第 10 页

\[2\] P. W. Shor, “Polynomial-Time Algorithms for Prime Factorization and 707 

### PDF 第 10 页

\[3\] K. Xagawa, A. Ito, R. Ueno, J. Takahashi, and N. Homma, 711 

### PDF 第 10 页

2021: 27th International Conference on the Theory and Application of 714 

### PDF 第 10 页

Cryptology and Information Security, Singapore, December 6–10, 2021, 715 

### PDF 第 10 页

\[4\] T. B. Paiva, P. Ravi, D. Jap, and Others, “Et tu, Brute? Side-Channel 718 

### PDF 第 10 页

\[6\] Pavel Velek, Tom´aˇs Rabas, and Jiˇr´ı Buˇcek, “Simple Power Analysis 726 

### PDF 第 10 页

\[7\] G. Goy, J. Maillard, P. Gaborit, and A. Loiseau, “Single trace HQC 729 

### PDF 第 10 页

\[8\] H. Dong, Q. Guo, and D. Nabokov, “Single-Trace Key Recovery 733 

### PDF 第 10 页

Attacks on HQC Using Valid and Invalid Ciphertexts,” 2025, published: 734 

### PDF 第 10 页

\[9\] Z. Lai, R. Zhang, Z. Zhang, J. Hermelink, M. Schwarz, V.-T. Pham, and 737 

### PDF 第 10 页

\[10\] S. Deshpande, C. Xu, M. Nawan, K. Nawaz, and J. Szefer, “Fast 742 

### PDF 第 10 页

and Efficient Hardware Implementation of HQC,” in Selected Areas in 743 

### PDF 第 10 页

\[11\] J. Jeon, Y. Park, J. Lee, S. Lee, D. Kim, and Y.-S. Kim, “Codeword 748 

### PDF 第 10 页

\[12\] F. Antognazza, A. Barenghi, G. Pelosi, and R. Susella, “A High 752 

### PDF 第 10 页

and Trust (HOST), 2024, pp. 431–441. 755 

### PDF 第 10 页

\[13\] F. Antognazza, A. Barenghi, and G. Pelosi, “An Efficient and Unified 756 

### PDF 第 10 页

RTL Accelerator Design for HQC-128, HQC-192, and HQC-256,” IEEE 757 

### PDF 第 10 页

\[14\] C. Li, S. Song, J. Tian, Z. Wang, and C. K. Koc, “An Efficient 759 

### PDF 第 10 页

\[15\] M. Sch¨offel, J. Feldmann, and N. Wehn, “Code-based Cryptography in 762 IoT: A HW/SW Co-Design of HQC,” in 2022 IEEE 8th World Forum 763 on Internet of Things (WF-IoT), 2022, pp. 1–7. 764 \[16\] A. Dolmeta, S. Di Matteo, E. Valea, M. Carmona, A. Loiseau, M. Mar- 765 tina, and G. Masera, “TYRCA: A RISC-V Tightly-Coupled Accelerator 766 for Code-Based Cryptography,” in 2025 Design, Automation & Test in 767 Europe Conference (DATE), 2025, pp. 1–7. 768 

