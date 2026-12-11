# HQC-128 Fast RTL / Vivado 工程

本目录是面向 `xc7a200tfbg484-3` 的 Vivado 2022.2 工程。生产顶层为
`hqc_kem_top`，固定使用 HQC-128、`P=2`、128-bit 稠密多项式字和八路稀疏
索引。算法结果只以本仓库当前官方 C 实现生成的向量为准；`project_v2` 不在
生产 filelist 中。

> `project_v1.xpr` 是受版本管理的工程壳，不是生产 source set 的真值来源。不要在
> 未刷新时直接双击打开它。传统工程流程使用 `scripts/run_vivado.ps1`；需要 GUI
> 时先执行 `scripts/run_vivado.ps1 -SetupOnly -Top hqc_kem_top`，再打开 `.xpr`。
> setup 会重建 source set，随后 provenance guard 会核对 setup 脚本 SHA、顶层和
> 20 个 fast RTL 文件。Vivado 造成的 `.xpr` 改动属于生成状态，不提交到 Git。

## 独立 RS–RM 研究实验

2026-11-18 整机接入试验已完成：通过独立 `HQC_CODEC_HYBRID` 开关接入，
10 组完整 KEM / FO 拒绝回归通过。综合结果为 26820 LUT、15083 FF、
41 BRAM tile、DSP=0；尚未完成该整机配置的布局布线时序验收。
旧 codec 同配置资源参考为 29151 LUT / 28 BRAM tile，但其当前工作树解封装
回归失败，不能作为功能可信的新性能基线。接口、命令和报告位置详见
[整机接入记录](../docs/research/kem-hybrid-integration.md)。

### 3000 LUT 迭代目标与候选边界

2026-11-18：本轮目标是完整独立编解码器布线后不超过 3000 LUT、
同一测试边界下解码不超过 1300 周期，并在 8 ns OOC 时钟下同时满足
setup/hold，DSP=0。基准为 4861 LUT / 1293 周期；已验收中间版本为
3993 LUT / 1300 周期。未通过物理门禁的候选不能替换已验收版本。

**最新物理结果：混合调度版 `codec_aligned_hybrid_v1/postopt` 为 2909 LUT、
2154 FF、6 RAMB36 + 22 RAMB18、DSP=0，编码 326 / 解码 1300 周期。**
125 MHz 下 WNS=+0.001 ns、TNS=0、WHS=+0.073 ns、THS=0；必须包含
`AggressiveExplore` 布线后优化步骤。较 4861-LUT 基准减少 40.16% LUT，
解码增加 7 周期（0.54%），并非速度优化。+0.001 ns 只有 1 ps 裕量，
属于当前固定实现下的窄裕量收敛，不表示集成、重新布局或板级签核后仍能通过。

`codec_table_v1` 已达到 2882 routed LUT，但 WNS=-0.263 ns，尚未达标。
`codec_aligned_v1` 布线后优化为 2944 LUT、WNS=-0.321 ns，也未达标。
两者均使用 6 RAMB36 + 22 RAMB18，即 17 个 BRAM tile；基准仅用
1 RAMB18。因此这是以 BRAM 换 LUT，不能宣称总资源或 ASIC 面积同比下降。
详细试验表位于 `docs/research/codec-3000-streaming-experiments.md`。

当前独立候选源清单是 `scripts/codec_aligned_sources.f`；显式 one-hot
对照使用 `scripts/codec_aligned_onehot_sources.f`，两者互斥编译，均不进入
生产 KEM filelist。候选各模块用途如下：

| 源文件 | 用途 |
|---|---|
| `hqc_codec_aligned.sv` | 完整编码/解码入口、RM/RS 流控和输出背压 |
| `hqc_codec_encode_only.sv` | 固定 HQC-128 参数的完整 RS/RM 编码 |
| `hqc_rm_stream8_table.sv` | 每周期八点的精确 RM 变换、帧交叠与峰值选择 |
| `hqc_rm_prefix_rom8.sv` | 四点整数量化无损变换的双口查表前级 |
| `hqc_rm_sdf8_registered.sv` | 提前读出的两拍 SDF 延迟级 |
| `hqc_rm_sdf8_small.sv` | 一拍 SDF 延迟级 |
| `hqc_rs_aligned.sv` | RS 前端/恢复交接，共享四路 GF 乘法和一路求逆 |
| `hqc_wb_front_aligned.sv` | 符号队列预取、anchor/basis 阶段仲裁 |
| `hqc_wb_anchor_aligned.sv` | 十六个 anchor 的转换，寄存前完成 bank 对齐 |
| `hqc_wb_basis_scheduled.sv` | 有次数预算的在线 WB 基更新 |
| `hqc_recovery_schedule.sv` | 公开恢复地址与有效掩码的同步调度 ROM |
| `hqc_recovery_schedule_hybrid.sv` | 只将关键 NUM/QUOT 的 12-bit 行地址/掩码拆为小型同步 LUT ROM，其余字段保留 BRAM |
| `hqc_wb_recover_scheduled.sv` | 窄 bank 的分子、精确商、余数验证和消息恢复 |
| `hqc_wb_recover_scheduled_onehot.sv` | 上一模块的显式状态位对照，不可同时导入 |
| `gf256_mul_rom_pair.sv` | 下降沿读取的低/高半字节 GF 乘积 ROM |
| `gf256_mul.sv` / `gf256_inv.sv` | 原组合 GF 乘法参考/局部分支与共享求逆 |

