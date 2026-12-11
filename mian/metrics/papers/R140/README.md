# Reliability analysis of a Reed-Solomon decoder

[PDF](../../../references/RS/R140-2012.pdf) · SHA-256 496f612961e9a64055ee898444df47a0c77e75ea0f8e70795c9b89cc7f639fb6

共 0 个表格区域、0 行、0 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。

## 正文指标与公式原文

### PDF 第 1 页

Reed-Solomon (RS) codes \[1\] are a class of error-correcting codes based on Galois Field 𝐺𝐹(2𝑚) which have been ap- plied in many ﬁelds \[2\], \[3\]. With the dimension shrinking and supply voltage decreasing, the gates in CMOS devices based on deep submicron technologies (DSM) \[4\] become probabilistic \[5\] and prone to soft errors. Therefore, the corresponding RS decoder is also probabilistic and then less reliable. Decreasing reliability of the processor implementing RS algorithm leads to reduce the expected performances of the decoding process. The basic method to improve the reliability is adding redun- dancy, which increases the cost implementation. Identifying the most critical blocks in the processor allows the designer to implement a selective hardening strategy and then to minimize the additional costs. This work presents a model to simulate the behavior of a RS decoder prone to transient faults. The simulation environment developed allows analysis of the inﬂuence of each of decoder’s sub-blocks on the overall reliability of the decoder. This paper is organized as follows. Section II recalls the preliminaries on RS decoder. The model to simulate the probabilistic RS decoder is presented in Section III, which includes the models of probabilistic gates and the arithmetic operations on 𝐺𝐹(2𝑚). Section IV shows the simulation and analysis methods used in this paper. Discussions on this simulations are given in Section V. Finally, conclusions are outlined in Section VI. 

### PDF 第 1 页

Assume that the RS code over Galois Field 𝐺𝐹(2𝑚) is 𝑅𝑆(𝑛, 𝑘), where 𝑛= 2𝑚−1 is the codeword length and 𝑘is the message length of 𝑚bit symbols. Denote the codeword as 𝑐= \[𝑐0 𝑐1 . . . 𝑐𝑛−1\], and the error vector as 𝑒= \[𝑒0 𝑒1 . . . 𝑒𝑛−1\]. Then the received code at the RS decoder is 𝑟= 𝑐+ 𝑒= \[𝑟0 𝑟1 . . . 𝑟𝑛−1\]. The minimum distance of 

### PDF 第 1 页

𝑅𝑆(𝑛, 𝑘) is 𝑑= 𝑛−𝑘+1, and the number of errors 𝑅𝑆(𝑛, 𝑘) can detect and erase is 𝑡= 𝑑−1 

### PDF 第 1 页

In Fig. 1, the 𝑆𝑦𝑛𝐶𝑎𝑙(𝑆𝐶) is the syndromes calculation module and the 𝐵𝑀\[7\] module attains the error locator polynomial. The decoder utilizes the module 𝐶ℎ𝑖𝑒𝑛\[8\] to ﬁnd the error locations and the module 𝐹𝑜𝑟𝑛𝑒𝑦\[9\] to get the error values. 𝑅𝑖represents the input RS codes, 𝑆𝑖and 𝑈𝑖are the internal parameters and 𝐸𝑙, 𝐸𝑣are the output results of the error locations and error values. The error-corrected codes can be easily obtained by adding the error values 𝐸𝑣to received codes 𝑅𝑖at the error locations 𝐸𝑙. For the 𝑆𝐶module, assume that 𝛼is a primitive element of 𝐺𝐹(2𝑚). The equation to ﬁnd the syndromes 𝑆𝑖of the received codes is 

### PDF 第 1 页

𝑆𝑖= 𝑆(𝛼𝑖) = 𝑒(𝛼𝑖) = 𝑟(𝛼𝑖)−𝑐(𝛼𝑖) = 𝑟(𝛼𝑖), 𝑖= 1, . . . , 𝑑−1 (1) where 𝑆𝑖(𝑖= 1, . . . , 𝑑−1) are the syndromes calculated for the received codes. The 𝐵𝑀module takes the 𝑠𝑖as inputs and calculates the error locator polynomial, whose roots (or the roots’ recipro- cals) are the error locations. The error locator polynomial is given as 

### PDF 第 1 页

