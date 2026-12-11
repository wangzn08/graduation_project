# A single chip VLSI Reed-Solomon decoder

[PDF](../../../references/RS/R082-0.pdf) · SHA-256 e3d69ad470c596e3c2e6c52771ac4a00aa7c9f45eb3337561910ec20d43cf984

共 2 个表格区域、3 行、6 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R082-P003-F01 · PDF 第 3 页 · Table 1

Table 1. The  Comparison  of  the  Number  of  Cells

[原表](R082-P003-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | A POLYNOMIAL EVALUATION PIPELINE Polynomials need to be evaluated not only in Chien search process, but also when the errata magnitudes are computed. In RS decoding, one needs to evaluate the polynomial, |
| --- | --- | --- |
| R082-P003-F01-R001 | 5. | 3 |

## R082-P004-F01 · PDF 第 4 页 · Table 2

Table 2. Estimates  of  Transistor  Counts  for  VLSI

[原表](R082-P004-F01.png) · 提取方式 pdf_text

| 行号 | (255,223) Functional Transistor Block Counts Transform ' a generation 2X Polynomial | Reed-Solomon | Decoder Estimated 500 |
| --- | --- | --- | --- |
| R082-P004-F01-R001 | Expansion/Multiplication | 2 | x 9,800 |
| R082-P004-F01-R002 | 3X Polynomial Evaluations | 3 | x 2,500 |

## 正文指标与公式原文

### PDF 第 1 页

oped  with a new architecture  which  maintains  a  real-time  throughput  rate  with  less  transis-  tors.  Such  improvements  results  in  both an  enhanced  capability  and  significant  reduction  in  silicon  area,  thereby  making  it possible  to  build  a  pipeline  (255,223)  RS decoder on a  single  VLSI  chip.  

### PDF 第 1 页

Recently  Brent  and  Kung  \[l\] suggested a systolic  array  architecture  to  compute  the  greatest  common  divisor  (gcd)  of  two  polynomials.  By  the  use  of  this  idea a  VLSI  design  of a pipeline  Reed-Solomon  decoder  was  developed \[2\].  The syndrome  computa-  tion  of  this  decoder  for  a  4-bit  (15,9)  RS  code  was  implemented  successfully  on a  chip \[31.  In the  design of the  chip  for  the  above-mentioned  decoder,  three  major  problems  arose: (1) It  required N identical  cells  to  implement  the  inverse  transform  for  an ( N , I )  RS Code  in  the  architecture  suggested  in \[ 2 \] .  As a  consequence  for a long code  such  as  the  (255,223) RS code.,  the  inverse  transform  circuit  would  need  255  cells  and  be  quite  large.  (2) The basic  cell of the  systolic  array  needed to perform a modified  form  of  Euclid's  algorithm  occupied  considerable  silicon  area.  Since  the  decoding  algorithm  in  \[2\] required  (N-I)  of such  cells, the  entire  systolic  array  needed  much  more  silicon  area  than  desired. ( 3 )  Erasure  corrections  became  necessary  and  were  not  included  in the  original  design.  

### PDF 第 1 页

To reduce  the  large  circuit  area  required  by  the  inverse  transform  operation  it  was  decided  to  mod-  ify  the  original  transform  decoding  algorithm.  Also  if  one  considers  the  need  for  erasure  correc-  tion,  it  was  found  that  the  decoding  algorithm  given  in \[ 4 \]  could  accommodate  both  requirements.  In addition,  the  throughput  rate  of a systolic  

### PDF 第 1 页

In this  paper, an improved  VLSI  architecture  over  that  in \[ 2 \]  is  developed  utilizing  the  above  obser-  vations. A systolic  array  is  also  designed  for  the  needed  polynomial  expansion  used  in  the  erasure  polynomial  computation. These new modifications  result in  both and  enhanced  capability  and  a sig-  nificant  reduction  in  silicon  area  without  any  loss  in the  pipeline  throughput  rate.  

### PDF 第 1 页

Let N = Zrn - 1  be  the  length  of  the  (N,  I) RS  code over GF(2m) with  design  distance  d.  Suppose  that t errors  and s erasures  occur,  and  s + 2t  < d - 1.  The  decoding  procedure  in  141 is sum-  marized as follows:  

### PDF 第 1 页

Step 3) Multiply S(Z) and A(Z) to  obtain  the  Forney  syndrome  polynomial  

### PDF 第 1 页

Step 4 )  Compute  the  errata  evaluator  polynomial  A(Z) and  the  error  locator  polynomial  X(z> from  

### PDF 第 2 页

Step 5) Multiply A(Z) and X(Z) to  get  the  errata  locator  polynomial  

### PDF 第 2 页