运行候选测试和物理验收：

```powershell
./project_v1/scripts/run_modelsim_codec_aligned.ps1
./project_v1/scripts/run_modelsim_rs_aligned.ps1
./project_v1/scripts/run_modelsim_rs_aligned.ps1 -Stress
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_aligned.tcl
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/audit_codec_aligned.tcl
./project_v1/scripts/verify_codec_aligned.ps1
```

one-hot 对照将运行脚本名中的 `aligned` 换成 `aligned_onehot`，验收命令为
`verify_codec_aligned.ps1 -Onehot`。布线后优化为可选独立步骤
`postopt_codec_aligned[_onehot].tcl`；随后 audit 使用 `-tclargs postopt`，
verify 使用 `-Postopt`。`-tclargs` 必须位于 Vivado 命令所有普通选项之后。
报告分别在 `reports/codec_aligned_v1` 与 `reports/codec_aligned_onehot_v1`，
每个目录保存源码身份、配置、原生层次/时序报告与 DCP。

混合版使用 `scripts/codec_aligned_hybrid_sources.f`，替换调度表并保留显式
one-hot 恢复控制。完整复现和绑定输入身份的命令如下（从 worktree 根目录运行）：

```powershell
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_aligned_hybrid.tcl
./project_v1/scripts/run_codec_aligned_regression.ps1 -Hybrid
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/postopt_codec_aligned_hybrid.tcl
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/audit_codec_aligned_hybrid.tcl -tclargs postopt
./project_v1/scripts/verify_codec_aligned.ps1 -Hybrid -Postopt
```

首次没有 ROM 常量时先运行 `run_modelsim_codec_aligned_hybrid.ps1`。
默认综合/布线脚本因优化前 WNS=-0.129 ns 而返回门禁失败，但保存 DCP；
继续上面的布线后优化和独立验收是必要步骤，不能忽略错误后直接宣称通过。
`run_codec_aligned_regression.ps1` 固定核对运行前后输入哈希；
`verify_codec_aligned.ps1` 核对原生报告、DCP、全部综合源与五项回归证据。
结果位于 `reports/codec_aligned_hybrid_v1/postopt/verification.json`。

候选仍保留有界解码器的显式拒绝契约：100 组完整测试中有 5 组不可纠错
输入的原始返回数据与 C 不同。尚未解决该生产接口差异，也未做完整 KEM
集成或板级 I/O 签核；独立模块结果不能代替整个 HQC 的面积、延迟或安全性。

2026-11-17：以下结果只属于独立编解码器，不是完整 KEM 的更新指标，
未接入生产 filelist，也不替换上面的生产顶层。

| 独立配置 | 解码测试周期 | 布线后 LUT | 125 MHz WNS | DSP |
|---|---:|---:|---:|---:|
| 原始在线求解内核 | 1,598 | 5,831 | +0.018 ns | 0 |
| 次数预算调度内核 | 1,278 | 6,044 | +0.089 ns | 0 |
| 次数预算 + 窄 bank 直接式恢复 | 1,293 | 4,861 | +0.401 ns | 0 |

以上配置使用同样的四路 GF 乘法和一路求逆，测试输入与输出背压相同。
最终方案较原次数预算版本多 15 周期，但减少 19.57% LUT。
编码测试均为 326 周期。最终方案通过 4,900 组独立 RS 验证，以及 100 组编码、
100 组有界距离解码验证；不可纠错输入有 5 组返回数据与原 C 不同，
因此不能直接当成生产替换版本。OOC 仍不包含板级 I/O 时序签核。

```powershell
./project_v1/scripts/run_modelsim_codec_online.ps1 -DirectRecovery
./project_v1/scripts/run_modelsim_rs_online.ps1 -FullCorpus -DirectRecovery
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl -tclargs direct
```

新代码用途：`hqc_codec_online.sv` 负责独立完整编解码流控；
`hqc_codec_encode_only.sv` 仅实现固定参数 RS/RM 编码，避免重复保留旧译码器；
`hqc_wb_basis_ranked.sv` 实现四个私有 bank 的次数预算调度；
`hqc_wb_direct_recover.sv` 用窄 Q/E/F bank、顺序分子存储和点积递推完成恢复；
`hqc_gao_interpolate.sv` 和 `hqc_gao_eea.sv` 分别是离线 Gao 对照的插值和
EEA 求解模块；`hqc_gao_recover.sv` 完成精确除法、余数检查和消息恢复，
`hqc_rs_gao.sv` 负责共享四路 GF 和阶段交接。

完整 Gao 对照已通过 4,900 组 RS 和 100 组编解码测试。相同外层流控和
125 MHz 后布线条件下，它为 1,577 周期、5,372 LUT；最终在线方案为
1,293 周期、4,861 LUT，周期降低 18.01%、LUT 减少 9.51%，面积时间积
降低 25.81%，已满足“至少快 15% 且面积不增”的独立编解码器研究目标。
不是完整 HQC KEM 的指标。详见 [最终验收](../docs/research/rs-direct-recovery-rtl-final.md)。

