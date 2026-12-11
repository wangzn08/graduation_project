# Reed-solomon decoder hardware implementation for DVB-S receiver

[PDF](../../../references/RS/R143-2013.pdf) · SHA-256 31bf17d6fb392cf6d4a2bd61894c01544dec374e9350ec0674ac09e9ea116e26

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Abstract—In this paper, a shortened Reed-Solomon decoder (n=204, k=188) is simulated using MATLAB and Maple programs within Digital Video Broadcasting – Satellite standards. Then, it is modelled and its hardware is implemented regarding to speedy, ﬂexible, and straightforward production on FPGA using VHDL. Due to speed, ﬂexibleness, and easy fabrication, the cellular-array multiplication method is used for the commonly used arithmetic operation, ﬁnite ﬁeld multiplication. Reformulated inverse-free Berlekamp-Messey Algorithm, capable of high speed and low complexity, is implemented succesfully for key equation solver unit. 

### PDF 第 2 页

Sayısal devrelerle tasarlanması gereken hücre yapısı, 2 adet D-ﬂipﬂop, 8 bitlik XOR kapısı ve sonlu alan çarpıcısın- dan olu¸smaktadır. Bu bile¸senlerden en önemlisi sonlu alan çarpıcısıdır. 

### PDF 第 4 页

Hata genli˘gi ölçüldü˘günde hata düzeltici blok sonlu giri¸s sonlu çıkı¸s (SGSÇ) blo˘gunda bekletilen kod sözcü˘günü alır ve orijinal mesaj dizisiden elde edilen hata konumlarında ölçülen uygun hata genlikleri ile XOR i¸slemini yerine getirir (12). 

### PDF 第 4 页

Bütün devre ele alındı˘gında en hızlı saat frekansı 427.497 MHz’dir. Buna göre bir RS kod çözme i¸slemi, 0.99 µsn’de gerçeklenir. 

### PDF 第 4 页

Slice Register Slice LUTs Frekans (MHz) RS 982 2782 427.497 \[17\] 379 \[18\] 150 \[19\] 118 

### PDF 第 4 页

Devre Xilinx ﬁrmasının üretti˘gi Virtex-6 FPGA üzerinde 982 slice register ve 2782 slice LUT alan kaplamaktadır. Bütün devre en hızlı saat frekansı 427.497 MHz’dir. RS kod çözme i¸slemi, 0.99 µsn’de gerçeklenirken, i¸s/zaman oranı 3.419 Gb/s’dir. 

### PDF 第 4 页

\[1\] A Guideline for the Use of DVB Speciﬁcations and Standards, DVB Document A020 Rev. 1, May 2000. \[2\] ETSI EN 300 421 v 1.1.2,"Digital Video Broadcasting (DVB); Fram- ingstructure, channel coding and modulation for 11/12 GHz satellite services", 1997. \[3\] S. G. Wilson, Digital Modulation and Coding, Prentice-Hall Inc., Upper Saddle River, 1996. \[4\] S. B. Wicker and V. K. Bharagava,Reed-Solomon Codes and Their Applications, IEEE Press, New York, 1994. \[5\] B. A. Laws and C. K. Rushforth. "A cellular-array multiplier for GF(2m)", IEEE Transactions on Computers,pp. 1573-1578, December, 1971. \[6\] D. V. Sarwate and N. R. Shanbhag. "High-speed architectures for Reed- Solomon decoders", IEEE Transactions on Very Large Scale Integration (VLSI) Systems, pp. 641–655, 2001. \[7\] C. K. P. Clarke, Reed-Solomon error correction, R&D White Paper, WHP 031, July 2002. \[8\] L. Batina, S. B. Ors, B. Preneel and J. Vandewalle, “Hardware Archi- tectures for Public Key Cryptography”, Elsevier Science Integration, the VLSI Journal, issue 34, pages 1-64, 2003. \[9\] E. R. Berlekamp, Algebraic Coding Theory, New York: McGraw-Hill, 1968. (revised ed.—Laguna Hills, CA: Aegean Park, 1984). \[10\] R. E. Blahut, Theory and Practice of Error-Control Codes, Reading, MA: Addison-Wesley, 1983. \[11\] H. Lee, “High-Speed VLSI Architecture for Parallel Reed-Solomon Decoder", IEEE Trans. on VLSI Systems, Vol. 11, No.2, pp. 288-294, April 2003. \[12\] J. H. Baek and M. H. Sunwoo, “New Degree Computationless Modiﬁed Euclidean Algorithm and Architecture for Reed-Solomon Decoder”, IEEE Trans. on VLSI Systems, Vol.14, No.8, pp. 915-920, Aug. 2006. \[13\] J. Park, K. Lee, C. S. Choi and H. Lee, "High-speed low-complexity Reed-Solomon decoder using pipelined Berlekamp-Massey algorithm", SoC Design Conference (ISOCC), 2009 International, pp. 452-455, 22- 24 Nov. 2009. \[14\] K. Seth, K. N. Viswajith, S. Srinivasan and V. Kamakoti, “Ultra Folded High-Speed Architectures for Reed- Solomon Decoders”, in Proceedings of the 19th International Conference on VLSI Design (VLSID’06), 2006. \[15\] B. Ganesh and D. Muralidharan, "Efﬁcient VLSI Architecture for Low Complexity Parallel Reed Solomon Decoder", European Journal of Scientiﬁc Research, Vol.73, March 2012. \[16\] B. Yuan, L. Li and Z. Wang, “Area-Efﬁcient Reed-Solomon Decoder Design for 10-100Gb/s Applications”, IEEE Int. Symp. Circ. and Syst. (ISCAS’2009), pp. 2681-2684, May 2009. \[17\] Xilinx, Reed-Solomon (RS) Decoder v7.1, 2011. \[18\] ASICS World Services, LTD.,Reed Solomon Decoder IP Core,2008. \[19\] VXL Technologies Ltd., Reed-Solomon (RS) Codec, 2009. 

