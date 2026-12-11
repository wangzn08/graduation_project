# Efficient Hardware Implementation of Constant Time Sampling for HQC

[PDF](../../../2023/2023-Sampler.pdf) · SHA-256 7ebab0330a71ea2ac080d9f65e72280f1bacbe8bd1a5d7de1988d32d840756a0

共 3 个表格区域、24 行、60 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2023-Sampler-P005-T01 · PDF 第 5 页 · Table I

TABLE I

[原表](2023-Sampler-P005-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| 2023-Sampler-P005-T01-R001 | PRNG Barret 1 Barret 2 Barret3 Compare N Unique Check |
| 2023-Sampler-P005-T01-R002 | (Keccak Squeeze) Read Write |
| 2023-Sampler-P005-T01-R003 | R-Barret R-LUT |
| 2023-Sampler-P005-T01-R004 | W+ |
| 2023-Sampler-P005-T01-R005 | MUL |
| 2023-Sampler-P005-T01-R006 | w\[17:0\] SUB |
| 2023-Sampler-P005-T01-R007 | FIFO MUX |
| 2023-Sampler-P005-T01-R008 | ADD |
| 2023-Sampler-P005-T01-R009 | MUX |
| 2023-Sampler-P005-T01-R010 | StatePermute MUL MUL SUB |
| 2023-Sampler-P005-T01-R011 | IP-Block W\[31:18\] |
| 2023-Sampler-P005-T01-R012 | n- |
| 2023-Sampler-P005-T01-R013 | read_addr read_data write_addr |
| 2023-Sampler-P005-T01-R014 | Memory Interface write_data |

## 2023-Sampler-P005-T02 · PDF 第 5 页 · Table I

TABLE I

[原表](2023-Sampler-P005-T02.png) · 提取方式 pdf_text

| 行号 | FUNCTION. Impl. | * NOTES \[Cycles\] | THAT THE DIFFERENT Latency / \[us\] | DESIGN WAS FPGA. Frequency \[MHz\] | FPGA LUT | IMPLEMENTED FF | ON A Resources BRAM |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2023-Sampler-P005-T02-R001 | HW/SW \[5\]* | 3074 | / 30.7 | 100 | 925 | 192 | 0 |
| 2023-Sampler-P005-T02-R002 | HLS \[4\] | 3726 / | 24.35 | 153 | 1472 | 1021 | 1 |
| 2023-Sampler-P005-T02-R003 | Original Alg. | 2602 / | 20.82 | 125 | 469 | 265 | 0 |
| 2023-Sampler-P005-T02-R004 | New Alg. | 115 / | 0.86 | 133 | 453 | 170 | 0 |

## 2023-Sampler-P006-T01 · PDF 第 6 页 · Table II

TABLE II

[原表](2023-Sampler-P006-T01.png) · 提取方式 pdf_text

| 行号 | MICROSECONDS, Impl. | FREQUENCY IMPLEMENTATIONS Latency \[Cycles\] | AND FOR THE / \[us\] | FPGA HQC-128 Freq. \[MHz\] | RESOURCES KEYGEN LUT | OF DIFFERENT FUNCTION. Resources FF | BRAM |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2023-Sampler-P006-T01-R001 | HLS \[4\] | 40427 | / 269.5 | 150 | 11484 | 8798 | 6 |
| 2023-Sampler-P006-T01-R002 | ⊢Poly-Mult. | ⊢21418 | / 142.79 | 150 | ⊢6175 | ⊢3701 | 0 |
| 2023-Sampler-P006-T01-R003 | HW/SW \[5\] | 56000 | / 560 | 100 | 8000 | 2400 | 3 |
| 2023-Sampler-P006-T01-R004 | This work | 6492 | / 46 | 141 | 13834 | 6963 | 2.5 |
| 2023-Sampler-P006-T01-R005 | ⊢R-Module | ⊢4885 | / 34.65 | 141 | ⊢2956 | ⊢862 | 0 |
| 2023-Sampler-P006-T01-R006 | KYBER \[13\] | 3800 / | 23.75 | 160 | 7412 | 4644 | 3 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—HQC is one of the code-based finalists in the last round of the NIST post quantum cryptography standardization process. In this process, security and implementation efficiency are key metrics for the selection of the candidates. A critical compute kernel with respect to efficient hardware implemen- tations and security in HQC is the sampling method used to derive random numbers. Due to its security criticality, recently an updated sampling algorithm was presented to increase its robustness against side-channel attacks. In this paper, we pursue a cross layer approach to optimize this new sampling algorithm to enable an efficient hardware imple- mentation without comprising the original algorithmic security and side-channel attack robustness. We compare our cross layer based implementation to a direct hardware implementation of the original algorithm and to optimized implementations of the previous sampler version. All implementations are evaluated using the Xilinx Artix 7 FPGA. Our results show that our approach reduces the latency by a factor of 24 compared to the original algorithm and by a factor of 28 compared to the previously used sampler with significantly less resources. Index Terms—HQC, PQC, code-based cryptography, KEM, sampling 

### PDF 第 1 页

We acknowledge that the key idea of this paper (performing the uniqueness check of the polynomials in explicit rather than support representation) was published in Fast and Efficient Hardware Implementation of HQC, Appendix 1.B, by Deshpande et al. during the review process of this paper. Therefore, we do not further pursue a conference publication. 

### PDF 第 1 页

Quantum computers are expected to revolutionize sectors such as medicine, materials science, and artificial intelligence once they reach maturity with adequate computing power. However, they also pose serious threats on communication security, and it is expected that it is possible to break State of the Art (SoA) public key cryptography by the end of this decade \[1\]. Therefore, the United States National Institute for Standards and Technology (US NIST) is currently conducting a process to find new, quantum computer resistant crypto- graphic algorithms (Post-Quantum Cryptography or PQC) \[2\]. Hamming Quasi Cyclic (HQC) \[3\] is one of the code-based candidates for standardization that has advanced to the final round of the NIST PQC process. Compared to the already stan- dardized lattice-based algorithm KYBER, implementations of code-based algorithms have both a larger computational complexity and larger memory footprint. However, viable alternatives to lattice-based algorithms are already required today in case that the relatively new lattice-based algorithms turn out to be insecure in future (Crypto Agility). As a 

### PDF 第 1 页

result, the application requirements in environments such as the Industrial Internet of Things (IIoT), which are limited by computing power and available energy but have strict timing constraints, can often only be met by using dedicated hardware accelerators. For such applications, several papers on hardware imple- mentations have already been published. The authors of HQC proposed a High-Level Synthesis (HLS)-based design that outperforms the remaining code-based candidates in the final round of the NIST process \[4\]. A HW/SW co-design of HQC that targets IoT applications was proposed in \[5\], and the authors found that the memory and the sampling unit are the main contributors to the area requirement. Furthermore, they showed that sampling and polynomial multiplication are the main drivers of the HQC latency. One of these bottlenecks, the polynomial multiplication, was addressed by the LEAP multiplier in \[6\]. Secure and efficient sampling algorithms to derive random numbers are still a subject of research, and a detailed study of different algorithms and protection measures with respect to power side channels was conducted in \[7\]. While their focus was on algorithms rather than hardware implementations which ensure robustness against power SCAs, the authors also provided a hardware implementation, which, however, requires significant computation time and was designed primarily for BIKE, the other code-based candidate in the NIST process. Recently, the authors of HQC introduced an updated, more secure sampling procedure based on Sendrier’s modified Fisher-Yates approach \[8\] as a response to successful timing SCAs on the HQC sampling procedure \[9\]. In conclusion, the focus of research so far has been mainly on polynomial ring multiplication. But for the other critical factor – the new sampling algorithm – an efficient solution has yet to be explored. Existing implementations are either prone to timing SCAs or have high computation time. In this paper, we present to the best of our knowledge the first cross-layer approach for this new sampler. We in- vestigate how the interrelationships between the algorithmic layer, which provides the base for a timing SCA-resistant implementation, and the hardware implementation layer can be exploited to maximize implementation efficiency without comprising security. Our new contributions are: 

### PDF 第 2 页

1) A reduction of the computational complexity from O(n2) to O(n) through a new approach to represent the polynomials during the sampling procedure. 2) A hardware implementation with a pipelining scheme that is robust against timing side channel attacks. The resource efficiency (latency / number of required FPGA resources) is increased by jointly considering the im- plementation of the sampling procedure and polynomial ring arithmetic. 3) A detailed comparison of implementation results of a standard implementation, our cross layer approach and optimized implementations of the previous sampler on a Xilinx Artix 7 FPGA. Our new algorithm requires an update of the original HQC specification, as the random numbers derived from the same seed are not equal to the original algorithm. However, since standardization is still in progress, we encourage to adopt these changes as they do not add complexity to software implementations nor reduce security. This paper is structured as follows. In Section II, a back- ground of HQC and the sampling algorithm will be provided. In Section III, the algorithmic improvements will be explained. In Section IV, the hardware design will be presented. In Section V, the results of the hardware implementation will be provided, evaluated and compared with the SoA. In Section VI, we draw a conclusion. 

