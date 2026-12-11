# VLSI implementation of low -complexity Reed Solomon decoder

[PDF](../../../references/RS/R147-2014.pdf) · SHA-256 3b08498111adb84214c22c4708bac1a13c88cbb5e1e64cd8fc8b17a5f35a9d67

共 1 个表格区域、2 行、6 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R147-P003-F01 · PDF 第 3 页 · Table I

TABLE I

[原表](R147-P003-F01.png) · 提取方式 pdf_text

| 行号 | Device Summery Logic Utilization | for RS (255,239) Used | decoder | Utilization |
| --- | --- | --- | --- | --- |
| R147-P003-F01-R001 | Number of Slice Registers | 2786 | 18824 | 15% |
| R147-P003-F01-R002 | Number of slice LUT | 4018 | 9112 | 44% |

## 正文指标与公式原文

### PDF 第 1 页

International Conference on Communication and Signal Processing, April 3-5,2014, India  

### PDF 第 1 页

been designed and synthesized for the Xilinx Spartan6  

### PDF 第 1 页

about 44%, and the data processing rates over 1.3Gbit/s is  

### PDF 第 1 页

Every element of field, except zero, can be expressed as a  power of a primitive element, n, of the field. The non-zero  field elements form a cyclic group defined based on a binary  primitive polynomial. Let an (n, k, t) RS code defmes over  GF(2m), where n is block length of m bits wide symbol, k is  message length of the m bits wide symbol and t= \[n-k\]/2 is the  maximum number of error correcting capability. RS decoder  performs detection and correction of information (message)  symbols in a codeword. The RS encoded data is processed to  determine  whether  any  errors  have  occurred  during  transmission by channel noise. After determining errors, the  decoder corrects the errors in the received data.  Many researchers have tried to implement increasingly  efficient RS decoder. They aim at offering of high speed and  low complexity. One such RS decoder is high speed parallel  RS decoder using ME architecture. ME architecture is regular  systolic architecture but required cost is high due to its degree  computation circuit \[2\]. Furthermore, to reduce hardware  complexity of RS decoder the just-in-time folding Euclidean  algorithm (JIT-FMEA) architecture \[3\] and the recursive  degree computation less modified Euclidean (rDCME)  architecture \[5\] were proposed .Recently to provide high speed  and low complexity of RS decoder using PRiBM architecture  \[7\] proposed.  In Section II, Reed Solomon (RS) encoder theory  introduced. Section III presents the proposed architecture for  the RS decoder using the TiBM algorithm \[6\]. In Section, IV  and V simulation result and conclusions are present.  

### PDF 第 2 页

RS encoder works by adding parity check symbols to the  input data before the data transmitted. The encoded data that  consist of errors are decoded to recover the error-free data.  The parity check symbols are added to allow the RS decoder  to detect the locations of the corrupted data and to correct the  errors arise in the data during transmission. The number of  errors can be corrected by the RS code is depended on the  number of parity check symbols added. The transmission  codeword is systematically encoded and defmed in (1) as a  function of the transmitted message polynomial m(x), the  generator polynomial g(x) and the number of parity symbols  2t.  

### PDF 第 2 页

Let C(x) and R(x) are the transmitted codeword  polynomial  and  the  received  codeword  polynomial,  respectively. The transmitted codeword polynomial can be  corrupted by channel noise during the transmission. Therefore,  the received codeword polynomial can be described as R(x) =  C(x) + E(x) =Rn_1 xn-1 + ..... + R1x + Ro' where E(x) is  

### PDF 第 2 页

The syndrome calculation block is consisted of 16 parallel  syndrome cells as shown in Fig.2 .Syndrome cell computes Si  value during 255 clock cycles.  

### PDF 第 2 页

The key equation s(x)).(x)=a(x)modx2t is generally solved  by BerJekamp-Massey (BM) algorithm or the modified  Euclidean (ME) algorithm. The conventional ME algorithm  are regular, but the hardware cost is high due to the required  degree computation and comparison circuit.  In the RS decoder, the KES block is the largest block  compared with SC and CSEE blocks. The number of PEs in  RiBM architecture is 3t+ 1 \[7\] and TiBM architecture is 2t+ 2  \[6\]. Therefore, to reduce the area of the KES block, TiBM  architecture used by truncating t-l PEs. So, reducing the area  of KES block means area of RS decoder can be reduce  significantly. Also, as the more error correcting capability (t)  increases, the hardware complexity can be reduced more.  

### PDF 第 3 页

Fig. 4. Number of PEs for (a) RiBM architecture \[7\], and (b)  TiBM  architecture \[6\]  

### PDF 第 3 页

