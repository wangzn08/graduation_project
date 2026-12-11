# HQC 硬件实现参考论文档案

检索与下载日期为 2026-12-11。近四年按 2023–2026 四个自然年整理，同时保留 2022 年首发、此后修订的基础工作。文件名前缀用于检索归档，正式年份、修订版本以正文及下述说明为准。

检索覆盖 IEEE Xplore、IACR ePrint、arXiv、Springer、ACM、NIST PQC 会议材料及作者机构仓储，并沿 SAC 2026、TVLSI 2026、PHOENIX、LEAH、掩码实现的参考文献回溯。收录完整 KEM、独立操作、乘法、采样、编译码、RISC-V 协同和防护实现。当前清单是本次查得并核验的集合，公开检索无法保证绝对无遗漏。尚未下载的候选和排除项也保留记录。

## 全量指标数据库

[指标库入口](metrics/README.md)提供全部全文的表格行、原文证据、引用数据及查询数据库；[逐篇覆盖状态](metrics/COVERAGE.md)明确列出未取得全文和待复核项。自动提取与人工核验状态分别标记。

## 扩展检索与归档

2026-12-11 第二轮已把年份扩展到早期基础论文。按 DOI 与规范化题名去重后，本档与扩展索引合计 **190 条文献记录**，已取得并解析 **161 份全文**。其中包含少量实现指南、基础算法和软件协同参考，均按用途标记。

[扩展文献逐项索引](REFERENCES.md) 给出新增 164 条记录的作者、年份、出版物、DOI、工程关联、全文状态和表格页码。[完整元数据](search/catalog.json) 与 [原始检索记录](search/) 可用于复核。扩展部分的研究点按题名标识，摘要数值线索由程序提取；尚未逐表确认的指标均保留待核对标记。下方 26 篇原有主档保存人工整理的创新点及代表指标。

| 扩展方向 | 新增记录数 | 工程用途 |
| --- | ---: | --- |
| HQC 整机、译码及防护 | 4 | 版本、端到端调度、固定周期和侧信道实现 |
| RS 编码与译码 | 93 | 编码、综合、关键方程、求根与错误值恢复 |
| RM 与 Hadamard | 17 | FHT、蝶形、数据重排及峰值选择 |
| Keccak、SHA-3、SHAKE | 31 | 轮展开、迭代、存储和接口 |
| 二进制多项式与 GF 算术 | 19 | 乘法器、有限域运算及面积时序折中 |

题名筛查共检视了原始查询返回的记录，未纳入项目保存在 search/excluded.json。Crossref 检索存在无关词命中，原始返回数量不会当作相关论文数量。开放网络检索及引用回溯仍无法证明全球文献零遗漏，未获取全文的记录会继续显示其状态。

本轮补入的直接 HQC 研究包括 2026/2359 防护整机、GMD RS 译码、HVX 译码，以及敏感变量分析。GMD 的码长变化和 HVX 的执行平台均需在 AT 比较时说明。对基础算子，统一采用完整 KEM 的实例测量边界，复用算子只计一次。

## 阅读与比较

性能按作者原始口径记录，倍数对应各论文自行选用的基线。KG/E/D 依次表示 KeyGen、Encaps、Decaps。单算子面积、独立操作面积、统一整机面积及处理器扩展面积各有测量边界。不同规范、密钥压缩、FPGA、综合或布线阶段均需对齐后计算 AT。

SAC eSlice 采用 max(LUT/4 + 128×BRAM36等效数 + 100×DSP, FF/8)，AT 单位可统一为 eSlice·ms。TVLSI 的 EqS 和 LEAH 的 ELUT/EADP 应按各自公式解读。整机共享实例只计算一次。论文报告某个周期数与证明所有输入端到端固定周期是两个验收条件，采样器固定时间也需要继续核查整个 KEM 的完成边界。

每条提供本地 PDF 和性能表页码。页码为 PDF 页序，从 1 开始。README 中摘要倍数只是代表点，全部参数、资源和配置请查所列原文页。

## 已下载文献

### 2023-Deshpande · Fast and Efficient Hardware Implementation of HQC

范围为整机。

创新点为手写参数化 RTL、稀疏乘法与共享 SHAKE256，提供多种面积速度配置。

性能指标为Artix-7 高速统一核，KG/E/D 为 0.09/0.13/0.21 ms（摘要，下载稿版本）。