### PDF 第 2 页

HQC \[3\] is a Key-Encapsulation Mechanism (KEM) and its security is based on the hardness of the syndrome decoding problem. Its design rational bases on concatenated Reed- Muller/Reed-Solomon code C and erroneous codewords are generated by adding and multiplying random values on the secret message to hide the same. These arithmetic operations are performed on sparse (low hamming weight) and dense (high hamming weight) polynomials v in the ring R = F2\[X\]/(Xn −1), and v can be represented in two different ways: 

### PDF 第 2 页

1) Explicit representation: A bit array v of length n = 17669 where each bit entry vi represents the coefficient vi in v = Pn−1 i=0 vi · xi. The explicit representation is used for dense polynomials. 2) Support representation: An array c of length ω ≤75, where each integer entry ci represents the coordinate of a non-zero coefficient in the corresponding v: v = Pω−1 i=0 xci. The support representation is used for sparse polynomials. HQC is available in three different parameter sets, in this work we refer to HQC-128. Besides the arithmetic in R, the major contributor to the computational complexity of HQC is the sampling procedure \[5\], where random error polynomials are generated through the expansion of a secretly, truly random generated seed using the Extendable Output Function (XOF) SHAKE \[10\]. For HQC to operate securely and correctly, the sampled error polynomials must fulfill two criteria. First, as 

