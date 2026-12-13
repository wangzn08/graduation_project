# 四抽头 512 位单时钟环乘

候选以工程中 `firmem` 的直接型稀疏 FIR 为起点。原实验源文件为 `latest/build/arch_trials/firmem/run/candidate.sv`，以 LF 规范化后的 SHA-256 为 `cd232c5582b4704fbc363f9b38e331585d4d74abdc8bcf1e2611b1326965ef3b`。本目录保存独立的[四抽头源码](rtl/shared/multiplier/hqc_mul_fir_wide.v)，后续复现不依赖原实验的构建目录。

输入仍是每拍最多 8 个 128 位 bank。四个抽头各保存一份稠密输入以便独立寻址，对同一个 512 位输出块每拍处理四个稀疏位置。35 个输出块覆盖 17,669 位，环尾保持原来的 5 位掩码。输出沿用 139 字预告、连续传输和常驻结果读回。每个抽头读独立位置需要复制存储和移位电路，净收益必须用整机布线核算。

当计算完足够的块以维持连续 139 字发送时，乘法器还检查消费者是否准备好。KeyGen 与解密乘积按可用性发送，封装和重加密等到调度状态 36 具备消费条件。该检查避免在重加密尚未开始比较时丢失 u 的第一个结果字。首组 C 向量中，沿用权重 76 的旧固定启动等待会在第 4,944 / 6,630 拍提交 Encaps / Decaps，改用消费条件后为 4,096 / 5,882 拍；KeyGen 为 1,220 拍。[前版单组仿真](../../build/vector_lutram_ready_sampler_widefir/smoke.txt) · [消费条件单组仿真](../../build/vector_lutram_ready_sampler_widefir/consumer_smoke.txt)

