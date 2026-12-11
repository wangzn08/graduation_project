# SEU hardened memory cells for a CCSDS Reed-Solomon encoder

[PDF](../../../references/RS/R111-1991.pdf) · SHA-256 8a1586e21f62bd664907cb3bd9b84afbe05e4d8ee7eca5b002d87e2846e312ce

共 3 个表格区域、37 行、28 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R111-P002-F01 · PDF 第 2 页 · Table 1

Table 1: RAM cell device sizes.

[原表](R111-P002-F01.png) · 提取方式 pdf_text

| 行号 | 1472 Transistor | I Wn | I L, I Transistor | I Wp I | Lp |
| --- | --- | --- | --- | --- | --- |
| R111-P002-F01-R001 | M1 | I 6.4 I | 1.0 I M11 | I 6.4 I | 1.0 |
| R111-P002-F01-R002 | Mi | 2.4 | 2.0 M12 | 6.9 | 1.0 |
| R111-P002-F01-R003 | M3 | 6.9 | 1.0 M13 | 2.4 | 1.0 |
| R111-P002-F01-R004 | M4 | 2.4 | 2.0 M14 | 6.9 | 1.0 |
| R111-P002-F01-R005 | hi5 | 6.9 | 1.0 M15 | 2.4 | 1.0 |
| R111-P002-F01-R006 | M6 | 6.4 | 1.0 M16 | 6.4 | 1.0 |

## R111-P003-F01 · PDF 第 3 页 · Table 1

