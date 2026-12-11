# Intra-round Pipelining of Keccak Permutation Function in FPGA Implementations

[PDF](../../../references/HASH/R016-2020.pdf) · SHA-256 3e1996d562b64e75e64e2cf3c896ff5496ac3ff8728de7710706b95c9e84fc87

共 2 个表格区域、16 行、144 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R016-P006-T01 · PDF 第 6 页 · Table 1

Table 1. Parameters of the ﬁrst X1P2 and X1P3 implementations.

[原表](R016-P006-T01.png) · 提取方式 pdf_text

| 行号 | Architecture | Table 1. Critical Tclk Src \[ns\] Dst(a) | Parameters path : Logic delay | Intra-round of the ﬁrst Logic levels | Pipelining of X1P2 and Slices Tot. | KECCAK X1P3 % | Permutation LUTs Tot. | implementations. % | Function Registers Tot. | 611 % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R016-P006-T01-R001 | X1 | 3,67 A:A | 19% | 3 | 1332 | 16,3% | 5080 | 15,6% | 4806 | 7,4% |
| R016-P006-T01-R002 | X1P2D | 2,86 CR:A | 28% | 3 | 1412 | 17,3% | 4628 | 14,2% | 6739 | 10,3% |
| R016-P006-T01-R003 | X1P2h | 2,87 CR:A | 22% | 2 | 1573 | 19,3% | 5460 | 16,7% | 6418 | 9,8% |
| R016-P006-T01-R004 | X1P2p | 2,84 CR:A | 24% | 3 | 1574 | 19,3% | 5459 | 16,7% | 6416 | 9,8% |
| R016-P006-T01-R005 | X1P3hp | 3,17 CR:A | 19% | 2 | 1762 | 21,6% | 5464 | 16,8% | 8028 | 12,3% |
| R016-P006-T01-R006 | X1P3hv | 3,15 CR:A | 19% | 2 | 1677 | 20,6% | 5604 | 17,2% | 8034 | 12,3% |
| R016-P006-T01-R007 | X1P3Dp | 3,11 E:A | 25% | 3 | 1608 | 19,7% | 5460 | 16,7% | 8353 | 12,8% |

## R016-P007-T01 · PDF 第 7 页 · Table 2

Table 2. The pipelined architectures after optimizations in the overall control circuitry.

[原表](R016-P007-T01.png) · 提取方式 pdf_text

| 行号 | 612 J. Table 2. Architecture | Sugier The pipelined Critical path Tclk Src : \[ns\] Dst(a) | architectures Logic delay | after Logic levels | optimizations Slices Tot. | in % | the overall LUTs Tot. | control % | Registers Tot. | circuitry. % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R016-P007-T01-R001 | X1aP2D | 2,64 F23:A | 19% | 1 | 1388 | 17,0% | 4641 | 14,2% | 6740 | 10,3% |
| R016-P007-T01-R002 | X1aP2h | 2,49 E:A | 24% | 2 | 1517 | 18,6% | 5140 | 15,8% | 6418 | 9,8% |
| R016-P007-T01-R003 | X1aP2p | 2,54 E:A | 21% | 1 | 1611 | 19,8% | 5139 | 15,8% | 6417 | 9,8% |
| R016-P007-T01-R004 | X1bP2D | 2,36 D:A | 28% | 2 | 1432 | 17,6% | 4643 | 14,2% | 6737 | 10,3% |
| R016-P007-T01-R005 | X1bP2h | 2,25 F23:A | 25% | 1 | 1570 | 19,3% | 5071 | 15,6% | 6415 | 9,8% |
| R016-P007-T01-R006 | X1bP2p | 2,16 A:p | 28% | 2 | 1582 | 19,4% | 5074 | 15,6% | 6420 | 9,8% |
| R016-P007-T01-R007 | X1bP3hp | 2,10 A:h | 29% | 2 | 1627 | 20,0% | 5077 | 15,6% | 8019 | 12,3% |
| R016-P007-T01-R008 | X1bP3hv | 2,24 A:h | 28% | 2 | 1809 | 22,2% | 5904 | 18,1% | 8019 | 12,3% |
| R016-P007-T01-R009 | X1bP3Dp | 1,93 CR:F23 | 36% | 2 | 1671 | 20,5% | 5460 | 16,7% | 8336 | 12,8% |

