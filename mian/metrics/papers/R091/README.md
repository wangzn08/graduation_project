# Parallel architecture for high-speed Reed-Solomon codec

[PDF](../../../references/RS/R091-0.pdf) · SHA-256 98252f841904cde26bc8e2f8a92fb30bf39771999261eef395bc3e48b0647cef

共 3 个表格区域、3 行、26 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R091-P004-F01 · PDF 第 4 页 · Table 3

Table 3 sliows t,he estimate of t.he nuiiihrr of

[原表](R091-P004-F01.png) · 提取方式 pdf_text

| 行号 | cocler requires less complex hardware using tl coriveiit.ioiia1 encoders in Table 3 sliows t,he estimate of gaks countA?tl for t,he ('255.251 ) GF(28). Since the processing | t,liaii a setup parallel. t.he nuiiihrr of HS tlecotle1 ol'er delay h'. wiiich is | 列3 |
| --- | --- | --- | --- |
| R091-P004-F01-R001 |  | 47 | 1 |

## R091-P005-F01 · PDF 第 5 页 · Table 2

Table 2: ConiDlexitv of (255.251) RS encoclers

[原表](R091-P005-F01.png) · 提取方式 pdf_text

| 行号 | 列1 | Table 2: I , | 列3 | ConiDlexitv | 列5 | of | 列7 | (255.251) | 列9 | RS | 列11 | 列12 | encoclers | 列14 | 列15 | 列16 | 列17 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R091-P005-F01-R001 |  | Gate Gate cou11 count t, 11 | 646 | 646 | 1 | 1068 | 1,068 I | 1.490 | 1,490 | 1 | 1.912 | 1,912 I | 2.334 | 2,334 | 1 | 2.756 | 2,756 I |

## R091-P005-F02 · PDF 第 5 页 · Table 4

Table 4: Delay lengt,li of (255.251) RS tlecotlcrs

[原表](R091-P005-F02.png) · 提取方式 pdf_text

| 行号 | RS | 列2 | 列3 | encoclers | 列5 | 列6 | 列7 | 列8 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R091-P005-F02-R001 | 1 | 1.912 | 1,912 I | 2.334 | 2,334 | 1 | 2.756 | 2,756 I |

## 正文指标与公式原文

### PDF 第 1 页

abstract Th.is pape7. yreseiit.s U parallel archi-  'e for a h,igh-speed Reed-Solomon (RS) en-  and decoder (codec) M I .  S,iirce the architec-  t w e  allozvs H symbols t o  bc processed i n  parallel,  the codec LSI achiews a datu rate of rriLI-I b/.s?  ,uihere 'in i s  the symbol size frri bits per symbol): L  i s  th.e clock frequency of the circuit, and I1 i s  an  ai-bitrary integer. As an example, 'we investigate  h,ardware com.plezity, delay and critical path length,  for a (955.251) RS code. It is .shouin th,at both, th,e  hard,uiare com.plezit;y und tlre delay for a parallel  circuit is mvch less than that ,with. the parallel op-  eration of H conveiitional circuits. Alth,ougli. the  blein with, th,is parallei! arch,,itecture is that  der 5 critZ(:ul potli. lenqth increases ,uiith H I   fire proposed architecture i s  inme eficieiif th,mi n  ,sctiip ~iisiirg €I coiiveiitioiial circrrits for h,iijh data  rate applications. It is also strgge.sted th.at pa7.(di!eI  RS codecs, wh,ich can keep n p  ,with optical tru1i.s-  on ratcs. i.e.. .several gign Oit.s/.scc. cci~uld bc  inr~)le,rreizted on one LSI chip ,ri.siii,,y crrrreiit CMOS  fcch11,olo,y:y.  1 Introduction  

### PDF 第 1 页