Zhang 在 PDF 第 6–7 页给出的四路 PPAM 用同一读口和共享寄存器组驱动四个移位器。本实验按输出块聚合，读地址由各个稀疏位置决定，四个抽头的存储开销需单独观察。SAC 在 PDF 第 11–12 页将粗旋转交给地址生成，细旋转使用桶形移位器，并指出宽移位网络限制频率。[Zhang 原文](../../../mian/2026/2026-Zhang-TVLSI.pdf#page=6) · [SAC 原文](../../../mian/2026/2026-SAC.pdf#page=11)

组合候选的编译入口由下列命令生成，位于 `build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/rtl/sources.f`。综合、仿真和诊断都使用同一份 RTL。实验的公开期限是 1,400 / 4,150 / 6,100 拍，总计 11,650 拍。使用相同消息和密文比较完整操作，补流只在 Y 取字受阻时发生。

```powershell
$env:VIVADO_HOME='E:/vivado/Vivado/2022.2'
$flags=@('--specialize-ready','--sampler-lutram','--refill','--gf-input','--wide-fir','--short-calendar')
python at10/experiments/vector_store/run.py prepare @flags
python at10/experiments/vector_store/run.py simulate @flags
python at10/experiments/vector_store/run.py route @flags
$trial='at10/build/vector_lutram_ready_sampler_refill_gfinput_widefir_short'
python at10/experiments/vector_store/report.py $trial
python at10/experiments/vector_store/diagnose.py $trial keygen-budget
python at10/experiments/vector_store/diagnose.py $trial join-refill
python at10/experiments/vector_store/diagnose.py $trial decoder-stress
python at10/experiments/vector_store/diagnose.py $trial support2-stress
```

在 Y 为 202 次尝试、X 为 67 次的构造测试中，该候选第 1,352 拍内部提交，第 1,400 拍发布。把 Y 增至 300 次时发布推迟到第 1,573 拍。这是采样器接口上的有限期限反例。其与真实主种子的可达关系仍未证明。[定向周期记录](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/build/keygen-budget.log)

100 组完整 C 向量均通过，KeyGen、Encaps、有效及拒绝 Decaps 的内部提交分别为 1,220、4,096、5,882、5,882 拍，对外发布分别为 1,400、4,150、6,100、6,100 拍。六组 RS-RM 压力向量覆盖两组可纠正、四组不可纠正数据，两组加密 Support2 极端输入也通过。Support2 检查的内部提交基准由本版正常 C 向量实测取得，沿用原测试的 228 个索引、控制和发布检查。跨密钥的相同密文测试两次发布同拍。[百组 KAT](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/simulate.txt) · [译码](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/build/decoder-stress.log) · [Support2](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/build/support2-stress.log) · [相同密文](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/build/shared_ct_at10.log)

候选开关 `--serial-result` 复用工程已有的块间串行写回方法。每个 512 位部分和分四拍写入一个 128 位结果 RAM，与下一块的计算重叠。对较小的权重，每块至少保留四拍，防止覆盖待写数据。对 KEM 的 67 和 76，两块结果间分别有 17 和 19 拍。加入这个开关后，生成的 `rtl/sources.f` 会包含[串行写回模块](rtl/shared/multiplier/hqc_fir_result_store.v)，实验目标目录增加 `_serial` 后缀。[单组端到端测试](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial/smoke.txt)

四抽头并行写回版本已完成整机布线。顶层 47,948 LUT、30,581 FF、3 RAMB36、1 RAMB18、0 DSP，折合 12,729 eSlice。乘法器自身占 18,288 LUT，包括 3,504 个存储 LUT。6.667 ns 时 WNS 为 −1.825 ns；同一网表在 9.080 ns 时全部内部时序检查通过，WNS/WHS 为 +0.004/+0.061 ns。按 11,650 拍计算，总 AT 为 **1,346.499078 eSlice·ms**。逐项 KG/E/D 为 161.8110、479.6542、705.0339。达成总目标还需降低 14.19%。[资源与源码哈希](../../docs/fir-wide-routed.json) · [整机面积](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/build/ooc_area_hier.rpt) · [9.080 ns 时序](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/build/routed_09080ps_timing.rpt)

## 三个 Support2 支撑集复用反向扫描器

工程早期的 `joint_public_support2` 已尝试让三个支撑集共用扫描器。它保留候选和纠正标志，按公开地址逐行展开。AT10 沿用了扫描复用，改成在索引提交时按其数值寻址写入位图，省去单独展开的等待。两者对内部访存地址的要求不同，本轮验证范围是算法输出、对外周期和单时钟 AT。[早期整机实验与数据](../../docs/upstream/research/hqc51-fixed-cycle-architecture.md#shared-support2-kem-screen)

封装和 FO 重加密各生成 r2、e、r1，权重均为 76。旧调度的 r2 走并行范围映射和反向扫描，e 与 r1 走串行乘法和位图查重。将 e 和 r1 也交给原 r2 扫描器，按降序每拍提交一个确定的位置，同时将该位置写入稠密向量。r2 保留原来的乘法器索引接口。独立位图版将每 128 位分为一行，以有效位区分本次采样写入的行。共享位图版复用秘密采样器的两组 64 位存储，连续更新同一半行时前递上一次写入的值。[扫描器接线](../vector_store/scan_dense.py) · [独立位图](rtl/shared/sampler/hqc_scan_dense.v)

| 封装阶段 | 原耗时（拍） | 共用扫描器（拍） |
| --- | ---: | ---: |
| r2 | 234 | 234 |
| e | 536 | 230 |
| r1 | 536 | 230 |

两处各节省 306 拍，封装的内部提交从 4,096 提前至 3,484 拍，解封装从 5,882 提前至 5,270 拍。保留与上一候选近似的发布余量，设置 KeyGen、Encaps、Decaps 为 1,400、3,540、5,490 拍，总计 **10,430 拍**。独立位图版 100 组 C 向量通过，包含 100 次有效和 100 次拒绝解封装。100 次封装还逐项核对了 22,800 个位置、13,800 个 e 向量字和 13,900 个 r1 向量字。两个构造的 Support2 极端输入、六组译码压力向量、相同密文搭配两把密钥的发布检查也已通过。秘密取样期限仍受前述长尾影响。[旧阶段日志](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short/build/support2-stress.log) · [新阶段日志](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan/build/support2-stress.log) · [百组整机回归](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan/simulate.txt) · [索引和位图比对](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan/build/dense-oracle.log) · [跨密钥检查](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan/build/shared-ct.log)

在上面的四抽头命令中追加 `--serial-result --tail-at-ram --scan-dense` 可生成独立位图版，再加 `--shared-bitmap` 可生成共享位图版。逐项核对入口为 `diagnose.py <候选目录> dense-oracle`，跨密钥检查为 `diagnose.py <候选目录> shared-ct`。

### 11,650 拍的整机时序对照

在更换 Support2 前，保持 11,650 拍的三个独立整机候选提供了时序对照，各通过百组完整 KAT。串行写回版面积 12,361 eSlice，9.500 ns 建立裕量 −0.017 ns，10.000 ns 通过。将向量尾标志寄存到写 RAM 时应用后，面积为 12,427 eSlice，9.234 ns 通过，总 AT 为 1,336.8482。再将 GF 乘法中 B 的线性映射移至下降沿之前，面积增至 12,547 eSlice，8.617 ns 的 WNS/WHS 为 0.000/+0.053 ns，总 AT 为 1,259.5689。这个点的 KG/E/D 分项为 151.3645/448.6876/659.5167 eSlice·ms。[串行写回](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial/build/routed_09500ps_timing.rpt) · [尾标志](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail/build/routed_09234ps_timing.rpt) · [GF 线性映射布线](../../build/vector_lutram_ready_sampler_refill_gflinear_widefir_short_serial_tail/build/routed_08617ps_timing.rpt)

### 周期结论的适用范围

Support2 的反向扫描也有逐位置的对应关系。C 模型先计算 `raw[i] = i + floor(u32[i] × (17669 − i) / 2^32)`。映射电路对 32 位输入分别求 `17669 × u32` 和 `i × u32`，两个乘积都能用 47 位表示。两者相减后取高 15 位，再加 i。每个原始位置都在 [i, 17668] 内。按 i 递减提交时，扫描器用每个槽的重复标志记住它的原值是否等于更早提交的任一值，并把当前正在提交的值用一次旁路比较计入。若命中则输出 i；较大下标的最终值均大于 i，因此这个替代仍唯一。按 i 从 75 至 0 归纳，提交结果与 C 的逐项向后比较一致。[C 模型](../../../latest/c_ref/model_v51/src/ref/vector.c#L114) · [范围映射](../../rtl/shared/sampler/hqc_fast_range_const.v) · [反向扫描](../../rtl/shared/sampler/hqc_support2_public_scan.v)

对固定的输入握手序列，Support2 扫描器的状态转移只读 `start`、输入有效信号、范围映射的流水有效信号和循环计数器。候选位置及冲突标志只参与组装 `selected_q`。每轮读 76 个 32 位随机字，随后从位置 75 逆序提交到 0，每个提交占一拍。两种稠密存储均能每拍接收一个位置，没有满或重试信号接回扫描器。因此改变随机字在这里不会改变完成时间。r2 与 e/r1 的四拍之差来自它们的供数日程。[扫描状态机](../../rtl/shared/sampler/hqc_support2_public_scan.v) · [新旧阶段测量](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan/build/support2-stress.log)

KeyGen 和 Decaps 密钥重建使用 SampleSupport1。给定主种子时 C 算法与硬件需要从规定的 SHAKE 流选取同样的前 67 个合格且互异的位置。在现有字节流接口上，保持 X 为 67 次尝试、将 Y 改为 300 次，会使 KeyGen 第 1,573 拍才发布；目前未证明这个流对应某个合法主种子，也未证明所有合法种子都落入 1,400 拍预算。无条件固定发布仍是开放项。[同版预算实验](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan/build/keygen-budget.log) · [HQC v5.1 规范 §3.3](https://pqc-hqc.org/doc/hqc_specifications_v5.1.pdf#page=17)

## RS 根判定和本地随机流回放

共用原采样器位图的首版在 8.523 ns 闭合，总 AT 为 1,135.0100。独立位图版的秘密采样器和新增稠密位图分别占 556 与 658 个存储 LUT，共用版的采样器占 1,588 个。多个 RTL 读写分支映射成了更多物理存储，仍需以顶层报告比较。候选 `--single-bitmap-port` 先选出每半行的读写地址，再各使用一次数组读写表达式。[独立位图资源](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan/build/ooc_area_hier.rpt) · [共用位图资源](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan_shared/build/ooc_area_hier.rpt)

在共用位图上同时启用 `--last-slot --root-pipeline` 后，百组 KAT 与六组译码压力测试通过，三种操作发布周期不变；结果反映两项修改的合计影响。整机使用 12,631 eSlice，8.413 ns 下 WNS/WHS 为 +0.003/+0.066 ns，按 10,430 拍得到 1,108.3398 eSlice·ms。在 8.500 ns 下也达到目标，WNS 为 +0.046 ns，总 AT 为 1,119.8013。[资源、工作点与源码](../../docs/rs-roots-routed.json) · [六组译码压力测试](../../build/vector_lutram_ready_sampler_lastslot_refill_gfinput_widefir_short_serial_tail_scan_shared_roots/build/decoder-stress.log)

先前的整机布线中，限制频率的路径包括 RS 共享乘法器的下降沿到根计数或奇异标志的上升沿。`--root-pipeline` 在根搜索状态 3 的上升沿保存两个根求值、对应导数零标志和位置对编号，下一拍更新根数、掩码与奇异标志。相邻根判定之间有七次域多项式求值，最后一对根的掩码要到之后的恢复状态 5 才读取，因此提交和译码输出的日程保持一致。[8.523 ns 整机时序](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan_shared/build/routed_08523ps_timing.rpt) · [RS 修改](../vector_store/root_pipeline.py)

`--local-replay` 将 114 个 64 位随机字保存在本地 LUTRAM，按原握手顺序提供给扫描器。重加密直送 r2 的 38 字前缀仍只被扫描一次。三个 Support2 阶段实测各用 158 拍，发布日程为 **1,400/3,400/5,370**，总计 10,170 拍。100 组端到端向量分别在 1,220/3,340/5,150 拍内部提交，有效与拒绝解封装发布同拍。独立检查还覆盖每组 228 个索引、两个稠密输出和最后一个有效字的高位。组合采样诊断在 (Y,X)=(202,202) 时按 1,400 拍发布，在 (67,300) 时推迟到 1,522 拍。该表征使用构造输入，未改变种子算法。[回放 RTL](rtl/shared/sampler/hqc_rand_replay_local.v) · [百组整机结果](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan_shared_roots_local/simulate.txt) · [Support2 分阶段周期](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan_shared_roots_local/build/support2-stress.log) · [组合预算](../../build/vector_lutram_ready_sampler_refill_gfinput_widefir_short_serial_tail_scan_shared_roots_local/build/combined-budget.log)

| 整机布线候选 | eSlice | 收敛周期 ns | KG/E/D 发布拍数（百组） | 总 AT（eSlice·ms） |
| --- | ---: | ---: | --- | ---: |
| [共用位图](../../docs/support2-shared-routed.json) | 12,768 | 8.523 | 1400/3540/5490 | 1,135.0100 |
| [根判定流水和末位置策略](../../docs/rs-roots-routed.json) | 12,631 | 8.413 | 1400/3540/5490 | 1,108.3398 |
| [根判定流水与本地回放](../../docs/local-replay-routed.json) | 12,665 | 8.304 | 1400/3400/5370 | 1,069.5805 |
| [本地回放、单端口位图和 GF 线性级寄存](../../docs/bitmap-port-routed.json) | 12,404 | 8.163 | 1400/3400/5370 | 1,029.7517 |

后两行使用相同的随机流回放与发布日程，最后一行同时改变位图端口和 GF 寄存位置。面积减少 261 eSlice，收敛时钟周期缩短 0.141 ns。[采样周期核验范围](../seed_bound/README.md)
