# ARSDES: an automated Reed-Solomon decoder and encoder synthesis system

[PDF](../../../references/RS/R077-0.pdf) · SHA-256 0cd6e1d831ce5498920cd03ba848cd1a8a6c2ce0a59f83bb58dc88121b23e1e3

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

2. Processor-type architecture: Construct. a processor  which lias adcqnat,e arithmetic units and memory  and appropriate soft,ware. Tlie diversit,y of tlie pa-  ranietas is reflected only in tlie software. TYhile  tliis kind of processor is relatively siiiall compared  with a general-purpose LSI, tlie processing speed of  this approach is slow and c m  only deal with loiv  bit,-rate dat>a.  Due tlo t,lie wide use of digital signals in audio aiid video  sgst,eiiis, error correct,ioii is becoiiiiiig more iiiiport,aiit,  in ensuring the reliability of a product,. Especially wit,li  data coiiipressioii schemes, a powerful error correctioii  system is esseiit,ial since int,erpolat,ion t,ecliiiiqiie cannot  be used when d a h  bit,s are lost,.  Aiiioiig the 1-arious kinds of error correct>ioii codes  (ECCs), t,lie Reed-Solomoii (R.S) code is t,lie iiiaxiiiium  dist!aiice separable code and is nridely used in sat,ellit,e  coiiiiiiuiiicat,ioiis, iiiagiietic aiid optical recording, aiid  iiiemory syst,ems. We have ourselves developed t,he ar-  chitecture for ail RS code eiicoder aiid decodeic\[l\].  

### PDF 第 1 页

tlie dat,a processed by each application have different, er-  ror cliaract,eristics, sncli as t,lie probability of error and  burst error statistics. +Accordingly, each application rc-  quires different, error correctioii capability.  The error correction capability dcpeiicls 011 paraine-  ters of the RS code sucli as t,lie iiuiiiber of rcduiidant.  symbols (parit,y), tlie order of Galois field. erasure cor-  rect,ioii aliilit*y> and t,lie length of a code nrorcl. Because  a c h  application lias its o~vii paraiiiet,ers, ail 11s codec  circuit sliould ideally be designed for cacli applicat,ioii.  

### PDF 第 1 页

The circuit should 11c as sinal1 as possible in order to  miiiiiiiize tlie production cost and power consitiiiptioii.  The first solution is therefore difficult to apply to coii-  suiiier products.  At the saiiie time. tlie circuit iiiiist process a large  aiiioiiiit of data witliin a liiiiited time in order to liaii-  dle video and audio signals. The second solution's low  processing speed is a sewi-e liability.  As ASICs becoiiie popiilar. it becomes earier to  produce special-purpose LSIs and tlie third solutioii  seems iiiost attractive since it satisfies botli size aiid  processing-speed requireinetits.  We have developed an automatcd syutlie4s 43-steiii.  called XRSDES. for designing RS decoders and eii-  codeis. Paraiiietcrs of the RS code ale iiipiit to tliis  

### PDF 第 2 页

Hardware Internal Representation: Hardware  Internal Representation is tlie core of ARSDES. It  is coiistructed using an object-oriented technique  and is coiiiposed of two parts: a database where  circuit inforiiiatioii is stored aiid access routines  mliicli are used for accessiiig tlie database iiiclud-  iiig a 1-erilog-HDL reader/writer, aid routiiies for  verifying, extracting aiid iiiodifyiiig the circuit iii-  formation. Verification routiiies check tlie following  it eiiis:  

### PDF 第 2 页

0 While a functional description is technolog!--  iiidepeiidciit, it, can be t,raiislat,ed to a  t,ecliiiolog~--clepeiideiit~  gate-level iiiipleiiienta-  tioii wit,li logic syiit liesis tecliiiology.  

### PDF 第 2 页

ARSDES, written in C++ language, coiisists of four  part,s: Hardware Iiiteriial Represeiitat.ion. Module Syn-  t,liesis Routines, Design Parameter hlaiiager. and Xuto-  iiiated Syiit,liesis Iiit,erface. Tlie followiiig are detailed  descriptioiis of t,liese part,s aiitl t,he systeiii input. aiid  output. Fig.1 shows t>lie block diagram of the sj-st,eiii.  

### PDF 第 2 页

System input and output: The input of XRSDES is  tlie specifications of tlie RS codec circuit. which  Figure 1: ARSDES block diagraiii  

### PDF 第 3 页

expres4oiis. and assigiiiiieiits as well as structural  components siicli as modiile instantiations and their  connections. Modde Synthesis Routines are writ-  ten in C++ language, so that it is possilde to write  iterative and coiiditioiial iiistaiitiatioiis nrliicli are  essential for descril>ing a parameterized circuit.  

### PDF 第 3 页

Automated Synthesis Interface: It is possible to  describe hlodule Synthesis Routines directly iisiiig  tlie access routines of the Hardware Iiiteriial Rep-  resentation - but the writteii routines ~ ~ ~ o i i l d   be  complicated. difficult to read, and it n~oullcl lie liarcl  to recognize the correspondence between a written  routiiie and ail outputted HDL description. Tlie  Antomated Synthesis Interface specializes in tlie ac-  cess routine of Hardware Iiiteriial Rcprescntatioii in  order tliat hlodule Synthesis Routines caii be writ-  tcii without difficulty. The interface makes it 110s-  sible to descrilx tlie Module Sg-iitliesis Routine in  soiiietliiiig like verilog-HDL.  

### PDF 第 3 页

Before tlesigiiiiig XRSDES, we developed several verilog-  HDL descriptions of RS decoder and encoder. These  circuits were designed niaiiually to verify iiewly devel-  oped liardware arcliit ect lire in our laboratory. We call  these descriptions hrirrluinre rt'so urces. They are used to  design -4RSDES.  

### PDF 第 3 页

2. Next. we rewrote the generated templates to pa-  rameterized hlorlule Syntliesis Routines. In other  words, tlie templates werc iiiodified so as tliat they  can receive design parameters and generate the cir-  cuit according to tlie received parameters. (We call  the geiierated routines templates because they iiiust  be iiiodified manually at tliis stage.)  

### PDF 第 4 页

After iiiput,tiiig several parameters t,o XRSDES. we ob-  tained seiTeral types of RS code decoder froiii ARSDES.  Tliese circuits were iiiapped to an ASIC tecliiiology li-  brary (Soiiy ax40ga50) with logic synthesis. Tliese cx-  perimeiital results are plot,ted iii Fig.5. 111 this figure.  tlie dot,s on tlie line "Erasure" iiidicate decoders vliicli  can perform botli error correctioii and erasure correc-  t,ioii, while tlie dots on t,lie liiie "Errors Only" indicate  decoders which can perforiii error correction only.  In addit,ion to t,liese esperiiiients, XRSDES lias lieeii  nsed to synthesize foiirteeii t,ypcs of RS decoder which  are used in digital products.  

### PDF 第 4 页

Figure 5: Area versus nuiiilier of check sgiiibols  

