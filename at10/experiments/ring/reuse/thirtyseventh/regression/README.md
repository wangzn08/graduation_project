# 第 37 轮 row · 整机已知答案回归

每档使用与第 36 轮 ahead 相同的 100 组 v5.1 向量。每组依次测试密钥生成、封装、有效解封装，以及改动 u、v、盐或填充位的四次拒绝。**向量化仿真副本通过 2,100 条命令，另测 24 条无效命令和 12 次复位。** 每档均有 100 组的五种解封装路径核心拍数相等。

| 档位 | ahead 平均核心拍 | row 平均核心拍 | row 含端口拍 | 每组节约拍 | 核心拍降幅 |
|---|---:|---:|---:|---:|---:|
| HQC‑1 | 12,212.28 | 11,144.28 | 11,997.28 | 1,068 | 8.75% |
| HQC‑3 | 29,408.48 | 26,203.48 | 27,909.48 | 3,205 | 10.90% |
| HQC‑5 | 55,402.06 | 48,240.06 | 50,966.06 | 7,162 | 12.93% |

表中每组只累加密钥生成、封装和有效解封装。核心拍按最后一字输入之后到首字输出之前计。端口数值包含命令、输入和输出，扣除了测试台额外施加的停顿和背压。整机时钟需另查同一版本的物理实现。

## 如何核验

[生成脚本](prepare.py) 核对 row 四个乘法器源文件与第 36 轮其余整机 RTL，保持流水边界、读写时序、采样和控制逻辑。临时模型沿用第 34 轮 Keccak 和累加异或变换。对 1,024 位粗移用向量旋转加三级寄存器代替，低位校正和共享精移按 911、908、896 位逐级截取。[读窗和粗移检查](../candidates/wide/README.md) 单独给出。

[复核脚本](review.py) 重新生成模型，逐项核对源码、编译器输入、仿真程序、测试台、原始向量与输出日志。另把第 0 组的 21 条命令同[原版 RTL](../kem/README.md) 的输入、逐字预期值、TIMING 和 PASS 事件按档位对齐，全部一致。本次全量数据来自加速副本，未做新版本与原始 RTL 的全电路等价证明。

在工作区执行 `source ./env-pair.sh`，进入 `at10/experiments/ring/reuse/thirtyseventh/regression`。已有结果可在本机直接复核。

```bash
python3 -B review.py
python3 -B compare.py
```

[跨版本检查](compare.py) 核对两轮向量与 C 参考摘要、命令顺序、采样及拒绝比较记录，按编号逐组计算节省拍数。原始证据在 `at10/build/reuse/thirtyseventh/regression/`，总表在 `row/full/summary.json`，逐条记录在 `row/full/measurements.csv`。

## 在新目录重跑

需已有 `kem/row` 原始 RTL 冒烟记录、第 33 轮参考向量、VCS 和 Vivado 原语库。以下命令限制为八个仿真进程。

```bash
run=$(mktemp -d)
python3 -B prepare.py --out "$run"
python3 -B ../../thirtyfourth/verification/run.py row --snapshot "$run/generated" \
    --build "$run" --suite full --parts 12 --jobs 8
python3 -B review.py --build "$run" --record
```

## 局部等价与中断

[等价检查](equivalence.py) 从本次原始和向量化快照提取逻辑。Yosys 在不限定初始寄存器的条件下，分别比较四个上升沿后的 1,024 位粗移、两个上升沿后的 896 位精移和组合 Keccak 轮。三项均通过。VCS 用 UNISIM 穷举 448 组 CARRY4 的 16 种输入组合及 8 种 LUT 的 64 种输入。结论限于上述局部二值逻辑。另做了 [21 次中断和跨档恢复](reset/README.md)。

工作区运行 `source ./env-pair.sh` 后，先在 `pair384-work` 运行 `export PATH="$PWD/../tools/proof/bin:$PATH"`，再进入本目录。复核已有记录时用以下命令。

~~~bash
python3 -B equivalence.py
python3 -B reset/run.py
~~~

新建验证目录时，先在默认位置生成主回归快照，然后分别加入 `--run`。等价检查依赖 yowasp-yosys、VCS 和 Vivado UNISIM。