### PDF 第 2 页

the sampling procedure directly involves the computation of security critical values, a constant execution time (independent from the sampled values) is a crucial countermeasure against SCAs. In addition, the sampled errors must meet strict require- ments regarding their Hamming weight ω, since a too low Hamming weight would allow attacks on the KEM, and a too large Hamming weight would mean that the original message could not be decrypted by the communication partners as it would exceed the error correction capability of C. Therefore, Algorithm 1 has been proposed by the HQC authors based on the previous works of Sendrier \[8\] to meet both requirements. The algorithm operates with the error polynomials in their support form and, if required, converts them to explicit repre- sentation once the sampling is completed (Line 12). An array with ω random words is generated through the expansion of seed with SHAKE in Line 1. This randomwords array is further processed in the mod loop, which implements the ”sampling with bias” as introduced by Sendrier \[8\]. In unique check loop, each of the sampled values in support are compared with all previously sampled values. If there is a duplicated value, the found flag is set and support\[i\] receives the loop iterator i as a value instead. Because of the biased sample in Line 3 and the fact that unique check loop iterates backwards, the condition support\[i\] ≥i is always satisfied. These measures guarantee that the hamming weight of the resulting polynomial is exactly ω. 

### PDF 第 3 页

where h is a dense polynomial which is directly sampled through seed expansion by using SHAKE, and x and y are sparse (error) polynomials with hamming weight ω sampled with Algorithm 1. 

### PDF 第 3 页