Table 1 and under worst case current conditions (Vdd isolates the portion from potentially high

[原表](R111-P003-F01.png) · 提取方式 pdf_text

| 行号 | 原始符号或文字行 |
| --- | --- |
| R111-P003-F01-R001 | Figure 6: SEU hardened Flip Flop section. |
| R111-P003-F01-R002 | of fully static CMOS RAM cells, but provide the same |
| R111-P003-F01-R003 | noise margin as dynamic RAM designs. A more serious |
| R111-P003-F01-R004 | consequence of the degraded levels is static power. The lines, or where access times are long enough to allow sense |
| R111-P003-F01-R005 | weak devices are not driven to cut off by the degraded amplifiers to be eliminated. |
| R111-P003-F01-R006 | levels and a ratioed situation exists resulting in static cur- |
| R111-P003-F01-R007 | III. Flip Flop Design |
| R111-P003-F01-R008 | rent between VDD and VSS. Recovery time of the RAM |
| R111-P003-F01-R009 | cell is dependent on the size of the weak feedback transis- |
| R111-P003-F01-R010 | The memory cells required by the control circuitry of |
| R111-P003-F01-R011 | tors, therefore a design tradeoff between the static current the CCSDS Reed Solomon encoder \[20\] are D flip flops. |
| R111-P003-F01-R012 | drawn by the cell and the recovery time from an SEU can A flip flop contains master and slave section. Each |
| R111-P003-F01-R013 | a a |
| R111-P003-F01-R014 | be made. The faster the desired recovery time, the greater flip flop section is basically RAM cell. Figure shows |
| R111-P003-F01-R015 | a 6 |
| R111-P003-F01-R016 | the static current drawn by the cell will be. |
| R111-P003-F01-R017 | the schematic for a flip flop section. The RAM cell out- |
| R111-P003-F01-R018 | This cell was designed for a fast recovery time since the puts have been buffered using MS/M18 and M7/M17. The |
| R111-P003-F01-R019 | system clock was to be 40MHz. With the sizes shown in buffers allow Q and QN to have rail to rail operation and |
| R111-P003-F01-R020 | Table 1 and under worst case current conditions (Vdd = isolates the memory portion from potentially high capaci- |
| R111-P003-F01-R021 | 5.5V, Tj = -55OC and 3a parameters), the RAM cell tive loads. |
| R111-P003-F01-R022 | draws about 50pA of current. This limits the number of Circuitry added for SEU immunity doubles the number |
| R111-P003-F01-R023 | cells of this design that can be used on a chip using normal of transistors required by a memory cell and was therefore |
| R111-P003-F01-R024 | CMOS processing to a few hundred. Power can be reduced only applied to the control circuitry for the RS16 encoder. |
| R111-P003-F01-R025 | by increasing the length of transistors M2, M4, M13 and An upset of the data path would result in the loss of only |
| R111-P003-F01-R026 | M15 at the cost of increased recovery time. one block of data. The upset of a control node could po- |
| R111-P003-F01-R027 | The RAM cell is capable of driving the data lines, D and tentially result in the need to completely reinitialize the |
| R111-P003-F01-R028 | DN, to the rails. This is a useful feature in applications system, therefore the increase in transistor count was jus- |
| R111-P003-F01-R029 | requiring a small memory, with light loading on the data tified for the controller. Limiting the use of the flip flop |

## R111-P004-F01 · PDF 第 4 页 · Table 3

Table 3: Flip Flop cell device sizes.

[原表](R111-P004-F01.png) · 提取方式 pdf_text

| 行号 | tional devices would not device sizes for this additional | be necessary. logic. | Table 3 lists the |
| --- | --- | --- | --- |
| R111-P004-F01-R001 | An SEU upset of N11 | or N12 results in | a 0 -+ 1 tran- |
| R111-P004-F01-R002 | an SEU of N1 or N2 results | in a 1 + 0 | transient condition. |

## 正文指标与公式原文

### PDF 第 1 页

Sterling Whitaker, John Canaris and Kathy Liu  NASA Space Engineering Research Center for VLSI System Design  University of Idaho, Moscow, Idaho 83843  

### PDF 第 1 页

This paper1 reports a design technique to harden CMOS  memory circuits against Single Event Upset (SEU) in the  space environment. The design technique provides a re-  covery mechanism which is independent of the shape of  the upsetting event. A RAM cell and Flip Flop design are  presented to demonstrate the method. The Flip Flop was  used in the control circuitry for a Reed Solomon encoder  designed for the Space Station and Explorer platforms.  

### PDF 第 1 页

In the environment of outer space, electronic circuitry is  exposed to a flux of ionized particles. If the energy level of  a charged particle is high enough and that particle passes  through the diffusion region of a susceptible node then the  contents of a MOS memory cell can be changed \[I\]. This  is a Single Event Upset (SEU) of the integrated circuit  containing the memory cell. The consequences of the SEU  depend on the system function of the memory cell. Single  Event Upsets in electronic circuitry are major obstacles for  reliable space based computational systems \[2\]-\[18\].  This paper reports a circuit design technique for SEU  immune memory cells which is independent of process-  ing and which is without serious performance degradation.  Standard CMOS processing is used with no new masks or  processing steps required. The hardening is accomplished  through the logic configuration of the new memory cell  and by ratioing the strengths of transistors within the cell.  This circuit/logic design hardening approach is different  from resistive hardening, the most common means of pro-  viding SEU tolerant circuits \[8,14,15,16\]. With the tech-  niques presented here, loading on the clock signal is re-  duced when compared with other similar techniques \[18\].  In addition, transient faults, caused by an SEU, will not  propagate from the new flip flop. These methods have been  applied to the design of flip flops in the control circuitry of  a high performance NASA CCSDS \[19\] Reed Solomon en-  coder \[20\] that is scheduled for use in the XTE and EUVE  Explorer missions as well as in the Space Station. The en-  coder was designed in a double metal lpm N-Well CMOS  process, but the techniques are more broadly applicable.  

### PDF 第 1 页

The functionality, design and performance of the SEU  immune RAM cell is described in Section 11. The design  is extended to a D-type flip flop in Section 111. Section IV  compares the new memory cell with the cell described in  \[18\]. Advantages of each are listed as well as a performance  comparison. The system error rate reduction is addressed  in Section V and Section VI summarizes the results.  

### PDF 第 1 页

There are three fundamental concepts that can be used  to design SEU immune circuitry. First, information must  be stored in two different places. This provides a redun-  dancy and maintains a source of uncorrupted data after an  SEU. Second, feedback from the noncorrupted location of  stored data must cause the lost data to recover after a par-  ticle strike. Finally, current induced by a particle hit flows  from the n-type diffusion to the p-type diffusion. If a sin-  gle type of transistor is used to create a memory cell then  p-transistors storing a 1 cannot be upset and n-transistors  storing a 0 cannot be upset. These observations lead to  the design of the RAM cell as shown in Figure 1. The fun-  damental design concepts can also be applied to the design  of critical portions of any logic circuit.  The RAM cell consists of two storage structures. The  

### PDF 第 2 页

top half is constructed from p-channel devices while the  bottom half consists solely of n-channel devices. Transis-  tors M2 and M4 are sized to be weak compared to M3 and  M5 while M13 and M15 are sized to be weak compared  to Mi2 and M14. The other transistors are sized using  the nortnal design considerations for a RAM cell to allow  the cell to be written and read to meet the performance  required.  Nodes N1 and N2 can store 0’s that cannot be upset  whde N11 and N12 can store 1’s that cannot be upset.  If N11 is storing a 0 and is hit driving the node to a 1,  M14 turns off but node N12 remains at a 1. M2 turns on  but is weak and cannot over drive N1 keeping M13 on and  restoring NI1 to a 0. If N1 is storing a 1 and is hit driving  the node to a 0, M5 turns off leaving node N2 at a 0. M13  turns on but is weak and cannot over drive N11 keeping  M2 on and restoring N1 to a 1.  

### PDF 第 2 页

The memory cell was designed for the desired write time,  read time and recovery time resulting in the device sizes  shown in Table 1. The layout was drawn and is shown  in Figure 2. The cell is 21pm by 31pm or 54.3pm2 per  transistor. The density for an unhardened static RAM  cell in this process is 40.4pm2 per transistor. The higher  complexity of the interconnect for the feedback between  sections and the increased number of metal/diffusion and  metal/poly contacts resulted in the increased area per de-  vice over the unhardened static RAM cell.  After layout was complete, parasitics were extracted and  SPICE simulations run to verify functionality and perfor-  mance. The write time, which was measured from the  midpoint of a 2ns transition on the input to the midpoint  of the transition on the internal node, was less than 0.5ns.  For the read time simulation, the data lines were loaded  with 1pF and precharged to Vdd. The clock was transi-  tioned in 2ns and the read time was measured from the  midpoint of the clock transition to the point in time when  a 0.5V differential existed between the data lines. The read  time under these conditions was less than 1.5ns. The sim-  ulations were performed under worst case speed conditions  (Vdd = 4.3V, Tj = 14OOC and 3a parameters).  SPICE simulations were also performed depositing 5pC  on N11 and removing 5pC from node N1 verifying the cell  recovery. Figure 3 shows the response of N11 during the  recovery from a particle strike. Figure 4 shows the response  of N1 during the recovery from an SEU. Both simulations  show a recovery time of only a few nanoseconds.  

### PDF 第 3 页

The SEU immunity of the cell design is independent of  processing and parameters. The logical feedback and ra-  tioing of transistor strengths provides the recovery mech-  anism. Unlike resistive hardening, this logic/circuit de-  sign approach makes the recovery independent of the wave-  shape of the current pulse which upsets the node. Figure  5 shows the recovery of N1 from an upset that clamps N 1   to VSS for a period of time which is long compared to the  set up time of the memory cell. This demonstrates that  recovery is only a function of being in an upset state and  not a function of how the circuit has been brought to the  upset state.  The zero level of N11 is degraded because of the PMOS  device threshold voltage and body effect on the threshold  voltage. At N1, the one level is similarly degraded in the  n-MOS section. These internal voltage levels reduce the  available noise margin to about 60% of the noise margin  of fully static CMOS RAM cells, but provide the same  noise margin as dynamic RAM designs. A more serious  consequence of the degraded levels is static power. The  weak devices are not driven to cut off by the degraded  levels and a ratioed situation exists resulting in static cur-  rent between VDD and VSS. Recovery time of the RAM  cell is dependent on the size of the weak feedback transis-  tors, therefore a design tradeoff between the static current  drawn by the cell and the recovery time from an SEU can  be made. The faster the desired recovery time, the greater  the static current drawn by the cell will be.  This cell was designed for a fast recovery time since the  system clock was to be 40MHz. With the sizes shown in  Table 1 and under worst case current conditions (Vdd =  5.5V, Tj = -55OC and 3a parameters), the RAM cell  draws about 50pA of current. This limits the number of  cells of this design that can be used on a chip using normal  CMOS processing to a few hundred. Power can be reduced  by increasing the length of transistors M2, M4, M13 and  M15 at the cost of increased recovery time.  The RAM cell is capable of driving the data lines, D and  DN, to the rails. This is a useful feature in applications  requiring a small memory, with light loading on the data  

### PDF 第 3 页

The memory cells required by the control circuitry of  the CCSDS Reed Solomon encoder \[20\] are D flip flops.  A flip flop contains a master and a slave section. Each  flip flop section is basically a RAM cell. Figure 6 shows  the schematic for a flip flop section. The RAM cell out-  puts have been buffered using MS/M18 and M7/M17. The  buffers allow Q and QN to have rail to rail operation and  isolates the memory portion from potentially high capaci-  tive loads.  Circuitry added for SEU immunity doubles the number  of transistors required by a memory cell and was therefore  only applied to the control circuitry for the RS16 encoder.  An upset of the data path would result in the loss of only  one block of data. The upset of a control node could po-  tentially result in the need to completely reinitialize the  system, therefore the increase in transistor count was jus-  tified for the controller. Limiting the use of the flip flop  

### PDF 第 4 页

also allowed the flip flop to be designed for a fast recovery  time. Since relatively few flip flops were needed, the total  static power required is small.  On the RS16 encoder, the control lines present capaci-  tive loads of about 3pF and need to be driven by the output  of the flip flop with relatively short delay times, when o p   erating at 40MHz. Table 2 lists the required device sizes  to meet the internal cell load and speed requirements.  Two of the RAM sections were joined to form the flip  flop of Figure 7. The control flip flops were designed to  have a single clock and data input. This required inverters  CK and DN. The large capacitive load seen by the output  required the Q buffer. In many applications, these addi-  tional devices would not be necessary. Table 3 lists the  device sizes for this additional logic.  An SEU upset of N11 or N12 results in a 0 -+ 1 tran-  sient condition. These nodes drive the p-channel devices  in the Q and QN structures of Figure 6. The p-channel  devices, in the buffers, are tristated during the recovery  time and no glitch is propagated from the cell. Likewise,  an SEU of N1 or N2 results in a 1 + 0 transient condition.  As these nodes drive the n-channel devices in the Q and  QN structures of Figure 6, the n-channel devices are also  

### PDF 第 4 页

The cell described in \[18\] (Rockett cell) also uses circuit  design/logic design techniques to recover from an SEU. For  comparison purposes the Rockett cell was layed out, using  the same lpm CMOS process as the new RAM cell de-  scribed in this paper. The device sizes given in \[18\] were  used. The logic of the cell is shown in Figure 8. The  resulting layout, shown in Figure 9, is 18.6pm by 39pm  This cell size yields a device density of 60.4pm2 per tran-  sistor, which is 10% less dense than the new RAM cell  presented in Section 11. The increased density of the new  cell can, primarily, be attributed to the symmetry of the  logic. This symmetry allows for sharing of diffusion re-  gions and power supplies, both internal to the cell and  with neighboring cells. The RAM cell presented in Section  I1 also has one fewer cross-coupled feedback element than  the Rockett cell.  Parasitics were extracted and SPICE simulations run to  verify functionality and performance of the Rockett cell  layout. The same SPICE parameters and worst case con-  ditions as those used on the new cell were used here as well.  The write time, which was measured from the midpoint of  a 2ns transition on the input to the midpoint of the tran-  sition on the internal node, was less than l.Ons which was  slower than the new cell. For the read time simulation, the  data lines were loaded with 1pF and precharged to Vdd.  The clock was transitioned in 2ns and the read time was  measured from the midpoint of the clock transition to the  point in time when a 0.5V differential existed between the  data lines. The read time under these conditions was less  than 2.Ons which was again slower than the new cell. Re-  covery time from an SEU is about the same as the new  cell.  Two advantages of the cell described in \[la\] are appar-  ent. First no ratioed situation exists between devices, thus  no static power is consumed by the cell and second, only  

### PDF 第 5 页

a single phase clock is required. Several disadvantage ex-  ist in the Rockett cell, when compared to the RAM cell  presented here. In the layout of Figure 9, the clock input  sees 0.129pF of capacitance, while the new cell of Figure  2 presents 0.027pF to the clock inputs. In addition, the  output of the Rockett cell, Figure 8, will not swing rail to  rail and, when configured as a flip flop, upsets can prop-  agate from the cell, into downstream logic and memory  cells. The SEU immunity of both cells is independent of  processing tolerances, voltage supply tolerances and tem-  perature providing a distinct advantage over cells hardened  using resistive techniques.  For systems requiring maximum performance and rela-  tively few SEU immune memory cells, the cell of section  I1 would be the choice. For systems requiring moderate  performance and minimum power or where large numbers  of SEU immune memory cells are needed then the cell of  \[18\] should be considered. For the RS16 encoder, less than  100 SEU immune flip flops were required and maximum  performance was desired.  

### PDF 第 5 页

The RS16 encoder appends parity bytes to blocks of  information. The parity allows errors introduced during  transmission to be corrected by a decoding process at the  receiver. A total of 16 byte errors can be corrected in  a block of 255 bytes of data (223 information bytes plus  32 parity bytes). If more than 16 byte errors occur, the  receiving system requests a retransmission of that block  of data. SEU of the data registers or parity generator  on the encoder would be handled by the receiving system  in the same manner as errors introduced in the transmis-  sion channel. Therefore, the worst case SEU in the data-  path would merely require a retransmission of that block  of data. Since there are 4,112 flip flops associated with the  datapath and upsets are intended to be handled by the  system, these flip flops were not implemented using the  SEU immune configuration. SEU of registers in the con-  trol sections, however, could potentially result in the loss of  multiple blocks of data making it necessary to completely  reinitialize the system. Upset of the control, therefore, has  more serious system level consequences. With less than  100 flip flops for control, the additional cost of SEU immu-  nity in terms of area and power is easily justified for these  system critical nodes.  A "figure of merit" used in predicting error rate \[l\] is  

### PDF 第 5 页

(1)  a h 2   Figure 9: Comparison SEU Immune RAM cell layout.  R = 5 -  -)  Q,2  where ab is nodal surface area, c is collection length and  Qc is critical charge. A relative improvement in SEU im-  munity can therefore be determined by comparing the area  of sensitive nodes and the square of the critical charge.  Using SPICE, the critical charge for the normal flip flops  used in the datapath was determined to be 0.15pC with a  total of 86pma of sensitive nodal surface area. The SEU  

