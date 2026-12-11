# LTE: Lightweight and Time-Efficient Hardware Encoder for Post-Quantum Scheme HQC

[PDF](../../../2024/2024-LTE.pdf) · SHA-256 e39675ccc2943b9ed3ef68f92067b0408255034f8cdd48974cb6f0a10a693d05

共 2 个表格区域、13 行、61 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 2024-LTE-P004-T01 · PDF 第 4 页 · Table I

TABLE I

[原表](2024-LTE-P004-T01.png) · 提取方式 ocr

| 行号 | Design | LUT/FF/BRAM | TABLEI COMPARISON OF THE PROPOSEDHQC ENCODERIMPLEMENTED WITH TWO DIFFERENTGALOISMULTIPLIERS Fmax1 hqc-128 | Lat.2 | ELUT3 | EADP4 |
| --- | --- | --- | --- | --- | --- | --- |
| 2024-LTE-P004-T01-R001 | Arch. I | 674/1,030/2 | 352 | 174 | 1,959.6 | 968.7 |
| 2024-LTE-P004-T01-R002 | Arch. II | 680/617/2 | 228 | 62 | 1,546.6 | 420.57 |
| 2024-LTE-P004-T01-R003 | Arch. I | 779/948/2 | 357 | 248 | 1,708.6 | 1,186.9 |
| 2024-LTE-P004-T01-R004 | Arch. II | 906/845/2 | 235 | 80 | 1,774.6 | 604.1 |
| 2024-LTE-P004-T01-R005 | Arch. I | 1341/1682/2 | 302 | 346 | 2,432.6 | 2,787.0 |
| 2024-LTE-P004-T01-R006 | Arch. II | 1,205/1,329/2 | 236 | 112 | 2134.6 | 1013.0 |

## 2024-LTE-P004-T02 · PDF 第 4 页 · Table II

TABLE II

[原表](2024-LTE-P004-T02.png) · 提取方式 ocr

| 行号 | Design | LUT/FF/BRAM | TABLEII COMPARISON OFFPGAIMPLEMENTATIONS OFPROPOSEDLTEARCH.IIAN EXISTINGHQCENCODERS Fmax hqc-128 | Lat. | EADP EADPR.1 |
| --- | --- | --- | --- | --- | --- |
| 2024-LTE-P004-T02-R001 | \[9\] | 858/922/2 | 270 | 97 | 642.2 二 |
| 2024-LTE-P004-T02-R002 | \[14\] | 2019/603/0 | 152 | 7,244 | 96.2k 二 |
| 2024-LTE-P004-T02-R003 | Arch. II | 680/617/2 | 228 | 62 | 420.6 34.5% |
| 2024-LTE-P004-T02-R004 | \[9\] | 1,011/1,088/2 | 298 | 131 | 853.1 |
| 2024-LTE-P004-T02-R005 | Arch. II | 906/845/2 | 235 | 80 | 624.9 26.7% |
| 2024-LTE-P004-T02-R006 | \[9\] | 1,503/1,689/2 | 294 | 189 | 1,563.8 |
| 2024-LTE-P004-T02-R007 | Arch. II | 1,205/1,329/2 | 236 | 112 | 1013.0 35.2% |

## 正文指标与公式原文

### PDF 第 1 页

Abstract—Post-quantum cryptography (PQC) has gained in- creasing attention across the hardware research community, es- pecially after the National Institute of Standards and Technology (NIST) started the PQC standardization process. There are, how- ever, very few hardware implementations reported for the Ham- ming Quasi-Cyclic (HQC), which is one of the NIST fourth-round PQC candidates. As encoding is an important step in code-based public key encryption scheme, this paper presents a Lightweight and Time-Efﬁcient (LTE) hardware encoder for HQC. Our pro- posed design features a streamlined data ﬂow setup to manage the iterative computations between the Reed-Solomon encoder and the Reed-Muller encoder, and a detailed analysis to obtain an optimized Galois ﬁeld multiplier. The proposed LTE encoder is also implemented on an FPGA platform to demonstrate its area-time efﬁciency. Our evaluation shows that the proposed hardware imple- mentation of HQC encoder outperforms the most recently reported state-of-the-art hardware implementation with 34.5%, 26.7%, and 35.2% reduction in area-delay product (ADP) for hqc-128, hqc-192, and hqc-256, respectively. 

### PDF 第 1 页