Description: The uniqueness check during the sampling procedure ensures that each of the sampled values occurs only once, thus guaranteeing the Hamming weight of the result. In the support representation in Algorithm 1, each element of the array holds the coordinate of a ”1” coefficient in the polynomial. To ensure that the same coordinate only occurs once in the array, a comparison with all previously sampled coordinates in the array is required, as all of them could hold the same coordinate. This causes the computational complexity of the algorithm to be O(ω2). Improvement: We propose to store the sampled values in explicit representation instead. There, a single comparison with the currently stored coefficient bit vi at the sampled coordinate ci is necessary to determine the uniqueness of this value, thus significantly reducing the complexity from O(ω2) to O(ω). Security: On our target platform (FPGA), the polynomials are stored in Block Random Access Memory (BRAM) or Look Up Tables (LUTs) without any intermediate cache, thus guaranteeing a memory address independent access latency. On other platforms, this measure can induce side channel at- tack possibilities depending on the hardware architecture. For architectures with address dependent memory access latency secret information (in this case the location of the word inside the corresponding array) can be leaked. This is for example the case for software implementations on cache-based computer architectures. Hardware: The major drawback of this method is that it increases the memory requirement for the polynomial by a factor of 15.7 (17669 bits instead of 1125 bits), thus memory has to be traded-off against runtime. Furthermore, for the subsequent polynomial multiplication in R to be efficient, one of the polynomials (y, see Equation 3) needs to be available in support representation. Compatibility: This optimization is bit-true, thus it main- tains seed compatibility. 

### PDF 第 3 页

Description: The algorithm can be further improved to enable an efficient pipelining scheme that increases the hard- ware throughput, i.e. number of coordinates sampled per time. In Algorithm 1, the mod_loop requires the first ele- ment, randomwords\[0\], to calculate support\[0\], whereas the 

### PDF 第 3 页

unique_check_loop requires support\[ω −1\] in its first iteration, thus introducing a data dependency between both loops which prohibits efficient pipelining. Improvement: We suggest an implicit inversion of the randomwords array, where the first word returned by prng is used as randomwords\[ω −1\] instead of randomwords\[0\]. Using this approach, the mod_loop and unique_check_loop loops can be combined into a single loop, allowing efficient pipelining. Since SHAKE (the prng algorithm) returns random values sequentially, it is possible to operate directly on the returned word in the pipelined loop instead of waiting for the random array to be returned as a whole, as described in our improved Algorithm 2. Security: Given that SHAKE is a cryptographically secure XOF \[10\], it holds that prng returns uniformly randomly dis- tributed words. Hence, from a security perspective, the quality of the content in randomwords\[i\] and randomwords\[i + 1\] is equivalent ∀i in the given context. Hardware: Pipelining and concurrent execution can signif- icantly reduce the time it takes to sample a polynomial. In addition, including random words and support computation in the same pipeline loop eliminates the BRAM required to store these arrays as a whole. Compatibility: Seed compatibility is not given since the same seed yield to different sampled polynomials compared to the reference implementation supplied by the authors of HQC. Therefore, it requires an update of the original algorithmic specification, e.g. by replacing randomwords\[i\] in Line 3 in Algorithm 1 with randomwords\[ω −1 −i\]. 

### PDF 第 3 页

C. Decreasing memory footprint: Joint consideration of the sampling and arithmetic in R = F2\[X\]/(Xn −1) 

### PDF 第 3 页

Description: In SoA implementations, sampling and the arithmetic in R are treated as separated functions without considering synergies between both to increase their efficiency (number of hardware resources and latency). Memories are used in the following way for these two functions (e.g. \[4\] \[5\]): 

### PDF 第 4 页

1) h is sampled and stored in the Random Access Memory (RAM) (RAM0) in explicit representation. 2) x is sampled and stored in RAM1 in explicit represen- tation. 3) y is sampled and stored in RAM2 in support represen- tation. 4) z′, the product of h and y, is computed and stored in RAM3. The product of h and y requires twice the storage of the explicit representation. 5) z is calculated by the modular reduction of z′ and adding x. 

### PDF 第 4 页

Thus, four RAMs are required to execute this procedure. Notably, memory has been shown to be the major contributor to the area requirement of the HQC implementation \[5\]. Improvement: We propose the following procedure instead: 

### PDF 第 4 页

