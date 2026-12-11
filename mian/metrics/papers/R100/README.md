# High speed reed-solomon decoder with pipeline architecture

[PDF](../../../references/RS/R100-0.pdf) · SHA-256 f50f2c8a0e0ecd762e218861273d9d72d70a4d13d3ccfe1fae978864065fc920

共 2 个表格区域、7 行、34 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R100-P004-T01 · PDF 第 4 页 · Table 1

Table 1:   The RS Parameters

[原表](R100-P004-T01.png) · 提取方式 pdf_text

| 行号 | have | been m | comprised. Table 1: n | The RS k | Parameters t | R(k/n) |
| --- | --- | --- | --- | --- | --- | --- |
| R100-P004-T01-R001 |  | 8 | 255 | 241 | 7 | 0.945 |
| R100-P004-T01-R002 |  | 9 | 511 | 493 | 9 | 0.964 |
| R100-P004-T01-R003 |  | 10 | 1023 | 1001 | 11 | 0.978 |
| R100-P004-T01-R004 |  | 11 | 2047 | 2021 | 13 | 0.987 |
| R100-P004-T01-R005 |  | 12 | 4095 | 4065 | 15 | 0.992 |

## R100-P004-T02 · PDF 第 4 页 · Table 2

Table 2:   The RS(32,28) Parameters

