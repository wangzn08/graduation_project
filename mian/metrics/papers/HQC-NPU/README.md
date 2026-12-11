# Implementation and Optimization of HQC Decoding on NPU-Integrated Devices

[PDF](../../../references/HQC/HQC-NPU.pdf) · SHA-256 f287cb812b20ffe313d240066e2be2f33d96bde56ecd54db20c118b9443361cf

共 10 个表格区域、75 行、154 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## HQC-NPU-P004-T01 · PDF 第 4 页 · Table 1

Table 1: Duplicated Reed–Muller codes.

[原表](HQC-NPU-P004-T01.png) · 提取方式 pdf_text

| 行号 | parameters used in the Instance | three HQC Table 1: Reed–Muller code | parameter sets are Duplicated Reed–Muller Multiplicity | summarized in Table 1. codes. Duplicated Reed–Muller code |
| --- | --- | --- | --- | --- |
| HQC-NPU-P004-T01-R001 | HQC-128 | \[128, 8, 64\] | 3 | \[384, 8, 192\] |
| HQC-NPU-P004-T01-R002 | HQC-192 | \[128, 8, 64\] | 5 | \[640, 8, 320\] |
| HQC-NPU-P004-T01-R003 | HQC-256 | \[128, 8, 64\] | 5 | \[640, 8, 320\] |

## HQC-NPU-P010-T01 · PDF 第 10 页 · Table 2

Table 2: Extension to HQC-192 and HQC-256

[原表](HQC-NPU-P010-T01.png) · 提取方式 pdf_text

| 行号 | to HQC-192 and Tweak | HQC-256 HQC-128 | HQC-192 | HQC-256 |
| --- | --- | --- | --- | --- |
| HQC-NPU-P010-T01-R001 | Reed-Muller multiplicity | 3 | 5 | 5 |
| HQC-NPU-P010-T01-R002 | RS Code Length | 46 | 56 | 90 |
| HQC-NPU-P010-T01-R003 | Error Capacity | 15 | 16 | 29 |
| HQC-NPU-P010-T01-R004 | Chien HVX vectors | 1 | 1 | 2 |

## HQC-NPU-P013-T01 · PDF 第 13 页 · Table 3

Table 3: Paired Hexagon simulator measurements for full HQC decoding. The reported per-decode cost

[原表](HQC-NPU-P013-T01.png) · 提取方式 pdf_text

| 行号 | columns in Table 3 are the cycles per decode are then simulator/setup overhead Parameter Backend | difference between obtained by dividing separate from the ∆Pcycles | the three-iteration ∆Pcycles by per-decode estimate. ∆decodes | and one-iteration ∆decodes. This presentation Estimated Pcycles/decode | runs; the estimated keeps the fixed Speedup |
| --- | --- | --- | --- | --- | --- |
| HQC-NPU-P013-T01-R001 | HQC-128 Scalar | 488,326,812 | 512 | 953,763 | 1.00x |
| HQC-NPU-P013-T01-R002 | HQC-128 NPU-supported | 21,233,214 | 512 | 41,471 | 23.00x |
| HQC-NPU-P013-T01-R003 | HQC-192 Scalar | 678,800,028 | 512 | 1,325,781 | 1.00x |
| HQC-NPU-P013-T01-R004 | HQC-192 NPU-supported | 25,714,332 | 512 | 50,223 | 26.40x |
| HQC-NPU-P013-T01-R005 | HQC-256 Scalar | 1,405,108,650 | 512 | 2,744,353 | 1.00x |
| HQC-NPU-P013-T01-R006 | HQC-256 NPU-supported | 41,295,582 | 512 | 80,655 | 34.03x |

## HQC-NPU-P013-T02 · PDF 第 13 页 · Table 4

Table 4: Paired Pcycle breakdown of selected optimized HQC-128 decoding substages. Reed-Muller rows

[原表](HQC-NPU-P013-T02.png) · 提取方式 pdf_text

| 行号 | the 46 Reed-Muller blocks used in estimate directly per decode. decomposition of the full Substage | one HQC-128 decode. The table reports the decoder. Scalar | Reed-Solomon main optimized NPU-supported |
| --- | --- | --- | --- |
| HQC-NPU-P013-T02-R001 | Reed-Muller Hadamard | 263,175 | 17,950 |
| HQC-NPU-P013-T02-R002 | Reed-Muller find peak | 71,217 | 6,081 |
| HQC-NPU-P013-T02-R003 | Reed-Solomon syndrome | 162,312 | 3,517 |
| HQC-NPU-P013-T02-R004 | Reed-Solomon error-locator | polynomial 119,595 | 6,581 |
| HQC-NPU-P013-T02-R005 | Full decode estimate | 953,763 | 41,471 |

## HQC-NPU-P014-T01 · PDF 第 14 页 · Table 5

Table 5: Real-device latency, energy, and throughput-per-watt measurements across HQC parameter sets.

[原表](HQC-NPU-P014-T01.png) · 提取方式 pdf_text

| 行号 | The speedup, decodes/s/W, Therefore, the reported speedup rounded mean latency or because direct-energy HQC Backend | and energy-gain and energy-gain mean energy columns. measurements have higher us/decode | columns are computed values are means In particular, the run-to-run variability. uJ/decode | per run and of per-run ratios, energy-gain column decodes/s/W | then averaged over not ratios recomputed can differ from Speedup | the five runs. from the ECPU/ENPU Energy gain |
| --- | --- | --- | --- | --- | --- | --- |
| HQC-NPU-P014-T01-R001 | HQC-128 CPU scalar | 81.144 | 189.108 | 5,641.362 | 1.00x | 1.0x |
| HQC-NPU-P014-T01-R002 | HQC-128 NPU-supported | 39.173 | 10.593 | 110,083.297 | 2.07x | 18.13x |
| HQC-NPU-P014-T01-R003 | HQC-192 CPU scalar | 103.531 | 246.480 | 4,258.922 | 1.00x | 1.0x |
| HQC-NPU-P014-T01-R004 | HQC-192 NPU-supported | 56.065 | 23.645 | 53,040.740 | 1.85x | 11.77x |
| HQC-NPU-P014-T01-R005 | HQC-256 CPU scalar | 228.082 | 584.573 | 1,747.860 | 1.00x | 1.0x |
| HQC-NPU-P014-T01-R006 | HQC-256 NPU-supported | 116.333 | 36.078 | 30,497.824 | 1.96x | 16.81x |

## HQC-NPU-P015-T01 · PDF 第 15 页 · Table 6

Table 6: Run-to-run variability for the direct real-device measurements, reported as coefficient of variation

[原表](HQC-NPU-P015-T01.png) · 提取方式 pdf_text

| 行号 | HQC Backend | us/decode CV | uJ/decode CV | CPU ms/decode CV |
| --- | --- | --- | --- | --- |
| HQC-NPU-P015-T01-R001 | HQC-128 CPU scalar | 0.17% | 3.72% | 0.83% |
| HQC-NPU-P015-T01-R002 | HQC-128 NPU-supported | 0.05% | 14.84% | 59.27% |
| HQC-NPU-P015-T01-R003 | HQC-192 CPU scalar | 0.08% | 4.59% | 0.85% |
| HQC-NPU-P015-T01-R004 | HQC-192 NPU-supported | 0.21% | 34.40% | 81.44% |
| HQC-NPU-P015-T01-R005 | HQC-256 CPU scalar | 0.10% | 3.33% | 0.32% |
| HQC-NPU-P015-T01-R006 | HQC-256 NPU-supported | 0.07% | 18.66% | 22.83% |