1) x is sampled and stored in RAM0 in explicit represen- tation. 2) y is sampled and stored in RAM1 in explicit repre- sentation during the uniqueness check, and concurrently stored in RAM2 in support representation. The support representation of y is later required for the dense-sparse polynomial multiplication. 3) h is sampled and stored in RAM1, thus overwriting the no longer required explicit representation of y. 4) z is computed and stored in RAM0. Each intermediate result of z is reduced modulo Xn −1, thereby only requiring storage for single explicit representation. 

### PDF 第 4 页

1) It eliminates the need for an additional RAM when sam- pling the sparse polynomial y in explicit representation (see Section III-A), since RAM1 can be reused for h after sampling y. 2) x can directly be stored inside the result RAM for z, thus removing its requirement for an additional RAM. 3) The required memory size for z is halved. 4) The schoolbook approach in \[4\] and \[5\] multiplies h · y wordwise, i.e. each memory word in h is multiplied by each coordinate in y based on a windowing method. The intermediate results are stored in RAM0 and repeatedly added to the subsequent intermediate results (which corresponds to an XOR operation since the elements of the polynomial are in F2). This procedure can be used to implicitly add x during the multiplication steps by preloading x instead of zeros into RAM0, thus eliminating the need for an additional computation step. This requires to use the schoolbook approach instead of the optimized LEAP multiplier \[6\]. 

### PDF 第 4 页

1) latency reduction through the optimizations described in Sections III-A and III-B, and 2) hardware resources reduction through the optimiza- tions described in Sections III-B and III-C. In this chapter, we present the challenges and solutions of our hardware design which incorporates the above optimiza- tions. 

### PDF 第 4 页

The major challenge of a pipeline schedule for Algorithm 2 is to ensure that no secret information gets leaked through the execution time. Here, the two critical operations are the modulo operation in Line 3 and the uniqueness check procedure and its measures. For fixed modulus, the Barrett Reduction \[11\] is often used in hardware implementations to ensure constant time calculation and resource efficiency. This replaces the division with two multiplications, subtractions and shifts using a pre- computed reduction factor R instead, see Algorithm 3. How- ever, the modulus of the sampling algorithm is not fixed, but is in the range \[n, n −ω\], and therefore requires the storage of ω precomputed 18-bit values of R. For the given range with ω = 75, we observed the following dependency, which drastically reduces the required storage from 18 · ω bits to ω + 18 bits at the cost of one addition and subtraction: 

### PDF 第 4 页

Ri−1 = Ri −14 + LUT\[i\], (4) 

### PDF 第 4 页

where LUT is a precomputed one-bit array of length ω and R0 = 232 n−(ω−1). 

### PDF 第 4 页

For the uniqueness checking procedure, we ensure a con- stant time implementation as follows. We assume that the polynomial v is stored in w words of length mw in a BRAM that allows simultaneous reads and writes, and that one word holds multiple coordinates. If a new coordinate is to be written, the currently stored data must be read first to prevent overwriting. In a pipelined architecture, this means that in cycle i, reads belonging to the current iteration are performed, and in cycle i+1, the corresponding bit in the word is set and written to memory. This causes two challenges. First, a read- after-write hazard could occur if the same address is written and read in the same cycle (i.e., by two successive sampled values), which leads to reading obsolete data in the second access. We solve this by detecting and storing the last word 

### PDF 第 5 页

written in a register, which is used for the next write if a hazard is detected, instead of the word read from memory. Second, in most cases, if a non-unique value is found, it requires a write to a different memory word than the one previously read. However, stalling the pipeline to perform this required read would reveal secret information due to the non- constant execution time. Therefore, we locally keep record of the memory words belonging to the first ω coordinates and write them to memory at the end of the sampling procedure. The actual writing to memory is performed independently of the uniqueness of the respective values, so as not to leak information about the power. The operation principle of the pipelined sampler is presented in Figure 1. All stages are designed such that they are able to operate in parallel. The first stage of the pipeline implements the PRNG word generation. The words are generated by the SHAKE function, which works by permuting and then squeezing the internal state of the Keccak \[10\]. Our design uses an Intellectual Property (IP) core from the authors of Keccak to perform the state permutation \[12\], the squeezing is executed on a 64-bit boundary. Three pipeline stages are used to calculate the Barret Reduction, as we use a Karazuba based approach to efficiently map the multiplication to the DSP slices of our FPGA. The last two stages implement the uniqueness check and memory accesses. 