[原表](R100-P004-T02.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 | 列6 |
| --- | --- | --- | --- | --- | --- | --- |
| R100-P004-T02-R001 |  | 12 | 4095 | 4065 | 15 | 0.992 |
| R100-P004-T02-R002 |  | g | (x ) | 1 | + x 2 + x 4 | + x 8 |

## 正文指标与公式原文

### PDF 第 1 页

High Speed Reed-Solomon Decoder  with Pipeline Architecture      Y. S. Kavian, A. Falahati, A. Khayatzadeh, M. Naderi  Iran University of Science & Technology (IUST), Narmak, Tehran, Iran          Y_S_Kavian@hotmail.com          Abstract- Quality of service (QoS) is one of the most important  factors in mobile communication networks. Decreasing of  delay, including processing time, and error correction are  proposed to get higher QoS in  mobile networks. Reed-Solomon  coding is one of the most important schemes for this purpose,  for error correction. In this paper a pipeline approach of RS  decoder is proposed to reduce the processing time. In the  pipeline architecture of Reed-Solomon  decoder two schemes   are proposed, first the Reed-Solomon decoder is developed in  five stages pipeline, then to reduce the data dependencies  between stages, it is developed by three stages pipeline. Because  of the data dependency between the stages, it is impossible  to  achieve ideal speedup.  In the five-stage pipeline scheme of RS  decoder the data dependency has been caused the %18.5 loss in  the speedup, this value for the three-stage pipeline scheme is  about %14. The hardware description language (HDL) method  is employed to hardware synthesis  the Reed-Solomon decoder  on FPGA chips.     Keywords-Coding,    Reed-Solomon  Coding  ,  Pipeline  Architecture, HDL, FPGA.      I.   INTRODUCTION    Quality of service (QoS) is one of the most important  factors in mobile communication networks. There are many  factors which affect the QoS, including throughput, delay,  jitter and  lose ratio. So the decreasing of delay and error  correction is proposed to get higher QoS in  mobile  networks \[1\]. Two basic operations to transmit data in  mobile network are encoding and decoding. The encoder  get the raw data from the source and add some redundancy  part such as parity check to encoded data which is sent   through a channel to sink. The decoder recover the received  data and perform error correction algorithm \[2\]. In figure 1,  the data transfer model is shown.  One of the most  important codes for error correction  which has many  application  in digital communication systems is Reed- Solomon algorithm \[3\]. There are two methods to  implement the RS encoder and decoder; software  and  hardware. The software method usually is slower than  hardware   method.   In  hardware  method  usually  two  categories  are  proposed,  implementation  by  DSP   processors and implementation   on   FPGA chips. The   application specific integrated circuits (ASIC) and field  programmable    gate    array    (FPGA)   allow  to reduction    

### PDF 第 1 页

  Fig. 1.   The Data Transfer Model      development time as well as improve the efficiency in  circuit and system design. In data decoding process the  reducing of decoding time is very important in order to get  higher data rates. One  of  the most useful methods to  reduce the decoding time is the parallel processing  employment. Parallel processing method is utilized to get  more powerful operation due to simultaneously. There are  some techniques such as pipelining to execution some  simultaneous tasks . Cost-effective designs, usually require  improved architectural designing techniques such as  pipeline architecture.  Pipeline method can be an efficient  parallel method which allows high data rates on  low-cost  technologies such as FPGA. In pipeline method one  operation is divided to some sub-task. Each sub-task is  developed through an specific hardware called stage.    In this paper to reduce the decoding processing time the  pipeline architecture has been employed. The pipeline  architecture of Reed-Solomon decoder has two schemes,  one of them has five stages( syndrome computation stage,  Euclidean algorithm stage, Chien search stage, Forney  algorithm stage and error correction stage). The other  pipeline scheme of RS decoder has three stage, including,  syndrome computation stage, the key equation solving  stage and error evaluation stage. The speedup of  five-stage  scheme is bigger than the three-stage scheme. The HDL  design method is used to design the  Reed-Solomon   decoder.  The hierarchical  scheme  which  has been  used   to design the RS encoder is down-top. The rest of the paper  is as follows, in section II the Reed-Solomon coding  

### PDF 第 2 页

including the encoder design and decoder design is  described. In section III the HDL design of RS decoder is  described. In section IV the two pipeline schemes of RS  decoder is presented. In section V the results are presented  and finally the paper is concluded in section IX.    II.  REED-SOLOMON CODE    Reed-Solomon code has many applications in digital  communication and computer systems including satellite  communication, digital television, broadband modems,  wireless communication and storage devices. RS codes  which is in a linear block code, used for error correction.  The RS code is presented by RS(n,k) with m-bit symbols.  (n) is the number of encoded symbols and  (k) is the  number of original message. The redundancy of code is (n- k) and the number of errors which can be corrected by RS  code is; t=(n-k)/2. When the RS code is decoded, for  correcting t symbol errors, 2t parity symbols is generate \[3\].     A. Reed-Solomon Encoding  The RS(n,k) is a Reed-Solomon code with k  block and  1 2 − = m n   block  length  in  ) 2 ( m GF .  The  k   information symbols are presented by a polynomial as  1 1 1 0 ... ) ( − − + + + = k k x d x d d x d . The encoded data  

### PDF 第 2 页

where α is a primitive element in  ) 2 ( m GF .    B. The Decoding Process of RS Decoder  Consider r(x) is the received coded polynomial from the  channel. and  c(x) is the transmitted coded polynomial. If  the medium is noisy then the c(x) is noisy transmitted code:    ) ( ) ( ) ( x e x c x r ⊕ =   (2)    where the ⊕ is Galois Field add operator.     In order to find the error location and recover the original  message the following steps must be performed:    Step1: Syndrome polynomial Computation   The first step is the syndrome polynomial evaluation which  is the remainder of  ) ( /) ( x r x g . If this remainder is zero it  means that no errors has been occurred, otherwise the  

### PDF 第 2 页

polynomial.    Step2: The Key Equation Solving  The purpose of second step is computation of error locator  polynomial by solving the key equation which can be given  as:    t x x x x S 2 mod ) ( ) ( ) ( ω σ =   (3)    where  ) (x σ and  ) (x ω  are error-locator and error-value  polynomials respectively.   For this reason  t2  simultaneous equations must be  computed. To solve these simultaneous equations usually  two stages are done:   I. Error location polynomial is found. Two main  algorithms to find the error polynomial are, Euclid’s  algorithm and the Berlykamp-Massey Algorithm . In this  paper Eculid’s algorithm has been utilized.    II. The roots of error polynomial must be found. These  roots are the errors locators.   The most commonly used algorithm for finding the roots of  error polynomial is Chien search.     Step3: Error Valuation  The third step is the error value calculation. In this step the  syndrome and the error polynomial are used to evaluate  errors. The Forney algorithm is used for this calculation.    In figure 2 the block diagram  of proposed decoding is  shown.    III. HDL IMPLEMENTATION    By using the new methodologies to design digital circuits,  the designer can optimize the design time and design cost.  Recently one of the most important methods to design and  presentation the VLSI circuits is the HDL (Hardware  Description Language) technique. HDL method has  improved the efficiency and the reusability of  digital  circuit design. To implement  the circuits which have been  designed by HDL method the FPGA and the ASIC chips  are used. The designer by using the HDL method are  capable to use the hierarchical scheme such as top-down  and down-top schemes. To design the RS decoder the top- down scheme is utilized. In figure 3 the hierarchical model  of RS decoder is shown. In this scheme primarily the basic   components of decoder  such as syndrome component,  Euclid component, Chien component, Galois field  multiplier component and other components have designed   

### PDF 第 3 页

  In equation (4) if  K n >>  then the K S = . The major  reason for decreasing the speed up in pipeline method is the  dependency of stages. To develop the pipeline architecture  for Reed-Solomon decoder two schemes have been  considered:    A. Five –Stage pipeline scheme    In this scheme we consider five stages to develop the  pipeline Reed-Solomon decoder, these stages are:  S1:The Syndrome Computation Stage  This stage is proposed to compute the syndrome  polynomial  by computation the remainder of  ) ( /) ( x r x g .  S2: The Eculidean Algorithm  Stage  According the equation 3, this stage is employed to  find  the error locator polynomial,  ) (x σ .  S3: The Chien  Search Algorithm Stage  To calculate the location of errors, the roots of locator  polynomial, the Chien search algorithm stage is utilized.  S4: The Forney Algorithm Stage  This stage is used to evaluate the errors which have been  occurred.  S5: The Error Correction Stage    This stages corrects the occurred and evaluated errors.   The Reed-Solomon decoder has five different operations  and  in the five-stage pipeline scheme, five stages have  been considered to perform these operations. Therefore,  n=K=5  and according the equation (4) the speedup must  be 2.77.  Because of the dependencies between stages,  respectively S2 and S3,  the measured speedup is less than  2.77 and it is about 2.1. The loss percentage of speedup,  because of the dependencies is about %18.5. The sequential  scheme and the five-stage pipeline scheme of Reed- Solomon decoder have  been shown in figures 4 and 5.     B. Three –Stage pipeline scheme    Another pipeline scheme which has been considered to  develop the Reed-Solomon decoder is three-stage pipeline  scheme. In this scheme, some stages of  five-stage pipeline  scheme are combined with together to generate new stages.  This approach causes reduction of dependencies between  stages.  This scheme has follows stages:  S1:The Syndrome Computation Stage   This stages is as same as the syndrome computation stage  of  five-stage pipeline scheme.  S2: The Key Equation Solving Stage  In this stage the S2 and S3 of five-stage pipeline scheme  are utilized together in one stage to find the error location  polynomial and its roots. This stage reduces the  dependencies between S2 and S3 of five-stage pipeline  scheme.      

### PDF 第 4 页

  Fig. 6. The Three-Stage Scheme of Reed-Solomon Decoder    S3: Error Valuation  This stage combines the S4 and S4 of five-stage pipeline  scheme together to evaluate the errors.   This stage reduces the dependencies between S4 and S5 of  five-stage pipeline scheme.  As described, the Reed-Solomon decoder has five different  operations, and  in the three-stage pipeline scheme, three  stages have been considered to perform these operations.  Therefore, n=5 and K=3. By applying the equation (4) the  speedup must be 2.14.  The measured speedup is less than  2.14 and it is about 1.8. The loss percentage of speedup,  because of the dependencies is about %14. The three-stage  scheme of Reed-Solomon decoder has been shown in  figure 6.  V. RESULTS    In the developed structure of the RS decoder the triple  (n,k,m) parameters can be chosen by user according to the  proposed application. In table 1 some of these parameters  have been summarized and as an example the parameters  of  RS(32,28) decoder have been summarized in table 2.  There is a trade off between the error correction quality  and the amount of hardware which is employed.  In figures  7 and 8 the FPGA chip area of pipelined schemes and  

### PDF 第 4 页

sequential  vs. the symbol size (m) and error correction (t)  have been comprised.        Table 1:   The RS Parameters  m  n  k  t  R(k/n)  8  255  241  7  0.945  9  511  493  9  0.964  10  1023  1001  11  0.978  11  2047  2021  13  0.987  12  4095  4065  15  0.992      Table 2:   The RS(32,28) Parameters  Parameter  Value  ) (x g   8 4 2 1 x x x + + +   m   )\] 2 ( \[8 8 GF   n   32  k   28   t   4   k n R / =   143 .1   

### PDF 第 5 页

  Fig.7.  Pipeline and Sequential RS decoder area vs. Symbol Size (m)    

### PDF 第 5 页

  Fig.8. Pipeline and Sequential RS decoder area vs. Error Correction (t)    IX. CONCLUSION    Two basic factors which affect the QoS of the network are  loss ratio and the delay. To reduce the loss ratio the error  correction can be down and to reduce the delay the  pipeline processing architecture is proposed.  The RS  coding is one of the most powerful methods to correct  errors in a noisy medium. In this paper the HDL method  has been used to design the RS decoder and to decrease the  decoding time the pipeline method has been used. The  Exemplar Logic Leonardo V5.4 has been used to synthesis  the decoder  on  ALTERA EP20K200EQC208 chip.     REFERENCES    \[1\] C. Schuler., “A Quality of Service Concept   for Wireless  “ATM, IEEE TM’97 Workshop, Lisoba, Portugal, 1997.    \[2\]  S. Lin and D. J. Costello, Error Control   Coding:  Fundamentals and Applications, Englewood Cliffs, NJ,  Prentice Hall, 1993.  \[3\]  S. B. Wicker and V.K. Bhhargava, Reed-Solomon Codes  and Their Applications, New York, IEEE Press,1994.  \[4\] H. M. Shao, T.K. Truong, L.J. Deutsch, J. H. Yuen and I.S.  Reed, “A VLSI Design of a Pipeline Reed-Solomon     

### PDF 第 5 页

     Decoder”, IEEETrans. on Computers, Vol. C-37, No. 5, pp.  393-403, 1985.  \[5\]  H. M. Shao and I.S. Reed,” On The VLSI Design of a  Pipeline Reed-Solomon Decoder Using Systolic Arrays”,  IEEE Trans. on Computers, Vol. 37, No. 10, pp. 1273-1280,  1988.   \[6\]   S. Whitaker, J. Canaris and K. Cameron,” Reed Solomon  VLSI Codec for Advanced Television”, IEEE Transaction on  Circuits and systems for Video Technology, Vol. 1, pp. 230- 23,1991.  \[7\] W. Wilhelm,.”A New Scalable VLSI Architecture for Reed- Solomon Decoders”. IEEE Journal of Solid-State Circuits,  Vol.34, No.3, 1999.  \[8\] S. Kwon and H. Shin, ” An Area-Efficient VLSI Architecture  of a Reed-Solomon Decoder/Encoder for Digital VCRs”, IEEE  Trans. Computer Electronic, pp. 1019-1027, 1997.  \[9\]   S. Choomchuay and B. Arambepola, “Time domain  algorithms and architecture for Reed-Solomon decoding", IEE  Proc. I Communications, Speech and Vision, 140(3), pp. 189- 196, 1993.    \[10\]  J. Guo and C. Wang, "Systolic Array Implementation of  

### PDF 第 5 页

Euclid’s Algorithm for Inversion and Division in  ) 2 ( m GF ",  IEEE ISCAS, Vol. 2, pp. 481-484, 1996.      