RADITIONAL cryptographic algorithms, such as RSA (Rivest Shamir Adleman) and ECC (Elliptic Curve Cryp- tography), can be efﬁciently solved by quantum computers using Shor’s Algorithm \[1\]. As quantum technology advances, the need for Post-Quantum Cryptography (PQC) becomes increas- ingly important. In July 2022, the National Institute of Standards and Technology (NIST) announced the fourth-round PQC stan- dardization candidates, and HQC (Hamming-Quasi Cyclic) is one of them \[2\]. 

### PDF 第 1 页

HQC relies on error-correcting codes for secure encryption, with its quantum-resistant security relying on decoding small weight vectors of random quasi-cyclic codes \[3\]. Along with the NIST PQC standardization process, and the call for ad- ditional PQC digital signature schemes in 2023 \[4\], efﬁcient hardware implementation is a major step to overcome the cost- performance hurdle of PQC migration \[5\], \[6\]. Though the hardware-implemented PQC schemes have been released in 

### PDF 第 1 页

Manuscript received 9 March 2024; revised 16 June 2024; accepted 21 July 2024. Date of publication 30 July 2024; date of current version 21 October 2024. The work of Jiafeng Xie was supported by NIST-60NANB20D203, and in part by NSF under Grant SaTC-2020625. (Corresponding author: Jiafeng Xie.) 

### PDF 第 1 页

Yazheng Tu, Pengzhou He, and Jiafeng Xie are with the Department of Electri- cal and Computer Engineering, Villanova University, Villanova, PA 19085 USA (e-mail: ytu1@villanova.edu; phe@villanova.edu; jiafeng.xie@villanova.edu). 

### PDF 第 1 页

the literature \[7\], \[8\], the design space for custom hardware implementation of HQC is largely unexplored, with very few hardware implementations dedicated to the HQC encoder de- spite its signiﬁcance in public-key encryption \[9\], \[10\], \[11\]. The major challenges that hinder HQC encoder performance and efﬁcient hardware implementations are the time inefﬁ- ciency of Reed-Solomon and Reed-Muller encoding processes, data dependency across iteration rounds, and heavy resource requirements of Galois ﬁeld multiplications in Reed-Solomon encoding. 

### PDF 第 1 页

Notations: We deﬁne F2 as the binary ﬁnite ﬁeld. We use lower-case bold letters to represent vectors/polynomials in R = F2\[X\]/(Xn −1). C\[n, k\] denotes a linear code with length n and dimension k. Elements of C are referred to as code- words \[3\]. Message m is denoted by m(x) = m0 + m1x + · · · + mk−1xk−1, and the generator polynomial is denoted by g(x). Meanwhile, all bit-wise computations in HQC schemes are made in the ambient space F2. Elaborative deﬁnitions of these notations are in \[3\]. 

### PDF 第 1 页

HQC: HQC is an IND-CCA2 (Indistinguishability under Adaptive Chosen Ciphertext Attack) KEM (key encapsulation mechanism) scheme with small public key size and precise DFR (decryption failure rate) analysis. It is proved to be IND-CPA (Indistinguishability under Chosen-Plaintext Attack) based on the hardness of a decision version of the Syndrome Decoding on structured codes \[3\]. The code is constructed from a decodable code C\[n, k\] and a random double-circulant \[2n, n\] code to allow a detailed and precise upper bound for the decryption failure probabilityanalysis.HQChasthreesecuritylevels,i.e.,hqc-128, 

### PDF 第 2 页

hqc-192, and hqc-256, \[3\], each with a different parameter set. Interested readers can refer to \[3\] for more details. 

### PDF 第 2 页

Reed-Solomon Encoding: The Reed-Solomon code used in HQC is a shortened version of the original Reed-Solomon code. The shortened Reed-Solomon, RS-S1, RS-S2, and RS-S3, codes used for three different security levels of HQC, respectively, are constructed by subtracting certain numbers from the parameters, n and k, of the original Reed-Solomon codes without impacting the error correction capacity of the original codes \[3\]). The systematic Reed-Solomon encoding can be performed by the following three steps with a linear (n −k)-stage shift register. r Multiply the message m(x) by xn−k. r Compute the remainder b(x) by dividing xn−k · m(x) by 

### PDF 第 2 页

