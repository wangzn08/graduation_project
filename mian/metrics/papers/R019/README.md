# Embedded Keccak implementation on FPGA

[PDF](../../../references/HASH/R019-2022.pdf) · SHA-256 17405e4cb48921d2e96d52058ac1b986e7876fe0777859211c8c3b62b843845a

共 2 个表格区域、2 行、5 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## R019-P003-F01 · PDF 第 3 页 · Table II

TABLE II. SW IMPLEMENTATION

[原表](R019-P003-F01.png) · 提取方式 pdf_text

| 行号 | one. It is due to the work we use the PC frequency. Execution time (ms) | parallelism obtained GPU. This TABLE II. SW Software CPU (C++) | via GPU. In this GPU has a 1.665 Ghz IMPLEMENTATION GPU |
| --- | --- | --- | --- |
| R019-P003-F01-R001 |  | 0.021 | 0.0086 |

## R019-P004-F01 · PDF 第 4 页 · Table III

TABLE III.  COMPARISON BETWEEN SW & HW IMPLEMENTATION

[原表](R019-P004-F01.png) · 提取方式 pdf_text

| 行号 | but the result execution time. optimization. TABLE III. Execution time | obtained on FPGA This execution COMPARISON BETWEEN SW & Hardware FPGA implementation | allowed having time is due to HW IMPLEMENTATION Software CPU (C++) | a faster the HW GPU |
| --- | --- | --- | --- | --- |
| R019-P004-F01-R001 |  | 0.00398 | 0.021 | 0.0086 |

## 正文指标与公式原文

### PDF 第 1 页

Abstract— The use of Blockchain has evolved over the  last decade. It has touched many fields such as health,  industry 4.0, smart cities, agriculture, education etc. Being  a guarantee of security, the Blockchain requires to be  careful with the data used. In the medical field, patient  data is confidential and in order to have access to it, it is  necessary to guarantee foolproof security. To do this, the  best consensus to use is the PoW. In this paper, we will  optimize the code and implement the PoW as an IP in  order to accelerate its execution time and consequently  minimize the energy consumption. The used Blockchain in  this work is the Ethereum and its consensus is the Keccak.  

### PDF 第 1 页

With the evolution of telecommunication and particularly  the generation of mobile networks (3G, 4G etc.), the IoT has  evolved and has been used in several application areas. Thus  we have seen the IoT \[24\] used in the industrial field and  particularly in Industry 4.0 \[1-2\] where specific sensors have  appeared. In this case, we speak of IIoT \[3\].  

### PDF 第 1 页

In the medical field, we speak of IoMT \[4,19\]. While the  backup of the various data can be done using the cloud, the  security \[21-22\] of these resources is a problem in certain  very critical applications \[5,17\]. To secure this information  and to allow the tracking of the different data, we use the  Blockchain technology. In this work we will present this  technology and particularly the Ethereum Blockchain \[6\].  

### PDF 第 1 页

After optimizing the Keccak Software, we implement the  hardware IP on FPGA and particularly on FPGA. The used  platform is the Xilinx ML 507. \[8,18,20\] We chose the ML  507 platform, which is still a fairly old platform for two  

### PDF 第 1 页

reasons. Indeed, this platform offers processors with a  frequency that does not exceed 150 Mhz, which allows us to  highlight the quality of the architecture that has been realized  in this paper.  

### PDF 第 1 页

 In  part  3  we describe and analyze the obtained  

### PDF 第 1 页

Blockchain technology is based on the same principle  as Peer to Peer (P2P) networks \[9\] .Indeed, each actor  trusts the blockchain composed by all the actors even if  they do not trust each other. We can therefore describe  the blockchain as a shared and reliable archive of  operations (transactions, data, etc.). The most important  specificity of this archiving is that when a copy is  created, it becomes immutable. This information is  encrypted and stored on each node of the network to  be used. The Blockchain can be compared to a marble  on which one engraves information. The range obtained  engraving  is  irreversible.  One  can  modify  the  information on the marble by adding other data but one  does not have the possibility of removing what was  previously engraved. Thus, it is impossible to corrupt a  data that has been registered on our Blockchain.  

