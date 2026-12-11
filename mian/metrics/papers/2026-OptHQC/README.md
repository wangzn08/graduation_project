# OptHQC: Optimize HQC for High-Performance Post-Quantum Cryptography

[PDF](../../../2026/2026-OptHQC.pdf) · SHA-256 e78de2c8dc7559a29cb1c45f8396a0edbf9232733b34e7886ce68e06b1551959

共 2 个表格区域、35 行、9 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2026-OptHQC-P002-T01 · PDF 第 2 页 · Table I

TABLE I: HQC parameter sets

[原表](2026-OptHQC-P002-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| 2026-OptHQC-P002-T01-R001 | v−u·s and applies Reed–Muller then Reed–Solomon decoding |
| 2026-OptHQC-P002-T01-R002 | to recover m′. |
| 2026-OptHQC-P002-T01-R003 | Algorithm 1 HQC.PKE.Encrypt |
| 2026-OptHQC-P002-T01-R004 | Input: Public key pk = (h, s), message m |
| 2026-OptHQC-P002-T01-R005 | Sample e ←R with ω(e) = ωe |
| 2026-OptHQC-P002-T01-R006 | Sample r = (r1, r2) ←R2 with ω(r1) = ω(r2) = ωr |
| 2026-OptHQC-P002-T01-R007 | u ←r1 + h · r2 |
| 2026-OptHQC-P002-T01-R008 | v ←mG + s · r2 + e |
| 2026-OptHQC-P002-T01-R009 | return c = (u, v) |
| 2026-OptHQC-P002-T01-R010 | Algorithm 2 HQC.PKE.Decrypt |
| 2026-OptHQC-P002-T01-R011 | Input: Secret key sk, ciphertext c = (u, v) |
| 2026-OptHQC-P002-T01-R012 | return C.Decode(v −u · s) |
| 2026-OptHQC-P002-T01-R013 | HQC.KEM wraps the PKE using the HHK transform with |
| 2026-OptHQC-P002-T01-R014 | implicit rejection, which consists of three subroutines as key- |
| 2026-OptHQC-P002-T01-R015 | Gen, Encap, and Decap. KeyGen 3 samples seeds, regenerates |
| 2026-OptHQC-P002-T01-R016 | h, draws fixed-weight secrets x and y, computes s = x+h·y, |
| 2026-OptHQC-P002-T01-R017 | and embeds a secret σ for use in Decap. In Encap, the |
| 2026-OptHQC-P002-T01-R018 | sender derives a session key while generating a ciphertext |
| 2026-OptHQC-P002-T01-R019 | (calling Encrypt that encapsulates the shared secret. In Decap, |
| 2026-OptHQC-P002-T01-R020 | the receiver decrypts the ciphertext (calling Decrypt), and |
| 2026-OptHQC-P002-T01-R021 | then re-encrypts to verify correctness, and securely rejects |
| 2026-OptHQC-P002-T01-R022 | invalid ciphertexts without leaking side-channel information. |
| 2026-OptHQC-P002-T01-R023 | We reference standard parameter sets (HQC-1, -3, and -5), |
| 2026-OptHQC-P002-T01-R024 | as shown in Table I, throughout our implementation and |
| 2026-OptHQC-P002-T01-R025 | optimization results. |
| 2026-OptHQC-P002-T01-R026 | Algorithm 3 HQC.KEM.KeyGen |
| 2026-OptHQC-P002-T01-R027 | Input: param = (n, k, δ, ω, ωr, ωe) |
| 2026-OptHQC-P002-T01-R028 | Sample h ←R |
| 2026-OptHQC-P002-T01-R029 | Sample (x, y) ←R2 with ω(x) = ω(y) = ω |
| 2026-OptHQC-P002-T01-R030 | sk = (x, y, σ) |
| 2026-OptHQC-P002-T01-R031 | pk = (h, s = x + h · y) |
| 2026-OptHQC-P002-T01-R032 | return (pk, sk) |

## 2026-OptHQC-P002-T02 · PDF 第 2 页 · Table I

TABLE I: HQC parameter sets

[原表](2026-OptHQC-P002-T02.png) · 提取方式 pdf_text

| 行号 | return Level | (pk, sk) N | TABLE ω | I: HQC parameter sets ωe = ωr Reed-Solomon Reed-Muller |
| --- | --- | --- | --- | --- |
| 2026-OptHQC-P002-T02-R001 | HQC-1 | 17,669 | 66 | 75 \[46,16,31\] \[384,8,192\] |
| 2026-OptHQC-P002-T02-R002 | HQC-3 | 35,851 | 100 | 114 \[56,24,33\] \[640,8,320\] |
| 2026-OptHQC-P002-T02-R003 | HQC-5 | 57,637 | 131 | 149 \[90,32,59\] \[640,8,320\] |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—As post-quantum cryptography (PQC) becomes in- creasingly critical for securing future communication systems, the performance overhead introduced by quantum-resistant al- gorithms presents a major computing challenge. HQC (Hamming Quasi-Cyclic) is a newly standardized code-based PQC scheme designed to replace classical key exchange methods. In this paper, we propose OptHQC, an optimized implementation of the HQC scheme to deliver high-performance cryptographic operations. Our approach provides a comprehensive analysis of each computational blocks in HQC and introduces optimizations across all three stages: key generation, encryption, and decryp- tion. We first exploit data-level sparsity in vector multiplication to accelerate polynomial operations during vector generation. We then leverage instruction-level acceleration (e.g., AVX2) in hash computation to further improve performance. Last, we transform multiplication into lookup table indexing and optimize memory access patterns in syndrome computation and error vector recovery, which are the most computationally intensive operations in HQC. Overall, OptHQC achieves an average 55% speedup over the reference HQC implementation on CPU. 

### PDF 第 1 页

With the computational superiority of the quantum com- puter, the currently deployed cryptographic algorithms based on the integer factorization problem (e.g., RSA), the discrete logarithm problem (e.g., DH), or the elliptic-curve discrete logarithm problem (e.g., ECC) will all be broken in polynomial time. Therefore, it is crucial to update and upgrade the current algorithms to withstand quantum attacks. The National Insti- tute of Standards and Technology (NIST) has initiated the stan- dardization process to promote newly designed post-quantum cryptographic algorithms \[1\]. The selected PQC schemes in- clude CRYSTALS-Kyber \[2\], CRYSTALS-Dilithium \[3\], and Falcon \[4\], which are lattice-based, and SPHINCS+ \[5\], which is hash-based. Most recently, NIST finalized HQC as the only code-based scheme in the PQC standards \[6\]. 

### PDF 第 1 页

While HQC diversifies the KEM portfolio, its computa- tional cost is dominated by several compute-intensive com- ponents: (i) the concatenated decoding stage, where a byte- parallel Reed–Muller decoder feeds into a Reed–Solomon de- coder, which largely determines the decoding latency; (ii) the SHAKE-based seed expansion and domain-separated hashing operations used for randomness generation and key derivation; and (iii) constant-time dense-by-sparse vector and polynomial multiplications, thereby exerting significant pressure on mem- ory bandwidth. Prior evaluation shows that HQC delivered only ∼2% of Kyber’s throughput under identical conditions 

### PDF 第 1 页

\[7\]. Our profiling results on HQC, shown as in Figure 2 confirm these three hotspots as the dominant contributors to runtime, motivating the proposed optimizations to reduce overall latency. 

### PDF 第 1 页

• We implement lane-interleaved Keccak (SHAKE) with unrolled rounds, aligned loads/stores, and absorb/squeeze fusion, and provide a minimal adapter to the HQC codebase. The kernel reduces SHAKE PRNG and seed-expansion time by 2×. 

### PDF 第 1 页

• We implemented an efficient sparse × dense vector algorithm, using the polynomial shifting technique, which resulted in roughly 22% speed up at key generation, 60% speed up at encryption, and 35% speedup at decryption. 

### PDF 第 1 页

HQC.Encrypt 1 samples fixed-weight e, r1, r2, encodes m with generator G, forms u = r1+h·r2, and v = mG+s·r2+e, yielding the ciphertext as c = (u, v). Decrypt 2 computes 

### PDF 第 1 页

2026 IEEE International Symposium on Circuits and Systems (ISCAS) | 979-8-3315-7769-8/26/$31.00 ©2026 IEEE | DOI: 10.1109/ISCAS66217.2026.11562441 

### PDF 第 2 页

v−u·s and applies Reed–Muller then Reed–Solomon decoding to recover m′. Algorithm 1 HQC.PKE.Encrypt 

### PDF 第 2 页

HQC.KEM wraps the PKE using the HHK transform with implicit rejection, which consists of three subroutines as key- Gen, Encap, and Decap. KeyGen 3 samples seeds, regenerates h, draws fixed-weight secrets x and y, computes s = x+h·y, and embeds a secret σ for use in Decap. In Encap, the sender derives a session key while generating a ciphertext (calling Encrypt that encapsulates the shared secret. In Decap, the receiver decrypts the ciphertext (calling Decrypt), and then re-encrypts to verify correctness, and securely rejects invalid ciphertexts without leaking side-channel information. We reference standard parameter sets (HQC-1, -3, and -5), as shown in Table I, throughout our implementation and optimization results. 

### PDF 第 2 页

The implementation of the HQC \[8\] key encapsulation mechanism has been widely explored since its inclusion in the NIST PQC standardization process. Prior works can be grouped into four main categories: hardware, software, hardware/software co-design and side-channel–resilient im- plementations. Hardware-based studies focus on FPGA and ASIC designs that enhance performance and resource effi- ciency through pipelined polynomial multiplication, shared SHAKE modules dual-clock architectures \[9\], \[10\]. Software implementations, on the other hand, emphasize algorithmic and data-structure optimizations on general-purpose processors or embedded CPUs, such as bit-slicing, loop unrolling and memory-efficient encoding for ARM Cortex-M4 \[11\], \[12\]. The hardware/software co-design approach balances speed 

### PDF 第 2 页

and flexibility by offloading heavy computations to hard- ware accelerators while keeping control flow in software, as demonstrated in Code-Based Cryptography in IoT: A HW/SW Co-Design of HQC \[13\]. Meanwhile, side-channel–resilient implementations aim to defend against timing, power and fault attacks using constant-time decoding, masked Keccak modules and verification-based decapsulation \[14\]. In contrast, our proposed OptHQC framework targets high-performance, portable software optimization of the HQC scheme. It exploits thread-level and data-level parallelism together with vectoriza- tion to accelerate key generation, encryption and decryption, achieving significant speedups on general-purpose processors without requiring specialized hardware. 

### PDF 第 2 页

Following the HQC specification, we begin by profiling the computational cost of the KeyGen, Encrypt, and Decrypt subroutines, shown in Figure 1. The HQC execution starts with SHAKE256-based randomness generation, which produces dense coefficients directly and samples fixed-weight sparse indices for secrets and error vectors. Hash-related operations contribute roughly 5% of the overall HQC runtime. 

### PDF 第 2 页

The vector generation phase dominates the computation in KeyGen, as it constructs the sparse vectors (x, y) and the dense vector h through sampling derived from the public seed. The following computation involves polynomial multiplica- tions, usually dense-by-sparse products such as h·r2 and s·r2. All HQC wrapper operations, including KeyGen, Encrypt, and Decrypt, perform such polynomial multiplications. The encoder and decoder dominate the encryption and decryption processes. They apply a concatenated scheme combining an outer shortened Reed–Solomon (RS) code with an inner du- plicated Reed–Muller (RM) code. 

### PDF 第 2 页

We implement an adaptive ring-multiplication path that switches between sparse–dense and dense–dense strategies based on the Hamming weight of the first operand. This targets directly at the Poly Mult section in the Figure 1. The routine first counts nonzero coefficients in a1; if the number is below a sparsity threshold, the computation routes to a sparse–dense optimization. Otherwise, it uses dense Toom–Cook multiplication followed by modular reduction. 

### PDF 第 3 页

Fig. 1: Percentage breakdown of computational costs in HQC-128. The three pie charts illustrate the operation distribution in the Key Generation, Encryption, and Decryption algorithms. Poly Mult and Code Encode/Decode dominate the runtime, while SHAKE, Vector Gen, Vector Resize, and Poly Add contribute relatively minor overhead. 

### PDF 第 3 页

1) AVX-Aligned Word and Bit Rotation: Each cyclic shift decomposes into a coarse word rotation and a fine intra- word bit rotation. For word-aligned shifts, operands rotate by entire words and accumulate directly; for others, adjacent words share carry bits to maintain continuity across 64-bit boundaries. Rotated results are XORed in parallel across vector lanes. 

### PDF 第 3 页

Polynomial buffers are stored as contiguous word arrays aligned to AVX2 widths, enabling uniform memory access. A final masking step enforces the (XN −1) modulus when the polynomial length is not a multiple of the word size. This layout sustains high throughput, minimizes control divergence, and preserves constant-time execution independent of secret data. 

### PDF 第 3 页

2) Threshold-Aware Scheduling: A hybrid scheduler selects between sparse–dense and dense kernels based on the observed Hamming weight. For small fixed weights ω, the sparse path replaces convolution with ω cyclic shifts and XORs; for denser inputs, it falls back to the dense routine with modular reduction. 

### PDF 第 3 页

A tunable sparsity threshold, calibrated per parameter set, captures cache and vector-width effects. When placed near the empirical cross-over point, the sparse path removes large constant factors while the fallback path matches dense per- formance with no regression. The multiplication stage thus becomes bandwidth-bound and highly vectorizable, comple- menting the system’s AVX2 design choices to reduce end-to- end KEM latency. 

### PDF 第 3 页

SHAKE contributes roughly 5% of end-to-end HQC cost, mainly from seed expansion, noise sampling, and key deriva- tion. We target this by widening the Keccak’s I/O and exploit- ing inter-message parallelism. 

### PDF 第 3 页

1) Vectorized I/O and round staging: The Keccak state and message buffers are arranged for 256-bit loads/stores during absorb and squeeze, reducing loop iterations and consolidat- ing data movement. The permutation (θ, ρ, π, χ, ι) remains constant-time in 64-bit operations, while state transfers occur in wide, fixed-stride bursts to keep the vector unit busy and avoid data-dependent control flow. 

