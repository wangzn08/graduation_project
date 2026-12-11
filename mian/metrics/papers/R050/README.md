# Novel Formulations of M-Term Overlap-Free Karatsuba Binary Polynomial Multipliers and Their Hardware Implementations

[PDF](../../../references/POLY_GF/R050-2023.pdf) · SHA-256 59b98d1eec9310af59ea3085922d83eb5060a8eb2f67d9958e1355f73bbb7744

共 14 个表格区域、177 行、139 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R050-P003-T01 · PDF 第 3 页 · Table I

TABLE I

[原表](R050-P003-T01.png) · 提取方式 ocr

| 行号 | 列1 | M-Term | TABLEI L M-TERM KM-BASED MULTIPLIERS AND THE PARTIALPRODUCTS REQUIRED Number of Partial Products(K) |
| --- | --- | --- | --- |
| R050-P003-T01-R001 |  | 5 | 15 |
| R050-P003-T01-R002 |  | 6 | 21 |
| R050-P003-T01-R003 |  | 7 | 28 |
| R050-P003-T01-R004 |  | 8 | 36 |
| R050-P003-T01-R005 |  | 9 | 45 |
| R050-P003-T01-R006 |  | 10 | 55 |
| R050-P003-T01-R007 |  | 11 | 66 |
| R050-P003-T01-R008 |  | 12 | 78 |
| R050-P003-T01-R009 |  | 13 | 91 |

## R050-P003-F01 · PDF 第 3 页 · Table II

Table II presents the partial products required to compute

