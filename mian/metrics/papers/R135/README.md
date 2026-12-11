# Optimization design of reed-solomon decoder based on FPGA

[PDF](../../../references/RS/R135-2011.pdf) · SHA-256 0add371543693a99c7602efd5213732c9b5a2a01aaacf87c88df26e0ab29ecb4

共 1 个表格区域、1 行、6 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R135-P004-T01 · PDF 第 4 页 · Table I

TABLEI     COMPARISON OFHARDWARE COMPLEXITY AND PATH DELAY

[原表](R135-P004-T01.png) · 提取方式 pdf_text

| 行号 | TABLEI Algorithm | Adders | COMPARISON Multipliers | OFHARDWARE Muxes | COMPLEXITY Clock Critical Cycles | AND PATH path Max delay Frequency | DELAY Logic Elements |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R135-P004-T01-R001 | RIBM | 25 | 50 | 25 | 16 T | + T 197M | 1103 |

## 正文指标与公式原文

### PDF 第 1 页

Liu Tong,Zhang Chuan  College of Information and Communication Engineering  Harbin Engineering University  China, Harbin  E-mail: zc841@163.com,liutong@hrbeu.edu.cn,      Abstract—In order to improve anti-jamming capability, the  tactical data link uses RS (31, 15) coding/decoding in data  transmission. In this paper, a RS (31, 15) hardware decoder base  on RIBM algorithm is introduced, and this decoder is designed  and implemented by pipeline algorithm. To make up the key  equation module's deficient in the whole pipeline, a modified  RIBM algorithm is proposed, and the logic resource is also  reduced. Besides, the Chien search module and the Forney  module are assembled and optimized, further simplifying the  structure of the decoder.  

### PDF 第 1 页

Reed-Solomon code is named by its two inventors-Reed  and Solomon. It is one kind of multi-ary BCH code which has  very strong error correction ability. RS code \[1\]\[2\], which is a  typical algebraic geometry code, can correct random errors,  burst errors and the combination of both.  

### PDF 第 1 页

The RS(31,15) code is commonly used in data link, the  main indicators are as follows: number of bits of per  symbol 8 m = ; code length 31 n = ;length of information  symbols 15 k = ;length of check symbols 15 n k −= ; error  correction capability( 1)/2 8 d− = ;  code distance 2 1 17 d t = + = . This  kind channel coding can make the information in the  transmission process, duo to noise and other causes of  interference, even 16 characters can't be judged, or judgments  of 8 characters are wrong, when receiving the decoder can also  be corrected and restore the real information in one group.  

### PDF 第 1 页

Above,  ( ) iY GF q ∈ is the error value,  il ix a =  is the error  location. It’s shown that the error occurs in  i n l − place and the  error value is iY . The structure diagram of RS decoder is  shown below in Fig.1, the main calculations involve four  steps: First is a syndrome( ( ) S x ) computation block; second  

### PDF 第 1 页

step is the key equation block( 2 ( ) ( ) ( )mod t x S x x x σ ω ≡ ) to  calculate the error location polynomial ( ) x σ  and error value  polynomial ( ) x ω ; The third step, these two polynomials are  used to find out the error locations and the corresponding error  values using Chien search and Forney algorithm; Finally, the  correct code can be obtained by the sum of error pattern and  raw data in the FIFO.  

### PDF 第 1 页

A. Key Equation Solver Module  The key equation solver module is most complex in RS  decoder. There are two main algorithms to solve the key  equation. One is the Euclid algorithm \[4\] and the other is the  BM (Berlekamp-Massey) algorithm \[5\] with its modified  

### PDF 第 3 页

A. Improvement of Key Equation Solver Module  For RS (31, 15) code, to deal with one code word,  syndrome computation module need 31 clock cycles, the key  equation solver module, if using RIBM algorithm, only need  16 clock cycles. Also, Chien Search and Forney Algorithm  module require 31 clock cycles. The pipeline diagram between  modules is shown in Fig.8.  

### PDF 第 3 页