### PDF 第 2 页

Let's now talk about Proof of Work as it is used  in  Bitcoin and Ethereum. Let's introduce this approach from the  miner's perspective. First of all, we need to calculate the hash  of the block header elements which is a fixed value, and a  nonce which is a variable. If the hash value is less than 2 by  128 for Bitcoins, and less than the difficulty function for  Ethereum blockchains, the puzzle will be solved. Otherwise,  the process must be repeated after changing the nonce value.  

### PDF 第 2 页

Organization of the state as an array of 5×5 lanes,  each of length w∈{1,2,4,8,16,32,64} and b=25w. When  implemented on a 64-bit processor, a lane of Keccak-  f\[1600\] can be represented as a 64-bit CPU word. \[11,13\]  

### PDF 第 3 页

implementation on modern Intel Core CPUs can be executed  at a rate of about 13 cycles/byte which translates, e.g., to a  throughput of approximately 230 MByte/s (or about 1.84  Gbit/s) if the processor is clocked at 3 GHz.  

### PDF 第 3 页

On 8- bit CPUs, which are very popular in embedded  systems, SHA-3 can be implemented at about 1110  cycles/byte. Assuming a clock frequency of 10 MHz, this  results in a throughput of about 9 kByte/s, or roughly 72  kbit/s.  

### PDF 第 3 页

For our case, we run our implementation on a 7th Gen  Intel Core i7 CPU over clock 3.5 GHz..  

### PDF 第 3 页

In Table 2, we represent the Software implementation on  both CPU using native C++ and GPU platform.  

### PDF 第 3 页

The GPU implementation time is smaller than the CPU  one. It is due to the parallelism obtained via GPU. In this  work we use the PC GPU. This GPU has a 1.665 Ghz  frequency.   

### PDF 第 4 页

The emergence of blockchain has made it one of the  references in terms of data security, information traceability  and transaction backup. For the information protection, the  PoW is the best consensus to put in place. Having  presented the PoW encryption  algorithm based on  Keccak, we described in this paper the implementation of a  PoW-based IP implemented on FPGA. The optimized IP  allows  having a lower execution time than the classical SW  implemented on an i7 processor and on a GPU.  

### PDF 第 4 页

Having demonstrated the importance of using a VHDL  architecture, the best perspective to this work would be to  implement a multi IP system allowing to parallelize the PoW  implementation. The use of Dynamic Partial Reconfiguration  \[15,20\] can save energy depending on the complexity of  the consensus. It is also possible to use approximate  computing to further minimize energy and resource  consumption \[16,23\]  

### PDF 第 4 页

\[1\] R.  Stark (2022) Industrie 4.0 and IoT Technologies. In:  Virtual  

### PDF 第 4 页

Internet of Medical Things (IoMT) applications in building a smart  healthcare system: A systematic review, Journal of Oral Biology and  Craniofacial Research, Volume 12, Issue 2, 2022, Pages 302-318,  ISSN 2212-4268, https://doi.org/10.1016/j.jobcr.2021.11.010.  \[5\] S. Vishnu, S. R. J. Ramson and R. Jegan, "Internet of Medical Things  

### PDF 第 4 页

(IoMT) - An overview," 2020 5th International Conference on  Devices, Circuits and Systems (ICDCS), 2020, pp. 101-104, doi:  10.1109/ICDCS48716.2020.243558.  \[6\] T. Frikha,. A. Chaari,. F. Chaabane, O. Cheikhrouhou, A. Zaguia,  

### PDF 第 4 页

“Healthcare and Fitness Data Management Using the IoT-Based  Blockchain Platform.” J. Healthc. Eng. 2021, 2021, 9978863.  \[7\] T. Frikha,  F. Chaabane, N. Aouinti, O. Cheikhrouhou, N. Ben Amor,  

### PDF 第 4 页