原文性能表及引用表出现于 PDF 第 3, 4, 5, 7, 8, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 23, 25, 26, 27, 28 页。已核验文件可解析，共 30 页。[本地全文](2023/2023-Deshpande.pdf) · [来源](https://caslab.io/publications/deshpande2023fast.pdf)

### 2023-FastDesign · An Efficient Hardware Design for Fast Implementation of HQC

范围为整机。

创新点为低延迟乘法、ePIBM RS 译码及 FHT RM 译码。

性能指标为Artix-7 xc7a200t-3，KG/E/D 为 0.11/0.22/0.38 ms；解密 ADP 相对所引基线降低 25%。

原文性能表及引用表出现于 PDF 第 5, 6 页。已核验文件可解析，共 6 页。[本地全文](2023/2023-FastDesign.pdf) · [来源](https://ieeexplore.ieee.org/document/10257054/)

### 2023-HLS · Towards Automating Cryptographic Hardware Implementations: a Case Study of HQC

范围为整机。

创新点为HLS 自动化原型，探索吞吐与小面积配置。

性能指标为Artix-7 xc7a100t-1；优化性能配置 KG/E/D 为 40,427/89,110/193,082 周期，约 0.27/0.59/1.27 ms，各操作独立面积见性能表。首次预印本和会议在 2022 年，作为范围外前置基线保留。

原文性能表及引用表出现于 PDF 第 9, 10, 11, 12, 13 页。已核验文件可解析，共 15 页。[本地全文](2023/2023-HLS.pdf) · [来源](https://www.eurecom.fr/publication/7103/download/sec-publi-7103.pdf)

### 2023-IoT · Code-based Cryptography in IoT: A HW/SW Co-Design of HQC

范围为协同。

创新点为软件优化、RISC-V 指令扩展和松耦合加速器协同，并评价 ASIC 能耗。

性能指标为表 V，Artix-7 100 MHz，8k LUT、2.4k FF、3 BRAM，KG/E/D 为 56k/131k/557k 周期；22nm ASIC 200 MHz 能耗为 1.02/2.41/7.1 µJ。会议年 2022，2023 arXiv 稿作为前置基线。

原文性能表及引用表出现于 PDF 第 3, 4, 5, 6, 7 页。已核验文件可解析，共 7 页。[本地全文](2023/2023-IoT.pdf) · [来源](https://arxiv.org/pdf/2301.04888)

### 2023-LEAP · LEAP: Lightweight and Efficient Accelerator for Sparse Polynomial Multiplication of HQC

范围为算子。

创新点为专用于稀疏多项式的轻量数据通路，支持多参数。

性能指标为摘要，HQC-192 ADP 比所引现有实现至少低 31.03%，仅乘法器。

原文性能表及引用表出现于 PDF 第 4, 5 页。已核验文件可解析，共 5 页。[本地全文](2023/2023-LEAP.pdf) · [来源](https://cetinkayakoc.net/docs/j88.pdf)

### 2023-LOCS · LOCS: LOw-Latency and ConStant-Timing Implementation of Fixed-Weight Sampler for HQC

范围为算子。

创新点为改写 Fisher-Yates 抽样算法，设计固定时序硬件采样器。

性能指标为n=17,669 时延迟比所引基线低 66.7%；作者主张纯固定时间且无失败概率，范围为采样器。

原文性能表及引用表出现于 PDF 第 4 页。已核验文件可解析，共 5 页。[本地全文](2023/2023-LOCS.pdf) · [来源](https://confcats-event-sessions.s3.amazonaws.com/iscas23/papers/2168.pdf)

### 2023-Sampler · Efficient Hardware Implementation of Constant Time Sampling for HQC

范围为算子。

创新点为跨层优化新采样流程，利用显式向量表示处理唯一性检查。

性能指标为Artix-7；延迟比直接实现低 24 倍，比旧采样器低 28 倍；本地为 2025-06-17 的 arXiv v3。

原文性能表及引用表出现于 PDF 第 3, 5, 6 页。已核验文件可解析，共 6 页。[本地全文](2023/2023-Sampler.pdf) · [来源](https://arxiv.org/pdf/2309.16493)

### 2024-ACNS · A Versatile and Unified HQC Hardware Accelerator

范围为整机。

创新点为运行时选择 KG/E/D 和三个安全级别的统一硬件。

性能指标为相对摘要所引 HQC-128 基线，延迟改善 1.56–2.38 倍，效率改善 1.24–1.88 倍。下载为 ACNS Workshops 6 页出版稿。

原文性能表及引用表出现于 PDF 第 4, 5 页。已核验文件可解析，共 6 页。[本地全文](2024/2024-ACNS.pdf) · [来源](https://doi.org/10.1007/978-3-031-61489-7_17)

### 2024-HOST · A High Efficiency Hardware Design for the Post-Quantum KEM HQC

范围为整机。

创新点为优化稀疏乘法和级联译码，比较采样方法，兼容隐式拒绝。

性能指标为Artix-7；相对 RTL 基线，三个操作延迟改善 1.58–2.93 倍、效率改善 1.23–1.62 倍；专用操作配置面积分别计。

原文性能表及引用表出现于 PDF 第 3, 4, 9, 10 页。已核验文件可解析，共 11 页。[本地全文](2024/2024-HOST.pdf) · [来源](https://ieeexplore.ieee.org/document/10545409/)

### 2024-LTE · LTE: Lightweight and Time-Efficient Hardware Encoder for Post-Quantum Scheme HQC

范围为算子。

创新点为RS/RM 流式数据流及优化 GF 乘法器。

性能指标为编码器 ADP 对 HQC-128/192/256 分别降低 34.5%/26.7%/35.2%。

原文性能表及引用表出现于 PDF 第 3, 4 页。已核验文件可解析，共 4 页。[本地全文](2024/2024-LTE.pdf) · [来源](https://ieeexplore.ieee.org/document/10614799/)

### 2024-HSPA · HSPA: High-Throughput Sparse Polynomial Multiplication for Code-based Post-Quantum Cryptography

范围为算子。

创新点为PSA 分段并行累加和 PWP 置换两种结构，分别面向有存储和无存储资源。

性能指标为UltraScale+，HQC n=17,669、ω=75 时有存储版本 ADP 比所引高速基线低 56.84%；BIKE 的 80.25% 不用于 HQC 排名。2024 在线出版。

原文性能表及引用表出现于 PDF 第 4, 13, 19, 20, 21 页。已核验文件可解析，共 24 页。[本地全文](2024/2024-HSPA.pdf) · [来源](https://cetinkayakoc.net/docs/j94.pdf)

### 2025-ANDROMEDA · Optimizing HQC using Frobenius Additive FFT on a RISC-V-based System-on-Chip

范围为协同。

创新点为用 FAFFT 替换稠密 Karatsuba 乘法，集成 ANDROMEDA 到 RISC-V SoC。

性能指标为摘要报告各安全级别约 9.64–19.22 倍 HQC 加速；NIST 2025 论文，和 PHOENIX 共享技术脉络。

原文性能表及引用表出现于 PDF 第 2, 4, 5, 6, 7 页。已核验文件可解析，共 8 页。[本地全文](2025/2025-ANDROMEDA.pdf) · [来源](https://csrc.nist.gov/csrc/media/events/2025/sixth-pqc-standardization-conference/optimizing%20hqc%20using%20frobenius%20additive%20fft.pdf)

### 2025-TYRCA · TYRCA: A RISC-V Tightly-coupled Accelerator for Code-based Cryptography

范围为协同。

创新点为CV-X-IF 紧耦合乘法、GF 算术和哈希加速，适配 2024 规范。

性能指标为Kintex-7；三个安全级别执行时间减少 94–96%，包含处理器执行。

原文性能表及引用表出现于 PDF 第 2, 3, 4, 5, 6 页。已核验文件可解析，共 7 页。[本地全文](2025/2025-TYRCA.pdf) · [来源](https://ieeexplore.ieee.org/document/10993202/)

### 2025-SparseParallel · A Sparse Polynomial Multiplier for HQC Integrating Parallelism and Power-Based Side-Channel Countermeasures

范围为防护。

创新点为把双索引并行与伪操作、随机打乱共同设计，减小 CPA 泄漏。

性能指标为Artix-7；相对顺序基线最高 1.25 倍加速，AT 开销 1.16 倍；显著泄漏点比例从 4.29% 降至 0.09%。2025/2003，下载稿为 2026 修订版。

原文性能表及引用表出现于 PDF 第 5, 14, 15, 18, 19, 23 页。已核验文件可解析，共 27 页。[本地全文](2025/2025-SparseParallel.pdf) · [来源](https://opencryptology.org/2025/2003/versions/20260428T172000Z.pdf)

### 2026-CrossLayer · Efficient HQC Implementations on RISC-V: A Cross-Layer Design Space Exploration

范围为协同。

创新点为参数化 RISC-V 硬件软件框架，探索 29,920 种配置。

性能指标为Pareto 点覆盖 LUT 少 4.8 倍且延迟少 17%，至延迟少 69.6 倍且 LUT 少 30%；BRAM 最多少 10.6 倍，均相对其 RISC-V 基线。

原文性能表及引用表出现于 PDF 第 3, 4, 6 页。已核验文件可解析，共 7 页。[本地全文](2026/2026-CrossLayer.pdf) · [来源](https://arxiv.org/pdf/2610.06058)

### 2026-Encoder · Area-Time Efficient Hardware Implementation of HQC Encoder with Selectable Security Levels

范围为算子。

创新点为运行时多级别 RS 编码器连接单周期 RM，减少中间缓冲。

性能指标为单个统一核替换三个专用核，资源合计最多减少 2.9 倍；HQC-256 LUT-ADP 最多改善 1.65 倍，相对整机提取编码器最多 2.55 倍；为综合后指标。

原文性能表及引用表出现于 PDF 第 2, 3, 4, 5, 6 页。已核验文件可解析，共 7 页。[本地全文](2026/2026-Encoder.pdf) · [来源](https://www.scitepress.org/Papers/2026/151656/151656.pdf)

### 2026-Ibex · A Hardware/Software Co-Optimization of HQC Using Tightly-Coupled Accelerators on a 32-bit Ibex Core

范围为协同。

创新点为统一无进位/GF256 乘法器和 Keccak，软件混合 Toom-Cook 与 Karatsuba。

性能指标为两个加速器+TC/KA 相对其参考实现，KG/E/D 加速范围为 40.58–48.21/42.94–51.47/37.56–50.31 倍；表 VI 加速器资源 4,550 LUT、1,757 FF、0 BRAM，边界为扩展。

原文性能表及引用表出现于 PDF 第 1, 2, 3, 4, 5 页。已核验文件可解析，共 5 页。[本地全文](2026/2026-Ibex.pdf) · [来源](https://opencryptology.org/2026/478.pdf)

### 2026-LEAH · LEAH: Lightweight and Efficient Hardware Accelerator for Code-based PQC Scheme HQC

范围为整机。

创新点为优化采样、乘法、编译码，并安排三个操作数据流。

性能指标为HQC-1 Encaps 为 5,455 LUT、3,280 FF、12.5 BRAM，199 MHz，14,193 周期；Decaps 为 9,878 LUT、10,212 FF、17.5 BRAM，191 MHz，24,715 周期（表 VII/VIII）。各操作独立实例。

原文性能表及引用表出现于 PDF 第 3, 8, 9, 10 页。已核验文件可解析，共 11 页。[本地全文](2026/2026-LEAH.pdf) · [来源](https://eprint.iacr.org/2026/763.pdf)

### 2026-OptHQC · OptHQC: Optimize HQC for High-Performance Post-Quantum Cryptography

范围为相关软件。

创新点为稀疏乘法、AVX2 哈希、查表和访存优化。

性能指标为CPU 平均提速 55%；全文确认软件实现，作为检索排除记录保留。

原文性能表及引用表出现于 PDF 第 2, 3, 4 页。已核验文件可解析，共 5 页。[本地全文](2026/2026-OptHQC.pdf) · [来源](https://ieeexplore.ieee.org/document/11562441/)

### 2026-SAC · Performance Analysis of Parameterizable HQC Hardware Architecture

范围为整机。

创新点为参数化宽度、流水桶形旋转器、LUTRAM 和固定权重生成，统一共享哈希。

性能指标为表 10 支持密钥压缩的 W512 并行统一核 26,802 LUT、17,430 FF、8 DSP、32.5 BRAM，162 MHz，KG/E/D 约 5k/10k/18k 周期；论文总 AT 2,324 eSlice·ms。

原文性能表及引用表出现于 PDF 第 3, 8, 9, 10, 11, 12, 14, 15, 16, 17, 19, 20, 21, 22, 23, 24 页。已核验文件可解析，共 27 页。[本地全文](2026/2026-SAC.pdf) · [来源](https://sacworkshop.org/SAC26/preproceedings/SAC2026_1-final51.pdf)

### 2026-SoftDecision · HQC Post-Quantum Cryptography Decryption with Soft-Decision Reed-Solomon Decoder

范围为算子。

创新点为从 RM 中间结果提取可靠性，选择仅擦除 RS 译码和低复杂度硬件。

性能指标为HQC-128 码长减少 13%，估计解密逻辑面积和延迟更低；修改码参数，比较时标注规格变化。

原文性能表及引用表出现于 PDF 第 2, 4 页。已核验文件可解析，共 5 页。[本地全文](2026/2026-SoftDecision.pdf) · [来源](https://ieeexplore.ieee.org/document/11562887/)

### 2026-Zhang-TVLSI · An Area-Efficient HQC Accelerator With Unified Parallel Modules and Fine-Grained Scheduling

范围为整机。

创新点为PSM 统一采样、PPAM 四路并行共享寄存器库以及 FGOES 重叠调度。

性能指标为表 IV，Artix-7 194 MHz，22,702 LUT、12,350 FF、18 BRAM、0 DSP；KG/E/D 4,767/9,112/12,361 周期，24.57/46.97/63.72 µs；原文 EqS=9,491.50，总 ATP=1,283.80。

原文性能表及引用表出现于 PDF 第 4, 9, 11, 12, 13 页。已核验文件可解析，共 14 页。[本地全文](2026/2026-Zhang-TVLSI.pdf) · [来源](https://ieeexplore.ieee.org/document/11684512/)

### 2026-PHOENIX · PHOENIX: Crypto-Agile Hardware Sharing for ML-KEM and HQC

范围为协同。

创新点为SuperButterfly 在 FAFFT 与 NTT 间共享，用一个协处理器支持两类 KEM。

性能指标为表 10，HQC-128/192/256 Encaps 相对 PQClean 软件约 9.0/12.6/16.7 倍加速。含原规范和优化密钥布局两组实验，应保持行配置一致。2025/601 的 2026 修订稿。

原文性能表及引用表出现于 PDF 第 3, 4, 6, 11, 13, 14, 15, 20, 21, 22, 23, 24, 25, 26 页。已核验文件可解析，共 32 页。[本地全文](2026/2026-PHOENIX.pdf) · [来源](https://opencryptology.org/2025/601/versions/20260428T172000Z.pdf)

### 2026-Masked · Sparse Secrets, Dense Problems: Efficiently Masking HQC in Hardware

范围为防护。

创新点为混合布尔和算术掩码稀疏乘法、掩码采样译码，并增加 hiding 对抗水平攻击。

性能指标为相同存储位宽乘法比未保护基线多 3% 周期；81 bit/周期随机量；hiding 另增 1.7% 延迟；完整模块通过一百万条迹线一阶 TVLA。

原文性能表及引用表出现于 PDF 第 5, 16, 17, 18 页。已核验文件可解析，共 25 页。[本地全文](2026/2026-Masked.pdf) · [来源](https://opencryptology.org/2026/2509.pdf)

### 2025-HORCRUX · HORCRUX - A Lightweight PQC-RISC-V eXtension Architecture

范围为协同。

创新点为RISC-V 扩展共享 PQC 运算，支持 HQC 和 ML-KEM。

性能指标为Zynq UltraScale+；扩展额外少于 2,900 LUT、400 FF，HQC 加速超过 30 倍（摘要）。

原文性能表及引用表出现于 PDF 第 5, 6, 11, 12, 14, 15, 16, 17, 18, 19, 20, 26, 27 页。已核验文件可解析，共 27 页。[本地全文](2025/2025-HORCRUX.pdf) · [来源](https://opencryptology.org/2025/1934.pdf)

### 2025-UnifiedRTL · An Efficient and Unified RTL Accelerator Design for HQC-128, HQC-192, and HQC-256

创新点为运行时支持多参数和全部 KEM 操作的共享 RTL，提供统一配置及面向协议角色的配置，并引入异构 FPGA 等效面积度量。

性能代表点为 Artix-7，26,561 LUT、13,636 FF、28 BRAM、0 DSP，143 MHz；HQC-128 三个操作为 39/82/128 µs，原文 EqS 为 12,471，AT 为 488/1,027/1,597 eSlice·ms（表 IV，PDF 第 13 页）。

[本地全文](2025/2025-UnifiedRTL.pdf) · [来源](https://ieeexplore.ieee.org/document/10949843/)

原文性能表及引用表出现于 PDF 第 5, 6, 12, 13, 14 页。

## 版本关系与核对状态

- TC 2025 统一 RTL 期刊稿已通过准确 IEEE 文献号补齐。原机构入口曾返回 HTTP 403，最终来源为 IEEE Xplore。
- Deshpande 的 2022/1183、HLS 的 2022/1425 预印本和后续出版稿按同一研究工作处理。采样器的 2309.16493 使用最新 v3。PHOENIX 的 2025/601 和 NIST ANDROMEDA 报告技术关联，分别保留。SparseParallel 的 2025/2003 下载稿为 2026 修订稿。
- OptHQC 全文属于 CPU 软件优化，保留为相关背景。Soft-Decision RS 论文修改码参数，其解密结果需标明算法变体。
- 与实现有关的 FPGA 功耗攻击论文仍需进一步扩展独立索引，当前防护集合包括掩码实现和并行伪操作乘法器。

## 文件校验

manifest.json 记录每份 PDF 的页数、SHA-256 和相对路径。PDF 从出版方、作者稿或公开预印本取得。下载版本可能附有机构授权水印，使用及转发遵循原出版条件。