[原表](R050-P003-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P003-F01-R001 | C. M-Term KM-Based Multipliers |
| R050-P003-F01-R002 | In this section, detailed characterizations of traditional |
| R050-P003-F01-R003 | M-term KM for M = 5–8 are presented. Although the |
| R050-P003-F01-R004 | traditional M-term KM can be described above M = 8, |
| R050-P003-F01-R005 | for the purpose of theoretical and hardware analyses, M |
| R050-P003-F01-R006 | is characterized up to 8. As guided by Bernstein \[25\] and |
| R050-P003-F01-R007 | Weimerskirch and Paar \[26\], five-, six-, seven-, and eight-term |
| R050-P003-F01-R008 | KM are classified into partial products and reconstruction for |
| R050-P003-F01-R009 | the operand of A and B. |
| R050-P003-F01-R010 | According to \[26\], Table I presents the number of partial |
| R050-P003-F01-R011 | products required to compute the multiplication using different |
| R050-P003-F01-R012 | M-term KM where M = 5–13. |
| R050-P003-F01-R013 | Table II presents the partial products required to compute |
| R050-P003-F01-R014 | the multiplication using M-term KM where M = 5–8 for |
| R050-P003-F01-R015 | different operand sizes of n. Here, for simplicity and demon- |

## R050-P004-T01 · PDF 第 4 页 · Table II

TABLE II

[原表](R050-P004-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P004-T01-R001 | TERMKMINTERMSOFRECURSIVEPRODUCTSANDRECONSTR |
| R050-P004-T01-R002 | ON.THETWOINPUTPOLYNOMIALSAREDENOTEDASA |
| R050-P004-T01-R003 | A0,...,AM-1AND B=B0,...,BM-1.Pk REPRESENT THEPAR- |
| R050-P004-T01-R004 | TIAL PRODUCTS |
| R050-P004-T01-R005 | M-Term Partial Products(K) |
| R050-P004-T01-R006 | Po = A0.B0,P1 = A1.B1, P2 = A2.B2, |
| R050-P004-T01-R007 | P3 = A3.B3,P4 = A4.B4, |
| R050-P004-T01-R008 | P5 =(Ao+A1).(Bo+B1),P6 =(Ao+A2).(Bo+B2), |
| R050-P004-T01-R009 | 5 P7 = (A0+A3).(Bo+B3),P8 = (Ao+A4).(B0+B4), |
| R050-P004-T01-R010 | P9 = (A1+A2).(B1+B2),P10 =(A1+A3).(B1+B3), |
| R050-P004-T01-R011 | P11 = (A1+A4).(B1+B4),P12 =(A2+A3).(B2+B3), |
| R050-P004-T01-R012 | P13 = (A2+A4).(B2+B4),P14 = (A3+A4).(B3+B4) |
| R050-P004-T01-R013 | Po = Ao.B0, P1 = A1.B1, P2 = A2.B2, |
| R050-P004-T01-R014 | P3 = A3.B3,P4 = A4.B4,P5 = A5.B5, |
| R050-P004-T01-R015 | P6 =(A0+A1).(Bo+B1),P7 =(Ao+A2).(Bo+B2), |
| R050-P004-T01-R016 | Pg =(Ao+A3).(Bo+B3),P9 =(Ao+A4).(B0+B4), |
| R050-P004-T01-R017 | 6 P10 = (A0+A5).(Bo+B5),P11 = (A1+A2).(B1+B2), |
| R050-P004-T01-R018 | P12 = (A1+A3).(B1+B3), P13 = (A1+A4).(B1+B4), |
| R050-P004-T01-R019 | P14 =(A1+A5).(B1+B5),P15 =(A2+A3).(B2+B3), |
| R050-P004-T01-R020 | P16 = (A2+A4).(B2+B4),P17 =(A2+A5).(B2+B5), |
| R050-P004-T01-R021 | P18=(A3+A4).(B3+B4),P19 =(A3+A5).(B3+B5), |
| R050-P004-T01-R022 | P20 = (A4+A5).(B4+B5) |
| R050-P004-T01-R023 | Po = A0.B0,P1 = A1.B1,P2 = A2.B2, |
| R050-P004-T01-R024 | P3=A3.B3,P4=A4.B4,P5=A5.B5, |
| R050-P004-T01-R025 | P6 = A6.B6, |
| R050-P004-T01-R026 | P7 = (Ao+A1).(Bo+B1),P8 = (Ao+A2).(Bo+B2), |
| R050-P004-T01-R027 | 7 P9 = (A0+A3).(B0+B3),P10 =(A0+A4).(Bo+B4), |
| R050-P004-T01-R028 | P11 =(Ao+A5).(Bo+B5),P12 =(A0+A6).(Bo+B6), |
| R050-P004-T01-R029 | P13 = (A1+A2).(B1+B2),P14 = (A1+A3).(B1+B3), |
| R050-P004-T01-R030 | P15 = (A1+A4).(B1+B4), P16 =(A1+A5).(B1+B5), |
| R050-P004-T01-R031 | P17 =(A1+A6).(B1+B6),P18 =(A2+A3).(B2+B3), |
| R050-P004-T01-R032 | P19 = (A2+A4).(B2+B4), P20 = (A2+A5).(B2+B5), |
| R050-P004-T01-R033 | P21 = (A2+A6).(B2+B6),P22 =(A3+A4).(B3+B4), |
| R050-P004-T01-R034 | P23 =(A3+A5).(B3+B5),P24 =(A3+A6).(B3+B6), |
| R050-P004-T01-R035 | P25 =(A4+A5).(B4+B5),P26 =(A4+A6).(B4+B6), |
| R050-P004-T01-R036 | P27 = (A5+A6).(B5+B6) |

## R050-P005-F01 · PDF 第 5 页 · Table III

TABLE III

[原表](R050-P005-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P005-F01-R001 | THIRUMOORTHI et al.: NOVEL FORMULATIONS OF M-TERM OVERLAP-FREE KARATSUBA BINARY POLYNOMIAL MULTIPLIERS 1513 |
| R050-P005-F01-R002 | TABLE III |
| R050-P005-F01-R003 | RECONSTRUCTIONS REQUIRED TO PERFORM THE TRADITIONAL M-TERM KM FOR ANY GIVEN OPERAND SIZE OF n. C DENOTES THE PRODUCT OF |
| R050-P005-F01-R004 | THE INPUT OPERANDS A AND B AND THE P0, P1, . . . , PK IS THE PARTIAL PRODUCT REQUIRED FOR APPROPRIATE SPLITTING METHODS |

## R050-P005-T01 · PDF 第 5 页 · Table IV

TABLE IV

[原表](R050-P005-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P005-T01-R001 | TABLEIII |
| R050-P005-T01-R002 | CONSTRUCTIONSREQUIREDTOPERFORMTHE TRADITIONALM-TERMKMFORANYGIVEN OPERANDSIZE OFn.CDENOTESTHEPRODUCT |
| R050-P005-T01-R003 | THEINPUT OPERANDS A AND B AND THE Po,P1,...,PK IS THE PARTIAL PRODUCT REQUIRED FOR APPROPRIATE SPLITTING METHODS |
| R050-P005-T01-R004 | M-TermFunctions Reconstruction and their Complexities |
| R050-P005-T01-R005 | 5 C5km = \[Po + P1xn/5 + P2x2n/5 + P3x3n/5 + P4X4n/3\]\[1 + Xn/5 + x2n/5 + x3n/5 + X4n/5\] + \[P5+ |
| R050-P005-T01-R006 | Pe Xn/5\]xn/6 + \[Pz + P9\]X3n/5 + \[Ps + P10\]X4n/5 + P13X6n/5 + P14X7n/5 + \[P11 + P12\]Xn (1) |
| R050-P005-T01-R007 | 6 C6km = \[Po + P1 Xn/6 + P2Xn/3 + P3Xn/2 + P4X2n/3 + PsX5n/6\]\[1 + Xn/6 + Xn/3 + Xn/2 + X2n/3 |
| R050-P005-T01-R008 | +x5n/6\] + Xn/6\[Ps + Pzxn/6 + (Ps + Pi1)xn/3\] + x2n/3\[(Ps + P12) + xn/6(P10 + P13 + P15) + xn/3 |
| R050-P005-T01-R009 | (P14 + P16) + Xn/2(P17 + P18) + P19X2n/3 + P20 X5n/6) (2) |
| R050-P005-T01-R010 | 7 Ckm = \[Po + P1xn/7 + P2X2n/7 + P3X3n/7 + P4x4n/7 + P5X5n/7 + Pex6n/7\]\[1 + xn/7 + x2n/7 |
| R050-P005-T01-R011 | +X3n/7 + X4n/7 + x5n/7 + X6n/7\] + Xn/7 \[P7 + PgXn/7 + (Pg + Pi3)x2n/7\] + X4n /7\[(P10 + P14) |
| R050-P005-T01-R012 | +(P11 + P15 + P18)Xn/7 + (P12 + P16 + P19)X2n/7 + X3n/7 + P26X6n/7 + P27Xn\] (3) |
| R050-P005-T01-R013 | 8 C8km = \[Po + Pi Xn/8 + P2Xn/4 + P3X3n/8 + P4Xn/2 + PsX5n/8 + P6 X3n/4 + P>x7n/8\]\[1 + xn/8 + xn/4 |
| R050-P005-T01-R014 | +x3m/8 + xn/2 + x5n/8 + x3n/4 + x7n/8\] + \[Ps + Pgxn/8\]xn/8 + (P10 + P15)x3n/8\] + (P11 + P16)xn/4 |
| R050-P005-T01-R015 | +(P12 + P17 + P21)x5n /8 + (P13 + P18 + P22)X3n /4 + (P14 + P19 + P23 + P26) X7n/8 + (P20 + P24+ |
| R050-P005-T01-R016 | P27)Xn + (P25 + P28 + P30)X9n/8 + (P29 + P31)X5n/4 + (P32 + P33)X11n/8 + P34 X3n/4 + P35 X13n /8\] (4) |

## R050-P005-T02 · PDF 第 5 页 · Table IV

TABLE IV

[原表](R050-P005-T02.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P005-T02-R001 | TABLE IV |
| R050-P005-T02-R002 | REALIZATION OFSPACEAND TIME COMPLEXITYMETRICS OF TRADITIONALM-TERMKM-BASEDMULTIPLIERS SUCHASAREA ANDDELAYIN TERM |
| R050-P005-T02-R003 | OFTHETOTALNUMBEROFXORANDANDGATESCONSUMPTIONANDCRITICALPATHDELAY |
| R050-P005-T02-R004 | M-Term SpaceComplexity Timecomplexity |
| R050-P005-T02-R005 | 5 S(XOR,5 - KM)(n) = 15S(XOR,5 - KM)(n/5) + 64n/5 - 22, (5) D(5-KM)(n) = 7D+D(5-KM)(n/5). (6) |
| R050-P005-T02-R006 | S(AND,5 - KM)(n) = 15S(AND,5 - KM)(n/5). (7) D(5 - KM)(5) = 7D + D. (8) |
| R050-P005-T02-R007 | 6 S(XOR,6 - KM)(n) = 21S(XOR,6 - KM)(n/6) + 45n/3 - 30, (9) D(6 - KM)(n) = 9DΦ + D(6 - KM)(n/6). |
| R050-P005-T02-R008 | (10) |
| R050-P005-T02-R009 | S(AND,6 - KM)(n) = 21S(AND,6 - KM)(n/6). (11) D(6 - KM)(6) = 9D + D. (12) |
| R050-P005-T02-R010 | 7 S(XOR,7 - KM)(n) = 28S(XOR,7 - KM)(n/7) + 120n/7 - 39, (13) D(7 - KM)(n) = 10D + D(7 - KM)(n/7). |
| R050-P005-T02-R011 | (14) |
| R050-P005-T02-R012 | S(AND,7 - KM)(n) = 28S(AND,7 - KM)(n/7). (15) D(7 - KM)(7) = 10D + D. (16) |
| R050-P005-T02-R013 | 8 S(XOR,8 - KM)(n) = 36S(XOR,8 - KM)(n/8) + 77n/4 - 49, (17) D(8 - KM)(n) = 12D + D(8 - KM)(n/8). |
| R050-P005-T02-R014 | (18) |
| R050-P005-T02-R015 | S(AND,8 - KM)(n) = 36S(AND,8 - KM)(n/8). (19) D(8 - KM)(8) = 12D + D∞. (20) |

## R050-P005-F02 · PDF 第 5 页 · Table V

Table V presents the reconstruction signals required to

[原表](R050-P005-F02.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P005-F02-R001 | between higher and lower bound of the array is X M exponents |
| R050-P005-F02-R002 | (in this case X5). Algorithm 1 yields five arrays of bit length |
| R050-P005-F02-R003 | 2 for A and B. |
| R050-P005-F02-R004 | B. Stage II: New Reconstruction |
| R050-P005-F02-R005 | Table V presents the reconstruction signals required to |
| R050-P005-F02-R006 | compute the OFKM for M-term where M = 5–8. The |
| R050-P005-F02-R007 | partial products P0, P1, . . . , PK are given in Table II. For |
| R050-P005-F02-R008 | demonstration purposes, we have given the reconstruction |
| R050-P005-F02-R009 | signals for the operand size of n = 2 M. Five-term OFKM |
| R050-P005-F02-R010 | has 15 partial products. When the exponent X5 is powered |
| R050-P005-F02-R011 | with the existing split operation, the new split operands |
| R050-P005-F02-R012 | will be (A0, A5), (A1, A6), (A2, A7), (A3, A8), and (A4, A9). |
| R050-P005-F02-R013 | For simplicity, 10 bit is considered as the input operand |
| R050-P005-F02-R014 | size n, hence the output product will be 19 bits \[X18 |

## R050-P006-F01 · PDF 第 6 页 · Table V

TABLE V

[原表](R050-P006-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R050-P006-F01-R001 |  | 1514 IEEE TRANSACTIONS | ON VERY LARGE SCALE INTEGRATION (VLSI) SYSTEMS, VOL. 31, | NO. 10, OCTOBER | 2023 |

## R050-P006-T01 · PDF 第 6 页 · Table VI

TABLE VI

[原表](R050-P006-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P006-T01-R001 | PROPOSEDRECONSTRUCTIONSREQUIREDTOPERFORMTHEM-TERMOFKMFOROPERANDSIZEOFn=2MWHEREMISTHENUMBEROFPARTS |
| R050-P006-T01-R002 | INTO WHICH THE INPUT OPERANDS ARE SPLIT.C DENOTES THE PRODUCT OF THE INPUT OPERANDS A AND B AND Po,P1,...,Pn IS THE |
| R050-P006-T01-R003 | PARTIAL PRODUCT REQUIRED FOR APPROPRIATE SPLITTING METHODS. THE TWOINPUT POLYNOMIALS ARE DENOTED AS A AND B |
| R050-P006-T01-R004 | PO,P1,...,PnREPRESENTTHEPARTIALPRODUCTSFROMTABLEI1 |
| R050-P006-T01-R005 | M-Term Overlap-FreeReconstruction |
| R050-P006-T01-R006 | C5ofkm = Po + X5\[P1 + P2 + P3 + P4 + P11 + P12\] + X\[(Po + P1 + Ps) + x5(P2 + P3 + P4 + P13)\] + X2\[(Po + P1 + P2 + P6) |
| R050-P006-T01-R007 | 5 +X5(P3 + P4 + P14)\] + X3\[(Po + P1 + P2 + P3 + P7 + Pg) + X5 P4\] + X4\[Po + P1 + P2 + P3 + P4 + P8 + P10\] (21) |
| R050-P006-T01-R008 | C6ofkm = Po + X6\[P1 + P2 + P3 + P4 + P5 + P14 + P16\] + X\[(Po + P1 + P6) + X6(P2 + P3 + P4 + Ps + P17 + P18)\] + X2 |
| R050-P006-T01-R009 | 6 \[(Po + P1 + P2 + P7) + X6(P3 + P4 + P5 + P19)\] + X²\[(Po + P1 + P2 + P3 + Pg + P11) + X6(P4 + P5 + P20)\]+ (22) |
| R050-P006-T01-R010 | X4\[(Po + P1 + P2 + P3 + P4 + P9 + P12) + X6 P5\] + x\[Po + P1 + P2 + P3 + P4 + P5 + P10 + P13 + P15\] |
| R050-P006-T01-R011 | C7ofkm = Po + X7\[P1 + P2 + P3 + P4 + Ps + P6 + P17 + P20 + P22\] + X\[(Po + P1 + Pz) + X7(P2 + P3 + P4 + P5 + P6 + P21 |
| R050-P006-T01-R012 | 7 +P23)\] + X²\[(Po + P1 + P2 + Ps) + X7(P3 + P4 + P5 + P6 + P24 + P25)\] + X3\[(Po + P1 + P2 + P3 + P9 + P13) + X7 (23) |
| R050-P006-T01-R013 | (P4 + P5 + P6 + P26)\] + X4\[(Po + P1 + P2 + P3 + P4 + P10 + P14) + X7(P5 + P6 + P27)\] + X5\[(Po + P1 + P2 + P3+ |
| R050-P006-T01-R014 | P4 + P5 + P11 + P15 + P18) + X7 P6\] + X6\[Po + P1 + P2 + P3 + P4 + P5 + P6 + P12 + P16 + P19\] |
| R050-P006-T01-R015 | C8ofkm = Po + X8\[P1 + P2 + P3 + P4 + P5 + P6 + P20 + P24 + P27\] + X\[(Po + P1 + Ps) + X8(P2 + P3 + P4 + P5 + P6 + P |
| R050-P006-T01-R016 | +P25 + P28 P30)\] + X²\[(Po + P1 + P2 + P9) + X8(P3 + P4 + P5 + P6 + P7 + P29 + P31)\] + X3\[(Po + P1 + P2 + P3 P4 |
| R050-P006-T01-R017 | 8 +P5 + P6 + P + P29 + P31)\] + X\[(Po + P1 + P2 + P3 + P10 + P15) + X*(P4 + P5 + P6 + P7 + P32 + P33)\]+ (24) |
| R050-P006-T01-R018 | X4\[(Po + P1 + P2 + P3 + P4 + P11 + P16) + X*(P5 + P6 + P7 + P34)\] + X5\[(Po + P1 + P2 + P3 + P4 + P5 + P12 + P17 |
| R050-P006-T01-R019 | +P21) + X8(P6 + P7 + P35)\] + x6\[(Po + P1 + P2 + P3 + P4 + P5 + P6 + P13 + P18 + P22) + x8 P>\] + X?\[Po + P1+ |
| R050-P006-T01-R020 | P2 + P3 + P4 + P5 + P6 + P7 + P14 + P19 + P23 + P26\] |

## R050-P006-T02 · PDF 第 6 页 · Table VI

TABLE VI

[原表](R050-P006-T02.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P006-T02-R001 | TABLE VI |
| R050-P006-T02-R002 | ROPOSEDSPACEANDTIMECOMPLEXITYMETRICSFOR THE n-BITM-TERM OFKM-BASEDMULTIPLIERSIN TERMS OF THE TOTALNUMBER OFXO |
| R050-P006-T02-R003 | ANDANDGATESANDCRITICALPATHDELAY |
| R050-P006-T02-R004 | M SpaceComplexity Time complexity |
| R050-P006-T02-R005 | 5 S(XOR,5 - OFKM)(n) = 15S(XOR,5 - OFKM)(n/5) + 64n/5 - 22, D(5 -OFKM)(n) = 6D + D(5 -OFKM)(n/5). |
| R050-P006-T02-R006 | (25) (26) |
| R050-P006-T02-R007 | D(5 -OFKM)(5) = 6D + D. (28) |
| R050-P006-T02-R008 | S(AND,5 -OFKM)(n) = 15S(AND,5-OFKM)AND(n/5). (27) |
| R050-P006-T02-R009 | 6 S(XOR,6 - OFKM)(n) = 21S(XOR,6 -OFKM)(n/6) + 45n/3 - 30, D(6-OFKM)(n) = 8D+D(6-OFKM)(n/6). |
| R050-P006-T02-R010 | (29) (30) |
| R050-P006-T02-R011 | D(6 - OFKM)(6) = 8D + D. (32) |
| R050-P006-T02-R012 | S(AND,6 -OFKM)AND(n) = 21S(AND,6 -OFKM)(n/6). (31) |
| R050-P006-T02-R013 | S(XOR,7 - OFKM)(n) = 28S(XOR,7 -OFKM)(n/7) +120n/7 -39, D(7-OFKM)(n) = 9D+D(7-OFKM)(n/7). |
| R050-P006-T02-R014 | (33) (34) |
| R050-P006-T02-R015 | S(AND,7 - OFKM)(n) = 28S(AND,7 -OFKM)(n/7). (35) D(7 - OFKM)(7) = 9D + D. (36) |
| R050-P006-T02-R016 | 8 S(XOR,8 - OFKM)(n) = 36S(XOR,8 - OFKM)(n/8) + 77n/4 - 49, D(8-OFKM)(n) = 11DΦ+D(8-OFKM)(n/8). |
| R050-P006-T02-R017 | (37) (38) |
| R050-P006-T02-R018 | S(AND,8 - OFKM)(n) = 36S(AND,8 -OFKM)(n/8). (39) D(8 - OFKM)(8) = 11D + D. (40) |

## R050-P009-T01 · PDF 第 9 页 · Table VII

TABLE VII

[原表](R050-P009-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R050-P009-T01-R001 | TABLEVII |
| R050-P009-T01-R002 | ORETICALDELAYDIFFERENCEBETWEENTHEM-TERMKMANDOFKM-BASEDMULTIPLIERSFORNISTRECOMMENDEDOPERANDSIZES |
| R050-P009-T01-R003 | ANDD?AREXORANDANDGATEDELAYS |
| R050-P009-T01-R004 | 5-Term 6-Term 7-Term 8-Term |
| R050-P009-T01-R005 | n KM OFKM KM OFKM KM OFKM KM OFKM |
| R050-P009-T01-R006 | 64 20 D+ D 16 D+ D 21 D+ D 18 D+ D 23 D+ D 20 D+ D 24 D+ D 19 D+ D |
| R050-P009-T01-R007 | 93 20 D+ Dβ 16 D+ D 24 D+ D 20 D+ Dβ 23 D+ D 20 D+ D 27 D+ D 24 D+ D |
| R050-P009-T01-R008 | 128 23 D+ Dβ 18 D+ D 24 D+ D 20 D+ D 26 D+ D 22 D+ D 27 D+ D 24 D+ D |
| R050-P009-T01-R009 | 233 24 D+ D 20 D+ D 30 D+ D 26 D+ D 29 D+ D 24 D+ D 30 D+ D 26 D+ D |
| R050-P009-T01-R010 | 256 27 D+ D@ 22 D+ D 30 D+ D 26 D+ D 29 D+ D 24 D+ D 30 D+ D 26 D+ D |
| R050-P009-T01-R011 | 409 27 D+ D@ 22 D+ D 30 D+ D 26 D+ D 33 D+ D 29 D+ D 36 D+ D 30 D+ D |
| R050-P009-T01-R012 | 512 30 D+ D 24 D+ D 33 D+ D 28 D+ D 33 D+ D 29 D+ D 36 D+ D 30 D+ D |
| R050-P009-T01-R013 | 571 30 D+ D 24 D+ D 33 D+ D 28 D+ D 33 D+ D 29D+D8 36 D+ D 30 D+ D |

## R050-P012-F01 · PDF 第 12 页 · Table VIII

TABLE VIII

[原表](R050-P012-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R050-P012-F01-R001 |  | 1520 IEEE TRANSACTIONS | ON VERY LARGE SCALE INTEGRATION (VLSI) SYSTEMS, VOL. 31, | NO. 10, OCTOBER | 2023 |

## R050-P012-T01 · PDF 第 12 页 · Table IX

TABLE IX

[原表](R050-P012-T01.png) · 提取方式 ocr

| 行号 | 列1 | Operand | Efficient M-Term M-Term LUT | TraditionalM-TermKM Delay(ns) | ADP | TABLE VIII OF LUTS,FPGA DELAY,AND ADP REQUIRED FOR TRADITIONAL M-TERM KM ANDPROPOSED M-TERM OFKM-BASED MUL IMPLEMENTEDONXILINXSPARTAN7FPGA(XC7S10O)USINGXILINXVIVADODESIGNSUITE LUT | ProposedM-TermOFKM Delay(ns) | ADP | LUT% | Percentage Improvements Delay% | ADP% |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R050-P012-T01-R001 |  | 64 | 8-Term 1681 | 6.68 | 11229 | 1602 | 6.63 | 10628 | -4.69 | -0.74 | -5.322 |
| R050-P012-T01-R002 |  | 93 | 8-Term 4300 | 7.03 | 30263 | 4252 | 6.47 | 27527 | -1.11 | -7.96 | -9.040 |
| R050-P012-T01-R003 |  | 128 | 5-Term 7682 | 7.91 | 60772 | 6249 | 6.91 | 43212 | -18.65 | -12.64 | -28.894 |
| R050-P012-T01-R004 |  | 233 |  5-Term 18415 | 9.14 | 168387 | 18977 | 8.13 | 154321 | +3.05 | -11.05 | -8.353 |
| R050-P012-T01-R005 |  | 256 | 8-Term 22494 | 8.40 | 189107 | 22905 | 8.15 | 186767 | +1.82 | -2.98 | -1.237 |
| R050-P012-T01-R006 |  | 409 | 7-Term 57702 | 10.04 | 579674 | 46117 | 8.77 | 404631 | -20.07 | -12.64 | -30.196 |
| R050-P012-T01-R007 |  | 512 | 8-Term 78747 | 10.71 | 843380 | 64814 | 9.43 | 611390 | -17.69 | -11.95 | -27.507 |
| R050-P012-T01-R008 |  | 571 | 8-Term 98306 | 9.52 | 936365 | 86902 | 8.75 | 760914 | -11.60 | -8.08 | -18.737 |

## R050-P012-T02 · PDF 第 12 页 · Table IX

TABLE IX

[原表](R050-P012-T02.png) · 提取方式 ocr

| 行号 | 列1 | 列2 | TABLE IX COMPARISONOFPROPOSEDWORKWITHRELEVANTRESEARCHREGARDINGFPGARESOURCEUTILIZATIONANDDELAYOFTHEMULTIPLIER | 列4 | 列5 | 列6 |
| --- | --- | --- | --- | --- | --- | --- |
| R050-P012-T02-R001 | Operand size | 24 | 233 | 233 | GF(2409) | 8467 |
| R050-P012-T02-R002 | No of LUT Inputs | 4 | 6 | 4 | 6 | 6 |
| R050-P012-T02-R003 | Their work | 360 | 20802 | 6095 | 13581 | 63903 |
| R050-P012-T02-R004 | Our work | 522 | 18977 | 19492 | 31063 | 11232606 |
| R050-P012-T02-R005 | Their work | 12.51 | 8.45 | 86.8 | 80.75 | 1523 |
| R050-P012-T02-R006 | Our work | 10.15 | 8.132 | 14.305 | 19.604 | 12.599 |
| R050-P012-T02-R007 | △ADP % | 21% | 12% | 47.29% | 44.52% |  |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— Novel binary polynomial multipliers have been designed using M-term overlap-free Karatsuba multiplication (OFKM), where M is 5–8. The proposed designs were realized in digital hardware and implemented on field-programmable gate array (FPGA) and the best value of M was selected and presented for common National Institute of Standards and Technology (NIST) operand sizes from 64 to 571 bits. The implemented hardware designs use a hybrid approach that combines a given M-term overlap-free Karatsuba multipliers with two-term split- ting to reduce the need for zero-padding in the final recurrent stages. Compared to the traditional M-term Karatsuba multipli- ers, the proposed overlap-free implementations offer reductions in delay and area-delay product (ADP). The proposed designs also compare favorably to previous implementations of binary polynomial multipliers. Their favorable characteristics make the proposed overlap-free Karatsuba polynomial multipliers viable options for use in cryptographic systems where speed is a significant consideration and hardware resource consumption must be limited. 

### PDF 第 1 页

ANY cryptographic applications such as elliptic curve cryptography (ECC), Rivest–Shamir–Adleman (RSA), and Advanced Encryption Standard (AES) heavily use polyno- mial addition and multiplication \[1\]. Of these two operations, polynomial multiplication is far more complex than poly- nomial addition because of its high area consumption and computationally intense nature \[2\]. Given its substantially higher complexity than other operations in cryptographic sys- tems, binary polynomial multiplication is a limiting operation in terms of both area and speed \[3\], \[4\], \[5\]. Some of the well-known cryptographic schemes in ECC that uses these multipliers are elliptic-curve Diffie–Hellman (ECDH), elliptic curve integrated encryption scheme (ECIES), and elliptic curve digital signature algorithm (ECDSA) \[6\], \[7\], \[8\]. 

### PDF 第 1 页

Manuscript received 1 March 2023; revised 18 May 2023 and 5 July 2023; accepted 24 July 2023. Date of publication 10 August 2023; date of current version 27 September 2023. (Corresponding author: Madhan Thirumoorthi.) The authors are with the Department of Electrical and Computer Engi- neering, University of Windsor, Windsor, ON N9B 3P4, Canada (e-mail: thirumo@uwindsor.ca). Color versions of one or more figures in this article are available at https://doi.org/10.1109/TVLSI.2023.3299508. Digital Object Identifier 10.1109/TVLSI.2023.3299508 

### PDF 第 1 页

Bit-serial and bit-parallel are the two broad categories of hardware implementations of binary polynomial multipliers. Bit-serial is employed in resource-constrained applications as it results in lower area requirements at the expense of computational throughput \[9\]. In contrast, bit-parallel imple- mentations consume higher area to reduce the unit’s computa- tional time \[10\]. Typically, the binary polynomial multipliers account for more than 60% of the ECC processor’s com- plexity: bit serial multipliers \[1\], \[11\], \[12\] and bit parallel multipliers \[13\], \[14\], \[15\]. Hardware implementations of these types can exploit advantages and trade-offs regarding the critical path delay, area complexity, and area-delay product (ADP). ADP is frequently used to measure the performance of multiplication algorithms and architectures \[11\], \[16\], \[17\], \[18\], \[19\], \[20\]. 

### PDF 第 1 页

Schoolbook Multiplication (SBM) \[21\], Karatsuba Multi- plication (KM) \[22\], and Toom-Cook Multiplication \[23\] are important algorithms used for binary polynomial multiplica- tion. All three of these algorithms present advantages and trade-offs regarding the above-mentioned design assessment metrics. 

### PDF 第 1 页

SBM algorithm is mathematically the simplest of the three listed algorithms. The main drawback of the SBM method is that the delay does not scale well as the input operand size grows, making it less suitable to larger operands. The Toom-Cook algorithm divides the input operands into a selected number of sections and operates on the smaller sections, using interpolation and recombination steps to yield the final product. Although this results in a delay reduction compared to the Schoolbook algorithm, splitting the input operands into more than three parts yields rather complex interpolation functions \[24\]. 

### PDF 第 1 页

KM was proposed as a faster multiplication method than the Schoolbook algorithm \[24\]. In its original form, the KM algorithm recursively divides the two degree n−1 polynomials into two parts, splitting the polynomials into the high-degree and low-degree terms. This approach results in a notable speed-up compared to the Schoolbook algorithm \[22\], \[24\]. 

### PDF 第 2 页

of the multiplier at the expense of added space complexity. Additionally, for higher values of M, the critical path of each recursion increases in length in terms of the number of gates, meaning that the performance benefits are not evident for small input operand sizes \[29\]. 

### PDF 第 2 页

Overlap-free KM (OFKM) decomposes the input polyno- mials based on the parity of the degree into even and odd parts. This helps to reduce the delay of the multiplication and make it faster than the traditional high and low splitting in the KM. Two-term OFKM \[17\] has been proposed and showed improvements compared to existing approaches. However, as input operands grow, higher values of M have been shown to offer lower delay compared to these approaches. To date, the OFKA has not yet been characterized for splitting higher than three terms \[30\]. 

### PDF 第 2 页

This work is proposed to characterize the functions associ- ated with all known M-term KM using the OFKM, where the highest value of M is 8. The resultant multiplication algorithms are assessed in terms of area and time complexity to characterize their performance. 

### PDF 第 2 页

reconstructions, and theoretical space and time complex- ities for recursive M-term KM for M from 5 to 8; 2) designs of composite multipliers by involving the char- 

### PDF 第 2 页

acterized M-term KM with OFKM and presented the new space and time complexity derivatives; 3) employing two-term OFKM in the final recurrent 

### PDF 第 2 页

stage of a given M-term OFKM realization to avoid zero padding which further improves the hardware complexity; 4) field-programmable gate array (FPGA) hardware imple- 

### PDF 第 2 页

Fig. 1 demonstrates the logic gate design of the 2-bit two-term KM. Researchers proposed M-term KM, where 

### PDF 第 2 页

Fig. 1. n-bit two-term traditional Karatsuba multiplier. (A1, A0) and (B1, B0) represent least significant half and (A3, A2) and (B3, B2) represent most significant half of the operands. XOR gates in the critical path are highlighted in red. Here, the operand size n is assumed as 2 m. This figure is adopted from \[17\] only to explain the working of basic two-term KM. 

### PDF 第 2 页

higher-degree polynomials in subquadratic time. Correspond- ing to the value of M, the number of partial products and the recursive reconstruction differ. Many modifications and improvements were proposed against the traditional Karatsuba splitting to achieve better complexities \[25\], \[26\], \[29\], \[31\], \[32\], \[33\], \[34\]. 

### PDF 第 2 页

Bernstein \[25\] introduce a refined Karatsuba method with multiple recursions other than the traditional two-term KM. The four-term split formula introduced in this work has a lower space need than the traditional Karatsuba method by employing two recursions of the Karatsuba formula to produce four-term splitting. By enhancing the reconstruction part of the formula, this work reduced the space complexity of the Karatsuba formula. 

### PDF 第 2 页

Weimerskirch and Paar \[26\] generalized the traditional KM for polynomial multiplication to polynomials of arbitrary degree with recursive use. They determined exact complexity expressions for the M-term KM-based multipliers and focused on how to realize the multiplier with minimal operations. The M-term KM saves coefficient multiplications compared to the traditional KM at the cost of additional coefficient additions. 

### PDF 第 2 页

Montgomery \[29\] proposed improved formula for the five, six, and seven term splitting methods by utilizing a search algorithm for F2 binary fields. They presented division-free formulae that multiply two five-term polynomials with 13 scalar multiplications, two six-term polynomials with 17 scalar multiplications, and two seven-term polynomials with 22 scalar multiplications. Additionally, Montgomery’s findings demonstrated that it is possible to further enhance the polynomial multiplication bounds, which are currently suboptimal even for small degree polynomial multiplication \[27\], \[29\]. These formulations typically incorporate complex linear combinations of the coefficients, and as a result the bit-parallel multipliers will have additional gates delays \[27\]. 

### PDF 第 2 页

Calik et al. \[31\] gave better recurrence up to eight-term KM utilizing a search algorithm. Later, Find and Peralta \[32\] proposed improved circuits for the M-term KM which reduced 

### PDF 第 3 页

Fig. 2. n-bit two-term overlap-free Karatsuba multiplier. (A2, A0) and (B2, B0) represent even exponents and (A3, A1) and (B3, B1) represent odd exponents of the operands. XOR gates in the critical path are highlighted in green. Here, operand size n is assumed as 2 m. This figure is adopted from \[17\] only to explain the working of basic two-term OFKM. 

### PDF 第 3 页

the circuit complexity compared to Montgomery’s recurrence formulation. Depending on the operand size, their solution optimizes the performance by allowing the operands to be split into four, five, six, or seven terms. Their work contributed lower-depth circuits than the previously known functions, how- ever, the number of operations involved in the partial products increases the space complexity of the multiplication \[33\]. 

### PDF 第 3 页

Based on \[25\], Cenk and Hasan \[34\] presented improve- ments in the bounds for binary polynomial multiplication by using the three-term and five-term splitting algorithm together to create M-term (M = 9 and 15) KM. 

### PDF 第 3 页

Thirumoorthi et al. \[35\] proposed bit parallel finite field multipliers that were hybrids of the M-term Karatsuba-like algorithm and the school-book method. Thirumoorthi et al. \[35\] presented the composite multiplier design, which combines the benefits of the existing M-term Karatsuba-like algorithm and school-book multiplication. With the ability to modify the number of recurrences based on the composite method, the design has 18 degrees of freedom to select the most effective multiplier. 

### PDF 第 3 页

In the proposed work, the M-term overlap-free Karatsuba multipliers for all M = 5–8 were developed for the first time. For the proof of concept, these multipliers are designed and experimentally tested for all NIST specified operand sizes on the FPGA. To further reduce the complexity of the circuit, the author included a design optimization by using the two-term OFKM in the last recurrent stage which has low complexity. 

### PDF 第 3 页

Fan et al. \[30\] introduced the overlap-free splitting on two- term KM and three-term KM. Here, the polynomials are split into coefficients of odd and even powers of X and some additions in the reconstruction part of the algorithm are saved. It was also shown that this approach can be applied to M-term splitting by switching the exponents of the parity of X into Xk 

### PDF 第 3 页

for k greater than 1. Fig. 2 demonstrates the logic gate design of the 2-bit two-term OFKM. 

### PDF 第 3 页

Lee and Meher \[28\] presented digit-level (DL) finite-field multipliers over GF(2n) combining bivariate polynomial basis 

### PDF 第 3 页

A DL-PISO multiplier over GF(2m) based on overlap-free Karatsuba algorithm was proposed in \[36\]. The author theoret- ically evaluated the proposed multiplier based on the two-term OFKA approach to achieve low complexity implementation. 

### PDF 第 3 页

Lee and Xie \[37\] proposed a digit-serial versatile multiplier by combining the two-term OFKA with block recombination approach of OFKM. In this work, the author presented a new modified overlap-free algorithm with block recombination (MOFKABR) decomposition for polynomial basis multiplica- tion. 

### PDF 第 3 页

Heidarpur and Mirhassani \[17\] evaluated the two-term OFKM for the first time on FPGA devices and presented a new hybrid approach of combining the traditional SBM algorithm with the two-term OFKM to reduce the complexity to subquadratic. Compared to the state-of-the-art works, their results indicated that the design had higher speed and lower ADP. Based on these findings, the proposed work extends the OFKM algorithm to higher degrees of splitting (M =5–8). This extension for higher degrees of splitting presents sig- nificant additional design considerations (detailed in Section III), these design improvements are proposed to realize the anticipated further delay improvements. 

### PDF 第 3 页

Zhang et al. \[38\] explored several Karatsuba-algorithm based multiplication to design Hybrid SET-MOS multiplier for area optimization. In the work, the author also utilized two-term overlap-free Karatsuba algorithm for the design and theoretically evaluated the hardware design. 

### PDF 第 3 页

In this section, detailed characterizations of traditional M-term KM for M = 5–8 are presented. Although the traditional M-term KM can be described above M = 8, for the purpose of theoretical and hardware analyses, M is characterized up to 8. As guided by Bernstein \[25\] and Weimerskirch and Paar \[26\], five-, six-, seven-, and eight-term KM are classified into partial products and reconstruction for the operand of A and B. 

### PDF 第 3 页

Table II presents the partial products required to compute the multiplication using M-term KM where M = 5–8 for different operand sizes of n. Here, for simplicity and demon- 

### PDF 第 4 页

TABLE II M-TERM KM IN TERMS OF RECURSIVE PRODUCTS AND RECONSTRUC- TION. THE TWO INPUT POLYNOMIALS ARE DENOTED AS A = A0, . . . , AM−1 AND B = B0, . . . , BM−1. PK REPRESENT THE PAR- TIAL PRODUCTS 

### PDF 第 4 页

A0, A1, . . . , AM−1 and B0, B1, . . . , BM−1. Partial products are represented as P0, P1, . . . , PK, where “K” is the number of partial products. In Table III, reconstruction signals are given for each M-term KM, where M = 5–8. 

### PDF 第 4 页

The two n-bit operands A(n) and B(n) yield a multipli- cation result of 2n −1 bits where the final product is the array C\[2n −2:0\]. 

### PDF 第 4 页

1) S(XOR,M-KM): Number of XOR gates required also 

### PDF 第 4 页

called as additive cost. 2) S(AND,M-KM): Number of AND gates required also 

### PDF 第 4 页

given operands. 4) D⊕: Combinational delay of an XOR gate. 5) D⊗: Combinational delay of an AND gate. 6) n: Operand size (number of bits). 

### PDF 第 4 页

This process contains the splitting of the input operand A and B of size n into M parts. Instead of splitting each of the operands into higher and lower bounds as is the case in tradi- tional KM, the OFKM engages a different splitting technique. The two-term overlap-free splitting involves splitting the input operands into two parts based on the parity of the polynomial exponents \[30\]. 

### PDF 第 4 页

Algorithm 1 presents a splitting strategy for all the M-term where M can be any number greater than 1. The inputs to the algorithm are the input polynomials A and B, the size of polynomials n, and the number parts M into which the input operands will be split. This algorithm returns the array A and 

### PDF 第 4 页

B of size M −1. The first step involves the zero padding to the input operands A and B such that the number of bits in 

### PDF 第 5 页

TABLE III RECONSTRUCTIONS REQUIRED TO PERFORM THE TRADITIONAL M-TERM KM FOR ANY GIVEN OPERAND SIZE OF n. C DENOTES THE PRODUCT OF THE INPUT OPERANDS A AND B AND THE P0, P1, . . . , PK IS THE PARTIAL PRODUCT REQUIRED FOR APPROPRIATE SPLITTING METHODS 

### PDF 第 5 页

each polynomial is divisible by M. The following step creates two arrays A and B which have the exponents X M−1 to X0. 

### PDF 第 5 页

For illustration, consider A and B of n = 10 bit and M = 5 

### PDF 第 5 页

between higher and lower bound of the array is X M exponents (in this case X5). Algorithm 1 yields five arrays of bit length 2 for A and B. 

### PDF 第 5 页

Table V presents the reconstruction signals required to compute the OFKM for M-term where M = 5–8. The partial products P0, P1, . . . , PK are given in Table II. For demonstration purposes, we have given the reconstruction signals for the operand size of n = 2 M. Five-term OFKM has 15 partial products. When the exponent X5 is powered with the existing split operation, the new split operands will be (A0, A5), (A1, A6), (A2, A7), (A3, A8), and (A4, A9). For simplicity, 10 bit is considered as the input operand size n, hence the output product will be 19 bits \[X18 

### PDF 第 5 页

Six-term OFKM has 21 partial products. When the expo- nent X6 is powered with the existing split operation, the new split operands will be (A0, A6), (A1, A7), (A2, A8), (A3, A9), (A4, A10), and (A5, A11). For simplicity, 12 bits is 

### PDF 第 6 页

TABLE V PROPOSED RECONSTRUCTIONS REQUIRED TO PERFORM THE M-TERM OFKM FOR OPERAND SIZE OF n = 2M WHERE M IS THE NUMBER OF PARTS INTO WHICH THE INPUT OPERANDS ARE SPLIT. C DENOTES THE PRODUCT OF THE INPUT OPERANDS A AND B AND P0, P1, . . . , Pn IS THE PARTIAL PRODUCT REQUIRED FOR APPROPRIATE SPLITTING METHODS. THE TWO INPUT POLYNOMIALS ARE DENOTED AS A AND B P0, P1, . . . , Pn REPRESENT THE PARTIAL PRODUCTS FROM TABLE II 

### PDF 第 6 页

considered as the input operand size of n, hence the output product will be 23 bits \[X22 to X0\]. Seven-term OFKM has 28 partial products. When the exponent X7 is powered with the existing split operation, the new split operands will be (A0, A7), (A1, A8), (A2, A9), (A3, A10), (A4, A11), (A5, A12), and (A6, A13). Similarly, 14 bits is considered as the input operand size of n, hence the output product will be 27 bits \[X26 to X0\]. 

### PDF 第 6 页

Eight-term OFKM has 35 partial products. When the expo- nent X8 is powered with the existing split operation, the new split operands will be (A0, A8), (A1, A9), (A2, A10), (A3, A11), (A4, A12), (A5, A13), (A6, A14), and (A7, A15). In this case, 16 bits is considered as the input operand size of n, hence the output product will be 31 bits \[X30 to X0\]. 

### PDF 第 6 页

In this section, a delay optimization is proposed by involv- ing two-term OFKM along with the M-term overlap-free implementation. It has been shown that the use of a larger M at the earlier recurrent stages increases the need for zero padding and it further pushes the subquadratic complexity toward its potential maximum \[35\]. To eliminate this increase in circuit overheads, we have employed low complexity two-term OFKM at the final recurrent stage such as 4, 6, and 8 for all the M-term OFKM as shown in Fig. 3. 

### PDF 第 7 页

To multiply two 70-bit operands, three seven-term recur- rences are required whereas better performing circuits can be developed using two seven-term recurrences and one two-term recurrence as depicted in Fig. 4. Here, the last seven-term recurrence is replaced with one two-term recurrence which reduces the space and time complexity of the multiplier. 

### PDF 第 7 页

Fig. 3. Proposed optimization using two-term OFKM-based multipliers for the operand size of 2, 4, 6, and 8. When a stage is reached with an operand size of 2, 4, 6, or 8, this splitting method is used for all M. 

### PDF 第 7 页

increases, the space and time complexity also increase but the recurrent stages will be minimized. For example, consider the operand size n = 100, If we use a two-term multiplier, 100 bits can be reduced to 100 (two-term) →50 (two-term) → 25 (two-term) →13 (two-term) →7 (two-term) →4 (two- term) →2 (two-term). 

### PDF 第 7 页

Even though the two-term has three partial products for each recurrence, number of recurrent stages required to complete 100-bit multiplication is seven (two-term) recurrences. If we use eight-term multiplier, 100 bits can be reduced to 100 (eight-term) →13 (eight-term) →2 (two-term). Here, to com- pute 100-bit multiplication using eight-term, two eight-term stages and one two-term stage can be used. 

### PDF 第 7 页

As mentioned by Fan et al. \[30\], the space complexity of traditional KM and OFKM-based multipliers is the same, however, the time complexity is reduced in OFKM. For all M-term OFKM-based multipliers, one gate delay is removed in the critical path of each recurrent stages. 

### PDF 第 7 页

Using (12)–(15) in Table VI, the theoretical boundaries for space and time complexities were determined and presented in Table VI where the following nomenclature is used. 

### PDF 第 7 页

1) S(XOR,M-OFKM): Number of XOR gates required also 

### PDF 第 7 页

called as additive cost. 2) S(AND,M-OFKM): Number of AND gates required also 

### PDF 第 7 页

the given operands. 4) D⊕: Combinational delay of an XOR gate. 5) D⊗: Combinational delay of an AND gate. 6) n: Operand size (number of bits). To examine the theoretical complexities of both traditional KM- and OFKM-based multipliers, several multipliers were developed for various operand sizes recommended by NIST. These operands are the most commonly used binary fields among many previously proposed designs. n = 64, 93, 128, 233, 256, 409, 512, and 571. 

