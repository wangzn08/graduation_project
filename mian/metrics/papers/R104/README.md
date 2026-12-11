# A Universal Reed-Solomon Decoder

[PDF](../../../references/RS/R104-1984.pdf) · SHA-256 c6f6d376be03135751678dad7e04d20518ef3cadb27345d6509574b799775742

共 2 个表格区域、8 行、28 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R104-P008-F01 · PDF 第 8 页 · Table 1

Table 1 Typical design parameters of the universal decoder.

[原表](R104-P008-F01.png) · 提取方式 pdf_text

| 行号 | Table 2tn (a) | 2 decoder. n^ decoder Symbol field | Performance calculations: Block length | (a) for the Decode time pet • symbol* | n^ decoder; (b) for the Bit rale per , decoder** |
| --- | --- | --- | --- | --- | --- |
| R104-P008-F01-R001 |  | 212 | 4096 | 4095 | 87.9 Kbps |
| R104-P008-F01-R002 |  | 2« | : 256 | 255 | 941.2 Kbps |
| R104-P008-F01-R003 |  | 2' | 52 | 51 | 4.7 Mbps |
| R104-P008-F01-R004 |  | 2* | 18 | 17 | 14.1 Mbps |

## R104-P008-F02 · PDF 第 8 页 · Table 2

Table 2 Performance calculations: (a) for the n^ decoder; (b) for the

[原表](R104-P008-F02.png) · 提取方式 pdf_text

| 行号 | Table 2tn (a) | 2 decoder. n^ decoder Symbol field | Performance calculations: Block length | (a) for the Decode time pet • symbol* | n^ decoder; (b) for the Bit rale per , decoder** |
| --- | --- | --- | --- | --- | --- |
| R104-P008-F02-R001 |  | 212 | 4096 | 4095 | 87.9 Kbps |
| R104-P008-F02-R002 |  | 2« | : 256 | 255 | 941.2 Kbps |
| R104-P008-F02-R003 |  | 2' | 52 | 51 | 4.7 Mbps |
| R104-P008-F02-R004 |  | 2* | 18 | 17 | 14.1 Mbps |

## 正文指标与公式原文

### PDF 第 1 页

Introduction  Reed-Solomon  codes  \[1\] and  other  Bose-Chaudhuri- Hocquenghem (BCH) \[2, 3\] codes have come into widespread  use both in communication systems and in magnetic recording  systems. Every particular application has its own distinct  requirements usually satisfied by its own individual hardware  design. It may be more efficient, instead, to develop a single  universal decoder on a very-large-scale integrated-circuit chip.  By a universal decoder we mean a decoder that can be used  to decode any Reed-Solomon or BCH codeword up to the  limits of the storage registers associated with the chip. Within  these limits it should correct any number of errors and era- sures, depending on the code, and for any code blocklength n  and symbol alphabet size q. We limit ^ to be a power of two.  A universal chip that could be "programmed" by a few discrete  inputs to decode any code within its limits could find extensive  applications in magnetic storage systems, in optical disc re- cording systems, in spread-spectrum packet radio for mobile  communications, and in many other places.  

### PDF 第 1 页

to these as the n^ decoder and the 2tn decoder, respectively.  Other possibilities such as a 2t{n — It) decoder can be  developed along the same lines but are not studied in any  detail.  

### PDF 第 1 页

Both of the universal decoders decode primitive codes of  blocklength equal to ^^ — 1 for some integer m, codes whose  blocklength « is a divisor of ^'" - 1, shortened codes, and  codes extended by a single symbol. The development of the  theory and the notation is consistent with that given in \[4\].  Both of the decoders are of the kind we call "time-domain"  decoders. By this we mean that the Berlekamp or Berlekamp- Massey iterations operate on the raw input data as they are  received. There is no step that could be called a syndrome  computation or a computation of power-sum symmetric func- tions. This is part of the reason why we feel that our algorithms  are good candidates for universal decoders. Of course, the  more conventional "frequency domain" algorithms can also  be used to build a universal decoder. However, there are then  more subsections of the algorithm that need to be reconfigured  for every rate, blocklength, or field size. Further, the time- domain algorithms have a regular structure which is important  for VLSI circuits.  