Evolution, Architecture and Security," in IEEE Access, vol. 9, pp.  61048-61073, 2021, doi: 10.1109/ACCESS.2021.3072849.  \[10\] Sathish, C., Rubavathi, C.Y. A survey on Blockchain mechanisms  

### PDF 第 4 页

classification of peer-to-peer architectures and applications,,»  Proceedings  First  International  Conference  on  Peer-to-Peer  Computing,  Linkoping,  Sweden,  ,  n°  1,  doi:  10.1109/P2P.2001.990434., pp. 101-102, 2001.  \[12\] T. Wang; D. Huang; S. Zhang,  "Consensus Algorithm Analysis in  

### PDF 第 4 页

Blockchain: PoW and Raft," in Wireless Blockchain: Principles,  Technologies and Applications , IEEE, 2022, pp.27-72, doi:  10.1002/9781119790839.ch2.  \[13\] https://keccak.team/keccak_specs_summary.html  accessed  at  11/03/2022  \[14\] W. Yan, N. Zhang, L. L. Njilla and X. Zhang, "PCBChain:  

### PDF 第 4 页

Lightweight Reconfigurable Blockchain Primitives for Secure IoT  Applications," in IEEE Transactions on Very Large Scale Integration  (VLSI) Systems, vol. 28, no. 10, pp. 2196-2209, Oct. 2020, doi:  10.1109/TVLSI.2020.3014155.  \[15\] K. Loukil, M. Khalfa, M. Wassim Jmal, T. Frikha and M. Abid,  

### PDF 第 4 页

"Design and test of smart IP-camera within reconfigurable  platform," 2017 2nd International Conference on Anti-Cyber Crimes  (ICACC),  2017,  pp.  25-29,  doi:  10.1109/Anti- Cybercrime.2017.7905257.  \[16\] A. Guesmi, I. Alouani, K.N. Khasawneh, M. Baklouti, T. Frikha, M.  

### PDF 第 4 页

Abid, and N. Abu-Ghazaleh. 2021. Defensive approximation:  securing CNNs using approximate computing. In Proceedings of the  26th ACM International Conference on Architectural Support for  Programming Languages and Operating Systems (ASPLOS 2021).  Association for Computing Machinery, New York, NY, USA, 990– 1003. https://doi.org/10.1145/3445814.3446747  \[17\] Tarek Frikha, Nader Ben Amor, Khaled Lahbib, Jean-Philippe  

### PDF 第 4 页

Diguet, Mohamed Abid « A data adaptation approach for a hw/sw  mixed  architecture  (case  study:  3d  application)  »WSEAS  Transactions on circuit and systems (2013).   \[18\] Tarek Frikha, Najmeddine Abdennour, Faten Chaabane, Oussama  

### PDF 第 4 页

Ghorbel,  Rami  Ayedi,  Osama  R.  Shahin,  Omar  Cheikhrouhou, "Source Localization of EEG Brainwaves Activities  via Mother Wavelets Families for SWT Decomposition", Journal of  Healthcare Engineering (2021)  \[19\] Dhouioui, M., Frikha, T. Design and implementation of a radar and  

### PDF 第 4 页

tracing scheme for hierarchical fingerprints. Multimed Tools  Appl 76, 14405–14435 (2017). https://doi.org/10.1007/s11042-016- 3749-8  \[22\] A. Guesmi, I. Alouani, M. Baklouti, T. Frikha and M. Abid, "SIT:  

### PDF 第 4 页

Stochastic Input Transformation to Defend Against Adversarial  Attacks on Deep Neural Networks," in IEEE Design & Test, vol. 39,  no. 3, pp. 63-72, June 2022, doi: 10.1109/MDAT.2021.3077542.  \[23\] Jalel Ktari, Mohamed Abid, Nathalie Julien, Johann Laurent. Power  

### PDF 第 4 页

Consumption and Performance's Library on DSPs: Case Study  MPEG2. Journal of Computer Science, Science Publications, 2007, 3,  pp.168-173. ⟨hal-00133994⟩  \[24\] Kaljot Sharma, Darpan Anand, Munish Sabharwal, Pradeep Kumar  

