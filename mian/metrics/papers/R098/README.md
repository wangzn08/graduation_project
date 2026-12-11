# Reconfigurable hardware accelerator for a universal Reed Solomon codec

[PDF](../../../references/RS/R098-0.pdf) · SHA-256 50c196bbb3fbc4b37946074bcfccfca643ba25d1125b974353c5f9af27a3dd6e

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Reed Solomon (Rs) codes have been widely accepted as  the preferred forward error correction scheme for a large  variety of communication systems like ADSL networks,  cellular phones, satellite communication and digital video  broadcast. All these systems require different code param-  eters, often varying field dimensions in different environ-  ments. More and more different standards and modes are  being supported within one system. Hence efficient real-  izations of universal RS codecs which can be reconfigured  to any such standard is of immense benefit.  Hasan et. a1 (13 describe a universal serial Galois Field  (GF) multiplier and its application to RS encoders. A ver-  satile GF(2m) processor is presented in \[2\]. In this paper  we present a hardware accelerator for Reed Solomon codec  mapped to a generic architecture. The architecture, as  shown in \[3\], is meant to support various types of communi-  cation and signal processing applications and thus it serves  as a basic building block in a SOC. Section 11 describes the  architecture in brief. Then a parallel GF multiplier which  can handle variable field dimension in standard basis is pre-  sented. The next sections describe the processing element  for the Ks codec, the scheduling and some methods to scale  the performance of the system. Finally we compare the per-  formance of the accelerator with the Reed Solomon decoder  implementation on the state-of-the-art TMS320C64X DSP.  

### PDF 第 1 页

This universal multiplier can be configured to handle  any primitive polynomial p ( z )  and field dimension m, with  1 < m 5 M where M is the maximum'word size of the reg-  isters and datapath. It is similar to a parallel array-based  GF multiplier \[4\] with some modifications. The inputs and  outputs for GF(2") are specified in the left justified form  as shown in Fig.2. One of the inputs is right shifted by  M -m bits, with zero padding to the left. Then the two in-  puts are passed onto the normal array of M stages with the  

### PDF 第 2 页

primitive polynomial p(s) also used in left justified form.  The shift value and p ( z )  are loaded into dedicated regis-  ters and are changed only when m of the RS code changes.  In this architecture, multiplications in all dimensions pass  through A4 stages irrespective of m, thus makiig it suitable  for pipelined operation if required.  

### PDF 第 2 页

The PE as shown in Fig.3 has three parts - the data-  path which does all the GF operations, the instruction de-  coder and finally the control which provides the control sig-  nals during the BerlekampMassey Algorithm (BMA) and  Chien Search - Forney algorithm. The instruction decoder  basically expands the instruction into a series of control  signals for the multiplexers inside the PE.  

### PDF 第 2 页

The datapath as shown in Fig.4 has two pipeline stages,  making the total number of pipeline stages within the PE  to be three. It basically has two sets of multiply-and-  accumulate (MAC) in the first stage and an adder chain  across the two PES in the second stage. The control sig-  nals of the multiplexers are set through the configuration  vector before runtime, except the two dark colored ones,  which are controllable by signals computed at run-time.  Both the PES are identical except that one of them has an  additional RAM used as a look-uptable for GF inversion.  

### PDF 第 2 页

The entire decoding of a codeword is done in two  megasweeps. The first megasweep computes the 2t syn-  dromes, where t denotes the number of correctable errors.  If all the syndromes are zero, there are no errors in the  codeword and the microcontroller passes on the next code-  word to the accelerator. Otherwise, the second megasweep  calculates the error locator polynomial A(s) (by inversion-  less Berlekamp Massey Algorithm (BMA)), the error mag-  nitude polynomial O(z), and ultimately h d s  the roots of  

### PDF 第 2 页

The configuration of a single PE during syndrome com-  putation is shown in Fig.5. The scheduling describing the  inputs and corresponding outputs of a single PE is de-  scribed by the following algorithm:  Initial cycle: A = C = 0; B = ~ ~ - 1 ;   for i=2 to n cycles: A = d ;  B = r,,-i; C = cd+l;  end for;  Sj = Y and Sj+l = 2.  Here r(z) represents the received codeword of length n  and the syndromes are denoted by SI, ,732,. . . , Sst. It should  be noted that the inputs and their corresponding outputs  are separated by the pipeline delay of the PE. Each PE cal-  culates 2 syndromes. Therefore the number of activations  required in this single sweep computation is  

### PDF 第 2 页

The inversionless BMA as described in \[5\] consists of  2t iterations, each of them having a discrepancy calcu-  lation (DC) sweep and a following error locator update  (ELU) sweep. The discrepancy at iteration i is given by  Ai = CLi-l  3=0 A:!-’)Si-j,  where Li signifies the length of the  shift register being dynamically constructed during BMA.  Since we do not know Li before runtime and we need to  

