# HQC v5.1 单时钟整机分析

基线为 `at10/rtl/sources.f` 选中的 `hqc_kem_top`，源码哈希见 [baseline-sha256.json](baseline-sha256.json)。以下面积和时序均使用这一次整机布线结果。

| 操作 | C 模型的数据依赖 | RTL 对应步骤 | 100 组内部提交 / 外部发布周期 |
| --- | --- | --- | ---: |
| KeyGen | 从种子派生子种子，按顺序采样 y、x，生成 h，计算 s=x+h·y | `u_seed`、共享 sponge、Support1、八路乘法与公钥写回 | 1944 / 2000 |
| Encaps | H(ek)，G(H(ek),m,salt)，生成 r1、r2、e；计算 u=h·r2+r1 和 v=Encode(m)+s·r2+e（按规范截取长度） | 同一乘法器分时计算两次，编码器与向量写回由 `u_seq` 调度 | 4958 / 5000 |
| Decaps | 从种子重建密钥，解密并用 RM、RS 恢复消息，重加密，比较密文并选择共享密钥或 J 派生的拒绝密钥 | 复用密钥重建和加密数据通路，译码后执行 FO；有效和拒绝各 100 次 | 7981 / 8000 |

来源：[KEM C 模型](../../latest/c_ref/model_v51/src/common/hqc-kem.c)、[PKE C 模型](../../latest/c_ref/model_v51/src/ref/hqc.c)、[RTL 调度器](../rtl/kem/hqc_kem_seq_fast.v)、[百组回归](../simulation-baseline.txt)。观测到的三个发布等待量合计仅 117 拍，占 15,000 拍的 0.78%。仅缩短发布等待达不到 10% 改善，还需要保证最坏输入有足够余量。

| 布线实例 | 总 LUT | FF | BRAM36 等效 | 对 TC 面积的 LUT 侧贡献（取整前） |
| --- | ---: | ---: | ---: | ---: |
| 完整顶层 | 35956 | 21986 | 40 | 17469 |
| `u_mem`（含 `u_vectors`） | 2417 | 1798 | 32 | 7388.25 |
| `u_sponge` | 10072 | 4620 | 0 | 2518 |
| `u_mul` | 9300 | 2528 | 2 | 2749 |
| `u_sampler` | 3261 | 736 | 2.5 | 1345.25 |

其中列出的子实例互不包含，未列出的其余实例已经计入顶层。总面积为 17,469 TC eSlice。150 MHz 约束下 WNS −2.819 ns，TNS −8442.630 ns，9431 个 setup 违例端点。最差路径由 `u_sampler` 高半 bitmap RAM 经重复检测、ready 和控制逻辑到 `hash_ek_q_reg[165]/CE`，数据路径 9.131 ns，布线占 5.909 ns。该约束下不能报告实际可用 AT。[面积](../build/ooc_area_hier.rpt) · [时序](../build/ooc_timing.rpt)

在 15,000 周期和 150 MHz **时序收敛**的条件下，10% 目标允许的最大整数面积为 11,554 eSlice。保持现有面积则需要至少 226.78 MHz。单独调整 GF256 不具备这个量级的收益。向量库已有八 bank 并行读取、标量访问与辅助读复用。第一轮改变浅而宽的向量 RAM 的物理映射，比较节省的 BRAM 等效面积和新增 LUT，再评估整机布线拥塞及关键路径。该实验沿用同一端口、数据、等待周期与时钟，不改变算法。运行入口见 [vector_store/run.py](../experiments/vector_store/run.py)。

参考关系：Zhang Table IV 采用共享寄存器组与重叠调度减少稠密操作数副本和中间缓存，TC 2025 Table III 将计算、交叉互连和 SRAM 分开报告，SAC Table 10 则揭示数据通路加宽后的频率、面积及时间折中。这三种结果均不能直接替代本工程向量存储端口并发和 RAM 类型的实测。全目录的自动页码筛查见 [paper-methods.md](paper-methods.md)，其余论文的方法归属仍需逐篇核对。

固定周期的未决条件是 KeyGen 及 Decaps 重建共用的 Support1。参考模型仅在 24 位候选低于阈值且模约简后的索引未重复时推进计数；循环没有明确的最大抽取数。硬件发布计数器到期后仍等待运算提交。因此 KAT 等长不能作为所有种子最坏周期的证明。改为固定候选预算并截断、填充或重采样会改变部分输入的功能或接口，不能直接用于满足原版 KEM 的验收。[参考采样代码](../../latest/c_ref/model_v51/src/ref/vector.c:76) · [RTL](../rtl/shared/sampler/hqc_sampler_fast.v)

## 从算法到当前实例的周期证据

