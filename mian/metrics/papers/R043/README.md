# Accelerating Galois Field Arithmetic for Reed-Solomon Erasure Codes in Storage Applications

[PDF](../../../references/POLY_GF/R043-2011.pdf) · SHA-256 199a820904fcecce1df329fb63fdafa35bbdcea261efb8e0fb9eeb114f0ff1d2

共 3 个表格区域、14 行、16 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R043-P003-T01 · PDF 第 3 页 · Table I

Table I

[原表](R043-P003-T01.png) · 提取方式 pdf_text

| 行号 | 1: procedure | GFMULT(a, | b) |
| --- | --- | --- | --- |
| R043-P003-T01-R001 | 2: if a = | 0 OR b = | 0 then |
| R043-P003-T01-R002 | 7: sum | ←sum | −2l −1 |

## R043-P003-T02 · PDF 第 3 页 · Table I

Table I

[原表](R043-P003-T02.png) · 提取方式 pdf_text

| 行号 | LOOKUP MULTIPLICATION | TABLES GF(2r) r = | Table I FOR LOGARITHM DEPENDING ON FIELDS. Log/Log−1 (KiB) | AND THE SIZE OF Full (KiB) |
| --- | --- | --- | --- | --- |
| R043-P003-T02-R001 |  | 8 | 0.5 | 64 |
| R043-P003-T02-R002 |  | 16 | 256 | 8.4 · 106 |
| R043-P003-T02-R003 |  | 32 | 33.6 · 106 | 7.2 · 1016 |

## R043-P008-T01 · PDF 第 8 页 · Table II

Table II