公平后布线与源码身份验收命令如下；Gao 的初次布线时序门禁可能失败，
但其 checkpoint 会保留，后面的共同后优化及最终门禁必须通过。

```powershell
./project_v1/scripts/run_modelsim_codec_online.ps1 -GaoControl
./project_v1/scripts/run_modelsim_rs_gao.ps1 -FullCorpus
./project_v1/scripts/run_rs_gao_model.ps1 -DirectSchedule
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/synth_codec_online.tcl -tclargs gao
& E:/vivado/Vivado/2022.2/bin/vivado.bat -mode batch -source project_v1/scripts/postopt_codec_controls.tcl -tclargs codec_gao_control codec_online_direct_v3
./project_v1/scripts/verify_codec_comparison.ps1 -RequireIdentity
```

`-DirectRecovery` 会自动选择次数预算内核；不加该开关仍可测试旧实现。
完整复现步骤及端口模型命令见最终验收文档。
编解码脚本自动通过 `generate_module_vectors.ps1` 调用官方 C 生成 100 组输入，
不依赖预先保留的本地 `.mem` 文件；该脚本也可单独生成其他模块向量。

详细记录见 [次数预算 RTL 实验](../docs/research/rs-rank-budget-rtl.md)、
[完整编解码物理基线](../docs/research/codec-online-physical-baseline.md) 和
[未接纳的恢复实验](../docs/research/rs-recovery-rejected-trials.md)。

## 100 MHz OOC 验收

验收版使用交叉编址 L8 乘法器、双路 GF 的 BRAM RS 工作区、16 路 RM
峰值搜索、双拍共享蝶形和融合吸收的 Keccak 状态更新。乘法器的环回响应
使用互斥控制生成宽字，不改变访存地址或流水延迟。

| 项目 | 验收实测 |
|---|---:|
| 布线后 LUT / FF | 27,395 / 13,794 |
| BRAM / DSP | 47 tile / 0 |
| Keygen / Encaps / Decaps 最大周期 | 3,124 / 6,073 / 11,485 |
| FO reject 最大周期 | 11,485 |
| 100 MHz OOC WNS / WHS | +0.087 / +0.059 ns |
| TNS / THS | 0 / 0 ns |
| C KEM / FO | 100 组通过 |

从仓库根目录运行以下命令。面积档位是验收配置的一部分，不可省略。

```powershell
./project_v1/scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -Profile -VendorRam -RunTag dag_e15_wrap_decode
./project_v1/scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Bitmap -AreaOptimized -RunTag dag_e15_wrap_decode
./project_v1/scripts/route_l8_window.ps1 -Variant window_range_fo_shared_rsconst_vector_bitmap_areaopt_dag_e15_wrap_decode -PeriodNs 10 -RunTag 100mhz
```

报告位于 `project_v1/reports/l8_window/kem_window_range_fo_shared_rsconst_vector_bitmap_areaopt_dag_e15_wrap_decode/route_100mhz`。
回退到 `6fb71b9` 可使用相同面积档位获得 27,884 LUT 和 +0.265 ns WNS，
周期不变。默认 GUI run 不等同于上述批处理配置。OOC 未约束板级 I/O，
无 bitstream；这不是板级时序签核。详见
[`task-dag-e15-final-gate.json`](../docs/research/2026-10-21/task-dag-e15-final-gate.json)
及 [迭代记录](../docs/research/2026-10-21/task-dag-execution.md)。

## 当前架构

### 索引、RS、RM 与累加存储修复

索引拷贝改为八 bank 固定单写口，保留四写/八读吞吐；RS 用固定邻接移动
代替并行滑动选数，BM/Z 共用历史寄存器；RM 根据相关值范围收窄 metric 和
峰值记录。这三个修改不增加 KEM 周期，已通过 100 组完整 C KEM/FO 回归。

新增可选 `HQC_BRAM_ACCUM`（脚本 `-BramAccum`）：保留单份交叉编址操作数和
八路运算，将 LUTRAM 累加窗口换成八个单写/同步读 BRAM bank，末尾扫描归并。
使用受支持的 read-first 模式和显式 RAW 转发，真实 Vivado XPM 模型的
120 组乘法/C 对比通过。该选项默认关闭，会增加 BRAM 和少量周期，不能当作
免费性能提升。完整结构、失败试验与最终资源见
`../docs/research/2026-10-21/compact-datapath-repairs.md`。

相同 100 MHz 布线后，原版/不增周期修复版/BRAM 选项分别为
**34,418 / 33,884 / 32,744 LUT**，**43 / 43 / 57 BRAM tile**，DSP 均为 0。
不增周期版最大 keygen/encaps/decaps 周期为 **4401/7835/13887**；
BRAM 选项为 **4470/7975/14094**。两档各 100 组 C KEM/FO 回归通过，
WNS 分别 +0.520/+0.403 ns，TNS=THS=0。仍有 44 项 DRC Warning，
不是板级签核；整机尚未达到两万 LUT。

### E1 精确位图查重实验

