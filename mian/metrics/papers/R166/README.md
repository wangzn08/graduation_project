# Improving Reed Solomon (RS) Decoder Using Two Simultaneously Modified Blocks of Chien Search and Syndrome

[PDF](../../../references/RS/R166-2024.pdf) · SHA-256 2f6c86eca54cb5a24ff1df64bee89902901d1154cbedc76db21744f2e6584776

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Error correcting codes \[1\] are tools focused at improving the integrity of information transmission \[2\] on a noisy channel. The method is used to send over the channel more data than the number of information to be transmitted. A redundancy (symbols added to the data by the correction circuit) is thus introduced, it is then possible to correct all errors introduced by this channel \[3\], and it is possible, in spite of the noise, to ﬁnd information transmitted at the start (i.e.) the message received is absolutely the message sent). However, to make this communication more credible, these codes use decoding algorithms \[4\] which use circuits including more numbers of logic gates, which decreases their performance, especially its transmission capacity and its gain. Hence the interest of developing speciﬁc circuits to solve this problem. Mohamed Elghayyaty et al. developed a RS and BCH decoders to correct a number of errors in a block of a number of coded symbols transmitted \[5\].The research in \[6\] and 

### PDF 第 1 页

© The Author(s), under exclusive license to Springer Nature Switzerland AG 2024 Y. Mejdoub and A. Elamri (Eds.): COCIA 2024, LNNS 1123, pp. 29–35, 2024. https://doi.org/10.1007/978-3-031-70411-6_5 

### PDF 第 2 页

among approaches \[7\], presented A Performance Comparison of New Designs of Chien Search and Syndrome Blocks for Bch and Reed Solomon Codes in terms of Number of minimized logic gates and the bit error rate (BER). In our contributions, we have applied separately the chien search and syndrome blocks for the proposed decoders. In this recent work we have developed the new RS decoder based on two modiﬁed blocks simultaneously, this is the chien search and syndrome blocks. In addition, pure software architecture of the proposed decoders was developed using VHDL hardware description language and tested using Xilinx software. However, Simulation results show that the proposed decoders achieve improved robustness in terms Computational complexity and number of iterations simultaneously compared to the performances of the conventional decoders. The remaining parts of this paper are organized as follows. Section 2 provides a description of the Reed Solomon decoder. Section 3 presents the new proposed architec- ture for Reed Solomon decoder. Simulation results and their discussions are presented in Sect. 4 in detail Section. In the end Sect. 4 conclude the paper. 

### PDF 第 2 页

Reed Solomon codes (RS) \[8\] are at the moment the most customarily used error control codes in practice. They are used in standards such as DVB-T or in CD applications.The RS (63, 53) code \[9\] has length N = 26–1 = 63 so m = 6, which imply that the Galois ﬁeld contains 64 elements (m = 6) and the polynomial representation of an element in the Galois ﬁeld is: 

### PDF 第 2 页

The symbols are 6 bits. It is thus constructed from the Galois Field GF (26) \[10\]. The control symbols is N-K = 10, t = N-K = 2t = 6 symbols correctable by N-bit words. The correction power therefore corresponds to a maximum of 64 bits since each symbol. The parameters of the RS code are: 

### PDF 第 3 页

In the following steps we will develop a simultaneous optimized of the Chien and Syndrome Computation Blocks of the new proposed architecture of for Reed-Solomon (RS) decoder. Two among them is explained as following (Fig. 1). 

### PDF 第 3 页

There are several algorithms to minimize the number of logic gates. In this context, we have adopted a new efﬁcient factorization method, which is applied for both odd and even locator polynomial \[12\]. 

### PDF 第 4 页

The simulation of both basic and proposed syndrome block using the hardware description language VHDL \[13\] for the RS decoder is presented in this party. 

### PDF 第 5 页

5 Design and Implementation of Reed-Solomon RS Code 

### PDF 第 5 页

5.1 The Implementation of Syndrome and Chien Search Block 

### PDF 第 5 页

The implementation of the proposed circuit for the Syndrome and Chien Search compu- tation Block on FPGA \[14\] consists of developing a program using the VHDL hardware description language \[20\] and the simulation using the QUARTUS II \[15\] software. 

