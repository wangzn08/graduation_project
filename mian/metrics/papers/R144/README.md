# VHDL Design and FPGA Implementation of a Parallel Reed-Solomon (15, K, D) Encoder/Decoder

[PDF](../../../references/RS/R144-2013.pdf) · SHA-256 8d392dc4ad69658a1ef0c6d99da068add5716a8e463791e3ab3d2624edd07028

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

VHDL Design and FPGA Implementation of a  Parallel Reed-Solomon (15, K, D) Encoder/Decoder  

### PDF 第 1 页

    Abstract—In this article, we propose a Reed Solomon error  correcting encoder/decoder with the complete description of a  concrete implementation starting from a VHDL description of  this decoder. The design on FPGA of the (15, k, d) Reed Solomon  decoder is studied and simulated in order to implement an  encoder/decoder function.The proposed architecture of the  decoder can achieve a high data rate, in our case, 5 clock cycles,  and having a reasonable complexity (1010 CLBs).  

### PDF 第 1 页

In this work, we will present the hardware achievement of  Reed Solomon encoder/decoder circuits for a (15, k, d) Code.  The hardware implementation will be carried out by using  programmable logic circuits of the type FPGA Altera, all  translated into VHDL language. The VHDL implementation  will be treated and simulated using Quartus II.   

### PDF 第 1 页

After recalling the principle of encoding/decoding of  Reed-Solomon code, this paper presents the design and VHDL  implementation on FPGA of (15, k, d) Reed-Solomon  decoders following a pipeline and / or parallelized structure.   

### PDF 第 1 页

                          The codes of Reed Solomon are non  binary BCH codes belonging to the Galois fields GF (q=24).  Each symbol q-areas of the body can be represented by m  binary elements. The main Reed Solomon code parameters are  (n, k, d) with n representing the length words of the codes, k  representing the length of the information messages and d its  Hamming distance. The (15, k, d) Reed Solomon code is  wholly defined by the generator polynomial g (x). The  primitive and irreducible polynomial is of the form P(x) = x4 +  x +1. The Galois field contains 16 elements and α is a root of  P(x). The generator polynomial g (x) characterizes the  properties of the code. The size of the symbols is 4 bits \[1\],  \[2\].  

### PDF 第 2 页

The coding is systematic. The polynomials coefficients M  (x), R (x) and C (x) can be represented either in the form of  discrete values included between 0 and 15, or in the form of  the power of α..  

### PDF 第 2 页

In this study, we have chosen the RS codes with  parameters:  (n, k, d) = (15, 9, 7) and (15, 11, 5). The circuit  which instils the key encoding equation is given in figure1:    

### PDF 第 2 页

Figure 3 shows the functional simulation of our (15, 9)  encoder circuit, the latter has a complexity of 38 LEs.  

### PDF 第 3 页

  Syndrome  S(x)  A syndrome for a Reed Solomon code is a polynomial  with 2 * t coefficients (table 2) that depend only errors and are  calculated by substituting 2 * t roots of the polynomial  generator in C'(x).  

### PDF 第 3 页

The Figure 6 shows the performances of RS decoders  (15.9) and RS (15.11), altered by AWGN channel noise with a  BPSK modulation.  

### PDF 第 3 页

     The methodology of simulation adopted in this work is  to form the codeword C (x) using the encoding algorithm. The  errors Injection consists of adding modulo 2 the codeword  C(x) and the error polynomial E(x). The simulation example  treats the case of a message with two errors. The codeword to  be transmitted is the following sequence depending on the  chosen code:    

### PDF 第 4 页

The received message is affected by two errors in positions  2 and 9 with the amplitudesand 13   respectively.  

### PDF 第 4 页

