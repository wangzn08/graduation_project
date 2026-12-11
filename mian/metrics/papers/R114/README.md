# Architecture of a high speed Reed-Solomon decoder

[PDF](../../../references/RS/R114-1994.pdf) · SHA-256 86d37f2dd75467164bca98f0a3b74e4d8b61ad5c6443cbb6160b4225ad53b89b

共 2 个表格区域、6 行、2 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R114-P006-F01 · PDF 第 6 页 · Table I

Table I

[原表](R114-P006-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R114-P006-F01-R001 | Result of |
| R114-P006-F01-R002 | Verification |
| R114-P006-F01-R003 | Polynomial Evaluation Stage |
| R114-P006-F01-R004 | Table I |
| R114-P006-F01-R005 | Specifications of Experimental Circuit |

## R114-P007-F01 · PDF 第 7 页 · Table II

Table II

[原表](R114-P007-F01.png) · 提取方式 pdf_text

| 行号 | SyndromeGeneration Polynomial Generation Polynomial Evaluation correction | 2k 7k 3k 2k | - 56x256 8x256 - |
| --- | --- | --- | --- |
| R114-P007-F01-R001 | Total | 14k | 16k |

## 正文指标与公式原文

### PDF 第 1 页

Tetsuo Iwaki, Toshihisa Tanaka’, Eiji Yamada, Tohru Okuda and Taizoh Sasada  Mechatronics Systems Laboratories, Sharp Corporation  2613-1 Ichinomoto-cho, Tenri, Nara 632, Japan  *Image Systems Laboratories, Sharp Corporation  1-9-2 Nakase, Mihama-ku, Chiba 261, Japan  

### PDF 第 1 页

Abstract -  We propose an architecture of an error  correction circuit suitable for high-rate data decoding of  the ReedSolomon code. It features a maltiple-error  correction capability of 4 errors or 8 erasures. The  operational steps for multiple-error decoding are  reduced by a 4-stage pipeline and a superscalar  processor of a Galois field. The experimental circuit’s 16  Mbytels rate of data decoding is sufficient for  compressed video signals of high-definition as well as  those of standard-definition TVs.  

### PDF 第 1 页

The quality of a picture depends on its original  sampling frequency, quantization steps, and compression  scheme. The reliability of the system depends on the error  probability of the reproduced information and the error-  correction capability. To obtain highly reliable information,  errorcorrecting code technology is indispensable for digital  recording and broadcasting equipment. Among several  types of codes, the Reed-Solomon code (RS code) \[ 11 has  been widely employed in digital audiolvideo equipment  such as CDs, DATs, and professional video recorders owing  to its excellent capability for correcting burst errors and  relatively easy implementation.  

### PDF 第 2 页

where Xjand ej are the locator and value of thejth error, and  tis the number of errors. The error locator indicates a unique  error location in a code. If the symbol y, of code Yis an error,  the error locator for yk is denoted by a!  In the second stage, locators and values of errors are  derived from the syndromes. The error-locator polynomial  \[2\] is defined as  

### PDF 第 3 页

The syndrome-generation stage is implemented in  the hardware, so the processing speed does not depend on  the correction capability. However, the number of  computation steps in the error-estimation stage vanes with  the number of errors. The decoding algorithm to derive the  error location and value becomes more complex with  enhancement of the correction capability, so the error-  estimation stage determines the speed of the entire process.  Strategic decoding is a method that optimizes the  decoding algorithm according to the error condition so as to  decrease the probability of faulty correction or detection. To  achieve strategic decoding, flexibility of the decoding  circuit is required.  To implement the errorestimation stage, a systolic  array design \[5\] or a microprogrammed design is usually  adopted. The systolic array design consists of many units  operating in parallel that are linked hard to do the  computations on the polynomials easily; it is fast but not  flexible. In the microprogrammed design, strategic  decoding is possible because the decoding algorithm is  

### PDF 第 3 页

controlled by programs that are stored in ROM. However, to  achieve a higher correction capability, the computation  becomes more complex, requiring large operational steps.  Thus, it seems difficult to obtain both a highcorrection  capability and fast decoding in the same design.  To achieve both flexibility and a high correction  speed along with high correction capability, we adopted a  new design that combines a 4-stage pipeline and a  superscalar processor of a Galois field.  

### PDF 第 3 页

Because the number of operations in the error-  estimation stage becomes large. we divided the stage into  two stages: polynomial generation and polynomial  evaluation. The former is processed by the micro-  programmed computation unit of the new architecture, and  the latter is processed by a polynomial evaluator circuit  implemented in the hardware. A block diagram of the four-  stage pipeline process is shown in Fig. 1. The four blocks  correspond to the four pipeline stages: syndrome generation,  polynomial generation, polynomial evaluation, and  correction.  

### PDF 第 4 页

Cycle  ~  i  j  it1  :  it2  :  it3  :  Rezi$ord  ith code  itlst ccdei itand c d e i  it3rd codei  

### PDF 第 4 页

Fig. 2 shows the data flow of the pipelines. Each  stage operates independently. During first period,  syndromes are calculated from the received code word. The  outputs of the stage are passed to second stage at the end of  first period, and they are used to generate polynomials in  second stage. The processes of each stage are done  sequentially in this way.  As the number of stages increases from 3 to 4, the  delay time between the input and the output increases by one  code-word period. However, the speed of data decoding  increases because the computation steps per stage decrease.  

### PDF 第 4 页

A parallel-operation architecture called the  "superscalar" was adopted into the polynomial- generation  stage. A block diagram of the computation unit is shown in  Fig. 3. Two computation pipelines exist in the processor.  The data on 4-data buses are stored in 4 input registers (XI,  X,, Y,, and Y,); then two independent operators (X,Y)  calculate either a multiplication or an addition on a Galois  field. A third operator (Z) adds the results of the advanced  operators. The output of operator X or Z is selected and  stored in multiport register A, and the output of Y or Z is  stored in register B. Therefore, either two independent 2-  input operations or a 4-input operation is available. This  architecture is suitable for computing either the polynomial  or the matrix. For example, the second-order determinant,  

### PDF 第 4 页

A multiport register has 5 output ports. Four output  ports are connected to the 4 data registers, and 1 output port  is used in the move command, which passes the results to the  next stage.  The processor is controlled by programs stored in the  ROM. The program flow is controlled by a conditional or  unconditional jump command, so the optimum algorithm  can be selected according to the decoding strategy. Either a  jump or a move command is processed in parallel with the  operational  command. A  program-development  environment, consisting of an assembler and a simulator that  work on a PC, was also developed along with the hardware.  

### PDF 第 5 页

Fig. 5 shows an example of the computation for  correcting t errors. Only the process concerning generation  of the error locator and the evaluator polynomials is shown  in the chart.  First, a determinant of M, -  a square matrix of tth  order -  is calculated. If it equals zero. the number of errors  is less than t, and then the determinant of  is recalculated.  When the determinant is not equal to zero, the number of  errors must be t, and then the coefficients of the error-locator  polynomial (U, to U,) are calculated from the syndromes.  After that, the coefficients of the error-evaluator polynomial  (coo to w,~)  are calculated from the syndromes and the error-  locator polynomial. Finally, both coefficients are moved to  the error locator, and the evaluator registers for the next  stage of processing.  

### PDF 第 5 页

Figure 6 Flow Chart of k Erasure  and f Error Correction  

### PDF 第 5 页

Fig. 6 shows an example of k-erasure correction. An  erasure is an error whose location is already known by  another method. However, to share the following pipeline  stage with the error-correction process, the error-locator  polynomial for erasures \[A(z)\] is generated from its erasure  location. After that. the error-evaluator polynomial for  erasures \[q(z)\] is calculated from the S(z) and A(z). In the  case where the order of q(z) is equal to or greater than that  of A(z), one or more errors (but not erasures) exist on the  symbols. In this case, the error-locator polynomial for errors  is calculated from q(z), and then the new locator and  evaluator polynomials are recalculated.  

### PDF 第 6 页

Therefore, when the value of locator polynomial equals  zero, the value of the error is also obtained by (1 1).  To check the decoding process, the number of the  roots is compared with the number of errors that were found  in the polynomial-generation stage. Furthermore, a  verification syndrome is recalculated from the derivederror  value and locations and compared with a reference  syndrome that is not used in the polynomial generation  process.  

### PDF 第 6 页

Table I shows the specifications of the experimental  decoding circuit. The primitive polynomial of the Galois  field is same as that of the conventional RS code used in  CDs or DATs. The maximum data-decoding rate is 16  Mbytels, which is a sufficient speed for digital VCRs. The  correction capability is considered to be suitable for both the  inner and the outer code of the product code. The error  correction is applicable to 1 to 4 errors when it is used for the  inner code and 1 to 8 erasure corrections when it is used for  

### PDF 第 7 页

the outer code. Then sufficient error-detection capability is  also achieved to enable concealment of uncorrectable  errors.  The experimental circuit is fabricated with general-  purpose ICs, such as TTL, ROM, RAM,  PLD, and FFGA.  We have achieved 4 error or 8 erasure corrections at the 16  Mbytels rate. The number of gates and ROM size for each  stage are given in Table 11. We estimate the hardware size to  be about 14k gates and 16-kbit ROM. Because there are  propagation delays in some ICs, the data-decoding rate is  limited to 16 Mbytelsec in the experimental circuit.  However. further improvement in speed is possible if these  circuits are integrated into one LSI chip.  

### PDF 第 7 页

We have developed an error-correction circuit.  Features such as a 4-stage pipeline and a superscalar design  enable high-speed decoding along with a high-correction  capability and flexibility. A maximum of 4 error corrections  or 8 erasure corrections is possible at the data-decoding rate  of 16 Mbytels, which is sufficient efficiency for consumer  digital VCRs.  This architecture can be integrated into digital, high-  definition VCR circuits. Adoption of this architecture may  increase the speed of advanced TV broadcasting and other  high-speed digital equipment.  

### PDF 第 7 页

The authors are grateful to members of A1 173 Project  Team, TV & Video Group, Sharp Corporation, for their  valuable advice on specifications. The authors are also  grateful to Dr. Ishikawa, the division general manager of  Mechatronics Systems Laboratories, Sharp Corporation, for  his direction and encouragement.  

### PDF 第 7 页

\[l\] I. S. Reed and G. Solomon, "Polynomial code over  certain finite field," J. Soc. Indust. Appl. Math., vol. 8.  pp. 300-304,1%0.  

### PDF 第 7 页

123 W. W. Peterson, "Encoding and error-correction  procedures for the Bose-Chaudhuri codes," IRE Trans.  Inform. Theory, vol. IT-6, pp. 459470, 1960.  

### PDF 第 7 页

\[3\] F. Polkinghom, Jr.. "Decoding of double and triple  error correcting Bose-Chaudhuri code," IEEE Trans.  Inform. Theory, vol. IT-12, pp. 480481,1966.  

### PDF 第 7 页

\[5\] H. M. Shao, T. K. Truong, L. J. Deutsch. J. H. Yuen  and I. S. Reed, "A VLSI design of a pipeline Reed-  Solomon decoder." IEEE Trans. Comput., vol. C-34,  pp. 393402,1985.  

### PDF 第 8 页

Tetsuo Iwaki received his B.S. Degree from Himeji Institute of  Technology, Himeji, Japan in 1982 and M.S. Degree from Kobe University, Kobe,  Japan in 1984. He joined the Sharp Corporation in 1984. He has been engaged in  development of magnetic recording systems. Since 1992, he has been the  supervisor of the Mechatronics Systems Laboratories. He is a member of the  Institute of Electronics, Information and Communication Engineers (IEICE) of  Japan.  

### PDF 第 8 页

Toshihisa Tanaka received his B.S. Degree from Utsunomiya University,  Utsunomiya, Japan in 1986. He joined the Sharp Corporation in 1986 and engaged  in the development of magnetic heads. Since 1990, he has been developing digital  recording systems. Since 1993, he has been the assistant supervisor of the Image  Systems Laboratories.  

### PDF 第 8 页

Eiji Yamada received his B.S. and M.S. Degree from Osaka University,  Osaka, Japan in 1987 and 1989, respectively. He joined the Sharp Corporation in  1989 and engaged in the development of magnetic recording systems. He is a  member of the Japan Society of Mechanical Engineers (JSME) and a member of the  Institute of Electronics, Information and Communication Engineers (IEICE) of  Japan.  

### PDF 第 8 页

Tohru Okuda received his B.S., M.S., and Ph.D. Degree from Osaka  University, Osaka, Japan in 1973, 1975, and 1978, respectively. He joined the  Sharp Corporation in 1978 and engaged in the development of magnetic recording  systems. Since 1990, he has been a senior research scientist. He is a member of the  Japan Society of Precision Engineering and a member of the Institute of  Electronics, Information and Communication Engineers (IEICE) of Japan.  

### PDF 第 8 页

Taizoh Sasada received his B.S. Degree from Kansai University, Osaka,  Japan in 1967. He joined the Sharp Corporation in 1967 and engaged in the  development of analog audio equipment and digital audio equipment. Since 1975,  he has been active in the development of magnetic recording systems. Since 1986,  he has been the department general manager of Mechatronics Systems  Laboratories. He is a men-ber of the Institute of Television Engineering (ITE) of  Japan.  A *   