`HQC_SAMPLER_BITMAP`（脚本 `-Bitmap`）用精确 membership bitmap 替代
14 路索引扫描副本，同时保留四路同步索引读接口。支持集顺序、拒绝规则和
SHAKE 字节消耗保持不变；没有接入下一阶段的 clear/scatter 融合。
实验默认关闭，仅在当前隔离 worktree 中启用，未覆盖根目录生产版本。

100 组 C 黄金向量的配对 KEM/FO 回归通过。最大周期 keygen/encaps/decaps
从 **4777/8093/14334** 降为 **4401/7835/13887**。相同源码、相同 100 MHz
布线条件下，LUT 从 **34,827 降为 34,418**，BRAM 从 **47 降为 43 tile**，
FF 从 17,111 增为 17,502，DSP=0。WNS=+0.254 ns、WHS=+0.050 ns，
TNS=THS=0；仍有 44 项 DRC Warning，尚非板级签核。

采样器自身综合 LUT 从 1512 增至 1639，主要收益是减少 BRAM 副本和周期，
不是大幅压低 LUT；整机仍未达到两万 LUT 目标。
验证、限制和复现命令见
`../docs/research/2026-10-21/sampler-bitmap-e1.md`。

### S3 128-bit 向量合并流水实验

`HQC_VECTOR_PIPELINE`（脚本 `-VectorPipeline`）使用现有交叉编址 BRAM
的 B 端口连续读取、A 端口写回，流水化封装最终 v 合并与解封装初始
`u*y XOR v`。不增加多项式副本、BRAM 或宽向量选择器；解封装重加密的
v/FO 比较仍沿用原调度，避免三读端口需求。实验默认关闭，根目录生产版未覆盖。

100 组官方 C KEM/FO 配对回归通过，最大周期从 **4777/8367/14608**
变为 **4777/8093/14334**；封装、解封装和拒绝路径逐组均减少 274 周期。
同源码新综合的开关关闭/开启分别为 **35,949/36,261 Total LUT**、
17,087/17,125 FF，均为 47 BRAM tile、0 DSP、0 latch。
这是增加 312 LUT（0.87%）的性能实验，不计为面积优化。
此前 36,234 LUT 属于上一迭代，不能代替本次新对照。详见
`../docs/research/2026-10-08/vector-pipeline-experiment.md`。

相同 100 MHz 布线后，新对照/流水方案为 **34,545/34,825 LUT**，
均为 47 BRAM tile、0 DSP，流水方案 WNS=+0.645 ns、WHS=+0.049 ns、
TNS=THS=0。内部最大延迟为 47.77/80.93/143.34 us，封装/解封装各节省
2.74 us；仍有 44 项既有 DRC Warning，不构成板级 I/O 签核。

```powershell
./scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline -Profile -RunTag gate100
./scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -VectorPipeline
```

### S0-S2 架构探索与共享移位实验

后续增加 `HQC_RS_CONST`（脚本 `-RsConst`）：RS 编码、综合症和最终检查
使用显式常系数 GF(256) XOR 网络，15 路通用乘法器、常数和状态机保持不变。
与同源码重新综合的共享移位对照相比，整机综合 LUT 从 36,845 降到
36,234；相同 100 MHz 布线后从 35,357 降到 **34,772**，BRAM 仍为
47 tile、DSP=0。新方案 WNS=+0.630 ns、WHS=+0.063 ns、TNS=THS=0。
65536 种有限域组合、200 组编解码、100 组 KEM/FO 测试通过，周期仍为
4777/8367/14608，没有性能加速。当前布线层次报告中的乘法器为 10,543 LUT，
不能沿用上一网表的 9,445 数字。详见 `../docs/research/2026-10-08/rs-const-experiment.md`。

```powershell
./scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst -Profile
./scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel -RsConst
```

独立的局部数据环实验因整机 LUT 增加而撤回；保留计算中途复位测试和
`../docs/research/2026-10-08/local-payload-rejected.md`，没有叠加失败的 RTL。

新增 `HQC_SHARED_FUNNEL`，把真实 BRAM 响应和合成尾字的两套移位网络
改为先选择输入、共用一套 128-bit funnel。外部接口、算法和周期不变，
没有增加操作数副本或全向量 MUX；默认生产配置仍不启用实验开关。

同一份 RTL、窗口 + FastRange + FO 配置、仅切换共享移位开关，重新综合：

| 项目 | 关闭共享移位 | 启用共享移位 |
| --- | ---: | ---: |
| 整机 Total LUT（含 LUTRAM） | 40,843 | 36,845 |
| 乘法器 Total LUT | 13,643 | 10,471 |
| FF | 17,234 | 17,135 |
| BRAM tile / DSP | 47 / 0 | 47 / 0 |
| 100 seed 的 KeyGen / Encaps / Decaps 最大周期 | 4777 / 8367 / 14608 | 4777 / 8367 / 14608 |

1,020 组乘法 RTL/官方 C 比较、100 组完整 KEM 与 FO reject 均通过。
配对 100 seed 的每项引擎、访存、等待和状态计数完全一致。整机 LUT
下降 9.79%；尚未达到两万 LUT，不将此次改动称为新的完整乘法架构。

