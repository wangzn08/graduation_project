# FPGA implementation of new standard hash function Keccak

[PDF](../../../references/HASH/R006-2014.pdf) · SHA-256 769583b57bcae611139a3328db62ae74db13686a9c9948cff6ee63522863035c

共 9 个表格区域、145 行、576 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R006-P003-T01 · PDF 第 3 页 · Table III

TABLE  III.    PERFORMANCES OF SHA-1/-256/-512 CIRCUITS ON ALTERA

[原表](R006-P003-T01.png) · 提取方式 pdf_text

| 行号 | prepared for such large low-end devices. TABLE III. PERFORMANCES Algo Size - Clk FPGA (bit) rithm | (1,600 bits) OF SHA-1/-256/-512 Size (LE, ALM) | data bus Freq. (MHz) | to CIRCUITS ON Through -put (Mbps) | implement ALTERA Efficienc (Kbps/LE Kbps/AL |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T01-R001 | EP2AGX45CU | 616 | 66.76 | 402.1 | 652.8 |
| R006-P003-T01-R002 | EP3C55F484C6 | 1,061 | 82.18 | 495.0 | 466.6 |
| R006-P003-T01-R003 | EP4CE55F23C | 1,049 | 48.32 | 291.0 | 277.5 |
| R006-P003-T01-R004 | SHA 5CEFA7F23C6 | 369 | 100.25 | 603.9 | 1,636.5 |
| R006-P003-T01-R005 | 512 85 |  |  |  |  |
| R006-P003-T01-R006 | -1 EP2S15F484C3 | 616 | 106.35 | 640.6 | 1,039.9 |
| R006-P003-T01-R007 | EP3SE50F484C | 620 | 157.95 | 951.4 | 1,534.6 |
| R006-P003-T01-R008 | EP4S230F29C2 | 620 | 153.59 | 925.1 | 1,492.1 |
| R006-P003-T01-R009 | 5SGSMD3E1H | 614 | 196.85 | 1,185.7 | 1,931.2 |

## R006-P003-T02 · PDF 第 3 页 · Table III

TABLE  III.    PERFORMANCES OF SHA-1/-256/-512 CIRCUITS ON ALTERA

[原表](R006-P003-T02.png) · 提取方式 pdf_text

| 行号 | PERFORMANCES OF FPGA | SHA-1/-256/-512 Size (LE, ALM) | Freq. (MHz) | CIRCUITS ON Through -put (Mbps) | ALTERA Efficienc (Kbps/LE Kbps/AL |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T02-R001 | EP2AGX45CU | 616 | 66.76 | 402.1 | 652.8 |
| R006-P003-T02-R002 | EP3C55F484C6 | 1,061 | 82.18 | 495.0 | 466.6 |
| R006-P003-T02-R003 | EP4CE55F23C | 1,049 | 48.32 | 291.0 | 277.5 |
| R006-P003-T02-R004 | 5CEFA7F23C6 | 369 | 100.25 | 603.9 | 1,636.5 |
| R006-P003-T02-R005 | EP2S15F484C3 | 616 | 106.35 | 640.6 | 1,039.9 |
| R006-P003-T02-R006 | EP3SE50F484C | 620 | 157.95 | 951.4 | 1,534.6 |
| R006-P003-T02-R007 | EP4S230F29C2 | 620 | 153.59 | 925.1 | 1,492.1 |
| R006-P003-T02-R008 | 5SGSMD3E1H | 614 | 196.85 | 1,185.7 | 1,931.2 |
| R006-P003-T02-R009 | EP2AGX45CU | 1,332 | 65.77 | 467.7 | 351.1 |
| R006-P003-T02-R010 | EP3C55F484C6 | 1,971 | 47.04 | 334.5 | 169.7 |
| R006-P003-T02-R011 | EP4CE55F23C | 1,975 | 47.42 | 337.2 | 170.7 |
| R006-P003-T02-R012 | 5CEFA7F23C6 | 597 | 51.79 | 368.3 | 616.9 |
| R006-P003-T02-R013 | EP2S15F484C3 | 1,347 | 102.85 | 731.4 | 543.0 |

## R006-P003-T03 · PDF 第 3 页 · Table IV

TABLE  IV.    PERFORMANCES OF KECCAK CIRCUITS ON ALTERA

[原表](R006-P003-T03.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T03-R001 | EP2AGX45CU | 1,332 | 65.77 | 467.7 | 351.1 |
| R006-P003-T03-R002 | EP3C55F484C6 | 1,971 | 47.04 | 334.5 | 169.7 |
| R006-P003-T03-R003 | EP4CE55F23C | 1,975 | 47.42 | 337.2 | 170.7 |
| R006-P003-T03-R004 | 5CEFA7F23C6 | 597 | 51.79 | 368.3 | 616.9 |
| R006-P003-T03-R005 | EP2S15F484C3 | 1,347 | 102.85 | 731.4 | 543.0 |
| R006-P003-T03-R006 | EP3SE50F484C | 1,349 | 146.50 | 1,041.8 | 772.3 |
| R006-P003-T03-R007 | EP4S230F29C2 | 1,354 | 147.69 | 1,050.2 | 775.7 |
| R006-P003-T03-R008 | 5SGSMD3E1H | 1,344 | 186.88 | 1,328.9 | 988.8 |
| R006-P003-T03-R009 | EP2AGX45CU | 3,942 | 43.75 | 509.1 | 129.2 |
| R006-P003-T03-R010 | EP3C55F484C6 | 4,710 | 38.12 | 443.6 | 94.2 |
| R006-P003-T03-R011 | EP4CE55F23C | 4,710 | 38.12 | 443.6 | 94.2 |
| R006-P003-T03-R012 | 5CEFA7F23C6 | 2,038 | 42.11 | 490.1 | 240.5 |
| R006-P003-T03-R013 | EP2S15F484C3 | 4,016 | 87.97 | 1,023.7 | 254.9 |
| R006-P003-T03-R014 | EP3SE50F484C | 4,014 | 124.64 | 1,450.4 | 361.3 |
| R006-P003-T03-R015 | EP4S230F29C2 | 4,002 | 126.82 | 1,475.8 | 368.8 |

## R006-P003-T04 · PDF 第 3 页 · Table I

TABLE  I.    PERFORMANCES OF SHA-1/-256/-512 CIRCUITS ON XILINX

[原表](R006-P003-T04.png) · 提取方式 pdf_text

| 行号 | version can only be Spartan-3 could only TABLE I. PERFORMANCES Algo Size - Clk FPGA (bit) rithm | implemented on implement the OF SHA-1/-256/-512 Size (Slice ) | Virtex-6. 1- and Freq. (MHz) | 2-round CIRCUITS ON Through -put (Mbps) | Kintex-7 versions. XILINX Efficienc (Kbps/ Slice) |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T04-R001 | xc3s1000- | 597 | 53.53 | 322.5 | 540.1 |
| R006-P003-T04-R002 | xc5vlx50- | 269 | 137.19 | 826.4 | 3,072.1 |
| R006-P003-T04-R003 | SHA xc6slx75- | 237 | 73.70 | 444.0 | 1,873.2 |
| R006-P003-T04-R004 | 512 85 |  |  |  |  |
| R006-P003-T04-R005 | -1 xc5vlx50- | 269 | 137.19 | 826.4 | 3,072.1 |
| R006-P003-T04-R006 | xc6vlx75t- | 313 | 101.02 | 608.5 | 1,944.1 |
| R006-P003-T04-R007 | xc7k70t- | 226 | 167.81 | 1,010.8 | 4,472.7 |
| R006-P003-T04-R008 | xc3s1000- | 1,200 | 50.83 | 361.5 | 301.2 |
| R006-P003-T04-R009 | xc4vlx60- | 1,173 | 98.93 | 703.5 | 599.8 |
| R006-P003-T04-R010 | SHA xc5vlx50- | 509 | 149.01 | 1,059.6 | 2,081.8 |
| R006-P003-T04-R011 | 512 72 |  |  |  |  |
| R006-P003-T04-R012 | -256 xc6slx75- | 448 | 72.74 | 517.2 | 1,154.6 |
| R006-P003-T04-R013 | xc6vlx75t- | 464 | 125.63 | 893.4 | 1,925.3 |
| R006-P003-T04-R014 | xc7k70t- | 378 | 177.87 | 1,264.9 | 3,364.2 |
| R006-P003-T04-R015 | xc3s1000- | 2,789 | 41.08 | 478.0 | 171.4 |
| R006-P003-T04-R016 | xc4vlx60- | 2,705 | 85.21 | 991.5 | 366.5 |
| R006-P003-T04-R017 | SHA xc5vlx50- | 1,054 | 97.13 | 1,130.3 | 1,072.4 |
| R006-P003-T04-R018 | 1,024 88 |  |  |  |  |
| R006-P003-T04-R019 | -512 xc6slx75- | 928 | 56.25 | 654.5 | 705.3 |
| R006-P003-T04-R020 | xc6vlx75t- | 858 | 93.62 | 1,089.4 | 1,269.7 |
| R006-P003-T04-R021 | xc7k70t- | 1,363 | 120.42 | 1,401.3 | 1,028.1 |

## R006-P003-T05 · PDF 第 3 页 · Table IV

TABLE  IV.    PERFORMANCES OF KECCAK CIRCUITS ON ALTERA

[原表](R006-P003-T05.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T05-R001 | EP4CE55F23C | 1,975 | 47.42 | 337.2 | 170.7 |
| R006-P003-T05-R002 | SHA 5CEFA7F23C6 | 597 | 51.79 | 368.3 | 616.9 |
| R006-P003-T05-R003 | 512 72 |  |  |  |  |
| R006-P003-T05-R004 | -256 EP2S15F484C3 | 1,347 | 102.85 | 731.4 | 543.0 |
| R006-P003-T05-R005 | EP3SE50F484C | 1,349 | 146.50 | 1,041.8 | 772.3 |
| R006-P003-T05-R006 | EP4S230F29C2 | 1,354 | 147.69 | 1,050.2 | 775.7 |
| R006-P003-T05-R007 | 5SGSMD3E1H | 1,344 | 186.88 | 1,328.9 | 988.8 |
| R006-P003-T05-R008 | EP2AGX45CU | 3,942 | 43.75 | 509.1 | 129.2 |
| R006-P003-T05-R009 | EP3C55F484C6 | 4,710 | 38.12 | 443.6 | 94.2 |
| R006-P003-T05-R010 | EP4CE55F23C | 4,710 | 38.12 | 443.6 | 94.2 |
| R006-P003-T05-R011 | SHA 5CEFA7F23C6 | 2,038 | 42.11 | 490.1 | 240.5 |
| R006-P003-T05-R012 | 1,024 88 |  |  |  |  |
| R006-P003-T05-R013 | -512 EP2S15F484C3 | 4,016 | 87.97 | 1,023.7 | 254.9 |
| R006-P003-T05-R014 | EP3SE50F484C | 4,014 | 124.64 | 1,450.4 | 361.3 |
| R006-P003-T05-R015 | EP4S230F29C2 | 4,002 | 126.82 | 1,475.8 | 368.8 |
| R006-P003-T05-R016 | 5SGSMD3E1H | 3,926 | 151.15 | 1,758.8 | 448.0 |

## R006-P003-T06 · PDF 第 3 页 · Table IV

TABLE  IV.    PERFORMANCES OF KECCAK CIRCUITS ON ALTERA

[原表](R006-P003-T06.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T06-R001 | 1,024 88 |  |  |  |  |
| R006-P003-T06-R002 | -512 EP2S15F484C3 | 4,016 | 87.97 | 1,023.7 | 254.9 |
| R006-P003-T06-R003 | EP3SE50F484C | 4,014 | 124.64 | 1,450.4 | 361.3 |
| R006-P003-T06-R004 | EP4S230F29C2 | 4,002 | 126.82 | 1,475.8 | 368.8 |
| R006-P003-T06-R005 | 5SGSMD3E1H | 3,926 | 151.15 | 1,758.8 | 448.0 |

## R006-P003-T07 · PDF 第 3 页 · Table IV

TABLE  IV.    PERFORMANCES OF KECCAK CIRCUITS ON ALTERA

[原表](R006-P003-T07.png) · 提取方式 pdf_text

| 行号 | PERFORMANCES FPGA | OF KECCAK Size (LE, ALM) | CIRCUITS Freq. (MHz) | ON ALTERA Through -put (Mbps) | Efficienc (Kbps/LE Kbps/AL |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T07-R001 | EP2AGX45CU | 2,980 | 211.24 | 5,794.0 | 1,944.3 |
| R006-P003-T07-R002 | EP3C55F484C6 | 5,636 | 53.23 | 1,460.0 | 259.0 |
| R006-P003-T07-R003 | EP4CE55F23C | 5,636 | 51.76 | 1,419.8 | 251.9 |
| R006-P003-T07-R004 | 5CEFA7F23C6 | 2,679 | 60.11 | 1,648.6 | 615.4 |
| R006-P003-T07-R005 | EP2S15F484C3 | 3,732 | 86.96 | 2,385.3 | 639.1 |
| R006-P003-T07-R006 | EP3SE50F484C | 3,738 | 261.85 | 7,182.1 | 1,921.4 |
| R006-P003-T07-R007 | EP4S230F29C2 | 3,675 | 278.47 | 7,638.1 | 2,078.4 |

## R006-P003-T08 · PDF 第 3 页 · Table IV

TABLE  IV.    PERFORMANCES OF KECCAK CIRCUITS ON ALTERA

[原表](R006-P003-T08.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T08-R001 | Kec- EP4CE55F23C | 5,636 | 51.76 | 1,419.8 | 251.9 |
| R006-P003-T08-R002 | 5CEFA7F23C6 | 2,679 | 60.11 | 1,648.6 | 615.4 |
| R006-P003-T08-R003 | cak 1,152 42 |  |  |  |  |
| R006-P003-T08-R004 | EP2S15F484C3 | 3,732 | 86.96 | 2,385.3 | 639.1 |
| R006-P003-T08-R005 | -224 EP3SE50F484C | 3,738 | 261.85 | 7,182.1 | 1,921.4 |
| R006-P003-T08-R006 | EP4S230F29C2 | 3,675 | 278.47 | 7,638.1 | 2,078.4 |
| R006-P003-T08-R007 | 5SGSMD3E1H | 3,647 | 328.62 | 9,013.7 | 2,471.5 |
| R006-P003-T08-R008 | EP2AGX45CU | 2,980 | 211.24 | 5,605.5 | 1,881.1 |
| R006-P003-T08-R009 | EP3C55F484C6 | 5,636 | 53.23 | 1,412.5 | 250.6 |
| R006-P003-T08-R010 | Kec- EP4CE55F23C | 5,636 | 51.76 | 1,373.6 | 243.7 |
| R006-P003-T08-R011 | 5CEFA7F23C6 | 2,679 | 60.11 | 1,595.0 | 595.4 |
| R006-P003-T08-R012 | cak 1,088 41 |  |  |  |  |
| R006-P003-T08-R013 | EP2S15F484C3 | 3,732 | 86.96 | 2,307.7 | 618.4 |
| R006-P003-T08-R014 | -256 EP3SE50F484C | 3,738 | 261.85 | 6,948.6 | 1,858.9 |
| R006-P003-T08-R015 | EP4S230F29C2 | 3,675 | 278.47 | 7,389.7 | 2,010.8 |
| R006-P003-T08-R016 | 5SGSMD3E1H | 3,647 | 328.62 | 8,720.5 | 2,391.2 |
| R006-P003-T08-R017 | EP2AGX45CU | 2,980 | 211.24 | 4,750.0 | 1,594.0 |
| R006-P003-T08-R018 | EP3C55F484C6 | 5,636 | 53.23 | 1,196.9 | 212.4 |
| R006-P003-T08-R019 | Kec- EP4CE55F23C | 5,636 | 51.76 | 1,164.0 | 206.5 |
| R006-P003-T08-R020 | 5CEFA7F23C6 | 2,679 | 60.11 | 1,351.6 | 504.5 |
| R006-P003-T08-R021 | cak 832 37 |  |  |  |  |
| R006-P003-T08-R022 | EP2S15F484C3 | 3,732 | 86.96 | 1,955.5 | 524.0 |
| R006-P003-T08-R023 | -384 EP3SE50F484C | 3,738 | 261.85 | 5,888.1 | 1,575.2 |
| R006-P003-T08-R024 | EP4S230F29C2 | 3,675 | 278.47 | 6,261.9 | 1,703.9 |
| R006-P003-T08-R025 | 5SGSMD3E1H | 3,647 | 328.62 | 7,389.6 | 2,026.2 |
| R006-P003-T08-R026 | EP2AGX45CU | 2,980 | 211.24 | 3,687.1 | 1,237.3 |
| R006-P003-T08-R027 | EP3C55F484C6 | 5,636 | 53.23 | 929.1 | 164.8 |
| R006-P003-T08-R028 | Kec- EP4CE55F23C | 5,636 | 51.76 | 903.5 | 160.3 |
| R006-P003-T08-R029 | 5CEFA7F23C6 | 2,679 | 60.11 | 1,049.1 | 391.6 |
| R006-P003-T08-R030 | cak 576 33 |  |  |  |  |
| R006-P003-T08-R031 | EP2S15F484C3 | 3,732 | 86.96 | 1,517.9 | 406.7 |
| R006-P003-T08-R032 | -512 EP3SE50F484C | 3,738 | 261.85 | 4,570.4 | 1,222.7 |
| R006-P003-T08-R033 | EP4S230F29C2 | 3,675 | 278.47 | 4,860.6 | 1,322.6 |
| R006-P003-T08-R034 | 5SGSMD3E1H | 3,647 | 328.62 | 5,736.0 | 1,572.8 |

## R006-P003-T09 · PDF 第 3 页 · Table II

TABLE  II.     PERFORMANCES OF KECCAK CIRCUITS ON XILINX

[原表](R006-P003-T09.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 | 列4 | 列5 |
| --- | --- | --- | --- | --- | --- |
| R006-P003-T09-R001 | SHA xc5vlx50- | 1,054 | 97.13 | 1,130.3 | 1,072.4 |
| R006-P003-T09-R002 | 1,024 88 |  |  |  |  |
| R006-P003-T09-R003 | -512 xc6slx75- | 928 | 56.25 | 654.5 | 705.3 |
| R006-P003-T09-R004 | xc6vlx75t- | 858 | 93.62 | 1,089.4 | 1,269.7 |
| R006-P003-T09-R005 | xc7k70t- | 1,363 | 120.42 | 1,401.3 | 1,028.1 |
| R006-P003-T09-R006 | xc3s1000- | 3,632 | 95.45 | 2,618.0 | 720.8 |
| R006-P003-T09-R007 | xc4vlx60- | 3,622 | 185.05 | 5,075.6 | 1,401.3 |
| R006-P003-T09-R008 | cak 1,152 42 xc5vlx50- | 1,647 | 137.01 | 3,757.9 | 2,281.6 |
| R006-P003-T09-R009 | xc6vlx75t- | 1,181 | 251.70 | 6,903.7 | 5,845.7 |
| R006-P003-T09-R010 | xc7k70t- | 1,416 | 309.69 | 8,494.4 | 5,998.9 |
| R006-P003-T09-R011 | xc3s1000- | 3,632 | 95.45 | 2,532.8 | 697.4 |
| R006-P003-T09-R012 | xc4vlx60- | 3,622 | 185.05 | 4,910.5 | 1,355.8 |
| R006-P003-T09-R013 | cak 1,088 41 xc5vlx50- | 1,647 | 137.01 | 3,635.6 | 2,207.4 |
| R006-P003-T09-R014 | xc6vlx75t- | 1,181 | 251.70 | 6,679.2 | 5,655.6 |
| R006-P003-T09-R015 | xc7k70t- | 1,416 | 309.69 | 8,218.2 | 5,803.8 |
| R006-P003-T09-R016 | xc3s1000- | 3,632 | 95.45 | 2,146.3 | 590.9 |
| R006-P003-T09-R017 | xc4vlx60- | 3,622 | 185.05 | 4,161.1 | 1,148.8 |
| R006-P003-T09-R018 | cak 832 37 xc5vlx50- | 1,647 | 137.01 | 3,080.8 | 1,870.5 |
| R006-P003-T09-R019 | xc6vlx75t- | 1,181 | 251.70 | 5,659.8 | 4,792.4 |
| R006-P003-T09-R020 | xc7k70t- | 1,416 | 309.69 | 6,963.9 | 4,978.0 |
| R006-P003-T09-R021 | xc3s1000- | 3,632 | 95.45 | 1,666.0 | 458.7 |
| R006-P003-T09-R022 | xc4vlx60- | 3,622 | 185.05 | 3,229.9 | 891.8 |
| R006-P003-T09-R023 | cak 576 33 xc5vlx50- | 1,647 | 137.01 | 2,391.4 | 1,451.9 |
| R006-P003-T09-R024 | xc6vlx75t- | 1,181 | 251.70 | 4,393.3 | 3,720.0 |
| R006-P003-T09-R025 | xc7k70t- | 1,416 | 309.69 | 5,405.6 | 3,817.5 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— High-speed hardware for Keccak, which was selected  as a new standard hash function named SHA-3, was developed and  its performance was evaluated against SHA-1 and -2 circuits  through the use of various FPGA platforms. The results showed  that Keccak is suitable for high-speed hardware implementations,  but it is getting harder to implement on new FPGA devices, due to  the current trends in architecture for state-of-the-art FPGAs. We  also clarify the drawbacks of Keccak due to its structure.  Keywords—Hash Function; Keccak; Cryptographic Circuit;  SHA-3; FPGA implementation  

### PDF 第 1 页

A hash function is a fundamental function, which  compresses arbitrary length data into fixed length data. SHA-1  and -2 \[1\] were standardized by NIST (National Institute of  Standards and Technology) and are widely used in MAC  (Message Authentication Code) and digital signatures, however  security issues have been raised. Therefore, NIST started the  SHA-3 competition \[2\] to select a new hash function SHA-3 in  2007, and 64 algorithms were proposed. After three international  workshops, Keccak \[3\] from Belgium was selected as SHA-3 in  October 2012 \[1\].  

### PDF 第 1 页

Keccak has a new structure called sponge function shown in  Fig. 1, where random permutations are repeated with a wide data  bus. The structure is suitable for high-speed hardware, but the  wide bus connection for state (intermediate value) registers and  an irregular shift operation make it difficult to achieve a small  implementation. Recently, use of FPGA (Field Programmable  Gate Array) had expanded rapidly, and internal logic cells have  become more complex in order to reduce the delay caused by  wiring interconnections. Therefore, Keccak seems not to be  suitable for FPGAs. Many papers on FPGA implementation of  Keccak were published \[4\]-\[24\], but many of them evaluated  only core part of Keccak and mapping onto FPGA was not  conducted. None of them used the newest devices Kintex-7 and  Stratix V. In order to fully investigate this, we designed Keccak  and SHA-1 and -2 circuits that support all the hash lengths with  interface circuit and also 2-, 3-, 4-, and 6-round unrolled  architectures.  Performances  of  these  circuits  were  comprehensively evaluated on available Xilinx and Altera FPGAs.   

### PDF 第 1 页

Keccak generates 224-, 256-, 384-, or 512-bit hash value  from arbitrary length message M. At first, M is divided into n r- bit blocks M(1), M(2), … , M(n), where r is 1152, 1088, 832, or 576  bits (18, 17, 13, or 9 64-bit words) for 224-, 256-, 384-, or 512- bit hash value,  respectively. The size of internal state (to hold  intermediate value) is a 1,600 bit set arranged to 5×5 64-bit word  matrix )4 , 0 (  \] , \[ ≤ ≤ y x y x S , and initialized to zero. Then  message addition is conducted as described in equation (1),  where, M(i)\[x+5×y\] is a sub 64-bit block of M(i).   

### PDF 第 1 页

) 64 / 5 (       \] 5 \[ \] , \[ \] , \[ ) ( r y x y x M y x S y x S i < × + × + ⊕ =      (1)  Then, a random permutation P called Keccak-f\[1600\] function is  applied to the state. When the message addition and the  permutation are repeated for all the n message blocks M(i), 3.5, 4,  6, or 8 words (224, 256, 384, or 512 bits) out of the 25-word  state are output as a hash value.  

### PDF 第 1 页

Figs. 2 and 3 show Keccak circuit and Keccak-f\[1600\]  function block, respectively. All registers and buses are 64 bits.  State registers are updated by sequentially selecting one out of  18 data buses and then XORing input message block M (i)  according to equation (1). At this time, other registers hold their  values. It takes additional cycles for the message input, but no  extra I/O buffer is required. After the message input, the state  registers are updated 24 times by Keccak-f\[1600\] function block,    Fig 1. Sponge function of Keccak  

### PDF 第 2 页

words can be divided into five sections in  vertical, and each section processes 5  words. It seems that circuit size can be  reduced to 1/5 by using the one section  five times to process 5×5 words (1,600  bits). However, it is not possible because  of irregular bit shift of ρ&π step. 25-bits  slice  implementation  with  64-clock  operation is also very difficult. By  dividing the Keccak-f\[1600\] circuit block  into, θ, ρ&π, and χ blocks, it is possible  to use 1/5 section for each block. However, it requires large  amount of selectors, and is not negligible for Keccak-f\[1600\]  circuit that consists of very simple logical operation. As a result,  hardware size and a number operating clocks for the use of 1/5  section are increased in comparison to a straightforward  architecture. Therefore, function block is not divided into sub- blocks in our implementation. In contrast, it is expected to  improve throughput by processing several rounds in one clock  cycle, because the logical operation of one round is very simple  for one cycle. Thus five architectures that process 1, 2, 3, 4 and 6  rounds in 1 clock are designed and their performance in speed  and size are compared in the next section.  

### PDF 第 2 页

Keccak circuit was designed in Verilog-HDL and was  implemented on six Xilinx FPGAs (Spartan-3, Virtex-4, Virtex- 5, Spartan-6, Virtex-6, Kintex-7) and eight Altera FPGAs (Arrira  II, Cyclone III, Cyclone IV, Cyclone V, Stratix II, Stratix III,  Stratix IV, Stratix V) by using Xilinx ISE WebPACK Release  13.7 and Altera Quartus II Web Edition Ver. 13.10, respectively.   Then, following four items are evaluated.  1. Speed: Maximum operating frequency, clock cycles  (including message input cycle), and throughput.  2. Size: Numbers of slice (for Xilinx FPGAs), those of LE  (for Altera Cyclone III / IV), and those of ALM (for Altera  Arrira II, Cyclone V, Stratix II, III, IV, V).  3. Power  Consumption:  Switching  simulation  based  evaluation at 10-MHz operation.  4. Circuit Efficiency: throughput divided by circuit size.  Figs. 4 and 5 show structures of slice and LE (Logic  Element) / ALM (Adaptive Logic Module) that are basic cells of  Xilinx and Altera FPGAs. The cells consist of general purpose  logic gate LUT (Look Up Table), carry logic, register, and other  control selectors, but their structures are different in each FPGA.  Therefore, the hardware size cannot be compared between  different FPGAs. Therefore, numbers of LUTs and registers  would be more suitable to compare the performance in size  between different types of FPGA. However, slice and LE/ALM  are used in this paper, because large number of LUTs or registers  in the slice and LE/ALM, are not used to make space for the  complicated bus wiring.   

### PDF 第 2 页

Tables I and II are SHA-1, SHA-256, SHA-512, and Keccak  implementation results for Xilinx, and Tables III and IV are  those for Altera. Due to space limitations, only 1 round / clock  version for a 512-bit hash value is shown in the tables. Hardware  efficiency is throughput divided by circuit size, and thus higher  

### PDF 第 2 页

Fig. 2.  State registers and global wire connection of  Keccak circuit.  

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

6-input LUT 

### PDF 第 2 页

4-input LUT 

### PDF 第 2 页

4-input LUT 

### PDF 第 3 页

value means that higher speed is achieved with smaller circuit, or  simply better performance. Performances for Keccak-224, -256,  -384, and -512 are evaluated here, but they are the same circuit  and only modes for the hash length are different. Therefore,  circuit sizes in the table for the four algorithms are the same. The  authors are not aware of any conventional work which supports  the hash lengths in one circuit. Many conventional works evaluated  only the core part of the Keccak circuit which has a few hundreds  I/O ports without an interface circuit. However, the core with  a few hundred ports cannot be implemented on actual FPGA  devices due to insufficient number of I/O pins. Figs. 6 and 7  show hardware size versus throughput for five architectures  (Keccak 1, 2, 3, 4, and 6 perform 1, 2, 3, 4, and 6 rounds in  one clock cycle) implemented on various FPGA devices.  

### PDF 第 3 页

First, performance on Xilinx devices is described below.  SHA-1, -256, and -512 were successfully implemented, and can  also be implemented on devices smaller than those in Table I. In  contrast, the place and route process failed or took an extremely  long processing time was required for implementing Keccak  when slice usage was higher than 40%. This is because the bus  widths of SHA-1, -256, and -512 are only 32 or 64 bits, while  Keccak requires 1,600-bit buses and irregular cyclic shift  operations. All the 1-6 round/clock architectures were successfully  implemented on Virtex-4 and Virtex-5. In contrast, none of them  could be implemented on Spartan-6, and the 1-round/clock  version can only be implemented on Virtex-6. Kintex-7 and  Spartan-3 could only implement the 1- and 2-round versions.  

### PDF 第 3 页

The implementation failures in new devices Spartan-6, Virtex-6  and Kintex-7 is largely caused by trend of FPGA. As shown in  Fig. 4, larger LUTs and more registers are integrated in one slice  of the new devices to perform larger operation in local area and  to reduce delay time caused by interconnections between slices.  However, Keccak that requires simple logical operations and its  complicated interconnection goes against the trend.  

### PDF 第 3 页

A number of register in the slice of Spaltan-6, Virtex-6, and  Kintx-7 are doubled from Virtex-4 and -5, and thus more data  can be integrated in the slice, but it makes wiring density higher.   In some cases, insertion of unused registers (to relax wiring  density) makes place & route possible. The slice of the low-end  device Spartan-3 is very simple, but it can only implement 1-  and 2-round / clock versions. It is thought that the synthesis tool  is prepared for such large (1,600 bits) data bus to implement in  the low-end devices.  

### PDF 第 3 页

Size Through Efficienc (LE, -put (Kbps/LE ALM) (Mbps) Kbps/AL EP2AGX45CU 616 66.76 402.1 652.8 EP3C55F484C6 1,061 82.18 495.0 466.6 EP4CE55F23C 1,049 48.32 291.0 277.5 5CEFA7F23C6 369 100.25 603.9 1,636.5 EP2S15F484C3 616 106.35 640.6 1,039.9 EP3SE50F484C 620 157.95 951.4 1,534.6 EP4S230F29C2 620 153.59 925.1 1,492.1 5SGSMD3E1H 614 196.85 1,185.7 1,931.2 EP2AGX45CU 1,332 65.77 467.7 351.1 EP3C55F484C6 1,971 47.04 334.5 169.7 EP4CE55F23C 1,975 47.42 337.2 170.7 5CEFA7F23C6 597 51.79 368.3 616.9 EP2S15F484C3 1,347 102.85 731.4 543.0 EP3SE50F484C 1,349 146.50 1,041.8 772.3 EP4S230F29C2 1,354 147.69 1,050.2 775.7 5SGSMD3E1H 1,344 186.88 1,328.9 988.8 EP2AGX45CU 3,942 43.75 509.1 129.2 EP3C55F484C6 4,710 38.12 443.6 94.2 EP4CE55F23C 4,710 38.12 443.6 94.2 5CEFA7F23C6 2,038 42.11 490.1 240.5 EP2S15F484C3 4,016 87.97 1,023.7 254.9 EP3SE50F484C 4,014 124.64 1,450.4 361.3 EP4S230F29C2 4,002 126.82 1,475.8 368.8 5SGSMD3E1H 3,926 151.15 1,758.8 448.0 

### PDF 第 3 页

Size Through Efficienc (LE, -put (Kbps/LE ALM) (Mbps) Kbps/AL EP2AGX45CU 2,980 211.24 5,794.0 1,944.3 EP3C55F484C6 5,636 53.23 1,460.0 259.0 EP4CE55F23C 5,636 51.76 1,419.8 251.9 5CEFA7F23C6 2,679 60.11 1,648.6 615.4 EP2S15F484C3 3,732 86.96 2,385.3 639.1 EP3SE50F484C 3,738 261.85 7,182.1 1,921.4 EP4S230F29C2 3,675 278.47 7,638.1 2,078.4 5SGSMD3E1H 3,647 328.62 9,013.7 2,471.5 EP2AGX45CU 2,980 211.24 5,605.5 1,881.1 EP3C55F484C6 5,636 53.23 1,412.5 250.6 EP4CE55F23C 5,636 51.76 1,373.6 243.7 5CEFA7F23C6 2,679 60.11 1,595.0 595.4 EP2S15F484C3 3,732 86.96 2,307.7 618.4 EP3SE50F484C 3,738 261.85 6,948.6 1,858.9 EP4S230F29C2 3,675 278.47 7,389.7 2,010.8 5SGSMD3E1H 3,647 328.62 8,720.5 2,391.2 EP2AGX45CU 2,980 211.24 4,750.0 1,594.0 EP3C55F484C6 5,636 53.23 1,196.9 212.4 EP4CE55F23C 5,636 51.76 1,164.0 206.5 5CEFA7F23C6 2,679 60.11 1,351.6 504.5 EP2S15F484C3 3,732 86.96 1,955.5 524.0 EP3SE50F484C 3,738 261.85 5,888.1 1,575.2 EP4S230F29C2 3,675 278.47 6,261.9 1,703.9 5SGSMD3E1H 3,647 328.62 7,389.6 2,026.2 EP2AGX45CU 2,980 211.24 3,687.1 1,237.3 EP3C55F484C6 5,636 53.23 929.1 164.8 EP4CE55F23C 5,636 51.76 903.5 160.3 5CEFA7F23C6 2,679 60.11 1,049.1 391.6 EP2S15F484C3 3,732 86.96 1,517.9 406.7 EP3SE50F484C 3,738 261.85 4,570.4 1,222.7 EP4S230F29C2 3,675 278.47 4,860.6 1,322.6 5SGSMD3E1H 3,647 328.62 5,736.0 1,572.8 

### PDF 第 3 页

Through Efficienc -put (Kbps/ (Mbps) Slice) xc3s1000- 597 53.53 322.5 540.1 xc5vlx50- 269 137.19 826.4 3,072.1 xc6slx75- 237 73.70 444.0 1,873.2 xc5vlx50- 269 137.19 826.4 3,072.1 xc6vlx75t- 313 101.02 608.5 1,944.1 xc7k70t- 226 167.81 1,010.8 4,472.7 xc3s1000- 1,200 50.83 361.5 301.2 xc4vlx60- 1,173 98.93 703.5 599.8 xc5vlx50- 509 149.01 1,059.6 2,081.8 xc6slx75- 448 72.74 517.2 1,154.6 xc6vlx75t- 464 125.63 893.4 1,925.3 xc7k70t- 378 177.87 1,264.9 3,364.2 xc3s1000- 2,789 41.08 478.0 171.4 xc4vlx60- 2,705 85.21 991.5 366.5 xc5vlx50- 1,054 97.13 1,130.3 1,072.4 xc6slx75- 928 56.25 654.5 705.3 xc6vlx75t- 858 93.62 1,089.4 1,269.7 xc7k70t- 1,363 120.42 1,401.3 1,028.1 

### PDF 第 3 页

Through Efficienc -put (Kbps/ (Mbps) Slice) xc3s1000- 3,632 95.45 2,618.0 720.8 xc4vlx60- 3,622 185.05 5,075.6 1,401.3 xc5vlx50- 1,647 137.01 3,757.9 2,281.6 xc6vlx75t- 1,181 251.70 6,903.7 5,845.7 xc7k70t- 1,416 309.69 8,494.4 5,998.9 xc3s1000- 3,632 95.45 2,532.8 697.4 xc4vlx60- 3,622 185.05 4,910.5 1,355.8 xc5vlx50- 1,647 137.01 3,635.6 2,207.4 xc6vlx75t- 1,181 251.70 6,679.2 5,655.6 xc7k70t- 1,416 309.69 8,218.2 5,803.8 xc3s1000- 3,632 95.45 2,146.3 590.9 xc4vlx60- 3,622 185.05 4,161.1 1,148.8 xc5vlx50- 1,647 137.01 3,080.8 1,870.5 xc6vlx75t- 1,181 251.70 5,659.8 4,792.4 xc7k70t- 1,416 309.69 6,963.9 4,978.0 xc3s1000- 3,632 95.45 1,666.0 458.7 xc4vlx60- 3,622 185.05 3,229.9 891.8 xc5vlx50- 1,647 137.01 2,391.4 1,451.9 xc6vlx75t- 1,181 251.70 4,393.3 3,720.0 xc7k70t- 1,416 309.69 5,405.6 3,817.5 

### PDF 第 4 页

Throughputs of 8,218 and 5,406 Mbps of Keccak-256 and - 512 in Kintex-7 is 6.5 and 3.9 times higher than 1,264 and 1,401  Mbps of SHA-256 and -512. However, hardware efficiency of  Keccak-256 and -512 is 5,803 and 3,817 Kbps/slice those are  only 1.7 and 3.6 times higher than 3,364 and 1,072 Kbps/slice of  SHA-256 and -512. This is thought to be caused by the waste of  slices due to the large wiring area. The unrolled architecture that  performs multiple rounds in one clock reduced a number of  clock cycles, but operating frequency was drastically decreased,  and thus throughputs became lower. In general, fewer clock  cycles of the unrolled architecture compensates the decrease of  operating frequency, and higher throughput is obtained.  However, Keccak cannot utilize the advantage of the unrolled  architecture due to the wiring problem.  

### PDF 第 4 页

Next, Keccak circuits on Altera devices are described.  6  round/clock architecture could not be mapped on Arria II,  Cyclone V, Stratix IV and Stratix V that are fabricated by newer  40-nm and 28-nm semiconductor processes. Except that, all  circuits were successfully implemented on all the FPGAs. As  shown in Figs. 4 and 5, basic cells LE and ALM of Altera are  simpler than Slice of Xilinx, and thus wiring resources are larger  than Xilinx. As a result, most of the Keccak circuits could be  implemented. The highest throughputs of 8,720 and5,736Mbps  for Keccak-256 and -512 in Stratix V are almost same as Kintex-7.  Those values are 6.6 and 3.3 times higher than 1,328 and 1,758  Mbps of SHA-256 and -512. Hardware efficiencies of 2,391 and  1,572 Kbps/ALM of Keccak-256 and -512 are 2.4 and 3.2 times  higher than 988 and 448 Kbps/ALM of SHA-256/-512.  Throughputs of unrolled architecture for new devices decrease  drastically as the number of rounds/clock increase. In contrast, 2  and 3 rounds/clock versions for old devices such as Cyclone or  Stratix II increase, because the devices have lager space for wiring.  

### PDF 第 4 页

Power consumption was evaluated by using power analysis  tools with VCD (Value Change Dump) files created by Verilog- HDL simulation. Figs. 8 and 9 show the power consumption of  SHA-1, -256, -512 and Keccak-512 circuits on Xilinx and Altera  devices. Static power highly depends on the device but not on  the algorithms, thus only dynamic power is taken account here.  In general, high-speed implementations consume more power,  and thus power consumption per throughput (Gbps) shown in  Figs. 10 and 11 are used for the performance comparison. Note  that some implementations of SHA-1, SHA-256, and SHA-512  did not achieve throughput over 1 Gbps. The power  consumption of Keccak-512 is extremely high, but its  

### PDF 第 4 页

throughput is also high. As a result, power consumptions per  throughput are comparable to other algorithms for Altera devices  in Fig. 11. Moreover, those of Keccack-512 are lower than those  of SHA-256 and -512 in Stratixs. In contrast, those of Keccak- 512 are quite high in Xilinx devices as shown in Fig. 10.  

### PDF 第 4 页

    Fig. 6. Hardware resources vs throughput on Xilinx  

### PDF 第 4 页

    Fig. 7.  Hardware resources vs throughput on Altera.  

### PDF 第 5 页

Operating power is consumed by register switching and  combinatorial circuits connected to the registers. Sizes of state  registers in SHA-256 and -512 circuits are 1,024 and 2,048 bits;  those are not so different from 1,600 bits of Keccak. However,  SHA-256 or -512 use ten 32- or 64-bit adders that contain many  XOR gates with high switching probability while logic in  Keccak-f\[1600\] is very simple. The hardware size of 1- round/clock Keccak circuit is smaller than that of SHA-512 as  shown in Fig. 7. Despite all of that, power consumption of  Keccak circuits are very high at the same 10-MHz operation in  Figs 8 and 9. It seems that large stray capacitance of wiring area,  especially in Xilinx devices, cause this. On the other hand, SHA- 1 that has a similar structure of SHA-256 and -512, but the size  of the state register is 832 bits and the number of 32-bit adders is  only four. Therefore, its power consumption is extremely low as  shown in Figs. 8 and 9.  

### PDF 第 5 页

In this paper, we developed five hardware architectures for  Keccak, which was selected as a new standard hash algorithm  SHA-3, and also designed circuits for the current standard hash  algorithms SHA-1, -256, -512. They were implemented on  available Xilinx and Altera FPGAs comprehensively, and their  performance in terms of speed, size, and power consumption  were evaluated. By investigating the results with structures of  basic cells in each FPGA, the following characteristics of  Keccak were clarified.  1. Keccak updates 1,600 bits of state registers in one clock  cycle by using simple logical operations is suitable for  high-speed circuits.  2. However, Keccak requires a large wiring area which is not  suitable for newer FPGAs where basic logic cells have  become larger to reduce interconnections.  3. The unrolled architecture performs multiple round  operations in one clock cycle making the throughput  decrease rather than increase, especially for new FPGAs.  4. Power consumption is extremely high, especially in Xilinx  devices. This is thought to be caused by large and  complicated wiring.  As a future work, we will optimize the Keccak circuit for  FPGAs with careful consideration of FPGA structure.  

### PDF 第 5 页

\[1\] “FIPS 180-4, Secure Hash Standard (SHS),” Mar. 2012.  http://csrc.nist.gov/publications/fips/fips180-4/fips-180-4.pdf.  \[2\]  “Cryptographic Hash Algorithm Competition”   http://csrc.nist.gov/groups/ST/hash/sha-3/index.html  \[3\] G.  Bertoni,  et.  al.,  “The  Keccak  sponge  function  family.”  http://keccak.noekeon.org/  \[4\] E. Homsirikamol, et. al., “Comparing Hardware Performance of Fourteen  Round Two SHA-3 Candidates Using FPGAs,” Cryptology ePrint:  2010/445, 2010.  \[5\] S. Matsuo, et. al., “How Can We Conduct Fair and Consistent Hardware  Evaluation for SHA-3 Candidates?”  \[6\] OpenCores,  “SHA3  Core  specification  Rev.  0.1,”  Jan.  2013.  http://opencores.org/project,sha3  \[7\] Kris Gaj, et. al, “Fair and Comprehensive Methodology for Comparing  Hardware Performance of Fourteen Round Two SHA-3 Candidates Using  FPGAs,” CHES2010, LNCS 6225, pp. 264-278, 2010.  \[8\] Kris Gaj, et. al., “Comprehensive Comparison of Hardware Performance of  Fourteen Round 2 SHA-3 Candidates with 512-bit Outputs Using Field  Programmable Gate Arrays,” The 2nd SHA-3 Candidate Conference, 2010.  

### PDF 第 5 页

\[9\] B. Baldwin, et. al., “FPGA Implementations of the Round Two SHA-3  Candidates,” The 2nd SHA-3 Candidate Conf., 2010.  \[10\] A. Akin, et. al., “Efficient Hardware Implementations of High Throughput  SHA-3 Candidates Keccak, Luffa and Blue Midnight Wish for Single- and  Multi-Message Hashing,” SIN ’10, pp. 168-177, 2010.  \[11\] X. Guo, et. al., “On The Impact of Target Technology in SHA-3 Hardware  Benchmark Rankings,” Cryptology ePrint: 2010/536, 2010.  \[12\] Z. Chen, et. al., “Data-Oriented Performance Analysis of SHA-3 Candidates  on FPGA Accelerated Computers" DATE 2011, pp. 1-6, 2011.  \[13\] S. Kerckhof, et. al., “Compact FPGA Implementations of the Five SHA-3  Finalists,” CRYPT II Hash Workshop 2011, May 2011.  \[14\] M. U. Sharif, et. al., “Use of Embedded FPGA Resources in  Implementations of Five Round Three SHA-3 Candidates,” CRYPT II Hash  Workshop 2011, 2011.  \[15\] E. Homsirikamol, et. al., “Throughput vs. Area Trade-offs in High-Speed  Architectures of Five Round 3 SHA-3 Candidates Implemented Using  Xilinx and Altera FPGAs,” CHES2011, LNCS 6917, pp. 491-506, 2011.  \[16\] Y. Jararweh, et. al., “Hardware Performance Evaluation of SHA-3  Candidate Algorithms,” J. Information Security, 3(2), pp. 69-76, 2012.  \[17\] B. Jungk, “Evaluation of Compact FPGA Implementations for All SHA-3  Candidates,” The 3rd SHA-3 Candidate Conf., 2012.  \[18\] M. Knezevic, et. al., “Fair and Consistent Hardware Evaluation of Fourteen  Round Two SHA-3 Candidates,” IEEE Trans. VLSI Systems, 20(5), pp.  827-840,  2012.  \[19\] G. Provelengios, et. al., “FPGA-Based Design Approaches of Keccak Hash  Function,” DSD 2012, pp. 648-653.  2012.  \[20\] K. Latif, et. al, “ Look-Up Table Based Implementations of SHA-3  Finalists: JH, Keccak and Skein,” KSII Transaction on Internet and  Information Systems, 6(9), pp. 2388-2404,  2012.  \[21\] A. Gholipour, et. al, “Throughput Optimum Architecture of KECCAK Hash  Function,” Int. J. Computer and Electrical Engineering, 4(6),  2012.  \[22\] F. D. Pereira, et. al., “Exploiting Parallelism on Keccak FPGA and GPU  Comparison,” Parallel & Cloud Computing, 2(1), pp. 1-6, 2013.  \[23\] M. Srivastav, et. al., “Design and benchmarking of an ASIC with five SHA- 3 finalist candidates,” J. of Microprocessors and Microsystems in the special  issue of Digital System Security and Safety, 37(2), pp. 246-257,  2013.  \[24\] B. Jungk et. al., “A systematic design space exploration of KECCAK,”  ReCoSoC 2013, pp. 1-8,  2013.  

### PDF 第 5 页

  Fig. 8.  Power consumption on Xilinx devices  

### PDF 第 5 页

  Fig. 9.  Power consumption on Altera devices  

### PDF 第 5 页

  Fig. 10.  Power consumption per Gbps on Xilinx devices  

### PDF 第 5 页

  Fig. 11.  Power consumption per Gbps on Alera devices  