[原表](R043-P008-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R043-P008-T01-R001 | Table II |
| R043-P008-T01-R002 | FEATURES OF THE NVIDIA GTX 580 GPU \[23\]. |
| R043-P008-T01-R003 | No. of SMs 16 |
| R043-P008-T01-R004 | No. of cores 512 |
| R043-P008-T01-R005 | Processor clock 1544 MHz |
| R043-P008-T01-R006 | GDDR5 Memory 1536 MB |
| R043-P008-T01-R007 | Memory clock 2004 MHz |
| R043-P008-T01-R008 | Peak memory bandwidth 192.4 GB/s |
| R043-P008-T01-R009 | Interface PCIe 2.0 x16 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—Galois ﬁelds (also called ﬁnite ﬁelds) play an essential role in the areas of cryptography and coding the- ory. They are the foundation of various error- and erasure- correcting codes and therefore central to the design of reliable storage systems. The efﬁciency and performance of these systems depend considerably on the implementation of Galois ﬁeld arithmetic, in particular on the implementation of the multiplication. In current software implementations multipli- cation is typically performed by using pre-calculated lookup tables for the logarithm and its inverse or even for the full multiplication result. However, today the memory subsystem has become one of the main bottlenecks in commodity systems and relying on large in-memory data structures accessed from inner loop code can severely impact the overall performance and deteriorate scalability. In this paper, we study the execution of Galois ﬁeld multiplication on modern processor architectures without using lookup tables. Instead we propose to trade computation for memory references and, therefore, to perform full polynomial multiplication with modular reduction using the generator polynomial of the Galois ﬁeld. We present a SIMDized (vectorized) implementation of the polynomial mul- tiplication algorithm in GF(2ˆ16) and show the performance on commodity processors and on GPGPU accelerators. 

### PDF 第 1 页

Finite ﬁelds are generally identiﬁed with the notation GF(pr), where p is a prime and r is a positive integer. The Galois ﬁelds of the form GF(2r) are called binary extension ﬁelds and are of particular interest in storage applications due to the byte-based nature of most memory systems. While addition of two elements of GF(2r) can be carried out by a comparatively inexpensive bitwise XOR of the elements, multiplication of two elements is deﬁned by a multiplication of two polynomials which represent the elements. To avoid the computational cost of a polynomial multiplication, implementations usually use pre-calculated lookup tables for the logarithm and its inverse or even 2- dimensional tables that store the multiplication of any two elements. However, on modern computer architectures the table-based strategy has serious shortcomings: Due to the growing disparity between the speed of the CPU and the dynamic access random memory (DRAM) latencies, also known as the “memory wall” \[1\], modern processing units are able to execute several hundreds of instructions during 

### PDF 第 1 页

the time required to service an uncached memory load \[2\]. The situation gets worse for modern multiprocessors systems commonly employing cache coherent non-uniform memory architectures (NUMA). In this case DRAM latencies can be in the order of a thousand processor instructions \[3\]. As a consequence, modern operating systems are equipped with various mechanisms to ensure optimal process place- ment and memory allocation and even allow for migration of pages between memory domains to minimize NUMA latencies \[4\]. Another problem arises from the increas- ing number of individual cores in multiprocessors paired with the stagnation of processor clock frequencies. The architecture of the memory subsystem, including memory controllers and caches, necessarily becomes more complex and the resulting limitations and performance implications have to be well understood in order to achieve reasonable efﬁciency. In addition to the scaling in terms of processor cores, modern processors allow for the vectorization of applications by extending previously implemented scalar instructions \[5\] according to the Single Instruction, Multi- ple Data (SIMD) \[6\] paradigm. In particular applications processing large bit streams can beneﬁt from using such SIMD instructions, while certain classes of (ﬂow-control heavy) algorithms cannot be efﬁciently vectorized. A trend of growing vector units (in terms of elements that can be processed in parallel) in commodity processors can be fore- seen for the the next years \[7\]. Finally, external accelerators have to be considered. Graphics processing units capable of performing general purpose computations (GPGPUs) have been established as versatile co-processors in the recent years. GPGPUs are massively parallel many-core devices that are attached to a host system (typically via PCI Express) and operate in a separate address space. In a typical co- processor model, data has to be transferred from the host memory to the GPGPU memory, then processed on the device, and subsequently results have to be transferred back. Due to exceptionally high numbers of execution units, robust programming models, and relatively low prices, GPGPUs have become a popular accelerator platform. 

### PDF 第 2 页

II. FAULT-TOLERANCE IN STORAGE APPLICATIONS There is an overwhelming need for multiple erasure correcting codes in modern distributed storage applications. While storage capacity has doubled every year for more than a decade, disk reliability in terms of failure rate has not improved on the same scale. Furthermore, it has been shown that ﬁeld replacement rates within large scale system have been signiﬁcantly higher than the data sheet values for their failure rates suggest \[8\]. The ability to tolerate an adjustable number of failures is crucial for future storage systems, since increasing requirements in capacity and bandwidth will lead to drastically increasing sizes of arrays of storage devices. A basic reliability model for disk arrays and single error- correcting RAID systems was given in the original RAID publication \[9\]. For a system that tolerates k failures the model was extended in \[10\], where MTTDLk is the mean time to data loss for the k-error-tolerant array, MTTFDisk is the mean time to failure for a single disk, N is the total number of disks partitioned into groups containing G disks, and MTTRDisk is the mean time to repair a faulty disk: 

### PDF 第 2 页

The beneﬁt of deploying multiple erasure correcting codes is evident. The MTTDL for the system is multiplied by the ratio of MTTFDisk and MTTRDisk for every additional error the system can cope with. The MTTRDisk is usually of the order of several hours, while the MTTFDisk of a modern disk ranges from 105 to 106 hours. Hence, the repeated division by the group size is small compared to the additional factor. 

### PDF 第 2 页

All data words, check words, and matrix elements are ele- ments of a Galois ﬁeld GF(2r) and all arithmetic operations are deﬁned over that ﬁeld. The ﬁeld is deﬁned by an irre- ducible generator polynomial of degree r with coefﬁcients in GF(2) = {0, 1}. It is composed of 2r unique elements and it is closed under addition and multiplication. GF(2r) may be represented by the set of all polynomials of maximum degree r−1 with coefﬁcients in GF(2). A complete introduction to the theory of Galois ﬁelds would be beyond the scope of this paper. A comprehensive introduction can be found in \[13\]. While addition of elements in GF(2r) can be carried out with the bitwise XOR operator, multiplication is deﬁned as polynomial multiplication modulo an irreducible generator polynomial. The regular encoding step (Eq. 2) requires n Galois ﬁeld multiplications and n −1 additions for every check symbol cj. In case of differential encoding (Eq. 5) only one multiplication and two additions are required (addition and subtraction are equivalent in GF(2r)). 

### PDF 第 2 页

Prior implementations have regarded the polynomial mul- tiplication as too costly and utilized lookup tables for the logarithm and its inverse as shown in Fig. 1. Alternatively, lookup tables for the full multiplication have been used. The table sizes are dependent on the size of the used Galois Field (Tab. I). Due to the increasing limitations of the memory subsystem the lookup strategy can only be efﬁcient if a large fraction of the tables can be kept in the processor cache. With current L2 cache sizes in the order of several MiBytes it is evident that this approach is limited to symbol sizes of 

### PDF 第 3 页

The basis for the vectorized polynomial multiplication is the well known Russian peasant multiplication algo- rithm \[14\] (also known as Egyptian multiplication). Fig. 2 and Fig. 3 illustrate the manual multiplication of two integers by only using integer doubling, halving, and addition. The classical multiplication tables for numbers from one to ten are not required. 

### PDF 第 3 页

Figure 2. Russian peasant multiplication: to multiply two integers (e.g. 21 · 39) they are written next to each other and then the left-hand column is successively halved (rounding down), while the right-hand column is doubled, until 1 is reached in the left-hand column. Now each line with even numbers in the left-hand column is crossed out and the remaining rows of the right-hand column are added up. The sum corresponds to the product of the two integers (21 · 39 = 819). 

### PDF 第 3 页

This concept can be extended to multiplication of two polynomials in GF(2r) \[15\] as shown in Fig. 4. Halving and doubling is performed with single left (line 8) and right shifts 

### PDF 第 3 页

Figure 3. Graphical illustration of a Russian peasant multiplication for 5 · 7: groups of 7 are reordered by halving and doubling. If the halving step leaves a remainder (empty dots), it has to be summed up with all other remainders to obtain the ﬁnal result. 

### PDF 第 3 页

2: p ←0 3: while a ̸= 0 AND b ̸= 0 do 4: if LSB(b) = 1 then 5: p ←p ⊕a 6: end if 

### PDF 第 3 页

(line 12) and addition of the uneven lines with bitwise XOR (line 5). The modular reduction by the generator polynomial (line 10) ensures that the result will again be a polynomial of degree less than r. 

### PDF 第 3 页

Since only XOR, AND and shift operations are used, the algorithm can be vectorized with the integer part of the Streaming SIMD Extensions (SSE) \[5\]. The presented implementation uses SSE compiler API extensions, the so called intrinsics \[16\]. The core multiplication code uses only integer SIMD instructions available in SSE version 2, but some instructions from SSE version 3 and 4 (shufﬂe, min/max, extract) can be beneﬁcial for reducing the number of loop cycles. The full implementation therefore mixes in- trinsics of various SSE versions with inlined scalar assembly. The selection of an appropriate Galois ﬁeld strongly depends 

### PDF 第 4 页

on the available SIMD instructions for the corresponding element size. As a result the ﬁeld GF(216) was chosen such that eight 16-bit ﬁeld elements can be processed in parallel inside the 128-bit wide SSE registers. Since the check of the break condition after every loop cycle imposes a severe branch overhead, it is more efﬁcient to simply execute the while loop 16 times (which is the worst case for a minimal value of a and a maximum value of b). It would be desirable to choose the element size even smaller (GF(28)) to reduce the maximum number of loop cycles to 8. However, current SSE versions do not support the required shift instructions for less than 16-bit wide integers and emulation of the missing shift instruction is not expedient. A more efﬁcient approach is to determine the number of loop cycles dynamically and in advance. Fig. 5 illustrates the vectorized search for the maximum loop cycles Lmax for two vectors ai and bi where i ∈{0, . . . , 7}: Due to the commutative nature of the multiplication it is possible to interchange multiplier and multiplicand, such that the vector bi holds the smaller of both elements and the vector ai holds the larger. Now the number of loops that have to be calculated depends on the highest bit of any bi = b15 

### PDF 第 4 页

For uniformly distributed 16-bit words (without the zero word) the mean MSB position is therefore equal to MSB16 ≈14. Since many ﬁle storage formats display a high entropy (e.g. through compression or encryption) it is more promising to focus on the generator matrix elements. Fig. 6 shows the MSB distribution of the non- identity matrix elements for different values of n and k. Certain combinations lead to elements with a lower average MSB position and are therefore particularly suited for this algorithm. The Shift, XOR, and AND steps of the actual multiplication are performed analogous to the scalar algo- rithm in Fig. 4. Since the calculation of the independent vector components can take differing branches while bound to the same SIMD execution path, masking of individual vector components is extensively used. Fig. 7 shows the vectorized implementation of the while loop (lines 4 to 12 in the scalar algorithm). For the full encoding and decoding operations (multiplication of a matrix row with a vector) the vectorized multiplications and additions can be easily 

### PDF 第 4 页

Figure 5. Illustration of the SIMD instructions to ﬁnd the required number if loop cycles. White boxes represent the values in the vector registers, the grey boxes indicate which remaining elements need to be ORed and the hatched boxes represent the bitwise SIMD instructions. The arrows show the order of the SIMD shufﬂe instructions. Dashed arrows indicate the subsequent reuse of the contents of the vector register. 

### PDF 第 4 页

In addition to the SIMD instruction extensions of com- modity processors, the use of graphics processing units (GPUs) for non-graphics algorithms has evolved rapidly. Originally, GPUs could only be used for general purpose computation by exploiting pure graphics APIs such as OpenGL and DirectX with serious constraints on ﬂexibil- ity and portability. With the introduction of the Compute Uniﬁed Device Architecture (CUDA) \[17\] by NIVIDA in 2006, a comprehensive programing model together with de- velopment tools and compilers became available. In 2009 the Open Computing Language (OpenCL) \[18\] was standard- ized deﬁning a framework for executing programs across heterogeneous systems containing CPUs, GPGPUs and other kinds of processors (e.g. DSPs and FPGAs). Today, GPGPUs display a much higher performance per price ratio than commodity processors, with typically hundreds or thousands 

### PDF 第 5 页

XOR XOR XOR XOR XOR XOR XOR XOR a0 a1 a2 a3 a4 a5 a6 a7 

### PDF 第 5 页

AND AND AND AND AND AND AND AND m0 m1 m2 m3 m4 m5 m6 m7 

### PDF 第 5 页

Calculate pi ⊕ai and use mi to mask out all results ti for all i with LSB(bi) = 0: 

### PDF 第 5 页

Check for the most signiﬁcant bit of ai using a HighBit mask (0x8000) and create a mask mi. 

### PDF 第 5 页

AND AND AND AND AND AND AND AND m0 m1 m2 m3 m4 m5 m6 m7 

### PDF 第 5 页

Calculate (ai ⊕PP) with PP being the primitive polynomial of the used Galois Field and use mi to mask out all results ti for all i with MSB(ai) = 0: 

### PDF 第 6 页

Figure 6. MSB distribution in the non-identity matrix elements for given n and k in GF(216). The ﬁeld was constructed with the primitive polynomial h(x) = 1 + x4 + x13 + x15 + x16. 

### PDF 第 6 页

of execution units. In general, applications with a high degree of data level parallelism can achieve high perfor- mance speedups on these particular many-core architectures. However, the cost of the data transfers between host and GPU, the memory and cache hierarchies inside the GPU and their limitations, as well as the hardware architecture itself and ﬁnally the execution model have to be well understood in order to develop efﬁcient parallel algorithms. Fig. 8 depicts the architecture of the NVIDA Fermi Streaming Mul- tiprocessor (SM), which consists of 32 CUDA cores, each equipped with an integer and a ﬂoating point unit. Each SM has 16 load/store units (LD/ST) and a special function unit (SFU) to execute transcendental instructions. The Streaming Multiprocessors are the basic building blocks of a GPU and, depending on the intended performance, multiple of them form the GPU together with the required amount of on-board memory and further supporting hardware. From a developer’s perspective the GPU appears as a highly multi-threaded compute device which executes threads in a single-instruction, multiple-thread fashion (SIMT) \[20\]. Threads are mapped to the scalar cores and execute the same sequence of instructions, the so called kernel, independently. Kernels are designed with minimal extensions to the C/C++ 

### PDF 第 6 页

In principle GPUs also suffer from the high access latencies of their onboard memory, but they pursue vari- ous strategies to overcome this limitation and to enable a massively parallel throughput: GPGPUs typically use large register ﬁles which are shared between the active threads and additionally offer explicitly managed caches to keep data local to the computation. Ideally, the execution units are overcommitted to a high degree. In conjunction with the ability to perform very fast thread context switches, this enables an effective hiding of memory access latencies. A prerequisite is the abundance of arithmetic operations that can be quickly switched to, if a previous load or store instruction incurred a long latency. Consequently, the polynomial multiplication algorithm in Fig. 4 is ideal for the use with a GPGPU accelerator. Unlike the lookup based algorithm, it uses only arithmetic operations which help hiding the necessary latencies of the load operations of multiplier and multiplicand as well as the store operation of the result. 

### PDF 第 6 页

For the use as an accelerator for storage applications the performance of the data transfer to the GPU and back to the host is crucial. The bandwidth is limited by the maximum bandwidth of the PCIe interface which strongly depends on the maximum packet payload size that is supported by the PCIe controller. With typical efﬁciencies between 80% and 85% \[21\] the theoretically achievable PCIe 2.0 bidirectional bandwidth of 8 GB/s is already signiﬁcantly reduced. Fig. 9 shows the PCIe bandwidth of a NVIDIA GTX580 GPU depending on the size of the transferred block using page- 

### PDF 第 7 页

locked memory. This bandwidth sets the upper theoretical limit for differential encoding, for full encoding or decoding signiﬁcantly more data has to be transferred from the host to the GPU than back and the overall performance is reduced accordingly. To hide PCIe latencies kernel execution and transfer can be overlapped by deﬁning multiple streams. Fig. 10 shows the asynchronous execution of a multiplication kernel with four overlapping streams. In this case two third of the communication can be hidden behind the kernel execution. 

### PDF 第 7 页

Figure 9. PCI express bandwidth in both directions (host to GPU and GPU to host) using page-locked memory. 

### PDF 第 7 页

Figure 10. Asynchronous execution of a multiplication kernel with four streams. Empty boxes represent transfers from the host to the GPU, boxes ﬁlled grey indicate kernel execution time and hatched boxes represent transfers from the GPU back to the host. 

### PDF 第 7 页

The performance of the vectorized polynomial multipli- cation strongly depends on the number of loop cycles that have to be calculated. Fig. 12 shows the multiplication performance with pseudo-random numbers depending on the number of necessary loop cycles for four different 

### PDF 第 7 页

implementations: Lmax can be determined dynamically as described in Fig. 5 which introduces a ﬁxed number of SSE instructions before the actual multiplication. In case of differential encoding the multiplicand is a ﬁxed matrix element and the number of loop cycles can be identiﬁed in advance for a large number of elements and simply passed to the multiplication routine as an argument. In the latter case all branches can be eliminated for maximum performance by providing fully unrolled versions of the multiplication function for every possible number of loop cycles. The most straightforward implementation uses a conditional branch to break out of the loop in case one of the vector registers is zero. All implementations (except the latter) showed a slightly better performance than a logarithm based lookup ta- ble multiplication in the worst case. Depending on the actual number of loop cycles the performance becomes drastically better. All measurements were performed with buffer sizes of 50 MiB, so that the table-based implementation could fully beneﬁt from the processor caches, while the polynomial implementation works largely cache-independent (except for read-ahead of the multiplication arguments). SSE also allows to store non-temporal data directly to the memory without writing to the caches ﬁrst. This is ideal for the ﬁnal encoding result which is very unlikely to be used again in the CPU domain. Fig. 11 shows the behavior of both algorithms 

### PDF 第 7 页

Figure 11. Performance of both algorithms during startup. Cold cache misses are visible in the beginning. Polynomial multiplication perfor- mance is afterwards stable, while lookup multiplication performance slowly increases until the logarithm tables are fully cached. The polynomial algorithm performs the full 16 loop cycles. 

### PDF 第 7 页

at startup by periodically sampling the 64-bit Time Stamp Counter available on x86 processors \[22\]. In every time step 32 multiplications are performed and the number of processor cycles are measured (processes are pinned to a ﬁxed CPU core and executed with real-time priority). Cold cache misses affect both algorithms in the very beginning. Polynomial multiplication performance then immediately stabilizes, whereas the table-based multiplication slowly 

### PDF 第 8 页

Figure 12. Multiplication performance for different implementations depending on the number of loop cycles. Measurements were performed on a single core of an Intel Core i7 CPU clocked at 2.80 GHz. 

### PDF 第 8 页

The polynomial multiplication was implemented with the CUDA framework (version 3.2) and executed on a NVIDIA GTX580 GPU (Tab. II). Two buffers containing the 

### PDF 第 8 页

No. of SMs 16 No. of cores 512 Processor clock 1544 MHz GDDR5 Memory 1536 MB Memory clock 2004 MHz Peak memory bandwidth 192.4 GB/s Interface PCIe 2.0 x16 

### PDF 第 8 页

multiplication arguments are transferred to the GPU. Every individual multiplication is then mapped to one thread and executed and the buffer containing the result is transferred back. Since divergent execution paths of threads on the same multiprocessor lead to strict serialization, the multiplication is performed with the full number of loop cycles. Fig. 13 shows the overall performance (including all communication overhead) for up to four overlapping streams depending on the block size of the argument and result buffers. As expected the cost for setup and transfer of kernel and buffers is signiﬁcant, but can be amortized by using large block sizes beyond 1MiB. For comparison a table-based implementation (log/invlog) with four streams is shown (tables are stored on the GPU beforehand). 

### PDF 第 8 页

Figure 13. GPGPU implementation of gfmult poly running on a Nvidia GTX 580 GPU with page-locked host memory. The product ai · bi = ci is calculated by #streams kernels for chunks of blocksize/#streams. Throughput is the amount of result data divided by the total time. The total time includes the time to transfer buffers a and b to the GPU, the time to perform the multiplication on the GPU and the time to transfer buffer c back to the host. For comparison the performance of a table-based kernel is also shown. 

### PDF 第 8 页

propose the use of composite ﬁelds where multiplication in GF((2r)2) is performed with a series of multiplications in GF(2r) (which still use table lookups). They observe a large inﬂuence of the cache size and the frequent cache eviction of the tables in real application scenarios. Huang and Xu \[26\] show improvements of the table-based multiplications by augmentation which even increases the table sizes. A bit- matrix representation of the Reed-Solomon generator matrix has been proposed by Plank and Xu \[27\], where multi- plication is transformed into a larger sequence of XOR operations. However, performance of this scheme decreases with increasing n. 

### PDF 第 9 页

In this paper we studied the performance of Galois ﬁeld multiplication based on a polynomial multiplication algo- rithm instead of using pre-computed lookup tables. We pre- sented a vectorized implementation for the Streaming SIMD units of modern x86 processors. The worst case performance exceeds the performance of the table-based multiplication (except when the vector register is tested for zero in every loop cycle). Depending on the most signiﬁcant bit of the input data the performance can be improved by a factor of up to 20 compared to the table-based implementation. With a suitable choice of the generator matrix the average number of loop cycles can be signiﬁcantly reduced. We have also shown that the algorithm’s performance is stable after the initial cold cache misses, whereas the table-based variant requires a signiﬁcant amount of time to populate the caches with the lookup table entries. Bypassing the caches can also be beneﬁcial for the power consumption and allow modern CPUs to dynamically increase the clock frequency which in return increases the multiplication performance. We furthermore presented a GPGPU implementation of the polynomial multiplication using the CUDA framework and benchmarked it against a table-based multiplication kernel. A factor of 6 could be achieved against the table-based CPU version including all communication overhead and independent on the MSB distribution in the input data. Again the beneﬁt of replacing memory references with ALU operations became evident and the results support the use of GPGPUs as coding co-processors. 

### PDF 第 9 页

As a future work, we would like to investigate whether the generator matrix can be preconditioned, such that the relevant matrix elements perform best with polynomial multiplication. We also plan to adapt the vectorized code to wider vector instruction sets which have been recently introduced \[7\]\[28\]. For novel storage systems we envision the use of both approaches depending on the amount of data and the type of coding operation. Future architectures where GPU and CPU are combined on a single chip are also an interesting ﬁeld of application for the presented concepts. 

### PDF 第 9 页

\[1\] W. A. Wulf and S. A. McKee, “Hitting the Memory Wall: 

### PDF 第 9 页

Maeurer, and D. Shippy, “Introduction to the Cell multipro- cessor,” IBM Journal of Research and Development, vol. 49, no. 4/5, pp. 589–604, 2005. \[4\] C. Lameter. (2006) Local and Remote Mem- ory: Memory in a Linux/NUMA System. \[On- line\]. Available: http://www.kernel.org/pub/linux/kernel/ people/christoph/pmig/numamemory.pdf 

### PDF 第 9 页

\[5\] Intel Corporation. (2007) Intel SSE4 Programming Reference. \[6\] M. J. Flynn, “Some Computer Organizations and Their Effec- 

### PDF 第 9 页

and Kuo Shihjong. (2008) Intel AVX: New Frontiers in Performance Improvements and Energy Efﬁciency. \[Online\]. Available: http://software.intel.com/ﬁle/16820 \[8\] B. Schroeder and G. A. Gibson, “Disk failures in the real 

### PDF 第 9 页

world: What does an MTTF of 1,000,000 hours mean to you,” in Proceedings of the 5th USENIX Conference on File and Storage Technologies FAST. USENIX Association, 2007. \[9\] D. A. Patterson, G. Gibson, and R. H. Katz, “A case for re- 

### PDF 第 9 页

secondary storage,” Tech. Rep., 1990. \[11\] I. S. Reed and G. Solomon, “Polynomial codes over certain 

### PDF 第 9 页

ﬁnite ﬁelds,” Journal of the Society for Industrial and Applied Mathematics, vol. 8, no. 2, pp. 300–304, 1960. \[12\] J. S. Plank, “A tutorial on Reed-Solomon coding for fault- 

### PDF 第 9 页

tolerance in RAID-like systems,” Software Practice and Ex- perience, vol. 27, no. 9, pp. 995–1012, 1997. \[13\] R. Lidl and H. Nierreiter, Introduction to ﬁnite ﬁelds and their 

### PDF 第 9 页

rithm: A Generalization,” The Mathematical Gazette, vol. 75, no. 472, pp. 169 – 171, 1991. \[15\] National Institute of Standards and Technology (NIST), 

### PDF 第 9 页

Compute Architecture: Fermi,” 2009. \[20\] J. Nickolls, I. Buck, M. Garland, and K. Skadron, “Scalable 

### PDF 第 9 页

GPU Datasheet. \[Online\]. Available: http://www.nvidia.com/ docs/IO/100940/GeForce GTX 580 Datasheet.pdf \[24\] M. L. Curry, A. Skjellum, and R. Brightwell, “Accelerating 

### PDF 第 9 页

Reed-Solomon coding in RAID systems with GPUs,” in 2008 IEEE International Symposium on Parallel and Distributed Processing, 2008. \[25\] K. M. Greenan, E. L. Miller, and T. J. E. Schwarz, “Opti- 

### PDF 第 9 页

mizing Galois Field Arithmetic for Diverse Processor Archi- tectures and Applications,” in 2008 IEEE International Sym- posium on Modeling Analysis and Simulation of Computers and Telecommunication Systems, 2008. \[26\] C. Huang and L. Xu, “Fast software implementation of ﬁnite 

### PDF 第 9 页

ﬁeld operations,” Technical report, 2003. \[27\] J. S. Plank and L. Xu, “Optimizing Cauchy Reed-Solomon 

### PDF 第 9 页

6: 128-Bit and 256-Bit XOP, FMA4 and CVT16 Instructions,” 2009. 