相同 100 MHz 约束的 OOC 布局布线后，对照／新方案分别为
38,948／35,357 Total LUT；新乘法器为 9,445 LUT。两版均满足内部
setup/hold，新方案 WNS=+0.729 ns、WHS=+0.053 ns、TNS=THS=0。
周期未降低，不据此宣称性能提升或最高频率。仍有 44 项 DRC Warning，
包括异步 BRAM 控制检查；无板级 LOC/IOSTANDARD/IO delay 签核。

S1 模型遍历全部 17,669 个单索引位置，并检查随机/对抗性 bank 冲突。
直接对齐的 2-index × 4-word 方案因访存冲突被淘汰；1-index × 8-word
方案仍需实测证明收益，不能凭理想 1024-bit/拍吞吐替换当前实现。
独立粗/细流水与循环 bank 交换微核心已验证，但尚未接入整机。

```powershell
./scripts/run_modelsim_multikem.ps1 -Cases 100 -Window -RangePipeline -FoPipeline -SharedFunnel -Profile
./scripts/run_modelsim_sparse_mul_b128_l8.ps1 -Window -SharedFunnel -RandomCases 1000
./scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline -SharedFunnel
```

新仿真库放在 `project_v1/sim`，不再写入 `clean_rtl/sim`。
详见 `../docs/research/2026-10-08/s0-s2-execution.md`；配对门禁结果在
`reports/architecture_s2/shared_funnel_gate.json`，综合报告在
`reports/l8_window/kem_window_range_fo_shared/`。

### 2026-10-08 窗口归并实验

已增加可切换的 L=8 有界窗口实现。默认仍为原完整部分和版本；只有显式
定义 `HQC_L8_WINDOW` 时整机使用新实现。`WINDOW_MODE=1` 的乘法器使用
八个 32-word 小窗口、一个全局部分和 BRAM，以及固定邻居/唯一相位注入。
最后一组归并直接输出，省去末尾完整扫描。窗口存在真实的双读 LUTRAM
端口成本；不能把逻辑容量缩减比例当成 LUT 缩减比例。

同一非工程 OOC 综合流程的新跑基线与实验结果为：

| 项目 | 基线 | 窗口实验 |
| --- | ---: | ---: |
| 整机 Total LUT（含 LUTRAM） | 42,389 | 41,571 |
| 整机 FF | 19,906 | 17,106 |
| 整机 BRAM tile | 61 | 47 |
| DSP | 0 | 0 |
| 乘法器 Total LUT / LUTRAM | 13,649 / 0 | 13,657 / 2,048 |
| 乘法器 BRAM36 | 16 | 2 |
| 单次乘法 w=66 / w=75 周期 | 1,538 / 1,693 | 1,462 / 1,624 |
| 相同 10 seed 的 KeyGen/Encaps/Decaps 最大周期 | 4,835 / 8,714 / 15,021 | 4,763 / 8,580 / 14,817 |
| 150 MHz post-synth WNS | -2.356 ns | -0.549 ns |

乘法器 1,020 组 RTL/官方 C 比较通过，整机 100 组三流程和 100 组 FO reject
通过；100 seed 的实验最大周期为 4,777 / 8,580 / 14,821。两版综合均无 DSP
和 latch。上述不是完整板级时序签核；布局布线结果单独保存，不以综合 WNS
推算可保证的最高频率。默认版本没有因实验而自动切换。

```powershell
./scripts/run_modelsim_sparse_mul_b128_l8.ps1 -Window -RandomCases 1000
./scripts/run_modelsim_multikem.ps1 -Window -Cases 100
./scripts/synth_l8_window_kem.ps1
./scripts/synth_l8_window_kem.ps1 -Window
./scripts/compare_l8_window.ps1
./scripts/route_l8_window.ps1
```

实验报告在 `reports/l8_window/`，整机回归在
`reports/modelsim/l8_window/`。比较脚本同时统计 Total LUT、Logic LUT、
LUTRAM、FF、BRAM、DSP 和配对 seed 周期，避免只计逻辑 LUT 而漏掉窗口 RAM。
OOC 物理实现采用 `BUFGCTRL_X0Y0` 作为参考时钟根，不代表板级管脚约束。

### FastRange 和 FO 分段比较实验

`HQC_RANGE_PIPELINE` 启用当前 C 公式逐位等价的三拍候选计算；
`HQC_FO_PIPELINE` 把 128-bit FO 比较分成八段 16-bit 寄存比较，最后一字
在原 `EC_FO_FINALIZE` 状态中收齐，不增加完成周期。两者仍是实验开关，
生产默认未改变，官方 C 算法和外部端口也未改变。

窗口 + FastRange + FO 组合的 post-synth 为 40,843 Total LUT、17,234 FF、
47 BRAM tile、DSP=0。相同前 10 seed 的周期为 4763/8367/14604；100 seed
最大周期为 4777/8367/14608。100 组完整 KEM 和 100 组 FO reject 均通过。
FastRange 单独通过 10,000 个 C 算术向量，sampler 通过 300 seed 的索引和
随机流消耗对比。面积尚未达到两万 LUT 目标。

