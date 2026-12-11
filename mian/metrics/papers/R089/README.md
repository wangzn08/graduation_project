# Efficient architecture for Reed Solomon block turbo code

[PDF](../../../references/RS/R089-0.pdf) · SHA-256 fcec1d5ff24286d088b58fcec6f521ad0eb55336bf20d2845a24c648abd9d29e

共 2 个表格区域、6 行、17 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R089-P002-F01 · PDF 第 2 页 · Table I

Table I.Comparison of BCH and RS block turbo codes

[原表](R089-P002-F01.png) · 提取方式 pdf_text

| 行号 | ~corresponding RS BTC (31,29,3) 3.4. This feature is very point of view because it complexity. Block Turbo Code Reed- | enable the code interesting allows a code rate R | length be from the reduction in N (bits) | reduced by architecture memory K (bits) |
| --- | --- | --- | --- | --- |
| R089-P002-F01-R001 | Solomon (3 1,29,3)2 | t=1 0.875 | 4805 | 4205 |
| R089-P002-F01-R002 | BCH (128,120,4)2 | t=1 0.878 | 16384 | 14400 |

## R089-P004-F01 · PDF 第 4 页 · Table 2

Table 2:

[原表](R089-P004-F01.png) · 提取方式 pdf_text

| 行号 | transmission block extrinsic codeword Nios processor: paths and 16-bits | information correction 32-bits data instruction set | 62 28 4563 | 列4 |
| --- | --- | --- | --- | --- |
| R089-P004-F01-R001 | decoder complexityl /  6561 | / 41,250 (16 %) |  |  |
| R089-P004-F01-R002 | memory unit Galois field | ROM 32 | x 5 | x 2 |
| R089-P004-F01-R003 | symbols-codeword | RAM 6 x 31 | x 5 | x 5 |
| R089-P004-F01-R004 | boot germs | monitor | 2,000 | x 8 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract- Reed-Solomon codes are block-based error designed \[3,4\]. Product codes using binary Bose-Chaudhuri- correcting codes with a wide range of applications in digital Hocquenghem (BCH) component codes have generally been communications and storage. Recently, block turbo codes chosen \[5\]. Currently, several companies such as using Reed-Solomon component codes have been introduced. TurboConcept in France provide industrial turbo product This was motivated by the highest code rate property of Reed- Solomon codes and their efficiency for burst error correction. cod dcoders, pwhic che bcHwth sige orcdouble In fact, the main advantage of Reed-Solomon block turbo cotyectio fpoer ex block to code mon waS codes is for high code rate applications. For these applications, recently successfully extended to Reed-Solomon (RS) the code length and consequently the decoder complexity are component codes \[6\]. In fact, RS codes are a widely used smaller than for usual Bose-Chaudhuri-Hocquenghem block subclass of non-binary BCH codes. For this reason, the code turbo codes. This paper presents a block turbo decoder construction approach dedicated to BCH codes can be architecture using Reed-Solomon component codes. Our naturally applied to RS codes. It is possible to design elementary soft input soft output decoder is dedicated to Reed- efficient BTC architectures using RS component codes from Solomon codes (31,29,3) with single error correction power. To the BCH-BTC architecture know-how. the authors' knowledge, this is the first published architecture This paper presents an efficient architecture dedicated implementing this type of decoder. Experimentation has been doneon aStraix-bsedNIOSdeveopmet bord.to block turbo code using RS component codes (31,29,3) with single error correcting power. It is structured in as follows: section 2 details the features of block turbo codes 

### PDF 第 1 页

