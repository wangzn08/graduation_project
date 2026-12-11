# A Hardware-Software Codesign Case Study: The SHA3-512 algorithm Implementation on the LEON3 Processor

[PDF](../../../references/HASH/R017-2020.pdf) · SHA-256 2aca710ddcda957aa56cd36b87c9867d183c1be8c5300971160564dad9c35259

共 3 个表格区域、20 行、62 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R017-P002-F01 · PDF 第 2 页 · Table I

TABLE I. The RC(i) constant values

[原表](R017-P002-F01.png) · 提取方式 pdf_text

| 行号 | , 59B) :) | 9B:) (9B: | 0 * ) |
| --- | --- | --- | --- |
| R017-P002-F01-R001 | 7 9 : | % |  |
| R017-P002-F01-R002 | B 0 | , 7 + 9 :)6. | * 6F |
| R017-P002-F01-R003 | 7+B) . * | 9E:, 7 | + . % 0 |
| R017-P002-F01-R004 | 5 ! , 7 | + . % 0 |  |
| R017-P002-F01-R005 | 7 91: F 1B111111111111111 | 7 | 9 : F 1B11111111H111H1H5 |
| R017-P002-F01-R006 | 7 9 : F 1B111111111111H1H | 7 | 9 : F 1BH1111111111111H5 |
| R017-P002-F01-R007 | 7 9 : F 1BH11111111111H1H | 7 | 9 ?: F 1BH11111111111H1H2 |
| R017-P002-F01-R008 | 7 9 : F | 1BH1111111H111H111 7 | 9 : F1BH11111111111H11 |
| R017-P002-F01-R009 | 7 9?: F | 1B111111111111H1H5 7 | 9 Q: F 1BH11111111111H1H5 |
| R017-P002-F01-R010 | 7 9 : F 1B11111111H111111 | 7 | 9 E: F 1BH1111111111111H1 |
| R017-P002-F01-R011 | 7 9Q: F 1BH1111111H111H1H | 7 | 9 H: F 1B111111111111H11 |
| R017-P002-F01-R012 | 7 9E: F 1BH11111111111H1H | 7 | 9 2: F BH1111111H111111 |
| R017-P002-F01-R013 | 7 9H: F 1B11111111111111H | 7 | 9 1: F 1BH1111111H111H1H |
| R017-P002-F01-R014 | 7 92: F | 1B11111111111111HH 7 | 9 : F 1BH11111111111H1H1 |
| R017-P002-F01-R015 | 7 9 1: F | 1B111111111111H1H 7 | 9 : F 1B11111111H111111 |
| R017-P002-F01-R016 | 7 9 : F | 1B1111111H1111111 7 | 9 : F 1BH111111H1111H11H |

## R017-P003-F01 · PDF 第 3 页 · Table II

TABLE II. The padded mes sage hexadecimal form

[原表](R017-P003-F01.png) · 提取方式 pdf_text

| 行号 | <V <V & * 1BH1, = % ) | & GG1B1QGG1B11,,, * * % 1B1Q | % * < | GG1BH1 1B11 & |
| --- | --- | --- | --- | --- |
| R017-P003-F01-R001 | & S# S $S 1 1, |  | % | % |
| R017-P003-F01-R002 | W& S# S $S 1 | 1W < 0 | ? | Q E Q |
| R017-P003-F01-R003 | Q ? Q E E Q ? | ? ?2 1 | 1 | 1 |

## R017-P005-F01 · PDF 第 5 页 · Table III

TABLE III. The SHA3 巧 12 lmplementation Performance Analysis

[原表](R017-P005-F01.png) · 提取方式 pdf_text

| 行号 | = ,Q, | B % | , / " % % ; 0 | ; % * % " ; ) % ; B % , " ) % " ; 0 |
| --- | --- | --- | --- | --- |
| R017-P005-F01-R001 | % ) > | % + 5 | 3 .) % * | 0 % ; , |

## 正文指标与公式原文

### PDF 第 1 页

For SignaI and lmage Processi ng ATSIP' 2020

### PDF 第 1 页

respectively, t0 higher c and r values During the

### PDF 第 1 页

Processor. The SHA3 ． 512 is programmed and optimized using

### PDF 第 1 页

standards by the US National lnstitute 0f Science and ，

### PDF 第 1 页

value 卩 \] ln previous years, SHA- 1 and SHA-2 are the most