### PDF 第 3 页

2) Multi-buffer parallelism and integration: When multiple SHAKE instances arise naturally (e.g., in KeyGen, Encrypt, Decrypt), they are processed in small, cache-friendly batches. This preserves interfaces and side-channel properties while measurably reducing SHAKE time within the overall pipeline. 

### PDF 第 3 页

We propose to replace per-byte multiplications with a pre- computed lookup table, as illustrated in Figure 3. Specifically, a static array (approximately 8 KB) is initialized on first use, storing the products for every combination of generator coefficient gj and byte value x. The streaming encoder maps each data byte directly to the lookup table, leaving the standard parity shift-register logic intact. This transformation reduces the inner loop to pure XOR and shift operations with linear, cache-friendly memory access. It makes each byte access a constant-time table lookup while preserving deterministic behavior and side-channel resistance. 

### PDF 第 3 页

On the decode path, we apply the same optimization tech- nique to significantly reduce the cost of compute syndromes using two nibble-sliced lookup tables (approximately 14 KB in total). A lazy initializer precomputes the contributions of αi(j−1) for all high and low nibbles, allowing each byte multiplication to be resolved through a pair of XOR lookups (hi ⊕lo) without branching. The routine remains constant-time 

### PDF 第 4 页

XOR Fig. 3: Lookup table optimization for Reed–Solomon codes. Each entry stores gj · x ∈GF(28), replacing runtime multi- plications with constant-time lookups. 