### PDF 第 7 页

Since \[(5), (7), (9), (11), (13), (15), (17), and (19)\] and \[(25), (27), (29), (31), (33), (35), (37), and (39)\] are similar, the area complexity of M-term KM- and OFKM-based multipliers 

### PDF 第 8 页

Fig. 5. Charts comparing the combinational delay of the M-term existing KM and proposed OFKM in terms of theoretical critical path delay. Delay improvements achieved for the most commonly used NIST binary fields are illustrated for the M-Term-based multipliers such as (a) five-term (five KM versus five OFKM), (b) six-term (six KM versus six OFKM), (c) seven-term (seven KM versus seven OFKM), and (d) eight-term (eight KM versus eight OFKM). 

### PDF 第 8 页

Fig. 6. Comparison charts showing the ADP of the existing M-Term and proposed design in terms of critical path delay required. The ADP improvements achieved for the most commonly used NIST binary fields are illustrated for the M-term based multipliers such as (a) five-term (five KM versus five OFKM), (b) six-term (six KM versus six OFKM), (c) seven-term (seven KM versus seven OFKM), and (d) eight-term (eight KM versus eight OFKM). 

### PDF 第 8 页

are equal, and it mainly depends on the number of recurrent stages and AND and XOR gates required for each recurrent stage for the operand size n. It has been shown that the two-term and three-term OFKM has lower critical path delays than the two-term and three-term traditional KM \[17\], \[30\]. Moreover, in developed recursive M-term-based multipliers, some cases are found where delay reduction was done heuristically rather than systematically \[26\], \[27\], \[29\], \[32\]. In Table VII, the critical path delays were given for KM and OFKM of M-term multipliers using the prefound equation tabulated in Tables IV and VI for the commonly used binary fields. 

