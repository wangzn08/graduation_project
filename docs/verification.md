# 验证记录

RTL 使用 sv2v v0.0.13 从原工程的固定配置转换。修复了转换时展平 Reed–Muller 有符号数组造成的零扩展。ModelSim 2020.4 先使用 `vlog -vlog01compat` 编译 `rtl/`，随后以 SystemVerilog 模式编译独立的 `tb/` 和 Vivado 提供的 XPM 仿真模型。

| 工程 | 测试 | 结果 |
| --- | --- | --- |
| `fastest/` | 重新编译 C 参考并生成 10 组向量 | 10 组通过 KeyGen、Encaps、Decaps 和 FO reject |
| `latest/` | 全部 100 组固定 HQC v5.1 C KAT，含 SharedJoin | KeyGen 2,000 周期，Encaps 5,000 周期，Decaps 和 FO reject 各 8,000 周期，均通过 |
| `latest/` | 固定工作量采样器 | 0、32、64 三档配置，各跑连续和有间隙两种输入，每项 132 组通过 |
| `latest/` | 从 C 导出压力向量并运行 Decaps RTL | 6 组通过，RS 可纠正 2 组、不可纠正 4 组 |

第 29 组合法密文（`case_028`）曾在第 8,000 周期触发 FO 比较断言。原快照的 root-grid 译码器引用旧报告目录，两张 ROM 均未加载，默认 KAT 仍显示 PASS。从历史提交 `b77e05a` 运行 `run_rs_gao_model.ps1 -RootGrid`，通过 4,900 组软件对照后，将导出的 pairs、quads 表纳入 `latest/rtl/data/`。仅恢复 ROM 和路径后，在原 8 ns 激励下单跑第 29 组，合法密文与拒绝路径均通过。回归入口现在校验全部六张 ROM 的 SHA-256，并将 ModelSim 的 readmem 文件打开失败计为失败。

最新版顶层沿用三个 KEM testbench 已验证的 v5.1 参数（P=2、OMEGA=67、OMEGA_R=OMEGA_E=MAX_W=76）。原顶层默认 OMEGA_R=75，导致直接综合时 R2 捕获长度断言失败。三个 testbench 现在例化默认顶层。MMCM 输入周期和三个 testbench 均按 XDC 的 6.667 ns 设置，独立采样器继续使用自己的测试时钟。

从仓库根目录运行完整 KAT 和 OOC 实现：

```powershell
python latest/scripts/simulate.py --cases 100
vivado -mode batch -source latest/scripts/implement_ooc.tcl
```

最快版 62 个 C 参考文件、最新版 89 个 C 参考文件及 3,011 个 KAT 向量文件通过随附的 SHA-256 清单校验。全量 C KAT 的重新生成依赖 OpenSSL 开发库，本次 RTL 回归使用已校验的固定向量。125 MHz 是 `4e2ab7b` 原始实现的 OOC 验收频率，本次未重跑最快版的综合和布线。

## 最新版 OOC 实现

Vivado 2022.2，Artix-7 `xc7a200tfbg484-3`，默认顶层 `hqc_kem_top`，输入时钟 6.667 ns。51,401 条需布线网络全部完成，布线错误为 0。占用 35,102 个 Slice LUT、22,473 个 Slice Register、24 个 Block RAM Tile 和 0 个 DSP。

建立时间未收敛，WNS 为 −3.043 ns，TNS 为 −11,024.405 ns，共 14,084 个违例端点。最差主时钟路径从采样器 bitmap RAM 到 `seed_dk_reg[63]/CE`，数据路径延时 9.286 ns，其中布线占 6.114 ns。二倍频时钟域内 WNS 为 −0.276 ns，二倍频域到主时钟域为 −1.044 ns。最差保持裕量为 +0.075 ns，保持违例端点为 0。报告列出 0 个无时钟端点和 0 个内部未约束端点，顶层 I/O 没有板级输入输出延时约束。

完整时序、资源及路由报告在 `latest/build/ooc_timing.rpt`、`ooc_area.rpt`、`ooc_route.rpt`。