Reed-Muller Encoding: The Reed-Muller code deployed in HQC is a duplicated Reed-Muller code that has a certain multi- plicity(3forRS-1,5forRS-2andRS-3)ofaclassicReed-Muller (RM) code \[3\]. The encoding process is executed by matrix multiplication of the message(msg) and a generator matrix G (C = msgG), which encodes a single byte of a message into a single codeword using RM(1,7). The encoding matrix is 

### PDF 第 2 页

aaaaaaaa aaaaaaaa aaaaaaaa aaaaaaaa cccccccc cccccccc cccccccc cccccccc f0f0f0f0 f0f0f0f0 f0f0f0f0 f0f0f0f0 ff00ff00 ff00ff00 ff00ff00 ff00ff00 ffff0000 ffff0000 ffff0000 ffff0000 ffffffff 00000000 ffffffff 00000000 ffffffff ffffffff 00000000 00000000 ffffffff ffffffff ffffffff ffffffff 

### PDF 第 2 页

Note besides cryptography, Reed-Solomon and Reed-Muller encoders are commonly used in applications like satellite com- munications and digital storage devices where data integrity and error correction are crucial \[12\]. We hope the proposed architecture in this paper could also inspire improvement in the areas mentioned above. 

### PDF 第 2 页

The proposed LTE encoder for HQC is shown in Fig. 1. It contains three major components: Reed-Solomon encoder, Reed-Muller encoder, and Control Unit. The encoder concate- nates Reed-Solomon codes with Reed-Muller codes, taking k bytes of the input message and outputting the codeword C with a length of n1 × n2 bits. When the encoding process starts, the Reed-Solomon encoder is activated and produces an n1-byte long Reed-Solomon codeword in k cycles. The codeword is then fed into a shift register, where the codeword is stored temporarily and delivered to the Reed-Muller encoder at the rate of one byte per cycle. The Reed-Muller encoder then performs the Reed-Muller encoding, converting one byte of the input into one single codeword of 128 bits. The ﬁnal codewords of hqc-129, hqc-192, and hqc-256 possess the multiplicities of 3, 5, and 5, respectively, i.e., there are 3, 5, and 5 identical copies of concatenated Reed-Solomon and Reed-Muller codewords. To conserve the usage of storage resources, only one copy is stored 

### PDF 第 2 页

in the memory. The complete codeword is obtained by reading the same memory address 3, 5, and 5 times. 

### PDF 第 2 页

Reed-Solomon Encoder: We follow the HQC algorithm to design the Reed-Solomon encoder, where a linear (n1 −k)- stage feedback shift register with the connection of the generator polynomial of the Reed-Solomon code \[3\] is used for systematic encoding. As shown in Fig. 2, the Reed-Solomon encoder takes one byte of the message at a time and XORs it with the gate value, which is the codeword obtained from the linear feedback shift register in the previous stage. The codeword is initialized to ‘0’s. The gate value is sent to p parallel Galois ﬁeld multipliers, where p equals the highest order of the generator polynomial. The outputs of the Galois ﬁeld multipliers are XORed again with the previous codeword in the linear feedback shift register to form the codeword for the current stage. Upon completion of the entire Reed-Solomon encoding, the ﬁnal result stored in the register is fed to the shift register connected to it. The output of the shift register is the input to the Reed-Muller encoder. The Reed-Solomon encoding process takes k cycles to generate n1 bytes of codeword. 

### PDF 第 2 页

Reed-Muller Encoder: The Reed-Muller encoding process is accomplished by performing a matrix-vector multiplication. During this process, one byte of the output of the Reed-Solomon encoder is fed into the Reed-Muller encoder and multiplied with the encoding matrix to produce a 128-bit RM(1,7) code. Then the code is written to the memory as the ﬁnal result. During the multiplication process, we ﬁrst ﬁll the 32-bit chunk using the 7th bit of the message bit (msg), then calculate the codeword based on the encoding matrix using XORs, ANDs, and 32-bit chunks with other bits of the message byte (Fig, 3). MASK(msg >> i) is the function used to obtain a 32-bit chunk that is ﬁlled with 

### PDF 第 3 页

the i-th bit of the message. Note the input of the Reed-Muller encoder is the output of the Reed-Solomon encoder (msg is the input encoded message). It takes the Reed-Muller encoder one cycle to encode one byte of the incoming Reed-Solomon code and n1 cycles to encode all the messages. 

### PDF 第 3 页

