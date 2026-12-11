# A Low-Complexity Reed-Solomon Decoder

[PDF](../../../references/RS/R123-2008.pdf) · SHA-256 388004070b40565ef043deb6ad1561b9e3a125fb971b0831b51724f1568848eb

共 5 个表格区域、24 行、70 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R123-P003-T01 · PDF 第 3 页 · Table I

TABLE I

[原表](R123-P003-T01.png) · 提取方式 pdf_text

| 行号 | COMPARISON Algorithm | FOR Multipliers | 列3 | COMPLEXITIES Registers | TABLE AND | I DELAYS OF FEP ALGORITHMS Clock Critical Path Cycles Delay |
| --- | --- | --- | --- | --- | --- | --- |
| R123-P003-T01-R001 | ME | 8t | + 8 | 4t | + 4 | 2t Tadd + Tmult + Tmux |
| R123-P003-T01-R002 | iBM | 3t | + 3 | 3t | + 3 | 4t >2(Tadd+Tmult) |

## R123-P003-T02 · PDF 第 3 页 · Table II

TABLE II

[原表](R123-P003-T02.png) · 提取方式 pdf_text

| 行号 | HARDWARE Block/Algorithm | COMPLEXITIES Multipliers | TABLE OF | II DECODING Adders | 列5 | BLOCKS Registers | AND | DECODERS Multiplexers |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R123-P003-T02-R001 | CS/Horner | 2t |  | 2t |  | 2t |  | 2t |
| R123-P003-T02-R002 | FEP/iBM | 3t | + 3 | 2t | + 1 | 3t | + 3 | t |
| R123-P003-T02-R003 | DEP/Chien&Forney | 2t | + 1 | 2t | + 1 | 2t | + 1 | 0 |
| R123-P003-T02-R004 | 3-block decoder | 7t | + 4 | 6t | + 2 | 7t | + 4 | 3t |
| R123-P003-T02-R005 | Proposed decoder | 3t | + 3 | 4t | + 2 | 3t | + 3 | 8t + 8 |

## R123-P003-T03 · PDF 第 3 页 · Table I

Table I. It can be observed that ME could compute at a

[原表](R123-P003-T03.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R123-P003-T03-R001 | k = k + 1, go back to 2). |
| R123-P003-T03-R002 | Fig. 2. Pseudocode of iBM Algorithm |
| R123-P003-T03-R003 | S(x) Polynomial Ω2(x) |
| R123-P003-T03-R004 | Buffer Forney |
| R123-P003-T03-R005 | multiplication |
| R123-P003-T03-R006 | A(x) E(x) |
| R123-P003-T03-R007 | Horner iBM Chien |
| R123-P003-T03-R008 | S(x) |
| R123-P003-T03-R009 | R(x) |
| R123-P003-T03-R010 | Buffer |

## R123-P004-T01 · PDF 第 4 页 · Table III

TABLE III

[原表](R123-P004-T01.png) · 提取方式 pdf_text

| 行号 | STATES Stage | OF MULTIPLEXERS S1 S2 | TABLE III S3 | IN THE S4 S5 | DECODER S6 | S7 S8 |
| --- | --- | --- | --- | --- | --- | --- |
| R123-P004-T01-R001 | Horner | 1 | 3 1 | 1 | 1 | - - - |
| R123-P004-T01-R002 | iBM | 2 | 2 1 | 2 | 2 | 2 2 X |
| R123-P004-T01-R003 | Computing Ω(x) | 2 | 2 - | - | - | - - 2 |
| R123-P004-T01-R004 | Chien&Forney | - 1 | 3 | - - | 1 | 1 1 |

## R123-P005-T01 · PDF 第 5 页 · Table IV

TABLE IV

[原表](R123-P005-T01.png) · 提取方式 pdf_text

| 行号 | COMPARISON Decoder | TABLE IV FOR PERFORMANCES #ALUTs /Check Symbol | OF RS DECODERS #Memory Bits /Check Symbol | Throughput (Mb/s) |
| --- | --- | --- | --- | --- |
| R123-P005-T01-R001 | Propsed | 77.5 | 42.3 | 462 |
| R123-P005-T01-R002 | Altera’s IP core | 107.5 | 384.0 | 1408 |
| R123-P005-T01-R003 | Jun Xie’s | 351.1 | - | 1536 |

## 正文指标与公式原文

### PDF 第 1 页