## 正文指标与公式原文

### PDF 第 1 页

Faculty of Electronics, Wrocław University of Science and Technology, Janiszewskiego St. 11/17, 50-372 Wrocław, Poland jaroslaw.sugier@pwr.edu.pl 

### PDF 第 1 页

Abstract. The KECCAK permutation function constitutes the essential part of the computations in the SHA-3 (Secure Hash Algorithm-3) standard. Its fast implementation in hardware is crucial for efﬁcient operation of many contem- porary ICT systems which commonly apply hashing e.g. in data storage and transmission or in security protection. This paper analyzes potential improve- ments in computation speed of the function if its hardware implementation uses a pipelined organization where the single KECCAK round is divided into two or three pipeline stages. The discussion starts with examination of various options for such pipelining and then the proposed architectures are implemented in a Spartan-7 FPGA device from Xilinx. Estimations of their maximum fre- quencies of operation illustrate speed gains (in terms of total throughput) which can be accomplished by the increased parallelization achieved through ﬁne- grained pipelining. The results indicate that after careful tuning of the overall control framework the complete module calculating the 1600-bit permutation can operate at frequencies exceeding 500 MHz even in a device from this economy-grade FPGA family. 

### PDF 第 1 页

The cryptographic hash algorithms for computer applications have been developed since 1990s but new research activities intensiﬁed in the new century with novel advances in cryptanalysis. Probably the most signiﬁcant progress in this area was made as a result of a contest for the new SHA-3 algorithm which was announced by the U.S. National Institute of Standards and Technology in 2007. Its idea was to utilize positive momentum created in cryptographer’s society by a successful competition for the AES block cipher (ﬁnalized in 2001) when the new block cipher was selected in an open and intensive debate of expert researchers and practitioners from all over the world. In an analogous manner, a public discussion of the SHA-3 competition ended with selection of the KECCAK algorithm for the new hash standard. This paper explores possible hardware implementations of the KECCAK permutation function in a Field Pro- grammable Gate Array (FPGA) for a speciﬁc architecture option: when the single cipher round is divided into multiple pipeline stages. 

### PDF 第 1 页

© The Editor(s) (if applicable) and The Author(s), under exclusive license to Springer Nature Switzerland AG 2020 W. Zamojski et al. (Eds.): DepCoS-RELCOMEX 2020, AISC 1173, pp. 606–615, 2020. https://doi.org/10.1007/978-3-030-48256-5_59 

### PDF 第 2 页

1.1 Motivation and Scope of This Work 

### PDF 第 2 页

KECCAK’S high cryptographic strength and resistance to attacks is achieved thanks to its involved and massive computational scheme which transforms a bulky 1600-bit state data – hence its efﬁcient implementation is a task which requires careful consideration. In hardware architectures pipelining is a classic method of achieving high data throughput and this direction was considered from the very beginnings as one of the evident options in implementation of this cipher. The particular topic of this paper – intra-round pipelining, i.e. an organization where the single cipher round is split into multiple stages which allows to process multiple sets of data in parallel – was e.g. examined in \[9\] where all the 4 elementary Keccak transformations were implemented as separate stages. As not all of them are equally complex, in order to balance the load the h transformation was split into two stages but authors do not present details of the split and of the ﬁnal organization neither discuss viability of other options – apart from reporting maximum operational fre- quency of their circuit in a Virtex-5 FPGA chip. A solution where the entire round is divided into two pipeline stages with registers between p and v transformations was proposed in \[1\] where it was veriﬁed across Virtex-5, 6 and 7 devices. In \[7\] authors presented an implementation with two computational cores operating in a sequence where each core computed half of the round iterations – which facilitates processing of multi-block messages – and this was also only tested in different Virtex chips. In all these papers (and numerous other ones about FPGA implementations of various cryptographic algorithms, e.g. in \[4–6\]) the problem of optimization was perceived as a task of ﬁnding only the best (with regard to the criteria adopted by the authors) design which operates by some margin faster than competition, without presentation of other feasible choices. More comprehensive discussion including additional, probably relatively close alternatives would enable taking an informed decision about choosing maybe some sub-optimal solution but a preferable one for a reason other than raw performance. This can be especially signiﬁcant in FPGA practice where the cryptographic unit must co- exist with other parts of the system realized in the same chip and with the same implementation process so that its optimization cannot govern the overall implemen- tation course. In this context, the character of this work is somewhat different and the attention is more broadly put on examination of how the idea of intra-round pipelining works in the case of this particular algorithm including evaluation of beneﬁts and costs of various design alternatives. The study comprises a total of 15 analyzed designs and they all were veriﬁed by implementation in a Spartan-7 FPGA device from Xilinx. The paper is organized as follows. The next section analyzes operations of the KECCAK round in order to identify viable pipelining options and introduces speciﬁc cases proposed in this work. The third section reports the implementation results and discusses optimizations in the overall control scheme which were necessary to keep its speed up with the fast pipeline stages. Section 4 evaluates the numerical results and is followed by conclusions. 