It is  reasonable  to  assume  that  the  erasure  location  information  is  derived  from  outside  the  decoder, possibly  from a convolutional  decoder.  Let it  arrive  serially  in  the  form  of  1 ' s  and  0 ' s .   A simple  circuit, of the  form  shown  in  Fig.  2a, first  converts  this  erasure  data  into  a  sequence  of akls and O ' s ,  where ak,A.  

### PDF 第 2 页

Fig.  1. VLSI Architecture  of a  Pipeline  Reed-Solomon  Decoder  for  Both  Errors  and  Erasures  Correction.  

### PDF 第 2 页

polynomial  shifts,  field  multiplications  and  additions. Thus the  polynomial  expansion  in  ( 6 )   can be  implemented  by  the  systolic  array  shown  in  Fig.  2b. The input  data stream,  which  contains  

### PDF 第 3 页

Note that  such  circuit  can  be used  to  multiply  the  erasure  polynomial  by  other  polynomials.  For  example,  the  Forney  syndrome  polynomial  T(Z) =  S(Z)A(Z)  can  be  obtained  by  letting  Qo(Z> = S(Z).  Similarly,  the  errata  locator  polynomial  P(2) =  i(Z)A(Z)  can  be  computed  by  letting  Qo(2) = X(Z>.  Therefore  in  the  RS  decoder  design,  two  of the  polymonial expansion/multiplication circuits,  as  shown in Figure 1, are  needed  to  expand  the  erasure  locator  polynomial  and  to  simultaneously  multiply  by  another  polynomial,  either  S(Z) or X ( Z > .   

### PDF 第 3 页

In the  modified  Euclidean  algorithm  only  one  syndrome  polynomial  is  computed  in  the  time  inter-  val  of  one  code  word.  As a  consequence,  for  the  original  architecture  in  \[2\]  a pipeline RS decoder  is  not as efficient  as  it  might  be. A substantial  portion  of  the  systolic  array  is  always  idling.  This fact makes  possible  a  more  efficient  design  with  fewer  cells  and  no loss  in  the  throughput  rate.  

### PDF 第 3 页

The primary  difference  in  the  new  cell  structure  from  the  architecture  developed  previously  \[ Z \]  are-  presented  in  the  following.  Since  division  is  avoided  in  the  modified  form  of  Euclid's  algorithm,  a scale  factor  appears  at  the  output.  Although  such a scale  factor,  call  it  K, is  irrelevant  to  the  problem  of  finding  roots  of  the  error  locator  polynomial h(Z),  it  must  be  removed  from  the  errata  evaluator  polynomial A(Z).  In order  to  effectively  utilize  the  processor  cell  given  in  \[2\],  the  factor K which  appears  at  the  output  of  each  cell  is  calculated  independently  of  the  cell  computation. This is  accomplished  by  using a  multiplier,  operating  recursively,  to  accumulate  the  product of all  the  nonzero  leading  coefficients  of  the  divisor  polynomials. Then an inverse  com-  putation  circuit  and  a  multiplier  after  the  demul-  tiplexer  is  used  to  remove  the  unwanted  scalar  K  from KA(2).  This  computational  process  is  illustrated  in  Fig.  3.  

### PDF 第 3 页

The  architecture  of  the  new  basic  cell  is  given  in  Fig. 4 .  Compared  with  the  previous  systolic  array  design  121,  the  present  scheme  for  multi-  plexing  the  recursive  cell  computations  signifi-  cantly  reduces  the  number  of  cells  and  as  a  consequence  the  number  of circuits. Table 1 shows  that  the  cell  reduction  is  greater  for  high  rate  codes.  

### PDF 第 4 页

Since  the  new  RS decoder  has  a  pipeline  design,  the  interconnections  are  short  and  simple.  By  determining  the  size  of the  major  building  blocks,  such as  registers,  latches,  multipliers  and  other  basic cells,  estimates  of  the  transistor  counter  of  the  functional  blocks  for  a (255,223)  Reed-  Solomon decoder  are  given  in  Table  2.  It  appears  feasible  to  integrate  the  entire  (255,233)  RS  decoder  onto  a  single  chip  with  current  technology.  

### PDF 第 4 页

R.  P. Brent  and H. T. Kung, "Systolic  VLSI  arrays  for  polynomial  GCD  computations,"  Dep.  Computer  Science,  Carnegie-Melon  Univ.,  Pittsburgh,  PA,  Rep.,  1982.  

### PDF 第 4 页

H. M. Shao, T.  K. Truong, L. J. Deutsch,  J. H. Yuen and I. S .  Reed, "A  VLSI Design  of  a  Pipeline  Reed-Solomon  Decoder,''  IEEE  Trans.  on Computer, Vol. C-34, No. 5,  May  1985.  

### PDF 第 4 页

I. S .  Reed, T. K. Truong  and R.  L. Miller,  "Decoding  of B. C. H. and R. S. codes  with  errors  and  erasures  using  continued  frac-  tions,"  Electronic  Letters,  August  1979,  Vol.  15, No. 17,  pp.  542-544.  

