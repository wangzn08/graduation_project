# IMPLEMENTASI ENCODER REED-SOLOMON PADA FPGA BERBASIS CCSDS (REED-SOLOMON ENCODER IMPLEMENTATION ON FPGA BASED ON CCSDS)

[PDF](../../../references/RS/R155-2015.pdf) · SHA-256 891bd48f991e7c8b27db8566ca89f853809b109b3381d5b52c790bd100988a5c

共 5 个表格区域、25 行、104 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R155-P004-F01 · PDF 第 4 页 · Table 2-1

Tabel 2-1: NILAI KOEFISIEN GENERATOR POLINOMIAL G(x)

[原表](R155-P004-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | G32 | G31 | G30 | G29 | G28 | G27 | G26 | G25 | G24 | G23 | G22 | G21 | G20 | G19 | G18 | G17 | G16 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R155-P004-F01-R001 | Koefisien | G(x) 1 | 91 | 127 | 86 | 16 | 30 | 13 | 235 | 97 | 165 | 8 | 42 | 54 | 86 | 171 | 32 | 113 |

## R155-P006-F01 · PDF 第 6 页 · Table 3-1

Tabel 3-1: GERBANG PERKALIAN PADA ENCODER RS(255,223)

[原表](R155-P006-F01.png) · 提取方式 pdf_text

| 行号 | *Bit | Tabel 3-1: GERBANG Rangkaian Gerbang hasil perkalian | PERKALIAN PADA Perkalian XOR 8-bit ci=00110110 melambangkan Gerbang | ENCODER RS(255,223) untuk A(a7a6a5a4a3a2a1a0) ci=XOR(a5,a4,a2,a1) | 列5 |
| --- | --- | --- | --- | --- | --- |
| R155-P006-F01-R001 | Gerbang 1/31 | Gerbang 2/30 |  | Gerbang 4/28 | Gerbang 5/27 |
| R155-P006-F01-R002 | Konstanta 91 | Konstanta 127 | Konstanta 86 | Konstanta 16 | Konstanta 30 |
| R155-P006-F01-R003 | c7=00110110 | 00101010 | 10100110 | 11111000 | 00101000 |
| R155-P006-F01-R004 | c6=00101101 | 10111111 | 01110101 | 00000100 | 00111100 |
| R155-P006-F01-R005 | c5=00010110 | 01011111 | 00111010 | 10000010 | 10011110 |
| R155-P006-F01-R006 | c4=00001011 | 10101111 | 10011101 | 01000001 | 11001111 |
| R155-P006-F01-R007 | c3=00000101 | 01010111 | 11001110 | 10100000 | 01100111 |
| R155-P006-F01-R008 | c2=00000010 | 10101011 | 11100111 | 11010000 | 10110011 |
| R155-P006-F01-R009 | c1=10110111 | 11111111 | 11010101 | 00010000 | 11110001 |
| R155-P006-F01-R010 | c0=01101101 | 01010101 | 01001100 | 11110000 | 01010000 |
| R155-P006-F01-R011 | Gerbang 6/26 | Gerbang 7/25 | Gerbang 8/24 | Gerbang 9/23 | Gerbang 10/22 |
| R155-P006-F01-R012 | Konstanta 13 | Konstanta 235 | Konstanta 97 | Konstanta 165 | Konstanta 8 |
| R155-P006-F01-R013 | 10010000 | 00001101 | 00000010 | 10100011 | 11110000 |
| R155-P006-F01-R014 | 01011000 | 00001011 | 10000011 | 01110010 | 00001000 |
| R155-P006-F01-R015 | 00101100 | 00000101 | 11000001 | 10111001 | 00000100 |
| R155-P006-F01-R016 | 10010110 | 00000010 | 01100000 | 01011100 | 10000010 |

## R155-P009-F01 · PDF 第 9 页 · Table 3-2

Tabel 3-2: MATRIKS DUAL BASIS DAN RANGKAIAN LOGIKA YANG DIBUTUHKAN

[原表](R155-P009-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 |
| --- | --- | --- | --- |
| R155-P009-F01-R001 | Jurnal Teknologi | Dirgantara Vol. 12 | No. 2 Desember 2014:116-127 |

## R155-P010-F01 · PDF 第 10 页 · Table 4-1

Tabel 4-1: PERBANDINGAN EFISIENSI GERBANG LOGIKA RS(255,223)

[原表](R155-P010-F01.png) · 提取方式 pdf_text

| 行号 | Tabel 4-1: PERBANDINGAN Rangkaian | Implementasi EFISIENSI GERBANG LOGIKA Hasil Perancangan | Encoder Reed-.....(Patria Rachman Hakim et al.} RS(255,223) Modul IP-core |
| --- | --- | --- | --- |
| R155-P010-F01-R001 | Logic Combinatorial | 303 | 599 |
| R155-P010-F01-R002 | Logic Register | 273 | 473 |
| R155-P010-F01-R003 | Memori Bit | 0 | 0 |

## R155-P011-F01 · PDF 第 11 页 · Table 4-2

Tabel 4-2: PERBANDINGAN KEBUTUHAN GERBANG LOGIKA SISTEM PDH

[原表](R155-P011-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | 列2 | 列3 |
| --- | --- | --- | --- |
| R155-P011-F01-R001 | Jurnal Teknologi Dirgantara Vol. 12 No. 2 Desember | 2014:116-127 |  |
| R155-P011-F01-R002 | Logic Combinatorial | 3229 | 1275 |
| R155-P011-F01-R003 | Logic Register | 1603 | 800 |
| R155-P011-F01-R004 | Memori Bit | 0 | 92160 |

## 正文指标与公式原文

### PDF 第 1 页

  One of the function of Payload Data Handling (PDH) system on a satellite is to do  channel coding on satellite image data. CCSDS (Consultative Committee for Space Data  Systems) recommends the use of Reed-Solomon (RS) encoder for this channel coding  purpose. To be able to realize high data rate transmission, RS encoder algorithm  implementation on satellite PDH system needs FPGA (Field Programmable Gate Array).  This research aims to design RS(255,223) encoder based on CCSDS and then to  implement the designed encoder on FPGA with more optimal circuit design compared to  commercial RS encoder (IP-core). Based on experiments done, the designed encoder has  some advantages in terms of efficiency of logic gate used and the performances of the  resulted output data. Furthermore, this research also develops parallel encoding  method which will be implemented on satellite PDH system. Experiment results show  that by using this parallel method, the resulted output data has a higher data rate and  does not need dummy data to be appended to the output data. It is hoped that these  two results can support current satellite PDH system development in Satellite  Technology Center.  Keywords: Channel coding, Reed-Solomon encoder, PDH, FPGA, CCSDS    

### PDF 第 1 页

  Salah satu fungsi sistem Payload Data Handling (PDH) pada sebuah satelit  adalah melakukan channel coding untuk data citra satelit. Consultative Committee for  Space Data Systems (CCSDS) telah merekomendasikan penggunaan encoder Reed- Solomon (RS) untuk keperluan channel coding tersebut. Untuk dapat merealisasikan  transmisi dengan laju data yang tinggi, maka implementasi algoritma encoder RS pada  sitem PDH satelit membutuhkan Field Programmable Gate Array (FPGA). Penelitian ini  bertujuan untuk merancang modul encoder RS(255,223) berbasis CCSDS dan  mengimplementasikan encoder tersebut pada FPGA dengan desain rangkaian yang  lebih optimal dibandingkan dengan encoder RS komersial (IP-core). Berdasarkan hasil  pengujian yang telah dilakukan, encoder yang dirancang memiliki beberapa kelebihan  dalam hal efisiensi gerbang logika yang digunakan dan tingkat kinerja data keluaran  yang dihasilkan. Selain itu, pada penelitian ini juga dikembangkan metode encoding  paralel yang akan diterapkan pada sistem PDH satelit. Hasil pengujian menunjukkan  bahwa dengan menggunakan metode tersebut, data keluaran yang dihasilkan encoder  memiliki laju data yang lebih tinggi dan tidak membutuhkan data dummy untuk  melengkapi data keluaran. Kedua hasil tersebut diharapkan dapat mendukung  pengembangan sistem PDH satelit yang dilakukan di Pusat Teknologi Satelit saat ini.  Kata kunci: Channel coding, Encoder Reed-Solomon, PDH, FPGA, CCSDS  

### PDF 第 2 页

Committee for Space Data Systems,  2011\]. Penelitian ini akan membahas  mengenai proses perancangan encoder  pada sistem PDH satelit, khususnya  perancangan algoritma koreksi Reed- Solomon (RS), yang diaplikasikan pada  Field Programmable Gate Array (FPGA).  FPGA sangat diperlukan dalam sistem  PDH satelit karena sistem PDH satelit  membutuhkan akurasi dan kecepatan  pengolahan data yang cukup tinggi.  

### PDF 第 5 页

Seluruh operasi perhitungan pada  skematik pembagian dalam Galois Field  pada Gambar 2-1 dapat dengan mudah  diimplementasikan menggunakan FPGA.  Operasi penjumlahan dalam Galois Field  misalnya  dapat  diimplementasikan  dengan hanya menggunakan gerbang  logika XOR. Sementara itu, operasi  penundaan  atau  penyimpanan  juga  dapat diimplementasikan menggunakan  gerbang D-flipflop, yang hanya berisi  gerbang primitif seperti gerbang logika  AND,  OR  dan  NOT.  Satu-satunya  kendala dalam implementasi hardware  pada skematik tersebut adalah operasi  perkalian dalam Galois Field, dimana  pada  skematik  tersebut,  diperlukan  beberapa  buah  gerbang  perkalian  terhadap sebuah konstanta yang berasal  dari polinomial generator G(x). Pada  FPGA, operasi perkalian tesebut dapat  dengan mudah direalisasikan dengan  menggunakan  modul  LUT  (look-up  

### PDF 第 6 页

table), karena modul LUT telah tersedia  pada library FPGA. Walaupun demikian,  metode LUT ini tidak efisien karena  membutuhkan jumlah memori bit yang  cukup banyak dan membutuhkan waktu  pemrosesan dalam 2 siklus clock. Untuk  menghasilkan encoder dengan kinerja  yang optimal maka dibutuhkan sebuah  modul perkalian dalam Galois Field yang  hanya membutuhkan gerbang logika  primitif yaitu gerbang AND, OR, NOT  atau XOR.  

### PDF 第 6 页

Rangkaian Gerbang Perkalian XOR 8-bit untuk A(a7a6a5a4a3a2a1a0)  

### PDF 第 6 页

*Bit hasil perkalian ci=00110110 melambangkan ci=XOR(a5,a4,a2,a1)  

### PDF 第 7 页

Sebagai contoh pada Tabel 3-1  tersebut, gerbang perkalian pertama  yang  merupakan  perkalian  variabel  A(a7,a6,a5,a4,a3,a2,a1,a0)  dengan  salah  satu koefisien generator yang bernilai  G1=91,  akan  menghasilkan  variabel  hasil perkalian C(c7,c6,c5,c4,c3,c2,c1,c0),  dimana notasi c7=00110110 merepresen- tasikan  operasi  c7=XOR(a5,a4,a2,a1),  notasi c6=00101101 merepresentasikan  c6=XOR(a5,a3,a2,a0),  dan  demikian  seterusnya. Skematik rangkaian untuk  gerbang  perkalian  pertama  tersebut  (G1=91) dapat dilihat pada Gambar 3-1,  dengan catatan bahwa rangkaian logika  tersebut  belum  mengalami  optimasi  rangkaian.  

### PDF 第 7 页

Dari Gambar 3-1, tampak bahwa  gerbang perkalian tersebut membutuhkan  20 gerbang logika XOR 1-bit, sangat  

### PDF 第 7 页

efisien dibandingkan dengan penggunaan  sebuah modul LUT (Look-Up Table) 256  byte. Jumlah gerbang tersebut masih  dapat  lebih  disederhanakan  dengan  memanfaatkan  kesamaan  sebagian  operasi yang terdapat pada beberapa  gerbang perkalian lainnya. Walaupun  demikian,  perancangan  FPGA  pada  penelitian  ini  tidak  menggunakan  diagram skematik rangkaian melainkan  menggunakan VHDL, sehingga proses  penyederhanaan rangkaian logika sulit  dilakukan. Penggunaan VHDL tersebut  dimaksudkan  agar  encoder  dapat  menghasilkan data keluaran dengan  kecepatan yang lebih tinggi. Gambar 3-2  menunjukkan algoritma yang digunakan  pada  perancangan  modul  encoder  RS(255,223) ini menggunakan VHDL. 

### PDF 第 8 页

Optimasi rangkaian lainnya yang  dilakukan yaitu mengenai operasi dual  basis  pada  modul  interleaver  dan  deinterleaver.  Pada  sistem  PDH  sebelumnya, operasi dual basis ini  dilakukan dengan menggunakan modul  LUT, sementara pada penelitian ini  digunakan metode yang sama seperti  pada  skematik  rangkaian  gerbang  perkalian pada Gambar 3-1. Penentuan  gerbang logika yang dibutuhkan dalam  operasi  dual  basis  tersebut  dapat  diperoleh dari matriks dual basis yang  telah direkomendasikan CCSDS \[The  Consultative Committee for Space Data  Systems, 2011\]. Tabel 3-2  menunjukkan  hubungan  matriks  dual  basis  dan  persamaan  gerbang  logika  yang  dibutuhkan. 

### PDF 第 9 页

    c7=XOR(a7,a6,a4,a3,a0)  c6=XOR(a7,a5,a4,a3,a1,a0)  c5=XOR(a6,a5,a4,a3,a2)  c4=XOR(a5,a4,a3)  c3=XOR(a7,a6,a5,a3,a2)  c2=XOR(a7,a6,a3,a2,a0)  c1=XOR(a2,a1)  c0=XOR(a5,a3,a0)  

### PDF 第 9 页

    c7=XOR(a7,a6,a2,a1,a0)  c6=XOR(a6,a4,a3,a1,a0)  c5=XOR(a7,a6,a5,a4,a1)  c4=XOR(a7,a6,a5,a3,a2,a1,a0)  c3=XOR(a3,a2,a0)  c2=XOR(a6,a5,a3,a1,a0)  c1=XOR(a6,a5,a3,a0)  c0=XOR(a7,a6,a5,a4,a3,a2,a1)  

### PDF 第 12 页

2014. Design and Implementation  of Payload Data Handling Based  on Field Programmable Gate Array,  

### PDF 第 12 页

Fundamentals and Applications  2nd Edition, Prentice Hall, ISBN- 13: 978-0-13-084788-1.  The Consultative Committee for Space  

### PDF 第 12 页

Data  Systems,  2011.  TM  Synchronization  and  Channel  Coding, Blue Book, CCSDS 131.0- B-2.  The Consultative Committee for Space  

