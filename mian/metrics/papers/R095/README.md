# Architecture for a smart Reed-Solomon decoder

[PDF](../../../references/RS/R095-0.pdf) · SHA-256 b163ca1a6053a1cdb4117c5ae6e8c5d610f00c16038e6b57a3cb10a68a5ae7b8

共 2 个表格区域、15 行、4 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R095-P003-F01 · PDF 第 3 页 · Table 1

Table 1:

[原表](R095-P003-F01.png) · 提取方式 pdf_text

| 行号 | where a is the root of GF(8). Consider the transniission of an | 列2 | 列3 |
| --- | --- | --- | --- |
| R095-P003-F01-R001 |  | ( 4 ~ a6 ~ d a6 xsrxl= | or2 0 o o |
| R095-P003-F01-R002 | RS(7,3,5) codeword in which two errors occur, the first one of |  | 0 1 ~ |

## R095-P004-F01 · PDF 第 4 页 · Table 2

Table 2: Sequence of computation -

[原表](R095-P004-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R095-P004-F01-R001 | rtiultiplied CL’ |
| R095-P004-F01-R002 | mullipiies, and are delayed by 1 cycle in (d). the output of the |
| R095-P004-F01-R003 | register D. That mans that data in (m) are miitipkd by X mI- |
| R095-P004-F01-R004 | ative to data in (d). Thus, data in the output (0) are the sum of |
| R095-P004-F01-R005 | the data going through (d) and (m). namely h r r r \[ , and |
| R095-P004-F01-R006 | Rq\[Xl. |
| R095-P004-F01-R007 | Table 2: Sequence of computation - |
| R095-P004-F01-R008 | In this table, the light grey is used for the coefficient of 9, |
| R095-P004-F01-R009 | whiie dark grey are for the coefficients of X‘$ and above, i.e. |
| R095-P004-F01-R010 | dummy coefficients since operations are modulo p. |
| R095-P004-F01-R011 | The PE of the Euclid algorithm described in \[6\] has been |
| R095-P004-F01-R012 | niodilfed slightly to perform dso iterations of type a. A design |
| R095-P004-F01-R013 | of this RS decoder using VHDL synthesis gives an additional |

## 正文指标与公式原文

### PDF 第 1 页

The well known Reed-Solomon (RS) codes are usually  used for forward error and/or erasure corrections \[I-41.  Nevertheless, they can also be eEficiently used as a simple  check code for some other applications (wireless LAN for  example), with an optional capability of error andor era-  sure correction if the result of the correction is suficienriy  reliable. In this paper, the principle of an RS decoder tak-  ing into account information about the reliability of the  received syinbols is presented. it performs one (or more)  efficient decodings that combine correction of errors and  erasures while maintaining an emor control property. The  overall VLSI architecture is described together with the  performance result,.  

### PDF 第 1 页

In section 11, we present the principle of the adaptive  decoding strategy. The decoding process is explained in  section III and finaliy, the systolic Euclid architecture,  modified to perform a combhiation of error and erasure  corrections, is presented in section IV.  

### PDF 第 1 页

Let us consider an RS(n=2”’-1, k, d) Reed-Solomon code  over GF(2’9, with message length ti, number of informa-  tion symbols k and minimum Hamming distance d = IZ + l  - k. Let r be the number of redundant symbols, i.e. r = n -  k. = d -  1.  

### PDF 第 1 页

Each of the r redundant symbols can be considered as a  token during the decoding process. The correction of an  erasure (a nondetected symbol) needs one token while the  correction of a mistake needs two tokens (one for the posi-  tion, one for the value). Thus, the correction of any set of U  emwres and b errors with a -+ 28 I r can be made. The c  

### PDF 第 1 页

The choice of (U, 8, c) is based on the probability F, of  mis-correction (message accepted with errors after conec-  tion) and the distribution of the rdiabilities of the received  symbols. Once the decoding process is finished, an a pos-  teriori evaluation of the corrected code-word is performed  in order to reject codewords with non-consistent COK~C-  tion. A non consistent correction can be the correction of a  symbol received with a high reliabitity, or, more generally,  a correction where the “distance” between the received  symbol and the corrected one is above a given threshold.  

### PDF 第 1 页

The distribution (I) of Fig. I leads to (a, b, c) = (I ,1, I)  and K = (41 to correct the erasure (synibol 4, which has a  probability of error greater than IO-’) and one possible  rnisQke for one of the 3 synibols with a probabiiity of  

### PDF 第 2 页

error of  (i.e. symbols 0, 1 and 5). If, for example, an error  

### PDF 第 2 页

Distribution (11) of Fig. 1 leads to (a, 6, c) = (2,0,2) and  M={4,5 1. Xnded, €or the case of two errors among the sym-  

### PDF 第 2 页

bols of reliability IO", the correction of two erasures and one  error ((a, b, c) = (2, I, 0)) leads to a mis-correction.  

### PDF 第 2 页

Rb,\[X\] = x'  (8)  Let K = (ki, i=l..a) be the set of known erasure positions and  U = { u j  j = l  ..b) the set of unknown error positions. The loca-  tor polynomial h\[X\] is defined by  

### PDF 第 2 页

Then, the next Z.!Y  steps are a classical Euclid's algorithm.  Each iteration aims to decrease the degree of &\[XI (or Rb\[Xj)  by one while increasing the degree of  (or U \[ W )  by one,  and this by linearly combining the equatioiis (E,) and (Eh) as  explained in \[4\].  

### PDF 第 2 页

After 26 iterations, if deg(Ra\[W) < a f b, the decoding pro-  cess is considered as successful. Error positions and error and  erasure magnitudes are deduced from (6). Otherwise, the  decoding fails and the message is not accepted.  

### PDF 第 3 页

cient ofthe highest order (here x3)  and the leftmost coefficient  the coefficient of J?.  One can verify that, with the decoding equation (6), ti,e elTOr  polynomial can be reconstructed.  

### PDF 第 4 页

Table 2 shows &e data going though paths (i), (m), (d) and  (0) of figure 3. The input (i) is the concatenation of polyno-  mid ( h o \[ X \] ,  IcnOijCl) (see Tabie I j, from the highest coeffi-  cient of Rn”\[X\] to the lowest coefficient of ho\[m.  Those two  

### PDF 第 4 页

putynomiats -rue rtiultiplied by CL’ in (m), liie output of the  mullipiies, and are delayed by 1 cycle in (d). the output of the  register D. That mans that data in (m) are miitipkd by X mI-  ative to data in (d). Thus, data in the output (0) are the sum of  the data going through (d) and (m). namely h r r r \[ ,  and  Rq\[Xl.  

### PDF 第 4 页

In this table, the light grey is used for the coefficient of 9,  whiie dark grey are for the coefficients of X‘$ and above, i.e.  dummy coefficients since operations are modulo p.  

### PDF 第 4 页

hardware cost of 20%, including control processes and man-  agement of the polynomial degree.  v. CONCLUSION  

### PDF 第 4 页

In this paper, we have presented the basics of an adaptive  Reed-Soilomon decoder architecture. We have modified the  classical decoder architecture to allow the correction of any  set of n errors. 0 erasures, while keepins c = I- - (U +2b! con-  trol symbols. The decoding strategy combined with the a pos-  teriori evaluation of the decoding result gives significant  improvement on the erasure&error correction and control  check capabilities of the code. It allows to emulate a decoding  process with a total amount of “virtual” redundant symbols r‘  greater than I:  

### PDF 第 4 页

The additional hardware cost for the decoding process (Le.,  Euclid‘s algorithm) is 20%. The hardware cost of the “decod-  ing strategy” and “final decision” depend on the type of reIi-  ability of the received syinbols (from 8 simple scalar to a  complete matrix of pairwise probabilities) and the require-  ment of rile application.  

### PDF 第 4 页

\[I\] K. Suiighoon, S. Hyunchul, “An area-effichit VLSl architecture  of a Reed-Solomon decoder/encoder for digitai VCRs”. IEEE  Trans. un Consumer Eiezlronics, voi, 43, n”4, Nov. 1997, pp.  

### PDF 第 4 页

\[5\] R.J. McEliece, ‘The theory of information and coding: a mathe-  matical framework for communication”, Reading, MUS.: Addi-  son-Wesley Pub. Co., Sene “Encyclopedjti of mniliernaiics arid  its applications”, 1977  IS\] M. Shao, T.K. Trumg, “A ‘lLS1 design OT a pipelhe Reed-  Soloilion decoder”, IEEE Trms. on Compilkrs, vol C-34,  n*5,  