### PDF 第 4 页

and streaming-compatible while eliminating roughly 1,350 GF(28) multiplications per codeword. 

### PDF 第 4 页

All experiments were conducted on a Dell Optiplex 5050 desktop equipped with an Intel Core i7-7700 CPU 4 cores, 8 threads, 3.6 GHz, 16 GB DDR4-2400 MHz RAM, running Ubuntu 20.04 LTS. The HQC reference implementation was obtained from the official HQC website \[15\] and compared against our optimized OptHQC framework when running on our platform. 

### PDF 第 4 页

All three standardized parameter sets (HQC-1, HQC-3, and HQC-5) were benchmarked across the three cryptographic operations: KeyGen, Encrypt, and Decrypt. Each operation was executed repeatedly to mitigate system jitter, and average tim- ings were recorded using both the rdtsc cycle counter and high-resolution wall-clock timing. Functional correctness was verified against the official test vectors through the built-in unit test suite to ensure bit-for-bit consistency of ciphertexts and shared secrets. All optimizations were compiled in constant- time mode to preserve side-channel resistance. 

### PDF 第 4 页

Figure 2 summarizes the per-component runtime of the original and optimized HQC implementations, and the overall improvement of the algorithm. Across all parameter sets, the optimized design achieves 50-60% reduction in total runtime, with the largest improvements observed in Decryption due 