Nan Jiang, Kewu Peng, and Zhixing Yang State Key Laboratory on Microwave & Digital Communications Tsinghua National Laboratory for Information Science and Technology Tsinghua University, Beijing 100084, China Email: jn06@mails.tsinghua.edu.cn 

### PDF 第 1 页

Abstract—A new low-complexity Reed-Solomon decoder is presented in this paper. The proposed RS decoder features a novel time-sharing scheme of decoding elements, and thus a low complexity for hardware implementation. After existing RS decoding algorithms are investigated, the algorithms with lower complexities are introduced in the decoder. The regular architec- ture for inversion-free Berlekamp-Massey algorithm of ﬁnding the error-locator polynomial is employed and further exploited for computing syndromes and determining the error pattern, two other phases of RS decoding. As shown in synthesis results, the FPGA resource is reduced by about 75% in contrast to that of the conventional decoder. Attaining signiﬁcant reduction of hardware complexity, the proposed decoding architecture is competent for efﬁciency-demanding systems, in particular for wireless and mobile communication systems. 

### PDF 第 1 页

Communication and broadcasting systems, particularly wireless systems, often incur channel impairments. Thus, the use of error correcting codes is essential. Originally discovered by I. S. Reed and G. Solomon in 1960, Reed-Solomon (RS) code is one of the most widely used error correcting codes. As a class of nonbinary linear cyclic codes, RS codes perform well against burst noise, and have been employed in many applications, such as digital multimedia broadcasting, wireless and mobile communications, optical communications, and data storages \[1\]. Recently reported RS decoders for optical communications have achieved throughputs of several Gb/s \[2\], \[3\]. However, as a result of restricted frequency bandwidths, the throughputs of wireless communication systems are usually much lower than those of wired wideband systems. Moreover, mobile and wireless systems are demanding for reduction in hardware complexity. RS decoders with low complexity are intensely demanded, due to recently growing interests in wireless and mobile multimedia transmission systems. The common algebraic decoding of RS codes mainly con- sists of three phases: computing syndromes (CS), ﬁnding the error-locator polynomial (FEP), and determining the error pattern (DEP). Among the phases, FEP is the most complex one, which can be solved by modiﬁed Euclidean algorithm (ME) \[4\] or Berlekamp-Massey algorithm \[5\]. Divisions in every recurrence of Berlekamp-Massey algorithm cost consid- erable computing resource and storage capacity. Inverse-free Berlekamp-Massey (iBM) algorithm \[6\] has been proposed to eliminate the divisions in BM. Compared with ME, iBM can be implemented with a regular hardware architecture of 

### PDF 第 1 页

lower complexity \[2\], \[3\], \[6\]. In this paper, a decoder with low complexity is derived. Our work was motivated by the observation, that the architectures of the three decoding steps are fairly similar, and, thus, some hardware modules can be sequentially shared among the three steps to reduce the complexity of decoder. The rest of the paper is organized as follows. A brief overview on RS codes is given in section II. In section III, after investigating the existing algorithms for decoding, the novel low-complexity RS decoder is presented. And in section IV, conclusion remarks are drawn to summarize this paper. 

### PDF 第 1 页

In this section, a brief overview on arithmetic, encoding and decoding of RS codes is presented. An RS (N, K, m) code, with code word length N and data word length K, is a linear cyclic code, whose m-bit symbols are elements over ﬁnite ﬁeld (also called Galois Field), GF(2m). For this code, the minimum distance of codewords is δ = N −K + 1, and t symbol errors are able to be corrected, where t = ⌊(N −K)/2⌋. RS codes achieve the Singleton bound on word distance of linear codes \[7\]. Therefore, in the literature \[7\], \[8\], it is remarked that RS codes are maximum distance separable (MDS). 

### PDF 第 1 页

A ﬁnite ﬁeld is a algebraic system formed by a ﬁnite col- lection of elements, together with dyadic operations addition and multiplication. Operations of RS symbols must be carried out according to ﬁnite-ﬁeld arithmetic \[8\]. Addition over ﬁnite ﬁeld can be implemented with bit-by- bit exclusive-OR functions of two addends. Namely, the sum of two ﬁnite-ﬁeld elements, A = (am−1, am−2, · · · , a0) and B =(bm−1, bm−2, · · · , b0), is 

### PDF 第 1 页

