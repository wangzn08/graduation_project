# 第 36 轮六库双读环乘

在 `retain` 上覆盖 `rtl/shared/multiplier/` 两个同名文件。保持单时钟、零 DSP、零 BRAM，沿用 128 位流接口、六桶配对和两路窗口。位置表由 `keep` 复用，`resident` 只在同档稠密输入完整保留时使用。

## 改动与验证范围

- `hqc_six_fetch.sv` 预选写页或两种读页，两列共用一个 LUT6_2。写入时屏蔽未初始化的读选择。Yosys SAT 核对单个读口的 54 个二值输入和 224 个地址位，两读口共用同一生成体。Icarus 另以 2019.1 的 LUT6_2.v 检查全部 64 个原语输入组合。
- `hqc_six_product.sv` 保留每行高 102 位，下行直接取其中 96 位，省去 `prior`。尾字屏蔽在输出寄存器完成。第七字仅出现在 HQC-1 末行，有效 5 位全部来自进位字。
- `tb_pack.sv` 从两个版本提取拼字逻辑，对每个行内位赋唯一 16 位编号，逐位平面送入，另送全零、全一。按 736 位有效步长检查三档全部字、填充位、尾字与结束拍。该检查利用数据只经选择及置零的结构，不覆盖任意非线性变换。
- 端口对照复用第 34 轮的 `ring` 测试与 `verification/accel` 移位、异或向量化。第 35 轮提供原读口、调度及移位源码。双实例逐拍比较握手与有效输出，另对 Python GF(2) 整数模型。24 笔覆盖三档、边界位置、间歇输入、四种复用组合和复用时换重量，共 6,968 个 128 位字。

## 单独估算

Yosys 0.48 的 `synth_xilinx -family xc7 -nodsp -nobram` 将未改动的调度与移位模块设为黑盒。LUT 按 LUT1 至 LUT6 及 LUT6_2 原语数统计，不含 LUTRAM。FF 按 FD 系列统计。

| 局部范围 | retain LUT | ring LUT | retain FF | ring FF |
|---|---:|---:|---:|---:|
| 两读口 | 2140 | 2008 | 592 | 592 |
| 环乘自身 | 1564 | 1234 | 1954 | 1858 |
| 合计 | 3704 | 3242 | 2546 | 2450 |

每版另有 1152 个 RAM64M 和 22 个 RAM32M。不同工具的 LUT 合并及 RAM 映射会改变面积，新增页预选也会影响布线。整机节省与时序以同约束的物理报告为准。

## 复核

在 `thirtysixth/` 下运行 `python3 -B candidates/ring/check.py`，只需 Python 3.11。默认核验源码摘要、记录、LUT 真值和按握手推算的首末拍。下列选项可以组合使用，临时文件自动清理。

- `--prove` 重做 SAT 和两版拼字对照。
- `--simulate` 以 Icarus 12 重跑三档双实例端口对照。
- `--unisim` 以 Icarus 调用本地 `$VIVADO_HOME/data/verilog/src/unisims/LUT6_2.v`。
- `--fit` 重做局部映射。Yosys 可从 PATH 或工作区 `tools/proof/bin/yowasp-yosys` 获取。

`results.json` 的 `ports` 每行依次为编号、环长、重量、复用标志（位 0 为 keep，位 1 为 resident）、间歇标志、首字拍、完成拍、输出字数。起点为 start 被接受的边沿，下一拍记为 1。
