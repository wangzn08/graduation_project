# Radiation hardened SEU tolerant Reed Solomon encoder and decoder

[PDF](../../../references/RS/R156-2016.pdf) · SHA-256 c6e9fd9f9a81888b4edb70a27e92b5e37846d4b8073554db40b87ecc88511449

共 2 个表格区域、10 行、20 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R156-P004-T01 · PDF 第 4 页 · Table I

TABLE I

[原表](R156-P004-T01.png) · 提取方式 pdf_text

| 行号 | AREA COMPARISON Parameter (area in terms NAND gate) | TABLE I FOR RS (15, 11) RS(15,11) Encoder of Non SEU tolerant | ENCODER SEU tolerant |
| --- | --- | --- | --- |
| R156-P004-T01-R001 | Combinational area | 542.00 | 1004.50 |
| R156-P004-T01-R002 | Buf/Inv area | 325.75 | 510.75 |
| R156-P004-T01-R003 | Non combinational area | 194.25 | 582.75 |
| R156-P004-T01-R004 | Net Interconnect area | 146.34 | 321.52 |
| R156-P004-T01-R005 | Total cell area | 736.25 | 1587.25 |

## R156-P004-T02 · PDF 第 4 页 · Table II

TABLE II

[原表](R156-P004-T02.png) · 提取方式 pdf_text

| 行号 | AREA COMPARISON Parameter (area in terms NAND gate) | TABLE II FOR RS (15, 11) RS(15,11) Decoder of Non SEU tolerant | DECODER SEU tolerant |
| --- | --- | --- | --- |
| R156-P004-T02-R001 | Combinational area | 6164.25 | 11076.75 |
| R156-P004-T02-R002 | Buf/Inv area | 3850.50 | 5815.50 |
| R156-P004-T02-R003 | Non combinational area | 2063.25 | 6189.75 |
| R156-P004-T02-R004 | Net Interconnect area | 2104.31 | 4402.62 |
| R156-P004-T02-R005 | Total cell area | 8227.50 | 17266.50 |

## 正文指标与公式原文

### PDF 第 1 页

   Abstract— Error correcting codes are used for detection and  correction of errors in digital communication system. Reed  Solomon (RS) codes are part of channel coding and are based  on appending of redundancy to the information message to  withstand the effect of noise, interference and fading.   With the development of smaller process technology, systems  are becoming more sensitive to radiation. If not considered, it  may result into faulty circuit output even for a good circuit.  This paper proposes encoding and decoding algorithm,  synthesis and simulation results considering SEU effects for  RS(15,11) encoder and decoder using VHDL.  Keywords—Reed  Solomon,  Forward  Error  Correction,  Radiation hardening, SEU, TMR  

### PDF 第 1 页

ommunication channels incur several types of errors,  including noise and signal attenuation during the  transfer of data between transmitter and receiver,  resulting in data corruption. Errors can occur in varied bit  positions independent of each other (random errors) or  contiguously (burst errors). So it is necessary to check for  efficient error correcting scheme for controlling both types  of errors in data communication channels. Forward error  correction (FEC) \[1\] is more suitable for long-distance and  relatively high-noise environment. FEC is accomplished by  adding redundancy to the transmitted information using a  predetermined algorithm. It may impose a greater bandwidth,  but is able to recover from errors more quickly and with  significantly fewer retransmissions..  Reed Solomon (RS) codes \[2\] are systematic linear block  error correcting codes and these are sub class of non binary  BCH error correcting codes. RS codes operate on the  information by dividing the message stream into blocks of  data. Then redundancy can be added as per block depending  only on the current inputs. RS codes are based on finite field  arithmetic, also known as Galois Field.   The digital circuits used in space applications are prone to  cosmic rays and the ion radiation causing single event upset  (SEU) effect \[3\]. SEUs result in change in state of data or  glitch because of the free charge created by ionization in or  close to an important node of a logic element.   The paper covers Reed Solomon code theory in section II.  Radiation hardening is discussed in brief in section III.  Section IV includes proposed radiation hardening circuit.  Section V provides simulation results for proposed radiation  

### PDF 第 1 页

hardened RS(15,11) encoder and decoder. Area comparison  is shown in section VI. Conclusion is discussed in section  VII.   

### PDF 第 1 页

Reed Solomon codes are type of FEC codes and are  specified as RS (n, k) with following specifications \[4\]:  • length of the codeword block : n = 2m-1  •  number of information symbols: k = n-2t , where t  represents the error correction capability of the  code   • number of parity generated : n-k = 2t  • Size of each symbol : m      

