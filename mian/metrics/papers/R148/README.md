# Design of area efficient Reed Solomon decoder

[PDF](../../../references/RS/R148-2014.pdf) · SHA-256 285be33a64664bb8f17b64bf3efcbdc452d87b1a50f2ae9cc934d2a38cf50b2a

共 3 个表格区域、7 行、18 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R148-P003-T01 · PDF 第 3 页 · Table I

TABLE I

[原表](R148-P003-T01.png) · 提取方式 pdf_text

| 行号 | Architecture Error correction capability Gate count of | TABLE I COMPARISON TABLE TiBM RiBM Propose \[1\] \[6\] t=8 t=8 18100 | FOR KES BLOCK JIT- E- FMEA DCME \[3\] \[4\] t=8 t=8 | r- DCME \[5\] t=8 |
| --- | --- | --- | --- | --- |
| R148-P003-T01-R001 | KES block | 13500 | - 18000 | 11400 |

## R148-P003-T02 · PDF 第 3 页 · Table II

TABLE II

[原表](R148-P003-T02.png) · 提取方式 pdf_text

| 行号 | COMPARISON Architecture | FOR Proposed TiBM | TABLE VARIOUS PRiBM \[7\] |
| --- | --- | --- | --- |
| R148-P003-T02-R001 | Syndrome | 6,950 | 6,950 |
| R148-P003-T02-R002 | KES | 13,500 | 27,900 |
| R148-P003-T02-R003 |  | 8,750 | 8,750 |

## R148-P004-T01 · PDF 第 4 页 · Table III

TABLE III

[原表](R148-P004-T01.png) · 提取方式 pdf_text

| 行号 | Device Utilization Block Logic Utilization Number of | TABLE Summery Used | III of Available | Syndrome Utilization |
| --- | --- | --- | --- | --- |
| R148-P004-T01-R001 |  | 339 | 3584 | 9% |
| R148-P004-T01-R002 |  | 370 | 7168 | 5% |
| R148-P004-T01-R003 |  | 630 | 7168 | 8% |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— In this paper, a Reed Solomon (255, 239) error  correction code is modeled to detect and correct the data  transmitted in a noisy channel. Reed Solomon (RS) codes are  a very powerful in correcting random error and bursty error  that is used to ensure the errors correction in digital  communication systems. RS decoder modeling using Verilog  Language  (suitable  to  be  implemented  on  a Field  Programmable  logic  Array  (FPGA)  .The  arithmetic  operations which are used in RS code are Galois Fields (GF)  addition and multiplication. This paper presents: i) RS  encoder modeled using MATLAB with data encoded in the  noisy channel for functional verification. ii) RS decoder  modeled in Verilog Language to recover the erroneous data.  The Verilog modeled RS (255, 239) decoder has the capability  of 8 symbol-errors detection and correction. 

### PDF 第 1 页

The use of forward error correction (FEC) in optical  networks was pioneered for submarine systems where the  detection and correction of errors was essential for  transmission over very long haul networks. Out of many  error correction codes, the Reed–Solomon (RS) codes have  great power and utility, and are found in many applications  from compact disc players to deep-space application. A syndrome-based RS decoder generally consists of three  main blocks: a syndrome calculation (SC) block, a key  equation solver (KES) block, and a Chien search and error  evaluation (CSEE) block \[1,2\] . The KES block is heart of  Reed –Solomon decoder which has large hardware  complexity as compare to SC block and CSEE block. Either the ME algorithm or BM algorithm can be used to  solve a key equation for an error locator polynomial and an error evaluator polynomial .With the recent advances in 

### PDF 第 1 页

technology, many researchers have tried to implement  increasingly efficient RS decoder. They aim at offering   of  high speed and low complexity. One such RS decoder is  high speed parallel RS decoder using ME architecture. ME architecture are regular systolic architecture but required  cost is high due to its degree computation circuit \[2\]. Also,  to reduce hardware complexity of RS decoder the just-in- time folding Euclidean algorithm (JIT-FMEA) architecture  \[3\] and the recursive degree computation less modified  Euclidean (rDCME) architecture \[5\] were proposed .Recently to provide high speed and low complexity of RS  decoder using PRiBM architecture \[7\] proposed. This  paper proposes use of AREA Efficient TiBM architecture    in order to reduce area of KES BLOCK means area of RS  decoder can be reduce significantly at the place BM  architecture, to more error correcting capability. 

### PDF 第 1 页

Let C(x) and R(x) be the transmitted codeword polynomial  and the received codeword polynomial, respectively. The  transmitted codeword polynomial can be corrupted by  channel noise during the transmission. Therefore, the  received codeword polynomial can be described as R(x) =  C(x) + E(x) = 1 1 1 0 R  x  +  .....+  R x  +  R n n   , where E(x)  