### PDF 第 6 页

hardened RAM cell of Figure 1 has no sensitive nodes,  however, if Q or Q N  of the master section of the flip flop  in Figure 7 were upset just as the clock to the slave sec-  tion were transitioning to the nonsampling state, then the  slave section could possibly capture an upset state. Simi-  larly, if D or D N  were upset just as the clock to the mas-  ter section were transitioning to the nonsampling state,  then the master section could possibly capture an upset  state. Using SPICE, the critical charge for Q / Q N  was  determined to be 0.5pC with a total of 117pm2 of sensi-  tive nodal surface area. A conservative estimate for the  probability of catching this glitch would be that it is pro-  portional to the recovery time of the node divided by the  clock period. In actuality, the probability of catching this  glitch is much much less and is exponential in nature \[21\]  especially when considering the imbalance of passing the  upset through both an N and a P-channel pass transistor.  The recovery time of the node is less than Ins and the  clock period is 25ns. The SEU hardened flip flop would  therefore be at least 200 times less susceptible than the  non-hardened design.  Since the datapath is considerably larger than the con-  trol (4,112 fiip flops versus 100 flip flops), the overall sys-  tem error rate will not be improved much by the addition  of the SEU hardened control. However, the occurrence of  critical failures due to SEU should be improved by more  than two orders of magnitude.  