### PDF 第 3 页

The algorithm was deﬁned in \[2\] as a family of seven different size variants: with parameter l = 0…6, each variant operated on words of bit length w = 2l (w = 1…64) called lanes. A 5  5 array of lanes formed a state A; its total bit size was thus given as b = 25 ∙w = 25…1600. The last parameter derived from l was a number of rounds in the permutation function: nr = 12 + 2 l = 12 … 24. The SHA-3 standard \[8\] employs the largest 1600 bit version where l = 6, w = 64, b = 1600 and nr = 24. This variant is the sole interest of our work. The overall hashing scheme in KECCAK is based on a simple but effective concept of a cryptographic sponge (\[3\]) which operates by repeated application of the permutation function KECCAK-f() iteratively to consecutive chunks of the input stream or recursively to the state itself – during, respectively, actual hashing (so called absorbing phase) or generation of the output (squeezing phase). With straightforward implementation of the sponge scheme, the challenge of realization of the whole algorithm consists entirely in efﬁcient implementation of the permutation function. The function is computed by application of the round transformation nr times to the 1600-bit state which at ﬁrst is initialized directly with the input bits. Operation of a single round is a sequence of 5 elementary transformations of the state: h, q, p, v and i. Every transformation takes as its input the state produced by the preceding one. Figure 1 presents different hardware organizations of the complete permutation module which are considered in this paper. After common taxonomy of various architectural options available for any round-based cipher which is used e.g. in \[5\] or \[6\] we will use notation XnPm to describe an architecture with a cascade of n round instances which are split into m pipeline stages. 

### PDF 第 3 页

As the starting point in preparation of the pipelined designs (and as a reference solution used for their evaluation) the standard iterative case X1 was used where the state A is repeatedly processed by the only round instance nr times (in nr clock cycles) without pipelining. Such an implementation of the KECCAK permutation was already 

### PDF 第 3 页

Fig. 1. Implementations of the complete permutation function considered in this paper, from left to right: iterative one and with round divided into two or three pipeline stages. 

### PDF 第 4 页

examined in our previous works in \[10\] and \[11\] where it was used as a reference for comparison with loop unrolled cases (Xn where n > 1) optionally with extra-round pipelining (n  m). The two remaining organizations shown in Fig. 1 were created from the X1 case by application of intra-round pipelining and they constitute the actual subject of the study in this work. 

### PDF 第 4 页

