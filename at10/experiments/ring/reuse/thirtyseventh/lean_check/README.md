# 第 37 轮 lean · 六库单读整机回归

[单读版](../candidates/lean/rtl/shared/multiplier/hqc_six_product.sv) 每拍处理一个稀疏位置，使用一条 768 位读窗及一套粗移。与第 36 轮 ahead 保持相同的行步长、端口、整机调度、`keep` 和 `resident`。本实验用单读版评估以周期换取存储节省的代价。

## 计拍与覆盖

每档 100 组已知答案，三档共 2,100 条向量化整机命令，另测 24 条无效命令和 12 次复位，全部通过。每组覆盖密钥生成、封装、有效解封装和修改 u、v、盐、填充的四种拒绝。三档每组五种解封装均实测同拍。每组汇总只计密钥生成、封装及一次有效解封装。

| 档位 | ahead 核心拍均值 | lean 核心拍均值 | lean 含端口拍均值 | 各组固定增量 | 核心均值增加 |
|---|---:|---:|---:|---:|---:|
| HQC‑1 | 12,212.28 | 17,891.28 | 18,744.28 | 5,679 | 46.50% |
| HQC‑3 | 29,408.48 | 47,235.48 | 48,941.48 | 17,827 | 60.62% |
| HQC‑5 | 55,402.06 | 93,629.06 | 96,355.06 | 38,227 | 69.00% |

核心拍从最后输入字握手后算到首个有效输出字前。含端口拍另含命令、输入、输出，扣除测试台主动插入的输入停顿和输出背压。各设计的工作频率须从对应的整机物理实现另行确认。

## 验证边界

[模型生成器](model.py) 逐项核对原 RTL，单独为 VCS 编译临时向量化副本。单路粗移与第 36 轮原始文件中的模块主体一致，直接复用当时的向量旋转、Keccak 和进位链异或变换。精移的两级选择使用向量右移表达。保留原始寄存器级数、读写控制和流水时刻。

[回执检查](review_lean.py) 逐字核对第 0 组原 RTL 与模型的测试输入和参考输出，比较三档 21 条命令的 TIMING 及 PASS 事件。再按相同的 C 参考和向量分片复核两套加速模型，逐条比较档位、操作、端口字数、输入停顿、采样和拒绝比较计数。输出背压按实际输出时间单独复算。全量结果来自向量化仿真，未对原始 RTL 做全量回放或全电路形式等价证明。

## 本机复核

从工作区根目录执行 `source ./env-pair.sh`，进入 `at10/experiments/ring/reuse/thirtyseventh/`。

```bash
python3 -B lean_check/review_lean.py
```

回执位于 `at10/build/reuse/thirtyseventh/lean_check/review.json`。同目录的 `lean/full/summary.json` 与 `lean/full/measurements.csv` 保存按档和逐笔结果。依赖原始 `kem/lean` 记录、第 36 轮 ahead 加速仿真证据、第 33 轮参考输入和本机原语库。

## 在新目录重跑

```bash
work=$(mktemp -d)
python3 -B lean_check/model.py --out "$work"
python3 -B ../thirtyfourth/verification/run.py lean --snapshot "$work/generated" \
    --build "$work" --suite full --parts 12 --jobs 8
python3 -B lean_check/review_lean.py --build "$work" --record
```