### PDF 第 1 页

® Copyright 1984 by International Business Machines Corporation. Copying in printed form for private use is permitted without payment of  royalty provided that (1) each reproduction is done without alteration and (2) the Journal reference and IBM copyright notice are included on the  first page. The title and abstract, but no other portions, of this paper may be copied or distributed royalty free without further permission by  computer-based and other information-service systems. Permission to republish any other portion of this paper must be obtained from the Editor.  

### PDF 第 2 页

A Reed-Solomon code can be defined using the language  of the Fourier transform. Let c be a vector of length n over  the field GF(q) with spectrum C in GF(q). The r-error- correcting Reed-Solomon code of blocklength n with symbols  in GF(q) is the set of all vectors c whose spectrum satisfies C,  = 0 for;' = 1, • • •, 2;. One way to find these codewords is to  encode in the frequency domain. This means setting C, = 0  for; = 1, •• •, 2; and setting the remaining n-2t  components  of C equal to the n — It information symbols. An inverse  Fourier transform gives the codeword c. Thus, the number of  information symbols equals n - It and there are two parity  symbols for every error to be corrected. This is not the only  way to encode the n - 2r information symbols into code- words—others may yield a simpler implementation—but the  frequency-domain method is the most convenient to deal with  here. The decoder does not depend on how the codewords are  used to store information except for the final step of reading  the information out of the corrected codeword.  

### PDF 第 2 页

Obviously, the syndromes are computed as It components of  a Fourier transform. The received noisy codeword has a  Fourier transform given by Vj = Cj + Ej for 7 = 0, • • •,  n - 1, and the syndromes are the 2t components of this  spectrum from 1 to 2t. But, by construction of a Reed- Solomon code,  

### PDF 第 2 页

The block of syndromes gives us a window through which  we can look at 2t of the n components of the transform of the  error pattern. The decoder must find the entire transform of  the error pattern given a segment of length 2/ of that transform  and the additional information that at most; components of  the time-domain error pattern are nonzero.  

### PDF 第 3 页

which is zero if / = 4 where the 4 for fc = 1, • • •, v index the  error locations; and otherwise X, is nonzero. Heoce  X, = 0 if and only if e, ¥= 0. That is, in the time domain,  A,€; = 0; therefore, the convolution in the frequency domain  is zero:  

### PDF 第 3 页

But Aj = 0 for; > /, and Ao = 1, so this can be written  

### PDF 第 3 页

This convolution is a set of n equations in B — f unknowns  (t unknown components of A and n - It unknown compo- nents of E), and 2t known components of E given by the  syndromes. This computation can be described as the opera- tion of a linear feedback shift register with tap weights given  by the coefficients of A(x). It is an autoregressive filter. Of the  n equations, the t equations  

### PDF 第 3 页

for r = 1, ••., It. The initial conditions are A""(x)  = 1, J'^Cx) = I, Lo = 0, and «, = 1 if both A, ^^ 0 and  2Lr^, < r - 1, and otherwise J, = 0. Then A*-"(x) is the  smallest-degree polynomial with the properties that A^^'> = 1  and  

### PDF 第 3 页

The Berlekamp-Massey algorithm has 2nterations and each  iteration can have on the order of t operations, so the com- plexity is on the order of ?^. There are also several Fourier  transforms to support it and these can have on the order of «- operations. After A is computed, the recursive extension  

### PDF 第 3 页

An alternative computation can be used to avoid the  n-2t  iterations of the recursive extension, but at the expense  of increasing the complexity of the first 2/ iterations by in- creasing the number of iterates. The algorithm, now known  as the Berlekamp algorithm \[5\], is expanded to compute three  (or sometimes two) polynomials A(x), A'(x), and r(x). The  error-locator polynomial A(x) is as before, A'(x) is its formal  derivative, and r(x), known as the error-evaluator polyno- mial, is defined by  

### PDF 第 4 页

