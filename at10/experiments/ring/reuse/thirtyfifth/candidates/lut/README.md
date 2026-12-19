# 第 35 轮 · 四张组合表的 LUT 实现

本候选沿用 [burst 采样器](../burst/hqc_tri_support.sv)的两拍乘法流水、原始端口和寄存边界。三个替换文件将四张小表的内容写入 LUT 的 INIT 常量。除 FPGA 原语外，综合无需引入额外模块。

| 文件 | 真值表 | 地址选择 |
|---|---|---|
| [hqc_tri_support.sv](hqc_tri_support.sv) | 两张 128 × 16 位余数表 | 模式 0、1 共用一页 LUT6。模式 2、3 沿用原表的模数 57637，用 LUT6_2 的 O5 和 O6 分别输出低、高字节 |
| [hqc_tri_generator.sv](rtl/shared/codec/hqc_tri_generator.sv) | 256 × 8 位 RS 生成多项式系数 | 低六位选择系数，模式选择页。未定义索引和模式 3 均输出零 |
| [hqc_rs_inverse.sv](rtl/decaps/decoding/rs/hqc_rs_inverse.sv) | 256 × 8 位 GF(256) 逆元 | 低六位查表，高两位选四页之一。输入零输出零 |

模式 3 只用于核查采样表中的原始别名，整机命令入口仍拒绝该模式。余数表的组合输出接入原有 `b0`、`c0` 寄存器。两张 RS 表保持组合输出。实际 BRAM 和 LUT 变化需根据整机综合、布线报告统计。

## 离线复核

从第 35 轮目录运行 `python3 -B candidates/lut/check.py`。依赖 Python 3.11、Icarus Verilog、vvp，以及同级第 34 轮的采样器测试材料和 [cells.sv](../../../thirtyfourth/verification/accel/cells.sv)。命令先重算 INIT，再编译原始与替换模块。加 `--tables` 只检查四张表，加 `--short` 同时跑六个首例和 24 组边界输入。

[真值表测试](tb_tables.sv)在 768 个地址上比对实际原语输出与原版 RTL，同时检查余数公式、寄存后结果和域乘逆元关系。[逐沿检查](compare.svh)用同一输入并排驱动两版采样器，比较输出、随机字流、候选映射和状态。完整回归还复用 [stream 的独立数学断言](../stream/stream.svh)，并核对 [burst 回执](../stream/results-burst.json)中的逐请求计时摘要。

[完整回执](results.json)记录全部表项、624 条请求和两次中断的检查结果。两版所有请求的总拍数和等待拍数一致。固定供数下三档加密采样分别为 724、1,132、1,554 拍，密钥采样平均为 502.82、752.46、991.13 拍。这些是独立采样器的结果。
