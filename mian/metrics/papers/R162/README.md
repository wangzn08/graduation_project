# Reed-Solomon Encoder Design by Means of the Digital Filtration

[PDF](../../../references/RS/R162-2019.pdf) · SHA-256 4b6ad9f06636ba9db30c9cdba2718f38e9ac55c487be6956939dd1529cd7e253

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

RS (Reed-Solomon) codes refer to block coding and are  widely used in information storage and transmission systems.  These codes allow you to correct multiple errors in data blocks  from several bits to several kilobytes (an increase in the data  block leads to hardware difficulties) \[1\].  

### PDF 第 1 页

length. However, in order for the code in the same data block  to correct for example 12 errors, it is necessary to use another  generating polynomial with a shorter length. So in order to use  the same device with different drives, it is necessary to use  different generator polynomials and, as a result, different  encoders, this leads to an increase in hardware resources.  However, the use of an encoder with an adjustable correction  ability (variable generator polynomial) can also satisfy various  requirements for correction ability \[2\].  

### PDF 第 1 页

The hardware implementation of the expression (2) is  performed using a linear feedback shift register (LFSR),  shown in Figure 1. During the first k cycles (k-number of  information symbols) of the circuit, the data passes to the  output of the circuit unchanged, while simultaneously arriving  at the input of the LFSR where, taking into account feedback,  the residue  ( ) r x  is calculated. After k cycles in the LFSR  scheme, the feedback is turned off, and the residual value  

### PDF 第 2 页

( ) r x  is fixed in the shift register. During the next 2t cycles,  the value of the residual ( ) r x  is unloaded to the output of the  circuit.  

### PDF 第 2 页

To implement expression (2), the LFSR scheme is used as  shown in Fig. 1. When the switches P1 and P2 are in position  1, the LFSR scheme becomes similar to an IIR filter (infinite  impulse response), with the difference that the encoder output  does not correspond with the output of the IIR filter. Namely,  the output of the LFSR z(x) is from the register, but in the IIR  filter with a similar implementation, the data output y(x) is  derived from the adder. Let us describe mathematically the  operation of the LFSR scheme, with the position 1 of the  switches P1, P2. The output y(x) of the IIR filter can be written  as follows:  

### PDF 第 2 页

Fig. 3. Equivalent LFSR scheme using IIR and FIR filter  

### PDF 第 2 页

  After switching on the switches P1, P2 to position 2, in the  circuit in Fig.1, the feedback circuit is disconnected, and zero  is fed to the circuit input. In the equivalent circuit in Fig.3, the  input of the FIR filter (filter with finite impulse response) is  fed by zero instead of by the output of the IIR filter. Since, in  the first k-cycles of the circuit, the output of the encoder by  definition of systematic coding should be given data without  change, and in the next 2t cycles the output data are calculated  by the encoder, you can ignore the adder in scheme Fig.3, add  the switch P3 and get the equivalent circuit of the entire  encoder presented in the Fig.4.  

### PDF 第 2 页

Fig. 4. Equivalent RS-encoder scheme using IIR and FIR filter  

### PDF 第 2 页

That is, in the first k cycles of operation of the circuit, the  encoder output data are after IIR and FIR  filters connected in  series. Since both filters have the same polynomial, the output  data will arrive unchanged, which and is required by definition  of the coder of the systematic RS code. However, during this  phase, the calculation takes place, and after the k cycles the  IIR filter is turned off by the switch P3, and only the FIR filter  continues to operate, feeding the values of the check symbols  to the encoder output.  

### PDF 第 3 页

Thus, the IIR and FIR filters can be divided into first-order  sequentially connected filters, as shown in Figure 5. And since  such a circuit does not have a common feedback circuit from  the output to the encoder input, to reduce the critical path  through the series-connected adders , it is possible to pipe the  scheme with additional registers, for example, pipe1 and  pipe2, and so on, if necessary. In this case, the latency of the  circuit is increased by the number of cycles equal to the  number of additional pipe registers, and the speed becomes  extremely high.  

