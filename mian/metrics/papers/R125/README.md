# A New High-Speed Architecture for Reed-Solomon Decoder

[PDF](../../../references/RS/R125-2009.pdf) · SHA-256 3c24ea6bacdc05e9d05e6a5f6acd6f6417555a4d1b66446afac0c3a880c7c382

共 2 个表格区域、8 行、12 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R125-P005-F01 · PDF 第 5 页 · Table II

TABLE II.

[原表](R125-P005-F01.png) · 提取方式 pdf_text

| 行号 | Algorithm riBM | TABLE Adder 3t+1 | I. Multiplier in KES 6t+2 | COMPARISIONS OF Multiplier shortened 2t |
| --- | --- | --- | --- | --- |
| R125-P005-F01-R001 | UiBM | 1 | 2 | 2t |
| R125-P005-F01-R002 | TiBM-1 | 3 | 6 | 2t |
| R125-P005-F01-R003 | TiBM-2 | 3 | 6 | 2t |
| R125-P005-F01-R004 | TiBM-3 | 3 | 6 | 2 |

## R125-P005-T01 · PDF 第 5 页 · Table I

TABLE I.

[原表](R125-P005-T01.png) · 提取方式 ocr

| 行号 | 原始符号或文字行 |
| --- | --- |
| R125-P005-T01-R001 | TABLE I. COMPARISIONSOFHARDWARECOMPLEXITYANDKESLATENCY |
| R125-P005-T01-R002 | Multiplier Multiplier for Syndrome- Critical |
| R125-P005-T01-R003 | Algorithm Adder KES delay |
| R125-P005-T01-R004 | in KES shortened code Loading MUX Path |

## 正文指标与公式原文

### PDF 第 1 页

National Key Lab. of Communications,  University of Electronic Science and Technology of China, 610054, Chengdu, China  

### PDF 第 1 页

Reed-Solomon (RS) codes have been widely employed  in a variety of communication systems, especially in the  applications demanding for high error correcting capability,  such as deep space communication link, digital subscriber  loops and wireless systems. In addition, RS codes are  expected to be used as outer codes in concatenated coding  schemes for 4G wireless communication systems \[1, 2\].  

### PDF 第 1 页

In recent years, Modified Euclidean (ME) algorithm \[3\]  and riBM algorithm \[4\] have become the two most popular  solutions to implement RS decoder. The key advantages of  the two algorithms are their extremely regular structure and  short critical path delay. However, they require a large  number of multipliers, thereby increasing the amount of  silicon area and the power consumption. Through  introducing folding technique, UiBM algorithm introduced  in \[5\] dramatically reduces the number of multipliers at the  expense of large decoding latency and low throughput.  

### PDF 第 1 页

Under the hard decision consideration, a typical RS  decoder consists of three parts: syndrome computation (SC)  block, key equation solver (KES) block and Chien search  and error evaluator (CSEE) block \[4\].  

### PDF 第 1 页

Let N and t be the code length and error-correction  capacity respectively. The received polynomial can be  denoted as R(x)=RN-1xN-1+...+R1x+R0. Given the fact that the  code symbols are fed into RS decoder one by one in most of  the current applications, a serial calculation based on  Horner's rule is particularly suitable for implementing SC  block, which takes N clock cycles. A common method used  in CSEE block is exhaustive searching-all possible locations  from RN-1 to R0, and the latency is N clock cycles. By  contrast, the delay of KES block varies significantly from an  algorithm to another. Therefore, KES block usually plays a  central role in RS decoder.  

### PDF 第 1 页

According to \[4\], the coefficients of error locator  polynomial σ(x) and error value polynomial Δ(x) in riBM  algorithm are updated as  

### PDF 第 1 页

B(x) and θ(x) are intermediate polynomials. L, δ and γ are  intermediate variables. As to the implementation, the 6t+2  multipliers in KES block allow all the coefficients of these  polynomials to be updated in one clock cycle. As a result,  riBM algorithm requires only 2t clock cycle to solve the key  equation. However, the short delay of KES block is hardly  conducive to an overall performance except for the decoding  latency when applied to various practical applications. Take  DVB1 standard (N=204, t=8) for example. The KES block,  the most resource-consuming part, has to stay in idle for N  −2t=188 clock cycles during the process of every code block,  which means a fairly low resource utilization efficiency.  

### PDF 第 1 页

2009 International Conference on Networks Security, Wireless Communications and Trusted Computing 

### PDF 第 1 页

2009 International Conference on Networks Security, Wireless Communications and Trusted Computing 

### PDF 第 2 页

Basically, UiBM is a completely-serial version of riBM.  It is true that this algorithm demands far less multipliers than  riBM algorithm. However, the enormous latency, as much as  6t2, makes it very difficult to support high throughput or  continuous decoding. In the case of IEEE802.16d standards  (N=255, t=8), due to 6t2>N, code blocks can not be  continually fed into the decoder, and the throughput pales in  comparison with riBM algorithm.  

### PDF 第 2 页