The figure 7 shows the syndrome coefficients and the  figure 8 shows the coefficients of the two polynomials  ) (x  and σ(x). The positions of the errors are located in the figure  9.  

### PDF 第 4 页

Figure 8a: Error Locator And Evaluator Polynomial   (w: Evaluator  polynomial coefficient)  (x:   Locator polynomial coefficient)  RS (15, 9)  

### PDF 第 4 页

  Figure 8b Error locator and evaluator polynomial     (w: Evaluator  polynomial coefficient)   (x:  Locator polynomial coefficient)  for RS(15,11) code  

### PDF 第 4 页

  Figure 9a: Detection of the positions and the amplitudes of the two errors for  

### PDF 第 5 页

  Figure 9b : Detection Of The Positions And The Amplitudes Of The Two  Errors For RS(15,11) Code  

### PDF 第 5 页

The Altera’s FPGA FLEX10K  on which we separately  tested the different blocks, from the beginning,  contains  1728  LEs and 189 input / output pins. The chosen encoder/decoder  architecture, presented in the previous sections, was described  in VHDL and embedded on FPGA (EPF10K30RI2404) using  the software Quartus II from the Altera company. The area  occupied by each circuit is given in the following table 4:  

### PDF 第 5 页

TAB 4: THE AREA OCCUPIED BY DIFFERENT BLOCKS   

### PDF 第 5 页

case  Syndrome computing  175  114  Euclid  algorithm  286  243  Errors  positions  detection and  Errors  

### PDF 第 5 页

1 N  : Number of Timing Clock cycles needed in  calculating the syndrome (1 cycle in our case).   

### PDF 第 5 页

2 N : Number of cycles to calculate σ(x) and  ) (x  (3  cycles).  

### PDF 第 5 页

  3 N : Number of cycles necessary to determine the  

### PDF 第 5 页

position and the correction of errors (1 cycle).  

### PDF 第 5 页

     For the case of (15, k, d) Reed Solomon code the  operations require a latency of 5 Timing Clock cycles. As for  the architecture adopted in \[1\], 8 Timing Clock cycles are  required.  

### PDF 第 5 页

The area occupied for the decoder for the (15, 9, 7) RS  code is approximately of 972 LEs, and 868 LEs for the  decoder of (15, 11) code RS. That is to say, we have reduced  the area occupied in relation to the results in \[1\] \[2\] \[9\] \[10\].  

### PDF 第 5 页

     The design of the encoder/decoder was described in  VHDL and validated on FPGA (type FLEX10K30) using the  software Quartus II of the company Alteras. The results  showed that the area occupied and the latency is very  convincing. Indeed, we have decreased the latency and the  area occupied by adopting architecture in which each block is  pipeline and/or parallelized.  

### PDF 第 5 页

\[1\]  S.Najah et M.Mrabti."Conception VHDL et implémentation sur FPGA  du code Reed Solomon(15,k,d),traitement de signal, vol. 22, N° 2, p.  149-155.  \[2\]  A Dandache, T Vallino, F Onteiro et J.P Delahaye "code Reed Solomon   (127,k,d) avec effacement : simulation et conception sur  réseaux de  circuits programmables FPGA " traitement de signal, 1999, volume 16,  n°4, pp 331-341.  \[3\]  H. Lee and A. Azam " pipelined recursive modified Euclidean algorithm  block for low-complexity, high-speed Reed Solomon decoder",  ELECTRONICS LETTERS 18th September 2003 Vol. 39 No. 19.  \[4\]  Hsie-Chia Chang, Ching-Che Chung, Chien-Ching Lin, and Chen-Yi  Lee "A High Speed Reed Solomon decoder Chip using  Inversionless  Decomposed Architecture for Euclidean Algorithm", ESSCIRC, Issue,  24-26 Sept. 2002, p. 519-522.  \[5\]  A Dabbagh "Etude et conception d’un circuit de détection d’erreurs en  transmission d’informations numériques". PhD Thesis; Uuniversité de   Rennes I, France (1995). (In French)  \[6\]  S Najah "codes détecteurs d’erreurs implémentation sur des circuits de  type FPGA  en utilisant le langage VHDL". PhD Thesis, Faculté des  sciences Dhar Mehraz, Fez, Morocco Jan. 2006 (In French)  \[7\]  "Reed Solomon decoder". Lattice Semiconductor Corporation 2012.  http://www.latticesemi.com/products/intellectualproperty/ipcores/reedso lomondecoder.cfm  \[8\]  Aha 4011 : "10 Mbytes/sec Reed Solomon error correction device.  Product  specification. Advanced Hardware Architectures", 20 july  1998.  http://www.datasheetarchive.com/AHA4011*-datasheet.html.  \[9\]  A.Hikmat “ Implementation of Reed Solomon Encoder/Decoder Using  FPGA”, Journal of Engineering and Development, Vol. 10,N°3,  September 2006.  \[10\] B.Tiwari and M.Rajesh, “FPGA Implementation of RS Codec for digital  

