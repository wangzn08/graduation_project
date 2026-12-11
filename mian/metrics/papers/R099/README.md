# A high speed Reed-Solomon decoder

[PDF](../../../references/RS/R099-0.pdf) · SHA-256 28475d10c4350219fffc2524e692c22a7a747fbbf1754152ed134569508d82cb

共 3 个表格区域、21 行、2 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R099-P004-F01 · PDF 第 4 页 · Table 1

Table 1 Data flow of three stage pipeline

[原表](R099-P004-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R099-P004-F01-R001 | Table 1. shows the data flow of three stage |
| R099-P004-F01-R002 | pipeline. |
| R099-P004-F01-R003 | Table 1 Data flow of three stage pipeline |
| R099-P004-F01-R004 | I cvcle I i I i + ~ I i + ~ I |
| R099-P004-F01-R005 | D. Four stage pipeline |

## R099-P004-F03 · PDF 第 4 页 · Table 3

Table 3 Comparison of other methods

[原表](R099-P004-F03.png) · 提取方式 pdf_text

| 行号 | 列1 | Table 1. shows the data flow of three stage pipeline. | error estimation stage. The block diagram of the four stage pipeline process is shown in Fig. 6. Table 2. shows the data flow of four stage pipeline |
| --- | --- | --- | --- |
| R099-P004-F03-R001 |  | Table 1 Data flow of three stage pipeline | and the maximum computation step is 70 steps in |

## R099-P004-F02 · PDF 第 4 页 · Table 2

Table 2 Data flow of the four stage pipeline

[原表](R099-P004-F02.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R099-P004-F02-R001 | D. Four stage pipeline |
| R099-P004-F02-R002 | To implement the error estimation stage, the |
| R099-P004-F02-R003 | microprogrammed design is requried because the |
| R099-P004-F02-R004 | systolic array design is fast but not flexible.\[21\[61 |
| R099-P004-F02-R005 | The decoding Algorithm is according to the error |
| R099-P004-F02-R006 | condition so as to decrease the probability of faulty |
| R099-P004-F02-R007 | correction and detection. To achieve it, flexility of |
| R099-P004-F02-R008 | the decoding circuit is required. |
| R099-P004-F02-R009 | Table 2 Data flow of the four stage pipeline |
| R099-P004-F02-R010 | received i + 1st i+2nd i+3rd |
| R099-P004-F02-R011 | erasure 1 itl |
| R099-P004-F02-R012 | locator |
| R099-P004-F02-R013 | mlynomid |
| R099-P004-F02-R014 | :eneration |
| R099-P004-F02-R015 | moly no mid |

## 正文指标与公式原文

### PDF 第 1 页

The Reed Solomon Code(RS Code) has been  widely employed in digital audiolvidio equipment such  as CD, DAT, and Professional video recorders owing  to its excellent capability for correcting burst errors  and relatively easy implementation  We proposed an architecture of an error correction  circuit suitable for high-rate data decoding of the  Reed-Solomon W e .   The circuit has encoder and decoder functions by 2  symbol random error correction as well as 4 symbol  erasure correction  And  23MByteis rate of  data  decodina is sufficient for compressed vidio signals of  high-definition as well as those Of stand-definition TVS  

### PDF 第 1 页

The asynchronous transfer mode (ATM) is the  internationally accepted transfer mode BISDN.  An ATM-type  network will experience three  types of errors ; bit errors corrupting the data  portion of a cell, switching errors due to undetected  corruption of the cell header,and cell losses due to  congestion.  Losses due to congestion are expected to be far  more common than the other two types of errors.  For the error correction method in ALL type 1,  

### PDF 第 1 页

the  Reed-Solomon  (128,124)  code  with  interleaving (17.8 columns x 47 rows) was proposed  by ITU-T(CCITT 1.363)\[31. For constant bit rate  video services, this method is able to comect up to  2 errored symbols(0ctets) or 4 erasures in the  blocks of 128 octets. An erasure is an erroneous  octet whose location in the block is known.  Error correction theory is widely used  for  pmtection of data in digital communication, HDTV,  satellite communication , magnetic recordings and  optical recordings.  Among  the  variety  of  error  correction  codes(ECCs), Reed-Solomon ECCs have a lot of  applications now a days. A genenal RS code is  represented by (n, k, t)Ul, where  

### PDF 第 1 页

t 5 e + E/2  , where e is the number of random error and E  is the number emsures.  

### PDF 第 2 页

encoding algorithm is described in section 2.  Section 3 describes genenal decoding algorithm and  concept of this algorithm. In section 4, we present  the proposed method and its design. Finally  conclusion is provided.  

### PDF 第 2 页

g(x) = (x+n")(x+n'"+L)  (x+(Yjo+2'-l )  ,where io is o&et term and  t is error correcting apbility  

### PDF 第 2 页

d x )  = x*+x7+x2+X+l  ,where d x )  is a element over GF (2')  and prime .mlynomial  

### PDF 第 2 页

The RS code can be defined as a codeword  polynomial c(x) of order n-1,  an infomtion  polynomial d(x) of  order  k-1,  a  generator  polynomial g(x) of order n-k and xzr for addition of  the parity check symbols. In g(x), we set j o  = 120.  

### PDF 第 2 页

for j=0,1,2,3 and io=120  

### PDF 第 2 页

As !shown in Fig3, the calculation of the  syndromles is performed by the register feedback  circuit using Honor's rule. When there are no  errors, all syndromes equal zero, but when one or  more error exists, error locators and values are  convoluted in syndromes.  In the case of erasures, the roots of erasure  polynomial A(x) indicate the error positions.  We used modified syndrome polynomial T(x) for  erasure correction which includes encoding as well  as error correction. T(x) can be obtained with  initial value S(x) and is given as ;  

### PDF 第 3 页

evaluator polynomid  L2(x) and  locator  *"divided by dx) =x8+xT+x2+x+1 circuit"  polynomial  value  ,(  t ) at error  c. initialize the register with  = 00101100  

### PDF 第 3 页

b. Generate Qm and  QZ4  The error magnitude was calculated with error  

### PDF 第 3 页

Small.  Thus the pipeline method is required and then  delay is very imwrtant problem. To implement the  error estimation stage, a systolic array designL21 is  usually adopted. And to implement the syndrome  and erasure locator generation stage, as shown in  Fig.3 and Fig. 7, the systolic array and parallel  design is required. The systolic m a y  design  consists of many units operating in parallel that  are linked hard to do the computations on the  polynomials easily. A block diagram of the three  stage pipeline process is shown in FQ. 5 and  

### PDF 第 4 页

D. Four stage pipeline  To implement the error estimation stage, the  microprogrammed design is requried because the  systolic array design is fast but not flexible.\[21\[61  The decoding Algorithm is according to the error  condition so as to decrease the probability of faulty  correction and detection. To achieve it, flexility of  the decoding circuit is required.  

### PDF 第 4 页

error estimation stage. The block diagram of the  four stage pipeline process is shown in Fig. 6.  Table 2. shows the data flow of four stage pipeline  and the maximum computation step is 70 steps in  the second stage. Table 3. show the comparison of  other methods.  

### PDF 第 4 页

We have developed an error correction circuit in  RS dezdn: suitable for high rate data decoding  and propose the three stage pipeline, four stage  pipeline stnicture using in 3-step superscalar(Fig.g),  parallel pmcessing of  the syndrome(Fip.7) and  erasure locator and m r  correction stages.  The correction capability is 2 symbol random  error corrections as well as 4 symbol easure  corrections and the VO data rate using in this two  

### PDF 第 4 页

methods is 23 Mbps  

### PDF 第 4 页

In the microprogrammed design\[61, the decoding  algorithm is controlled by programs that stored in  ROM. To achieve both flexibility and a high  correction speed, we adopted a new design that  combines a  four stage pipeline, each parallel  processing of the syndrome and erasure locator  generation e b e  and the error correction stage, and  a superscalar processor of a Galois Field in the  

### PDF 第 4 页

111 Sterlins R. Whitalter, John A. Canaris, and Kelly B.  Cameron, “Rea-Solomon VLSI Ccdec for advanced  television,” IEEE Trans. Cicuits and Systems for  video tech., vol.l,No.ZJune,l991  

### PDF 第 5 页

1279, Oct.1988  ITU-T(CC1TT Draft Fkcommendation 1.363) BISDN  Adaptation Layer Specification.  IS. HSU, T.K. Truong, L.J. Deutsch, IS. Reed, “A  comparision of  VLSI architecture of fdte field  multipliers using dual, normal, standard bases,” BEE  Trans. Chmput., vo1.37..pp735-751, June 1988.  Yongho Park, SanSjin Park, ’?i& Solomon VLSI  Cods for HDTV”, Ask Center Goldstar central  Research Lab.,1994  Tetsuo Iwaki, Yoshihisa Tanaka, Eii Tamada, Tohru  Okuda and Taizoh Sasada,’’fwchikcture of a Hgh  Speed  Reed-Solomon  Decoder‘‘,  IEEE  Trans.  Comsumer Electronics, Jan. 14, 1994  

### PDF 第 6 页

Fig. 4 : Error Locator and Evaluator Polynomial Generation  

