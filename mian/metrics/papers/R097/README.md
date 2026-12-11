# Design and implementation of high-speed Reed-Solomon decoder

[PDF](../../../references/RS/R097-0.pdf) · SHA-256 a7bf976a9f6d76b39a77d033e60d999c805d2843d859be917eb954dfb81ed4fd

共 1 个表格区域、3 行、11 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R097-P004-F01 · PDF 第 4 页 · Table 1

TABLE 1 Performance comparison of proposed RS decoder

[原表](R097-P004-F01.png) · 提取方式 pdf_text

| 行号 | others latency TABLE | \[5, 71, and 1 | our decoder has moderate area, as Performance comparison Total Latency Gates (clock | high throughput, smaller shown in Table 1. of proposed RS decoder Throughput cycles) (Mbitls) |
| --- | --- | --- | --- | --- |
| R097-P004-F01-R001 | Reference | 7 | 170,250 n(n+l), | n=255 83 |
| R097-P004-F01-R002 | Reference | 5 | 55,240 n+3t+42, | n=255,t=8 600 ( 0 . 2 5 ~ ) |
| R097-P004-F01-R003 | OUrS |  | 118,303 n+16, | n=204 800 (0.25~”) |

## 正文指标与公式原文

### PDF 第 1 页

YOU Yu-xin,  WANG Jin-xiang, LAI Feng-chang and YE Yi-zheng  Microelectronics Center, Harbin Institute of Technology  No. 92 Xi Da Zhi Jie, P.0.B 313, Harbin, 150001, P.R.China  youyx@263.net  

### PDF 第 1 页

modified Euclidean algorithm. A new multiplier and inversion for GF(2m) are  

### PDF 第 1 页

decoding latency but also hardware overheads of RS (204,188) decoder is  

### PDF 第 1 页

decoding rate.'The complexity of the proposed RS decoder is about 118,000 (  

### PDF 第 1 页

gates, and the decoding latency is only 220 clock cycles and has a throughput  

### PDF 第 1 页

communications and data storage application, due to its  remarkable capability for correcting both random and  burst errors. RS codes are also used in NASA and ESA  planetary exploration missions for the deep space  transmission \[l\].  In general, RS decoding procedure can be summarized  into four steps, as shown in \[2\]. The second step, called  solving the key equation, is the most critical step in the  four steps, which has three main methods to solve it  including Euclidean algorithm (EA), Berlekamp-Massey  algorithm (BMA) and Peterson's method. In the  Peterson's  method,  the  decoding complexity is  proportional to the square of the number of errors  corrected, while for BMA and EA, the decoding  complexity increases linearly with the error corrected  

### PDF 第 1 页

A RS (n, k) code can be defined as a code  polynomial c(x), of order n-1, which can be  represented by the information polynomial m(x), and a  code generator polynomial g(x) as follows.  

### PDF 第 1 页

primitive polynomial p(x), which is represented as p(x)  =x8 + x4 + x3 + x2 + 1 and i=120 is an offset term, made  g(x) with symmetrical coefficients.  The received vector may contain errors due to the  noise of the channel, which can be represented by the  sum of c(x) and the error polynomial e(x).  

### PDF 第 1 页

The decoding procedure of the RS code consists  mainly of the following four steps:  Step 1 : Syndrome calculation.  The syndrome components can be obtained by  evaluating r(x) at the root a i, as shown in expression  (4). If all the syndrome components are equal to zero,  the received vector is a code word, and otherwise,  errors have occurred in the received vector.  

### PDF 第 2 页

locator polynomial, and a:(x) is the error evaluator  polynomial. A MEA is developed in order to avoid  division computation in Euclidean algorithm.  Step 3: Finding the error locations  

### PDF 第 2 页

looking up values table or Chien search can be utilized.  Step 4 Computing error values and Error correction  

### PDF 第 2 页

polynomial 0 (x) and 0 '(x), the derivative of 0 (x), at  error position by Fomey algorithm.  

### PDF 第 2 页

power consumption, we implemented RS (204,188)  decoder on composite field. Composite field GF((2n)m)  

### PDF 第 2 页

This allows a more efficient implementation of finite  field multiplication and inversion than on GF(28), since  

### PDF 第 2 页

needed at the input and another transform from  composite field to GF(2'). By transferring every byte  

### PDF 第 2 页

t(y)= y4 +y +I, while the structure of the decoder is not  changed. The multiplier on composite field can be  achieved with 48 NAND and 62 XOR gates, so we can  

### PDF 第 2 页

When we find the roots of 0 (x), using the 256 X 8  ROM to store the inverse of these roots will be area  

### PDF 第 2 页

and timing wasted, which need about 5 14 gates at least,  

### PDF 第 2 页

implemented an inversion on composite field, which  shows only about 400 gates are needed. Therefore,  about 22% hardware can be saved.  

### PDF 第 3 页

where a,,, b,l are the leading coefficients of R,.l(x) and  Ql-l(x), respectively. The algorithm stops when deg(R,(x))  (t, and then (J (x) = A  l(x), and 0 (x) = Rl(x).  Another advantage we can benefit fiom the new  initialization, is that degree comparison circuits can be  omitted. For each iteration, the degree of the calculated  

### PDF 第 3 页

need at least (20' (t-8) clock cycles, while the  

### PDF 第 3 页

calculation of syndrome only need 204 cycles, so it is  difficult to design the whole decoder into pipeline. A  full parallel implementation of MEA has only a latency  

### PDF 第 3 页

of 2t-1 cycles with a throughput rate of one set  polynomial per cycle, as shown in Fig. 4.  According to the initial conditions, we note that  when the degree of R(x) subtracts one, the degree of  

### PDF 第 3 页

A (x) adds one, therefore, the redundant register of R(x)  and Q(x) can be reused by (x) and P (x). Only 4t+6  

### PDF 第 3 页

symbol registers and 4t+6 field multipliers are needed  for polynomial calculation, which are greatly less than  reference \[6\] with 6t +4 registers and 6t+2 multipliers,  respectively, i.e., about 30% hardware can be saved.  

### PDF 第 3 页

After obtained the error locator polynomial 0 (x) and  error evaluator polynomialQ(x) from MEA, we can  find roots of U (x) by evaluating it at all field elements  in GF(2*), which is known as Chien search. According  to the Forney algorithm, the error values at each error  

### PDF 第 4 页

and the odd powers remain the same. Therefore, by  rewriting CJ (x) as the sum of the even terms and the odd  terms, the calculation of0 ‘(x) will be omitted. Fig. 5  

### PDF 第 4 页

Since the inverse of 0 ‘(x) is needed in the computation  of the true error value and it is time-wasted in critical path  

### PDF 第 4 页

stored. Fig. 6 shows the block diagram of the error value  generation and error correction.  

### PDF 第 4 页

1’1  Fig. 6. Fomey algorithm and error correction.  

### PDF 第 4 页

In this paper, we proposed a new architecture of RS  (204,188) decoder using modified Euclidean algorithm  with the new initial conditions. To get high throughput,  

### PDF 第 4 页

0 . 2 5 ~   process. It can work up to 100 MHz, and its  total gate count except the FIFO is about 118,303 (2  input NAND is counted as a gate). Comparing with  

### PDF 第 4 页

others \[5, 71, our decoder has high throughput, smaller  latency and moderate area, as shown in Table 1.  

### PDF 第 4 页

\[l\] Howard M. Shao, et al., “A VLSI design of a  pipeline  Reed-Solomon  decoder”,  IEEE  Transactions on Computers, vol. C-34, no. 5, pp.  393-403, May 1985.  \[2\] Po Tong, “A 4 0 - m ~  encoder-decoder chip  generated by a Reed-Solomon code compiler”,  IEEE  1990  Custom  Integrated  Circuits  Conference, Boston, pp. 13.5.1-13.5.4, May 1990.  Christof Paar, “A New Architecture for a Parallel  Finite field Multiplier with Low Complexity  Based on Composite Fields”, IEEE Trans. On  Computers, vol. 45, no. 7, pp. 856-861, July 1996.  \[4\]  J.H.Jeng, J.M.Kuo and T.K.Truong, “A high  efficient multiplier for RS decoder,” Intemational  Symposium on 1999 VLSI Technology, Systems  and Applications, Taiwan, pp. 1 16-1 18, June 1999.  