### PDF 第 8 页

In Table VII, D⊕denotes the combinational delay of XOR gates whereas D⊗represents the combinational delay of AND gates. Table VII shows that if there is an increase in the sizes of the operands, the critical path delays of both M-term KM- and OFKM-based multipliers also increase. However, there is a huge difference in delay complexities between the M-term KM- and OFKM-based multipliers. This difference is significantly larger for larger input operands because of the need for more recursions. From Table VII, it is evident that the efficiency of OFKM compared to KM in terms of D⊕becomes more prominent with an increasing number of recursions. For instance, for n = 64 and M = 5, the difference in critical path delay between five-term KM and OFKM is 4D⊕whereas for n = 571, the delay difference between the five-term KM and five-term OFKM is 6D⊕because of the higher number of recurrent stages. 

### PDF 第 8 页

From Fig. 5, it is obvious that the number of the recurrent stages between the realizations for different values of M and the critical path delay of each recurrent stage are important factors that determine the speed of the multiplication. 

### PDF 第 8 页

To compare the efficiency of M-term traditional KM and M-term OFKM-based multipliers, ADP was calculated for both the algorithms and plotted in Fig. 6. The ADP metric has been widely used in many previous works and is considered a main efficiency evaluation which combines both the area overhead and combinational delay \[11\], \[16\], \[17\], \[18\], \[19\], \[20\], \[35\] 

