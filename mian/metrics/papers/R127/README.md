# Hardware implementation of the Reed-Solomon decoder

[PDF](../../../references/RS/R127-2010.pdf) · SHA-256 25ff7bbe2a4092cdb2a96175450cd5a54290f1d1cd3bc8d79073ccc7e931a95a

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

J .B1ernat* T.Serafin and W. Kulikowsk1

### PDF 第 1 页

and it is linear code words vector polynomal v(x) 0f the received word v.

### PDF 第 1 页

roots 0f the vector polynomal v(x) and so all syndromes

### PDF 第 1 页

are O'S. ln an opposite case v=c+e and then 2t syndromes

### PDF 第 1 页

lmplementation 0f encodmg and decodmg procedure.

### PDF 第 1 页

distance and the code length ln the will e(x)= YI 无 + Y2 无 + + 攴

### PDF 第 1 页

RS code with 之 5 whlch can correct more than 2 errors where denote locauons and 塢

### PDF 第 1 页

and 乃 is the primltive element 0f the GF(Y) i.e. such

### PDF 第 1 页

element that (2m—I) is its lowest power whlch equals l.

### PDF 第 2 页

most t. Then 0 ） = YQ and (: 丫 ） = YA where 7 is

### PDF 第 2 页

search, since only 理 different values 0f X are possible) and

### PDF 第 2 页

and error magnitude polynomal Q(x) = A(x)S(x)modx2t ： Y x

### PDF 第 3 页

Figure 2.  Calculation of error-magnitude polynomial Ω(x)   and the step-wise quotients Qi(x)  

### PDF 第 3 页

The next part of the decoder is the module to produce  error-locator polynomial. For the double-error correcting  code according to (14) we obtain that Λ(x)=Q1(x) Q0(x)+1.  Eventually, the circuit is quite simple and may be built as  a little expansion of the unit shown on Figure 2 \[2\]   For the case of multiple-error correcting such a module  should be designed separately. According to (14) there is  necessary to use a register to store the partial factor Li(x),  

### PDF 第 3 页

V.  FINAL REMARKS  The modules presented in the paper have been designed  and fully tested for the RS(15,7) code, correcting triple- errors.   

### PDF 第 3 页

\[1\]  R.E. Blahut, Algebraic Codes for Data Transmission, Cambridge  University Press, 2003  \[2\]  C.K.P. Clarke, Reed-Solomon Error Correction, BBC R&D White  Paper No 031, July 2002  \[3\]  D.R.Hankerson,  D.G.Hoffman,  D.A.Leonard,  C.C.Lindner,  K.T.Phelps,  C.A.Rodger,  J.R.Wall,  Coding  Theory  and  Cryptography. The Essentials, Marcel Dekker Inc., New York- Basel, 2000 (2nd edition, revised and expanded)  