clock frequency of the circuit. and 2''& is the size of  the Galois field on which t,he CO& is const.ruct,ecl.  The new codec archit,ect,ure proposed in t,liis pa-  per allows H symbols to be processed in paral-  lel: where H (:an bc chosen as an arbitxary in-  t,eger theoretically. It, (:an process input. clat,a at  rnLH (bit,s/sec), although its hardware coniplex-  ity is not. proportional to t,he niuniber of parallel  symbols H .  We invest.igate hardware coniplexity.  delay arid critical path length for a (255.251) RS  code(: tlesigned as iiii exaniplc of the proposed ar-  chitectue.  

### PDF 第 1 页

be t,he generat,or polynoinial of the code C. The  number of errors t that. niay be corrected in each  codeword is givcn by t = L(.n - X:)/2J . ( \[J:J is t.he  largest. integer not. greater than .r.)  Encocling is geiierally performed by an ( / I  - X ) -   stage lincar feedback shift. register\[4\].  Figure 1  shows a t,ypical conventional encoder archit.ecture  for K.S codes. This encoder is c:oiist.ruct,ed of ri - k  register cells ancl logic. Each regist,er cell. as il-  lustmt,ecl by D in Fig. 1: is composed of / U  flip-  flops arrangecl in parallel in order to st,oi'e n -   bit dat,a which iepresent.s an clement of GF(2"').  Since this convent.iona1 encoder processes synibols  synchronously wit,h a cloclc signal. the data pro-  cessing rate equals t,he  ck frequency L (qw-  bols/sec): i.e.. .rii.L, (bits/  ). Xn9t,her well known  enc:otler arcliitect,ure, wh  was tlevelopetl for the  LSI impItuneiit.atioii of RS codes. ~jrocesses tIat,a  hit.-scrialIy \[SI. and so its (lata 1)rot  eqiids L (I)it.s/sec).  

### PDF 第 2 页

Tlic parallel approach merges a plural number  of shift opcratioiis using a convent~ional encoder  withiii ii siiigle clock cycle. If H shift operat,ions  are combinecl, H symbols (::in be processed in p;r-  allel tluring each CIOCIC cycle. ancl only \[$) cioc~t  (:ycIes are required t,o conrput,e t,he 1xirit.y syni hols.  (1x1 is tlie siiiallcst. iiitegcr riot less t,Iian x.)  Figure 2 shows a proposed archit,ecture for the  parallel encoder wheii ri - X: is divisible by H .  aiitl  Figure 3 shows t,he t,iiiiiiig chart. of it.s iiiput. ancl  out.put. signals. Generally. a parallel cncodcr is  (:omposed of H feeclback loops which are c:onnect,ecl  with each ot,lier. Each of t,liese loops includcs an  \[+I-stage  or an 19 - Il-st,age shift register.  The t.otal number of regher cells in a parallel en-  coder is I I  - k. which is t,he siiiiit? as t,liat, in a single  c:onvent.ional encoder. H caii he clioseii i ~ s   an ~ r -   bitrary int,eger less ttiaii it.  'The k informatioii symbols arc assunled t,o hc  tlivitled iiit,o thc ZZ subsequences wit,li a serial-t,o-  parallel coiiverter circuit before being input,t,ctl t.o  t,Iie paraIleI encorler. In Figure 2 a i i t ~  3, I Y ( ~ )  =  

### PDF 第 2 页

U - 1. . . . . 1. 0 )  are inpiit,t,ecl siinultaiieously witliiii  thc salnc? ClOC~k cycle.  Thc p~rallel encotler includes H ( I L  - k )  iiiult,ipli-  

### PDF 第 3 页

aiid t,lie est iiii at. et1 code wor ti syi I 1 b ol s are output. t,cd  in paidlel. and t,o achieve a clat,a processing rate of  t,iLN (hits/sec). The proposed decotler is (:ompat,-  ible with well Icnowii tlecotlirig algoritJniis. such as  EwIicl's algoritliiii aiitl the Herlekamp algoritlini.  'I'iie t i  received syiiibols arc tlivitlctl into t,hc H  siilwxlucnccs: including (\[+I + \[*I)  x H - 11  cluniniy symbols. c:orresponcliiig t.o t,he parallel en-  c:otler out.put~.  

### PDF 第 4 页

3. Error lot:at,ion detect,or rxiodulc  In order t,hat, t.he decoder niay out,put. t,he  II symbols in parallel, t,he H locat,ions in  t,he received sequence need to be craniincd  wit,hiii a single cloclc cycle.  This niotliile  is iniplcnient~ed with H submodules, each of  which includes tz - k + 1 feedback loops wit,li  niultApliers. an adder and A zero det,ec:t,or.  Each of the submodules evaluat,es .(.I:) at  

### PDF 第 4 页

in t,lie cases of h = 0.1.. ' . PI - 2 and H - 1.  respectively.  

### PDF 第 4 页

( k n - k - ( b - \]   )//.+k and (1),1 -k-1H+ll  (x"xit,ively  

### PDF 第 4 页

(:I1 ar ac t,eris t,ics of t. 1 ie 1) ar all el enc:o der and deco cler.  

### PDF 第 4 页

(1) Coniplexity  Table I shows the nuniber of coii1poiient.s re-  quired t,o fabricat,e the conventional and the par-  allel cncotlers. whose architect,ure has been s11o~1.n  in Sect,. 2, for an (n,k) RS code over GF(2'").  The nuniber of flip-flops in t,he parallel encoder  is t,he s;anie as that in the convent,ional encoder.  although t,he other part, of tlie parallel encoder re-  quires H times the complexity of t,he correspond-  ing part. in t.he conventional encotler. Therefore.  the t,ot,al coniplexit,y of t,he parallel encocler is less  than H t,iiiies t,liat, of the convent,ioiial eii~otler.  Table 2 shows an est,imat,e of the number of gates  counted for t,he (255,251) R.S  encoder over GF'j28)  hew est,iriiates are niatlc by summing up the iiiiiii-  ber of gates for t,he t,heoret,ical circuit,s. so it is  exgect,ed t,liat, t,he act.ual number of gates 011 a11  practical LSI chip would he larger than in the est,i-  niiit,es. These t,ables inclic:at,e t,hat. each parallel en-  cocler requires less complex hardware t,liaii a setup  using tl coriveiit.ioiia1 encoders in parallel.  Table 3 sliows t,he estimate of t.he nuiiihrr of  

### PDF 第 5 页

I ,   Gate count 11  646  1 1068 I 1.490 1 1.912 I 2.334 1 2.756 I  

### PDF 第 5 页

Gate cou11 t,  Ratio  646  1,068  1,490  1,912  2,334  2,756  1.0  1.65  2.31  2.96  3.61  4.27  

### PDF 第 5 页

for t,he convent.iona1 tlecotler.  The delay length  for the c:onvent.ional clecocles is t i  + h' cloc:k q -   des. w l i e i ~   / I ,  is the tlelay required for romptit-  ing syndromes and n' is t . 1 ~   processing delay re-  qiiirecl for the other niotliiles. On t,he ot.lier hand.  the tlelay length required for t,he parallel tlecoder  is \[X:/H\] + \[(fl - X:)/H\] + 6 clock cycles. where  \[X:/H1+ \[(ri-k)/H1 is the delay required for coni-  put,ing syndronies. Table 4 shows t,lie delay length  requircd by t,he conventional and the parallel cle-  coders for t,he (255J51) R.S cotlc?.  

### PDF 第 5 页

t~erlnincts the niaxin~uin acliievahle c1oc:lt frequeiicy  of t,he circ:uit. Siiice a long pat,li in a feedforward  sec:t,ioii iisually can be clivicled into several shorter  paths hy inserting soiiie flip-flops. the critical pat,li  often exists in a fcctlhaclt loop.  The critical path for t,he enc:otler idso ctxist...; ill  a fwdbaclc loop. 'Hie lerigt,li of t,hc csitical piith i i i   tlie parallel encoder is longer t.hiin tliat iii thc cow  

### PDF 第 6 页

coder architecture for RS cocles. Since t,his st,ruc-  ture allows the processing of H data syrnbols iii  parallel. it, nialtes it. easy t,o increase t,he data rate  t.o any desired value. We have investigat,ed hartl-  ware complexity and ot,her characteristics for a.  (255.251) RS code. It is shown t,hat. the parallel  circuit, requires much less complex hardware and  offers a short,er processing clelay t.hm a set,up using  H conventional circuit,s iii parallel. Even t,hough  t.he critical path of t,he parallel encoder increases  wit,Ii H .  the proposed archit,ecture is iiiore efficient  than a set,up using H convent,ional circuits for high  tlat,a rat,e applications. This archit,ect.ure can be  applied to aiiy cydic cotle. irichtling Binary BCII  

### PDF 第 6 页

Recent, VLSI t,ec:hnology achieves a clock  frciquency of  several tens of mega Hz wit,h  CMOS(Conip1enientary Metal Oxide Serriicontluc-  tor). which is very tlcnse and power efficient.. yet  has ii fairly low maxinium clock frequenc:y. The  arrhit.ect.ure presented iii this paper allows one-  (:hip realizat,ion of an error correct,ion circuit. which  pi'oc:esses tIat,a up t.o t,he giga bit.s/sec range even  with current CMOS technology. FoI exaniple, a i   I1 = 4 parallel encoder and tlecotler for a RS code  over GF('L*) could be fabricat,etl on a single clii1)  wit.11 wrreiit. CI\/IOS t.ec1iliolog-y. If clock frequency  is assuiiled t,o be 5OMHz. wl-iicli is ii fairly i'ciii-  sonnble value for 1-nii1:ron CMOS t.cchnology. the  proc:essing c1at.a rate for t.lw paidle1 circuit woiiltl  

### PDF 第 6 页

transmission rat.es of several giga bibs/sec haw  beeii realized.  Ackriowledgement  This research was supported iii part by the Miiii  of Education under C;raiit,-Aids 07558168 for Scieii  W.esearc1i.  References  \[l\] C;. Fettweis aiid H. Mew." Higli-Speed I'aral-  le1 Viterbi Decoding:  Algoritliiii and VLSI-  Arch i tcc t,u I.(,:" 1 EEE (:hi 11 i n  11 i I .  M ag az ii i e. p p, 40-  

### PDF 第 6 页

\[4\] S. Liii and D. J .  Costello, .Jr.; Error Coiit,rol Cod-  ing: Fuiidariieiitals aiid Applicatioiis: pp. 85 183,  Prentice-Hall, New Jersey, 1989.  \[5\] E. Ti. Herlekanip," Bit-Serial R.eed-Soloiiion Eli-  coders." IEEE Tratis. oii liifortitatioii Theory. Vol.  

### PDF 第 6 页

\[6\] I<. Twaiiiura, H. liiiai aiicl Y .  Dohi."A (:'onst,ruc-  tion biet.liod for Reed-Soloiiio~i (-.'oclec Suitable for  VLSI Design," Trans. IEIC'E. Vol. .J7l-A. No. 3.  pp. 751-759. March 1!)88.  \['i\] H. M. Sliao and I. S. R.eed>"Oli tlic VLSI Desigti of  a Pipclitic* Reed-Soloilloti Decoder Using Systolic  Arr~ys," IEEE Trails. on Coiilput,ers: Vol. 37. No.  

### PDF 第 6 页

\[8\] N. Deniassieux: F. Jutand and M. Muller. " A   1 0MHz (255:223) R.eed-Soloilion Decoder." IEEE  1988 ('.!ust.oiii liitegratccl Circuit,s (loiifereiic.e.  