独立 sampler 从 1945 降到 1509 LUT，但窗口 + FastRange 整机为 41985 LUT，
高于窗口单独的 41571；因此不把该阶段的模块收益当成整机收益。组合的面积
变化也包含跨层优化，未经独立综合验证的模块变化不能归因于其算法改写。

```powershell
./scripts/run_modelsim_fast_range_const.ps1
./scripts/run_modelsim_sampler_fast.ps1 -RangePipeline
./scripts/run_modelsim_multikem.ps1 -Window -RangePipeline -FoPipeline -Cases 100
./scripts/synth_l8_window_kem.ps1 -Window -RangePipeline -FoPipeline
./scripts/compare_l8_window.ps1 -Variant window_range_fo
./scripts/route_l8_window.ps1 -Variant window_range_fo
```

组合综合/物理报告在 `reports/l8_window/kem_window_range_fo/`，回归在
`reports/modelsim/l8_window_range/fo_pipeline/`。必须查看 `route_gate.txt`
和 `timing_route.rpt` 判断内部时序；脚本完成不代表时序门禁通过。
窗口单独的首次 post-route WNS=-0.873 ns，未通过 150 MHz；板级管脚、
I/O delay 及 BRAM 异步控制警告仍需单独审计。

组合版 post-route 为 40,512 Total LUT、17,236 FF、47 BRAM tile、DSP=0；
WNS=-0.806 ns、TNS=-936.407 ns、WHS=+0.071 ns。全部 52,472 个可布线网络
完成布线，但 150 MHz 门禁为 FAIL。最差路径是乘法器 `age_q` 到向量 BRAM
地址，约 85% 数据路径延迟来自布线；不能写成已达到论文工作频率。
详细实验记录在 `../docs/research/2026-10-08/fo-pipeline-experiment.md`。

### 默认实现

- `hqc_kem_top` 是端口兼容 wrapper，内部只实例化一个 `hqc_kem_fast_core`。
- keygen、encaps、decaps 分时复用一套 Sponge、sampler、稀疏乘法器和 codec。
- 七个生命周期 slot 只保存在一份八 bank 规范化向量 BRAM 中；原始 128-bit 字按
  `bank=word_addr[2:0]`、`row=slot*18+(word_addr>>3)` 低地址交叉编址。
- 不物化 `A || A`，也不建立乘法专用缓存。跨越 `N=17669` 边界的逻辑扩展字只在
  L=8 token 寄存器中瞬时拼接，不复制多端口镜像，也没有任意 bank 到 lane 的
  128-bit 动态交叉 MUX。
- L=8 token 只向相邻固定 bank 流水转发；每个 bank 独占一份局部部分和 BRAM，
  最终以固定八路 XOR 归并到结果 RAM。
- decaps 把收到的 `u`、`v` 分别保存在只读生命周期的 SLOT2/SLOT3；乘法仅使用
  `u` 尾字的低 5 bit，H_J 和 FO compare 使用收到的完整尾字节。
- H_J 按 561 个 64-bit beat 从寄存器和 BRAM 流式生成，不构造 4,482-byte 总线。
- re-encryption commit 时通过独立 compare 请求读取不同 slot；同 slot 的
  sequencer/compare 请求会被拒绝。该地址仲裁仍只驱动每个物理 RAM 的一个读口。
- 综合设置 `MAX_DSP=0`，当前网表 `DSP48_COUNT=0`。

## 接口与数据流

输入在时钟上升沿 `valid && ready` 时被接受，字节按低字节优先放在
`data[63:0]` 中。

公钥向量 `s` 使用 `key_data/key_valid/key_ready/key_last` 输入，共 2,209 bytes、
277 个 beat；最后一个 beat 仅 `key_data[7:0]` 有效并拉高 `key_last`。

标准密文 `cKEM = u || v || salt` 使用
`ct_data/ct_valid/ct_ready/ct_last` 输入：

| 字段 | 字节数 | 密文字节范围 |
| --- | ---: | ---: |
| `u` | 2,209 | 0..2,208 |
| `v` | 2,208 | 2,209..4,416 |
| `salt` | 16 | 4,417..4,432 |

总长度为 4,433 bytes、555 个 beat；最后一个 beat 仅 `ct_data[7:0]` 有效并拉高
`ct_last`。完整对象才会设置 loaded flag，`start` 消费该 flag。空闲且没有可接受
的 `start` 时，ciphertext 流优先于 key 流。

## 生产 RTL 文件

