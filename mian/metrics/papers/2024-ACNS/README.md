# A Versatile and Unified HQC Hardware Accelerator

[PDF](../../../2024/2024-ACNS.pdf) · SHA-256 7a0202e835d98c6ae682ef5bbd1aea4024749d8651469d07bd1bde95a4ba7a85

共 1 个表格区域、6 行、77 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2024-ACNS-P004-T01 · PDF 第 4 页 · Table 1

Table 1. HQC top-modules w/o SHAKE256. Area × Time product is expressed

[原表](2024-ACNS-P004-T01.png) · 提取方式 pdf_text

| 行号 | Table 1. HQC in eSlices · ms. If a the three KEM modules, HQC designs sec. margin design | top-modules w/o uniﬁed top-level and Resources uniﬁed LUT | the FF | SHAKE256. is minimum BR | not DSP | Area provided, working eSlice | × freq. MHz | Time the Keygen µs | sum frequency, AT | product of the are Encap µs | is AT | resources considered. Decap µs | expressed of AT |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2024-ACNS-P004-T01-R001 | AES-128 \[6\] balanced | ✓ 13865 | 6897 | 22.0 | 8 | 6283 | 164 | 96 | 603 | 203 | 1281 | 293 | 1847 |
| 2024-ACNS-P004-T01-R002 | \[6\] high speed | ✓ 15214 | 7293 | 24.0 | 8 | 6876 | 178 | 88 | 608 | 125 | 866 | 208 | 1436 |
| 2024-ACNS-P004-T01-R003 | \[1\] HLS, perf | ✗ 36807 | 26828 | 34.0 | – | 13554 | 150 | 269 | 3652 | 594 | 8051 | 1287 | 17446 |
| 2024-ACNS-P004-T01-R004 | our | ✓ 20735 | 10834 | 27.5 | 0 | 8704 | 150 | 37 | 324 | 80 | 696 | 123 | 1075 |
| 2024-ACNS-P004-T01-R005 | AES-192 our | ✓ 20735 | 10834 | 27.5 | 0 | 8704 | 150 | 91 | 798 | 194 | 1688 | 239 | 2554 |
| 2024-ACNS-P004-T01-R006 | AES-256 our | ✓ 20735 | 10834 | 27.5 | 0 | 8704 | 150 | 173 | 1505 | 365 | 3181 | 552 | 4805 |

## 正文指标与公式原文

### PDF 第 1 页

Francesco Antognazza1(B) , Alessandro Barenghi1 , Gerardo Pelosi1 , and Ruggero Susella2 

### PDF 第 1 页

1 Department of Electronics, Information and Bioengineering - DEIB, Politecnico di Milano, Milan, MI, Italy {francesco.antognazza,alessandro.barenghi,gerardo.pelosi}@polimi.it 2 STMicrolectronics S.r.l., Agrate Brianza, MB, Italy ruggero.susella@st.com 

### PDF 第 1 页

Abstract. This work presents a hardware design for the post-quantum Hamming Quasi-Cyclic (HQC) Key Encapsulation Mechanism (KEM). We present a novel uniﬁed design allowing a runtime selection of both the cryptosystem primitive being computed (i.e., key generation, encap- sulation, and decapsulation) and the parameter set suitable to provide a security margin equivalent to the one exhibited by AES-128, AES-192, and AES-256, respectively. Despite the provided ﬂexibility, our design improves the latency (from 1.56× to 2.38×) and eﬃciency (from 1.24× to 1.88×) with respect to the state of the art on a HQC hardware accel- erator exhibiting a security margin equivalent to the one of AES-128, while providing original designs and benchmark points also for the other security margins. To the best of our knowledge, this is the ﬁrst hardware design with full compliance with the HQC speciﬁcation. 

### PDF 第 1 页