For a lots of multiplications are involved in RS decoding, complexity of the RS decoder depends much on the ﬁnite-ﬁeld multiplier. With both multiplicands expressed in polynomial form, ﬁnite-ﬁeld multiplication can be performed by multi- plying those two polynomials and then reducing the product polynomial with the ﬁeld generator polynomial of GF(2m). In 

### PDF 第 3 页

4) If d(k+1) ̸=0 and 2l(k) ⩽k: Γ (k+1)(x) = Λ(k)(x), l(k+1) =k+1−l(k), θ(k+1) =d(k+1); otherwise: Γ (k+1)(x)=xΓ (k)(x), l(k+1) = l(k), θ(k+1) = θ(k). 

### PDF 第 3 页

Performances of ME \[4\] and iBM \[6\] are summarized in Table I. It can be observed that ME could compute at a higher speed, while iBM achieves lower hardware complexity. Maintaining polynomials with lower degrees, iBM could save up to 50% multipliers, compared with ME. Thus, iBM is preferred in our FEP block. Equation (3) can be interpreted as a LFSR generating the syndrome sequence with feedback coefﬁcients λi. BM algorithm iteratively synthesizes the minimum-length LFSR that can produce the given syndrome sequence, and thus ﬁnds the minimum-order error-locator polynomial \[5\]. Divisions in BM are eliminated by iBM for simpliﬁcation. The pseudocode of iBM algorithm is described in Fig. 2. The algorithm only consists of addition, multiplication, shift, and comparison operations, and, thus, is suitable for hardware implementation. When k = δ −1, the iBM algorithm ends with Λ(δ−1)(x) = φΛ(x), where φ is a multiplying constant \[6\]. Afterward, Ω(x) can be computed as polynomial multiplication in (4). For the frequency-domain method of FEP, after extrap- olating the syndrome sequence to complete error pattern in frequency domain, FF-IDFT, evaluating a polynomial of degree N−1 for K times, is required. However, the degrees of 

### PDF 第 3 页

Λ(x) and Ω(x), evaluated in Chien and Forney’s algorithms, are no more than t. Besides, the constant φ contained in Λ(x) of iBM must be eliminated for frequency-domain method with t extra ﬁnite-ﬁeld divisions, but it will not affect Chien and Forney’s algorithms. Obviously, the time-domain method can solve DEP with considerably lower hardware complexity. Therefore, Chien and Forney’s algorithms are adopted in our low-complexity decoder. Introducing the periodicity of ﬁnite ﬁeld, αi = α−(N−i), Chien algorithm can ﬁnd out all the roots of Λ(x) expediently. The procedure of Chien algorithm is: from i = 0 to N −1, test whether Λ(x) equals to zero at αi one by one, and, if it does at αi, declare that an error has occurred at the code symbol rN−i. At the same time, the error magnitude for rN−i is determined by Forney algorithm: 

### PDF 第 3 页

where Λ′(x) is the ﬁnite-ﬁeld derivative of Λ(x). In order to reduce computation, Λ′ α−(N−i) , which is calculated in Forney algorithm, can be used to obtain the value of Λ  α−(N−i) for Chien algorithm. According to the investigation above, the ﬂow chart for proposed RS decoder using low-complexity algorithms is illustrated in Fig. 3. 

### PDF 第 3 页

The very large scale integration (VLSI) implementation of iBM was proposed by Reed \[6\], which arranges registers with multipliers and adders in a simple and regular order. Mean- while, Horner’s rule, Chien algorithm and Forney algorithm can be implemented by registers equipped with multipliers and adders \[8\], \[9\]. It could be observed that the architectures for Horner, iBM, and Chien & Forney are fairly similar. Accordingly, the proposed decoder compresses CS and DEP blocks into FEP block of iBM to reduce hardware complexity. 

### PDF 第 4 页

Fig. 4. Architecture of Proposed Low-Complexity RS Decoder 

### PDF 第 4 页