During the Reed-Solomon encoding process, all the compu- tations are executed in F2m with m = 8. This Galois ﬁeld is constructed by the primitive polynomial f(x) = 1 + x2 + x3 + x4 + x8. Let a and b be two polynomials in F2m, with a = a0 + a1x + · · · + a7x7 and b = b0 + b1x + · · · + b7x7, where ai, bi ∈{0, 1} ∀i ∈\[0, 7\]. The product of a and b can be calculated straightforwardly by the conventional schoolbook method (over F2m) since the polynomial multiplication can be transformed into a matrix-vector multiplication as: 

### PDF 第 3 页

where rot\[a\] is a 8 × 8 binary matrix derived from coefﬁcients of a and \[b\] = \[b0 · · · b7\]T is a binary column vector. 

### PDF 第 3 页

Since all the bit-wise multiplications/additions are performed in F2 (‘0’/‘1’), they can be implemented with simple AND and XOR operations on binary coefﬁcients. Also, the Ga- lois ﬁeld multiplications are performed between a gate value and coefﬁcients of the generator polynomial. The gate value 

### PDF 第 3 页

depends on the input message and the codeword obtained from the previous stage of encoding, while the coefﬁcients of the generator polynomials are pre-deﬁned constant values \[3\]. Thus, we can simplify the polynomial multiplication by substituting the coefﬁcients of a for the calculation of the matrix rot\[a\] in (1). As m is a small value, traditional approaches to speeding up this operation by fast algorithms like Karatsuba are inefﬁcient. In this paper, we adopted two methods to implement the Galois ﬁeld multipliers: i) column-based schoolbook method; ii) global optimization-based multiplication proposed in \[13\]. 

### PDF 第 3 页

Column-based Schoolbook Method: This method reads the column of the rot\[a\], rot\[a\]i at one time to calculate rot\[a\]i · bi, and then accumulates the results to obtain the ﬁnal answer. One multiplication will take 8 cycles to complete. The theoretical total resource usage would be 8 AND gates for the binary multiplication, 8 XOR gates for the addition, and 8 1-bit registers for the accumulation. However, we can further optimize the mul- tiplier by connecting the coefﬁcients of rot\[a\] to the ENABLE of the registers and inputting the coefﬁcients of b directly to the XOR gates. When the coefﬁcients are 1, the accumulation will be executed, which means bi will be XORed and accumulated with the ﬁnal output, while the accumulation with bi will be omitted when the coefﬁcients are 0. This optimization will eliminate the AND gates required for the multiplication, bringing down the resource usage to 8 1-bit registers and 8 XOR gates per Galois multiplier and increasing the working frequency by shortening the critical path. 

### PDF 第 3 页

Global Optimization Method: We followed the method pro- posed in \[13\] to implement the second architecture of the Galois multiplier. This method transforms all the involved multipli- cations into linear combinations of the input bits. Since 0’s in rot\[a\] do not contribute to the ﬁnal product, and all the bit-wise executions are in binary, one row in the ﬁnal result could be simpliﬁed to at most 7 XOR executions of the input bits (b0 + b1 + · · · + b7). Furthermore, different bits of rot\[a\] may share a common signal, which can be one bit of the input or a logic combination of several input bits. Thus, we can further optimize our Galois ﬁeld multipliers by ﬁnding the shared signals ﬁrst to produce the common partial sums and then reuse the partial sums to reduce the number of XOR gates. This method not only reduces the latency by allowing the Galois multipliers to complete the multiplication in one cycle but also reduces the delay further by shortening the critical path. 

### PDF 第 3 页

We have implemented the proposed HQC encoder of Fig. 1 using the column-based schoolbook multiplication (Arch. I) and globally optimized Galois multiplication (Arch. II) for three security levels of HQC on FPGA. The two encoder architectures are coded in VHDL and veriﬁed by Modelsim before they are implemented on the Artix-7 xc7a200t-3 FPGA through Vivado 2020.2. The hardware implementation results and performance metrics are shown in Table I. 

### PDF 第 3 页

As shown in Table I, for both Arch. I and Arch. II, LUT and FF usages of the LTE encoder increase with higher security levels due to longer codewords. Also, the latency extends as morebytesaregeneratedbytheReed-SolomonandReed-Muller encoders since the LTE encoder processes one byte at a time. For hqc-128 and hqc-256, Arch. I uses less LUTs than Arch. II because its Galois multipliers only use 1-bit registers and XOR gates, while Arch. II has more XOR gates. Arch. I also 

