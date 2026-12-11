# An Ultra High-Speed Reed-Solomon Decoder

[PDF](../../../references/RS/R088-0.pdf) · SHA-256 6d5a4c8d19b466395af93286c1acca5f40d52e7540f3f8132f0c2a5ca458c1e8

共 6 个表格区域、46 行、46 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R088-P004-T01 · PDF 第 4 页 · Table II

Table II. Comparison of Hardware Complexity for KES Blocks.

[原表](R088-P004-T01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R088-P004-T01-R001 | Architecture Critical path delay Latency |
| R088-P004-T01-R002 | Proposed PrME 3Tor2+Txnor2+Tmux2 +Tff 2n+12 |
| R088-P004-T01-R003 | Systolic ME \[5\] 3Tor2+Txnor2+Tmux2+Tff 10t |
| R088-P004-T01-R004 | EA \[6\] Trom+Tand2+2Tmult+Tadd+2Tmux2+Tff 2t |
| R088-P004-T01-R005 | RiBM \[7\] Tmult+Tadd+Tff 2t |

## R088-P004-T02 · PDF 第 4 页 · Table II

Table II. Comparison of Hardware Complexity for KES Blocks.

[原表](R088-P004-T02.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R088-P004-T02-R001 | Critical path delay |
| R088-P004-T02-R002 | 3Tor2+Txnor2+Tmx2+Tff |
| R088-P004-T02-R003 | 3Tor2+Txnor2+Tmux2+Tf |
| R088-P004-T02-R004 | Trom+Tand2+2Tmut+Tadd+2Tmux2+Tff |
| R088-P004-T02-R005 | Tmuli+Tadd+Tf |
| R088-P004-T02-R006 | Tmult+Tadd+Tf |

## R088-P004-T03 · PDF 第 4 页 · Table II

Table II. Comparison of Hardware Complexity for KES Blocks.

[原表](R088-P004-T03.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R088-P004-T03-R001 | Tmult+Tadd+Tff 2t |
| R088-P004-T03-R002 | Tmult+Tadd+Tff 2t+2 |
| R088-P004-T03-R003 | Hardware Complexity for KES Blocks. |
| R088-P004-T03-R004 | Systolic RiBM Parallel |
| R088-P004-T03-R005 | EA \[6\] |
| R088-P004-T03-R006 | ME \[5\] \[7\] ME \[8\] |
| R088-P004-T03-R007 | 8t 3t+1 6t+2 6t+2 |
| R088-P004-T03-R008 | 8t 4t+1 3t+1 3t+1 |
| R088-P004-T03-R009 | 78t+4 14t+6 6t+2 6t+4 |

## R088-P004-T04 · PDF 第 4 页 · Table III

Table III. Implementation Results of RS(255,239) Decoders.

[原表](R088-P004-T04.png) · 提取方式 pdf_text

| 行号 | D-FFs 170 MUXes 30 Table III. Design | 78t+4 40t+2 Implementation Results Propsoed PrME | 14t+6 11t+4 of RS(255,239) Systolic ME \[5\] | 6t+2 3t+1 Decoders. Parallel ME \[8\] | 6t+4 N/A EA \[6\] |
| --- | --- | --- | --- | --- | --- |
| R088-P004-T04-R001 | Syndrome | 3,000 | 3,000 | 2,500 | 3,000 |
| R088-P004-T04-R002 | KES | 17,000 | 117,500 | 21,000 | 44,700 |
| R088-P004-T04-R003 | Chien, Forney, Error | 4,600 | 4,600 | 15,000 | 4,600 |
| R088-P004-T04-R004 | Total # of Gates | 24,600 | 124,600 | 38,500 | 55,600 |
| R088-P004-T04-R005 | Clock Rate (MHz) | 625 | 625 | 112 | 300 |
| R088-P004-T04-R006 | Latency (clocks) | 522 | 355 | 168 | 287 |

## R088-P004-T05 · PDF 第 4 页 · Table IV

Table IV. Implementation Results of 16-Channel RS Decoders.

[原表](R088-P004-T05.png) · 提取方式 pdf_text

| 行号 | 列1 | (0.83µs) | (0.57µs) (1.5µs) | (0.96µs) |
| --- | --- | --- | --- | --- |
| R088-P004-T05-R001 | Throughput (Gb/s) | 5 | 5 2.5 | 2.4 |
| R088-P004-T05-R002 | Syndrome | 48,000 | 48,000 | 40,000 |
| R088-P004-T05-R003 | KES | 272,000 | 468,000 | 84,000 |
| R088-P004-T05-R004 | Chien, Forney, Error | 73,000 | 73,000 | 240,000 |
| R088-P004-T05-R005 | Total # of Gates | 393,000 | 589,000 | 364,000 |
| R088-P004-T05-R006 | Clock Rate (MHz) | 625 | 625 | 112 |
| R088-P004-T05-R007 | Throughput (Gb/s) | 80 | 80 | 40 |

## R088-P004-F01 · PDF 第 4 页 · Table I

Table I. Comparison of Critical Path Delay and Latency for KES Blocks.

[原表](R088-P004-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R088-P004-F01-R001 | In this paper, the ultra high-speed RS decoder using the PrME |
| R088-P004-F01-R002 | algorithm block is presented. A high-speed, low-complexity PrME |
| R088-P004-F01-R003 | algorithm block is proposed and applied to the design of ultra |
| R088-P004-F01-R004 | high-speed RS decoder architecture. The pipelined recursive structure |
| R088-P004-F01-R005 | enables us to implement the high-speed, low-complexity PrME |
| R088-P004-F01-R006 | algorithm block, which has only one processing element. As a result, |
| R088-P004-F01-R007 | the proposed 80-Gb/s 16-channel RS decoder has a hardware |
| R088-P004-F01-R008 | complexity comparable to a previously published 40-Gb/s RS |
| R088-P004-F01-R009 | decoder design \[8\]. The proposed 80-Gb/s 16-channel RS decoder is |
| R088-P004-F01-R010 | the highest throughput implementation to date and is projected |
| R088-P004-F01-R011 | towards the next generation FEC devices for optical communications |
| R088-P004-F01-R012 | with a data rate of 40-Gb/s and beyond. |
| R088-P004-F01-R013 | Table I. Comparison of Critical Path Delay and Latency for KES Blocks. |

## 正文指标与公式原文

### PDF 第 1 页

  Abstract-This paper presents an ultra high-speed Reed-Solomon  (RS) decoder architecture using a novel pipelined recursive  Modified Euclidean (PrME) algorithm block. The RS decoder  features a high-speed, low-complexity PrME algorithm block for  key equation solver. The pipelined recursive structure enables us  to implement the high-speed, low-complexity PrME algorithm  block, which has only one processing element. Pipelining and  parallelizing allow inputs to be received at very high data  processing rates and outputs to be delivered at correspondingly  high rates with minimum delay. This paper presents the key ideas  applied to the design of ultra high-speed RS decoder architecture,  especially that for achieving high throughput 80-Gb/s and  reducing area complexity. The ultra high-speed 80-Gb/s  16-channel RS decoder has been designed and implemented with  the 0.13-µm CMOS technology in a supply voltage of 1.2 V.  The  proposed RS decoder has a core gate count of 393 K and operates  at a clock rate of 625 MHz.    

### PDF 第 1 页

THE use of Forward Error Correction (FEC) in optical networks  was pioneered for submarine systems where detection and correction  of errors were critical for transmission over very long haul networks.  Out of many error correction codes, Reed-Solomon (RS) codes have  been widely used in a variety of communication systems such as  wireless, satellite communications, magnetic and optical storage as  well as in networking communications. An 8-byte error-correcting  RS(255,239)  code  is  recommended  by  International  Telecommunication Union (ITU-T) for submarine fiber optic systems  \[1\]. The RS decoder can be implemented using the Euclidean  algorithm  (EA),  Modified  Euclidean  (ME)  algorithm  or  Berlekamp-Massey (BM) algorithm to solve a key equation \[2\]. The  most commonly used RS decoder architecture, which can detect and  correct up to t errors, consists of three main components. First  component is a Syndrome Computation (SC) block. It generates a  syndrome polynomial S(x), which is a function of the error pattern in  the received codeword. This polynomial is used in the second  component of the RS decoder, the Key-Equation Solver (KES) block  for solving the key equation S(x)σ(x) = ω(x) mod x2t. The EA  algorithm, ME algorithm or BM algorithm can be used to solve the  key equation for an error-locator polynomial σ(x) and an error-value  polynomial ω(x). In the third component of the RS decoder, both the  error locator and the error value polynomials are used to find the error  magnitude values corresponding to the error locations using the Chien  search and the Forney algorithms. The output of this block is the  corrected received codeword, which is read out of the decoder. In  addition, a FIFO memory is used to buffer the received symbols while  the decoder executes the error detection and correction process. The  depth of the FIFO is relative to the total latency of the decoder  components.   

### PDF 第 1 页

recursive modified Euclidean (PrME) algorithm block.    Presently, RS(255,239) code is commonly used in high-speed (40  Gb/s and beyond) fiber optic systems. However, as data rates  approach 40-Gb/s and beyond, all existing RS decoders using  systolic-array structure \[3\]-\[6\] cause relatively huge hardware  complexity and power consumption, leading to difficulty in  system-level integration.  

### PDF 第 1 页

In this paper, novel pipelined recursive modified Euclidean  (PrME) algorithm block is proposed to reduce the hardware  complexity and improve the clock frequency in the RS(255,239)  decoder. This design provides us with much reduced hardware  complexity and high clock frequency as compared to the conventional  systolic-array \[3\]-\[5\] and parallel ME algorithm \[8\] blocks. Using  proposed RS decoder, the ultra high-speed 80-Gb/s 16-channel RS  decoder is proposed for very high-speed optical communications.   

### PDF 第 1 页

Section II describes basic overview of the RS decoder architecture.  Section III presents the proposed high-speed, low-complexity PrME  algorithm architecture for the KES block.  Section IV shows the  design of ultra high-speed 80-Gb/s 16-channel RS decoder. In Section  V, the performance comparison for several RS decoders is described.  The conclusions are given in Section VI.     

### PDF 第 1 页

Let C(x) and R(x) be the codeword polynomial and received  polynomial, respectively. The transmitted polynomial can be  corrupted by channel noise during the transmission. Therefore, the  received polynomial can be described as R(x) = C(x) + E(x) = Rn-1 xn-1  + …+ R1x + R0, where E(x) is the error polynomial. The first step in  the decoding algorithm is to calculate 2t syndromes Si, 0≤i≤2t-1,  which are used to correct correctable errors. If all 2t syndromes Si (0≤  i ≤2t-1) are zero, then the received polynomial R(x) is a valid  codeword C(x) with no transmission errors.  The syndrome polynomial S(x) is defined as S(x)=S0 + S1x + … +  S2t-1x2t-1 = i t 

### PDF 第 1 页

primitive polynomial p(x)=x8+x4+x3+x2+1 and t=8, hence a  primitive element in GF(28). Fig. 2 shows the syndrome cell and the  syndrome computation block.      

### PDF 第 2 页

The Syndrome polynomial S(x) is used in the KES block for  solving the key equation S(x)σ(x) = ω(x) mod x2t. Solving for this  equation we computes the error-locator polynomial σ(x) = σtxt +  σt-1xt-1 +…..+ σ0 and the error value polynomial ω(x) = ωt-1xt-1 +…..+  ω1x + ω0. In designing the KES block, the proposed PrME algorithm  block is utilized to reduce the hardware complexity and improve the  clock frequency. The details of novel PrME algorithm block is  described in section III.  

### PDF 第 2 页

After the KES block, the error locator polynomial σ(x) and the  error value polynomial ω(x) are then fed into the Chien search  algorithm block, which calculates the roots of the error locator  polynomial. Forney algorithm block works in parallel with the Chien  search block to calculate the magnitude of the error symbol at each  error location. Let the error locator polynomial of degree n over  GF(2m) be defined by, σ(x) = σtxt + σt-1xt-1 +…..+ σ0, where the  coefficients σi ε GF(2m)  for 0 ≤ i ≤ t-1. It is well known that Chien  search algorithm \[2\] can be used to find the roots of an error locator  polynomial of degree t in GF(2m), where t is the maximum number of  errors that can be corrected in the RS code. Fig. 3 shows the Chien  search block, Forney algorithm and error correction blocks, which  generate the error value and then the corrected symbol. Each error  value is simply added (XORing in binary) to the received symbol  fetched from a FIFO to produce the corrected symbol. At the locations  where no errors have occurred, the error values are zero and thus do  not change the received polynomial at those locations when added.  

### PDF 第 2 页

A.  Modified Euclidean Algorithm    The ME algorithm is used to obtain the error locator polynomial σ(x)  and the error value polynomial ω(x) by solving the key equation  S(x)σ(x)=ω(x) mod x2t.   

### PDF 第 2 页

algorithm and error correction block.    Input:   S(x), x2t  Initialization:    

### PDF 第 2 页

if (li-1 ≥ 0)          begin            Ri(x) = \[bi-1 Ri-1(x)\] – x|li-1| \[ai-1 Qi-1(x)\];                (1a)            Qi(x) = Qi-1(x);                                                      (2a)   Li(x) = \[bi-1 Li-1(x)\] – x|li-1| \[ai-1 Ui-1(x)\];                (3a)            Ui(x) = Ui-1(x);                                                      (4a)          end        else          begin            Ri(x) = \[ai-1 Qi-1(x)\] – x|li-1| \[bi-1 Ri-1(x)\];               (1b)            Qi(x) = Ri-1(x);                                                      (2b)            Li(x) = \[ai-1 Ui-1(x)\] – x|li-1| \[bi-1 Li-1(x)\];               (3b)            Ui(x) = Li-1(x);                                                      (4b)          end        li-1 ← deg(Ri-1(x)) – deg(Qi-1(x));                                   (5)        end  Output:  σ(x), ω(x);    In i-th iteration, ai-1 and bi-1 are the leading coefficients of  Ri-1(x) and Qi-1(x), respectively, and the algorithm stops when  deg(Ri(x)) < t, where deg(•) denotes the degree of a  polynomial.      

### PDF 第 3 页

In the ME algorithm, only one syndrome polynomial is computed  in the time interval of one codeword. As a consequence, a substantial  portion of the conventional systolic-array structure in \[3\]-\[5\] is  always idling. This fact makes it possible for more efficient design  using a single recursive processing element (PE) without  deteriorating the data processing rate. Fig. 4 shows the block diagram  of the low-complexity PrME algorithm block, which consists of a  pipelined Degree Computation (DC) Unit, Polynomial Arithmetic  (PA)  Unit,  Parallel  Degree  Detection  (PDD)  Unit,  and  Shift-Registers (SRs) connected by means of recursive loop. Fig. 4(b)  shows a detailed PrME algorithm block with the PDD unit.  

### PDF 第 3 页

Degree Computation: The first part of the DC unit compares the  degrees of the Ri-1(x) and Qi-1(x) polynomials using a 5-bit  comparator. This comparison determines when the polynomials, Ri(x)  and Qi(x) equations (3&4) need to be exchanged. Therefore, the  

### PDF 第 3 页

exchange from equations (1&2) and the two polynomials Li(x) and  Ui(x) from control circuit computes li-1 in equation (5). The second  part of the DC unit computes the degrees of both the Ri(x) and Qi(x)  polynomials for the next ME iteration. These polynomial degree  values are held constant until the next iteration to avoid any  dependency between the two successive iterations since a single  highly pipelined ME algorithm block is utilized recursively.   

### PDF 第 3 页

Polynomial Arithmetic: The PA unit processes the finite-field  arithmetic on each of the polynomials Ri-1(x), Qi-1(x), Ui-1(x) and  Li-1(x), and generate the updated coefficients of each polynomial  serially which are fed back into the PA unit in the descending order.  For the first iteration, a parallel to serial converter is used between the  syndrome block and the PrME algorithm block to serialize the  syndrome polynomial. The “start” signal is always aligned with the  leading coefficients ai-1 and bi-1 of Ri(x) and Qi(x) polynomials,  respectively, to indicate the beginning of the polynomials. The “start”  signal, as well as xQ0(x) and xU0(x), is delayed by one time unit in  such a manner that the leading coefficients of R1(x), Q1(x), L1(x) and  U1(x) are properly initiated by the start signal at first iteration step of  the ME algorithm. The PA unit processes finite-field multiplications  and additions. One PA unit contains four fully-pipelined Galois-field  multipliers, two Galois-field adders, and ten multiplexers in order to  calculate the equations (1)-(4). The PA unit has five pipelining stages  to provide significant improvement to the clock frequency. The  eleven stage shift-registers are used to store the output of each  recursive iteration step. Therefore, the PrME algorithm block has  total of sixteen pipelining stages.   

### PDF 第 3 页

Parallel Degree Detection: The proposed PDD structure detects  and compares the degree of the Ri(x) and Qi(x) polynomials in parallel  to generate the “stop” signal. At the end of each iteration step, the  5-bit degree value in the DC unit is used to address the select line of  the multiplexers. These multiplexers are used to align the coefficients  of both the Ri(x) and the Qi(x) polynomials. If 8-most significant  coefficients of both the polynomials are zeros, 8-least significant  coefficients are compared and then “stop” signal is generated. The  “stop” signal is used as a second level synchronous reset for all the  registers in the PrME algorithm block and thus consequently puts the  PA unit and the DC unit in the low-power mode. If Ri(x) > Qi(x), in  which case error-locator polynomial σ(x) is Li(x) and the error value  polynomial ω(x) is Ri(x), otherwise σ(x) is Ui(x) and ω(x) is Qi(x).   

### PDF 第 3 页

As the data rate reach 40-Gb/s and beyond, the hardware  complexity and power consumption of the RS decoders can become  the barriers to integrate them at a low cost. Therefore, the proposed  RS decoder using PrME algorithm block can be used in a multiple  channel configuration to obtain the desired throughput.   The proposed RS decoder is a fully pipelined structure, running at  much faster clock rate. Taking advantage of the low-complexity and  high-speed of the proposed 5-Gb/s RS decoder channel, we can  implement the 16-channel RS decoder with capability to handle  80-Gb/s data processing rates as shown in Fig. 5. The proposed  16-channel RS decoder has sixteen RS decoders working  independently with respect to the core decoder logic, but sharing the  controllers. A simple brute-force replicated implementation is chosen  to keep the control logic in its simplest form. As the bandwidth of all  the key components of the RS decoder is fully utilized, the  time-multiplexing of the proposed RS decoder is not possible without  dedicating multiple ME algorithm blocks in the single channel. For  this reason the multiple channel RS decoder structure proposed in this  paper is implemented using identical RS decoder fingers.        

### PDF 第 4 页

16 x 522 x  8-bit D-FF FIFO 

### PDF 第 4 页

16-Bytes @ 625 MHz 

### PDF 第 4 页

The proposed ultra high-speed RS decoder using PrME algorithm  block was first modeled in Verilog HDL and functionally verified  using CADENCE NC-Verilog simulator. The outputs from the  Verilog coded architecture are validated against a bit-accurate  C-coded model. After functional validation, the architecture was  synthesized for appropriate time and area constraints using  SYNOPSYS Design Compiler. TSMC 0.13-µm CMOS technology  and standard cell library optimized for a 1.2V supply voltage was  used.  

### PDF 第 4 页

Table I shows the comparison of critical path delay and latency for  various KES blocks. The critical path of the proposed RS decoder is  the 5-bit comparator in the DC unit, and thus the critical path delay is  defined as 3Tor2+Txnor2+Tmux2+Tff. The initial latency for the proposed  RS decoder is 2n+12 clock cycles, after a corrected codeword is  generated every n clock cycles. Table II summarizes the hardware  complexity of the various KES architectures. It can be seen that, in  comparison to the conventional KES blocks \[5\]-\[8\], the proposed  PrME algorithm block requires only 4 finite-field multipliers, 2  finite-field adders and 170 D-FFs. As a result, it shows significantly  reduced hardware-complexity as compared to the conventional ME  algorithm \[5\]\[8\], Euclidean algorithm \[6\], and BM algorithm \[7\]  blocks. Table III compares the gate count, clock rate, latency and  throughput of several RS decoders. Comparing the core logic for the  RS decoders (without FIFO memory), the proposed RS decoder  requires only 20% and 44% of the gate count of the RS decoders using  previous systolic-array ME algorithm \[5\] and Euclidean algorithm  \[6\], respectively. It is seen that comparing with the RS decoder using  parallel MEA block \[8\], the proposed RS decoder requires only 63%  of the gate count. Table IV compares the gate count for the  16-channel RS decoders. Our proposed 16-channel RS decoder using  PrME algorithm block has 80-Gb/s data processing rate and a gate  count of 393 K. As a result, the proposed 80-Gb/s RS decoder core  logic complexity is similar to that of the 40-Gb/s design, while its data  processing rate is significantly higher.  

### PDF 第 4 页

In this paper, the ultra high-speed RS decoder using the PrME  algorithm block is presented. A high-speed, low-complexity PrME  algorithm block is proposed and applied to the design of ultra  high-speed RS decoder architecture. The pipelined recursive structure  enables us to implement the high-speed, low-complexity PrME  algorithm block, which has only one processing element. As a result,  the proposed 80-Gb/s 16-channel RS decoder has a hardware  complexity comparable to a previously published 40-Gb/s RS  decoder design \[8\]. The proposed 80-Gb/s 16-channel RS decoder is  the highest throughput implementation to date and is projected  towards the next generation FEC devices for optical communications  with a data rate of 40-Gb/s and beyond.  

### PDF 第 4 页

Multipliers  4  8t  3t+1  6t+2  6t+2  Adders  2  8t  4t+1  3t+1  3t+1  D-FFs  170  78t+4  14t+6  6t+2  6t+4  MUXes  30  40t+2  11t+4  3t+1  N/A    

### PDF 第 4 页

Syndrome  3,000  3,000  2,500  3,000  KES  17,000  117,500  21,000  44,700  Chien, Forney, Error  4,600  4,600  15,000  4,600  Total # of Gates  24,600  124,600  38,500  55,600  Clock Rate (MHz)  625  625  112  300  Latency (clocks)  522  (0.83µs)  

### PDF 第 4 页

287  (0.96µs)  Throughput (Gb/s)  5  5  2.5  2.4    Table IV. Implementation Results of 16-Channel RS Decoders.  

### PDF 第 4 页

Syndrome  48,000  48,000  40,000  KES   272,000  468,000  84,000  Chien, Forney, Error  73,000  73,000  240,000  Total # of Gates  393,000  589,000  364,000  Clock Rate (MHz)  625  625  112  Throughput (Gb/s)  80  80  40  Technology  0.13µm, 1.2V  0.13µm, 1.2V  0.16µm, 1.5V  

### PDF 第 4 页

\[1\] “Forward  Error  Correction  for  Submarine  Systems,”  Telecommunication Standardization Section, International  Telecom. Union, ITU-T Recommendation G.975, Oct. 2000.  \[2\] S.  B.  Wicker,  “Error  Control  Systems  for  Digital  Communication and Storage,”   Prentice Hall, 1995.  \[3\] H. M. Shao, T. K. Truong, L. J. Deutsch, J. H. Yuen and I. S.  

### PDF 第 4 页

Reed-Solomon Decoders,” IEEE Jour. of Solid-State Circuits,  vol. 34, no. 3, Mar. 1999.  \[5\] H.  Lee,  “High-Speed  VLSI  Architecture  for  Parallel  Reed-Solomon Decoder,” IEEE Trans. On VLSI Systems, vol. 11,  no. 2, pp. 288-294, April. 2003.  \[6\] H. Lee, “An Area-Efficient Euclidean Algorithm Block for  

### PDF 第 4 页

Reed-Solomon Decoder,” IEEE Computer Society Annual  Symposium on VLSI, pp. 209-210, Feb. 2003.  \[7\] D. V. Sarwate and N. R. Shanbhag, “High-Speed Architecture  

### PDF 第 4 页

for Reed-Solomon Decoders,” IEEE Trans. on VLSI Systems,  vol. 9, no. 5, pp. 641-655, Oct. 2001.  \[8\] L. Song, M-L. Yu and M. S. Shaffer, “10 and 40-Gb/s Forward  

