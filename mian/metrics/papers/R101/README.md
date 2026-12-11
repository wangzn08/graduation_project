# Implementation of Reed-Solomon Erasure-Correcting Decoder for Hybrid Coding Scheme

[PDF](../../../references/RS/R101-1971.pdf) · SHA-256 5db0f5d3d4c9f9ca4386a19986a5f733cb3eaf469e8987dd22f1883998c89534

共 2 个表格区域、13 行、5 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R101-P002-F01 · PDF 第 2 页 · Table I

TABLE I

[原表](R101-P002-F01.png) · 提取方式 pdf_text

| 行号 | FIELD Operation and Schematic Flip Representation storage addition @ element constant multiplication @ element multi- plication @I m | TABLE I ELEMENT Flops m 0 m m | OPERATIONS Hardware Exclusive OR Gates Gates Shifts 0 m m | ~~~ AND 0 0 0 m | ~ | Register 1 m |
| --- | --- | --- | --- | --- | --- | --- |
| R101-P002-F01-R001 | element inversion@ | 2m | 2m | 0 | 2 m | - 2 |

## R101-P004-F01 · PDF 第 4 页 · Table II

TABLE II

[原表](R101-P004-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R101-P004-F01-R001 | TRANSACTIONS ON COMMUNICATION TECHNOLOGY, AUGUST 1971 |
| R101-P004-F01-R002 | TABLE I1 |
| R101-P004-F01-R003 | COMPLEXITY OF 1)ECODING SEGMENTS |
| R101-P004-F01-R004 | Operations |
| R101-P004-F01-R005 | per Hardware Operations |
| R101-P004-F01-R006 | Proportional Ilecoded per Decoded |
| R101-P004-F01-R007 | to Word Information Bit |
| R101-P004-F01-R008 | Slow : |
| R101-P004-F01-R009 | Determination |
| R101-P004-F01-R010 | of ( Ui ) and |
| R101-P004-F01-R011 | ( U,-Il mT N N/7nKKo |
| R101-P004-F01-R012 | Cornrutation |

## 正文指标与公式原文

### PDF 第 1 页

\[3\]  D.  T.  Hess,  Cycle slipping  in  a  flrst-order  phase-locked loop,”  Rosenblatt, E$  New York: Wiley, 1963.  

### PDF 第 1 页

IEEE  Trans.  Commun.  Technol.,  vol. COM-16, Apr. 1968, pp.  255-260.  \[4\] M. Schwartz, W. R. Bennett, and 8. Stein, Communication Systems  and  Techniques.  New York:’,McGraw-Hill, 1966.  \[5\] D. Yavuz and D. T. Hess.  FM noise and clicks.” IEEE Trans.  Commun. TFFhnol., vol. COM-17. Dec. 1969. p,p. 648-653.  \[SI A. Glazer,  Bound  on  FM threshold  extenslon  when using click  elimination.”  in ConJ.  Rec., 1 9 7 1  Nut. Telemetering  ConJ., pp. 89-93.  

### PDF 第 1 页

Fig 5. Probability  density  and  distribution  functions  of llormalized  ciick amplitudes for rectangular IF and  sinusoidal  modulating  signal.  

### PDF 第 1 页

Since the  modulating signal does not  contain a dc component, the  number of positive and  negative  clicks occurring  is  the same;  hence the use of absolute magnitude and one density curve for  both. Equation (34) is plotted in  Fig. 5 for the rectangular IF,  maximum deviation (Aw, = W S / Z ) ,  and y = 4,9. Also included in  Fig. 5 is the distribution function of a,,, obtained by a graphical  integration of the  density  function.  A comparison of Figs. 4 and 5 shows that click amplitudes are  increased by approximately a factor of 6 for y = 4 and a factor  of 7 for y = 9 when maximum  deviation of the carrier by a sinusoidal  modulating signal  is  employed.  

### PDF 第 2 页

nels where low discard probability is required. It is therefore of  interest  to  detail  the  hardware  required  for  implementation  of  the algebraic section.  The scheme consists of a sequential “inner” code and a Reed-  Solomon (RS) ‘\[outer” code. The information to be communicated  is assumed to exist as blocks of Kom binary digits, Le., as blocks  of (Kom)-bit “symbols.”  A group of K blocks is stored  in K buffer  registers of Kom bits each. After all K K  0 symbols have been  loaded  into the registers, an  RS encoder takes the first symbol of m bits  from  the  front  end of each of the K registers and  obtains a set of  T = N - K “check symbols,” each of which is shifted’into the  tail of an additional (Kom)-bit  register. The original K registers  are  then shifted end  around,  and  the second set of digits is encoded.  This proceeds until the entire set  of K K  o symbols has been suc-  cessfully encoded. (Note  that only the first m bits of the (K0m)-bit  registers need be accessible.)  Each register or “track” is then coded in turn, blocked sequen-  tially, (with each track  coded independently of the others), and  communicated through the discrete memoryless channel.  The decoding process takes place in the  opposite  order.  If a  given track of mKo information bits  cannot be completely decoded  by the sequential  decoder in the allotted  time, that track is de-  clared an erasure. If the  sequential  decoder completes t.he de-  coding of a track, then with  high probability the  decoded bits  are correct. Any number  of erasures up to  a maximum of T in a  block of N t.racks will be successively decoded by  the RS decoder.  

### PDF 第 2 页

where a! is a primitive element of GF(2m) and all operations  are  field operations. The encoding circuit  for the RS coder has been  described by  Peterson \[4, p. 1501.  For  each of the N (Kom)-bit  tracks,  the RS decoder either receives  the  track correctly or it receives a  signal that  the  track was erased.  If the jth track was erased, then  the j t h  symbol from each of K O   RS codewords is  erased.  Considering  a  single RS codeword, let  (xi) denote the sequence of transmitted symbols, and {yi) denote  the sequence of received symbols. The syndrome {Si) for  t,he  received sequence is defined as  

### PDF 第 2 页

where yi = zi if the  ith symbol was not erased, and yi = 0 if the  ith  symbol was erased. Let the  sequence { z i )  denote the  difference  between the  transmitted  and received sequences, i.e., zi 4 zi - yi =  zi + yi. From (1)  

### PDF 第 2 页

where Ui 4  ani is the ith erasure locator and Vi  zni is the ith  erased  value. Since the occurrence of an  erasure is a signaled event.,  the { n i )  and { U;) = { a n i )  are known to the decoder. The {Si)  can be computed by t,he decoder from the received sequence { y i ) .   To complete t,he decoding process, one must find the unknown  {Vi) from the known { Ui} and {Si}, from (3).  ’  

### PDF 第 2 页

Multiplying (3) by uP,i and summing over j, then rearranging the  order of summation  and  noting  from (4) that u , ( U i )  = 0, for i # p ,   we obtain  

### PDF 第 2 页

Multiplying (4) by ( X  + U p )  and equating coefficients of powers  of X in the  result  and (6), we obtain  

### PDF 第 2 页

A ,  6 x U ; U , ~ + ~  and  B ,  4  Si  uiUpi-i. (9) .  

### PDF 第 2 页

From (8) the decoder can compute  each erased symbol  Vi. The  computation can be broken down into the basic field operations  in terms of the known { U i ) ,  the { ui) which are computed from  the  {Vi),’  and  the (Si) which are  computed  from  the received sequence.  Although (8) appears more complicated than (5), its implementa-  t.ion is less difficult, since  only T ui need be computed.  

### PDF 第 2 页

The RS decoding is carried  out by digital  circuitry. Peterson  \[4, pp. 108 and 1151 has described the circuits for  each of the  basic operations: storage, addition, multiplication,  and inversion.  Table I lists the amount  of hardware and the  number of shifts  for each operation.  If the  ith  track  is erased, the  erasure  locator  is  The RS  decoder generates the erasure locators using a shift register which  multiples by CY with each shift. The shift  register is initialized to  

### PDF 第 2 页

CYO and shifted after each track  is decoded. When the ith track  is  being decoded the register  contains ~ 2 - l .  When a track is erased,  the content of this register is stored. When T tracks have been  successfully decoded the erasure locators  are available. Similarly,  

### PDF 第 3 页

the inverse of each  erasure locator is determined by a shift register  which is initialized to a0 and multiples by a-1 with each  shift. The  amount of hardware required to determine the erasure locators is  proportional to mT and  the number of shifts required is N .   We define  

### PDF 第 3 页

Then u(X,I) = u(X,I - 1)(X - Ur), and  by  expanding  these  equations and equating the  coefficients of each power of X ,  we  obtain u,(Z)  = U,-~(Z  - 1) + ~ , ( l  - l)Ul, where up(l) is the  pth coefficient of u(X,2) and ( ~ ~ ( - 1 )   = 0, for p # 0, uo(0) = 1.  Also, U, = u,(T - 1). These  recursive expressions are implemented  as shown in Fig. 1, and compute the  set (ui).  The amount of hardware required for computing the set  (u,)  is proportional to mT. The storage registers  must shift T times,  and  the field multipliers require,m  shifts for  each shift of the storage  registers, i.e., the number of shift,s required is mT.  The circuit  in Fig. 2 computes the  term  

### PDF 第 3 页

t,hen A ,  = A,\[(T - 1)/2\], and the  circuitry must implement  A , ( j )  = A , ( j  - 1) + a P ( j ) u z i ,  where a p ( j )  = a,(j - 1)UP2,  A,(- 1) = 0, and a7,(-1) = U,. Fig. 2 shows t,his implementation.  (Note  t,hat  the a, loop shifts t,wice for each u input.)  The  amount of hardware required for t,he circuit is proportional  to m. There  must be T such circuits in  the decoder to compute the  T Ap-l. The number of shift>s reqnired at the input is T ,  and  the  field multipliers require  m shift,s for each input,.  In addition, the  inverter requires N - 1 shifts. Therefore, the amount of hardware  required to comput,e the (A,-l\] is proportional to mT, and the  number of shifts required is ml' + N - 1.  Note  that  the ( A,-l\] depends only on tJhe {ut) and { U i \] ,  which  in turn depend only on  the 1ocat.ion of the erased tracks.  They  do not depend at all on t.he informat.ion which is decoded correctly  by the sequential decoder. This means that for decoding a block  of N t,racks, which contains K O  RS codewords, these three sequences  which are used in the HS decoder remain the same for the entire  set of K O  11s codewords. Since these three sequences are computed  only once to decode K O  lis codewords, the hardware utilized can  be relat,ively slow. Fig. 3 is a block diagram of this section of the  1:s decoder which will be referred to as the "slow" section. Note  that ( e , )  is the sequence such that e ,  = 1 if the pth track  has  been erased, and is 0 otherwise.  As each track is correctly decoded by the sequential decoder,  t,he mKo information bits from that track are stored.  After all N  tracks  are  either correctly decoded or erased, the RS decoder takes  the first m bits from each track to compute the syndrome for the  first ILS codeword.  Peterson \[4, pp. 108-144 and 156-1583 has described the cir-  cuitry for  computing  the syndrome. The  amount  of hardware  required is proportional to mT and  the number of shifts is N .   

### PDF 第 4 页

TABLE I1  COMPLEXITY OF 1)ECODING SEGMENTS  

### PDF 第 4 页

we see that B, = B,(T - l), BP(  j )  = B , ( j  - 1) + Sib,(j), and  b , ( j )  = bp( j - l)Up-l + uj, with b P ( - l )  = B P ( - l )  = 0. This  calculation is implemented as indicated in Fig. 4. The amount of  hardware required  for  this circuit  is  proportional  to  m. There  must  be T such circuits in  the decoder to  compute  the T B,. The  number of shifts required at the input is T, and the field multi-  pliers require  m shifts for each input. Therefore, the amount of  hardware required to compute the  (B,) is  proportional  to mT,  and  the  number of shifts  required is mT.  Each erased value  V ,  is computed as the product  of an A,-\]  and a B,. The  amount of hardware required for  the T field multi-  

### PDF 第 4 页

pliers is proportional to mT, and  the number of shifts required  is m.  For each block of N tracks, K O  syndromes must be calculated and  K O  sets of erased  values  determined.  Therefore,  the syndrome  calculator, B; calculator, and multipliers must  operate at relatively  fast speed. The  “fast” section of the RS decoder is  shown in Fig. 5.  In order to represent the complexity or cost of the decoder both  the amount of hardware and the  required hardware speed must  be taken into  account. For our purposes we shall use as a cost  function the product of the amount of hardware required and  the  number of operations  required per information bit.  This complexity  index has been evaluated  by  Savage \[a\], \[3\].  Table I1 summarizes the amount of hardware and number of  operations required  for each step of the decoder. For reasonable  values of KO, the cost of t,hese st’eps  in the slow section is negligible.  Thus, the cost Qn per decoded information bit for t,he RS decoder  is given by  

### PDF 第 4 页

I l l  F. L. Huband and F. Jzlinek, “Channel coding with a sequential  algebraic coding scheme  IEEE  Trans.  Commun.  Technol. (Concise  Papers). vol. COM-19, Feb. 1971, pp. 84-85.  121 J. E. Savage “Complexity of decoders: I-classes  of decoding  rules,” IEEE”  Trans.  Inform.  Theory, vol. IT-15, Nov. 1969, pp.  689-69.5.  ~.  ...  131 __ “Complexity of decoders-part  11: com utational com-  lexity ” National Science Foundation, Grant $SF  GK-3302/1  Rationh Aeronatm and Space Admimstration NASA NGR 401  