## HQC-NPU-P016-T01 · PDF 第 16 页 · Table 7

Table 7: Process-level CPU utilization and CPU-time reduction on the real device.

[原表](HQC-NPU-P016-T01.png) · 提取方式 pdf_text

| 行号 | HQC Backend | process CPU % | CPU ms/decode | CPU reduction |
| --- | --- | --- | --- | --- |
| HQC-NPU-P016-T01-R001 | HQC-128 CPU scalar | 93.606 | 0.0803125 | 0.000% |
| HQC-NPU-P016-T01-R002 | HQC-128 NPU-supported | 1.498 | 0.0006875 | 99.145% |
| HQC-NPU-P016-T01-R003 | HQC-192 CPU scalar | 94.538 | 0.1025625 | 0.000% |
| HQC-NPU-P016-T01-R004 | HQC-192 NPU-supported | 0.678 | 0.0004375 | 99.575% |
| HQC-NPU-P016-T01-R005 | HQC-256 CPU scalar | 97.243 | 0.2268750 | 0.000% |
| HQC-NPU-P016-T01-R006 | HQC-256 NPU-supported | 0.606 | 0.0007500 | 99.669% |

## HQC-NPU-P016-T02 · PDF 第 16 页 · Table 8

Table 8: FastRPC boundary overhead on the real device. Values are means over five runs; variability is

[原表](HQC-NPU-P016-T02.png) · 提取方式 pdf_text

| 行号 | decode benchmark call per decode. and the batched HQC | as the real-device Table 8 reports path used to Ping us/RPC | latency table, while only the boundary-sensitive quantify boundary Decode-one us/decode | the “decode-one” experiment modes: a no-op amortization. Batched us/decode | makes one FastRPC ping, one-decode-per-RPC, Decode-one slowdown |
| --- | --- | --- | --- | --- | --- |
| HQC-NPU-P016-T02-R001 | HQC-128 | 552.804 | 590.640 | 39.205 | 15.07x |
| HQC-NPU-P016-T02-R002 | HQC-192 | 530.990 | 604.201 | 56.234 | 10.74x |
| HQC-NPU-P016-T02-R003 | HQC-256 | 535.708 | 629.596 | 116.104 | 5.42x |

## HQC-NPU-P016-T03 · PDF 第 16 页 · Table 9

Table 9: Run-to-run variability for the FastRPC boundary measurements, reported as coefficient of

[原表](HQC-NPU-P016-T03.png) · 提取方式 pdf_text

| 行号 | boundary overhead in Table 9. HQC | on the Ping CV | real device. Values Decode-one CV | are means over Batched CV |
| --- | --- | --- | --- | --- |
| HQC-NPU-P016-T03-R001 | HQC-128 | 1.47% | 1.93% | 0.08% |
| HQC-NPU-P016-T03-R002 | HQC-192 | 2.71% | 1.03% | 0.68% |
| HQC-NPU-P016-T03-R003 | HQC-256 | 2.73% | 2.10% | 0.11% |

## HQC-NPU-P023-T01 · PDF 第 23 页 · Table 10

Table 10: Mapping between the NPU abstraction and representative Qualcomm Hexagon HVX intrinsics.