### PDF 第 8 页

ADP = Gates × Delay. (41) 

### PDF 第 8 页

For n = 64 to 571, the required number of XOR and AND gates to implement M-term traditional KM and OFKM-based multipliers are calculated along with the critical path delay. Using (41), ADP was computed and plotted in Fig. 6. From Fig. 6, it has been observed that the ADP increases for both the algorithms as the number of recurrent stages increases. There is a significant difference between these curves. The red plot indicates the ADP of M-term traditional KM-based multipliers while the blue plot represents the proposed M-term OFKM. On average, our proposed M-term OFKM-based multipliers have lower ADPs than the traditional method due to the reduction of delay by the overlap-free reconstruction. 

### PDF 第 9 页

Fig. 7. Logic gate diagram for hardware implementation of 10-bit five-term OFKM using overlap-free splitting method with the recursive product (I), reconstruction (II), and delay reduced overlapping phase (III). A\[9 to 0\] and B\[9 to 0\] are the input operand size and C\[18 to 0\] is the product of A and B. 

### PDF 第 9 页

Fig. 8. Logic gate diagram for hardware implementation of 12-bit six-term OFKM-based multiplier using overlap-free splitting method with the recursive product (I), reconstruction (II), and delay reduced overlapping phase (III). A\[11 to 0\] and B\[11 to 0\] are the input operand size and C\[22 to 0\] is the product of A and B. 