### PDF 第 6 页

1. Rakus, M., Farkaš, P., Páleník, T.: Erasure decoding of ﬁve times extended Reed-Solomon codes. J. Electr. Eng. 70(3), 256–258 (2019). https://doi.org/10.2478/jee-2019-0035 2. Khathuria, K., Rosenthal, J., Weger, V.: Encryption scheme based on expanded reed-solomon codes. Adv. Math. Commun. 15(2), 207–218 (2021). https://doi.org/10.3934/AMC.2020053 3. Narasimham, S.M., Ganesha, A.: Optimizing Chien Search usage in the BCH Decoder, p. 3643–3649 (2016). https://doi.org/10.15662/IJAREEIE.2016.0505028 4. Wang, H., Zhang, W., Chang, Y., Gao, J., Liu, Y.: Low-complexity chase decoding of reed- solomon codes using channel evaluation. Entropy 24(3), 1–12 (2022). https://doi.org/10.3390/ e24030424 5. Costa, E., Fedorenko, S.V., Trifonov, P.V.: On computing the syndrome polynomial in Reed- Solomon decoder. Eur. Trans. Telecommun. 15(4), 337–342 (2004). https://doi.org/10.1002/ ett.982 6. Choi, S.W., Choi, S.S., Lee, H.H.: RS decoder architecture for UWB. 8th Int. Conf. Adv. Commun. Technol. ICACT 2006-Proc., vol. 1, pp. 805–808 (2006). https://doi.org/10.1109/ icact.2006.206086 7. Elghayyaty, M., et al.: Performance comparison of new designs of chien search and syndrome blocks for BCH and Reed Solomon codes. Int. J. Commun. Networks Inf. Secur. 12(2), 235–241 (2020). https://doi.org/10.17762/ijcnis.v12i2.4562 

### PDF 第 7 页

8. Elghayyaty,M.,Hadjoudja,A.,ElMahjoub,C.,Mouhib,O.,ElHabti,A.:Threeparallelization syndrome block for reed solomon code RS (255, 239) used in digital video broadcasting DVB- T. In: ACM Int. Conf. Pro-ceeding Ser., vol. Part F148154 (2019). https://doi.org/10.1145/ 3320326.3320388 9. Elghayyaty, M., Wahbi, A., El Habti El Idrissi, A., Mouhib, O., Hlou, L., Hadjoudja, A.: Conception and hardware minimization of a new chien search block for reed Solomon codes with implementation on Fpga card. ARPN J. Eng. Appl. Sci. 15(11), 1248–1254 (2020) 10. Mohamed Elghayyaty, A.H., El Habti El Idrissi, A., Mouhib, O., Wahbi, A.: Design, opti- mization and simulation of a new decoder for reed Solomon and bch codes using the new syndromes block. Adv. Sci. Technol. Eng. Syst. J. 8(1), 38–43 (2023) 11. Liu, Z., Wang, X., Liu, L., Ye, F., Ren, J.: RS (23, 17) decoder for UWB, pp. 918–921 (2007) 12. Wahbi, A., El Idrissi, A.E.H., Elghayyaty, M., Hadjoudja, A., Bensassi, B., Hlou, L.: A new embedded chien search block for reed-Solomon (RS) codes based on factorization of error locator polynomial. In: 2020 Int. Conf. Intell. Syst. Comput. Vision, ISCV 2020 (2020). https://doi.org/10.1109/ISCV49265.2020.9204314 13. Tan, L., Jiang, J.: Digital Signal Processing: Fundamentals and Applications, Second Edition (2013). https://doi.org/10.1016/C2011-0-05250-X 14. Sanvicente, E.: Underst. Error Control Coding. (2019). https://doi.org/10.1007/978-3-030- 05840-1 15. Aravind, A.N., Anandi, V., Mirji, B., Pramod, R.: Optimizing chien search in BCH decoder. In: 2016 IEEE Int. Conf. Recent Trends Electron. Inf. Commun. Technol. RTEICT 2016 - Proc., vol. 0, no 5, pp. 422–425 (2017). https://doi.org/10.1109/RTEICT.2016.7807855 