where 𝑈𝑖, 𝑖= 0, . . . , 𝑑−1 are coefﬁcients of the error locator polynomial. After obtaining the error locator polynomial, the module 𝐶ℎ𝑖𝑒𝑛\[8\] uses 𝑈𝑖, 𝑖= 0, . . . , 𝑑−1 as its inputs and attains the error locations 𝐸𝑙of the codewords. Elements of 𝐺𝐹(2𝑚) making the error locator polynomial to be 0 are the roots. Here we denote the root as 𝑥𝑖. Then 𝑥𝑖= 𝐸𝑙or 𝑥𝑖= 1 𝐸𝑙. 

### PDF 第 2 页

Notice that syndromes computation block(SC) and Chien block need constant multiplications in the decoding process. Fig. 2 illustrates the procedure of syndromes calculation and Chien algorithm. Both of them are realized by utilizing a number of multiplications and additions. We will discuss this in Section V. 

### PDF 第 2 页

Fig. 2. The procedure of syndromes calculation(top) and Chien Algo- rithm(bottom). 𝑆𝑖is the 𝑖𝑡ℎsyndrome with 𝑖= 0, 1, . . . , 𝑑−1, 𝑟𝑘is the received code with 𝑘= 𝑛−1, 𝑛−2, . . . , 0 and 𝛼is a primitive element of 𝐺𝐹(2𝑚). 𝑈𝑗is the coefﬁcient of error locator polynomial with 𝑗= 0, 1, . . . , 𝑑−1, 𝑒𝑙is the 𝑙𝑡ℎelement of 𝐺𝐹(2𝑚) and 𝑅𝑙is the computation result. Here 𝑙= 0, 1, . . . , 𝑛−1. 

### PDF 第 2 页

In equations (4) and (5), 𝑥𝑖is the root of the error locator polynomial calculated by 𝐶ℎ𝑖𝑒𝑛module. 𝑈′(𝑥𝑖) is the formal derivative polynomial of the error locator polynomial 𝑈(𝑥𝑖), and 𝑉is the degree of error locator polynomial 𝑈(𝑥𝑖). Thus the error value at the error location 𝑥𝑖can be obtained with (3) and denoted as 𝑌𝑖, 𝑌𝑖= 𝐸𝑣. After attaining the error locations and their corresponding error values, the modiﬁed or error-erased codewords can be achieved by adding the error values 𝐸𝑣to the received codes at the error locations 𝐸𝑙. 

### PDF 第 2 页

To analyze the reliability of the Reed Solomon decoder, a reliability analysis model which can simulate the behavior of probabilistic gates and the arithmetic operations of Galois Field 𝐺𝐹(2𝑚) is set up. 

### PDF 第 2 页

Blocks in decoder structure of Fig. 1 are based on basic logic gates: AND, OR, XOR and NOT. Probabilistic behaviour of the RS decoder is obtained by introducing probabilistic behaviour of these four logic gates. Fig. 3 presents the model to simulate a probabilistic logic gate. It has the same input 𝐼as an ideal gate, but produces a probabilistic output with a probability 𝑞= 1 −𝑝, where 𝑝is 

### PDF 第 2 页

the probability of fault occurrence. In this ﬁgure, 𝐼𝑑𝑒𝑎𝑙𝐺𝑎𝑡𝑒 produces the right 0 or 1. The 𝑅𝑎𝑛𝑑can produce a pseudoran- dom number 𝑚drawn from the standard uniform distribution on the open interval (0, 1). If 𝑚> 𝑝, meaning that an error happens at this gate, the block 𝐶𝑜𝑚will give out a 1 as one of the input of the exclusive or gate. The output 𝑂will be the inverse of the output of 𝐼𝑑𝑒𝑎𝑙𝐺𝑎𝑡𝑒. Otherwise the 𝐶𝑜𝑚will produce a 0 and the output 𝑂will remain the same with the output of 𝐼𝑑𝑒𝑎𝑙𝐺𝑎𝑡𝑒. 

### PDF 第 2 页

Fig. 3. The Probabilistic Gate Model 

### PDF 第 2 页

