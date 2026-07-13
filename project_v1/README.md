# HQC Vivado 综合工程

本工程是 `clean_rtl` 的 Vivado 综合副本，目标器件为：

```text
xc7a200tfbg484-3
Vivado 2022.2
Top: hqc_kem_top
P: 2
```

## 当前状态

当前先使用 10 MHz 面积基线约束：

```text
clk period = 100 ns
```

这是为了先获得稳定的 LUT、FF、BRAM 和 DSP 资源数据，不代表 50 MHz 已经收敛。
恢复 50 MHz 时，将 [hqc_kem_top.xdc](constraints/hqc_kem_top.xdc) 中的时钟周期改回
`20.000 ns`，然后重新运行 Vivado 流程。

由于 `hqc_kem_top` 保留了宽向量接口，工程使用 out-of-context 综合和实现评估内部
逻辑。当前顶层有约 37k 个逻辑 I/O，而目标封装只有285个用户I/O，因此它不能直接
作为板级 bitstream 顶层使用；后续需要串行/BRAM输入wrapper和真实管脚约束。

## 已完成改造

- RTL完整复制到 `src/rtl/`，不修改 `clean_rtl` 基线。
- 统一共享向量存储改为固定 generate 作用域的同步 RAM bank。
- 18个命名向量子 bank和2个 accumulator子 bank均推断为 `RAMB36E1`。
- synthesis 使用 `-max_dsp 0`，综合结果中 `DSP48_COUNT=0`。
- sample2 支持集去重比较改成逐周期扫描，降低组合路径深度，保持 C 向量一致。
- 保持 `hqc_kem_top` 外部接口和 `P=2` 行为不变。

## 运行

先运行 project-local ModelSim KEM 回归：

```powershell
cd E:\code\hqc_vivado\project_v1
.\scripts\run_modelsim_project.ps1 -PVal 2
```

运行 Vivado 配置、综合、布局布线和报告：

```powershell
.\scripts\run_vivado.ps1
```

Vivado启动脚本会自动设置 `PROCESSOR_ARCHITECTURE=AMD64`，适配当前命令行环境。

## 面积报告

报告位于 `reports/`：

- `post_synth_utilization.rpt`：综合后资源
- `post_route_utilization.rpt`：布局布线后资源
- `post_synth_ram.rpt`：BRAM推断明细
- `resource_gate.txt`：DSP/BRAM门禁结果
- `timing_gate.txt`：当前面积基线时序结果
- `post_route_timing.rpt`：布局布线后时序
- `post_route_drc.rpt`：布局布线后 DRC

当前已实测结果：

| 资源 | 使用量 | 器件总量 | 占用率 |
| --- | ---: | ---: | ---: |
| Slice LUTs | 64,061 | 134,600 | 47.59% |
| Slice Registers | 27,861 | 269,200 | 10.35% |
| Block RAM Tile | 20 | 365 | 5.48% |
| DSPs | 0 | 740 | 0.00% |

10 MHz OOC布局布线结果：`WNS=63.732 ns`，`TNS=0`，setup failing paths为0。

## 约束说明

当前 XDC只包含时钟周期和 OOC时钟源位置，不包含：

- 板级 `PACKAGE_PIN`
- `IOSTANDARD`
- 外部输入延迟
- 外部输出延迟

得到开发板和接口协议后，需要新增板级wrapper、管脚约束和 I/O时序约束，再进行
50 MHz最终时序收敛和 bitstream流程。