Recently, we have observed continuous advancements in the computational capa- bilities of quantum computers. IBM has been following a tight roadmap doubling the number of qubits in a single quantum processor unit (QPU) every year, surpassing in 2023 the barrier of 1, 100 qubits. Following this trend, in a few decades, the application of Shor’s algorithm will be able to solve the compu- tationally hard problems underlying most of the currently and widely deployed asymmetric cryptographic algorithms, namely the integer factorization and dis- crete logarithm problems used in RSA and ECDSA algorithms, respectively. In response to this, the USA National Institute of Standards and Technology (NIST) started a standardization process to evaluate cryptographic primitives able to withstand cryptanalysis aided by a quantum computer. While the lattice- based KEM named Kyber was selected as the ﬁrst quantum-resistant (post- quantum) Key Encapsulation Mechanism (KEM) to be standardized, NIST will 

### PDF 第 2 页

A Versatile and Uniﬁed HQC Hardware Accelerator 215 

### PDF 第 2 页

also select a code-based algorithm in the near term, choosing one among BIKE, Classic McEliece, and HQC. HQC \[2\] received a wide interest from the indus- trial and academic communities as it exhibits good performance ﬁgures as well as strong security guarantees coming from the polynomial reduction of its under- lying random quasi-cyclic (QC) syndrome decoding problem to a computation- ally hard problem, without relying on the indistinguishability of a hidden QC medium density parity check code from a QC random parity check code. Within the standardization context, eﬃcient and highly optimized hardware realizations like \[3–5\] are necessary to thoroughly assess each proposed algorithm. 

### PDF 第 2 页

Contributions. We present a novel uniﬁed hardware design allowing a run- time selection of both the cryptosystem primitive being computed (i.e., KeyGen, Encap, and Decap) and the parameter set suitable to provide a security margin equivalent to the one exhibited by AES-128, AES-192, and AES-256, respec- tively. The original aspects of the proposed design are in the eﬀective resource sharing for the realization of the distinct encoders and decoders required to manage the speciﬁc error correction codes required by the HQC functionalities to provide all the prescribed security margins. 

### PDF 第 2 页

The HQC scheme follows the arithmetic of the binary polynomial ring R = F2\[x\]/⟨xp −1⟩, where p is a prime number. With ω(a) we denote the Hamming weight of the polynomial a ∈R, and with Rw the set of all polynomials with weight w. We also consider a polynomial a = a0 + a1x + . . . + ap−1xp−1 ∈R also as a p-dimensional binary vector composed by its coeﬃcients listed in the little-endian format (i.e., a = \[a0, a1, . . . , ap−1\] ∈Fp 2). A \[n, k, d\] binary linear code is a subspace of Fn 2 with dimension k containing elements (code- words) with a minimum distance d. HQC uses a random quasi-cyclic \[2p, p, d\] code, which provides the security of the scheme, and a ﬁxed public, eﬃciently decodable, \[neni, keki, dedi\] code G derived by the concatenation of a shortened Reed-Solomon (RS) \[ne, ke, de\] outer code with a duplicated Reed-Muller (RM) \[ni, ki, di\] inner code. We denote with CSPRNG(η, S) the uniform sampling of an element from the set S using a Cryptographically Secure Pseudo-Random Number Generator (CSPRNG) seeded with η ∈{0, 1}l. HQC uses SHAKE256 as a CSPRNG, and also to build the hash functions HASH-G and HASH-K. The full HQC KEM is described in Algorithm 1. The HQC speciﬁcation deﬁnes three parameter sets hqc-128, hqc-192, and hqc-256, which match the security levels of AES-128, AES-192, and AES-256, respectively. Operatively, higher security parameters imply larger polynomials, encoders/decoders, and longer messages. 

### PDF 第 3 页

B ⌉blocks of the two operands. If one of them is sparse, each 16-bit integer determines a memory block of the dense polynomial in which a single bit will be ﬂipped. The num- ber of blocks and weight values are selected from a small Read-Only Memory (ROM) with a multiplexer to adapt those components to multiple parameter sets at run-time. A naive polynomial multiplication algorithm would require ⌈p 