Every elementary transformation in KECCAK can be seen as a block of hardware (logic gates) which alters value of the A vector. Most of the transformations involve XOR gates; only the v step uses also NOT and AND operators but still it can be expressed with a relatively simple equation where each new state bit depends on three old ones. The data ﬂow is strictly linear with the only minor aberrance in the h step: ﬁrst an auxiliary signal C and then D need to be computed from A and only afterwards the state is bitwise xor’ed with D. It should be noted that from the point of view of a hardware implementation the q and p transformations are empty because they only re-order bits in the state vector. In software such re-ordering can be quite time con- suming (loading the word to a CPU register, performing the rotation, saving the result) but in a digital circuit such re-ordering is implemented entirely in routing of the state vector when it is transmitted from h to v logic. Nevertheless, because the A vector is 1600 bit wide, in FPGA devices such re-routing can lead to complicated and lengthy – i.e. slow – propagation paths. Their successful implementation heavily depends on efﬁcient optimizations performed by both placement and routing tools. The ﬁgure also shows locations of registers introduced to create pipeline stages in the tested architectures. Most of them appear exactly at transformation boundaries with the only exception of h: its operation is expressed by a 3-level function so the D signal (at 2/3 of h) was also considered as a candidate location. Moreover, in this particular 

### PDF 第 5 页

• X1P2 (two pipeline stages, one intra-round register) – three variants with the round split at D, h or p locations; • X1P3 (three pipeline stages, two intra-round registers) – also three variants with registers at h and p, h and v, or D and p. 

### PDF 第 5 页

All the six pipelined architectures were implemented in a Spartan-7 xc7s50fgga484-2 device from Xilinx using the Xilinx Synthesis Tool (XST) and the latest Vivado 2019.2 software suite. The module of the permutation function was extended with basic serial- to-parallel input/output logic so that the design was completely functional. Table 1 lists parameters of the implementations with the X1 case added for reference. The group of the ﬁrst four columns describe performance that was determined by the longest propagation path: minimum clock period which leads to the maximum operating fre- quency, location of the critical path (components it runs from : to), percentage of its delay generated by logic resources (i.e. excluding routing) and number of logic levels i.e. the function generators. All these parameters were reported by the implementation tools for the ﬁnal, completely routed design. Additionally, in column 3 some particular components of the overall control infrastructure are introduced as sources/destinations of the critical paths: CR is a round counter (mod 24) which holds current number of iteration and E is a general enable (active) ﬂag controlling globally operation of all mayor elements. The last three columns give sizes of the designs in, respectively, slices, LUTs (logic generators) and registers of the FPGA array. In the ideal case, in any X1Pm architecture the Tclk period should be reduced approximately to 1/m of the value of the X1 case (ignoring in this crude approximation delays of the register ﬂipﬂops – this will be considered in the next section). It is clearly seen that the actual Tclk values are far from this reduction and, to make the situation even worse, all the P3 cases are actually slower than any of the P2 one – which indicates some serious implementation problems caused by an increased total number of individual paths to be routed in P3 organizations vs in P2 ones. The reason is indicated in the column giving the location of the critical path: only in the X1 case it runs as expected through the round logic (from and to register A located at the round entrance; compare Fig. 1) while in the P2 & P3 cases the limits come from the control infrastructure: the round counter or the global active ﬂag rather than from the in-round 

### PDF 第 6 页

To remedy this problem two modiﬁcations in the overall X1 control scheme were introduced. The ﬁrst one addressed problem of slow interpretation of the CR state: it was identiﬁed that excessive delay was generated by a comparator signaling maximum value CR = 23 used to stop the loop, so it was replaced with a new dedicated ﬂipﬂop (denoted here as F23) which was set by a rising clock edge with a condition CR = 22. In this way operation of the comparator was moved to the preceding clock period. Such a modiﬁcation will be marked with a subscript X1a. Results after its application to the three X1P2z cases are shown in Table 2. The presented performance parameters indeed conﬁrm that the comparator was no longer generating the longest propagation but – while the best X1aP2h case started to operate 13% faster than before – the critical delay still was not caused by the round logic. Another bottleneck exposed this time was the global enable ﬂipﬂop E used to control operation of all mayor components of the X1 infrastructure. Such a ﬂipﬂop was a simple and convenient method for overall control of the design and was successfully used up to this point (including all our previous KECCAK implementations in \[10\] and \[11\]) but now it could not keep up with the high speed of the intra-pipelined rounds. To remove it an entirely different control framework was applied: in place of a global ﬂag only one Clock Enable input was used which did not enter any other logic other than CE inputs at the registers so that it could be implemented in one control set. The designs with this second modiﬁcation (added to the ﬁrst one) are denoted with a subscript X1b. The modiﬁcation changed mode of module operation (continuous enable instead of a start pulse) but, as the results in Table 2 reveal in the column Src:Dst, ﬁnally the designs were limited by the propagation of round logic i.e. by organization of the pipeline. This modiﬁcation reduced the clock period by another 13% compared to the X1aP2 cases to the total of 34% vs the unoptimized X1P2 organizations. 