For simplicity but without losing generality, this paper focuses on a 𝑅𝑆(7, 3) decoder based on 𝐺𝐹(23). It can analyze seven message symbols in one time and can erase at most (7 −3)/2 = 2 errors. For the 𝐺𝐹based on primitive 2, the arithmetic operations can be converted to bit-to-bit operations AND, OR or XOR. Thus, in order to model the arithmetic operations of 𝐺𝐹(23), the operands are converted to bits ﬁrst of all. Then the probabilistic gates can be employed to realize the bit-to-bit operations. Because the addition operation is the same as the subtraction operation in 𝐺𝐹and the inverse operation can be realized with the multiplication, only the addition and multiplication arithmetic operations are simulated in this paper. The addition of 𝐺𝐹(23) can be realized as 

### PDF 第 2 页

where 𝑎𝑖, 𝑏𝑖, 𝑖= 0, 1, 2 are the binary expression of 𝑎, 𝑏and (𝑎𝑖)𝑝𝑥𝑜𝑟(𝑏𝑖) represents the probabilistic 𝑥𝑜𝑟operation of 𝑎𝑖 and 𝑏𝑖. The multiplication of 𝐺𝐹(23) is given as in 

### PDF 第 3 页

𝑎𝑖, 𝑏𝑖, 𝑖 = 0, 1, 2 are the binary expression of 𝑎, 𝑏and (𝑎𝑖)𝑝𝑎𝑛𝑑(𝑏𝑖) and (𝑎𝑖)𝑝𝑥𝑜𝑟(𝑏𝑖) represent the probabilistic 𝑎𝑛𝑑 and 𝑥𝑜𝑟operations of 𝑎𝑖and 𝑏𝑖. 

### PDF 第 3 页

This section presents the simulation methods to verify the probabilistic models mentioned in Section III. All the simulation methods are based on Monte Carlo Method \[10\] and the simulation results will be given in Section V. 

### PDF 第 3 页

Monte Carlo Method (𝑀𝐶𝑀) is a statistical method pro- posed in \[10\], which is based on the repeated random inputs, the physical model needed to simulate and the statistical analysis of the outputs. The accuracy of the analysis results depends on the number of random inputs and the precision of physical model. For the reliability analysis of RS decoder, with the probabilistic gates and arithmetic operations, the results are also probabilistic with the same random inputs. But when the number of random inputs is large enough, the statistical results can evaluate the reliability of the RS decoder. 

### PDF 第 3 页

To simulate the probabilistic gates, 𝑀𝐶𝑀generates 2×104 

### PDF 第 3 页

operands (or operands pairs) as random inputs. Then the mod- eled probabilistic gate calculates the results of these operands with the gate reliability of 𝑝. The reliability of the modeled probabilistic gate is given by (9): 

### PDF 第 3 页

In order to simulate arithmetic operations of 𝐺𝐹, the 𝑀𝐶𝑀also produced 2 × 104 operands (or operands pairs). These operands are operated by the modeled arithmetic op- erations and the ideal arithmetic operations sequently. The reliabilities of the modeled arithmetic operations are calculated in 

### PDF 第 3 页

For the 𝑅𝑆(7, 3) decoder, the messages contain three 3-bit symbols and the number of codes is 8 × 8 × 8 = 256. In the encoding process, the three message symbols are encoded with another four symbols to construct the 7-symbol codeword. So the decoder can detect and erase at most (7 −3)/2 = 2 errors. The simulation process is shown in Fig. 4. 

### PDF 第 3 页

Based on the Monte Carlo Method, the random producer generates 2×104 random RS codes, each of which may contain 0, 1 or 2 errors. Then each of these random RS codes with errors is decoded by the probabilistic RS decoder (represented in dashed line) and the ideal RS decoder respectively. With the gate reliability 𝑝( 𝑝= 1 −𝜖, 𝜖is the gate error probability in the range of \[0, 10−1\]) in the range of \[0.9, 1\], the output results of each module are compared with the ideal decoded results, which can be seen in Fig. 6. Another simulation of the decoding process is applied to evaluate the inﬂuences of these four modules. The evaluation process of inﬂuences sets only one module to be probabilistic each time to calculate the reliability of the decoder. The results are shown in Fig. 7. 

### PDF 第 4 页

∙as illustrated in Fig. 2, the calculation of syndrome 𝑆𝑖 contains multiple constant multiplications and additions. In particular, it needs 𝑛−1 constant multiplication and the same number of additions for a single syndrome 𝑠𝑖. Thus the total number of constant multiplication and addition for syndromes is (𝑛−1)×(𝑑−1). Denote the reliability of a multiplication block and an addition block as 𝑞𝑚and 𝑞𝑎, respectively. For a single 𝑠𝑖, its reliability can be denoted as 𝑅𝑠𝑖= (𝑞𝑚𝑞𝑎)𝑛−1. The reliability of 𝑆𝐶module can be expressed as 𝑅𝑆𝐶= 