| 文件 | 作用 |
| --- | --- |
| `src/rtl/common/hqc_kem_pkg.sv` | HQC-128 常数、KEM mode、slot 和 owner 类型 |
| `src/rtl/hash/hqc_keccak_round.sv` | Keccak-f[1600] 单轮组合函数 |
| `src/rtl/hash/hqc_sponge_fast.sv` | 共享 SHA3-256/SHA3-512/SHAKE256 流式 Sponge |
| `src/rtl/sampler/hqc_sampler_fast.sv` | SUPPORT1/SUPPORT2 采样、连续随机流和索引 RAM |
| `src/rtl/mem/hqc_vec128_bram.sv` | `139 x 128-bit` 同步 simple-dual-port BRAM 模板 |
| `src/rtl/mem/hqc_vec128_interleaved8.sv` | 七 slot 共用的八 bank 低地址交叉规范化向量 BRAM |
| `src/rtl/mem/hqc_mul_idx_store8.sv` | 八个 residue bank 的稀疏索引组存储 |
| `src/rtl/mem/hqc_kem_mem128.sv` | 流接口适配、slot 生命周期和规范化 BRAM 读口 owner 仲裁 |
| `src/rtl/core/hqc_sparse_mul_b128_l8.sv` | 八 token 邻接转发、八局部 BRAM 部分和的稀疏乘法器 |
| `src/rtl/core/gf256_mul.sv` | Reed-Solomon 使用的 GF(256) 乘法 |
| `src/rtl/core/gf256_inv.sv` | Reed-Solomon 使用的 GF(256) 求逆 |
| `src/rtl/codec/hqc_rs_fast.sv` | 当前 HQC-128 常数的 Reed-Solomon 编解码 |
| `src/rtl/codec/hqc_rm_fast.sv` | 重复 Reed-Muller 编解码 |
| `src/rtl/codec/hqc_codec_fast.sv` | 128-bit 流式 RS/RM 组合 codec |
| `src/rtl/top/hqc_hash_msg_stream.sv` | 小 descriptor 驱动的窄 Hash 消息源 |
| `src/rtl/top/hqc_kem_seq_fast.sv` | 三流程调度、ct 拆包、H_J、FO compare 和资源 owner |
| `src/rtl/top/hqc_kem_fast_core.sv` | 一套共享 datapath 的 fast KEM core |
| `src/rtl/top/hqc_kem_top.sv` | 保持既有端口和参数的生产 wrapper |

旧 RTL 仍保留在源码树中供历史比较，但不进入
`scripts/setup_project.tcl` 或 `sim/modelsim_filelist_kem_project.f`。

## 仿真

```powershell
# 单组完整 P=2 KEM；每次重生成官方 C case_00，并强制 valid/reject serialized-ct
.\scripts\run_modelsim_project.ps1 -PVal 2

# 10 组完整 keygen/encaps/decaps/FO-reject
.\scripts\run_modelsim_multikem.ps1 -Cases 10 -PVal 2

# decaps 专项：H_J 每 beat、ct 边界、不可变 bank、冲突和 owner gating
.\scripts\run_modelsim_kem_fast_decaps.ps1

# Task12 叶子回归
.\scripts\run_modelsim_keccak_fast.ps1
.\scripts\run_modelsim_sponge_fast.ps1
.\scripts\run_modelsim_sampler_fast.ps1
.\scripts\run_modelsim_vec128_interleaved8.ps1
.\scripts\run_modelsim_kem_mem128.ps1
.\scripts\run_modelsim_mul_idx_store8.ps1
.\scripts\run_modelsim_sparse_mul_b128_l8.ps1
.\scripts\run_modelsim_rm_fast.ps1
.\scripts\run_modelsim_codec_fast.ps1
```

`run_modelsim_project.ps1` 只有在 testbench 日志确认绝对 `VEC_DIR`、
`RUN_REJECT=1`、`USE_SERIALIZED_CT=1` 和刚生成的 `KGS0` 后才接受结果，避免把
`clean_rtl/tb/vectors` 的默认向量日志误作正式回归。

10 组 FO-reject 不是重复翻转同一个 U bit。生成器固定覆盖 U body、V body、U 尾部
有效 bit、U 尾部未使用 bit 5/7、V 末字节、U/V 两侧边界、V/salt 边界的 salt[0]
以及 salt[15]。每组的 byte offset 和 mask 写入 `reject_mutation.txt`；专项 testbench
还会逐字证明合法/拒绝密文仅存在该指定差异。拒绝密钥始终由官方
`crypto_kem_dec` 计算。

当前 10 组完整回归的最大周期数：

| 流程 | 最大周期 |
| --- | ---: |
| keygen | 4,835 |
| encaps | 8,714 |
| decaps valid | 15,021 |
| decaps FO reject | 15,021 |

稀疏乘法器现为 L=8、128-bit 稠密字宽。八个索引按 residue bank 成组读取，token
通过固定邻接路径访问八个规范化 bank；局部 read-modify-write 只访问本 bank，
不存在源操作数副本、物化 `A || A` 或 8x8 的 128-bit 动态交换网络。物理尾字
word 138 跳回 word 0 时，token 固定经过 bank 3..7 五个无读气泡，再从 bank 0
继续，保持相邻 bank 路由。模块级 120 组回归中，weight-66 最大 1,538 周期，
weight-75 最大 1,693 周期。乘法启动直接选择生命周期 slot，不再执行约 282 周期的
操作数缓存构造扫描，因此完整 KEM 周期仍低于旧缓存版本。

乘法数据通路使用一套 256-to-128 funnel 表达式，不再综合成两套动态移位器和末级
XOR；每个 bank 的读请求与无读 hop 也共用一份 token payload，删除了重复的
`low_logical` 宽寄存器。首组写入并不保证每个 `(bank,row)` 只出现一次，因此
`valid_rows_q` 仍是正确性所需状态，不能按“首组直接初始化全部行”的假设删除。