### PDF 第 9 页

functions and partial products shown in Sections II and III. For that, a set of Python frameworks that automates the creation of VHDL codes were created for all M-term KM and OFKM-based multipliers for various operand sizes. After that, the Xilinx Spartan 7 FPGA (XC7S) device was used to synthesis HDL codes. The input–output (i/o) buffers were 

### PDF 第 10 页

Fig. 9. Logic gate diagram for hardware implementation of 14-bit seven-term OFKM-based multiplier using overlap-free splitting method. 

### PDF 第 10 页

Fig. 10. Logic gate diagram for hardware implementation of 16-bit eight-term OFKM-based multiplier using overlap-free splitting method. 

### PDF 第 11 页

Fig. 11. Comparison charts showing the largest combinational delay path required for existing M-Term KM and proposed OFKM in the Xilinx Spartan 6 FPGA. FPGA delay improvements achieved for the most commonly used NIST binary fields are plotted for the M-Term KM and OFKM-based multipliers such as (a) five-term (five KM versus five OFKM), (b) six-term (six KM versus six OFKM), (c) seven-term (seven KM versus seven OFKM), and (d) eight-term (eight KM versus eight OFKM). 

### PDF 第 11 页

Partial product of the OFKM is the same as the traditional KM whereas the difference lies in the splitting strategy and the overlap-free reconstruction. In Fig. 7, the gate-level design of five-term OFKM-based multiplier is depicted for operand 

