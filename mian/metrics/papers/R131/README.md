# Design and Implementation of Reed-Solomon Encoder in CMMB System

[PDF](../../../references/RS/R131-2010.pdf) · SHA-256 3d336a37861089c621cf5bdb41425643d9ee656f69879ed00817a2a155bbc8bf

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

1. College of Physics and Electronic Engineerings  Chongqing Three Gorges University  WanZhou, P.R.China , 404100  e-mail: xiehonglunwen@126.com  

### PDF 第 1 页

2. Key Laboratory of Mobile Communication Technology  Chongqing University of Posts and Telecommunications  Chongqing, P.R.China, 400065  e-mail:lmx8526@163.com     Abstract—In this paper, we designed a Reed-Solomon(240,K)  structure for CMMB system, which was based on  analyzing the  coding theory of Reed-Solomon (RS) code in CMMB system,  the  design of encoder was taking advantage of FPGA, could complete  coding for data stream from the upper layer quickly and  efficiently. We also analyzed the structure of multipliers in RS  encoder, that are simple and can achieve high speed operation.  Finally, under the ModelSim6.2b, the coding function was  simulated, The simulation results show that the designed  structure has such advantages as high efficiency and low  complexity with good coding performance, it is consistent with  the theoretical analysis.   

### PDF 第 1 页

With the digitization of radio and television broadcasting  and the convergence with mobile technology, China’s mobile  TV service has been developing rapidly. Mobile TV service  supported by China Mobile Multimedia Broadcasting (CMMB)  technology has aroused great interest from users during the  2008 Beijing Olympic Games, which has become a hot topic  during these years．  

### PDF 第 1 页

of its coding is simple, its structure is easily, and the algebraic  structure is very strict, so under the same coding redundancy,  RS code’s error-correcting ability is strongest, especially in the  length of short medium code, its coding performance is almost  close to the theoretical value \[2\]. Therefore, it obtains a very  widespread application in wireless communication. In this  paper, we have discussed RS coding theory in CMMB system,  and then according to its theory, we have given RS encoder’s  design process and simulation results based on the FPGA  

### PDF 第 1 页

In CMMB system, RS encoder is not completely independ- ent, usually used in conjunction with byte interleaver, as shown  in Figure1. Byte data stream from superstructure is divided into  bytes by way of low priority, filling out the information area  (white area in Figure 1)in interleaver from left to right by  bytes, and then carrying out RS coding in the row, the check   area (gray area in Figure 1) in byte interleaver is RS code’s  check bytes, the check and information sequence of each RS  are in the same row, when complete the coding, the data in byte  interleaver are removed by bytes from left to right in the  column.  

### PDF 第 1 页

           Figure 1. Byte interleaving and RS coding  

### PDF 第 1 页

This work was supported by the Science and Technology Research Project of Chongqing Municipal Education Commission in China (KJ091111) and the  Creative Team of Chongqing Three Gorges College in China  

### PDF 第 2 页

III.  THE DESIGN OF RS ENCODER IN CMMB  In some particular application fields, the design and  implementation of RS code are quite difficult. Because RS  carries on the algebraic operation is based on galois field, thus  it’s different from other common binary systems, realizing  relatively complex, its complexity mainly depends on the size  of galois field, the length of codeword, the adoption of coding  algorithm and so on. The encoder’s implementations have  microprocessor implementation, DSP implementation, ASIC  implementation and FPGA implementation \[4\]. In CMMB  system, the easiest way to finish RS coding is using FPGA,  FPGA is both fast and economical way to turn circuit  description into hardware, moreover, it is also quite convenient  to revise the design. Usually, the design of ASIC needs a long  time, high cost and poor flexibility. Therefore, this design is  based on FPGA.  

### PDF 第 2 页

240 k −to obtain the polynomial  ( ) 240-k m x x , Then divided by  the generator polynomial (3), getting the coded polynomial  ( ) c x , denoted by (5), where ( ) r x  is check polynomial, that is  also the remainder function of division algorithm, the degree of  polynomial is lower than 240 k − . And only if the vector  

### PDF 第 2 页

where 1 240 g k = − , and  

### PDF 第 2 页

(1)Clear all registers 0 239 , , , 1 k b b b − " ,open gate1, close gate2,  and then send the information code group  0 1 1 , , , k m m m − "  to  these registers. Information code group is divided into two  groups in the circuit, one group is output through data selector,  

### PDF 第 3 页

the other group is multiplied by  240 k x − , then enters the  division circuit and shifts, each clock moves one byte.   

### PDF 第 3 页

(2)After k shifts, all information codes enter the circuit, and  then complete the division operation, the data in shift registers  are coefficient of remainder ( ) r x , which are the check group of  RS code.    

### PDF 第 3 页

(3)When k+1clocks arriving, pause the input of information  code group, and close gate 1, open gate 2, all data are shifted  out after going through 240-k shifts, obtain a check code group,   that follows the information code group to compose a code  (240,k), this has completed one group of RS coding.  