### PDF 第 1 页

      The diagram is a representation of the RS(15,11) encoded  block defined over GF(2m) i.e. GF(16) where n=15, k=11,  t=2 and  m=4.  Reed-Solomon  codes  are  characterized  by  two  polynomials, the field polynomial and the generator  polynomial. The field polynomial or primitive polynomial  defines the Galois Field to which the information and check  symbols belong. It is a polynomial of degree m which is  irreducible. The generator polynomial determines the check  symbol generation, and is a prime polynomial for all  codeword’s (i.e. all codeword’s are exactly divisible by the  generator polynomial). Both the field and generator  polynomials are user configurable.  For GF(16) field generator polynomial p(x) and generator  polynomial g(x) are:   p(x) =  x4 + x + 1;  g(x) = (x+Į0) (x+ Į1) (x+ Į2) ... (x+ Į2t-1), where Į = 2;         = (x+1)(x+2)(x+4)(x+8);         = x4 + 15x3 + 3x2 + x +12;  

### PDF 第 1 页

A. RS(15,11) Encoder  The design for RS encoder is based on modular LFSR  which performs computations on the sequence of input data  and generates redundant symbols.  

### PDF 第 1 页

2016 3rd International Conference on Signal Processing and Integrated Networks (SPIN) 

### PDF 第 2 页

                                                  Fig.1 and fig.2 show the design of the RS encoder block  and its architecture. The first data symbol initiates with the  start signal. After the initialization step, the input data are  processed by the encoder consisting of LFSR, Galois field  multipliers and adders. The design has registered inputs and  outputs, so the data comes out after latency of two clock  cycles. At the end of k clock cycles, the circuit outputs the n- k parity symbols generated by the RS encoder. Ready for  data (o_rfd) goes high as soon as the encoder is ready to  receive the data and ready for start (o_rfs) goes high when  new start pulse can be given to encoder. These two signals  can be used for handshaking and putting the desired block of  data on “i_datain”.  

### PDF 第 2 页

B. RS(15,11) Decoder  The task of the RS(15,11) decoder is to decode the input  codeword and correct up to two symbol errors. Fig. 3 shows  the design of the RS decoder block.  

### PDF 第 2 页

The following fig. 4 shows the designed architecture:                              Syndrome generation block: Exploits the property that  the transmitted codeword is always divisible by the  generator polynomial without remainder. If the received data  contains an error, the syndrome polynomial generated will  be non-zero, else the syndrome polynomial generated will be  zero and the data is passed out of the decoder without any  error correction.  Key Equation Solver: Euclidean algorithm is used to  generate the Error Locator polynomial and the Error  Evaluator Polynomial.  Calculation of error positions: Chien Search algorithm  has been used to find the zeros of error locator polynomial  and find its inverses.   Calculation of error values: output from the Chien  Search has been used as input to the Forney search  algorithm. This outputs the error values while keeping the  non- error positions as zero.   The error values obtained are then added to the delayed  original received data to recover the correct data.   

### PDF 第 2 页

A single event upset is a change of state caused by one  single ionizing particle striking a sensitive node in a micro- electronic device. The change in state is a result of the free  charge created by ionization in or close to any node of a  logic element such as flip flop or a glitch in a combinational  circuit. The error in device output or operation caused as a  result of the strike is called a SEU or a soft error. There are  different methods to overcome the effects of radiation in  electronic circuits. One of the reliable methods is Triple  Modular Redundancy (TMR) \[5\]. It is a fault-tolerant form  of N-modular redundancy, in which three systems perform  the same task and that result is then processed by a majority  voter to produce a single output. If any one of the three  systems fails, the other two can correct and mask the fault. If  the incoming data is processed at different intervals of time,  it reduces the probability for the SEU induced glitch to affect  the circuit output.  

### PDF 第 2 页

2016 3rd International Conference on Signal Processing and Integrated Networks (SPIN) 

### PDF 第 3 页

The flip flop as shown in fig. 5, used in the synthesis  using standard cell library of 0.18 micron technology is  prone to SEU. To make it SEU tolerant, it has been replaced  by pin compatible TMR version of the flip flop as shown in  fig. 6, using same standard cell library. Delay buffers B1, B2  are used to take care of the SEU effects in data and clock  lines. B3 and B4 buffers take care of the SEU effects in reset  line. If any one of the flip flop changes its state due to SEU,  it is taken care of by the majority voter circuit.                            

