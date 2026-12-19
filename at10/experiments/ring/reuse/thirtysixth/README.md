# 第 36 轮 · 零 DSP 三档 KEM 与公钥重建复用

[实测表](RESULTS.md) · [逐步对照](ABLATION.md) · [交互对照](dashboard.html) · [架构与边界](ARCHITECTURE.md) · [独立环乘](standalone/README.md)

## 当前实现

推荐 **ahead**。同一份 XC7A200T‑3 布线在运行时切换 HQC‑1、3、5。223.464 MHz、20,753 LUT、18,624 FF、10 个 BRAM36、0 DSP，折合 7,309 eSlice。每版只使用一个六库双路稀疏环乘，复用同一套 Keccak、采样器和编码器。没有 Map 分支。

| 档位 | 平均核心拍数 | 核心 µs | 含端口 µs | 核心 AT | AT 较上轮 lut 降低 | AT 较表 IV 降低 |
|---|---:|---:|---:|---:|---:|---:|
| HQC‑1 | 12,212.28 | 54.650 | 58.467 | 399.44 | 19.93% | 68.89% |
| HQC‑3 | 29,408.48 | 131.603 | 139.237 | 961.89 | 18.28% | 70.40% |
| HQC‑5 | 55,402.06 | 247.924 | 260.123 | 1812.08 | 18.22% | 71.55% |

每档取 100 组 KeyGen、Encaps、有效 Decaps 各一次的合计均值。AT 单位为 eSlice·ms。相对 [Zhang 等表 IV](https://doi.org/10.1109/TVLSI.2026.3729873)，少 1,949 LUT 和 8 个 BRAM36，多 6,274 FF。版本、重量、随机输入和接口计时有差异。距离 20,000 LUT 还需减少 753 个 LUT，距离 250 MHz 还差 26.536 MHz。

## 实现路径

- lead 在上轮 theta 上预取字段地址。retain 先解密，再重建公钥。RS 尾段与 h 的展开重叠，重加密直接使用乘法器保留的 h，减少一份顶层存储。
- codec 在 RM 使用分路按字节取数，RS 分时复用寄存器和域乘。ring 优化六库读页与跨行拼字。pack 复用 Keccak 的 χ 输出选择读字。ahead 提前计算哈希吸收位置。
- quarter 在 r1 查重完成约四分之一时装入 r2。这个候选的核心拍数最少。综合、时序及功能门级检查完成后，按零 DSP、最多 22,702 LUT、至少 200 MHz 筛选，以 HQC‑1 核心 AT 最小者作为三档唯一发布版。
- 独立环乘使用同一组四个 RTL 文件做两次布局。较优的 solo2 为 279.720 MHz，按论文重量完整装载。与第 34 轮 ring2 相比，独立 AT 降低 3.27%。独立频率不用于整机。

## 使用和复核

[完整清单](rtl/sources.f) 对应 ahead。[顶层](rtl/kem/hqc_tri_kem.sv) 只用 clk 的上升沿和同步低有效复位 rst_n。cmd_ready 和 start 同时为高时锁存命令。mode 的 0、1、2 依次表示 HQC‑1、3、5，op 依次表示 KeyGen、Encaps、Decaps。主机提供随机字节，小端 128 位流按 valid/ready 传输。复位中止当前命令，存储内容不会全部清零。

原工作区先执行 `source ./env-pair.sh`，然后进入 `at10/experiments/ring/reuse/thirtysixth/`。离线包解压后进入 `hqc36/rounds/thirtysixth/`。以下前两项用 Python 3.11 即可复核。

~~~bash
bash audit.sh
python3 -B release.py ahead /tmp/hqc36-ahead.zip
python3 -B physical/prepare.py ahead --output /tmp/hqc36-ahead
~~~

在新目录解压推荐 RTL 包，设置 VIVADO_HOME 并将 VCS 加入 PATH，运行 `python3 -B smoke.py`。本地原工程可用 `bash audit.sh --simulate` 重跑局部测试。在全新的构建区用 `bash reproduce.sh ahead` 重跑整机，依赖 VCS、Vivado 2019.1 与 Yosys。物理任务按工程锁串行执行。保留已有记录，构建目录不为空时不要复写。

## 核验边界

各版原始 RTL 与加速 RTL 逐事件对照 42 条命令，另做三项局部 SAT 证明及 2,100 条加速回归。每档 100 组均含四类拒绝。各版布线后网表另测 42 条命令，未反标 SDF。六个含 retain 调度的候选各测 21 次中途复位和 21 条无中断对照。模块级另见[采样](sampler/README.md)、[提前信号](candidates/quarter/README.md)、[解码](candidates/codec/README.md)、[复位](verification/reset/README.md)及[逐拍观测](verification/timeline/README.md)。

综合设 `-max_dsp 0`。脚本在综合、布线、重开检查点三阶段核对实际 DSP 原语，并检查功能网表的命令就绪信号。内部 OOC 时序未约束板级 I/O，尚未上板。本轮未评价功耗、侧信道及跨多次布局的频率稳定性。
