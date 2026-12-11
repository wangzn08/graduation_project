# A New Embedded Chien Search Block for Reed- Solomon (RS) Codes based on Factorization of Error Locator Polynomial

[PDF](../../../references/RS/R163-2020.pdf) · SHA-256 a1c876793bd330949699a30b965b25fbbcff9db5ca819cbd284909b8860907cb

共 1 个表格区域、6 行、36 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R163-P004-T01 · PDF 第 4 页 · Table I

TABLE I.

[原表](R163-P004-T01.png) · 提取方式 pdf_text

| 行号 | 列1 | TABLE I. RATE OF Error locator Polynomial degree | THE DIFFERENT FACTORIZATION basic design Nb | COMPARISON LOCATOR METHOD Modified design | OF THE BER POLYNOMIALS FOR THE MODIFIED Number of minimized logic gates Nm | VALUES AND BASED THE DESIGN Minimization rate % | MINIMIZATION ADOPTED BER 10-5 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R163-P004-T01-R001 |  | 2 | 11 | 7 | 4 | 36,36 | 6,3 |
| R163-P004-T01-R002 |  | 3 | 15 | 9 | 6 | 40 | 6 |
| R163-P004-T01-R003 |  | 4 | 19 | 11 | 8 | 42 | 5,8 |
| R163-P004-T01-R004 |  | 5 | 23 | 13 | 10 | 43,5 | 5,6 |
| R163-P004-T01-R005 |  | 6 | 27 | 15 | 12 | 44,4 | 5,56 |
| R163-P004-T01-R006 |  | 7 | 31 | 17 | 14 | 45 | 5,5 |

## 正文指标与公式原文

### PDF 第 1 页

1Laboratory of Industrial Engineering, Information  Processing and Logistic, Faculty of science Aïn Chock,  Hassan II University, Morocco  *wahbi_azeddine@yahoo.fr  

### PDF 第 1 页

Abdelkader Hadjoudja2, Bahloul bensassi1 and Laamari  Hlou2  

### PDF 第 1 页

2Laboratory of Electrical, Engineering and Energy System,  Faculty of Science, Ibn Tofail University, kenitra, Morocco 

### PDF 第 1 页

Abstract—Coding corrector of errors is one of the most vital  and emerged system in telecommunication field.   In this paper, we propose an efficient new embedded Chien  Search block for RS decoder. However, it adopts a factorization  of error locator polynomial. The proposed design is developed by  using hardware description language (HDL), after that,  simulated and verified Quartus development software.  To test the performances of the new developed design,  minimization rate (Number of minimized logic gates) and BER  criteria were used.  Simulation results show the effectiveness of the proposed  design than the basic. First, because it minimizes the number of  logic gates and hardware resources. Therefore, a reduction of the  power consumption with a minimization’s rate that can attain  approximately 40 % compared to the basic algorithm. Further,  because it reaches a lower bit error rate.  Keywords—Embedded Chien Search Block, Error Locator  Polynomial, Hardware Description Language VHDL, RS Codes,  Chien search algorithm.  

### PDF 第 1 页

 We talk about the Reed-Solomon codes (RS) that are used  to detect and correct errors introduced by the transmission  channel. They are also widely used in storage devices (CD and  DVD), digital video broadcasting terrestrial (DVB-T) and  digital video broadcasting satellite (DVB-S) \[5\].  

### PDF 第 1 页

 An RS (n, k) is a code word constituted of a large number  of symbols where n is the total number of the symbols k is the  number of the symbols in the transmitted message as shown in  Fig.1. Each RS code word can detect 2t and correct a  maximum of t = (n-k/2) errors in the received message \[6\].  

### PDF 第 1 页

  Fig. 1. RS code word structure   The paper is structured as follows: In Section II, the RS  codes is reviewed. Section III presents the new embedded  chien search algorithm. In section IV, we develop and  simulate the new design by using hardware description  language (HDL) and Quartus development software, also, we  evaluate the performance analysis between the modified and  basic circuits of Chien Search Block. Section V provides  conclusion.  

### PDF 第 1 页

codes and can be denoted as RS (n, k) as shown in Fig. 1,  

### PDF 第 1 页

message and 2t represent the number of parity symbols, that  

### PDF 第 3 页

C. Proposed Algorithm for New  Embedded Chien Search  Block  The main idea of the adopted method is to apply a specific  factorization of the error locator polynomial in order to satisfy  the condition xn with n = 2 must be respected by using this  adopted factorization. Also, it is an advantage that we can  develop a new design of the Embedded Chien Search Block,  benefiting the minimized number of the hardware resources in  term logic gates. However, the complexity is significantly  decreased over to the reference or basic and others algorithms  \[10\] \[11\]. For a RS (255, 239) code, the proposed polynomial  is mathematically represented as follows.  