### PDF 第 4 页

∙in the gate reliability range of 0.9 to 0.98, the reliability of 𝐵𝑀module and 𝐹𝑜𝑟𝑛𝑒𝑦module nearly do not change. So the reliabilities of these two modules cannot be improved in this gate reliability range; 

### PDF 第 4 页

∙in the gate reliability range of 0.9 to 0.965, the 𝑆𝐶 module has the lowest reliability of all four modules, while if the reliability is higher than 0.965, the 𝐵𝑀 becomes the most unreliable module. 

### PDF 第 4 页

Modules reliability with different gate reliabilities (20000 times) 

### PDF 第 4 页

Fig. 7 shows the simulation results of inﬂuence of different modules on the 𝑅𝑆decoder. From the simulation results shown in Fig. 6 and Fig. 7, it can be concluded that: 

### PDF 第 4 页

∙in the gate reliability range of 0.9 to 0.98, the critical block of 𝑅𝑆decoder is the syndromes calculation mod- ule; 

### PDF 第 4 页

∙when the gate reliability is higher than 0.98, the 𝐵𝑀 module becomes the critical module; 

### PDF 第 4 页

∙in the gate reliability range of 0.9 to 0.96, the inﬂuences of the module 𝑆𝐶, 𝐵𝑀and 𝐹𝑜𝑟𝑛𝑒𝑦on the reliability of 𝑅𝑆decoder are almost the same, which means that we can not improve the 𝑅𝑆decoder reliability during this range only by making these three modules more reliable. 

### PDF 第 4 页

The impact of modules with different gate reliability(20000 times) 

### PDF 第 4 页

This paper addressed the problem of probabilistic behavior of processors implementing the RS decoding algorithm. The simulation results illustrate that several aspects should be considered to improve the RS decoder reliability. Firstly, the number of the arithmetic multiplication operations should be decreased. Secondly, 𝑆𝐶module is the critical block in the range of gate reliability from 0.9 to 0.98 while 𝐵𝑀becomes the critical module when the gate reliability is higher than 0.98. At last, the reliabilities of 𝐵𝑀module and 𝐹𝑜𝑟𝑛𝑒𝑦 module and their inﬂuences almost do not change in the range of gate reliability of 0.9 to 0.985. As a result, there is no necessity to make these two modules more reliable in order to improve the decoder reliability. Next step of this study includes a model linking code parameters and reliability constraints imposed on the processor. 

### PDF 第 4 页

\[1\] I. S. Reed and G. Solomon, “Polynomial codes over certain ﬁnite ﬁelds,” Journal of the Society for Industrial and Applied Mathematics, vol. 8, pp. 300–304, 1960. \[2\] S. B. Wicker and V. K. Bhargava, Reed-Solomon Codes and Their Application. New York: IEEE Press, 1994. \[3\] C. B. et al., “The u.s. hdtv standard the grand.” \[4\] M. Nicolaidis, “Design for soft error mitigation,” IEEE Trans. Device Mater. Rel., vol. 5, pp. 405 –418, Sep. 2005. \[5\] D. T. Franco, J. F. Naviner, and L. Naviner, “Yield and reliability issues in nanoelectronic technologies,” ANNALS OF TELECOMMUNI- CATIONS, vol. 61(11-12), pp. 1422–1457, 2006. \[6\] O. Pretzel, Error-correctiong codes and ﬁnite ﬁelds. Oxford: Clarendon Press, 1992. \[7\] E. Berlekamp, Algebraic Coding Theory. New York: McGraw-Hill, 1968. \[8\] R. T. Chien, “Cyclic decoding procedures for bose-chaudhuri- hocquenghem codes,” IEEE Trans. Inf. Theory, vol. 10, pp. 357–363, Oct. 1964. \[9\] G. J. Forney, “Generalized minimum distance decoding,” IEEE Trans. Inf. Theory, vol. 12, pp. 125–131, Apr. 1966. \[10\] N. Metropolis and S. Ulam, “The monte carlo method,” Journal of the American Statistical Association, vol. 44, pp. 335–341, Sep. 1949. 

