# An Architecture Of A High Speed Reed-Solomon Decoder

[PDF](../../../references/RS/R084-0.pdf) · SHA-256 0e7c8e0a2ef58b5d459ab7f5c9756c3215f265716fedc725243df743b8731da2

共 1 个表格区域、1 行、5 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R084-P002-F01 · PDF 第 2 页 · Table 1

Table 1 Specifications of

[原表](R084-P002-F01.png) · 提取方式 pdf_text

| 行号 | Table 1 Specifications the Code Type | of Experimental Reed | Circuit Solomon | 列4 | Code | 列6 |
| --- | --- | --- | --- | --- | --- | --- |
| R084-P002-F01-R001 | Primitive Polynomial | P(x)=x 8 | +x 4 +x | 3 +x | 2 | +1 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract  In this paper, we propose an architecture  of high speed decoding circuit applied to the  Reed-Solomon code. with the 4-stage pipeline  and the superscalar processor on Galois field,  the multiple error correction (maximum 4-error  or 8-erasure correction) is available at the data-  rate of 16Mbytelsec, which is suficient speed  for the consumer digital VCR.  

### PDF 第 2 页

new architecture, the 4-stage pipeline and the  parallel processor on Galois field. The  specifications of the experimental circuit are  listed in Table 1. In following section, the  features of the architecture are described.  

### PDF 第 2 页

Four Stages Pipeline  In the error estimation stage, the amount  of computation becomes large. Thus the process  of the stage is divided into two stages, such as  the polynomial generation and the polynomial  evaluation. The former is processed by the  parallel operation processor, and the latter is  processed by  a polynomial evaluator  implemented by hardware. Fig. 1 shows the  block diagram of the decoding circuit. The four  blocks correspond to four pipeline stages  respectively. Each stage operates independently,  and the codewords are processed sequentially in  these pipelines.  Indeed the delay time between the input  and the output increases by one codeword  period, but the data-rate becomes fast because  the amount of operation in the polynomial  generation stage decreases.  

### PDF 第 2 页

Experimental Circuit  We have fabricated the experimental  circuit with TI'L, ROM, PLD and FPGA, so the  data-rate is limited to 16Mbyte/sec. Further  improvement in speed is expected with the  integration into one LSI chip. Then the  application to the digital High Definition VCR  will also be available.  

### PDF 第 2 页

Conclusion  We have developed the error correction  circuit applicable to digital video apparatus. By  the features, such as the 4-stage pipeline and the  superscalar architecture, the high speed decoding  is available along with the high correction  capability and the flexibility. On the experimental  circuit, maximum 4-error or 8-erasure correction  is available at the data-rate of 16Mbyte/sec. The  architecture also has possibility to be applied to  the digital High Definition VCR  

