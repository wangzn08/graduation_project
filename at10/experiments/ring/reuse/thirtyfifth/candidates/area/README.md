# 第 35 轮 · 顶层字段存储与 Keccak 局部融合

两个候选沿用基线文件名、接口和单一时钟，可独立使用。按下表把文件复制到目标候选目录。`physical/prepare.py` 在第 35 轮原 `rtl/sources.f` 上覆盖同路径源，无需额外模块。

| 候选 | 此目录的源 | 目标候选下的路径 |
|---|---|---|
| 字段存储 | [hqc_tri_kem.sv](rtl/kem/hqc_tri_kem.sv) | `rtl/kem/hqc_tri_kem.sv` |
| Keccak | [hqc_keccak_round.v](hash/rtl/shared/hash/hqc_keccak_round.v) | `rtl/shared/hash/hqc_keccak_round.v` |

## 字段存储

两个 16×64 位的分布式存储器分别保存 128 位数据的低半和高半。地址 0、1 放私钥种子，2、3 放公钥种子，4、5 放 G 的候选密钥，6、7 放 J 的拒绝密钥，8 放盐。输入阶段并行写两半，海绵挤出阶段按 `xi[0]` 单写一半。各字段独占地址，吸收与发送分时读同一端口。中途复位中止事务，存储内容不清零。

`FLUSH` 准备首个响应地址，只有输出握手才切换至下一字。解封装仍在 J、重加密与比较流水均完成后依据 `mismatch` 选择。密文和公钥多项式仍从原有 BRAM 读取。

第 34 轮 zeta 的加速 VCS 快照只替换此顶层，分别重跑 42 条冒烟及 2,100 条完整命令。三档各 100 组，含四类拒绝和端口停顿。逐字输出、控制、计拍、采样与 FO 日志均与 zeta 一致。单独的无 DSP 整机须使用本轮正式快照复验。

Yosys 0.48 按 `synth_xilinx -family xc7 -nodsp` 映射顶层，PKE、海绵和采样器作为黑盒。FF 从 2,434 降到 1,286，RAM32M 从 11 增至 33，RAMB36E1 保持 8。逻辑 LUT 原语从 11,964 降至 5,630。Yosys 对动态位选和写使能的展开与 Vivado 差异很大，不能将这一差值套用到整机。物理资源和频率以本轮整机报告为准。

## Keccak

zeta 布线后前 25 条建立时间路径中，20 条终止于第 17、18 通道。目标通道 19 的 θ 输出只供同一行三个 χ 结果使用。将其异或拆为旋转后的原状态与列差分，直接接到第 17、18 通道共享 LUT6_2 的五个输入，第 19 通道本身也直接计算。少实例化 32 个 θ LUT6_2，其余行以及轮常量路径不变。差分信号扇出增加，时序收益取决于布线。

`PACKED_UPDATE=1`、`FUSED_CHI=0` 下，以 zeta 为对照进行 Yosys SAT。1,600 位状态、64 位吸收字、5 位轮号和 1 位轮选择均自由，全部 1,600 个输出的二值组合结果相等。此项与上面的顶层仿真相互独立。

## 复核

从当前目录运行 [check.py](check.py)。使用第 34 轮工作区的 `verification/zeta` 快照、原始向量和回执。VCS 需 `VIVADO_HOME` 下的原语库，Yosys 可通过 `--yosys` 指定可执行文件。测试在当前目录自动创建和清理临时目录，不运行 Vivado。[结果摘要](evidence.json) 记录各自的输入 SHA‑256 和关键计数。

~~~sh
python3 -B check.py smoke
python3 -B check.py full --jobs 6
python3 -B check.py map
python3 -B check.py sat
~~~