Both A'(x) and T(x) can be computed from A(x) after the  first 2t iterations are complete, but this procedure does not  readily lend itself to the time-domain equations that we want.  Instead, it is more convenient to include one or both of them  as iterates. To include A'(x) and T(x) as iterates, we must  also introduce the temporary iterates B'ix) and A(x). The  iterations then become  

### PDF 第 4 页

Time-domain decoding  By recognizing the problem of dedoding Reed-Solomon codes  as a computation in the Fourier transform domain, we have  opened other possibilities for the processing. The Berlekamp- Massey algorithm processes the transform of the received  word. The Berlekamp-Massey algorithm is preceded by a  Fourier transform and is followed by a Fourier transform in  some form. However, instead of pushing the received word  into the frequency domain, it is possible to push the Berle- kamp-Massey algorithm into the time domain \[8\]. This makes  the Fourier transforms simply vanish. On the other hand, the  frequency-domain vectors of length / are replaced by time- domain vectors of length n; algorithms that in the frequency  domain have complexity t^ or nt become algorithms in the  

### PDF 第 4 页

Let \ and b denote respectively the inverse Fourier trans- forms of the vectors A and B. To push the Berlekamp-Massey  equations into the time domain, simply replace the frequency- domain variables A; and Bj with the time-domain variables X,  and bi, replace the delay operator x with u~', and replace  product terms with convolution terms. Replacement of the  delay operator with oi"' is justified by the translation property  of Fourier transforms; replacement of a product with a con- volution is justified by the convolution theorem. Then, as is  proved in \[8\], the time-domain algorithm is as follows.  

### PDF 第 4 页

Let V be the received noisy Reed-Solomon codeword and  let the following set of recursive equations be used to compute  Xp'for/• = 0, • • • , « - 1:  

### PDF 第 4 页

for (' = 0, • • •, n - 1 and for r = 1, • • •, 2t. The initial  conditions are \f^ = 1 for all /, ij"' = 1 for all /, Lo = 0, and  &r = 1 if both Ar ^ 0 and 2L^i < / • - ! , and otherwise 6, = 0.  Then Xp" = 0 if and only iff, # 0.  

### PDF 第 4 页

Starting with v?'^ = v,, and X, = X?" for / = 0,  n - 1, the last iteration results in  

### PDF 第 4 页

The reason this works is that £, = Vjior j = 1, • • -,21, and  the new equations, though written in the time domain, are  actually sequentially changing F, lo Ej for j = 2t + 1, •••,«.  153  

### PDF 第 5 页

for J = 0, • • • , « - 1, and for r = 1, • • •, It. The initial  conditions are Xf> = d f = r f = 1 for all i; X?«» =  bf> = a f = 0 for all i; U = 0; and «. = 1 if both A, T^ 0 and  2Lr-i < r — 1, and otherwise Sr = 0.  

### PDF 第 5 页

Architecture of the decoders  Now we are ready for the central section of the paper, the  architecture of the universal decoders. A flow diagram for the  basic K^ time-domain decoder, which was developed in the  previous section, is shown in Figure 1. Notice that the initial- ization is trivial, starting with a syndrome vector equal to the  raw data vector just as it is received. At the end of n iterations,  this syndrome vector has been changed into the error vector.  The decoder decodes both errors and erasures, and can be  used for Reed-Solomon codes, BCH codes, and singly ex- tended versions of these codes. Discussion of the algorithmic  theory associated with these enhancements is deferred to the  next section, although the enhancements themselves are in- cluded in the figures of this section.  

### PDF 第 5 页

Most of the clutter in Fig. 1 is concerned with logical tests  and the setting of switches, and is quite trivial in a hardware  implementation of a decoder. The index r counts out the «  iterations, and the flow diagram is best understood by follow- ing the r index. During the first p iterations, with p equal to  the number of erased symbols, the basic Berlekamp-Massey  iteration is tricked into initialijing itself for p erasures as is  described in the next section. This is done with the same  computations as would be done if there were no erasures,  except that different variables are switched into the input of  the computations. There is virtually no increase in complexity  to fill erasures.  

### PDF 第 5 页

Next the Berlekamp-Massey algorithm proceeds through  2t - p iterations to compute the time-domain error-locator  vector. The next-to-last of these iterations is special when  decoding singly extended codes. A special test determines  whether an extra syndrome is needed, and if so, mxs the switch  position denoted by « to a one. Then iteration 2/ can be  completed. Otherwise only 2/ - 1 iterations are needed by the  Berlekamp-Massey algorithm. The last n-Itior  n-2t+  1)  iterations update 5, to compute the error vector.  

