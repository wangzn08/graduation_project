# 六库双路环乘独立评估

在第 36 轮目录中执行以下命令。物理任务使用工程锁，三档共用同一份 XC7A200T‑3 布线。四个源文件按 `sources.f` 冻结自 `designs/ring`，与同轮 `physical/ring/rtl` 及已有的 `designs/pack` 逐一核对。原始证据保存在 `at10/build/reuse/thirtysixth/{physical/solo,standalone}`。

## 复核与重跑

```bash
python3 -B standalone/score.py
```

默认离线复核源码、原始报告、两份网表、测试台和日志。仅需 Python 3.11。可用 `--build 路径` 指向同时含 `physical` 和 `standalone` 的证据根目录。加 `--live` 还会核对本地 VCS 可执行文件、输入和原语库。

从冻结构建进行新实验时，先从工作区根运行 `source ./env-pair.sh`，再进入第 36 轮。以下步骤新建目录，保留已有证据。

```bash
bash standalone/run.sh all
python3 -B standalone/sim.py rtl
python3 -B standalone/sim.py gate
python3 -B standalone/score.py --record
```

- Vivado 2019.1 使用 3.500 ns 布局引导，布线后恢复到 5.000 ns 并重开检查点，以 25 ps 步长复查同一布线。要求建立余量至少 15 ps，保持和脉宽余量非负。综合禁用 DSP，三个阶段均核对零 DSP。
- 测试台只在第 34 轮 `ring/tb_six.sv` 上增加 `resident=0`。第 34 轮 `ring/test.py` 提供 GF(2) 整数参考。VCS 跑 36 笔，每笔完整装载稠密向量，含停顿和只复用位置表的对照。布线后取 `physical.v` 与 UNISIM 跑前三笔，核对每字和首末时刻。功能仿真无 SDF，内部时钟未约束板级 I/O。
- `--record` 从原始证据创建 `solo.json`，已存在时仅核对。评分只用三档首次无停顿、无复用的请求，重量为 66、100、131。起点是接收 start 的上升沿，终点是最后一字与 done 同时有效。稠密字和位置并行加载，计入预排、延拓、乘法流水及拼字。

## 论文对照

[Zhang 等，TVLSI 2026，表 III](https://doi.org/10.1109/TVLSI.2026.3729873) 见第 3842 页。`table_III.csv` 保留 19 行数据，Zhang 对应论文的本工作，`-` 表示未列。核心列交叉核对第 34 轮 `physical/zhang-2026.json`。原论文 PDF 摘要见 `solo.json`。文献表格包含不同 FPGA 系列，接口和计时边界可能有差异。

`comparison` 逐行保留原文 EqS、延迟和 ATP。表 III 未列 DSP，按 0 复算。统一面积为 `max(ceil((LUT+848B)/4), ceil((FF+548B)/8))`，B 表示 BRAM36。复算 AT 为 `eSlice × 周期数 / (1000 × MHz)`，单位 eSlice·ms。对比采用整数 eSlice·ps 交叉相乘，同时严格低于论文原列和统一口径复算值才计通过。整机内部共享环乘须另取对应整机的层次资源、频率和实际输入等待。