I. INTRODUCTION and some performance results. Then, in section 3, an The use of error correction coding is one of the most original architecture for block turbo decoders is described. powerful techniques available for the communication In fact, a novel implementation of the key equation solver, engineer to improve digital communication quality. Error which helps to reduce the hardware complexity of the RS correction encoding is the addition of redundancy into the algebraic decoder, is shown. Finally, synthesis results of our binary information sequence that is to be transmitted over design implementation are provided. the communication channel. This redundancy allows the error correction decoder to detect and/or to correct the effects of noise and interference encountered in the The iterative soft input soft output decoding process transmission of the information through the communication can be used with product codes, first introduced by Elias \[7\] channel. The ability of forward error correction code to in 1954. Product codes are a series of concatenated increase the signal to noise capability of a communication systematic linear block codes. The product code inherits the channel depends on the code chosen. Currently, the turbo properties of the elementary codes that it is composed of. code \[1\] family is considered to be the most efficient coding RS codes are usually specified as RS (n,k,6) with m_ary scheme for channel coding. This family of codes consists of symbols. This means that encoder takes k data symbols and two key design innovations: parallel concatenated encoding adds (n-k) redundant symbols to generate an n symbol and iterative decoding. The iterative decoding is applied to codeword. The minimum Hamming distance d=n-k+1 is the Soft Input Soft Output (SISO) decoders. A SISO decoder minimum distance between two distinct codewords, over all both receives soft decision data and produces soft decision pairs of codewords. The decoder can correct up to t symbols output. In this case, soft decision information is a that contain errors in a received word, where t-Z(n-k)12J probability or a quantized decimal value. The general .The decoding of codes is based on Galois field arithmetic. concept of the iterative SISO decoding of concatenated So a (n,k,6) code works in Galois field GF(n-1) defined by convolutional codes has been extended to product codes \[2\] its generator polynomial. Moreover, given a symbol size m, and Low Density Parity Check (LDPC) codes. the maximum codeword length is n = 2m-1. The turbo code family refers to two classes of codes: Convolutional Turbo Codes (CTC) and Block Turbo Codes A Iterative decoding process ofproduct codes (n,k, ^2 (BTC). The general concept of BTC is based on product Let us consider an example with two identical RS codes that were constructed by the serial concatenation of (n,k,8 codes as illustrated in Figure 1. So, the parameters of two (or more) systematic linear block codes. In the last few the resulting product code are given by: n2 (code length), k2 years, many block turbo decoder architectures have been (number of information symbols), 82 (minimum Hamming 

### PDF 第 2 页

distance) and R2 (code rate). In 1972, Chase \[8\] proposed an o Dk is the result of symbol decoding, algorithm that approximates the optimum ML decoding of Li ck and Pk are constants that depend on the current block codes with low computing complexity and small half-iteration. performance degradation. In 1994, R. Pyndiah \[2\] presented a new iterative decoding algorithm for decoding product delay (Xk codes, based on the iterative SISO decoding of concatenated k block codes. In fact, the iterative decoding algorithm FX S R'+ involves of performing the successive decoding of rows and k deco R k columns (two half iterations). Note that each iteration Dk provides decoding operations for all rows and all columns of a matrix (product code). Moreover, a reconstruction of the Rk delay Rk matrix is necessary between each half iteration. For RS odes, the matri es have n2 mary symbols (m*n bits). Figu Figure 2. Block diagram of a haalf iteration elementary SISO decoder 

### PDF 第 2 页

k > The reconfigurable elementary SISO decoder that we have chosen is dedicated to non-extended Reed-Solomon thecks on codes (31,29,3). In fact, the performance of the decoding kinforn.n s s checks on depends on Hamming distance of the code. For linear cyclic k information symbols rows block codes, it is possible to increase this distance by adding n rwsIa parity symbol to the codeword and so the extended code 

### PDF 第 2 页

RS codes speiatyeflnerccthe RS BTC (31,29,3) enable the code length be reduced by RS codes are a special type of linear cyclic block codes. 3.4. This feature is very interesting from the architecture Actually, a code is linear if and only if the set of code words point of view because it allows a reduction in memory forms a vector subspace over a finite field like a Galois complexity. field. Moreover, in a cyclic code, for every code word C=(CO, C\],----, Cn-2, Cn-1), C'=(Cn-1, C0-.---,Cn-3, Cn-2) is also a Block Turbo Code code rate R N (bits) K (bits) code word. Thus all n shifts of c are also code words. A Reed- Galois field is a mathematical structure that contains a finite Solomon (3 1,29,3)2 t=1 0.875 4805 4205 number of elements upon which addition and multiplication is defined. This means that the size of the Galois field (i.e. BCH (128,120,4)2 t=1 0.878 16384 14400 the number of elements in the field) uniquely determines the Table I.Comparison of BCH and RS block turbo codes field. The block diagram of an elementary SISO decoder is The performance of block turbo codes with single error shown in Figure 2, where k stands for the number of half- correction power is given in Figure 3. Frame error rates were iterations. done on the AWGN channel using 16 test patterns and after 

### PDF 第 2 页

Li Rk is the initial word received from the channel be quickly determined by using a tool available at the (R'k=Rkfor the 1St half-iteration), following address: http://www-elec.enst-bretagne.frlturbo. extrinsic At a frame error rate of 10 the distance between the code Li Wk, iS the pDattern that contains the extrinsic ~~~~i ~~. Wkis th.atr htcnan h performance and the theoretical limit is lower than 1 dB for information, that iS, the additional information given the two BTC: 0.75 dB for BCH(128, 120,4)2 and 0.8 dB for by the decoder concerning the reliability of the RS (31,29,3)2.' decoded symbDol, 

### PDF 第 3 页

00e0 _______________-correcting RS codes (31,29,3). Our elementary decoder 1.OOeO- consists of four blocks: reception, processing, transmission and control. In the reception part, the n=3 1 m-ary symbols 

### PDF 第 3 页

1.OOe-1 of the received word are processed progressively. So, this block computes initial syndromes and positions of the p 1.00e2 least reliable binary symbols. The number of syndromes 

### PDF 第 3 页

FER depends on the error correction power (two for single error 1.00e3 RS(31,29,3) | correction power). A construction of two parallel syndrome -+- BcH(128,120,4)2 cells is used in our architecture. 

### PDF 第 3 页

1.00e4 The main function of the processing part is to build and then to correct the test patterns obtained from the initial syndrome and to combine the least reliable bits. The number 1.oo5 of tests chosen in our architecture is sixteen because more 

### PDF 第 3 页

SNR increase in design complexity. Decoding the test patterns is done by an algebraic decoder that was previously detailed. Figure 3. Performance of block turbo codes on the AWGN channel Theearchitecturerthatdcarriestout the algebraicydecodereis The architecture that carries out the algebraic decoder iS 

### PDF 第 3 页

III. EFFICIENT ARCHITECTURE DEDICATED To REED- described in Figure 4. It can decode RS codes with single SOLoMoNBLOCKTuRBoCODE error correction power. The PGZ algorithm estimates the error position. Error value is computed in parallel because it TeSSdeoigalgorithm isItsearchesfortp leastmdifled Cnase only depends on the two syndromes. Finally, the algebraic algorithm \[8\]. It searches for the p least reliable binary decoder verifies if the corrected test pattern is a codeword. symbols of received m-ary word R'k. Thenr test patterns, Moreover, the processing block has to produce a metric which are a combination of R'k with inversions for the least (Euclidean distance between test pattern and received word) reliable binary symbols,nre built. Each test pattern is for each test pattern. Finally, a selection function allows the separately decoded with an algebraic decoding algorithm, maximum likelihood code word Wd and three concurrent The algebraic decoding that is used by each test pattern words wCto be selected. involves different major steps. First, the syndrome values are calculated from the symbols of the test pattern. These Si PGZ represent the sequence of errors in the frequency domain. algorithm Decoding algorithms need 2t syndromes for Reed-Solomon gh codes. Then the key equation is solved by determining the rr A.ue I ,,,errorvaluel P-I error locator polynomial c7(x) from the syndrome values. computing codeword C | E F^ ~~~~~~verification The iterative techniques frequently used to solve the key equation include the Berlekamp-Massey algorithm or the Si Euclidian algorithm. But, for low error correction powers Testpattern decoding (t<3), the error locator polynomial coefficients can directly ! be calculated by the Peterson Gorenstein Zierler (PGZ) algorithm \[9\]. The next step is the computation of the error In the transmission part, the block performs different locator polynomial roots in order to provide the error functions: computing the reliability for each binary symbol, locations in a test pattern. The most useful approach is the computing the extrinsic information and correction of the Chien search algorithm. But this iterative technique needs to received symbols. The n=3 1 m-ary symbols of the take into account all the symbols of the test pattern for the codeword are corrected progressively. root computation. Another approach that is based on a look The three previous blocks are supervised by a control up table can be used for low error correction powers (t<3). part. In our design, this task is achieved by a Nios embedded In fact, Berlekamp \[10\] has shown that a simple look up processor. This processor enables the data communication table of m2m bits with 2m inputs is necessary to find the error through an Avalon system bus between the matrix memory locator polynomial roots for codes defined in Galois field and the elementary decoder. Moreover, the processor GF(n-1). Finally, it is necessary to calculate the error sequences the iterative decoding process of all the matrix magnitudes before the pattern test correction. A codewords. mathematical description of the different steps of the The RS (31,29,3) architecture uses 3 pipeline blocks for algebraic decoding can be found in \[10\]. decoding a word of 31 m-ary (m=5) symbols. The three 

### PDF 第 3 页

A. ReedSolomoSISO ecodin archiectureblocks of the decoder have the same latency. 10 (2m) clock periods are necessary for the algebraic decoding of each one This section details the features of an elementary soft of the 16 test patterns. The latency of the elementary decoder input soft output decoder that is dedicated to single error is 320 (64m) clock periods which corresponds to two words. 

### PDF 第 4 页

B. Block turbo decoder prototype block turbo decoding speed \[4\]. The idea is to use several A system level design flow using SystemC language elementary decoders in parallel that correct different rows or was applied to validate the elementary decoder description columns independently. An appropriate data organization of and to simultaneously involve hardware and software design the memory allows simultaneous reading of the required elements \[11\]. The SystemC description of the elementary symbols by all the decoders. This approach can be applied decoder functional blocks was synthesized with SystemC in our architecture. The RS elementary decoder is duplicated Compiler tool from Synopsys and then integrated into a and a Nios processor is used to organize the symbol Stratix EPi S40 FPGA device by the Altera Quartus® 1 communication between the memory and the decoders. In design software. The RS block turbo decoder features are: this case, several elementary decoders can be integrated into 31 codeword length, 8 iterations and single error correction a Stratix EPIS40 device. Moreover, high-density FPGA powers. In fact, the same elementary decoder is used for the devices can be used for high-speed block turbo decoding. sixteen half-iterations of the decoding process. The CONCLUSION reconstruction of the 31 x 31 m_ary symbols matrix between A block turbo decoder architecture using Reed- each decoding is carried out by the Nios processor that Solomon (31,29,3) component codes with a single error assigned four memory blocks of 24,025 bits. Table 2 gives correction power has been presented in this paper. This complexity and characteristics of the different blocks of the architecture consists of two design innovations: novel elementary RS decoder (31,29,3). 1998 and 4563 logic implementation of the key equation solver for the algebraic elements are necessary for the integration of the three decoding of Reed-Solomon codes and iterative soft input functional blocks and the control unit respectively. A soft output decoding of Reed-Solomon product code. To the complexity comparison with a block turbo decoder authors' knowledge, this is the first published architecture architecture using BCH (128,120,4) can be done. The implementing a Reed-Solomon block turbo decoder. This number of logic elements increases by 13 00 for the family of error correction coding is a very promising elementary RS decoder (31,29,3). On the other hand, the solution especially for high code rate applications. In fact, number of memory bits decreases by 67 % for the many potential applications such as optical transmission, elementary RS decoder (31,29,3). This result is very data storage and mobile communications, can benefit from interesting from the architecture point of view because it this new class of block turbo code. Moreover, architectural allows a considerable reduction in memory complexity. solutions are currently investigated for increasing the 

### PDF 第 4 页

FPGA device: block turbo decoder number of throughput of our block turbo decoder. The objective is to StratixEPlS40F780C5 functions logic elements design parallel turbo decoding of product code for gigabit reception block syndrome 49 per second applications. reception block sydoe4 least reliable bits 288 REFERENCES 

### PDF 第 4 页

test PGZ algorithm correcting coding and decoding: Turbo Codes, IEEE International processing block pattern error value 88 Conference on Communication ICC93, vol. 2/3, May 1993. processing block pattern error value decoding codeword 41 \[2\] R. Pyndiah, A. Glavieux, A. Picart, S. Jacq, Near optimum decoding 

### PDF 第 4 页

reliw6,abiWcSelty iv 4372 \[3\] S. Kerouedan, P. Adde, R. Pyndiah, How we implemented Block reliability 372 Turbo Codes, Annals of Telecommunication, Vol. 56, N° 7-8, pp. transmission block extrinsic information 62 447-454, July-August 2001. codeword correction 28 \[4\] J. Cuevas, P. Adde, S. Kerouedan, R. Pyndiah, New architecture for Nios processor: 32-bits data 4563 high data rate turbo decoding ofproduct codes, GLOBECOM 2002, paths and 16-bits instruction set pp. 139-143, November 2002. 

### PDF 第 4 页

decoder complexityl| 6561 / 41,250 (16 %) \[5\] R. Pyndiah, P. Adde, R. Zhou, Block Turbo Codes: Ten years later, L____________IEE Seminar on Sparse Graph Codes, October 2004. FPGA device: block turbo decoder number of \[6\] R. Zhou, A. Picart, R. Pyndiah, A. Goalic, Reliable transmission with StratixEPiS40F780C5 functions memory bits low complexity Reed Solomon block turbo codes, ISWCS 

### PDF 第 4 页

memory unit Galois field ROM 32 x 5 x 2 Conference, pp 193-197, September 2004. symbols-codeword RAM 6 x 31 x 5 x 5 \[7\] P. Elias, Error-free coding, IRE Trans. on Inf. Theory, vol. IT-4, pp. boot germs monitor 2,000 x 8 29-37, September 1954. control unit blockturbodecoderRAM 4x31x3lx5x5 \[8\] D. Chase, A class of algorithms for decoding block codes with Nios processor CPU 123,136 channel measurement information, IEEE Trans. Inform. Theory, vol decoder complexityl| 240,206 / 3,423,744 (7 %) IT-18, pp 170-182, January 1972. Table 2: Complexity of the block turbo decoder (31,29,3)2 \[9\] W. W. Peterson, Encoding and error correcting procedures for the Table2' CmlxtofteboktrBose-Chaudhuri codes, IRE Transf. Theory, vol IT-6, pp. 459-470, The clock frequency of the Nios processor is 100 MHz September 1960. but the data system bus transfer throughput between the \[10\] E. R. Berlekiamp, Algebraic C.oding Theorie, revised edition, Aegean processor and the hardware blocks iS 25 Mbps. However, PakPes 94 ' \[11\] E. Piriou C. Jego, P. Adde, M. Jezequel, System level design using specific applications require high-speed decoders. SystemC: a case study of block turbo decoder, XIX Conference on Innovative solutions have been proposed for increasing the DCIS2004, November 2004. 