To express (1) in the same form, we substitute σj (k) and  Bj (k) for σt −j (k) and Bt −j (k) respectively. And then  

### PDF 第 2 页

This means that the coefficients σj(k+1), ΔHj(k+1) and  ΔLj(k+1) can be computed in one clock cycle. In this way, it  would take t+1 clock cycles-which is called a round of  iteration-to obtain the polynomials σ(k+1,x), ΔH(k+1, x) and  ΔL(k+1, x) from σ(k, x), ΔH(k, x) and ΔL(k, x) respectively.  Thus, parameter δ, L and γ are needed to be kept unchanged  during a round of iteration, and be updated after every round  of iteration is finished. The modified algorithm is described  by the following pseudo-code:  Algorithm : TiBM-1  Step1. Initialization  L(0) = 0,  γ(0) = 1,  δ(0) = s0,  

### PDF 第 2 页

if δ(k) ≠ 0 and L(k) ≥ 0 then  

### PDF 第 2 页

if δ(k) ≠ 0 and L(k) ≥ 0 then  

### PDF 第 2 页

The architecture of processor PΔH (hereinafter the PΔH)  for computing ΔH(x) is illustrated in Fig.1. Processors PΔL  and Pσ used to calculate ΔL(x) and σ(x) respectively have the  similar form of computational structure. By left-shift  operation, one coefficient of ΔH(k+1, x) can be obtained in a  clock cycle. In this way, all coefficients are updated after t+1  left shifts. Meanwhile j varies from t to 0. According to (4),  computing ΔHj−1(k+1) requires ΔHj(k), which is rightly  ΔL0(k) and only generated in PΔL. Notice also that ΔL0(k) is  stored in latch ΔL0 when j=0. Thus a 2:1 multiplexer before  latch ΔHt is required, which selects ΔL0 when j=0, and ΔHt−1  otherwise. For the same reason, the latch ΔLt and Bt should  be both set to zero when j=0. The corresponding architecture  is presented in Fig.2, where the control unit is shaded.  

### PDF 第 3 页

Most of the algorithms available nowadays pay little  attention to the loading process of syndrome from SC block  to KES block, which in fact considerably contribute to the  overall hardware complexity and decoding latency. A  common method for this process is serial loading. With a  2t:1 finite field multiplexer, syndromes are loaded one by  one. That means that the SC block can not process next code  block as soon as the calculation for previous one is finished.  This disadvantage not only brings down throughput, but also  rules out the possibility of continuous decoding. An  alternative solution is parallel loading. As shown in Fig.3, 4t  multiplexers are inserted before latches in order to load new  syndromes when LOAD signal goes true, and solve key  equation otherwise. In this way, the loading process can be  finished in one clock cycle, while the extra 4t finite field  multiplexers are required in comparison with serial loading.  

### PDF 第 3 页

The TiBM-2 algorithm introduced below can remove the  multiplexers that are shaded in Fig.3, and hence cut the  number of multiplexers from 4t to 2t. More interestingly, the  elimination of these multiplexers before latches enables the  FPGA chips to implement the shift registers with LUT (look- up-table), instead of flip-flops. Therefore, the hardware  complexity can be further decreased.  

### PDF 第 3 页

Since the content of latch ΔHj is identical to that of θHj  after syndromes are loaded, it is possible to load syndromes  into latches ΔHj (0≤ i ≤ t) in parallel and then copy them into  latches θHj (0≤ i ≤ t) serially. By doing that, the multiplexers  before latches θHj can be removed. For the same reason, the  multiplexers before latches θLj can also be eliminated. In  more details, if the initial conditions of TiBM-1 are replaced  as δ(0)=0 and SEL signal is forced to be 1 during the first  t+1 clock cycles, the iterative equation in the first round of  iteration can be simply expressed as  

### PDF 第 3 页

As illustrated in Fig.4, an extra OR gate is required to  assert SEL signal during the first t+1 clock cycles. Obviously,  the critical path delay remains the same as that of TiBM-1,  while the latency of KES block in TiBM-2 is increased to  (2t+1)*(t+1)=2t2+3t+1.  

### PDF 第 3 页

Traditionally, standard RS decoding algorithms are also  used to decode the shortened codes (N', K') \[6\]. The major  drawback of this method that CSEE block has to check the  symbols beginning with symbol RN−1 leads to an undue  latency, because only the symbols RN ’−1 to R0 are needed to  be tested for shortened code. What’s more, the fact that the  CSEE latency N is greater than code length N' makes the  continuous decoding impossible. In order to overcome the  drawback mentioned above, a new method is proposed by  Shin-Lin \[7\]. Its basic idea is to modify the polynomials σ(x)  and Δ(x) as in (6) before passed into CSEE block, and thus  allows the searching to begin with symbol RN ’−1.  

### PDF 第 3 页

It is indicated in (6) that additional 2t multipliers are  required, which is too resource-consuming. Now, we  propose a modified method which can dispense with these  multipliers by merging the computation of σ'(x) and Δ'(x)  into the KES block. This is entirely possible because of the  common characteristic that (6) shares with (4) and the  mathematic relation among the constant factors-the power of  α. The equations in (5) can be re-expressed as follows:  

