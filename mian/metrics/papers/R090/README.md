# Inverterless Cauchy Cells for a Systolic Reed-Solomon Encoder

[PDF](../../../references/RS/R090-0.pdf) · SHA-256 759742e60d55b5aeee848b0c4cd7507cd8ea9454d21ee602cff8f8127c9decf6

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Consider an (n, k )  Reed-Solomon (RS) code of length n = q - 1  and redundancy r = n - IC over the finite field GF(q). The usual  implementation of the RS encoder consists of an T stage feedback  shift register \[1\]. In some very high speed applications, the presence  of the accompanying global feedback path restricts the speed of the  encoder.  Recently, Seroussi has proposed an architecture for the RS en-  coder \[a\]. Unlike the usual implementation of the RS encoder,  Seroussi’s architecture does not require any global feedback path.  Furthermore, the architecture is of systolic type and has modular a  structure- it consists of one pre-processing cell and T Cauchy cells  \[2\]. This modularity feature of the encoder makes it suitable for  hardware implementation.  The circuit complexity of Seroussi’s RS encoder depends essen-  tially on the Cauchy cells. Each Cauchy cell computes one parity  symbol for the RS code and contains one parallel type divider for  the finite field GF(q). Unfortunately, the realization of a divider is  much more complicated than that of a multiplier 131. Let M de-  note the circuit complexity of a parallel type multiplier of GF(q),  where q = pm, p is prime and m is a nonzero positive integer. Then  the circuit complexity of a modular parallel divider is, in general,  O(mM) and that of Seroussi’s RS encoder is O(rmM).  In this paper, we extent Seroussi’s work. It is shown here that  the Cauchy cell can be implemented without any divider.  The  proposed Cauchy cell also has a shorter logic path and yields an  RS encoder which has a circuit complexity O(rM).  Let cy,  cy’,  ...,cy’-’  be the roots of the RS code where (Y is  a primitive element of GF(q). In systematic form, the generator  matrix of the RS code can be written as  

### PDF 第 1 页

where I is the k x IC identity matrix and A is a k x T matrix where  the matrix elements belong to GF(q). A is called a Cauchy matrix  and its elements are given as follows \[2\]:  

### PDF 第 1 页

Consider the codeword (do, d l ,  ..., dk-1, PO, PI, ..., p?-~),  where d; (i = 0, 1, . . I ,  IC - 1) and p; (i = 0, 1, . . . , r - 1) are the  data and parity symbols, respectively. For 0 5 i 5 IC - I, 0 5 j 5  r - 1, let  

### PDF 第 1 页

with Boj = 1 and Ro,j = 0. Then it can be shown that  

### PDF 第 1 页

As the computation of R;+l,j (0 5 i 5 k - 1, 0 5 j 5 T - 1)  requires only multiplication and addition operations, the Cauchy  cells, each of which computes one parity symbol, can be designed  without any divider/inverter.  The computation of diu; in (3) is done in the pre-processing cell  of the RS encoder, and one Cauchy cell can recursively compute  one parity symbol with two multiplications and two additions in  each time step. However, the multiplications can be performed in  parallel resulting in a logic path consisting of one multiplier and two  adders. This logic path is shorter than that of \[2\] which consists of  one divider and two adders.  

### PDF 第 1 页

\[31 M. A. Hasan and V. K. Bhargava, “Bit-serial systolic divider  and multiplier for GF(2“),” IEEE Trans. Comput., pp. 972-  980, Aug. 1992.  