### PDF 第 3 页

Fig. 5. Functional RS-encoder scheme using IIR and FIR filter with  pipelining  

### PDF 第 3 页

Fig. 6. Functional scheme  of the reconfigurable RS-encoder using IIR and  FIR filter with pipelining  

### PDF 第 3 页

The scheme in Figure 6 gives the code the correcting  ability of the maximum possible corrected errors Tmax to 1. It  is known from expression 6 that in order for the code to  correct t errors, the generating polynomial of degree 2t is  necessary. Thus, the reconfigurable encoder scheme is  designed for a polynomial of maximum degree 2Tmax. If it is  necessary to encode data with a code with the number of  corrected errors less than the maximum Tmax, it is needed to  disable certain filters with the help of enabling signals (that is,  the part of the multipliers in the polynomial (6) are replaced  by 1) and the resulting polynomial will result in the required  degree, and therefore, with the specified correcting ability.  

### PDF 第 3 页

Fig. 7. FPGA resources (number of cells), delay on the critical path  depending on the number of correctable errors of the traditional encoder  (const) and the encoder based on FIR-IIR filters (var)  

### PDF 第 3 页

• The delay on the critical path of the proposed encoder  grows faster than the traditional, depending on the  number of corrected errors. However, the experiment  was conducted without the use of pipelining registers.  Obviously, with the addition of at least one pipeline  register (Figure 6), the delay will decrease by 2 times,  and the speed will increase in comparison with the  traditional type of the encoder.  

### PDF 第 4 页

When using the device developed by the proposed method,  to work with flash-memory of various types of more than 3  makes it advantageous for the occupied area. In terms of speed  when adding pipelining registers, there is a gain in comparison  with devices of the canonical type, where it is impossible to do  pipelining due to the general feedback \[7, 8\]. The full design  flow has been done including full verification and static  analysis by means of MatLab and co-simulation approach \[9\].  

### PDF 第 4 页

\[1\] Bleykhut R. Theory and practice of error control codes. USA, Addison- Wesley Publishing Company, 1984, 576 p.  \[2\] Yoo H., Lee Y., 7.3 Gb/s Universal BCH Encoder and Decoder for SSD  Controllers, IEEE 978-1-4799-2816-3, 2014. - pp. 37-38.  \[3\] Kirillov S.N., Semin D.S. Modified error-correcting encoder on IIR- filter base // Vestnik RGPTU.-2009.-No.2.  \[4\] Patent US 8464141 B2 Programmable error correction capability for  BCH codes.  \[5\] T. Zhang, K. K. Parhi On the HighSpeed VLSI Implementation of  ErrorsandErasures Correcting ReedSolomon Decoders , Department of  Electrical and Computer Engineering, University of Minnesota.  \[6\] Poperechny P. S., Petrichkovich J. J., Belyaev A. A. Patent RU №  2605672, Rossiiskaya Federatsiya, Rekonfiguriruemyj koder Rida- Solomona. Patent RU no. 2605672. \[Reconfigurable Reed-Solomon  coder\]; zayavitel’ i patentoobladatel’ OAO NPC «JeLVIS»; zayavl.  02.12.2016, opubl. 21.07.2015 (In Russian).  \[7\] Verner M. Osnovi kodirovaniya. Мoscow.: Technosfera. – 288 pp.  \[8\] Morelos-Saragosa R. The art of noise-immune coding. Methods of  algorithms, applications. England, Jon Wiley&Sons, 2002, 320 p.  \[9\] Andrey A. Belyaev, Pavel Poperechny, Irina Poperechnaya. Method of  the accelerated verification of ECC (Error – Correcting Codes) codecs  by means of Simulink/MatLab packet //  Young Researchers in  Electrical and Electronic Engineering (EIConRus), 2018 IEEE  Conference of Russian. pp.1352-1355.        