In Table II, the amounts of hardware components required in decoding blocks are described; furthermore, the complexities of conventional 3-block decoder and the proposed decoder are also compared. Among the components listed in Table II, ﬁnite-ﬁeld multiplier requires much more logic resource than the others. It could be expected that the number of multipliers in the proposed decoder will be reduced by about 57%, compared with that of conventional 3-block decoder. Architecture of the proposed low complexity RS decoder is depicted in Fig. 4, in which all decoding steps are im- plemented sequentially. The decoder could be summarized as three register groups, register T, λ, γ, and three multiplier groups, multiplier m1, m2, m3. Each register group consists of t+1 m-bit subregisters, and each multiplier group consists of t+1 ﬁnite-ﬁeld multipliers. All the registers are synchronized by the data clock of received word. Managed by control signal and decision signal, multiplexers reconﬁgure the decoder to accommodate the three decoding blocks. In the following description, it is assumed for convenience that the parameter ε is taken as 1, δ is odd, and t is even. A complete decoding procedure is described as follows. Once a received word is available at the input, a decoding process is started. Firstly, registers T and λ along with multiplier m1 and m2 are devoted to CS. All subregisters in T and λ are initialized with zero. Register T and the ﬁrst t−1 subregisters of λ are engaged in computing the 2t syndrome symbols, and the last two subregisters of λ are idle. Multiplicands of m1 and m2 are set to  α, α2, · · · , αt+1 and  αt+2, αt+3, · · · , α2t, 0, 0  , respectively. Registers T and λ are updated by the adders nearby. Received word symbols are fed to the adders updating registers T and λ, and buffered by R RAM, a K × m-bit random access memory (RAM), also. Syndrome symbols are computed by repeating multiplications and additions as (1). Thus, after N clock cycles, the contents in registers T and λ are (s0, s1, · · · , st) and (st+1, st+1, · · · , s2t−1, 0, 0). Then registers T and λ are serialized to shift syndrome symbols into 

### PDF 第 4 页

(“-” denotes Don’t Care, and “X” denotes Determined by Decision Signal. The digit 1,2 or 3 denotes the port to which the multiplexers are switched.) 

### PDF 第 4 页

S RAM, a 2t×m-bit RAM for buffering syndrome sequence. Secondly, FEP using iBM are carried out. Syndrome sym- bols are transferred from S RAM to register T. In this stage, the decoder operates as the circuits presented by Reed \[6\]. Register λ stores the coefﬁcients of Λ(k)(x), while register γ stores the coefﬁcients of Γ (k)(x) in iBM. After 2t cycles, iBM ﬁnishes with the coefﬁcients of Λ(x), (λ0, λ1, · · · , λt), in register λ. Then, syndrome symbols are shifted to register T again to be multiplied by Λ(x) in register λ. According to (3), the coefﬁcients of Ω(x) are produced one by one at the dis- crepancy d, and then shifted into register γ. Thus, after 2t more cycles, the contents in register γ are (ωt−1, ωt−2, · · · , ω0, 0). Lastly, since Λ(x) and Ω(x) has already been in registers λ and γ, algorithms Chien and Forney of DEP are carried out. Registers λ and γ are updated by multipliers m1 and m3 respectively. The multiplicands of multiplier m1 are set as  1, 1, α2, α2, α4, α4, · · · , αt−2, αt−2, αt , and those of m3 are  αt−1, αt−2, · · · , α, 1, 0  . The register X is initialized with 1, and multiplied by α once a clock cycle. The DEP lasts for K clock cycles, from i = 1 to K. At the ith cycle, the contents of registers γ are 

### PDF 第 4 页

and, thus, do = Λ′(αi) = Λ′(α−(N−i)), while de is the sum of even items in Λ(α−(N−i)). The error magnitude YN−i is computed by dividing Ω(α−(N−i)) with Λ′(α−(N−i)) as (5). Λ(α−(N−i)) can be obtained by adding de to the product of do and register X= α−(N−i). At this cycles, received symbol rN−i is also read from R RAM. With evaluations of the error- locator polynomial Λ(α−(N−i)) and error magnitudes YN−i, errors can be corrected immediately: if Λ(α−(N−i)) = 0, rN−i +YN−i is output as decoded code symbol; otherwise, rN−i is output. To clarify the reconﬁguration of the decoder, states of the multiplexers during each decoding stage are listed in Table III. In Fig. 4, the multiplexing ports are marked by the lines on the wire ends. The decoding speed of this structure is determined by the critical path, which calculates the discrepancy d and 

### PDF 第 5 页

update register λ. It can be obtained that the critical path delay is approximately 2Tmult + ⌈log2t⌉Tadd + 4Tmux. If a higher decoding speed is needed, a multiplexing architecture is required. As a result, the proposed architecture is regular and compact for decoding Reed-Solomon codes. 

### PDF 第 5 页

