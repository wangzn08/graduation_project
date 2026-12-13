# AT10 有限域算子实验

三级 Karatsuba 生成 27 个非线性乘积，共享输出 XOR；穷举 65,536 组输入通过。Vivado 2022.2、xc7a200tfbg484-3、独立 OOC 综合：原模块 33 LUT，候选 44 LUT，FF/BRAM/DSP 均为零。因此当前候选不进入整机。

生成：`python at10/experiments/gf256/generate.py`；独立验证入口 `tb_gf256.sv`；综合入口 `synth.tcl`；结果 `baseline_area.rpt`、`karatsuba_area.rpt` 与 `run/exhaustive.log`。