封装和解封装重加密阶段现在会在逐字清零 `e`/`r1` 向量 BRAM 的同时运行
SUPPORT2 采样器。散射只有在清零和采样都完成后才开始，因此输出顺序和随机流消费
不变，每个流程减少 278 周期。向量内存将 slot 写请求预先解码并寄存为 7-bit
one-hot write enable，切断了状态解码到 BRAM `ENARDEN` 的长组合路径。

## Vivado 综合

```powershell
# 仅刷新生成工程供 GUI 打开，并验证 fast source provenance；不要直接打开旧 .xpr
.\scripts\run_vivado.ps1 -SetupOnly -Top hqc_kem_top

# 150 MHz、P=2、生产 hqc_kem_top，仅综合和报告
.\scripts\run_vivado.ps1 -SynthOnly -Top hqc_kem_top

# 完整综合、布局布线和 post-route physical optimization
.\scripts\run_vivado.ps1 -Top hqc_kem_top

# 仅对最近一次 impl_1 checkpoint 做条件式 post-route 时序恢复和门禁
.\scripts\run_vivado.ps1 -RecoverOnly -Top hqc_kem_top

# 单独复核最近一次 setup 生成的 source manifest
.\scripts\check_vivado_source_provenance.ps1 -ExpectedTop hqc_kem_top
```

2026-07-23 funnel 与 token payload 优化后的正式顶层 post-synth 结果：

| 资源 | 结果 |
| --- | ---: |
| Slice LUT | 42,735 |
| Slice Registers | 19,908 |
| RAMB36E1 | 54 |
| RAMB18E1 | 14 |
| DSP48E1 | 0 |
| LUT as distributed RAM | 8 |

相对上一份正式 post-synth，Slice LUT 减少 4,416，Slice Registers 减少 1,267。
其中 `u_mul` 从 17,533 降到 13,812 LUT，减少 3,721；当前其余主要层次为
`u_codec=10,753 LUT`、`u_sponge=6,443 LUT`、sequencer 本体 5,735 LUT、
`u_sampler=2,448 LUT` 和 `u_mem=2,263 LUT`。规范化向量仍使用 32 RAMB36E1，
乘法 partial bank 仍使用 16 RAMB36E1，完整网表为 61 BRAM tile、0 DSP。

本轮还实测并撤销了三种 partial bank 前递替换方案：

- 7-series `xpm_memory_sdpram` 不支持跨端口 write-first；改用 TDP 会令 OOC
  RAMB36E1 从 50 增到 66。
- 全局冲突气泡功能正确，但 weight-75 最坏周期增到 3,189。
- 同地址贡献合并保持 50 RAMB36E1，最坏周期为 1,703，但 OOC `u_dut` 原始 LUT
  从 19,625 增到 20,593。

因此生产 RTL 保留显式同地址前递。150 MHz post-synth WNS 为 -2.258 ns；
本轮未重新布局布线，最终频率必须以新的 post-route 报告为准。

共享 BRAM 改造前的最后一次 post-route physical optimization 结果：

| 资源/时序 | 结果 |
| --- | ---: |
| Slice LUT | 39,680 |
| Slice Registers | 19,855 |
| RAMB36E1 | 52 |
| RAMB18E1 | 14 |
| BRAM tile | 59.0 |
| DSP48E1 | 0 |
| 150 MHz post-route WNS | +0.001 ns |
| 150 MHz post-route TNS | 0.000 ns |
| Setup failing endpoints | 0 |
| 150 MHz post-route WHS | +0.075 ns |
| Hold failing endpoints | 0 |

上述 post-route 数据早于本次共享 BRAM 改造，只作为历史基线，不能当作当前 RTL
的时序签核。工程仍没有 LOC、IOSTANDARD 或 I/O delay，因此后续重新实现得到的
结果也只覆盖内部时序，不构成板级 I/O 时序签核。

## 报告位置

- `reports/modelsim/simulation.log`：带向量来源标记的单组完整回归。
- `reports/modelsim/multikem_summary.txt`：10 组官方 C KEM 回归汇总。
- `reports/modelsim/kem_fast_decaps_simulation.log`：decaps 专项回归。
- `reports/post_synth_utilization.rpt`：总资源。
- `reports/post_synth_hierarchy.rpt`：层次资源。
- `reports/post_synth_ram.rpt`：RAM 类型、端口和 primitive 映射。
- `reports/post_synth_timing.rpt`：150 MHz post-synth 时序。
- `reports/post_route_physopt_timing.rpt`：最终 150 MHz 布线后时序。
- `reports/post_route_physopt_utilization.rpt`：最终布线后资源。
- `reports/l8_sparse_mul_gate.txt`：L=8 OOC 单份规范化存储、bank 数和 primitive 门禁。
- `reports/l8_sparse_mul_ram.rpt`：L=8 OOC RAM 推断与映射明细。
- `reports/timing_gate.txt`：WNS、时钟周期和失败端点门禁。
- `reports/drc_gate.txt`：阻断级 DRC 和允许的已知 warning 规则。
- `reports/resource_gate.txt`：DSP/BRAM primitive 门禁和层次清单。
- `reports/source_provenance_manifest.txt`：本次综合的精确生产 source manifest。