An RS (254, 206, 8) decoder employing the proposed architecture was implemented with Verilog HDL and veriﬁed using ModelSim simulator. The outputs from the Verilog- coded decoder were validated with a bit-accurate C-coded model. After functional and timing veriﬁcation, the decoder was synthesized for Altera’s FPGA of Stratix II family using the Quartus II compiler. Implementation results of the RS (254, 206, 8) decoder is presented in Table IV. In addition, performances of an RS decoder for optical communications \[11\] and an Altera’s intellectual property (IP) core for RS codes \[12\], both of which provide FPGA implementation results, are also described in Table IV for comparison. Hardware complexities for decoders are measured with the numbers of adaptive look-up tables (ALUT) and memory bits. Given that the scale of RS decoder is in proportion to the number of check symbols, the hardware complexities are normalized by N −K. Table IV shows that the proposed decoding architecture signiﬁcantly reduces hardware complexity. Besides, through experiential and approximate conversion between amounts of FPGA elements and logic gates, it can be observed that hardware complexity of the proposed architecture gets fairly lower than those of RS decoders in the literature \[3\] and \[13\]. Although the operating speed of the proposed decoder is lower than those of existing decoders, the decoder can sat- isfy throughput of wireless systems with restricted frequency bandwidths. Nevertheless, when some proposed decoders are multiplexed to achieve higher throughput, the proposed decod- ing architecture still shows reduction of complexity, compared with existing decoders with equivalent throughput. 

### PDF 第 5 页

The work reported in this paper is supported in part by the National High Technology Research and Development Pro- gram of China (863 Program) under Grant 20060101Z2174. 

### PDF 第 5 页

\[1\] Stephen B. Wicker and Vijay K. Bhargava, Reed-Solomon Codes and Their Applications, Piscataway, NJ: IEEE Press, 1994, chap. 1, 3, 4, 7, 8, and 9. \[2\] Dilip V. Sarwate and Naresh R. Shanhag, “High-speed architectures for Reed-Solomon decoders,” IEEE Trans. on Very Large Scale Integr. (VLSI) Syst., Vol. 9, No. 5, pp. 641-655, October 2001. \[3\] Hanho Lee, “A high-speed low-complexity Reed-Solomon decoder for optical communications,” IEEE Tans. Circuits Syst.II, Exp. Briefs, Vol. 52, No. 8, pp. 461-465, August 2005. \[4\] Y. Sugiyama, M. Kasahara, S. Hirasawa, and T. Namekawa, “A method for solving key equation for decoding Goppa codes,” Inf. & Control, 27, pp. 87-99, 1975. \[5\] James L. Massey, “Shift-register synthesis and BCH decoding,” IEEE Trans. on Inform. Theory, Vol. It-15, No. 1, pp. 122-127, January 1969. \[6\] I. S. Reed, M. T. Shih, T. K. Truong, “VLSI design of inverse-Free Berlekamp-Massey algorithm,” IEE Proceedings-E, Vol. 138, No. 5, pp. 295-298, September 1991. \[7\] Richard C. Singleton, “Maximum distance q-nary codes,” IEEE Trans. Inform. Theory, Vol. 10, pp. 116-118,1964. \[8\] Shu Lin, Daniel J. Costello, Error Control Coding: Fundamentals and applications, 2nd ed. Upper Saddle River, NJ: Prentice Hall, 2004, chap. 6 and 7. \[9\] R. T. Chen, “Cyclic decoding procedure for BCH codes,” IEEE Trans. Inform. Theory, Vol. IT-10: pp. 357-363, October 1964. \[10\] G. D. Forney, “On decoding BCH codes,” IEEE Trans. Inform. Theory, Vol. IT-11, No. 4: pp. 357-363, October 1965. \[11\] Jun Xie, Xiaodong Tu, Songxin Yuan and Gang Hu, “A low-complexity Reed-Solomon decoder for GPON,” in Proc. 2006 Int. Conf. Commun., Circuits and Syst., Volume 4, pp. 2488-2492, June 2006. \[12\] Altera Cooperation. (2004 July). Reed-Solomon Com- piler User Guide, Vers. 3.6.0 \[Online\]. Available: http://www.altera.com.cn/literature/ug/rs-compiler ug.pdf. \[13\] Abid Rashid, Frank H.P. Fitzek, Ole Olsen, Yannick Le Moullec and Morten Gade, “A low complexity, high speed, regular and ﬂexible Reed Solomon decoder for wireless communication,” inProc. 2006 IEEE Conf. on Design and Diagnostics of Electron. Circuits and Syst., pp. 31-36. 