### PDF 第 4 页

has a higher frequency across security levels owing to a shorter criticalpath. However,Arch. Ihasmuchhigherlatencyasittakes 8 cycles as opposed to only one cycle of Arch. II to complete the Galois multiplication during Reed-Solomon encoding. Overall, Arch. II is more efﬁcient than Arch. I for all security levels given its lower equivalent area-delay product (EADP). 

### PDF 第 4 页

Comparison: We also compared the FPGA implementation results of our LTE encoder Arch. II with two existing designs reported in \[14\] and \[9\]. From Table II, it is evident that Arch. II possesses a higher processing speed than \[14\] and \[9\]. Also, Arch. II consumes less LUT and FF resources, which leads to a much smaller area-delay product (ADP). The EADP of Arch. II is 34.5%, 26.7%, and 35.2%, respectively, smaller than those of \[9\] for the three security levels of HQC. The lower latency and areausageof Arch. II arebrought bytheimprovedpipeliningand parallelism in the computations of the encoding process. Note that the resource usage for storing the codeword is identical for the three levels of HQC in the proposed and existing designs, as they store only one copy of the codeword and read the memory multiple times to obtain the complete codeword. 

### PDF 第 4 页

and factoring,” in Proc. 35th Annu. Symp. Foundations Comput. Sci., 1994, pp. 124–134. \[2\] “PQC standardization process: Announcing four candidates to be stan- 

### PDF 第 4 页

dardized, plus fourth round candidates,” \[Online\]. Available: https://csrc. nist.gov/News/2022/pqc-candidates-to-be-standardized-and-round-4 \[3\] “HQC (hamming quasi-cyclic),” \[Online\]. Available: https://pqc-hqc.org/ \[4\] “Post-quantum cryptography: Digital signature schemes, round 1 addi- 

### PDF 第 4 页

Ring-LWE PQC accelerator,” IEEE Comput. Archit. Lett., vol. 21, no. 1, pp. 17–20, Jan.-Jun., 2022. \[6\] A. Khalid, S. Bian, C. Wang, M. O’Neill, and W. Liu, “AxrLWE: A 

### PDF 第 4 页

multilevel approximate Ring-LWE co-processor for lightweight IoT ap- plications,” IEEE Internet Things J., vol. 9, no. 13, pp. 10492–10501, Jul. 2022. \[7\] B. Koziel, R. Azarderakhsh, M. Mozaffari Kermani, and D. Jao, “Post- 

### PDF 第 4 页

quantum cryptography on FPGA based on isogenies on elliptic curves,” IEEE Trans. Circuits Syst. I: Regular Papers, vol. 64, no. 1, pp. 86–99, Jan. 2017. \[8\] M. Bisheh-Niasar, R. Azarderakhsh, and M. Mozaffari-Kermani, “High- 

### PDF 第 4 页

speed NTT-based polynomial multiplication accelerator for post-quantum cryptography,” in Proc. IEEE 28th Symp. Comput. Arithmetic, 2021, pp. 94–101. \[9\] S. Deshpande, C. Xu, M. Nawan, K. Nawaz, and J. Szefer, “Fast 

### PDF 第 4 页

and efﬁcient hardware implementation of HQC,” Cryptol. ePrint Arch., pp. 1–30, 2022. \[10\] Y. Tu, P. He, Ç. K. Koç, and J. Xie, “LEAP: Lightweight and efﬁ- 

### PDF 第 4 页

cient accelerator for sparse polynomial multiplication of HQC,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 31, no. 6, pp. 892–896, Jun. 2023. \[11\] P. He, Y. Tu, and J. Xie, “LOCS: Low-latency and constant-timing imple- 

### PDF 第 4 页

mentation of ﬁxed-weight sampler for HQC,” in Proc. IEEE Int. Symp. Circuits Syst., 2023, pp. 1–5. \[12\] L. Yu, S.-J. Lin, H. Hou, and Z. Li, “Reed-solomon coding algorithms 

### PDF 第 4 页

based on reed-muller transform for any number of parities,” IEEE Trans. Comput., vol. 72, no. 9, pp. 2677–2688, Sep. 2023. \[13\] J. Jittawutipoka and J. Ngarmnil, “Low complexity reed-solomon encoder 