### PDF 第 11 页

A and B with size n = 10. The design uses 15 recursive products and reconstruction, as mentioned in (21), to generate the product M with bit length C\[19\]. This design has three parts: 1) input splitting; 2) partial products; and 3) overlap- free reconstruction. The largest combinational delay path flows from P0 to (C\[4\]/C\[9\]/C\[14\]). 

### PDF 第 11 页

Similarly, in Fig. 8, six-term OFKM-based multiplier is depicted with 21 partial products for n = 12 and OFKM reconstruction in (22). The largest combinational delay path flows from operands P0 to (C\[5\]/C\[11\]/C\[17\]). 

### PDF 第 11 页

Seven-term OFKM-based multiplier is demonstrated in Fig. 9 and this includes 28 partial products and OFKM recon- struction, which is listed as (23). The largest combinational delay path flows from operands P0 to (C\[6\]/C\[13\]/C\[20\]). Eight-term OFKM-based multiplier is depicted in Fig. 10 and this includes 35 partial products and OFKM reconstruction which is listed as (24). The largest combinational delay path flows from operands P0 to (C\[7\]/C\[15\]/C\[23\]). A red line is used in all of Figs. 7–10 to show the largest combinational delay path after one XOR gate is removed using the overlap- free reconstruction. 

### PDF 第 11 页

In Fig. 11, the trends for FPGA combinational delay are plotted for all M-term traditional KM and proposed OFKM-based multipliers where M = 5–8. Fig. 11 includes both traditional KM and OFKM of: 1) five-term; 2) six-term; 3) seven-term; and 4) eight-term. These trends were observed for the previously listed NIST recommended binary fields on the Xilinx Spartan 7 series FPGA. 

### PDF 第 11 页

From Fig. 11, it is evidently visible that the delay require- ments for M-term OFKM-based multipliers lies smaller than the traditional M-term KM for most of the operand sizes. The trend suggests that for lower operand sizes such as 64 and 93, both implementations exhibit similar delay. It is also important to note that M-term OFKM outperforms the traditional M-term for operand sizes greater than 93 bits. For bigger operand sizes, it is anticipated that the overlap-free method will continue to be more effective than the traditional method. For high operand sizes, performance is still trending toward the overlap-free method regardless of the recurrence stages used. Similarly, the trend for ADP which comprises the LUT and FPGA delay is plotted in Fig. 12. Fig. 12 includes the ADP difference between traditional KM and OFKM-based multipliers of: 1) five-term; 2) six-term; 3) seven-term; and 4) eight-term. 

### PDF 第 11 页

The five- to eight-term OFKM-based binary polynomial multipliers were implemented on the Spartan-7 FPGA for all of the common NIST operand sizes listed in Table VIII. For each operand size, the best M-term implementation was reported in terms of ADP in Table VIII. For each operand size, the proposed OFKM-based multipliers consistently outperform the traditional M-term KM-based multipliers in terms of both delay and ADP, which further support the improvements of the proposed design over the existing traditional KM. 

### PDF 第 12 页

TABLE VIII NUMBER OF LUTS, FPGA DELAY, AND ADP REQUIRED FOR TRADITIONAL M-TERM KM AND PROPOSED M-TERM OFKM-BASED MULTIPLIERS IMPLEMENTED ON XILINX SPARTAN 7 FPGA (XC7S100) USING XILINX VIVADO DESIGN SUITE 

### PDF 第 12 页

reported operand size. The same FPGA devices and synthesis tools have been used in matching the previous design to create a clear and fair comparison. In every case aside from the work in \[33\], the proposed OFKM-based multipliers exhibit improved ADP. Additionally, the OFKM-based multipliers outperform all previous designs in terms of speed. 

### PDF 第 12 页

Heidarpur and Mirhassani \[17\] proposed a hybrid approach by involving the two-term overlap-free Karatsuba algorithm with conventional multiplication. In this work, conventional multiplication in the combined approach was handled by the school book multiplication. Our proposed work was compared with \[17\] by implementing the five-term OFKM on the same 

### PDF 第 12 页

Virtex-5 FPGA. The LUT consumption was slightly lower but the combinational delay of the design is substantially higher than the proposed OFKM-based multiplier design which makes the ADP of our proposed method better. 

### PDF 第 12 页

Thirumoorthi et al. \[35\] proposed a composite multiplier methodology on the base of current Karatsuba-like and school book multiplication algorithm. This design integrates the fea- tures of M-term Karatsuba-like algorithm with school book method to sub quadratic time complexity. To compare the complexity between the work in \[35\] and our proposed mul- tiplier, our 233-bit eight-term OFKM was implemented in the Virtex V FPGA and recorded the LUT consumption and delay. 

### PDF 第 13 页

Fig. 12. Comparison charts showing the ADPs for existing M-Term KM and proposed OFKM in the Xilinx Spartan 6 FPGA. ADP improvements achieved for the most commonly used NIST binary fields are plotted for the M-Term KM and OFKM-based multipliers such as (a) five-term (five KM versus five OFKM), (b) six-term (six KM versus six OFKM), (c) seven-term (seven KM versus seven OFKM), and (d) eight-term (eight KM versus eight OFKM). 

### PDF 第 13 页

Xie et al. \[16\] proposed an FPGA-based digit-serial multiplier by adopting a novel two-term Karatsuba-like decomposition. The design uses optimal implementation of Karatsuba-based algorithm in systolic structure to achieve low complexity multiplier. Although the digit-serial multiplier based on the Karatsuba Algorithm proposed in \[16\] offers LUT savings, the delay is still notably higher for the given operand size compared to the proposed OFKA design. Additionally, the scalability of this approach for larger operand sizes is uncertain given the nonlinear scaling of the delay of the approach in \[16\] with operand size. 

### PDF 第 13 页

Lee and Xie \[39\] proposed an efficient scalable three operand multiplier over GF(2m) based on novel decomposi- tion strategy. This digit-serial multiplier design realizes the first polynomial multiplication into scalable processing with the help of two-iterative two-term OFKA decomposition. Although this design has less area complexity, our design for 

### PDF 第 13 页

f (x) = x409 + x87 + 1 has significantly lesser delay and has a far better ADP compared to our proposed design on Intel Stratix V FPGA. 

### PDF 第 13 页

Zoni et al. \[33\] used a combination of the Karatsuba and Comba algorithms to implement a large-operand serial polynomial multiplier. This hybrid algorithm is unique from the proposed work in that the traditional Karatsuba algorithm is employed in the hybrid design. The proposed work uses the improved OFKM algorithm for multiplication, which reduces the critical path of each recursion. Their approach results in a design that presents a reasonable trade-off between resource usage and delay. This trade-off resulting from the low hard- ware resource requirements likely is strongly dependent on the digit-serial design. However, in delay-critical applications the proposed OFKM-based multiplier would be a more suitable choice since it is 120.9 times faster than the design in \[33\]. 

### PDF 第 13 页

Novel binary polynomial multipliers were implemented in digital hardware using the proposed M-term OFKM. The real- ized designs showed notable performance improvements over traditional KM and over previous designs. M-term multipliers for M = 5–8 has been designed for NIST recommended operand sizes and presented the efficient M-term multipliers for each binary fields. Given their resource efficiency and 

### PDF 第 13 页

\[1\] Z.-U.-A. Khan and M. Benaissa, “Throughput/area-efficient ECC pro- 

### PDF 第 13 页

cryptosystems,” 2017, arXiv:1710.08336. \[3\] M. M. Islam, M. S. Hossain, M. K. Hasan, M. Shahjalal, and Y. M. Jang, 

### PDF 第 13 页

“FPGA implementation of high-speed area-efficient processor for elliptic curve point multiplication over prime field,” IEEE Access, vol. 7, pp. 178811–178826, 2019. \[4\] Z.-Y. Wong, D. C.-K. Wong, W.-K. Lee, K.-M. Mok, W.-S. Yap, and 

### PDF 第 13 页

A. Khalid, “KaratSaber: New speed records for saber polynomial mul- tiplication using efficient Karatsuba FPGA architecture,” IEEE Trans. Comput., vol. 72, no. 7, pp. 1830–1842, Jul. 2023. \[5\] M. Zeghid, H. Y. Ahmed, A. Chehri, and A. Sghaier, “Speed/area- 