### PDF 第 5 页

The polynomial multiplication in R is implemented using a similar approach as in \[4\] and \[5\], with modifications to incorporate our proposed improvements such that addition, multiplication and reduction are executed simultaneously. To reduce the hardware complexity, we do not read and add the intermediate results in the arithmetic module as in the cited works, but instead, we implemented a modify access that XORs the data currently stored in memory with the incoming data in our memory module. This approach ensures that our hardware has similar performance (resource utilization, frequency and clock cycles) like the LEAP multiplier \[6\]. 

### PDF 第 5 页

An objective comparison for hardware implementations in the US NIST PQC process is difficult because the US NIST only specified the Xilinx Artix 7 product family as target platform. However, the devices within this family still differ significantly in terms of available resources and speed level, and comparing results from different devices (as done several times in the SoA) is not objective. Therefore, in our comparison, the same device was used as in the original HQC implementation \[4\], Xilinx Artix xc7a100tftg256-1 FPGA with the Xilinx Vivado 2020.1 software version. 

### PDF 第 5 页

In Table I we compare four different implementations to evaluate the efficiency of optimization III-A and III-B. For all implementations, we considered the hamming weight ω = 66 as required during the key generation procedure of HQC128. HW/SW and HLS refer to implementations of the previously used sampling algorithm that is susceptible to timing SCAs as described in \[9\]. Original Alg. and New Alg. present the results of our implementations of the original, new sampling procedure and our optimized one. In all implementations, the hardware of the SHAKE module is not included. However, HW/SW used the same IP block for it as the one employed in our design. As shown in the table, the implementation of the new algorithm requires less clock cycles than the two preceding 

### PDF 第 6 页

TABLE II COMPARISON OF LATENCY IN CLOCK CYCLES AND TIME IN MICROSECONDS, FREQUENCY AND FPGA RESOURCES OF DIFFERENT IMPLEMENTATIONS FOR THE HQC-128 KEYGEN FUNCTION. 

### PDF 第 6 页

versions, while increasing the security via constant time imple- mentation. The reason for this is that the old algorithm requires more random numbers to be sampled with SHAKE due to rejections, and that it operates on a non-optimal 24-bit rather than 32-bit boundary for its random values, which complicates the access pattern for typical 32-bit or 64-bit memories as used in \[5\]. Furthermore, the results in the table show that more than one order of magnitude (24×) of latency decrease is achieved through our optimizations III-B and III-A over Original Alg.. 

### PDF 第 6 页

A conclusive evaluation of the optimizations presented in this paper requires a view of the entire HQC cryptosystem, not just the sampler. Therefore, we included the joint design with the R arithmetic module in the implementation of the HQC key generation function by \[4\]. For the integration, the sampler module has been further modified to support the SHAKE-based seed expansion to sample h. The results of this integration are illustrated in Table II. As presented, our R module provides a comparable resource efficiency (latency / number of resources) like the LEAP multiplier \[6\]. In addition, optimization III-C leads to a notable reduction in the amount of memory required, which has previously been shown to be the largest area contributor in the Application Specific Integrated Circuit (ASIC) implementation of HQC \[5\]. When all optimizations are combined, the HQC key generation function is substantially faster than SoA implementations. Most importantly, the results show that our optimizations significantly reduce the performance gap between code-based and lattice-based algorithms, as shown by comparing the KYBER512 hardware implementation \[13\] to our design. 

### PDF 第 6 页

In this work, we presented to the best of our knowledge the first in-depth study on the efficient implementation of the new, more secure HQC sampling procedure. We introduced novel methodologies to implement the sampling algorithm that substantially enhances the efficiency of its hardware implementation and reduces the algorithmic complexity from O(n2) to O(n). The changes were carefully evaluated not to induce any new side channel attack possibilities or to comprise the security of the implementation. Our results show that these improvements reduce the latency of the sampling 