### PDF 第 4 页

Performance improvements remain consistent across all security levels, indicating that the optimizations scale pro- portionally with code length and parameter size rather than relying on any specific configuration. Notably, HQC-3 benefits the most due to its higher decoding depth, which amplifies the efficiency of the optimized Reed–Solomon component. 

### PDF 第 4 页

Component-Level Acceleration: Profiling results reveal that polynomial multiplication and concatenated decoding dominate HQC’s runtime, jointly contributing over 85% of total latency. The optimized implementation integrates three key accelerations: 

### PDF 第 4 页

• Sparse × Dense AVX2 Multiplication: A weight-aware rotation and shift–XOR kernel replaces dense convolu- tion, yielding 20–40% faster multiplication depending on sparsity. 

### PDF 第 4 页

• Table-Driven Reed–Solomon Decoder: Precomputed GF(28) products convert inner-loop multiplications into cache-friendly XOR lookups, reducing GF mul runtime by 20–25%. 

### PDF 第 4 页

This work presents a performance analysis and optimiza- tion framework for the HQC post-quantum key encapsula- tion mechanism. By profiling its main computation blocks, such as hashing, sampling, encoding, syndrome computation, and concatenated Reed–Muller/Reed–Solomon decoding, we identified bottlenecks and applied targeted optimizations. An optimized sparse-by-dense polynomial multiplication using vectorized shifting achieves up to 40% faster encryption, while a table-driven Reed–Solomon encoder/decoder replaces costly field multiplications with constant-time, cache-friendly operations. These optimizations collectively enhance HQC efficiency and side-channel resistance, demonstrating the po- tential of memory-efficient design for accelerating code-based PQC on general-purpose platforms. 