[原表](HQC-NPU-P023-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| HQC-NPU-P023-T01-R001 | A.2 Abstraction mapping table |
| HQC-NPU-P023-T01-R002 | Abstraction HVX intrinsic realization Technical meaning |
| HQC-NPU-P023-T01-R003 | VADD Q6_Vh_vadd_VhVh Add two vectors lane by lane. |
| HQC-NPU-P023-T01-R004 | VSUB Q6_Vh_vsub_VhVh Subtract two vectors lane by lane. |
| HQC-NPU-P023-T01-R005 | VABS Q6_Vh_vabs_Vh Take the absolute value of each signed |
| HQC-NPU-P023-T01-R006 | halfword lane. |
| HQC-NPU-P023-T01-R007 | VMAX Q6_Vh_vmax_VhVh Compute the lane-wise maximum of |
| HQC-NPU-P023-T01-R008 | two vectors. |
| HQC-NPU-P023-T01-R009 | VMIN Q6_Vh_vmin_VhVh Compute the lane-wise minimum of two |
| HQC-NPU-P023-T01-R010 | vectors. |
| HQC-NPU-P023-T01-R011 | VSPLAT Q6_Vh_vsplat_R Broadcast one scalar value to all vector |
| HQC-NPU-P023-T01-R012 | lanes. |
| HQC-NPU-P023-T01-R013 | VXOR Q6_V_vxor_VV Compute bitwise XOR between two |
| HQC-NPU-P023-T01-R014 | vectors. |
| HQC-NPU-P023-T01-R015 | VAND Q6_V_vand_VV Compute bitwise AND between two |
| HQC-NPU-P023-T01-R016 | vectors. |
| HQC-NPU-P023-T01-R017 | VSHLs Q6_Vh_vasl_VhR Shift each lane left by s bits. |
| HQC-NPU-P023-T01-R018 | VSHRs Q6_Vuh_vlsr_VuhR Shift each unsigned lane right by s bits. |
| HQC-NPU-P023-T01-R019 | VROTs Q6_V_vror_VR Rotate the whole vector register by s |
| HQC-NPU-P023-T01-R020 | bytes. |
| HQC-NPU-P023-T01-R021 | VDEAL2 Q6_W_vdeal_VVR Deinterleave two input vectors into two |
| HQC-NPU-P023-T01-R022 | reordered output vectors. |
| HQC-NPU-P023-T01-R023 | VDEALH Q6_Vh_vdeal_Vh Deinterleave halfword lanes inside one |
| HQC-NPU-P023-T01-R024 | vector. |
| HQC-NPU-P023-T01-R025 | VCMPEQ Q6_Q_vcmp_eq_VhVh Compare two vectors lane by lane and |
| HQC-NPU-P023-T01-R026 | produce a predicate mask. |
| HQC-NPU-P023-T01-R027 | VSELECT Q6_V_vmux_QVV Select lanes from two vectors according |
| HQC-NPU-P023-T01-R028 | to a predicate mask. |
| HQC-NPU-P023-T01-R029 | VREDUCE_MAX Q6_Vh_vmax_VhVh Reduce all lanes to one maximum value |
| HQC-NPU-P023-T01-R030 | with Q6_V_vror_VR using rotations and lane-wise maxima. |
| HQC-NPU-P023-T01-R031 | VREDUCE_MIN Q6_Vh_vmin_VhVh Reduce all lanes to one minimum value |
| HQC-NPU-P023-T01-R032 | with Q6_V_vror_VR using rotations and lane-wise minima. |
| HQC-NPU-P023-T01-R033 | VZERO Q6_V_Zero Generate the zero vector |

## 正文指标与公式原文

### PDF 第 1 页

Vu Minh Chau1, Nguyen Ngoc Kiet1, Pham Quang Minh1, Mai Xuan Ngoc1, Nguyen Duc Anh1, and Hoang Ta∗1 

### PDF 第 1 页

1 School of Information and Communication Technology, Hanoi University of Science and Technology, Vietnam 

### PDF 第 1 页

Hamming Quasi-Cyclic (HQC) has been selected by NIST for standardization as an additional code-based key-encapsulation mechanism, providing algorithmic diversity alongside lattice-based post- quantum cryptography. Efficient deployment of HQC on mobile and embedded platforms, however, requires careful optimization of its decoding procedure, whose Reed-Muller and Reed-Solomon com- ponents dominate the computational cost. This paper studies HQC decoding on Qualcomm Hexagon processors in NPU-integrated devices, focusing on the Hexagon Vector eXtensions (HVX) backend rather than a tensor-inference engine. We observe that HQC decoding naturally exposes vector- structured computation, including Reed-Muller reliability vectors, Hadamard-transform coefficients, Reed-Solomon syndrome vectors, finite-field products, and packed support-point evaluations. Based on this observation, we redesign the dominant decoding kernels around HVX-friendly data layouts and execution patterns, including a vectorized Reed-Muller Hadamard transform, scalar-equivalent peak selection, HVX-oriented finite-field arithmetic, vectorized syndrome computation, and shortened- support locator-root evaluation. We implement and evaluate the optimized decoder using both Hexagon simulator measurements and real-device experiments on a Snapdragon 8 Gen 2 hardware de- velopment kit. The results show that Hexagon/HVX-assisted decoding substantially reduces latency and energy consumption, improving energy efficiency by up to 18.13× while significantly offloading host CPU work. These results indicate that NPU-integrated mobile platforms can serve as effec- tive backends for structured post-quantum cryptographic decoding when the underlying kernels are reformulated around vector execution. 

### PDF 第 1 页

Post-quantum cryptography has been widely studied in recent years, since classical public-key crypto- graphic primitives based on integer factorization and discrete logarithms are vulnerable to large-scale quantum attacks \[1\]. In response to this long-term security concern, the U.S. National Institute of Standards and Technology (NIST) initiated a process to standardize quantum-resistant public-key cryp- tographic algorithms. Several families of cryptographic assumptions have been investigated as candidates for post-quantum security, including lattice-based, code-based, hash-based, multivariate-based, and isogeny-based assump- tions. Among these, lattice-based cryptography has received particularly extensive attention and crypt- analytic study from the cryptographic community. As a result, two lattice-based constructions, namely the Module-Lattice-Based Digital Signature Algorithm (ML-DSA) and the Module-Lattice-Based Key- Encapsulation Mechanism (ML-KEM) \[2, 3\], were selected for standardization. In parallel, hash-based cryptography has also made substantial progress, with the Stateless Hash-Based Digital Signature Algo- rithm (SLH-DSA) \[4\] selected as a standardized stateless hash-based digital signature scheme. Beyond lattice-based and hash-based schemes, other post-quantum directions have also seen remarkable progress. In particular, code-based cryptography has recently gained further standardization momentum, with Hamming Quasi-Cyclic (HQC) \[5, 6\] selected by NIST for standardization as an additional code-based key-encapsulation mechanism to complement and diversify the key-establishment portfolio alongside ML- KEM. Meanwhile, multivariate-based and isogeny-based signatures \[7, 8, 9\] continue to be evaluated in 

### PDF 第 2 页

NIST’s additional digital signature standardization process. These efforts emphasize the importance and urgency of cryptographic diversity, mitigating the risk of a single point of failure. HQC \[6\] relies on error-correcting codes and provides algorithmic diversity compared with lattice-based schemes. In essence, it employs a fixed concatenated code consisting of an outer Reed-Solomon code and an inner duplicated Reed-Muller code for error correction. As HQC has advanced toward standardization, recent studies have increasingly focused on its practical implementation, including software optimization, efficient finite-field arithmetic, and deployment on constrained or hardware-accelerated platforms \[5, 10, 11, 12\]. These works indicate that HQC performance is strongly influenced by how its decoding kernels are mapped to the target execution backend. Modern mobile and edge platforms increasingly integrate heterogeneous accelerators to support com- putationally intensive data-parallel workloads, including signal-processing and neural-network inference workloads \[13\]. These accelerator resources are commonly exposed as part of Neural Processing Unit (NPU) subsystems, which combine scalar, vector, and tensor-style execution units \[14\]. On Qualcomm platforms, the Hexagon processor provides Hexagon Vector eXtensions (HVX), which support wide SIMD- style vector operations and enable efficient lane-wise arithmetic, comparisons, permutations, and reduc- tions \[15\]. Although HVX is primarily designed for signal-processing and AI-oriented workloads, its vector execution model is also well suited to structured cryptographic kernels, especially those underlying code- based primitives. In this work, we study HQC decoding on Qualcomm Hexagon processors in NPU-integrated devices. More specifically, our optimized kernels target the Hexagon/HVX vector backend rather than a tensor- inference engine. HQC decoding is a natural candidate for this execution model because its dominant Reed-Muller and Reed-Solomon kernels operate on vector-structured data, including Reed-Muller relia- bility vectors, Hadamard-transform coefficients, Reed-Solomon syndrome vectors, and packed finite-field support points. At the same time, these kernels cannot be accelerated efficiently by a direct translation of the scalar decoder: the Hadamard transform requires HVX-friendly data rearrangement, peak selection must preserve the scalar tie-breaking rule, and Reed-Solomon decoding requires vectorized finite-field arithmetic and support-point evaluation. We therefore decompose the HQC decoder into its Reed-Muller and Reed-Solomon components and redesign the dominant decoding kernels around HVX-friendly data layouts and execution patterns. The goal is not only to reduce processor-cycle counts, but also to improve energy efficiency and offload host CPU work on mobile and embedded platforms. 

### PDF 第 2 页

• We redesign the dominant decoding kernels around HVX-friendly data layouts and execution pat- terns. For the inner duplicated Reed-Muller code, we develop an HVX-friendly fast Hadamard transform and a vectorized peak-selection procedure that exactly preserves the scalar tie-breaking rule. For the outer Reed-Solomon stage, we introduce HVX-oriented finite-field multiplication, vectorized syndrome computation, and a shortened-support Chien search, namely a vectorized evaluation of the error-locator polynomial over the public shortened Reed-Solomon support points. In selected substage benchmarks, these optimizations reduce the Reed-Muller Hadamard transform from 263,175 to 17,950 Pcycles per decode, peak selection from 71,217 to 6,081 Pcycles, syndrome computation from 162,312 to 3,517 Pcycles, and the error-locator-polynomial-related stage from 119,595 to 6,581 Pcycles. 

### PDF 第 2 页

• We evaluate the optimized decoder using both Hexagon simulator measurements and real-device experiments. In simulator measurements, the optimized implementation reduces the full HQC- 128 decoding cost from 953,763 to 41,471 Pcycles per decode, corresponding to a 23.00× speedup and a 95.7% reduction in Pcycles. On a Snapdragon 8 Gen 2 hardware development kit, the Hexagon/HVX-assisted implementation achieves 2.07×, 1.85×, and 1.96× latency speedups for HQC-128, HQC-192, and HQC-256, respectively; improves energy efficiency by 18.13×, 11.77×, and 16.81×; and reduces host CPU ms/decode by 99.0%–99.7% across all parameter sets. 

### PDF 第 3 页

HQC implementations on different hardware backends. Recent work has explored HQC imple- mentation across a range of execution environments. On embedded CPUs, optimized HQC implementa- tions on ARM Cortex-M4 platforms have been proposed to reduce the cost of polynomial multiplication and finite-field operations \[11, 16\]. On reconfigurable hardware, several works study HQC acceleration using FPGA and RTL designs. Deshpande et al. present a hand-optimized Verilog implementation of HQC key generation, encapsulation, and decapsulation \[12\], while later RTL accelerators provide uni- fied support for HQC-128, HQC-192, and HQC-256 \[17\]. Other works target specific bottlenecks, such as sparse polynomial multiplication or Frobenius additive FFT-based multiplication on RISC-V/FPGA SoC platforms \[18, 19\]. These studies show that HQC performance strongly depends on the execution backend and the mapping of its algebraic kernels to hardware-friendly operations. 

### PDF 第 3 页

Hardware acceleration of other post-quantum primitives. Beyond HQC, hardware-aware opti- mization has also been widely studied for other post-quantum cryptographic schemes. For lattice-based schemes, several works optimize Kyber/ML-KEM and Dilithium/ML-DSA on ARM Cortex-M4 by accel- erating their number-theoretic transform and modular arithmetic kernels \[20\]. FPGA-based accelerators have also been developed for high-volume Kyber and Dilithium workloads, using parallelism and batch processing to improve throughput \[21\]. More recent hardware/software co-design efforts target open- source silicon platforms such as OpenTitan, where specialized big-number accelerators are used to speed up NTT-based PQC primitives \[22\]. Compared with these CPU, microcontroller, FPGA, and RISC- V/SoC implementations, our work focuses on NPU-integrated Qualcomm platforms and studies how HQC decoding can be mapped to Hexagon/HVX vector operations to improve execution time, energy efficiency, and CPU offload. 

### PDF 第 3 页

Organization. The remainder of this paper is organized as follows. Section 2 reviews the fundamental background on first-order Reed-Muller codes, Reed-Solomon codes, the HQC concatenated-code struc- ture, and the NPU/HVX execution model used throughout the paper. Section 3 presents the proposed HQC decoding optimizations. Section 4 evaluates the proposed implementation using both Hexagon simu- lator measurements and real-device experiments, reporting latency, energy efficiency, and CPU-offloading benefits. Section 5 concludes the paper. Finally, Section A provides supplementary implementation de- tails, including pseudocode for the main optimized kernels and the mapping between the abstract vector operations and Qualcomm Hexagon HVX intrinsics. 

### PDF 第 3 页

We use the following notation throughout the paper. Let Z denote the ring of integers, and let F2 denote the binary finite field. For q = 28, we write Fq for the finite field used by the Reed-Solomon component of HQC. For a positive integer m, let \[m\] = {1, . . . , m}. Vectors are denoted in boldface, e.g., x, and xi denotes the i-th coordinate of x. 

### PDF 第 3 页

The parameters of RM(1, m) are n = 2m, k = m + 1, d = 2m−1, where n is the code length, k is the dimension, and d is the minimum Hamming distance. Decoding first-order Reed-Muller codes can be performed efficiently using the fast Hadamard transform. Given a received vector y = (yx)x∈Fm 2 , the decoder first maps its binary entries to the bipolar representation zx = (−1)yx. For each a ∈Fm 2 , it computes the correlation W(a) = X 

### PDF 第 4 页

Let R = Fq and let S = {α1, . . . , αn} ⊆R be a set of distinct evaluation points with n ≤q. For a message polynomial m(X) ∈Fq\[X\] satisfying deg(m) < k, the Reed-Solomon code of length n and dimension k is defined as RS(n, k) =   m(α1), . . . , m(αn)  : m(X) ∈Fq\[X\], deg(m) < k 	 . 

### PDF 第 4 页

where E is the set of error positions. The roots of Λ(X) identify the error locations, and the corresponding error values are then recovered from the error-evaluator polynomial. Finally, these errors are subtracted from r to obtain the original codeword. Although Reed-Solomon codes are introduced above in the evaluation-code form, the HQC decoder uses a shortened cyclic/parity-check representation. In this representation, the received word is viewed as a polynomial r(X) = Pn1−1 i=0 riXi, and syndrome values are computed by evaluating this polynomial at the prescribed check points. Thus, valid codewords have zero syndromes at these check points. 

### PDF 第 4 页

HQC relies on a concatenated-code construction in which the inner and outer codes are Reed-Muller and Reed-Solomon codes, respectively. More precisely, HQC uses an outer code with parameters \[ne, ke, de\] over Fq and an inner binary code with parameters \[ni, ki, di\] over F2, where q = 2ki. Each symbol of Fq is mapped bijectively to a codeword of the inner code, which induces a binary mapping 

### PDF 第 5 页

In this work, the term refers to the data-parallel execution model exposed by vector accelerators such as Qualcomm Hexagon HVX \[15\]. Rather than describing the optimized decoder solely in terms of processor-specific instructions, we model the accelerator as a finite-lane vector machine. This abstrac- tion is sufficient for the Reed-Muller and Reed-Solomon optimizations considered in this work, since their dominant operations consist of regular lane-wise arithmetic, finite-field products, permutations, and reductions. We mainly focus on the HQC-128 parameter set. The same optimization principles also apply to the other HQC parameter sets, with the corresponding changes in block sizes and the number of required vector blocks. Let L denote the number of lanes in a vector register, and let 

### PDF 第 5 页

The complete mapping between the abstract vector operations and the corresponding Qualcomm Hexagon HVX intrinsics is provided in Section A.2. 

### PDF 第 5 页

3.1 Motivation and Challenges 

### PDF 第 6 页

whose butterfly stages consist of regular additions, subtractions, and data rearrangements. The summary of HQC decoding components is illustrated in Figure 1. In the Reed-Solomon component, syndrome values, finite-field products, and evaluations over the shortened support can also be organized as packed vectors. These structures match the lane-wise execution model of HVX and make it possible to exploit data-level parallelism beyond a scalar CPU implementation. At the same time, HQC decoding cannot be efficiently accelerated by a direct translation of the scalar decoder. For Reed-Muller decoding, the Hadamard transform requires an HVX-friendly memory layout and a careful sequence of vector rearrangements. Moreover, the final peak-selection step must preserve the scalar decoder’s tie-breaking rule, since different choices among equal-magnitude Hadamard coefficients may lead to different decoded outputs. Therefore, vectorization must preserve not only performance but also bit-level equivalence with the scalar reference behavior. The Reed-Solomon stage introduces a different set of challenges. Finite-field multiplication over F28, syndrome computation, locator-root evaluation, and error-locator-polynomial updates involve a mixture of regular vector operations and scalar control logic. In particular, the additive-FFT-style root evaluation used in scalar implementations contains sequential dependencies and irregular memory-access patterns that are not well aligned with HVX execution. We therefore redesign the dominant Reed-Solomon kernels around HVX-oriented scalar-by-vector finite-field multiplication, vectorized syndrome computation and shortened-support Chien search. We describe the optimized implementation for the HQC-128 parameter set. The same optimization principles extend to HQC-192 and HQC-256, with changes in block sizes and the number of required vector blocks. 

### PDF 第 6 页

Decoding vs. Full Decapsulation. HQC decapsulation proceeds in two stages: it first recovers a noisy codeword by combining the ciphertext with the secret key through a sparse polynomial multipli- cation, and then applies the concatenated decoder to that noisy codeword. This paper optimizes only the second stage—the decoding of the noisy codeword, i.e., the entry point of the pipeline in Figure 1. The polynomial-multiplication stage that produces the noisy codeword is a separate and comparably significant cost in HQC implementations, and has been the subject of dedicated accelerators, including sparse-polynomial multipliers \[18\] and Frobenius additive-FFT multipliers \[19\]; it is orthogonal to the 

### PDF 第 7 页

This produces an integer reliability vector that is subsequently used as the input to the Hadamard transform. For HQC-192 and HQC-256, the same aggregation procedure is used with multiplicity five. 

### PDF 第 7 页

After expansion, the Reed-Muller decoder applies the fast Hadamard transform for RM(1, 7). The current vector is split into two paired parts x = xL∥xR, then the decoder computes the lane-wise sum and difference, yL = xL + xR, yR = xL −xR, 

### PDF 第 7 页

and concatenates them to form the next transform state y = yL∥yR (Figure 2). We utilize the VDEALH intrinsic to split vector x before computing element-wise addition and subtraction in parallel using VADDH and VSUBH, respectively. The transform consists of seven butterfly stages for the 128-point Hadamard transform. The complete procedure is given in Algorithm 1. 

### PDF 第 7 页

and reduces it to the global maximum magnitude M. All lanes satisfying |ˆxi| = M are then marked as peak candidates. To enforce the scalar tie-breaking rule, the decoder keeps the original index of each candidate lane and replaces every non-candidate lane by a sentinel value larger than any valid index. Thus, the remaining problem becomes a vector minimum reduction over the candidate indices. The result is exactly the smallest index attaining the maximum magnitude. Finally, the sign of the selected coefficient ˆxi⋆determines the decoded Reed-Muller output bit. The detailed procedure is given in Algorithm 2. 

### PDF 第 8 页

For HQC-128, the shortened Reed-Solomon code has length n1 = 46, message length k = 16, and error- correction parameter δ = 15. Given a received word c = (c0, . . . , c45), the decoder computes 2δ = 30 syndromes, derives the error-locator polynomial σ(x), identifies its roots over the shortened support, computes error magnitudes, and corrects the received word \[6\]. 

### PDF 第 8 页

Reed-Solomon decoding involves several polynomial operations over F28, where finite-field multiplication is one of the main costs. We use two multiplication strategies depending on the execution pattern: table- driven multiplication for scalar operations, and an HVX-oriented bit-serial method when many products are computed in parallel. A. Table-driven multiplication. For scalar products, we use logarithm and antilogarithm tables. The antilogarithm table stores powers of the primitive element α, while the logarithm table maps each nonzero field element to its exponent with respect to α. Thus, instead of multiplying two field elements directly, we compute 

### PDF 第 8 页

After the eight bit positions are processed, each lane of z contains abi. The xtime and scalar vector multiplication procedures are given in Algorithm 3 and Algorithm 4, respectively. 

### PDF 第 8 页

The first 2δ lanes correspond to syndrome values, while the remaining lanes are padding. The decoder invokes the pre-described vector multiplication for each received symbol cj and aj to get the output: cjaj = (cjαj, cjα2j, . . . , cjα(2δ)j, 0, . . . , 0) 

### PDF 第 8 页

After all j ≥1 terms are processed, the constant term c0 is broadcast to all lanes and XORed into the accumulator: S = s ⊕VSPLAT(c0). 

### PDF 第 9 页

A position is marked as erroneous when the locator polynomial evaluates to zero at this point. The HQC specification describes this step using an additive FFT, which is well suited to scalar CPU im- plementations due to its asymptotically efficient polynomial evaluation structure. However, additive FFTs contain several sequential data dependencies and irregular memory-access patterns that limit their efficiency on HVX-style vector accelerators. Therefore, in our implementation, we instead use a shortened- support Chien search \[23\], whose evaluation pattern maps more naturally to lane-wise SIMD execution. In particular, we evaluate the locator polynomial only on the public support points of the shortened code. To expose vector parallelism, the powers of all support points are packed into vectors. For each degree j, we define pj = (xj 0, xj 1, . . . , xj n1−1, 0, . . . , 0) ∈F64 28, 0 ≤j ≤δ, 

### PDF 第 9 页

r = σ0p0 ⊕σ1p1 ⊕· · · ⊕σdpd =   σ(x0), . . . , σ(xn1−1), 0, . . . , 0  lane-wise XOR accumulation 

### PDF 第 9 页

The error-locator polynomial σ(x) is recovered from the syndromes using the Berlekamp–Massey algo- rithm \[24\]. Over 2δ iterations, the algorithm maintains the current locator σ(x), an auxiliary (previous- best) locator b(x), and their degrees. At each iteration µ it (i) computes a discrepancy as the inner product of the current locator with the most recent syndromes, 

### PDF 第 10 页

and (ii) when dµ ̸= 0, updates the locator by σ(x) ←σ(x) ⊕γ xmb(x), where γ = dµ · d−1 ρ and dρ is the discrepancy recorded at the last length change. Whenever the length-change condition 2 deg σ ≤µ holds, the algorithm promotes the saved locator to the auxiliary polynomial b(x), resets the shift counter m, and updates the tracked degrees. Unlike the Reed-Muller stages and the syndrome and root-search kernels, the Berlekamp–Massey recurrence is inherently sequential: the discrepancy at iteration µ depends on the locator coefficients produced by the preceding iterations, and the locator and auxiliary polynomials are short—at most δ + 1 = 16 coefficients for HQC-128. Vectorizing this recurrence across HVX lanes therefore yields little benefit while complicating the control flow. We accordingly keep the error-locator stage scalar and instead accelerate its dominant cost—finite-field multiplication—using the table-driven logarithm/antilogarithm method of Section 3.3.1. Each locator update and each discrepancy term is a single F28 product reduced to two logarithm lookups, one modular addition, and one antilogarithm lookup; the outer recurrence runs the full 2δ = 30 iterations, while the inner discrepancy and update loops range only over the active coefficients up to the current locator degree. With table-driven arithmetic, this stage drops from 119,595 to 6,581 Pcycles per decode (Table 4)—about 16% of the optimized HQC-128 decode—without any HVX vectorization. The full procedure is given in Algorithm 6. 

### PDF 第 10 页

3.4 Extension to HQC-192 and HQC-256 

### PDF 第 10 页

Table 2: Extension to HQC-192 and HQC-256 

### PDF 第 10 页

Although the implementation discussion above mainly focuses on the HQC-128 parameter set, the same optimization strategy extends naturally to HQC-192 and HQC-256. The three HQC variants differ primarily in the number of Reed–Muller repetitions, Reed–Solomon code dimensions, and the resulting decoding workload. For HQC-192 and HQC-256, the Reed–Muller aggregation stage generalizes directly from multiplicity 3 to multiplicity 5. Instead of summing three duplicated Reed-Muller blocks before the Hadamard trans- form, the decoder accumulates five repeated blocks using the same lane-wise HVX addition operations. Since the Reed-Muller block size remains fixed at 128 bits, the Hadamard stages and peak-selection procedure remain unchanged; only the number of vector accumulation steps increases. The Reed–Solomon decoding stage also scales naturally to the larger parameter sets. In particular, HQC-256 increases the shortened Reed–Solomon support size to 90, which exceeds the 64 halfword lanes of a single HVX vector. We therefore extend the shortened-support Chien search to a multi- vector accumulation scheme: the 90 support points are partitioned across two HVX vector accumulators, each holding 64 halfword lanes (with 38 padding lanes in the second). For each locator coefficient σj, the scalar-by-vector multiplication is performed independently on each accumulator and combined via lane-wise XOR; the final scan over the first 90 lanes returns the located-error mask. The same packed- vector accumulation strategy extends to two parallel accumulators for HQC-256. The same multi-vector accumulation idea is also used when packed evaluations exceed one HVX vector. Finally, all finite-field lookup tables, alpha-power tables, shortened-support vectors, and generator- polynomial coefficients are precomputed at compile time (alpha tables, generator polynomials) or ini- tialized once at first use (transposed power tables for the HVX paths). This allows the same decoding kernels to operate across HQC-128, HQC-192, and HQC-256 without modifying the underlying vectorized arithmetic routines. 

### PDF 第 10 页

Security scope. This work targets the performance and energy efficiency of HQC decoding on NPU- integrated Qualcomm platforms, and the evaluated backend is not constant-time. Two sources of secret- dependent behavior are present. First, following the table-driven Reed–Solomon optimization of OptHQC \[10\], our finite-field arithmetic (Section 3.3.1) replaces multiplications with logarithm/antilogarithm lookups, which use operand-dependent table indices. Second, the error-locator computation (Algorithm 6) is a branchy Berlekamp–Massey recurrence whose control flow and inner-loop bounds depend on the 

### PDF 第 11 页

This section evaluates the performance and energy efficiency of the proposed NPU-supported HQC de- coder. We first report simulator measurements for all three HQC parameter sets in terms of Hexagon processor cycles, and then provide a substage-level breakdown for HQC-128 to identify the main sources of improvement in the Reed-Muller and Reed-Solomon decoding components. Finally, we present real-device measurements on a Snapdragon 8 Gen 2 development platform for all three HQC parameter sets, report- ing latency, energy per decode, throughput per watt, and host CPU utilization. Our proof-of-concept implementation is available at github.com/Hiiamming/pqc-hqc-npu. Across all simulator and real-device runs reported below, the optimized decoder produced output identical to the reference scalar decoder on the full 256-fixture corpus for every parameter set, confirming the bit-level equivalence targeted in Section 3. All fixture corpora used for decoding are generated randomly at each iteration. We refer readers to our proof-of-concept implementation for further details. 

### PDF 第 11 页

We benchmark the implementation in two execution environments: the cycle-accurate hexagon-sim shipped with the Qualcomm Hexagon SDK, and the on-device cDSP path accessed from an Android host through FastRPC. The simulator binary is executed through the H2 minimal hypervisor and its booter entrypoint. The cDSP image is compiled with the same hexagon-clang configuration as the simulator binary, while the Android host benchmark is cross-compiled with the NDK Bionic toolchain. Throughout the evaluation, we use NPU-supported to denote the cDSP/Hexagon/HVX backend, in contrast to the scalar CPU or scalar Hexagon baselines. 

### PDF 第 11 页

In the execution context, the CPU requires a communication protocol to offload specific tasks to the NPU. Since the CPU and NPU operate in different execution domains, the CPU cannot directly invoke NPU kernels as ordinary local functions. Instead, it relies on a runtime communication mechanism, namely FastRPC \[25\], to transfer control information, pass buffer descriptors, and synchronize task execution. In this workflow, the CPU first prepares the input data in a shared I/O buffer that is accessible by both the CPU and the NPU. Rather than copying large data through the control path, the CPU passes only lightweight metadata, such as buffer handles, data sizes, and task parameters. The FastRPC stub on the CPU side marshals these arguments and forwards the request to the NPU-side runtime. The NPU runtime then dispatches the corresponding kernel, reads the input from the shared buffer, performs the computation, and writes the result back to the output buffer. Finally, the completion status is returned to the CPU, which synchronizes and reads the output. The complete workflow is visualized in Figure 4. Unfortunately, each initialization incurs a non-negligible overhead, averaging around 557 µs, which makes per-decode initialization undesirable. To address this issue, we batch multiple decoding instances and offload them to the NPU in a single communication round, thereby amortizing the extra cost. This strategy is natural in practical applications, where devices often process continuously arriving data, especially in streaming video workloads. The detailed measurement is given in Table 8. 

### PDF 第 12 页

where Nfix = 256 is the corpus size. The same estimator is used for both the scalar baseline and the NPU-supported variant, as well as for the substage breakdown. 

### PDF 第 12 页

CPU utilization. We measure the CPU cost paid by the Android host process under each backend. In the CPU-scalar configuration, this is the process that runs the scalar decoder directly on the Kryo CPU. In the NPU-supported configuration, it is the same host-side benchmark process acting as a FastRPC dispatcher: it submits batched decode work to the cDSP and waits for completion. The measurement wrapper samples /proc/<pid>/task/*/stat while the process is alive, sums the user and system jiffies across all of the process threads, and converts the tick delta using getconf CLK_TCK. We then normalize the resulting host CPU time in two ways. The process CPU percentage divides host CPU time by the wall-clock interval, so 100% corresponds to one fully loaded CPU core on the Snapdragon 8 Gen 2 platform rather than to the entire multi-core SoC. The CPU ms/decode metric divides the same host CPU time by the number of completed decodes. Finally, CPU reduction compares CPU ms/decode against the CPU-scalar baseline and therefore quantifies host-side offload only; NPU-supported decoding still consumes Hexagon cycles on the cDSP, which are reflected separately in the latency and energy measurements. 

### PDF 第 13 页

The simulator benchmark is conducted on the current 256-fixture decoding corpus for each HQC param- eter set and reports Hexagon processor cycles (Pcycles). Instead of reporting raw hexagon-sim totals as the main result, we use the paired T = 1 and T = 3 runs to expose the actual normalized cost. The ∆ columns in Table 3 are the difference between the three-iteration and one-iteration runs; the estimated cycles per decode are then obtained by dividing ∆Pcycles by ∆decodes. This presentation keeps the fixed simulator/setup overhead separate from the per-decode estimate. 

### PDF 第 13 页

Table 3: Paired Hexagon simulator measurements for full HQC decoding. The reported per-decode cost is ∆Pcycles/∆decodes from the T = 1 and T = 3 runs, not a raw total-cycle division. 

### PDF 第 13 页

Relative to the scalar baseline, the NPU-supported path is 23.00×, 26.40×, and 34.03× faster for HQC-128, HQC-192, and HQC-256, respectively. 

### PDF 第 13 页

The substage benchmark compares the scalar baseline with the NPU-supported path. Reed-Muller sub- stage costs are first estimated from paired one- and three-iteration measurements per RM block, then multiplied by the 46 Reed-Muller blocks used in one HQC-128 decode. Reed-Solomon substage costs use the same paired estimate directly per decode. The table reports the main optimized substages rather than an exhaustive decomposition of the full decoder. 

### PDF 第 13 页

Table 4: Paired Pcycle breakdown of selected optimized HQC-128 decoding substages. Reed-Muller rows are converted from per-block cost to per-decode cost by multiplying by 46 blocks. Note that this table does not include repetition aggregation, codeword loading, and other small substages. 

### PDF 第 13 页

The real-device experiments were conducted on a Snapdragon® 8 Gen 2 Mobile Hardware Development Kit, model HDK8550, based on the Qualcomm Snapdragon SM8550P application processor. According to the manufacturer specification, this platform includes an 8-core 64-bit Kryo CPU, consisting of one Arm Cortex-X3 prime core up to 3.2 GHz, four performance cores up to 2.8 GHz, and three efficiency cores up to 2.0 GHz. It also includes a Qualcomm Hexagon processor equipped with Hexagon Vector eXtensions (HVX), scalar and tensor accelerators, micro tile inferencing, Hexagon Direct Link, and support for INT4, INT8, INT16, and FP16 arithmetic. Note that the simulator speedup is measured against a Hexagon scalar baseline, whereas the real-device speedup is against the ARM Cortex CPU scalar baseline; the two are not directly comparable. The real-device measurements use the corresponding 256-fixture decoding corpus for each HQC pa- rameter set. Unlike the simulator benchmark, which reports Hexagon Pcycles, the real-device benchmark reports host-observed latency and direct device energy. Each reported value is the mean of five runs, and 

### PDF 第 14 页

Figure 5: Comparison of selected optimized decoding substages between the scalar baseline and the NPU- supported backend (ELP is abbreviated for error locator polynomial). Lower is better. 

### PDF 第 14 页

each run performs 32,000 decodes. The NPU-supported backend uses the current non-worker FastRPC path, where one batched remote call executes the full decode loop on the cDSP. Energy is measured from Android power-supply voltage/current samples with qprof disabled. Here, qprof refers to Qual- comm’s profiler for DSP/NPU utilization and clock-state diagnostics; its measurements are used only as diagnostic evidence and are not used for the energy claims. 

### PDF 第 14 页

The speedup, decodes/s/W, and energy-gain columns are computed per run and then averaged over the five runs. Therefore, the reported speedup and energy-gain values are means of per-run ratios, not ratios recomputed from the rounded mean latency or mean energy columns. In particular, the energy-gain column can differ from ECPU/ENPU because direct-energy measurements have higher run-to-run variability. HQC Backend us/decode uJ/decode decodes/s/W Speedup Energy gain HQC-128 CPU scalar 81.144 189.108 5,641.362 1.00x 1.0x HQC-128 NPU-supported 39.173 10.593 110,083.297 2.07x 18.13x HQC-192 CPU scalar 103.531 246.480 4,258.922 1.00x 1.0x HQC-192 NPU-supported 56.065 23.645 53,040.740 1.85x 11.77x HQC-256 CPU scalar 228.082 584.573 1,747.860 1.00x 1.0x HQC-256 NPU-supported 116.333 36.078 30,497.824 1.96x 16.81x 

### PDF 第 14 页

Table 5: Real-device latency, energy, and throughput-per-watt measurements across HQC parameter sets. Values are means over five runs; run-to-run variability is summarized separately in Table 6. 

### PDF 第 14 页

The decodes/s/W column is the per-run throughput (decodes/s, from the reported per-decode latency) divided by the net active power (run minus idle power); like the energy-gain column, it is computed per run and then averaged over the five runs. Across all three HQC parameter sets, the NPU-supported backend improves both latency and energy efficiency over the scalar CPU baseline. The measured speedup is 1.85× to 2.07×, and the energy gain is 11.77× to 18.13×. On the current device run, NPU-supported latency increases with the HQC parameter set size, while still reducing both wall-clock time and energy per decode relative to the CPU baseline. 

### PDF 第 15 页

Table 6: Run-to-run variability for the direct real-device measurements, reported as coefficient of variation CV = σ/µ. Latency is stable across runs; energy has higher variability because it is derived from board- level power samples. 

### PDF 第 15 页

Figure 6: Real-device energy per decode. Lower is better. 

### PDF 第 15 页

In addition to latency and energy, Table 7 reports the CPU time consumed by the benchmark host process itself. These numbers are collected by wrapping the benchmark with measure_process_cpu.sh. The script samples the process and thread accounting files under /proc/<pid>/task/*/stat while the benchmark is running, sums user and system CPU ticks, and converts them to milliseconds using the Linux clock tick rate. The same wrapper is used for both backends: for CPU scalar, the measured process runs the scalar decoder directly; for NPU-supported, the measured process mostly submits FastRPC work to the cDSP and waits for completion. The process CPU % column is the sampled host CPU time divided by the wall-clock runtime of the benchmark. It is normalized to one CPU core: 100% means the process kept one CPU core fully busy on average, not the whole multi-core SoC. The CPU ms/decode column is the same host CPU time divided by the number of completed decodes. The CPU reduction column is computed from CPU ms/decode as 

### PDF 第 15 页

The reported CPU-reduction values are computed with this formula for each paired run and then averaged. They should therefore be interpreted as the mean per-run host-side CPU offload, not as a value recomputed from the rounded mean CPU ms/decode columns in the table This metric measures host-side CPU offload only; the NPU-supported decoder still consumes Hexagon cycles on the cDSP. The process-level CPU measurements show why CPU offloading matters beyond energy alone. When the CPU consumes nearly all of one core decoding HQC, the host has less room for other application or system work. Moving the decoding workload to the NPU reduces host CPU ms/decode by 99.1%–99.7% 

### PDF 第 16 页

Table 7: Process-level CPU utilization and CPU-time reduction on the real device. 

### PDF 第 16 页

across all HQC parameter sets. This reduction is a host-side offload metric only; the NPU-supported decode still consumes Hexagon cycles, which are reflected in the latency and energy measurements above. We also isolate the FastRPC boundary cost. The batched row uses the same non-worker batched decode benchmark as the real-device latency table, while the “decode-one” experiment makes one FastRPC call per decode. Table 8 reports only the boundary-sensitive modes: a no-op ping, one-decode-per-RPC, and the batched path used to quantify boundary amortization. 

### PDF 第 16 页

The FastRPC no-op boundary alone is about 531–553 µs per call, which is much larger than the batched per-decode cost for all three HQC parameter sets. Calling FastRPC once per decapsulation is therefore 5.42× to 15.07× slower than batching the decode loop inside one remote call. Representative cached payload movement remains secondary to the boundary itself: the measured cached input overhead is on the order of 575–594 µs per RPC for the current build. Thus, the real-device NPU numbers should be interpreted as batched cDSP throughput with heavily amortized FastRPC overhead, not as the latency of an API that performs one remote call per decapsulation. 

### PDF 第 16 页

This paper presented an optimized implementation of HQC decoding on Qualcomm Hexagon processors in NPU-integrated devices. We showed that HQC decoding is well matched to the Hexagon/HVX vector execution model, since its dominant Reed-Muller and Reed-Solomon components naturally operate on vector-structured data such as reliability vectors, Hadamard-transform coefficients, syndrome vectors, finite-field elements, and packed support points. Based on this observation, we redesigned the main decoding kernels around HVX-friendly data layouts and execution patterns, including a vectorized Reed- Muller Hadamard transform, scalar-equivalent peak selection, HVX-oriented finite-field multiplication vectorized syndrome computation, and shortened-support Chien search. Our evaluation demonstrates that the proposed Hexagon/HVX-assisted implementation substantially reduces the cost of HQC decoding. In Hexagon simulator measurements for HQC-128, the optimized implementation reduces the full decoding cost from 953,763 to 41,471 Pcycles per decode, corresponding to a 23.00× speedup and a 95.7% reduction in Pcycles; the same approach yields 26.40× and 34.03× 

### PDF 第 17 页

speedups for HQC-192 and HQC-256, respectively. On the real device, where the NPU path additionally pays the FastRPC boundary cost, the batched backend improves end-to-end latency over the ARM CPU scalar baseline by 2.07×, 1.85×, and 1.96×, and improves direct-energy efficiency by 18.13×, 11.77×, and 16.81× for HQC-128, HQC-192, and HQC-256, respectively. At the same time, it reduces host-side CPU time per decode by 99.1%–99.7%, freeing the application processor for other work while the decode runs on the cDSP. Because a single FastRPC boundary crossing (531–553 µs) dominates one isolated decode, and one-decode-per-call execution costs about 591–630 µs per decode, these real-device gains are obtained by batching the decode loop into one remote call; the reported numbers should therefore be read as batched cDSP throughput with amortized FastRPC overhead rather than as the latency of a one-decode-per-call interface. These results indicate that NPU-integrated mobile platforms can provide an effective execution back- end not only for AI-oriented workloads, but also for structured post-quantum cryptographic decoding when the underlying kernels are reformulated around the available vector execution model. Our opti- mizations target the concatenated decoding stage of HQC; combining them with an accelerated sparse polynomial product for the full decapsulation path is a natural next step on the same backend. As future work, we plan to investigate fully constant-time finite-field arithmetic for all scalar and vector operations, strengthen the side-channel resilience of the backend, integrate a worker-pool cDSP schedule to further amortize host coordination, and extend the same hardware-aware optimization methodology to other code-based and post-quantum cryptographic primitives. 

### PDF 第 18 页

\[1\] Peter W Shor. Polynomial-time algorithms for prime factorization and discrete logarithms on a quantum computer. SIAM review, 41(2):303–332, 1999. 

### PDF 第 18 页

\[2\] National Institute of Standards and Technology. Module-lattice-based digital signature standard. Federal Information Processing Standards Publication 204, National Institute of Standards and Technology, 2024. 

### PDF 第 18 页

\[3\] National Institute of Standards and Technology. Module-lattice-based key-encapsulation mechanism standard. Federal Information Processing Standards Publication 203, National Institute of Standards and Technology, 2024. 

### PDF 第 18 页

\[4\] National Institute of Standards and Technology. Stateless hash-based digital signature standard. Federal Information Processing Standards Publication 205, National Institute of Standards and Technology, 2024. 

### PDF 第 18 页

\[5\] National Institute of Standards and Technology. Status report on the fourth round of the NIST post- quantum cryptography standardization process. NIST Interagency/Internal Report 8545, National Institute of Standards and Technology, 2025. 

### PDF 第 18 页

\[7\] National Institute of Standards and Technology. Nine candidates advance to the third round of the additional digital signatures for the PQC standardization process. https://csrc.nist.gov/News/ 2026/nist-advances-9-candidates-to-the-3rd-round-of-pqc, 2026. Accessed 2026-05-28. 

### PDF 第 18 页

\[8\] Ward Beullens. MAYO: Practical post-quantum signatures from oil-and-vinegar maps, 2021. 

### PDF 第 18 页

\[9\] Luca De Feo, David Kohel, Antonin Leroux, Christophe Petit, and Benjamin Wesolowski. SQISign: Compact post-quantum signatures from quaternions and isogenies. In Advances in Cryptology – ASIACRYPT 2020, volume 12491 of Lecture Notes in Computer Science, pages 64–93. Springer, 2020. 

### PDF 第 18 页

\[10\] Ben Dong, Hui Feng, and Qian Wang. OptHQC: Optimize HQC for high-performance post-quantum cryptography, 2025. 

### PDF 第 18 页

\[11\] DongCheon Kim, JunHyeok Choi, SeungYong Yoon, and Seog Chung Seo. Optimized implementation of HQC on Cortex-M4. ICT Express, 11:939–944, 2025. 

### PDF 第 18 页

\[12\] Sanjay Deshpande, Chuanqi Xu, Mamuri Nawan, Kashif Nawaz, and Jakub Szefer. Fast and efficient hardware implementation of HQC. In Selected Areas in Cryptography – SAC 2023, volume 14201 of Lecture Notes in Computer Science, pages 297–321. Springer, 2023. 

### PDF 第 18 页

\[13\] Yiran Chen, Yuan Xie, Linghao Song, Fan Chen, and Tianqi Tang. A survey of accelerator archi- tectures for deep neural networks. Engineering, 6(3):264–274, 2020. 

### PDF 第 18 页

\[16\] Ridwane Aissaoui, Jean-Christophe Deneuville, Christophe Guerber, and Alain Pirovano. A per- formant quantum-resistant KEM for constrained hardware: Optimized HQC. In Proceedings of the 21st International Conference on Security and Cryptography (SECRYPT 2024), pages 668–673. SCITEPRESS, 2024. 

### PDF 第 18 页

\[17\] Francesco Antognazza, Alessandro Barenghi, and Gerardo Pelosi. An efficient and unified RTL accel- erator design for HQC-128, HQC-192, and HQC-256. IEEE Transactions on Computers, 74(7):2306– 2320, 2025. 

### PDF 第 19 页

\[18\] Yazheng Tu, Pengzhou He, Çetin Kaya Koç, and Jiafeng Xie. LEAP: Lightweight and efficient accelerator for sparse polynomial multiplication of HQC. IEEE Transactions on Very Large Scale Integration (VLSI) Systems, 31(6):892–896, 2023. 

### PDF 第 19 页

\[19\] Antonio Ras, Antoine Loiseau, Mikaël Carmona, Simon Pontié, Guénaël Renault, Benjamin Smith, and Emanuele Valea. Optimizing HQC using frobenius additive FFT on a RISC-V-based system-on- chip. In Proceedings of the 2025 28th Euromicro Conference on Digital System Design (DSD 2025), pages 608–615. IEEE, 2025. 

### PDF 第 19 页

\[20\] Amin Abdulrahman, Vincent Hwang, Matthias J. Kannwischer, and Amber Sprenkels. Faster Kyber and Dilithium on the Cortex-M4, 2022. Published at ACNS 2022. 

### PDF 第 19 页

\[21\] Xavier Carril, Charalampos Kardaris, Jordi Ribes-González, Oriol Farràs, Carles Hernández, Vatis- tas Kostalabros, Joel Ulises González-Jiménez, and Miquel Moretó. Hardware acceleration for high- volume operations of CRYSTALS-Kyber and CRYSTALS-Dilithium. ACM Transactions on Recon- figurable Technology and Systems, 17(3), 2024. 

### PDF 第 19 页

\[22\] Emma Urquhart and Frank Stajano. Acceleration of core post-quantum cryptography primitive on open-source silicon platform through hardware/software co-design. In Cryptology and Network Security – CANS 2024, volume 14905 of Lecture Notes in Computer Science, pages 144–161. Springer, 2024. 

### PDF 第 19 页

\[25\] Qualcomm Technologies, Inc. Hexagon DSP User Guide. Qualcomm Technologies, Inc., 2018. Document 80-VB419-108. 

### PDF 第 20 页

Input: Source buffer src ∈Z128 and temporary buffer dst ∈Z128 of signed 16-bit values. Output: Hadamard-transformed vector stored in the buffer pointed to by p1. 1: p1 ←src, p2 ←dst 

### PDF 第 21 页

Algorithm 5 HVX-based vectorized syndrome computation. Input: Received word c = (c0, . . . , cn1−1) ∈Fn1 28 . Precomputed: Power table A ∈F(n1−1)×64 28 with 

### PDF 第 21 页

Equivalently, A\[j −1\]\[i\] = alpha_ij_pow\[i\]\[j\] for 0 ≤i < 2δ and 0 otherwise. The table is built once and reused across all decode invocations. Output: Syndrome vector (eS0, . . . , eS2δ−1) with eSi = c0 ⊕Ln1−1 j=1 cj α(i+1)j. 

### PDF 第 22 页

Algorithm 6 Branchy Berlekamp–Massey error-locator computation (fastest backend). Require: Syndrome vector S = (S0, . . . , S2δ−1) Ensure: Error-locator polynomial σ = (σ0, . . . , σδ) and its degree deg σ 

### PDF 第 22 页

1: σ ←(1, 0, . . . , 0); b ←(1, 0, . . . , 0) ▷locator and auxiliary polynomial 

### PDF 第 23 页

VXOR Q6_V_vxor_VV Compute bitwise XOR between two vectors. 

### PDF 第 23 页

VAND Q6_V_vand_VV Compute bitwise AND between two vectors. 

### PDF 第 23 页

VCMPEQ Q6_Q_vcmp_eq_VhVh Compare two vectors lane by lane and produce a predicate mask. 

### PDF 第 23 页

Table 10: Mapping between the NPU abstraction and representative Qualcomm Hexagon HVX intrinsics. 