### PDF 第 6 页

T. Ma and P. Dressendorfer, Ionizing Radiation Ef-  fects an MOS Devices 0 Circuits, New York, NY, John  Wdey & Sons, 1989, Chap. 9.  

### PDF 第 6 页

D. Binder, E. Smith and A. Holman, "Satellite  Anomalies from Galactic Cosmic Ray", IEEE Trans-  actions on Nuclear Science, Vol. NS-22, No. 6, Dec.  1975, pp. 2675-2680.  

### PDF 第 6 页

J. Pickel and J. Blanford, "Cosmic Ray Induced Er-  rors in MOS Memory Cells", IEEE Transactions on  Nuclear Science, Vol. NS-25, No. 6, Dec. 1978, pp.  1166-1171.  

### PDF 第 6 页

W. Kolasinski, J. Blake, J. Anthony, W. Price and  E. Smith, "Simulation of Cosmic Ray Induced Soft  Errors and Latchup in Integrated Circuit Computer  Memories", IEEE Transactions on Nuclear Science,  Vol. NS-26, No. 6, Dec. 1979, pp. 5087-5091.  

### PDF 第 6 页

J. Pickel and J. Blanford, "CMOS RAM Cosmic Ray  Induced Error Rate Analysis" , IEEE Transactions on  Nuclear Science, Vol. NS-28, No. 6, Dec. 1981, pp.  3962-3967.  