### PDF 第 3 页

B ⌉2 block-wise operations. Considering that one operand always has a ﬁxed weight w, the shift- and-add algorithm is more proﬁtable: the dense operand is shifted by a number of bits speciﬁed by each index of the sparse operand and accumulated, requiring ⌈p 

### PDF 第 3 页

B ⌉1.5 block-wise operations. We further reduce the latency by work- ing with 4 indexes in parallel, and halve the accumulator size by immediately reducing modulo xp −1 the shifted polynomials. Each parameter set deﬁnes the number of indexes, which is selected from a ROM to initialize the counters appropriately and conditionally mask out some shift results when not required. The encoding of a message m using the public code G is the result of the encoding with the Reed-Solomon (RS) code, followed by the encoding with the Reed-Muller (RM) code. Codes process blocks of 8 bits (symbols) as elements of the ﬁeld F28/⟨y8+y4+y3+y2+1⟩. An eﬃcient encoder for the RS code consists in the use of a Linear Feedback Shift Register (LFSR) to compute m(x)·xne−ke mod g(x), where g(x) = (x −α) · (x −α2) · (x −α3) · · · (x −αde−1) is the generator polynomial of the RS code of a speciﬁc parameter set (α is the primitive element in F28 having representation α = x). LFSR registers are initialized to zero, and 

### PDF 第 4 页

A Versatile and Uniﬁed HQC Hardware Accelerator 217 

### PDF 第 4 页

Table 1. HQC top-modules w/o SHAKE256. Area × Time product is expressed in eSlices · ms. If a uniﬁed top-level is not provided, the sum of the resources of the three KEM modules, and the minimum working frequency, are considered. 

### PDF 第 4 页

each tap of the feedback network contains a fully combinatorial F28 multiplier with a coeﬃcient of the polynomial g(x) as the ﬁrst operand and the symbol fed back in the network as the second operand. In the ﬁrst ke cycles the symbols of the message m(x) are introduced in the LFSR and also exposed to the output. Afterwards, the content of the LFSR registers is read out obtaining the codeword c(x) in systematic form. To support multiple parameter sets, we instantiated the largest LFSR, selected the appropriate symbol to feedback, and determined the correct generator polynomial g(x) using multiplexers. For the Reed-Muller code, we apply the standard encoding process, multiplying the RS codeword vector by the RM generator matrix. Finally, the duplication is performed by copying the resulting 128 bits blocks depending on the multiplicity of each parameter sets. In contrast, correcting a corrupted codeword is a more complex task. The received codeword is de-duplicated, accumulating the bit-wise sum of the 128- bit replicas in a buﬀer using 128 adders. Since the code is a ﬁrst order RM(1, 7) code, we use the Maximum Likelihood (ML) decoder applying the fast Hadamard transform to reduce the cycle count to only O(ni log(ni)). Finding the accumula- tor index containing the maximum absolute value determines the correct message symbol. Decoding the RS codeword requires initially the computation of the syn- drome polynomial S(x) given by the evaluation of the codeword with the ﬁrst ne −ke power of α in parallel (Horner’s method). Next, the error locator polyno- mial Λ(x) is computed through the Berlekamp-Massey algorithm, and searching for its zeros via the Chien search reveals the inverse values of the error locations. Finally, the error values are retrieved from the constructed error evaluator poly- nomial Ω(x). We based our design, for all the security levels, on the algorithms introduced in \[7\] to provide an eﬃcient and highly parallelized module. Finally, the SHAKE256 module is implemented with a high-performance design per- forming a Keccak-f\[1600\] transformation in 24 clock cycles, using 64 bits wide input/output ports connected to a shared buﬀer to maximize the throughput. 

### PDF 第 5 页

