# 第 35 轮 · 三档零 DSP 的 HQC v5.1 KEM

[实测结果](RESULTS.md) · [交互对照](dashboard.html) · [算法与硬件](PAPER.md) · [回归](verification/README.md) · [接口重连排查](physical/READY.md)

## 推荐实现

**lut** 在同一份布线下达到 207.254 MHz，占用 21,815 LUT、18,518 FF、12 个 BRAM36、**0 DSP**，共 7,998 eSlice。每档 100 组，核心计时取密钥生成、封装与一次有效解封装之和。含端口列还计入完整传输，扣除外部主动停顿。AT 单位为 eSlice·ms。

| 档位 | 核心 µs | 含端口 µs | 核心 AT | 较表 IV 延迟降低 | 较表 IV AT 降低 | 较第 34 轮 AT 降低 |
|---|---:|---:|---:|---:|---:|---:|
| HQC‑1 | 62.376 | 66.492 | 498.88 | 53.88% | 61.14% | 11.81% |
| HQC‑3 | 147.162 | 155.394 | 1177.00 | 57.02% | 63.78% | 10.67% |
| HQC‑5 | 277.033 | 290.186 | 2215.71 | 58.72% | 65.22% | 10.05% |

与 Zhang 表 IV 相比，少 887 LUT 和 6 个 BRAM36，多 6,168 FF。与第 34 轮 zeta 相比去掉了采样器的全部 3 个 DSP。HQC‑1 核心耗时和 AT 均满足 70 µs 与 550 的目标。达到 250 MHz 还差 42.746 MHz，达到 20,000 LUT 预算还需省 1,815 LUT。

lut 与 theta 的周期相同，均通过 4.825 ns 时钟复核。lut 少 6 个 LUT、16 个 FF，面积时间积只低约 0.025%。这一次布线差距很小。theta 成功将最慢路径从 Keccak 移至顶层，值得继续测试顶层数据预取。

## 直接使用

[编译清单](rtl/sources.f)直接对应 **lut**。所有候选均使用[一个六库双路环乘](rtl/shared/multiplier/hqc_six_product.sv)，七次交易复用同一实例，无 Map 分支。唯一时钟为顶层 clk，rst_n 同步低有效。中断会停止当前请求，存储内容不会全部清零。

[顶层](rtl/kem/hqc_tri_kem.sv)在 cmd_ready 与 start 同时为高的上升沿接收命令。mode 取 0、1、2 对应 HQC‑1、3、5，op 取 0、1、2 对应 KeyGen、Encaps、Decaps。主机提供随机输入，小端 128 位流按 valid/ready 握手。[测试台](../thirtyfourth/tb/tb_tri_kem.sv)和[向量组织](../thirtythird/kat/campaign.py)给出了逐字示例。

~~~bash
python3 -B physical/prepare.py lut --output /tmp/hqc35-lut
python3 -B release.py lut /tmp/hqc35-lut.zip
~~~

第一条命令生成独立源码树。第二条还核验完整物理证据，并打包约束和 VCS 冒烟测试。两者均拒绝覆盖已有输出。解压 ZIP 后在 hqc35-lut/ 中执行 `python3 -B smoke.py`，三档合计 21 条命令，其中 12 条拒绝。需设置 VIVADO_HOME 以读取原语模型。

## 迭代过程

| 方案 | 相对前一版的变化 |
|---|---|
| direct | 原采样算术直接禁用 DSP，只做综合。 |
| dual | [两路半字乘法](candidates/dual/hqc_tri_support.sv)分解为流水部分积。通过回归和综合。 |
| ram | 用[分布式存储](candidates/area/README.md)复用输入、哈希和输出端口。 |
| burst | [单路两拍乘法](candidates/burst/hqc_tri_support.sv)配合交替地址、位图清零和查重。 |
| fused | 将 Keccak 中一个通道的 θ 并入相邻的 χ 运算。 |
| lut | [两个余数表和两个 RS 表](candidates/lut/README.md)改用组合 LUT。 |
| theta | [同列两行的 θ 配对](candidates/theta/README.md)，改变校验位扇出与逻辑深度。 |

[准备脚本](physical/prepare.py)从 candidates/base/ 恢复被替换过的原始模块，其余使用公共 RTL。每行都可单独生成，不要将同名文件混编。burst 与 fused 的布局目标还相差 50 ps。burst、lut、theta 的首次布线出现物理重连错误，已从成绩中排除，复跑时额外保护了 cmd_ready 的驱动。布线差异不能全部归于单处 RTL 改动。

## 复核

在本目录执行。完整归档解压后进入 hqc35/rounds/thirtyfifth/。默认命令使用 Python 3.11 复核送测快照、原始日志、计拍表、证明回执、时序、资源、接口逻辑和报表。完整归档还会先校验 SHA‑256。附加选项用 Icarus Verilog 重跑采样器和 [RS/RM](codec/README.md)。

~~~bash
bash audit.sh
bash audit.sh --samplers
python3 -B verification/check.py lut
python3 -B score.py lut
~~~

从头实现须使用原工程、VCS、Yosys 0.48 和 Vivado 2019.1。先在工作区根目录执行 `source env-pair.sh`，进入 at10/experiments/ring/reuse/thirtyfifth/ 后运行 `bash reproduce.sh lut`。要求对应构建路径尚未占用，结果保留在 at10/build/reuse/thirtyfifth/。Vivado 通过工程锁串行执行，启动前确认可用内存不少于 8 GiB。

## 验收边界

- 六个功能候选各跑 42 条原始 RTL 冒烟、42 条加速对照与 2,100 条加速回归。加速仅替换已验证的仿真逻辑。每档 100 组，逐条检查输出、拒绝、停顿、中断与复位。四类拒绝在同组与有效解封装同拍。采样重试仍可能改变耗时。
- 综合硬限制为 `-max_dsp 0`。每次都核查平面与层次利用率、网表原语、单时钟和布线完整性。五份有效布线每份再做 42 条功能网表比对，保留原断言。时序先在 5 ns 复核，再以 25 ps 步长搜索，重开检查点要求建立余量至少 15 ps，保持与脉宽余量非负。
- [论文表 IV](https://doi.org/10.1109/TVLSI.2026.3729873)对照采用各档三项操作总和。版本、参数与 I/O 口径存在差异。以上数据为 OOC 内部时序，未反标 SDF、未上板，也未证明恒定时间或抗侧信道性质。