### PDF 第 6 页

algorithm by a factor of 24, while the hardware resources required remain comparable to those of the original sampling algorithm, particularly when implemented jointly with the ring arithmetic in HQC. Based on these changes, and the fact that HQC was already shown to be the most efficient code- based cryptosystem in the NIST process, the performance gap between code-based and lattice-based algorithms substantially decreases - from a factor of 10.5 to a factor of 1.7 in terms of execution time - by integrating our proposals into a SoA hardware design of the HQC-128 key generation function. To conclude, HQC is a very competitive alternative to KYBER in case it turns out to be insecure in the future in terms of resource efficiency. 

### PDF 第 6 页

\[1\] M. Mosca, “Cybersecurity in an Era with Quantum Computers: Will We Be Ready?” IEEE Security & Privacy, vol. 16, no. 5, pp. 38–41, 2018. \[2\] National Institute for Standards and Technology, U.S. Departement of Commerce, “Post-Quantum Cryptography,” 2023, https://csrc.nist.gov/projects/post-quantum-cryptography, 2023, Retrieved 2023-06-07. \[3\] C. A. Melchor, N. Aragon, S. Bettaieb, L. Bidoux, O. Blazy, J.- C. Deneuville, P. Gaborit, E. Persichetti, G. Z´emor, and I. Bourges, “Hamming Quasi-Cyclic (HQC),” 2021. \[4\] C. Aguilar-Melchor, J.-C. Deneuville, A. Dion, J. Howe, R. Malmain, V. Migliore, M. Nawan, and K. Nawaz, “Towards Automating Crypto- graphic Hardware Implementations: A Case Study of HQC,” in Code- Based Cryptography Workshop. Springer, 2022, pp. 62–76. \[5\] M. Sch¨offel, J. Feldmann, and N. Wehn, “Code-based Cryptography in IoT: A HW/SW Co-Design of HQC,” in 2022 IEEE 8th World Forum on Internet of Things (WF-IoT). IEEE, 2022, pp. 1–7. \[6\] Y. Tu, P. He, C¸ . K. Koc¸, and J. Xie, “LEAP: Lightweight and Effi- cient Accelerator for Sparse Polynomial Multiplication of HQC,” IEEE Transactions on Very Large Scale Integration (VLSI) Systems, 2023. \[7\] M. Krausz, G. Land, J. Richter-Brockmann, and T. G¨uneysu, “A Holistic Approach Towards Side-Channel Secure Fixed-Weight Polynomial Sam- pling,” in IACR International Conference on Public-Key Cryptography. Springer, 2023, pp. 94–124. \[8\] N. Sendrier, “Secure Sampling of Constant-Weight Words–Application to BIKE,” Cryptology ePrint Archive, 2021. \[9\] Q. Guo, C. Hlauschek, T. Johansson, N. Lahr, A. Nilsson, and R. L. Schr¨oder, “Don’t reject this: Key-recovery timing attacks due to rejection-sampling in HQC and BIKE,” IACR Transactions on Crypto- graphic Hardware and Embedded Systems, pp. 223–263, 2022. \[10\] National Institute of Standards and Technology, “FIPS PUB 202 -SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions,” https://csrc.nist.gov/Projects/post-quantum-cryptography, Retrieved 2022-02-17. \[11\] H. Becker, V. Hwang, M. J. Kannwischer, B.-Y. Yang, and S.-Y. Yang, “Neon NTT: Faster Dilithium, Kyber, and Saber on Cortex-A72 and Apple M1,” Cryptology ePrint Archive, 2021. \[12\] Bertoni, G. and Daemen, J. and Peeters, M. and Van Assche, G., “Keccak in VHDL,” https://keccak.team/hardware.html, 2022, Retrieved 2023-06- 07. \[13\] Y. Xing and S. Li, “A compact hardware implementation of CCA- secure key exchange mechanism CRYSTALS-KYBER on FPGA,” IACR Transactions on Cryptographic Hardware and Embedded Systems, pp. 328–356, 2021. 