### PDF 第 6 页

Table 1. Parameters of the ﬁrst X1P2 and X1P3 implementations. 

### PDF 第 7 页

The X1P3zz organizations were also implemented with this modiﬁcation and in the further discussion only results received on the X1b platform (the last 6 rows in Table 2) will be considered as the representative applications of the pipelined architectures. 

### PDF 第 7 页

The two basic speed and size attributes of all 6 pipelined architectures – the maximum frequency of operation and the number of occupied slices in the FPGA array – are shown in Fig. 3. In all types of architectures considered here (X1, X1P2 and X1P3) the operational frequency is proportional by the same factor to the data throughput expressed e.g. in permutations per second so the shape of the left chart can serve also for comparison according to this criterion. Among the P2 cases, the fastest design was the one with the furthest pipeline register i.e. located at the p output but the second fastest – with stage boundary at h – was slower only by 4% (2.25 vs 2.16 ns). Both designs occupied very similar number of slices and were by *10% larger than the X1bP2D case but this increase was compensated by better speed. In the P3 architectures, the verdict is unquestionable: the winner is the X1bP3Dp variant which offers clearly the best speed and good size. Overall, adding the pipeline to the pure iterative X1 case did not signiﬁcantly increase size of the implementations: if subtract 2  1600 input/output storage ﬂipﬂops from the number of registers in Tables 1 and 2, their increases (by 2 or 3 times) correspond closely to the new pipeline ﬂipﬂops yet such large growth is not seen in slice occupancy. This conﬁrms that pipelining was very well absorbed by the slices 

### PDF 第 8 页

Actual values of Tclk can be compared to these estimations and such results are in the left chart of Fig. 4. They indicate that the best effect of the two-stage pipelining is actually very close to the theoretical optimum with its clock slower by only 5%. The result of the three-stage pipelining is somewhat worse but still not so distant (+27%). These effects should be considered very good especially in such a complex and structurally involved circuit as the KECCAK core. It was proved in our other studies \[10, 11\] that especially cryptographic algorithms – with their dense, complicated and pur- posely awkward propagation paths – can use capacities of FPGA arrays up to the limits, in particular saturating their routing resources. No signs of such saturation are seen in case of these pipelined designs on the Spartan-7 platform. Nevertheless, it should be noted that the ﬁnal raw speed of the modules is not high enough to keep the latency – the calculation time for one set of input data – on the same level as in the X1 architecture. In any m-stage pipeline the data must go through m times more steps so keeping latency down is possible only if the clock period is divided exactly by the m factor. This can be easier to reach (or to approach) in a design with longer propagation paths but when they are – as in our case – single nanoseconds 

### PDF 第 8 页

Frequency \[MHz\] X1                      X1P2                             X1P3 

### PDF 第 8 页

Fig. 3. Speed and size of the pipelined designs vs the basic X1 architecture. 

### PDF 第 9 页

long and comprise only one or two levels of logic then the tCQ + tSU component in Eq. (2) is relatively too high. As a result, actual latencies in the pipelined designs (as shown in the right chart of Fig. 4) are longer by 18% vs the X1 architecture in the best P2 case and by 57% in the P3 one – so this slowdown is inevitable. 

### PDF 第 9 页