### PDF 第 3 页

B. The Multipliers  in RS Encoder  From the structure of RS encoder, the encoder contains  240-k galois field multipliers, they are the key to achieve RS  encoder. It generally uses look-up table, linear feedback shift  register method \[5\], Messey-Omura method \[6\] and Berlekamp  byte-string method \[2\] \[7\] to achieve. In order to achieve the  calculation in fast and reliable, the multipliers used in this  paper are parallel structure, the multiplications and multipli- cands are both use a standard basis, which do not need the  conversion between the base and base, its application is  widespread, the structure is simple, and it is easy to expand to  the higher order in galois field. As follows:  

### PDF 第 3 页

8 ( ) 2 , , GF a b c ∈ , and c a b = × ,  any elements can be expressed  as the 0~7th power combination of x , if   

### PDF 第 3 页

0 i i i a b x d = × = ∑ ，where  i m n m n i d a b + = = ∑  , and     

### PDF 第 3 页

This design is based on Altera’s Cyclone Ⅱ series EP2C70,  carrying on the coding for RS (240,224) in CMMB system.  Under the ModelSim6.2b, we use hardware language Verilog- HDL to complete the simulation. The simulation results can be  seen from Figure3-4, the test data are composed of 224 inform- ation codes and 16 check codes.  

### PDF 第 3 页

In these Figures, clrn is reset signal, clk is signal clock,  valid expresses the effective coding, and begins to encode,  noise is the noise joined in the input side, datein is the effective  information input codes, each codeword is composed of 8bit  information, dateout is the codes generated by coding, includ-  ing information codes and check codes.  

### PDF 第 3 页

Coding shown in Figure3 is the most ideal coding without  any delay and noise interference, coding and error-correcting  rates are very high, this coding result is pursued in  communications project, especially in the field of military  communications. In fact, it is difficult to achieve, almost  impossible, the general encoders are all subject to the influence  of surrounding environment, resulting in delay, as shown in  Figure 4, we can see that there is a delay phenomenon in the  coding process, but under this algorithm , the delay interval of  coding is less than half-cycle, comparing with other algorithm,  it is more efficient, and easy to implement.  

### PDF 第 3 页

If the information input codes add some noise in this  encoder in Figure 2 (i.e. add some errors), these information  codes through the encoder will present some errors, we can see  from Figure 4, delay and errors exist at the same time, this is a  general phenomenon, so it needs to carry out error correction  when RS decoder works, finally obtains the correct information  codes.  

### PDF 第 3 页

  Figure.4. The RS (240,224) coding simulation with some noise and delay  

### PDF 第 4 页

When transmit the data stream of CMMB signal, there are  all sorts of interference in transmission channel, which can  affect the quality of transmission signal quality seriously. In  order to improve anti-jamming ability of data and transmittal  reliability, the signal data must be handled by carrying on RS  error-correcting coding, this kind of coding can discover and  correct the signal that has errors in the transmission process,  thus it can improve the quality of communication in CMMB  system. This paper implemented the encoder RS (240,K) in   CMMB system, the design of encoder was based on FPGA,  according to the design, we got the simulation results, the  output results by simulation are basically consistent with the  theoretical analysis, the RS coding circuit is implemented by  FPGA is simpler, the cost is lower. The multipliers are a key  part of the circuit, a reasonable choice for multipliers can be  fast and reliable to complete multiplication operation, and  ultimately completed the RS coding that the error rate is low,  the delay is small.  

### PDF 第 4 页

All authors wish to thank the WiCOM2010 Organizing  Committee for providing this template and all colleagues who  previously provided technical support.  

### PDF 第 4 页

\[1\] Jie Meng, Min Shen, Min Zhang, “New Application of Reed-Solomon  Codes in China Mobile Multimedia Broadcasting System,” IEEE  Computer Society, vol.1, pp.511-514, 2009.  \[2\] Xinmei Wang and Guozhen Xiao,“Error-correcting codes-principles and  methods,” Publish of Electronic Science and Technology University ,  Xi'an, 2002.  \[3\] The standard GY/T 220.1-2006 of Radio, Film and TV industry in  China, “The broadcasting channel frame structure, channel coding and  modulation in CMMB,” 2006.  \[4\] Qiuyang He,“The Design and Implementation of RS encoder based on  FPGA,” Electronic Science and Technology, vol.22,no.8,pp.44-46,2009.  \[5\] Laws Jr BA, Rushforth C K.,“A cellular-array multiplier for GF(2m),”  IEEE Trans Computer, 1971.  \[6\] Wang C C.,“VLSI architectures for computing multiplications and  inverses in GF(2m) ,”  IEEE Trans Computer, vol.34, no.8,1985.  \[7\] Berlekamp E R., “Bit-serial Reed-Solomon encoders,” IEEE Trans  Information Theory, vol.28, no.6,1982.  

