# 第三十三轮 · HQC v5.1 三档共享 KEM

[整机顶层](rtl/kem/hqc_tri_kem.sv)在同一条 `clk` 上运行 HQC-1、3、5。三档和三种操作共用一份 Keccak 轮函数、一套定重采样器、一个第十五轮 octmask 收发器。解封装从压缩私钥重建公钥，解码消息后重加密，逐字比较收到的 `u,v`，并计算隐式拒绝密钥。外部只收到选出的 32 字节密钥。

## 主要结果

同一套硬件支持三档。两版均通过 300 组官方 KAT 和 1,200 条衍生拒绝路径，另对两组官方样本做了布线后功能网表回放。下表按密钥生成、封装和有效解封装合计，每档取 100 组均值。

| 档位 | 原版 µs | 并行版 µs | 并行版 AT（eSlice·ms） | 相对原版 AT 变化 |
|---|---:|---:|---:|---:|
| HQC-1 | 209.568 | 198.722 | 2527.152 | −5.45% |
| HQC-3 | 443.868 | 417.523 | 5309.637 | −6.21% |
| HQC-5 | 769.171 | 729.322 | 9274.784 | −5.46% |

并行版采用 46,708 LUT、41,553 FF、3 BRAM36 等效块、3 DSP，复核频率 87.527 MHz。原版为 90.909 MHz。两版均低于 200 MHz 探索目标，面积超过 HQC-1 上限，只作跨档实验对照，未替换专用版。并行版三档的延迟和等效 AT 仍高于 Zhang 等人的表 IV。[论文初稿](PAPER.md)说明比较口径与限制。

下一步优先处理采样器乘加路径和向量存储写口。[独立 RAM 实验](memory/README.md)复现了块 RAM 推断失败，并验证了将写地址与数据预先选通的写法。此改动尚未集成到本轮 KEM。

## 接口

复位 `rst_n` 低有效，状态在上升沿复位。`start && cmd_ready` 锁存请求，`mode=0/1/2` 对应 HQC-1/3/5。空闲时任一命令字段为 3 均不接收。忙时忽略新请求。输入和输出分别通过 `valid && ready` 传输，末字输出握手后 `done` 拉高一拍。

| op | 操作 | 输入顺序 | 输出顺序 |
|---|---|---|---|
| 0 | KeyGen | seed_kem | seed_ek, s, dk |
| 1 | Encaps | seed_ek, s, m, salt | u, v, salt, K |
| 2 | Decaps | dk, u, v, salt | K |

每个字段另起一个 128 位字，首字节占低 8 位，尾字高位补零。`seed_kem`、`seed_ek`、`dk`、`K` 各 32 字节，`salt` 为 16 字节。其余长度如下。

| 档位 | n 位 | s 或 u 字节 | v 字节 | m 字节 | 每次解封装比较字数 |
|---|---:|---:|---:|---:|---:|
| HQC-1 | 17669 | 2209 | 2208 | 16 | 277 |
| HQC-3 | 35851 | 4482 | 4480 | 24 | 561 |
| HQC-5 | 57637 | 7205 | 7200 | 32 | 901 |

外部提供随机输入，测试用 [C 驱动](tb/reference.c) 的确定性字节只用于回归。复位可中止请求，未实现敏感存储擦除。

## 两组定向回归

同一实例连续通过 **42 条命令**。每组按操作轮换三档，依次执行 KeyGen、Encaps、有效 Decaps 和四种单比特篡改。HQC-1 使用仓库向量 000、001。HQC-3/5 用 SHAKE256 从公开标签生成输入。整机输出逐字比对仓库 v5.1 C 实现，Python 另用原始密文字节复算拒绝函数 J。官方向量的批量验证另见 [kat](kat/)。

* 四种篡改依次翻转 `u` 首字节最低位、`v` 末字节最高位、`salt` 末字节最低位、`u` 末字节未使用的最高位。最后一种保留了传输字节与环上有效位的差别。
* 开始前拒绝两条非法命令，并在 HQC-5 密钥采样时复位一次。此后不复位，忙时持续插入其他命令脉冲。第二组暂停输入并施加输出背压，共观测输入等待 1611 拍、输出等待 1768 拍。测试台逐拍检查输出保持与最终长度。
* [采样专项](sampling.py)在同一采样器上依次执行三档两种算法，六组均通过。逐位置核验每次写入并回读位置表和整幅有效位图。每档密钥采样各触发 6 次越界拒绝和 6 次重复重抽。加密采样包含全 0、全 1 和混合候选，三档分别触发 77、114、150 次冲突回退。