The paper presented studies on efﬁciency of intra-round pipelining applied to FPGA implementations of the KECCAK permutation function. Starting from the standard iter- ative organization with one cipher round instantiated in hardware 6 candidate designs with two and three pipeline stages were proposed after analysis of the round logic. Very high speed of operation of the stages forced additional optimizations in the iteration control logic after which the complete permutation modules could reach frequencies of 462 MHz (two stages) and 519 MHz (three stages) in a Spartan-7 FPGA device from Xilinx. These frequencies correspond to effective speed of, respectively, 19.3 and 21.6 million permutations per second which translates to hashing throughput of e.g. 22.2 and 24.9 Tbps in the SHA3-224 standard. Compared to the ordinary iterative case the pipelining increased the throughput by 70% (2 stages) or 91% (3 stages) although at the cost of latencies extended by 18% and 57%. The results prove also good implementation efﬁciency of the pipelined architectures in the target FPGA family especially regarding the speed of the two-stage cases where the results deviate within single percents from theoretically best achievable values. Implementation tools were also effective with regard to design sizes which in terms of slice utilization increased acceptably by 19% and 25%. 

### PDF 第 9 页

1. Athanasiou, G.S., Makkas, G., Theodoridis, G.: High throughput pipelined FPGA implementation of the new SHA-3 cryptographic hash algorithm. In: 2014 6th International Symposium on Communications, Control and Signal Processing (ISCCSP), Athens, pp. 538–541 (2014) 

### PDF 第 9 页

Latency \[ns\] X1                      X1P2                               X1P3 

### PDF 第 9 页

Fig. 4. Actual values of the clock periods expressed as percentages of the theoretical best values (left) and latencies of calculation in the KECCAK modules (right). 

### PDF 第 10 页

http://keccak.noekeon.org. Accessed March 2020 4. Gaj, K., Homsirikamol, E., Rogawski, M., Shahid, R., Sharif, M.U.: Comprehensive evaluation of high-speed and medium-speed implementations of ﬁve SHA-3 ﬁnalists using Xilinx and Altera FPGAs. In: The Third SHA-3 Candidate Conference. Available: IACR Cryptology ePrint Archive, 2012, p. 368 (2012) 5. Gaj, K., Kaps, J.P., Amirineni, V., Rogawski, M., Homsirikamol, E., Brewster B.Y.: ATHENa – automated tool for hardware EvaluatioN: toward fair and comprehensive benchmarking of cryptographic hardware using FPGAs. In: 20th International Conference on Field Programmable Logic and Applications, Milano, Italy (2010) 6. George Mason University: ATHENa - Automated Tools for Hardware EvaluatioN. http:// cryptography.gmu.edu/athena. Accessed March 2020 7. Ioannou, L., Michail, H.E., Voyiatzis, A. G.: High performance pipelined FPGA implementation of the SHA-3 hash algorithm. In: 4th Mediterranean Conference on Embedded Computing (MECO), Budva, pp. 68–71 (2015) 8. National Institute of Standards and Technology: SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions. http://dx.doi.org/10.6028/NIST.FIPS.202. Accessed March 2020 9. Pereira, F., Ordonez, E., Sakai, I., Souza, A.: Exploiting parallelism on KECCAK: FPGA and GPU comparison. Parallel Cloud Comput. 2(1), 1–6 (2013) 10. Sugier, J.: Efﬁciency of Spartan-7 FPGA devices in implementation of contemporary cryptographic algorithms. J. Pol. Saf. Reliab. Assoc. 9(3), 75–84 (2018) 11. Sugier, J.: Low cost FPGA devices in high speed implementations of KECCAK-f hash algorithm. In: Zamojski, W., Mazurkiewicz, J., Sugier, J., Walkowiak, T., Kacprzyk, J. (eds.) Proceedings of the Ninth International Conference on Dependability and Complex Systems DepCoS-RELCOMEX. Advances in Intelligent Systems and Computing, Brunów, Poland, 30 June–4 July 2014, vol. 286. Springer, Cham (2014) 12. Sugier, J.: Optimizing the pipelined DES cracker implemented in contemporary popular- grade FPGA devices. In: Kabashkin, I., et al. (eds.): RelStat 2019, LNNS 117 (to be published) 