### PDF 第 1 页

2014 2nd International Conference on Devices, Circuits and Systems (ICDCS) 1 

### PDF 第 3 页

In the RS decoder, the KES block is the largest block  compared with SC and CSEE blocks. The number of PEs  in RiBM architecture is 3t+1 \[7\] and TiBM architecture is  2t+2 \[6\]. Therefore, to reduce the area of the KES block,  TiBM architecture used by truncating t-1 PEs. So,  reducing the area of KES block means area of RS decoder  can be reduce significantly. Also, as the more error  correcting  capability  (t) increases,  the  hardware  complexity can be reduced more. Fig. 4 (a) shows the data flow of 2t times in the RiBM  algorithm for the RS (255,239) decoder .The parts of the  dotted line have always zero values regardless of the  number of errors. So, these fixed zero values and the  unnecessary t-1 PEs in the RiBM architecture removed.  Fig.4 (b) shows the data flow of the proposed TiBM  architecture in which the fixed zero values are removed  and remaining values are merged. 

### PDF 第 3 页

Total of gates 29,200 43,600 51,400 62,600 42,313 

### PDF 第 3 页

2014 2nd International Conference on Devices, Circuits and Systems (ICDCS) 3 

### PDF 第 4 页

The Syndrome calculation block is one of the blocks of RS  decoder and is written in Verilog on Xilinx 13.1.It is  simulated in ISE simulator and synthesizable on Spartan 3  FPGA. The  behavioural  simulation  of  syndrome calculation block is shown in Fig. 6. From simulation  result conclude that errors are detected in received  codeword. 

### PDF 第 4 页

Number of 4 input LUT 630 7168 8% 

### PDF 第 4 页

\[1\]  Sarwate, D.V., and Shanbhag, N.R.: ‘High-speed architectures  for Reed-Solomon decoders’, IEEE Trans. Very Large Scale  Integr. (VLSI) Syst.,2001, 9, (5), pp. 641–655 

### PDF 第 4 页

\[3\]  Hsu, H.Y., Wu, A.Y., and Yeo, J.I.: ‘Area-efficient VLSI  design of Reed-Solomon decoder for 10GBase-LX4 optical  communication systems’,IEEE Trans. Circuits Syst. II,  Express Briefs, 2006, 53, (11),pp. 1245–1249 

### PDF 第 4 页

\[4\]  Baek,  J.H.,  and  Sunwoo,  M.H.:  ‘Enhanced  degree  computationless modified Euclid’s algorithm for Reed- Solomon decoders’, Electron.Lett., 2007, 43, (3) 

### PDF 第 4 页

\[5\]  Yuan, B., Wang, Z., Li, L., Gao, M., Sha, J., and Zhang, C.:  ‘Area efficient Reed-Solomon decoder design for optical  communications’ ,IEEE Trans. Circuits Syst. II, Express  Briefs, 2009, 56, (6), pp. 469–473 

### PDF 第 4 页

\[6\]  J-I. Park and H. Lee, “Area-Efficient Truncated Berlekamp- Massey Architecture for Reed-Solomon Decoders,” IET  Electronics Letters, vol. 47, no. 4, pp. 241-243, Feb. 17, 2011. 

### PDF 第 4 页

\[7\]  J. I. Park, K. Lee, C. S. Choi and H. Lee, “High Speed Low- Complexity  Reed-Solomon  Decoder  using  Pipelined  Berlekamp-Massey Algorithm,” in Proc. IEEE International  SoC Design Conference (ISOCC’2009), pp.452-455, Nov.  2009. 

### PDF 第 4 页

\[8\]  J. H. Baek and M. H. Sunwoo, “New Degree Computationless  Modified Euclidean Algorithm and Architecture for Reed- Solomon Decoder”, IEEE Trans. on VLSI Systems, vol. 14,  no. 8, pp 915-920, Aug. 2006. 

### PDF 第 4 页

\[9\]  J. H. Baek and M. H. Sunwoo, “Enhanced degree  computationless modified Euclid’s algorithm for Reed- Solomon decoders”, Electronics letters-IEE, vol.43, no.3,  pp.175-176, Feb. 2007 

### PDF 第 4 页

\[10\] S. Lee and H. Lee, “A High-Speed Pipelined Degree- Computationless Modified Euclidean Algorithm Architecture  for Reed-Solomon Decoders,” IEICE Trans. on Fund. of  Electronics, Communications, and Computer Sciences. vol.  E91-A, no. 3, pp. 830-835, March 2008. 

### PDF 第 4 页

2014 2nd International Conference on Devices, Circuits and Systems (ICDCS) 4 