After getting the error locator polynomial A(X) and error  evaluator polynomial cr(x) from KES block are then fed into  the Chien search block and Forney algorithm block,  respectively. Chien search block calculates the roots of the  error locator polynomial. The Forney algorithms block which  works in parallel with the Chien search block to calculate the  magnitude of the error symbol at each error location. Let error  locator polynomial over GF (2m) is A(X)  = xt +At-i xt- i+ ... +Ao.Then chien search algorithm is used to find roots of  error locator polynomial of degree t, which present inverse of  error location. In the \[mal stage, Forney algorithm is used to  calculate the value of error.  The error values corresponding to error locations are  calculated according to equation (6).For division in eq. (6),  inverse of an element of a divisor is stored in 256*8 ROM,  and it is then multiplied with an element of dividend.  

### PDF 第 3 页

Reed Solomon encoder and decoder are successfully  modelled in MATLAB and Verilog HDL respectively. Errors  are added into the codeword through RS encoder and the error  added codeword is used as input in RS decoder. We have  implemented the proposed RS (255,239) decoder using  

### PDF 第 3 页

Verilog HDL and performed logic synthesis using ISEI3.1  design tool with Xilinx Spartan6 series FPGAs xc6IxI6-3.  Maximum frequency for this case is also found to be 162.72  MHz.  

### PDF 第 3 页

Fig.6 and Fig.7 shows simulation result and RTL view of RS  decoder respectively.  

### PDF 第 3 页

Number of slice LUT  4018 out of 9112  44%  

### PDF 第 4 页

\[1\]  Sarwate, D.V., and Shanbhag, N.R.: 'High-speed architectures for  Reed-Solomon decoders', IEEE Trans. Very Large Scale Integr.  (VLSI) Syst.,2001, 9, (5), pp. 641-655  

### PDF 第 4 页

\[3\]  Hsu, H.Y., Wu, A.Y., and Yeo, 1.1.: 'Area-efficient VLSI design  of  Reed-Solomon  decoder  for  IOGBase-LX4  optical  communication systems' ,IEEE Trans. Circuits Syst. II, Express  Briefs, 2006, 53, (ll),pp. 1245-1249  

### PDF 第 4 页

\[4\]  Baek, J.H., and Sunwoo, M.H.: 'Enhanced degree computation less  modified  Euclid's  algorithm  for Reed-Solomon  decoders',  Electron.Lett., 2007, 43, (3)  

### PDF 第 4 页

\[5\]  Yuan, B., Wang, Z., Li, L., Gao, M., Sha, J., and Zhang, c.: 'Area  efficient  Reed-Solomon  decoder  design  for  optical  communications' ,IEEE Trans. Circuits Syst. II, Express Briefs,  2009, 56, (6), pp. 469-473  

### PDF 第 4 页

\[6\]  J-1. Park and H. Lee, "Area-Efficient Truncated Berlekamp­ Massey  Architecture  for  Reed-Solomon  Decoders,"  IET  Electronics Letters, vol. 47, no. 4, pp. 241-243, Feb. 17, 2011.  

### PDF 第 4 页

\[7\]  J. 1. Park, K. Lee, C. S. Choi and H. Lee, "High Speed Low­ Complexity Reed-Solomon Decoder using Pipelined Berlekamp­ Massey Algorithm," in Proc. IEEE International SoC Design  Conference (ISOCC'2009), pp.452-455, Nov. 2009.  

### PDF 第 4 页

\[8\]  J. H. Baek and M. H. Sunwoo, "New Degree Computation less  Modified Euclidean Algorithm and Architecture for Reed­ Solomon Decoder", IEEE Trans. on VLSI Systems, vol. 14, no. 8,  pp 915-920, Aug. 2006.  

### PDF 第 4 页

\[9\]  J. H. Baek and M. H. Sunwoo, "Enhanced degree computation less  modified  Euclid's  algorithm for Reed-Solomon decoders",  Electronics letters-lEE, vo1.43, no.3, pp.I75-I76, Feb. 2007  

### PDF 第 4 页

\[10\] S.  Lee and  H.  Lee,  "A High-Speed  Pipelined  Degree­ Computationless Modified Euclidean Algorithm Architecture for  Reed-Solomon Decoders," IEICE Trans. on Fund. of Electronics,  Communications, and Computer Sciences. vol. E91-A, no. 3, pp.  830-835, March 2008.  

### PDF 第 4 页

\[II\] M. Kaur and V. Sharma, "Study of Forward Error Correction  using  Reed-Solomon  Codes,"  International  Journal  of  Electronics Engineering, vol. 2, pp. 331 - 333, 20 10.  

### PDF 第 4 页

\[12\] Aqib. AI Azad, Minhazul. Huq, Iqbalur. Rahman  Rokon,  "Efficient Hardware Implementation of Reed Solomon Encoder  and Decoder in FPGA using Veri log" International Conference on  Advancements  in  Electronics  and  Power  Engineering  (ICAEPE'2011) Bangkok Dec., 2011  