From the diagram above we can see, the processing cycle  of key equation(16) is much shorter than the other modules'  processing cycles(31).Thus, though the processing delay of  key equation module is short, this do nothing with the  throughput rate of whole decoding system. To deal with each  code word, key equation module is idle at 2 15 n t − =   clock  cycles .The key equation module is the most complex part in  RS decoder, its hardware resources occupy more than half of  the whole decoder's resources. That’s to say, large part of  hardware resources are idle at almost half of time, so the  utilization of hardware resources is too low. Especially when  n  becomes larger, this situation becomes more apparent.  Form this point of view, we can make some changes.   

### PDF 第 3 页

As the architecture of RIBM algorithm is the regularity of  homogenous systolic array, in which the structure of each PE  computing units are the same. And key equation module's  short processing delay does nothing with the throughput of  whole decoding system, so we can fold the PE units, to  achieve the purpose of time to area. To be specific, it is 32  clock cycles can be used to deal with one code word (original  only 16 clock cycles). The architecture of PE unit is changed  to PEC unit (Fig.9).Therefore, the key equation solving  module consist of 12 PEC units and 1 PE unit (original 25 PE  modules required), in which the structure of CONTRAL unit  is essentially unchanged.    

### PDF 第 3 页

Next, QuartusII platform is chosen to verify RIBM  algorithm and improved RIBM (C_RIBM) algorithm, and the  FPGA chip is EP3C16U484C8 of Altera Corporation's  CycloneIII series.    

### PDF 第 4 页

 As the two algorithms' critical path delay are all the delay  of adder and multiplier˄ mul add T T + ˅, so the maximum frequency  that they can work is basically consistent. The PEC module,  relative to the PE module, adds the number of registers. But  due to folding, it reduces the overall number of multipliers and  adders. So C_RIBM algorithm saves about 20% of the  resources than RIBM algorithm. This also reflects the FPGA  design principle-the balance of time and area.  

### PDF 第 4 页

The Chien Search algorithm and Forney algorithm all need  to use the part ( ) odd x σ . From Fig.6 and Fig.7, it can be seen  that part  ( ) odd x σ  of the two algorithms' architecture is indeed  duplicate, so it can be considered to combine Chien Search  algorithm and Forney algorithm, to improve resource  utilization. The architecture after merger is shown in Fig.11.  

### PDF 第 4 页

Figure 11.  Chien Search and Forney Algorithm module after merge  

### PDF 第 4 页

Modemsim 6.5 and QuartusII 8.0 are chosen to verify the  performance of RS (31, 15) decoder, and the FPGA chip is  EP3C16U484C8 (CycloneIII). After compilation, the total  number of logic elements is 1512, while the maximum clock  frequency is 161.21M, which can meet the needs of tactical  data link in data exchange. After 64 clock cycles' inherent  delay, the RS decoder can output continuous decoding  information. Here is the simulation diagram of the RS (31, 15)  decoder using RIBM_C algorithm.  

### PDF 第 4 页

\[1\] E. Petre, G. Masera, "A parametrical architecture for reed-solomon  decoders," IEEE, pp.81-8, 1996.  \[2\] L. Hanho, "High-speed VLSI a rchitecture for paralle Reed-Solom on  decoder," IEEE Trans. on Very Large Scale Integration (VLSI) Systems,  Vol.11, pp.288-294, 2003.  \[3\] Guo Kun,  Hei Yong, Qiao Shushan. Low-complexity architecture of RS  decoder for CMMB system\[J\]. IEEE International Conference on ASIC,  2009, 10(8): 1003-1006.  \[4\] R.E.Blahut, Theory and Practice ofError-Control Codes. Reading,  MA:Addison-Wesley, 1983.  \[5\] E.R.Berlekamp, Algebraic Coding Theory. New York: McGraw-Hill,  1968. (Revised ed.-Laguna Hills, CA: Aegean Park, 1984).  \[6\] DILIP V Sarwate㧘NARESH R Shanbhag. High-Speed Architectures  for  Reed-Solomon  Decoders.  IEEE  Transactions  Very  Large  Scaleintegration(VLSI) Systems\[J\], 2001, 9(5):641-655.     