### PDF 第 6 页

E. Petersen, P. Shapiro, J. Adams and E. Burk, "Cal-  culation of Cosmic Rsy Induced Soft Upsets and Scal-  ing in VLSI Devices", IEEE Transactions on Nuclear  Science, Vol. NS-29, No. 6, Dec. 1982, pp. 2055-2063.  

### PDF 第 6 页

S. Diehl, A. Ochoa, P. Dressendorfer, R. Koga and W.  Kolasinski, "Error Analysis and Prevention of Cos-  mic Ion Induced Soft Errors in Static CMOS RAMs",  IEEE Transactions on Nuclear Science, Vol. NS-29,  No. 6, Dec. 1982, pp. 2032-2039.  

### PDF 第 6 页

J. Abraham, E. Davidson and J. Patel, "Memory Sys-  tem Design for Tolerating Single Event Upsets", IEEE  Transactions on Nuclear Science, Vol. NS-30, No. 6,  Dec. 1983, pp. 4339-4344.  

### PDF 第 6 页

S. Cunningham, "Cosmic rays, Single Event Upsets  and Things that Go Bump in the Night", Advances  in Astronautical Sciences, Vol. 57, 1984.  

### PDF 第 6 页

J. Browning, R. Koga and W. Kolasinski, "Sin-  gle Event Upset Rate Estimates for a 16K CMOS  SRAM" , IEEE Transactions on Nuclear Science, Vol.  NS-32, No. 6, Dec. 1985, pp. 4133-4139.  