以顶层传入的参数为准，HQC-1 的 n 为 17669，秘密向量权重为 67，加密随机向量权重为 76。KeyGen 和解封装的密钥重建顺序抽取 y 和 x，两个向量共用同一秘密 XOF 字节流。v5.1 规范第 3.3 节的 SampleSupport1 逐个消耗三字节候选，阈值拒绝和重复拒绝都回到循环入口。加密的 SampleSupport2 则可按公开权重确定随机字数。把旧版固定权重算法换入密钥生成会改变种子与公钥的对应关系。[HQC v5.1 官方规范](https://pqc-hqc.org/doc/hqc_specifications_v5.1.pdf#page=17) · [顶层参数](../rtl/kem/hqc_kem_top.v) · [C 加密调用顺序](../../latest/c_ref/model_v51/src/ref/hqc.c)

100 个实际 KeyGen 输入中，y 消耗 201–204 字节，在第 273–275 拍完成。x 消耗 201–207 字节，在第 709–713 拍完成。等待其他并行任务掩盖了这些差异。RTL 在顶层用 0 驱动采样器的 `rand_last`，发布计数器在到期处饱和，发布还要求状态为 17 且待写结果均已提交。要证明全输入固定周期，必须给出真实种子经 SHAKE 可达的最大消耗量及其到提交点的周期界。任意注入的字节流可以检验握手，不能直接认定为一个真实种子。[百组记录](../simulation-baseline.txt) · [调度与发布](../rtl/kem/hqc_kem_seq_fast.v)

基线用第 0 组 C 向量打开测试台的 `+profile`。Encaps 中乘法器忙 3,082 拍，采样器忙 1,304 拍，二者重叠 1,069 拍，故两者至少一个忙的时间为 3,317 拍。该向量的 Decaps 重建到第 1,945 拍进入状态 50，拒绝哈希在第 4,143 拍完成，译码消息在第 4,610 拍就绪。重加密第一个乘积在第 4,894 拍启动，第 6,289 拍出现 u 的首次预览。有效与拒绝密文的这四个后续事件同拍。单独缩短拒绝哈希仍要等待译码消息。[封装记录](../build/profile_encaps_at10.log) · [解封装记录](../build/profile_decaps_at10.log)

## 关键路径的候选修改

| 实验目录（位于 build/） | 对上一个候选的改动 | 验证对象 |
| --- | --- | --- |
| vector_lutram | 八个向量 bank 改用分布式 RAM | BRAM36 等效数、含 LUTRAM 的整机面积、读返回时序 |
| vector_lutram_ready | 在状态 1、6、18、19、20、49、61 的常就绪消费者局部检查 valid | 哈希使能是否仍出现在采样位图最差路径 |
| vector_lutram_ready_sampler | 两个采样位图半区和索引 RAM 也改用分布式 RAM | 采样位图读时延、整机频率和净面积 |

状态 1、6、18、19、49、61 的默认 ready 为 1。可能覆盖它的 replay 只在 20、21、24、25、29、30 或预填状态中生效。状态 20 在 replay 时也将 ready 置 1。并行拒绝哈希只会把 ready 置 1，测试停顿只作用于 2 和 4。因此对所列七个状态，局部检查 valid 与原握手等价；通用 sponge 接口仍保留完整背压。[候选生成及运行脚本](../experiments/vector_store/run.py)

**向量 RAM 单项整机布线**。52,980 个可布线网络全部完成，零布线错误。顶层 39,175 LUT（其中 5,668 LUTRAM、4 SRL）、23,173 FF、7 个 RAMB36、2 个 RAMB18、0 DSP。向量库使用 4,096 个存储 LUT。相对基线，顶层增加 3,219 LUT，节省 32 块 BRAM36，TC 面积从 17,469 降至 11,490 eSlice，下降 34.23%。在 15,000 拍下，达标频率至少为 149.159 MHz。6.667 ns 布线的 WNS −2.766 ns、TNS −8476.007 ns、WHS +0.034 ns，建立时间仍然违例。最差路径由采样器高半位图到 `enc_msg_beat_q_reg[1]_rep__1/D`，数据路径 9.271 ns，其中布线 5.770 ns。后续版本继续针对这个控制路径。[面积](../build/vector_lutram/build/ooc_area_hier.rpt) · [时序](../build/vector_lutram/build/ooc_timing.rpt) · [布线](../build/vector_lutram/build/ooc_route.rpt)

该版本 100 组 C 向量全部通过，KG/E/D 分别固定发布于 2,000/5,000/8,000 拍，100 组 FO 拒绝也为 8,000 拍。基线的独立六组译码压力回归通过，包含两组可纠正、四组不可纠正输入。[向量 RAM 回归](../build/vector_lutram/simulate.txt) · [基线译码压力回归](../build/decoder_stress_baseline.log)

**局部哈希握手整机布线**。第二版使用 39,414 LUT、23,191 FF、8 BRAM36 等效、0 DSP，即 11,550 eSlice。相对只改向量 RAM 的版本增加 60 eSlice，6.667 ns 的 WNS 改善 0.401 ns 至 −2.365 ns，WHS 为 +0.057 ns。最差路径从采样位图经 `s1_last_commit` 到共享 sponge 的 `joiner/rd_slot_reg/D`，说明局部使能修改移除了原哈希寄存器的最差路径，剩余延迟仍与采样器背压有关。100 组 KAT 和 100 组拒绝均通过。两版 `synth_design` 分别耗时 6 分 03 秒和 10 分 13 秒，启动至出最终报告分别 17 分 40 秒和 20 分 03 秒（并发运行环境）。[面积](../build/vector_lutram_ready/build/ooc_area_hier.rpt) · [时序](../build/vector_lutram_ready/build/ooc_timing.rpt) · [仿真](../build/vector_lutram_ready/simulate.txt)

支持位置的最后一次判定也是可独立验证的时序瓶颈。实验开关 `--last-slot` 在只剩一个位置时先等待位图结果，若拒绝则继续读原始流。对最后一项前连续拒绝 0、1、9、50 次的定向输入，两版均返回相同的 67 个索引，分别消耗 201、204、228、351 字节。原版采样耗时 156、161、175、270 拍，关闭末位置预取后为 156、162、185、319 拍。它解除位图到 ready 的当拍依赖，但会增加长拒绝序列的服务时间。该实验使用构造的采样字节流，以检查完整性及吞吐。[测试入口](../experiments/vector_store/tb_sampler_tail.sv) · [原预取](../build/vector_lutram_ready_sampler/tail_regression/tail.log) · [关闭末位置预取](../build/vector_lutram_ready_sampler_lastslot/tail_regression/tail.log)

## 布线收敛点与采样边界

第三版把采样存储也映射到 LUTRAM。最终顶层 39,928 LUT、23,313 FF、5 RAMB36、1 RAMB18、0 DSP，等效面积 **11,148 eSlice**。6.667 ns 约束的 WNS 为 −1.564 ns。对同一份 routed.dcp 重新计时，9.000 ns 的 WNS 为 −0.016 ns，9.032 ns 的 WNS/WHS/WPWS 为 +0.000/+0.050/+3.466 ns，所有端点通过。KAT 测得 15,000 拍，对应 **1,510.33104 eSlice·ms**。采用正建立裕量的 9.040 ns 点则为 1,511.6688。两点均为器件内部 OOC 静态时序，板级 I/O 延迟未约束。[面积](../build/vector_lutram_ready_sampler/build/ooc_area_hier.rpt) · [9.032 ns 时序](../build/vector_lutram_ready_sampler/build/routed_09032ps_timing.rpt) · [百组回归](../build/vector_lutram_ready_sampler/simulate.txt)

单看 6.667 ns 的最差路径会漏掉 RS 译码瓶颈。该约束下最差路径从 sponge 的挤出 lane 选择到采样模约简的和寄存器；在 9.000 ns 下，限制频率的是 RS 基变换状态机经操作数选择到第 1 个共享 GF 乘法器的下降沿寄存器，路径只得到半个周期。候选 `--gf-input` 在同一个下降沿采样两个 8 位操作数，再组合计算乘积，保持上层看到的采样时刻。[半周期路径](../build/vector_lutram_ready_sampler/build/routed_09000ps_timing.rpt)

| 同一组 15,000 拍期限的候选 | TC eSlice | 已验证周期 ns | WNS / WHS ns | 总 AT，eSlice·ms |
| --- | ---: | ---: | ---: | ---: |
| [采样与向量分布式 RAM](../build/vector_lutram_ready_sampler/build/routed_09032ps_timing.rpt) | 11,148 | 9.032 | 0.000 / 0.050 | 1,510.3310 |
| [取消末位置预取](../build/vector_lutram_ready_sampler_lastslot/build/routed_08640ps_timing.rpt) | 11,053 | 8.640 | 0.005 / 0.065 | 1,432.4688 |
| [GF 乘法器寄存输入](../build/vector_lutram_ready_sampler_gfinput/build/routed_08340ps_timing.rpt) | 11,056 | 8.340 | 0.004 / 0.060 | 1,383.1056 |

每行从同一候选的整机布线面积和该网表的静态时序计算，工作点取已检查通过的周期。后两行各自以第三版为起点，仅修改表中所列部件，均通过百组整机 KAT。GF 修改的 15,000 拍候选距目标仍需下降 16.46%。[面积与时序复算程序](../experiments/vector_store/report.py)

**Y 抽取预算与共享 XOF**。上游测试台的旧断言要求 202 次 Y 候选后在第 573 拍启动 X。当前基线实际在该测试台的第 841 拍启动，源码中的旧窗口不能直接用来证明这个版本。独立的 KeyGen 诊断只替换采样字节，保留真实的 SHAKE 就绪、换块与背压，固定 X 为 67 次尝试。Y 用 90、100、125、140、202 次尝试时，分别在第 2,000、2,000、2,056、2,090、2,229 拍对外发布。这些输入构造在采样器接口，未证明存在对应的真实主种子。[旧断言复跑](../build/baseline_y_202.log) · [整机诊断记录](../build/keygen_budget_probe.log) · [诊断入口](../experiments/vector_store/tb_keygen_budget.sv)

共享 Keccak 原先先算两个秘密块，再连续算公开向量 h。实验 `--refill` 在 Y 已无输入时允许在公开置换块边界交换当前与已保存的 1,600 位状态，计算一个秘密块后恢复 h。对 125、140 次尝试，发布均恢复至 2,000 拍；202 次降至 2,076 拍，仍会超时。独立 SHAKE256 测试覆盖 8 次上下文往返，204 个 64 位秘密字和 139 个 128 位公开向量字均与标准库逐字一致。该实验改善了一部分长尾，未取得全种子期限保证或该配置的整机布线成绩。[同输入发布周期](../build/vector_lutram_ready_sampler_refill/build/keygen_budget_probe.log) · [双流比对日志](../build/vector_lutram_ready_sampler_refill/build/join_refill.log)

## 论文与适用条件

| 原文 | 作者实现的方法 | 在当前 HQC-1 整机中怎样检验 |
| --- | --- | --- |
| [Zhang，摘要及 Table IV](../../mian/2026/2026-Zhang-TVLSI.pdf) | PSM 共用两种采样模式，PPAM 以共享寄存器组支持四路加法和乘法，跨模块重叠调度 | 八个宽 bank 已承担多类访问。先测量替换物理存储的成本，修改端口数时需检查并发读回和乘法完成时间。论文 FNB 的用途还要和 v5.1 的种子映射对齐。 |
| [SAC，Table 4、10](../../mian/2026/2026-SAC.pdf) | 用可配置数据通路宽度调节并行度，分别报告乘法器和整机结果 | 每个稀疏项需要扫描的稠密块数随宽度下降，读口、移位和归并成本随宽度变化。用 C 环乘积和 139 字整机输出检验边界，再测布线。 |
| [TC，Table III、IV](../../mian/2025/2025-UnifiedRTL.pdf) | 提供面向协议角色及完整 KEM 的不同配置，以资源折算面积 | 本工程以完整 KEM 为比较边界，采样、Keccak、乘法和存储各共享实例只计一次。 |
| [LOCS，PDF 第 1 页](../../mian/2023/2023-LOCS.pdf#page=1) | 用改写的 Fisher–Yates 设计算法和固定时间采样硬件 | 对加密 Support2，可验证每个候选映射和反向去重的输出。直接替换 KeyGen Support1 不能保证同种子产生相同的 y 和 x。 |
| [FastDesign，PDF 第 1 页](../../mian/2023/2023-FastDesign.pdf#page=1) | 稀疏乘法降延迟，RS 采用 ePIBM，RM 采用 FHT | 第 0 个 Decaps 的消息在第 4,610 拍就绪，晚于拒绝哈希 467 拍。若改译码，需测从残差读入至恢复消息的总延迟，再测重加密是否随之前移。 |
| [轮内流水 Keccak，PDF 第 1 页](../../mian/references/HASH/R016-2020.pdf#page=1) | 将一轮划成两级或三级流水，并评估 Spartan-7 上的置换吞吐 | 本设计的连续轮存在状态反馈。需要同时测单条 XOF 流的延迟和两条流交错的收益，并计入保存第二份状态的成本。 |
| [可配置 Keccak，PDF 第 1 页](../../mian/references/HASH/R022-2023.pdf#page=1) | 共享 sponge 可调整 rate、capacity、轮数及挤出长度 | HQC 中域标识、填充和轮数由规范决定。适用方向是吸收与挤出的控制共享，评价指标为实际消息长度下的整机周期。 |
| [流水 Hadamard，PDF 第 1 页](../../mian/references/RM/R062-2008.pdf#page=1) | 用长度 4、8、16 的流水变换构造更长的 Hadamard 变换 | 可在 RM 前段比较小基数蝶形复用和现有 8 路流处理。还要计入输入重排、重数合并、取峰值及交给 RS 的最后一个符号。 |
