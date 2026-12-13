# HQC Verilog RTL

[实验源码归档](archive/README.md) 包含 74 套 AT10 工程目录、四个优化版的完整 RTL 与复现入口，以及历史架构试验和测试向量。

| 目录 | 原始提交 | 配置 |
| --- | --- | --- |
| [fastest/](fastest/) | `4e2ab7b` | HQC-128，125 MHz OOC 的 `pkanc` 配置 |
| [latest/](latest/) | `b77e05a` 与本地 Join 更新 | HQC v5.1，CommitOverlap / PublicRelease / SharedJoin KEM 和独立的固定工作量采样器实验 |

两套工程各自包含 `rtl/`、`tb/`、`c_ref/`、`scripts/`、`constraints/` 和 `docs/`。`rtl/` 中的设计源文件使用 Verilog，译码 ROM 数据在 `rtl/data/`。`tb/` 保存 SystemVerilog testbench、仿真专用 package 和固定向量。

## 按 HQC KEM 算法阅读 RTL

两版使用相同的算法目录。由 `rtl/kem/hqc_kem_top.v` 进入，三个操作的状态转换和共享资源调度在 `rtl/kem/hqc_kem_seq_fast.v`。编译使用各版的 `rtl/sources.f`，其中路径相对于该版根目录。

| 算法入口 | 数据流与源文件归属 |
| --- | --- |
| [KeyGen](latest/rtl/keygen/) | 生成密钥材料，采样稀疏向量，计算公钥多项式。v5.1 种子展开在 `keygen/seed_expansion/`，Decaps 重建时也调用它。 |
| [Encaps](latest/rtl/encaps/) | 由消息、公钥和随机输入派生加密所需材料，构造密文与共享密钥。消息编码在 `encaps/encoding/`，Decaps 重加密时复用同一编码器。 |
| [Decaps](latest/rtl/decaps/) | 恢复解码输入，先做 RM 内码译码，再做 RS 外码恢复。两级实现在 `decaps/decoding/rm/` 和 `rs/`。重加密比较、拒绝密钥选择在共用时序控制器中，可搜索 `dec_reenc_q`、`fo_mismatch_q`。 |
| [共享算子](latest/rtl/shared/) | `multiplier/`、`sampler/`、`hash/` 和 `codec/` 存放共享运算、编译码封装与 GF256 算术。 |
| [顶层](latest/rtl/kem/) 与 [硬件支撑](latest/rtl/platform/) | `kem/` 负责模式选择和调度，`platform/memory/`、`platform/clock/` 负责存储与时钟。 |
| ROM 和实验 | `rtl/data/` 保存译码表。最新版 `rtl/secret_sampler/` 是单独编译验证的采样器实验。 |

最新版 KEM 共用顶层 `clk`。共享向量存储入口为 [hqc_vec128_single_clock.v](latest/rtl/platform/memory/hqc_vec128_single_clock.v)，每个 bank 的 A 口服务标量读写，B 口服务乘法或比较读取。

最新版面积比较可从仓库根目录运行以下命令：

```powershell
vivado -mode batch -source latest/scripts/implement_ooc.tcl
vivado -mode batch -source latest/scripts/implement_multiplier_ooc.tcl
```

整机布线后的分层资源报告为 `latest/build/ooc_area_hier.rpt`，按实例层级查看；目录名不决定资源归属。乘法器脚本单独实现 [二抽头直接型 FIR](latest/rtl/shared/multiplier/hqc_mul_fir.v)，每拍处理两个稀疏位置并归约一个 512 位输出块的部分和，采用 KEM 实例参数和 125 MHz 约束，输出 `latest/build/fir_release_area.rpt` 与 `fir_release_timing.rpt`。该面积只覆盖乘法器实例，向量库、索引存储和 KEM 控制器由外部提供。

[单通路 W=1024 稀疏环乘候选](latest/rtl/shared/multiplier/experiments/hqc_mul_sac1024.sv) 的独立仿真和乘法器布线入口见[实验说明](latest/experiments/multiplier/README.md#单通路-w1024-对照实验)。

[融合候选](latest/rtl/shared/multiplier/experiments/hqc_mul_fused1024.sv) 将顺序预装载与按稀疏指数扫描结合，使用独立的 [fused1024 实验入口](latest/experiments/multiplier/README.md#fused1024)。

## 运行验证

需要 Python 3.10+、ModelSim/Questa 和 Vivado 2022.2 的 UNISIM/XPM 仿真库。最快版编译 C 参考程序需要 PowerShell 7 和 GCC。把 ModelSim 加入 PATH 或设置 `MODELSIM_BIN`，许可证使用本机 `LM_LICENSE_FILE` 配置。

```powershell
$env:VIVADO_HOME = 'E:/vivado/Vivado/2022.2'
python .\fastest\scripts\simulate.py
python .\latest\scripts\simulate.py
python .\latest\scripts\simulate_secret_sampler.py
```

最快版默认生成一组 C 向量，可用 `--cases 10` 运行十组，验证 KeyGen、Encaps、Decaps 和 FO reject。最新版默认跑一组 C KAT 向量，`--operation` 可单独运行 KeyGen、Encaps 或 Decaps。Decaps 可用 `--first-case` 选择起点。`--compile-only` 只编译 Verilog RTL。仿真产物写入各工程的 `build/`。最新版回归会校验六张译码 ROM。第 29 组有效密文的修复与复测结果见[验证记录](docs/verification.md)。

## C 模型和 Git 历史

- [最快版 C 参考模型和向量生成](fastest/c_ref/README.md)
- [最新版官方 C 模型、KAT 和压力向量](latest/c_ref/README.md)
- [本次验证记录](docs/verification.md)
- [原始提交索引](docs/upstream-commits.tsv)

`history/` 下的 Git 分支保留原提交 ID 和文件内容。`history/local-hqc51-join` 另外记录了整理最新版时用到的本地工作树文件。`git log --branches='history/*' --oneline` 可查看历史。各工程的 `docs/source.json` 记录原始提交、源文件和宏配置。OOC 时序和资源数据沿用原工程的历史报告，当前整理版的验证范围见验证记录。