### PDF 第 3 页

A. Simulation Results  At simulation level, A Quartus development software and  Hardware Description Language (HDL) are used for  developing the new block of chien search for RS decoder as  shown in Fig.4.  

### PDF 第 3 页

( ) 7 6 5 4 3 2 1 7 6 5 4 3 2 1 0                    9 a x a x a x a x a x a x a x a + + + + + + +       There are two possibilities, both binary and decimal  representation, which are widely used. In binary system, the  number can be represented using the following range  00000000 to 11111111, but in decimal representation, the  number can be represented within the range:  0 to 255.  However, the filed generator polynomial is defined as follows:   

### PDF 第 3 页

to detect and correct errors, in this case, 16 errors detected and  

### PDF 第 3 页

The basic and the modified circuits as shown respectively  in Figure 2 and figure 4 have been designed and simulated  using Quartus II development software. The algorithm based  on a new Chien Search Block has been developed, then  applied to the proposed RS codes. The obtained simulation  results from the proposed method will be discussed in this  section.  

### PDF 第 4 页

also plotted in Fig. 9 and Fig.10 respectively.  

### PDF 第 5 页

of the new proposed algorithm as shown in Fig. 8, but we can  say the decreased number of hardware resources. The adopted  factorization method offers a very important decreasing   of  the power consumption with a percentage which can reach  approximately 40 % compared to the basic algorithm \[12\]\[13\]  \[14\]. Also, it offers better BER values.  

### PDF 第 5 页

REFERENCES         \[1\] Rao, K. Deergha, “Channel Coding Techniques for Wireless  Communications”, Springer Nature Singapore Pte Ltd. 2018.  \[2\] K. Deergha Rao, “Channel Coding Techniques for Wireless  Communications”, Kindle Edition, Springer India 2015.  \[3\] Haesik Kim, “Wireless Communications Systems Design, 1st Edition,  John Wiley and Sons Ltd, October 12, 2015.  \[4\] John G. Proakis and Masoud Salehi, “digital Communications”, 5th  Edition, McGraw-Hill Education, 1 November 2007.  \[5\] Shiqiu Liu and Frédérique Oggier, “An Overview of Coding for  Distributed Storage Systems”, Springer International Publishing 2018.   \[6\] Aqib Al Azad and Md Imam Shahed, “A Compact and Fast FPGA  Based Implementation of Encoding and Decoding Algorithm Using  Reed Solomon Codes”, International Journal of Future Computer and  Communication, Vol. 3, No. 1, pp.  31–35, February 2014.  \[7\] Asif Muhammad and Shah, Tariq, “ BCH Codes with computational  approach and its applications in image encryption”, Journal of Intelligent &  Fuzzy Systems, vol. 37, No. 3, pp. 3925-3939, 2019  \[8\] Martin Tomlinson et al., “Error-Correction Coding and Decoding:  Bounds, Codes, Decoders, Analysis and Applications”, 1St Edition. Kindle  Edition, 2017.  \[9\] V. Tilavat, Y. Shukla, “Simplification of procedure for decoding Reed- Solomon codes using various algorithms: An introductory Survey”,  International Journal of Engineering Development and Research, Vol. 2,  No. 1, pp. 279-283, 2014.  \[10\] R. Huynh, G. Ning and Y. Huazhung, “A Low Power Error detection in  the syndrome calculator Block for Reed-Solomon codes RS: (208,188)”,  Tsinghua Science and Technologie, Vol. 14, No. 4, pp. 474-477, 2009.  \[11\] A. L. H. Trautmann and M. kuijper, “A Module Minimization Approach  to Gabidulin Decoding Via Interpolation”, Journal of Algebra  Combinatorics Discrete Structures and Applications, vol. 5, No. 1, pp. 29– 43, 2018.  \[12\] Sanjana P. Choudhari et al., Reed solomon code for WiMAX network,  International Conference on Communication and Signal Processing  (ICCSP), 2017, pp.  176-179.    \[13\]  Wonshik Na, Jae-Yeon Choi, “Performance Analysis of (255, 239)  Reed Solomon Code for Efficient Knowledge-based Systems in Ubiquitous  

### PDF 第 5 页

Environment”, International Journal of Innovative Technology and  Exploring Engineering (IJITEE), Vol. 8, No. 8S2, pp. 922 -925, 2019.  \[14\] Anas EL HABTI, Azeddine WAHBI, Rachid EL GOURI, Laamari  HLOU, “Energy Efficient of Error Detection in the Chien Search Block for  Reed-Solomon Codes with Hardware Implementation on FPGA Card”, 4th  Mediterranean Congress of Telecommunications (CMT’14), Mohammedia,  Morocco, 22-24 Mai 2014.    