### PDF 第 13 页

efficient ECC processor implementation over GF(2m) on FPGA via novel algorithm-architecture co-design,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 31, no. 8, pp. 1192–1203, Aug. 2023. \[6\] R. R. Ahirwal and M. Ahke, “Elliptic curve Diffie–Hellman key 

### PDF 第 13 页

exchange algorithm for securing hypertext information on wide area network,” Int. J. Comput. Sci. Inf. Technol., vol. 4, no. 2, pp. 363–368, 2013. \[7\] V. G. Martínez, L. H. Encinas, and C. S. Ávila, “A survey of the elliptic 

### PDF 第 13 页

cryptography over prime fields,” in Proc. 21st IEEE Int. Conf. Appl.- Specific Syst., Archit. Processors, Jul. 2010, pp. 313–316. \[9\] C.-Y. Lee, P. K. Meher, and J. C. Patra, “Concurrent error detection in 

### PDF 第 13 页

bit-serial normal basis multiplication over GF(2m) using multiple parity prediction schemes,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 18, no. 8, pp. 1234–1238, Aug. 2010. \[10\] A. Reyhani-Masoleh and M. A. Hasan, “Low complexity bit parallel 

### PDF 第 13 页

architectures for polynomial basis multiplication over GF(2m),” IEEE Trans. Comput., vol. 53, no. 8, pp. 945–959, Aug. 2004. \[11\] A. M. Awaludin, J. Park, R. W. Wardhani, and H. Kim, “A high- 

### PDF 第 13 页

performance ECC processor over curve448 based on a novel variant of the Karatsuba formula for asymmetric digit multiplier,” IEEE Access, vol. 10, pp. 67470–67481, 2022. \[12\] Z. U. A. Khan and M. Benaissa, “High-speed and low-latency ECC 

### PDF 第 13 页

processor implementation over GF(GF(2m) on FPGA,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 25, no. 1, pp. 165–176, Jan. 2017. \[13\] H. Eberle, N. Gura, S. Chang Shantz, V. Gupta, L. Rarick, and 

### PDF 第 13 页

S. Sundaram, “A public-key cryptographic processor for RSA and ECC,” in Proc. 15th IEEE Int. Conf. Appl.-Specific Syst., Archit. Processors, Sep. 2004, pp. 98–110. \[14\] H. Marzouqi, M. Al-Qutayri, K. Salah, D. Schinianakis, and T. Stouraitis, “A high-speed FPGA implementation of an RSD-based ECC processor,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 24, no. 1, pp. 151–164, Jan. 2016. 

### PDF 第 14 页

\[15\] M. Imran, I. Shafi, A. R. Jafri, and M. Rashid, “Hardware design and 

### PDF 第 14 页

implementation of ECC based crypto processor for low-area-applications on FPGA,” in Proc. Int. Conf. Open Source Syst. Technol. (ICOSST), Dec. 2017, pp. 54–59. \[16\] J. Xie, P. K. Meher, M. Sun, Y. Li, B. Zeng, and Z.-H. Mao, 

### PDF 第 14 页

“Efficient FPGA implementation of low-complexity systolic Karat- suba multiplier over GF(2m) based on NIST polynomials,” IEEE Trans. Circuits Syst. I, Reg. Papers, vol. 64, no. 7, pp. 1815–1825, Jul. 2017. \[17\] M. Heidarpur and M. Mirhassani, “An efficient and high-speed overlap- 

### PDF 第 14 页

free Karatsuba-based finite-field multiplier for FGPA implementation,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 29, no. 4, pp. 667–676, Apr. 2021. \[18\] J. Ding and S. Li, “A low-latency and low-cost Montgomery modular 

### PDF 第 14 页

multiplier based on NLP multiplication,” IEEE Trans. Circuits Syst. II, Exp. Briefs, vol. 67, no. 7, pp. 1319–1323, Jul. 2020. \[19\] G. C. T. Chow, K. Eguro, W. Luk, and P. Leong, “A Karatsuba-based 

### PDF 第 14 页

Montgomery multiplier,” in Proc. Int. Conf. Field Program. Log. Appl., Aug. 2010, pp. 434–437. \[20\] J. Li, W. Wang, J. Zhang, Y. Luo, and S. Ren, “Innovative dual-binary- 

### PDF 第 14 页

field architecture for point multiplication of elliptic curve cryptography,” IEEE Access, vol. 9, pp. 12405–12419, 2021. \[21\] W. Liu, S. Fan, A. Khalid, C. Rafferty, and M. O’Neill, “Optimized 

### PDF 第 14 页

schoolbook polynomial multiplication for compact lattice-based cryp- tography on FPGA,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 27, no. 10, pp. 2459–2463, Oct. 2019. \[22\] L. Henzen and W. Fichtner, “FPGA parallel-pipelined AES-GCM 

### PDF 第 14 页

and multivariate polynomials in characteristic 2 and 0,” in Proc. Int. Workshop Arithmetic Finite Fields. Madrid, Spain: Springer, Jun. 2007, pp. 116–133. \[24\] C. Rafferty, M. O’Neill, and N. Hanley, “Evaluation of large integer 

### PDF 第 14 页

multiplication methods on hardware,” IEEE Trans. Comput., vol. 66, no. 8, pp. 1369–1382, Aug. 2017. \[25\] D. J. Bernstein, “Batch binary Edwards,” in Proc. Annu. Int. Cryptol. Conf. Santa Barbara, CA, USA: Springer, Aug. 2009, pp. 317–336. \[26\] A. Weimerskirch and C. Paar, “Generalizations of the Karatsuba 

### PDF 第 14 页

\[27\] Y. Li, Y. Zhang, X. Guo, and C. Qi, “N-term Karatsuba algorithm and 

### PDF 第 14 页

its application to multiplier designs for special trinomials,” IEEE Access, vol. 6, pp. 43056–43069, 2018. \[28\] C.-Y. Lee and P. K. Meher, “Subquadratic space-complexity digit- 

### PDF 第 14 页

serial multipliers over GF(2m) using generalized (a, b)-way Karatsuba algorithm,” IEEE Trans. Circuits Syst. I, Reg. Papers, vol. 62, no. 4, pp. 1091–1098, Apr. 2015. \[29\] P. L. Montgomery, “Five, six, and seven-term Karatsuba-like formulae,” 

### PDF 第 14 页

IEEE Trans. Comput., vol. 54, no. 3, pp. 362–369, Mar. 2005. \[30\] H. Fan, J.-G. Sun, M. Gu, and K.-Y. Lam, “Overlap-free Karatsuba– 

### PDF 第 14 页

Ofman polynomial multiplication algorithms,” IET Inf. Secur., vol. 4, no. 1, pp. 8–14, Mar. 2010. \[31\] C. Calik, M. Dworkin, N. Dykas, and R. Peralta, “Searching for best 

### PDF 第 14 页

Karatsuba recurrences,” in Proc. Int. Symp. Exp. Algorithms. Kalamata, Greece: Springer, Jun. 2019, pp. 332–342. \[32\] M. G. Find and R. Peralta, “Better circuits for binary polynomial 

### PDF 第 14 页

multiplication,” IEEE Trans. Comput., vol. 68, no. 4, pp. 624–630, Apr. 2019. \[33\] D. Zoni, A. Galimberti, and W. Fornaciari, “Flexible and scalable FPGA- 

### PDF 第 14 页

oriented design of multipliers for large binary polynomials,” IEEE Access, vol. 8, pp. 75809–75821, 2020. \[34\] M. Cenk and M. A. Hasan, “Some new results on binary polyno- 

### PDF 第 14 页

mial multiplication,” J. Cryptograph. Eng., vol. 5, no. 4, pp. 289–303, Nov. 2015. \[35\] M. Thirumoorthi, M. Heidarpur, M. Mirhassani, and M. Khalid, 

### PDF 第 14 页

“An optimized M-term Karatsuba-like binary polynomial multiplier for finite field arithmetic,” IEEE Trans. Very Large Scale Integr. (VLSI) Syst., vol. 30, no. 5, pp. 603–614, May 2022. \[36\] C.-Y. Lee and J. Xie, “Low area-delay complexity digit-level parallel- 

### PDF 第 14 页

in serial-out multiplier over GF(2m) based on overlap-free Karatsuba algorithm,” in Proc. IEEE 36th Int. Conf. Comput. Design (ICCD), Oct. 2018, pp. 187–194. \[37\] C.-Y. Lee and J. Xie, “Digit-serial versatile multiplier based on a novel 

### PDF 第 14 页

block recombination of the modified overlap-free Karatsuba algorithm,” IEEE Trans. Circuits Syst. I, Reg. Papers, vol. 66, no. 1, pp. 203–214, Jan. 2019. \[38\] C. Zhang, H. Wu, and C. Chen, “Area-efficient finite field multiplication 

### PDF 第 14 页

using hybrid SET-MOS technology,” IEEE Trans. Circuits Syst. I, Reg. Papers, vol. 69, no. 11, pp. 4358–4366, Nov. 2022. \[39\] C.-Y. Lee and J. Xie, “Efficient scalable three operand multiplier over 