### PDF 第 3 页

This is basically a MAC operation and we parallelly com-  pute the partial products in the first pipeline stage of both  PES and add them up in the next stage through the INI,  OUT1 connections between the two PES. The DC sweep  is followed by the ELU sweep, which begins with a control  cycle. The control part of the PE evaluates the condition  (Ai # 0 and 2Li-l 5 i - 1) and outputs the control sig-  nal which configures the PE for the update of h ( ~ )   and  B(z) in the following activations. The control cycle also  outputs Ri-1 and computes Li. In the following cycles the  coefficients Ai and Bi are updated two at a time, the odd  ones in one PE and the even ones in the other. The PE  configuration for ELU is shown in Fig.6. The scheduling of  one of the PES during the ith ELU sweep is its follows:  Data Cycles: for j = (0 or 1) to t cycles in steps of 2  A = A?-'); B = Ai; C = B(*-l).  3-1  7  AY) = y ;   = z;  end for.  

### PDF 第 3 页

A = Si++l or (0 i j i  < j )  ; B = Aj; C = S+j+2;  end for;  ni = X and Ri+l = 2.  

### PDF 第 3 页

A.4 Chien Search and Forney Algorithm  

### PDF 第 3 页

The Chien Search maintains two state variables cor-  responding to Aj (=C in Fig.7) and R j  (=A) and up-  dates them each time by multiplying by cy3 (=B), for  j = 0,1,. . . ,t. Assuming n = 2" - 1, at iteration i the  sum of these state variables yield A (ai)  and 52 (cyi) re-  spectively, with i varying from 1 to n. The sum A(&) is  stored in the register L and the control part of the PE  subsequently determines if A(&) = 0 to find out if it is  a valid error location. The Forney equation is realized in  two steps - F1 and F2. F1 multiplies R (ai)  with bj.  The second term is the inverse of the sum of odd coeffi-  cients of A(z) at z = cyi and is obtained through enabling  the RAM for the inverse. F1 also outputs  \[b=offset\]  by similar updating of the corresponding state variable. Fi-  nally, F2 multiplies the two outputs of F1 and subtracts the  corresponding received symbol from it to get the decoded  symbol. F2 has two versions to speed up the whole com-  putation - F2a is always preceded by F1 and F2b operates  on the F1 outputs of the previous sweep.  

### PDF 第 3 页

*PI I  Af-"Si  ...  A ~ ~ ~ ' ) S i - t + l  C  A t )   ...  AY-l'Si-1  . . .  AP-')S+t  C A?)  ...  The BMA is completed in 2t iterations, each of them re-  quiring a DC sweep with 1-1  activations and an  

### PDF 第 3 页

Once A(z) and S(Z) are known O(Z) can be directly cal-  culated as Oi = E:,  AjSi-j+1 fori = 0, l,. . . , t - l. This  is also a typical single sweep MAC operation and we calcu-  late 2 52is in each PE. Hence the whole system calculates 4  Ris in parallel. The first set of 4 &s require 4 syndromes  and hence 4 activations, the next 4 requires 8 activations,  and so on.The scheduling of a single PE is as follows:  

### PDF 第 3 页

Let  = A j ~ r j . ~ ,   with i basically denoting the index of  the received symbol. The scheduling for ith and (i + 1)th  iteration is shown below for odd and even t respectively.  

### PDF 第 3 页

The encoder consists of a linear feedback shift register  structure of length 2t, denoted by l(z). The data to be  transmitted is denoted by U(Z) and the generator polyns  mial by g(z). The scheme for encoding is as follows:  (tmp)(k-l) = Uh-1;  l ( k - l ) ( z )  = 0;  

### PDF 第 4 页

for i = k-1 downto 0 sweeps  for j = 0 to 2t-1 cycles in steps of 2  ist PE : A = g j ; ~   = (tmp)(i); c = i!i)  3 - l r  .i(!-l)  3  = y ;   2nd PE : A = g j + l ;  B = (tmp)(a); C = 1;); ljz)  = Y ;   end for j;  2nd P E  : A = 1; B = ui-1; (tmp)(i-l) = Y ;   end for i;  Parity symbols = { l ~ ~ ~ ~ ,   l:;?;, . . .  Hence the encoder takes k sweeps with t + 1 activations  per sweep. The encoder PE configuration is shown in Fig.8  (except the last cycle of the sweep when it is similar to  syndrome computation).  

### PDF 第 4 页

VI. IMPROVING  THE PERFORMANCE  1. The reasonably small area of the accelerator enables us  to employ a number of them in parallel with a controller,  thus scaling up the system throughput by the same amount.  2. The concept can be further extended to larger number  of PES. In the best case if we know the maximum t (say  T )  the system needs to support, we can parallelly operate  on the polynomials. For example we need T + 1 PES for  A(z) and a further one to perform the Forney equation.  The datapath shown in Fig.4 has to be modified to take  outputs OUT1 and OUT2 from the adder outputs rather  than the inputs. This sets up a vertical adder chain for  more than 2 PES and the wraparound connection around  the set of PES is removed. A special PE with the RAM for  inverse computes the Forney Equation. In this method we  can calculate the BMA in 2t sweeps and the Chien Scarch  in a single sweep of n activations. This gives a large im-  provement in performance.  

### PDF 第 4 页

VII. RESULTS  Now we discuss the performance of the codec mapped  on the architecture of section 11. The PE without the  RAM has an approximate gate count of 3700 for M=8  and a frequency above 300 MHz under worst case condi-  tions (synthesized with 0.13 pm standard cell library). The  TMS320C64X DSP \[6\], which supports GF arithmetic, is  treated as the benchmark. The DSP can perform 8 GF  multiplies in parallel, while our system has only 4. Hence  we compare the throughput of 2 parallel accelerators with  the DSP, both the systems performing 8 multiplies in par-  allel every cycle.  We see from Fig.9 that the accelerator proposed here per-  forms better than the DSP during syndrome computation  

### PDF 第 4 页

and BMA. Chien Search is the most time consuming part  in this architecture because the inter-sweep cycles domi-  nate when the number of sweeps n become large. After  every sweep 3 cycles are required to fill the pipeline in the  PE and a further cycle for the accelerator overhead. The  number of cycles is greater than the number of activations  due to these inter-sweep cycles. Also, here we explicitly  output all the corrected n symbols of a codeword, while  the DSP implementation just calculates the error locations  and magnitudes and leaves it there. Since the maximum  targeted code length is generally 255, we get comparable  performance to the hand optimized assembly implementa-  tion on the DSP, with a generic C code implementation  of the scheduling on the controller. The field dimension  and code parameters are passed as function arguments to  the scheduling program. No manual intervention is needed  when the characteristics of the Rs code change.  

### PDF 第 4 页

REFERENCES  M.A. Hasan and M.Ebtedaei, “Efficient architectures for compu-  tations over variable dimensional Galois Fields,” IEEE Trans. on  Carcuats nnd System-Z : Fundamental Theory and npplacntaorrs,  vol. 45, no. 11, November 1998.  M.A. Hasan and A.G. Wassal, “VLSI algorithms, architectures,  and implementation of a versatile GF(2m) processor,” IEEE  Tmns. on Computers, vol. 49, no. 10, October 2000.  B. Oelkrug, M. Bucker, D. Uffmann, A. Droge, J. Brakensiek and  M. Darianian, “Programmable Hardware Accelerator for Univer-  sal Telecommunication Applications,” 2nd Workshop on Software  Radros, Karlsruhe, Germany, March 2002.  B.A. Laws and C.K. Rushforth, “A cellular-array multiplier for  GF(2”),” IEEE Trans. on Computers, December 1971.  Leilei Song, “An efficient architecture for implementing the mod-  ified Euclidean Algorithm,” 9th NASA Symposium on VLSI De-  sign, 2000.  Jagadeesh Sankaran, “Reed solomon decoder : TMS320C64X  implementation,” Tech. Rep. SPRA686, Texas Instruments Inc.,  December 2000.  