### PDF 第 1 页

finalized in August 20 巧 and the KECCAK is the new

### PDF 第 1 页

4 巧 \] and ASIC libraries ln th1S paper we consider the

### PDF 第 1 页

GRMON3 to dawnload, execute and debug the considered

### PDF 第 2 页

while RC \[i\] presents the round constant 0f the round i and

### PDF 第 2 页

C\[x\] = S\[x, 0 \] S \[x 1\]GS\[x, 2 \] S\[x 3\]GS\[x, 4 \] x \[ 0 4 \] the and values word S

### PDF 第 2 页

S\[x, y\] = B\[x, y\] +((NOTB \[x + 1 (\]) AND B \[x 十 2 y\]) y) in

### PDF 第 2 页

length as w e 卩 2 8 16 32 64 } and (b 一 25w 〗

### PDF 第 2 页

For the SHA3 巧 12， w is equal t0 64 and b is equal to 1600

### PDF 第 2 页

absorbed, the round 0 steps and the final hash value) 0f the

### PDF 第 2 页

Fig.1 The ROUND 0 steps and Hash value for message mput = Mouna Noura ATSIP 2020

### PDF 第 3 页

During the absorbing phase, the first r bits Of the initialized with IOW complexity and IOW power consumption. The leon3

### PDF 第 3 页

The bit rate r is the sha3 巧 12 block size and equals to 576

### PDF 第 3 页

original message Msg with 0x06 followed by q 0x00 and

### PDF 第 3 页

message length equals 176 bits and m equals tO 22

### PDF 第 3 页

Therefore, q 一 50 > 2 and after padding, the 576-bits

### PDF 第 3 页

t001 and loaded onto the xc 5v 0t xilinx FPGA a

### PDF 第 3 页

environment and a GRLIB IP library. The LEON3 template

### PDF 第 3 页

design \[ 9 \] is highly configurable and suitable for system-on-

### PDF 第 3 页

compilation and can also be used t0 compile the eCos

### PDF 第 4 页

LEON3 can be 0f various types such as JTAG, ethernet and

### PDF 第 4 页

communication with the LEON3 processor and the SHA3 ．

### PDF 第 4 页

512 code loading and execution are, respectively, given

### PDF 第 4 页

Figure.5 and Figure.6.

### PDF 第 4 页

Read/write access tO all system registers and memory 卩 I\]. Single ． port DDR2 controller Cobham GaisIer

### PDF 第 5 页

4eeeF3S0 data 2 7k8 / number Of cycles and instructions, the overall CPI (Cycles

### PDF 第 5 页

lmage C: /cygwin64/opt/grmon-eva1-64-3 ． 2 3 、 2 、 ／ nd0 / bin64 / sha3 ． 512 ． ． 10a （ 0f Per and the Cache hit ％ The

### PDF 第 5 页

北 f5 bl 〔 1 de ba 54 5f more time and than optimized one. The -OO

### PDF 第 5 页

reduce the code size and the execution tlme. The ． 02

### PDF 第 5 页

Fig 6 The sha3 巧 12 loadmg and executlon

### PDF 第 5 页

used tO optimlze the code for maximum performance and trme and performance 0f the generated code. The -Os

### PDF 第 5 页

CPU performance （ @ 50 ． 0 MHz) 27 ． 21 MOPS 26 ． 41 MOPS 26 ． 53 MOPS 26 ． 59 MOPS

### PDF 第 5 页

Throughput (Mbit/s) L40 1 39 1 27 1 27

### PDF 第 5 页

cryptography such digital signatures and and Computers Vol. 25 No. 4 2016

### PDF 第 5 页

authentication code. This hardware 5 E. HomsirikamoI, M. Rogawsk1 and K. Gaj Comparing

### PDF 第 5 页

6 S. Bayat-sarmad1 M. Mozaffar1-Kermam and A. Reyhan1

### PDF 第 5 页

Computer-A1ded Design Of lntegrated Circuits and Systems,

### PDF 第 5 页

， C Paar Pelzl SHA-3 and The Hash Function

### PDF 第 5 页

and lnformatics VoI.14 2 2018 145 & ，

### PDF 第 5 页

3 K. Latif, M. Muzaffar Rao A. Aziz and A. Mahboob

### PDF 第 5 页

9 J.Gaisler and M.Isomak. LEON3 GR-XC3S- 巧 00 template

