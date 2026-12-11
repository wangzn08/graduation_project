# Reed-Solomon Decoder Architecture Using Bit-Parallel Systolic Multiplier

[PDF](../../../references/RS/R134-2011.pdf) · SHA-256 a0c33f981da43d227ef85af6f7473f55d97c28d523786d3cacc11a93c87d28ea

共 4 个表格区域、22 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R134-P002-F01 · PDF 第 2 页 · Table 1

Table 1. I/P & O/P of Syndrome calculation for α0

[原表](R134-P002-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R134-P002-F01-R001 | Fig. 2(b). Output Waveform of Syndrome |
| R134-P002-F01-R002 | Calculation |
| R134-P002-F01-R003 | 1. I/P & O/P of Syndrome calculation for α0 |

## R134-P004-F01 · PDF 第 4 页 · Table 2

Table 2. I/P & O/P of key solving equation

[原表](R134-P004-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R134-P004-F01-R001 | Fig. 4(a). Processing unit of solving key |
| R134-P004-F01-R002 | Table 2. I/P & O/P of key solving equation |

## R134-P004-F02 · PDF 第 4 页 · Table 3

Table 3. I/P & O/P of Error correction

[原表](R134-P004-F02.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R134-P004-F02-R001 | σ α − k = |
| R134-P004-F02-R002 | of errors by check if ( ) 0 , |
| R134-P004-F02-R003 | Chien’s search. Chien’s search evaluates |
| R134-P004-F02-R004 | = 0 ,1, ..., ( n − 1) (5) |
| R134-P004-F02-R005 | the error values. |
| R134-P004-F02-R006 | ; ω(α -k) = W0k + W1k + . . . + W(t-1)k (6) |
| R134-P004-F02-R007 | Table 3. I/P & O/P of Error correction |

## R134-P005-F01 · PDF 第 5 页 · Table 4

Table 4. Summery of utilization for various architecture

[原表](R134-P005-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R134-P005-F01-R001 | 5 Conclusion |
| R134-P005-F01-R002 | In this paper, we have design a scalable Reed-Solomon decoding processor based on |
| R134-P005-F01-R003 | Bit-parallel systolic multiplier using all one polynomial for GF (2 m). 4 bit Multiplier |
| R134-P005-F01-R004 | designed has a high throughput due to the low propagation delay in each cell. |
| R134-P005-F01-R005 | Moreover, the latency of the AOP-based multiplier is only m + 1 clock cycles to |
| R134-P005-F01-R006 | compute a multiplication in GF(2 m). Also RS decoder architecture has very good |
| R134-P005-F01-R007 | flexibility performing different data throughput rate from very low to very high, with |
| R134-P005-F01-R008 | acceptable power consumption on data path control. Table 4 shows the utilization of |
| R134-P005-F01-R009 | three blocks of the RS Decoder. |
| R134-P005-F01-R010 | Table 4. Summery of utilization for various architecture |

## 正文指标与公式原文

### PDF 第 1 页

V.V. Das and N. Thankachan (Eds.): CIIT 2011, CCIS 250, pp. 122–126, 2011.  © Springer-Verlag Berlin Heidelberg 2011  

### PDF 第 1 页

Suvarna K. Gosavi1, U.S. Ghodeswar1, and G.G. Sarate2  

### PDF 第 1 页

Reed-Solomon codec is a widely used Forward Error Correcting (FEC) technique. RS  decoder can be implemented with a Bit-Parallel Systolic Multiplier using All-One  Polynomial (AOP).  Basic block diagram of RS decoder is shown in Fig.1. The three  operations are syndrome calculation, key equation solving, and error correction.   

### PDF 第 2 页

Where t is the error correcting capability, t = 4 and  i= 0,1,2,……..,7.  Also 2t = n-k.  Then, the coefficients of syndrome polynomial can be calculated by,  

### PDF 第 2 页

Where n is the code length and α 0 , α 1 ,…..,  α 2t-I  are the roots of the generation  polynomial in encoding. Here, t = 4, n = 15 & k = 7.  

### PDF 第 2 页

identical cells, each consist of one 2-input AND gate, one 2-input XOR gate and three  1-bit latches. A polynomial of the form P(x) = p0 + p1x + p2x 2 + … + pm-1  x m-1 over  

### PDF 第 3 页

124  S.K. Gosavi, U.S. Ghodeswar, and G.G. Sarate  

### PDF 第 3 页

GF(2 m) is called an all one polynomial (AOP) of degree m, if pi = 1 for i = 0, 1, 2, …,  m.  For example, m = 4 i.e.  GF(2 4) the representation is A = 1 + α + α 2 + α 3  For  Multiplication, Let α be a root of the irreducible AOP of degree m over GF(2).   Suppose that A = A0 + A1α + A2α 2 + … + Am-1α m-1  and  B = B0 + B1α + B2α 2 +…+ Bm- 

### PDF 第 3 页

Let    and + denote the operations of a multiplication and addition over GF(2 4)  respectively. The product of the multiplication of A and B over GF(2 m) can also be  obtained from the following steps.  

### PDF 第 5 页

126  S.K. Gosavi, U.S. Ghodeswar, and G.G. Sarate  

### PDF 第 5 页

In this paper, we have design a scalable Reed-Solomon decoding processor based on  Bit-parallel systolic multiplier using all one polynomial for GF (2 m). 4 bit Multiplier  designed has a high throughput due to the low propagation delay in each cell.  Moreover, the latency of the AOP-based multiplier is only m + 1 clock cycles to  compute a multiplication in GF(2 m). Also RS decoder architecture has very good  flexibility performing different data throughput rate from very low to very high, with  acceptable power consumption on data path control. Table 4 shows the utilization of  three blocks of the RS Decoder.  

### PDF 第 5 页

1. Yeo, J.-C., Hsu, H.-Y., Wu, A.-Y.: A Scalable Reed-Solomon Decoding processor based  on Unified finite-field processing element design. In: IEEE Workshop, pp. 148–151  (October 2004)  2. Lee, C.-Y., Lu, E.-H., Lee, J.-Y.: Bit-Parallel Systolic Multipliers for GF(2m) Fields  Defined by All-One Polynomials. IEEE Transaction on Computers 50(5) (May 2001)  3. Sklar, B.: Digital Communications, Fundamentals and Applications  4. Ilanchezhian, P., Parvathi, R.M.S.: Low Power Reed Solomon Codes Based Power  Utilllization System  

