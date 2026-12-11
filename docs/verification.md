# 验证记录

RTL 使用 sv2v v0.0.13 从原工程的固定配置转换。修复了转换时展平 Reed–Muller 有符号数组造成的零扩展。ModelSim 2020.4 先使用 `vlog -vlog01compat` 编译 `rtl/`，随后以 SystemVerilog 模式编译独立的 `tb/` 和 Vivado 提供的 XPM 仿真模型。

| 工程 | 测试 | 结果 |
| --- | --- | --- |
| `fastest/` | 重新编译 C 参考并生成 10 组向量 | 10 组通过 KeyGen、Encaps、Decaps 和 FO reject |
| `latest/` | HQC v5.1 C KAT 默认组，含 SharedJoin | KeyGen 2,000 周期，Encaps 5,000 周期，Decaps 和 FO reject 各 8,000 周期，均通过 |
| `latest/` | 固定工作量采样器 | 0、32、64 三档配置，各跑连续和有间隙两种输入，每项 132 组通过 |
| `latest/` | 重新编译独立 C 译码压力向量导出器 | 6 组通过 |

最新版的第 29 组有效密文（`case_028`）在 Verilog 仿真中触发 FO 比较差异。用对应的原始 SystemVerilog 源码单独复测该组时，Support2 的输入已出现未知值并触发范围断言。当前源快照保留该行为，完整 Decaps KAT 尚未通过。复现命令为 `python latest/scripts/simulate.py --operation decaps --first-case 28`。

最快版 62 个 C 参考文件、最新版 89 个 C 参考文件及 3,011 个 KAT 向量文件通过随附的 SHA-256 清单校验。全量 C KAT 的重新生成依赖 OpenSSL 开发库，本次 RTL 回归使用已校验的固定向量。125 MHz 是 `4e2ab7b` 原始实现的 OOC 验收频率，本次转换后尚未重新综合和布线。
