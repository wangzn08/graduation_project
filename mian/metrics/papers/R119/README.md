# Implementation of Reed-Solomon decoder in MicroBlaze

[PDF](../../../references/RS/R119-2005.pdf) · SHA-256 1efdd0e2338ee8950035bc98430cae82f7445fab0700eed8b4d270ba16d9c5c2

共 6 个表格区域、17 行、60 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R119-P001-F01 · PDF 第 1 页 · Table 1

Table 1. Estimation of arithmetic operations

[原表](R119-P001-F01.png) · 提取方式 pdf_text

| 行号 | KonwYecTBO TaKTOB BbinOnHeH1s; apmc4MeTh4ecKwx nllpBegeHO B Ta6nm4Le npeAcTaBneHuS c1MBonOB Ta6nmL,a 1. OLeHKa Table 1. | npoLAeccopa onepa 1, C pemTOM nons. apwcpmeTM4eCKMX Estimation of arithmetic | Tpe6yeMoe gnPs f B none Fanya giByx BaapaHTOB onepaLA4m operations |
| --- | --- | --- | --- |
| R119-P001-F01-R001 |  | BapUaHT 1 | Bapt4aHT 2 |
| R119-P001-F01-R002 | Cno)KeHme | 9 | 7 |
| R119-P001-F01-R003 | YMHo)KeHme | 4 | 7 |
| R119-P001-F01-R004 | BO3BegeHme B CTeneHb | 4 | 7 |

## R119-P002-F01 · PDF 第 2 页 · Table 2

Table 2. Complexity of error syndrome calculation

[原表](R119-P002-F01.png) · 提取方式 pdf_text

| 行号 | KoA | Ta6nrLAa 2. Table 2. | OLAeHKa Complexity (7,5,1) | CnO)KHOCTH of error syndrome (31,25,3) | peanM&amwu pacqeTa CMHgpOMa owt46KM calculation (204,188,8) |
| --- | --- | --- | --- | --- | --- |
| R119-P002-F01-R001 | BapIaHT | 1 | 286 | 3534 | 62016 |
| R119-P002-F01-R002 | BapwaHT | 2 | 364 | 4836 | 69474 |

## R119-P002-F02 · PDF 第 2 页 · Table 3

Table 3. Error polynomial calculation using Berlecamp-

[原表](R119-P002-F02.png) · 提取方式 pdf_text

| 行号 | KoA | Ta6nrLAa 2. Table 2. | OLAeHKa Complexity (7,5,1) | CnO)KHOCTH of error syndrome (31,25,3) | peanM&amwu pacqeTa CMHgpOMa owt46KM calculation (204,188,8) |
| --- | --- | --- | --- | --- | --- |
| R119-P002-F02-R001 | BapIaHT | 1 | 286 | 3534 | 62016 |
| R119-P002-F02-R002 | BapwaHT | 2 | 364 | 4836 | 69474 |

## R119-P002-F03 · PDF 第 2 页 · Table 4

Table 4. Searching for the roots of error polynomial-

[原表](R119-P002-F03.png) · 提取方式 pdf_text

| 行号 | Table KoA | Ta6nML,a 3- 3. Error | PacqeT polynomial (7,5,1) | nonfHOMa owi46oK calculation (31,25,3) | no anropHTMy 6epneKaMna-Meccm using Berlecamp- Messi algorithm (204,188,8) |
| --- | --- | --- | --- | --- | --- |
| R119-P002-F03-R001 | BapmaHT | 1 | 110 | 730 | 5040 |
| R119-P002-F03-R002 | BapwaHT | 2 | 150 | 1026 | 7528 |

## R119-P002-F04 · PDF 第 2 页 · Table 5

Table 5. The whole decoding algorithm

[原表](R119-P002-F04.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R119-P002-F04-R001 | BapwaHT | 2 | 150 | 1026 | 7528 |
| R119-P002-F04-R002 | BapMaHT | 1 | 9728 | 29184 | 77824 |
| R119-P002-F04-R003 | BapwaHT | 2 | 14336 | 39936 | 106496 |

## R119-P002-F05 · PDF 第 2 页 · Table 6

Table 6. Decoding maximal speed

[原表](R119-P002-F05.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R119-P002-F05-R001 | BapMaHT | 1 | 9728 | 29184 | 77824 |
| R119-P002-F05-R002 | BapwaHT | 2 | 14336 | 39936 | 106496 |
| R119-P002-F05-R003 | BapwaHT | 1 | 10124 | 33448 | 144880 |
| R119-P002-F05-R004 | Bap1aHT | 2 | 14850 | 45798 | 183493 |

## 正文指标与公式原文

### PDF 第 2 页

Ta6nrLAa 2. OLAeHKa CnO)KHOCTH peanM&amwu pacqeTa CMHgpOMa owt46KM Table 2. Complexity of error syndrome calculation 

### PDF 第 2 页

If decoding algorithm is used in microprocessor, it has to operate with 8 bit symbol in order to make memory use more efficient. The use of such code has some disadvantages. One of them is the large number of information symbols in one codeword. Any block code in systematic form can be truncated with no loss in number of symbol errors per codeword, that can be corrected. The estimation was carried out for three codes with relation speed near 0.8 and different length of codeword and same symbol size. 