### PDF 第 5 页

Standards and Technology, pp. 2021–10, 2021. \[2\] J. Bos, L. Ducas, E. Kiltz, T. Lepoint, V. Lyubashevsky, J. M. Schanck, 

### PDF 第 5 页

P. Schwabe, G. Seiler, and D. Stehl´e, “Crystals-kyber: a cca-secure module-lattice-based kem,” in 2018 IEEE European Symposium on Security and Privacy (EuroS&P). IEEE, 2018, pp. 353–367. \[3\] L. Ducas, E. Kiltz, T. Lepoint, V. Lyubashevsky, P. Schwabe, G. Seiler, 

### PDF 第 5 页

and D. Stehl´e, “Crystals-dilithium: A lattice-based digital signature scheme,” IACR Transactions on Cryptographic Hardware and Embedded Systems, pp. 238–268, 2018. \[4\] P.-A. Fouque, J. Hoffstein, P. Kirchner, V. Lyubashevsky, T. Pornin, 

### PDF 第 5 页

and P. Schwabe, “The sphincs+ signature framework,” in Proceedings of the 2019 ACM SIGSAC conference on computer and communications security, 2019, pp. 2129–2146. \[6\] National Institute of Standards and Technology, “NIST Selects HQC as 

### PDF 第 5 页

Fifth Algorithm for Post-Quantum Encryption,” Mar. 2025, accessed: 2025-04-10. \[Online\]. Available: https://www.nist.gov/news-events/ news/2025/03/nist-selects-hqc-fifth-algorithm-post-quantum-encryption \[7\] B. Dong and Q. Wang, “Epquic: Efficient post-quantum cryptography 

### PDF 第 5 页

for quic-enabled secure communication,” in Proceedings of the Great Lakes Symposium on VLSI 2025, ser. GLSVLSI ’25. New York, NY, USA: Association for Computing Machinery, 2025, p. 141–146. \[Online\]. Available: https://doi.org/10.1145/3716368.3735199 \[8\] A. Ras, A. Loiseau, M. Carmona, S. Ponti´e, G. Renault, B. Smith, and 

### PDF 第 5 页

E. Valea, “Optimizing hqc using frobenius additive fft on a risc-v-based system-on-chip.” \[9\] L. Roy, D. Dutta, and P. Kumar, “A fast hardware implementation of hqc,” in Proceedings of the 4th NIST Post-Quantum Cryptography Standardization Conference. Gaithersburg, MD, USA: National Institute of Standards and Technology (NIST), 2022, \[Online\]. Available: https://csrc. nist.gov/presentations/2022/a-fast-hardware-implementation-of-hqc. \[Online\]. Available: https://csrc.nist.gov/presentations/2022/ a-fast-hardware-implementation-of-hqc \[10\] S. Deshpande, C. Xu, M. Nawan, K. Nawaz, and J. Szefer, “Fast and 

### PDF 第 5 页

efficient hardware implementation of hqc,” in International Conference on Selected Areas in Cryptography. Springer, 2023, pp. 297–321. \[11\] D. Kim, J. Choi, S. Yoon, and S. C. Seo, “Optimized implementation 

### PDF 第 5 页

of hqc on cortex-m4,” ICT Express, 2025. \[12\] B. Dong and Q. Wang, “Optimizing post-quantum crypto algorithms 

### PDF 第 5 页

in embedded iot systems,” in 2025 26th International Symposium on Quality Electronic Design (ISQED), 2025, pp. 1–1. \[13\] M. Sch¨offel, J. Feldmann, and N. Wehn, “Code-based cryptography in 

### PDF 第 5 页

iot: A hw/sw co-design of hqc,” in 2022 IEEE 8th World Forum on Internet of Things (WF-IoT). IEEE, 2022, pp. 1–7. \[14\] G. Goy, A. Loiseau, and P. Gaborit, “A new key recovery side-channel 