### PDF 第 5 页

The flow can be simplified a little more than is shown in  Fig. 1. After the block that updates r, one inserts Si«- w'i,.  Then the equation for Ar loses the term in w, as does the  equation for St on the right. Because w has order «, and there  are n iterations, the final Si is multiplied by w"', which equals  one. Hence, the final result is not affected.  

### PDF 第 6 页

2. The largest symbol field is GF(2'"), which consists of m-bit  symbols. In particular, we can take m equal to 8 so the code  symbols are up to 8-bit bytes. Then there are 24 bits moving  through the decoder in parallel and recirculating back to the  shift registers. The contents of the shift registers are shifted  into the decoder n times and the shift registers are of length  n, so the decoding time is n^ clock intervals.  

### PDF 第 6 页

The computations within the decoder are just those shown  in Fig. 1. There are five hard-wired w-bit by m-bit multipli- cations running concurrently, an OJ"' generator, and an inverse  computation. The multiplier structure and the inversion  change with the field size. Multipliers are special 8-bit by 8- bit multipliers without carry and with the high-order output  bits folded back by the rules of Galois field multiplication.  There are also some adders which are bit-by-bit exclusive-or  circuits. The accumulation of the sum defining A, proceeds as  the variables X„ bi, and i, are shifted into the decoder arith- metic section. Meanwhile, at the same time, X, and i, are  updated and returned to the shift registers to be ready for the  next iteration. After A, is computed, it is inverted, perhaps by  a table look-up or by discrete logic. In this way, the discrepancy  for one value of the index r is being computed concurrently  with the update of X, and bi.  

### PDF 第 6 页

decoder is shown in Figure 3 and a decoder is shown in Figure  

### PDF 第 6 页

One way to compare the timing of Figs. 1 and 3 is with the  

### PDF 第 7 页

The speed of an algorithm is, in part, determined by the length  of the vectors and the number of iterations. The first algorithm  has n iterations and processes vectors of length n. The com- putation may be thought of as stepping through the squares  of the grid column-by-column. There are n^ computational  steps, each of which is rather simple. The second algorithm  described has fewer steps because there are only 2t iterations.  There are 2tn computational steps, but these are each about  three times as difficult as before.  

### PDF 第 7 页

where 4 is the location of the ^th of p erasures. The initiali- zation A(jc) = B(x) — fi(jc) can be put in the form of the other  iterations by using the index r in place of k, and in each  iteration multiplying in one factor (1 - xiJ'). This we put in  the form  

### PDF 第 7 页

for r = 1, • • •, p, and now with the initialization A(x) =  B{x) = 1. This is very neariy the form of the Beriekamp- Massey iteration. All that is needed in a circuit is a few switches  to replace the discrepancy Ar with the erasure location «>', and  to update B^'\x) in the same manner as A'"{x). These com- putations are readily transformed into the time domain.  Hence, the cost of including the ability to correct erasures is  virtually zero.  

### PDF 第 7 页

Extended Reed-Solomon codes are described by Wolf \[10\].  The decoding of a singly extended Reed-Solomon code is  described in \[4\]. Singly extended codes are important because  they allow one to use codes such as a (32,16) or a (256,240)  Reed-Solomon code in which the blocklength is a power of  two. Often, a power-of-two blocklength will fit into an appli- cation more snugly than a blocklength that is not a power of  two.  

### PDF 第 8 页

provided d , Cz, •••, Ci,^i have been chosen as "parity  frequencies." With these parity frequencies the 2f - 1 spectral  components of the received word Fi, F2, •• •, F2,^i give enough  syndromes to correct t - 1 errors and detect t errors in the  irst « - 1 symbols of the received word. If there are t errors  detected, then the appended symbol c+ is error-free. Hence,  V2, — c+ gives one more valid syndrome and the / errors can  be corrected.  

### PDF 第 8 页

n s 256 bytes  9 = 2, 4, 8, 16, 32, 64, 128, 256  (1-bit to 8-bit bytes)  BCH and Reed-Solomon codes  Errors and erasures decoding  Decode time (clocks): n^ or 2tn  Lc^c delay: 7 gates/clock  

### PDF 第 8 页

87.9 Kbps  941.2 Kbps  4.7 Mbps  14.1 Mbps  

### PDF 第 8 页

899.9 Kbps  6.0 Mbps  24.0 Mbps  40.0 Mbps  

### PDF 第 8 页

^ n clock tiines- ** At a 30-MHz clock.  

### PDF 第 8 页

Performance calculations for the n^ and 2tn decoders are  listed in Table 2. These calculations pertain to a decoder that  corrects the worst-case error pattern in every received word.  We have not considered alternative configurations whose de- coding time varies with the number of errors.  

### PDF 第 8 页

References  1. 1. S. Reed and G. Solomon, "Polynomial Codes over Certain  Finite Fields," J. Soc^ Indust. Appl. Math. 8, 300-304 (1960).  2. A. Hocquenghem, "Codes Conecteurs d'Erreure," Chiffres 2,  147-156(1959).  3. R. C. Bose and D. K. Ray-Chaudhuri, "On a Qass of Error- Correcting Binary Group Codes," Info. Control i, 68-79 (1960).  4. R. E. Blahut, Theory and Practice of Error Control Codes. Addi- son-Wesley Publishing Co., Reading, MA, 1983.  157  

### PDF 第 9 页

5. E. R. Berlekamp, Algebraic Coding Theory, McGraw-Hill Book  Co., Inc., New York, 1968.  6. J. L. MasKy, "Shift-Register Synthesis and BCH Decoding,"  TEEE Tram. Info. Theory TT-IS, 122-127 (1969).  7. G. D. Forney, Jr., "On Decoding BCH Codes," IEEE Trans. Info.  Theory TT-n, 549-557 (1965).  8. R. E. Blahut, "Transform Decoding without Transforms," pre- sented at the Tenth IEEE Communication Theory Workshop,  Cypress Gartens, FL, 1980.  9. R. E. Blahut, "Transform Techniques for Error Control Codes,"  IBM J. Res. Develop. 23, 299-315 (1979).  10. J. K. Wolf, "Adding Two Information Symbols to Certain Non- binaiy BCH Codes and Some Applications," Belt Syst. Tech. J.  48,2405-2424(1969).  11. H. O. Burton, "Inversionless Decoding of Binary BCH CodM,"  IEEE Trans. Info Theory TT-ll, 464-466 (1971).  

### PDF 第 9 页

Rjchard E. Blahut  IBM Federal Systems Division, Owego, New  York 13827. Dr. Blahut is an IBM Fellow at the Owego facility, where  he joined IBM in 1964. He is involved in analyzing and designing  janj-protectcd digital communications systems, statistical information  processing systems, and radar imaging systems. He was awarded an  IBM Outstanding Contribution Award in 1976 for developing coher- ent passive location theory. He is also the recipient of the IEEE  Information Theory Group 1974 paper award for his paper, "Com- putation of Channel Capacity and Rate Distortion Functions." Dr.  Blahut is writing several textbooks, including one on error-control  codes, which has recently appeared. He was the 1982 president of the  IEEE Information Theory Group and is an IEEE Fellow and a  Courtesy Professor of Electrical Engineering at Cornell University,  Ithaca, New York. His education includes a Ph.D. in electrical engi- neering from Cornell University in 1972, an M.S. in physics from  Stevens Institute of Technology, Hoboken, New Jersey, in 1964, and  a B.S. in electrical engineering from the Massachusetts Institute of  Technology in 1960.  