the cocotb framework and the Universal Veriﬁcation Methodology. We realized a module unifying the three KEM primitives (key generation, encapsulation, decapsulation) to maximize the reuse of the shared modules. In Table 1, we report the results of the synthesis using Vivado and targeting the xc7a200tfbg484-3 Artix-7 FPGA. To fairly compare our results with other works, we use an equiv- alent slices (eSlice) synthetic indicator to summarize the use of lookup tables (LUT), ﬂip-ﬂops (FF), and block memories (BR) heterogeneous resources of our the target. We use the same convention of \[6\] extracting the resources required by the SHAKE256 module and employing the Area×Time (AT) product as eﬃ- ciency metric. Our uniﬁed design substantially improves the latency (from 1.56× to 2.38×) and eﬃciency (from 1.24× to 1.88×) of the current state-of-the-art, while also supporting the more conservative hqc-192 and hqc-256 parameter sets. Digital Signal Processing units (DSPs) are not considered in the eSlice and Area- Time product ﬁgures; thus, the eﬃciency of solutions in \[6\] is actually lower. 

### PDF 第 5 页

Concluding Remarks. Our uniﬁed design is the ﬁrst solution to fully support the HQC speciﬁcation and be compatible with all parameter sets and KEM primitives. We improve the current state-of-the-art on HQC-128 in terms of latency and eﬃciency, while providing original designs and benchmark points also for the other security margins mandated by the HQC oﬃcial documentation. 

### PDF 第 5 页

Acknowledgement. This work was carried out with partial ﬁnancial support of the Italian MUR (PRIN 2022 project POst quantum Identiﬁcation and eNcryption primi- Tives: dEsign and Realization (POINTER) ID-2022M2JLF2). 

### PDF 第 5 页

1. Aguilar Melchor, C., et al.: Towards automating cryptographic hardware imple- mentations: a case study of HQC. In: Deneuville, J.C. (ed.) CBCrypto 2022. LCNS, vol. 13839, pp. 62–76. Springer, Cham (2022). https://doi.org/10.1007/978-3-031- 29689-5_4 2. Aguilar Melchor, C., et al.: HQC documentation (2023). http://pqc-hqc.org/doc/ hqc-speciﬁcation_2023-04-30.pdf 3. Antognazza, F., Barenghi, A., Pelosi, G., Susella, R.: A ﬂexible ASIC-oriented design for a full NTRU accelerator. In: Takahashi, A. (ed.) Proceedings of the 28th Asia and South Paciﬁc Design Automation Conference, ASPDAC 2023, Tokyo, Japan, 16–19 January 2023, pp. 591–597. ACM (2023). https://doi.org/10.1145/3566097. 3567916 4. Antognazza, F., Barenghi, A., Pelosi, G., Susella, R.: An eﬃcient uniﬁed architecture for polynomial multiplications in lattice-based cryptoschemes. In: Mori, P., Lenzini, G., Furnell, S. (eds.) Proceedings of the 9th International Conference on Information Systems Security and Privacy, ICISSP 2023, Lisbon, Portugal, 22–24 February 2023, pp. 81–88. SciTePress (2023). https://doi.org/10.5220/0011654200003405 5. Antognazza, F., Barenghi, A., Pelosi, G., Susella, R.: Performance and eﬃciency exploration of hardware polynomial multipliers for post-quantum lattice-based cryp- tosystems. SN Comput. Sci. 5(212) (2024). https://doi.org/10.1007/s42979-023- 02547-w 

### PDF 第 6 页

A Versatile and Uniﬁed HQC Hardware Accelerator 219 

### PDF 第 6 页

6. Deshpande, S., et al.: Fast and eﬃcient hardware implementation of HQC. IACR Cryptol. ePrint Arch. (2022). https://eprint.iacr.org/2022/1183 7. Wu, Y.: New scalable decoder architectures for reed-solomon codes. IEEE Trans. Commun. 63(8) (2015). https://doi.org/10.1109/TCOMM.2015.2445759 