下表为第一组无背压实测拍数。每格按“计算拍数 / 总拍数”列出。计算从最后输入握手后开始，到首次可输出前结束。总拍数包括 1 拍命令、输入、计算和输出，含相应的停顿。

| 档位 | KeyGen | Encaps | 有效 Decaps | 四类拒绝各次 |
|---|---:|---:|---:|---:|
| HQC-1 | 2654 / 2800 | 5582 / 6006 | 10813 / 11096 | 10813 / 11096 |
| HQC-3 | 5540 / 5828 | 11909 / 12760 | 22902 / 23469 | 22902 / 23469 |
| HQC-5 | 9423 / 9881 | 20563 / 21924 | 39947 / 40854 | 39947 / 40854 |

同一样本四类拒绝均完成全部比较，拍数与有效解封装一致。密钥采样仍会重试，两组的计算拍数可不同。这些样本不能证明恒时性，仿真时钟也不能用来推断布线频率或面积。

## 复核与重跑

工作区从 `/home/ICer/hqc` 进入。离线包直接在包含本文件的目录运行最后一行。依赖 Python 3.11、GCC、Icarus Verilog 和 vvp。

```bash
source env-pair.sh
cd at10/experiments/ring/reuse/thirtythird
python3 -B verify.py
```

默认命令在临时目录重编三档 C 参考、重建输入和预期结果、复核 VCS 日志与[结果摘要](results.json)，并用 Icarus 重跑采样专项。`python3 -B sampling.py` 可单独运行专项。

要实际重跑 VCS，需配置 `VIVADO_HOME`，提供 `glbl.v` 和 `unisims/LUT6_2.v`。指定一个尚不存在的目录，程序会按 [rtl/sources.f](rtl/sources.f) 编译[测试台](tb/tb_tri_kem.sv)并与摘要比较。

```bash
python3 -B verify.py --run "$(mktemp -d)/suite"
```

原始记录在 `at10/build/reuse/thirtythird/suite/`。离线包对应 `evidence/suite/`，包含 `commands.json`、`compile.log`、`vectors.txt` 和 `run.log`。离线 C 源及头文件位于 `reference/model_v51/`，HQC-1 的两组 `dk,m,salt,ek,ct,key` 文件位于 `reference/vectors_v51/`。默认离线复核无需 VCS 或厂商仿真库。

## 完整回归与并行调度

[论文初稿](PAPER.md) · [官方向量回归](kat/README.md) · [逐沿分解](profile/README.md) · [重加密与 J 并行实验](overlap/README.md)

三档各有 100 组官方向量，每组运行三项有效操作和四种拒绝。原版使用 [rtl/sources.f](rtl/sources.f)，并行版使用 [overlap/rtl/sources.f](overlap/rtl/sources.f)，仅替换顶层。两版执行相同的 12 个分片，各 2,100 条命令。额外的六组并行专项还记录密文读口冲突与复位恢复。

[原版布线](physical/RESULTS.md)与[并行版布线](physical/PARALLEL.md)各自采用一份完整实现。两份物理报告的每档频率、面积和计拍都来自相应版本。三档收发器来自第 15 轮，和第 31 轮 HQC‑1 专用六库实现分开计量。

完整工作区或离线包内执行 `bash audit.sh`。这会检查上述定向测试、两份官方向量回归、阶段分解、并行专项、功能网表日志和时序报告。离线另需 OpenSSL 命令行与 sha256sum。原始报告保存在 `evidence/{physical,parallel}/`，离线复核不会调用 Vivado 或 VCS。

## 从源码重新实现

已有构建记录的工作区请在新副本中重跑，保留原始测量。先按 [KAT 说明](kat/README.md) 准备测试输入与 RTL 记录，再按 [并行专项](overlap/README.md) 生成端口对照记录。需 Vivado 2019.1、VCS 和工作区的公共锁脚本。在本轮根目录运行以下命令。

```bash
bash physical/run.sh all
python3 -B physical/gate.py --run
python3 -B physical/check.py --record

bash physical/run.sh all parallel
HQC33_BUILD=parallel python3 -B physical/gate.py --run
HQC33_BUILD=parallel python3 -B physical/check.py --record
```

`physical/run.sh` 可按 `synth`、`route`、`speed` 分阶段运行，分别在 `at10/build/reuse/thirtythird/{physical,parallel}/` 生成综合、布线与时钟复核结果。网表检查以原测试台自动移除内部探针，保留握手、逐字输出、忙时请求、背压与中断检查，再将每条命令的端口时序与 RTL 对照。发布包使用 `python3 -B package.py 新路径.zip`，先在临时解压目录完整复核。