### PDF 第 3 页

                              Simulation is also carried out introducing glitches up to 150  ps  (as encircled in the waveforms) in data, clock and reset  pins of the modified flip flop and verified the output as  shown in fig.7. The ‘Non SEU’ labeled waveform shows the  unwanted effects in the output due to induced glitches,  whereas ‘SEU’ labeled waveform shows output of the  majority voter of SEU tolerant circuit, which is as expected  as the input ‘d’ is also high.  

### PDF 第 3 页

V. SIMULATION RESULTS OF RADIATION HARDENED RS(15,11) ENCODER AND DECODER  

### PDF 第 3 页

Following fig.8 and fig.9 shows the waveform of the designed encoder circuit. The output signal “o_dataout” is compared  with o_ideal signal, which is the expected output.                                       

### PDF 第 3 页

2016 3rd International Conference on Signal Processing and Integrated Networks (SPIN) 

### PDF 第 4 页

                      From the fig. 9 and fig.10 shown above it can be clearly observed that the designed SEU tolerant RS(15,11) encoder and  decoder circuit are able to tolerate glitches in the data, clock or reset and their results are found to be correct.   

### PDF 第 4 页

  Table I and II show area comparison (rounded off to 2  decimal places) between non SEU-tolerant and SEU-tolerant  designs for RS(15,11) encoder and decoder.  

### PDF 第 4 页

AREA COMPARISON FOR RS (15, 11) ENCODER  

### PDF 第 4 页

Combinational area  542.00  1004.50 

### PDF 第 4 页

Buf/Inv area  325.75  510.75 

### PDF 第 4 页

Non combinational area  194.25  582.75 

### PDF 第 4 页

Net Interconnect area  146.34  321.52 

### PDF 第 4 页

Total cell area  736.25  1587.25 

### PDF 第 4 页

Total area  882.59  1908.77 

### PDF 第 4 页

AREA COMPARISON FOR RS (15, 11) DECODER  

### PDF 第 4 页

Combinational area  6164.25  11076.75 

### PDF 第 4 页

Buf/Inv area  3850.50  5815.50 

### PDF 第 4 页

Non combinational area  2063.25  6189.75 

### PDF 第 4 页

Net Interconnect area  2104.31  4402.62 

### PDF 第 4 页

Total cell area  8227.50  17266.50 

### PDF 第 4 页

Total area  10331.81  21669.12 

### PDF 第 4 页

This paper implements the SEU tolerant RS(15,11) Reed- Solomon encoder and decoder. The RTL code is written in  VHDL and synthesised for 0.18 micron technology. The  

### PDF 第 4 页

synthesised netlist is simulated in QuestaSim considering the  effects of SEU in data, clock and reset pins. The SEU is  modelled as glitches of 150 ps. The simulation results of  non-SEU tolerant and the SEU-tolerant digital circuits have  been compared. The results have been verified using  available functions in MATLAB and are correct. Area  overhead is calculated which is found to be approximately  twice of non SEU tolerant version. Hence the proposed  design for SEU tolerant flip flop proves to be more effective  in increasing the reliability of the circuit as compared to a  normal flip flop.  The RTL code is written in VHDL which is technology  independent and can be synthesized with any technology  library.  

### PDF 第 4 页

\[1\] “Forward Error Correction (FEC)”, available at http://www.tech- faq.com/forward-error-correction-fec.html.  \[2\] Reed, I. S. and Solomon, G., “Polynomial Codes Over Certain Finite  Fields”, SIAM Journal of Applied Math., vol. 8, pp. 300-304, 1960.   \[3\] Oliver Höftberger, “Design approaches for radiation hardening in  digital circuits”, Vienna University of Technology, pg.17 to 24.  \[4\] C.K.P Clarke, “Reed-Solomon error correction”, BBC, WHP 031,  July 2002.  \[5\] Petrovic V., Krstic M., “Design flow for radhard TMR Flip-Flops”,  IEEE 18th International Symposium on Design and Diagnostics of  Electronic Circuits & Systems, 2015.  \[6\] Garg D. Sharma, C.P. Chaurasia, Chowdhury A.R., "High throughput  FPGA implementation of Reed-Solomon Encoder for Space Data  Systems", IEEE Nirma University International Conference on  Engineering (NUiCONE), pp.1-5, Nov.2013.  

### PDF 第 4 页

2016 3rd International Conference on Signal Processing and Integrated Networks (SPIN) 