### PDF 第 4 页

If the operations Aj−1←Aj·αn'−1 and Cj−1←Cj·α1−n' with  initial conditions At = α−t (n'−1) and Ct = α−(2t+1) (n'−1) proceed  recursively till j=0, then Aj and Cj can be obtained in turn.  The associated circuit, named as constant factor generator  (CAG), is shown in Fig.5 with shaded area.   

### PDF 第 4 页

Now, we consider how to fit (5) into the form of iterative  equation in KES block. Recalling the equations in (4) and the  result of TiBM-2, if forcing δ in (2) and (4) to be zero and  substitute γ for Aj and Cj respectively when k=2t+2, we can  get  

### PDF 第 4 页

which are rightly  σj' and  Δj' described in (7). Thus, TiBM-3  algorithm for decoding shortened code should have two parts.  The first one is exactly TiBM-2 whose function is to  calculate σ(x) and Δ(x). The second part uses the result of the  first part as initial conditions to perform iterative  computation as presented in (7). The pseudo-code of TiBM-3  is provided as follows:  Algorithm : TiBM-3  Step1. Initialization  L(0) = 0,  γ(0) = 1,  δ(0) = 0,  B0 (0) = σ0 (0) = 1,  Bj (0) = σj (0) = 0,  (j=0, 1, … , t)  

### PDF 第 4 页

if k = 0 or (δ(k) ≠ 0 and L(k) ≥ 0) then  

### PDF 第 4 页

end if  if δ(k) ≠ 0 and L(k) ≥ 0 then  

### PDF 第 4 页

With respect to the implementation, we need only make a  minor modification to the control unit of TiBM-2. As shown  in Fig.5, two multiplexers are inserted to select Aj and Cj  when k=2t+1, and select γ otherwise. Additionally, CAG  block operates only when k=2t+1, which ensures that Aj and  Cj are generated in phase with σj and ΔHj shifted out. In this  way, it would take extra t+1 clock cycles for KES block to  compute σ'(x) and Δ'(x) from σ(x) and Δ(x). In sharp contrast  with Shin-Lin’s scheme, our solution requires only 2  multipliers. What’s more, the cost for gaining this hardware  benefit is slight. Firstly, the maximum clock frequency  remains unchanged, because the critical path does not pass  through the multiplexers inserted. Secondly, the increase in  latency would not impact on throughout or continuous  decoding if the KES delay 2t2+4t+2 is less than N'.  

### PDF 第 4 页

The proposed architectures (TiBM-1, TiBM-2 and  TiBM-3) have been coded in VHDL and verified with  XilinxTM ISE. All the designs have been emulated on the  Virtex4-xc4vsx35 device (a XilinxTM FPGA device) based  emulation board at 50MHz. When our algorithms are applied  to DVB1 standard, the critical path delay is 3.02 ns, and only  5 percent of the chip area is occupied on Virtex-4 device, as  reported by the synthesis tool.  

### PDF 第 5 页

Table I summarizes the performance characteristics of  proposed architectures and compares them with conventional  ones. It also demonstrates the trade-off between hardware  consumption and delay in different degrees. Table II shows  the other advantages of our algorithms when applied to  current standards. Compared to the existing algorithms, our  method achieves highest resource utilization efficiency  without causing loss of throughput or critical path delay.  Additionally, it is clearly illustrated in Fig.6 that our method  can dramatically diminish the number of idle clock cycle and  hence increase the resource utilization efficiency. Meanwhile,  the performance on either throughput or continuous decoding  is not degraded.  

### PDF 第 5 页

In conclusion, with three processing elements for solving  Key Equation, TiBM-1 strikes better balance between area  and latency than UiBM or riBM, and hence gains complexity  benefit without degrading performance on overall throughput  or critical path delay. Both TiBM-2 and TiBM-3 further  reduce the hardware complexity at the expense of the  increase in latency of KES block. The former algorithm can  save 2t finite field multiplexers, through merging part of  syndrome-loading process into KES block. In the latter one,  the sharing of hardware unit between KES and CESS allows  the number of finite field multiplier used for shortened code  to be cut from 2t to 2. Thus, our algorithms are highly  recommended as long as the KES latency is less than code  length N, since they achieve better area-delay balance in that  case, in comparison with the conventional algorithms.  

### PDF 第 5 页

decoders”, IEEE J.Solid-State Circuits, vol. 34, pp.388-396, Mar  1999  \[4\] Dilip V. Sarwate and Naresh R. Shanbhag, “High-Speed  

### PDF 第 5 页

shortened (48, 38) Reed Solomon forward error correcting code”,  Proceedings IEEE INMlC, 2003  \[7\] Shin-Lin Shieh, Shuenn-Gi Lee and Wern-Ho Sheen, “A low-latency  

### PDF 第 5 页

decoder for punctured-shortened Reed-Solomon-codes”, IEEE 16th  International Symposium on Personal, Indoor and Mobile Radio  Communications, 2005  