### PDF 第 6 页

S. Kang and D. Chu, "CMOS Circuit Design 'for Pre-  vention of Single Event Upset", Department of Elec-  trical and Computer Engineering, University of Illi-  nois at Urbana-Champaign, 1986.  

### PDF 第 6 页

R. Johnson and S. Diehl, "An Improved Single Event  Upset Resistive Hardening Technique for CMOS  Static RAMs", IEEE Transactions on Nuclear Sci-  ence, Vol. NS-33, No. 6, Dec. 1986, pp. 1727-1733.  

### PDF 第 7 页

\[16\] H. Weaver, C. Axness J. McBrayer, J. Fu, A. Ochoa  and R. Koga, "An SEU Tolerant Memory Cell De-  rived from Fundamental Studies of SEU Mechanism  in SRAM" , IEEE lkansactions on Nuclear Science,  Vol. NS-34, No. 6, Dec. 1987, pp. 1281-1286.  

### PDF 第 7 页

\[17\] J. Rollins and J. Choma, "Single Event Upset in SOS  Integrated Circuits", IEEE lkansactions on Nuclear  Science, Vol. NS-34, No. 6, Dec. 1987, pp. 1713-1717.  

### PDF 第 7 页

\[19\] H.F. Reefs and A.R. Best, "Concatenated Coding  on a Spacecraft-to-ground Telemetry Channel Perfor-  mance", Proceedings of ICC-81, 1981.  

### PDF 第 7 页

\[20\] S. Whitaker and K. Liu, "A High Speed CCSDS En-  coder for Space Applications", 2nd NASA Symposium  on VLSI Design, Moscow, ID, pp. 1.3.1-1.3.9, Nov.,  1990.  

### PDF 第 7 页

\[21\] H. Veendrick, "The Behavior of Flip-Flops Used as  Synchronisers and Prediction of Their Failure Rate" ,  IEEE Joumal of Solid State Circuits, Vol. SC-15, No.  2, pp. 169-176, Apr., 1980.  

