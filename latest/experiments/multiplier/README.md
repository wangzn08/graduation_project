# HQC-1 稀疏乘法器架构实验

两种候选都使用现有 KEM 的八个操作数 bank 和索引接口，支持结果预告、流式输出和常驻结果回读。实验脚本在独立的 ModelSim 库中替换乘法器。正式工程使用八路实现。

| 综合对象 | LUT | FF | BRAM tile | DSP |
|---|---:|---:|---:|---:|
| 现有八路 | 10112 | 2678 | 2 | 0 |
| 四路单时钟，含八 bank 接口适配 | 5720 | 1469 | 2 | 0 |
| 八路四相位预对齐，含私有缓存和折回 | 11062 | 3016 | 20 | 0 |

Vivado 2022.2，Artix-7 xc7a200tfbg484-3，8 ns 约束，乘法器顶层 OOC 综合。共享操作数存储位于顶层之外。三组面积均来自综合报告。125 MHz 可用于同频 AT 估算，尚未验证候选布局布线后的时序。

| 架构 | 权重 67 周期 | 权重 76 周期 | 权重 67 TC AT（eSlice·ms） | 权重 76 TC AT（eSlice·ms） |
|---|---:|---:|---:|---:|
| 现有八路 | 1388 | 1541 | 32.78 | 36.39 |
| 四路单时钟 | 2588 | 2892 | 38.39 | 42.89 |
| 八路四相位预对齐 | 1560 | 1742 | 87.43 | 97.64 |

表中服务周期包含接受 start 的一拍，等于独立测试台日志中 cycles 加一，与工程原有的 1388/1541 口径一致。TC AT = eSlice × 服务周期 / 125000（eSlice·ms）。按 2025 年 IEEE TC 论文，eSlice = max(ceil((LUT + 848 × BRAM + 538 × DSP)/4), ceil((FF + 548 × BRAM + 232 × DSP)/8))。BRAM 计完整块；上述实现的综合报告均是 RAMB36E1，DSP 为 0。论文表 IV 的 AT 对应整机操作，本实验只统计乘法器。[TC 论文第四节](https://doi.org/10.1109/TC.2025.3558044)

四路方案每组处理四个稀疏项，权重 67 和 76 分别需要 17 和 19 组，现有八路分别需要 9 和 10 组。四相位预对齐方案每个稠密字多存前一字的最高三位，读出时选择相位。其余五位移位量仍需选择网络，局部结果还要按地址送到累加 bank 并做模折回。独立单 bank 的原始字、四份预对齐副本、131 位打包三种实现分别使用 0/128/130 个 LUT 和 2/8/2 个 BRAM tile。

| 严格整机测试 | KeyGen | Encaps | Decaps 有效 / 拒绝 |
|---|---:|---:|---:|
| 现有八路，100 组 | 2000 | 5000 | 8000 / 8000 |
| 四路，case_000 | 3144 | 7660 | 13083 / 13083 |
| 四相位，case_000 | 2116 | 5360 | 8727 / 8727 |

表中候选的拒绝路径周期来自数据诊断。两个候选都在正式测试台的发布时间断言处失败。诊断脚本使用测试台副本，放开固定周期及对应提交窗口检查后，分别核对了 case_000 的密钥、密文、共享秘密及 FO 拒绝结果。

## 八路移位量面积归因

保持原乘法器与相同 OOC 设置，只替换 `funnel_shift` 中右移表达式的移位量。完整功能要求支持 0 到 127 的全部位移。下面三个受限版本仅用于分析综合面积。

| 位移范围 | LUT | 其中逻辑 LUT | FF |
|---|---:|---:|---:|
| 0..127（原版） | 10112 | 9088 | 2678 |
| 0..15（仅低 4 位） | 7764 | 6740 | 2621 |
| 0,16,…,112（仅高 3 位） | 7679 | 6655 | 2612 |
| 0 | 5340 | 4316 | 2555 |

四版均使用 1024 个 LUTRAM、2 个 BRAM tile 和 0 个 DSP。以固定位移为参照，仅加细移增加 2424 个 LUT，仅加粗移增加 2339 个 LUT。完整位移相对固定版多用 4772 个 LUT，同时多用 123 个 FF。Vivado 在低 4 位版本中将八个 bank 的两级相位寄存器各从 7 位裁为 4 位，面积差包含综合器对上下游逻辑的裁剪。受限版本不接入正式 KEM，不据此计算有效乘法 AT。

复现命令为 `vivado -mode batch -source latest/experiments/multiplier/synth.tcl -tclargs reference shift_low4 shift_high3 shift_zero`，在仓库根目录执行。

## 稠密操作数写入时生成窗口

`write_windows.sv` 实现独立窗口存储实验。两版均接收地址 0..138 的连续输入（也允许中间停顿），在同一时钟内完成同步读。直接移位版在 RAM 每行存一个 255 位跨字窗口，用完整 7 位偏移选取 128 位。预处理版利用连续两个目标字分配到同一 bank 通常相隔八拍的特点，通过固定移 16 位依次写出八行 143 位窗口。读地址拼接字号和偏移高 3 位，读出后仅按低 4 位移位。两版都按 17669 位环回。预处理版在最后一个输入字被接受后还需九拍，全部行才可读；测试按整向量写入、排空、读取的顺序运行。

| 同接口测试对象 | LUT | FF | BRAM tile |
|---|---:|---:|---:|
| 单 bank（bank 0），直接移位 | 565 | 136 | 4 |
| 单 bank（bank 0），写入预处理 | 393 | 397 | 2 |
| 八 bank，直接移位 | 4375 | 564 | 32 |
| 八 bank，写入预处理 | 3331 | 2654 | 16 |

八 bank 两版都包含共享输入、尾部拼接及独立读口，未包含稀疏乘法的调度或累加器。对照版为提供同接口而存储重叠窗口，正式 KEM 使用共享向量 RAM；此处 BRAM 差额不能外推至整机。八 bank 预处理版减少 1044 LUT，增加 2090 FF。ModelSim 对三次独立装载检查 55308 个窗口，每个窗口逐位与原始向量的模地址结果对比，包含每个 bank 的每行和全部 128 种偏移。两次装载以每拍一个字连写，第三次插入停顿。读阶段每个 bank 每拍可返回一个 128 位窗口。

综合命令为 `vivado -mode batch -source latest/experiments/multiplier/synth.tcl -tclargs win1_ref win1_pre win8_ref win8_pre`。在独立 ModelSim 工作库中编译此目录的 `write_windows.sv`、`tb_write_windows.sv`，运行 `vsim -c work.tb_write_windows -do "run -all; quit -f"`。通过标记为 `WINDOW PASS`。

## 写入预处理接入实际八路乘法器

实验从正式 RTL 生成隔离副本，在现有八路调度、跨环尾处理、累加器和结果输出之外加入三槽窗口缓存（h、u、s）。KEM 副本从向量存储的顺序写口取数。普通输出窗口从前一个物理 bank 读取，粗移选择 RAM 行，低四位仍在读端移位。第 0 路的逻辑字 138 需要处理五位环尾，八路窗口版为此保留原路径。混合版把第 0 路全部交给原路径，省去重复的窗口存储和输出选择。

同器件、8 ns 约束、完整乘法器 OOC 综合。窗口、写侧控制和累加逻辑计在乘法器内，KEM 既有共享向量 RAM 在测量边界外。两项 AT 分别对应权重 67 和 76，按同频 125 MHz、含 start 接受拍的 1388 和 1541 拍计算。

| 完整乘法器 | LUT | FF | BRAM tile | TC eSlice | AT 67 / 76（eSlice·ms） |
|---|---:|---:|---:|---:|---:|
| 正式八路 | 10112 | 2678 | 2 | 2952 | 32.78 / 36.39 |
| 八路窗口加环尾原路径 | 10192 | 4824 | 18 | 6364 | 70.67 / 78.46 |
| 七路窗口、一路直接移位 | 9625 | 4544 | 16 | 5799 | 64.39 / 71.49 |
| 七路窗口、一路直接移位，含交错写入控制 | 9538 | 4550 | 16 | 5777 | 64.15 / 71.22 |

最终版独立乘积 400 组通过，整机 100 组 KeyGen / Encaps / Decaps 有效与拒绝均通过，分别为 2000 / 5000 / 8000 拍。相对正式八路，最终版少 574 个 LUT，多 14 个 BRAM36。在同频同周期下，TC AT 增加 95.70%。

最后一版支持主机交错传入密钥和密文。切换输入槽时，接口保守地等待上一批相位写完。相同的 Encaps 顶层交错测试中，每个密钥输入拍前插入一个密文输入拍，正式版装载等待 0 拍，最终版装载等待 1939 拍；两版 start 后均在 5000 拍返回正确结果。主机装载时间和 start 后的固定服务时间分开计算。若按每拍一个 128 位字连续装入 139 字再启动独立乘法，两种权重的总周期为 1527 / 1680，正式版 AT 为 36.06 / 39.67，最终版为 70.57 / 77.64 eSlice·ms。不同网表综合后的 LUT 差值受映射影响。最终版在 8 ns 约束下综合 WNS 为 +2.880 ns，未做布局布线。

独立测试按三槽轮换，每组加载 139 个稠密字，最后一个字被接受后的下一拍启动乘法。最终版前两组还把密钥槽和密文槽逐字交错写入。原型窗口模块的第 138 行专用于从环尾开始取数，集成版由第 0 路原逻辑处理环尾，无需为它生成一整行窗口。最后八次相位写入可与乘法启动重叠。按相同服务口径无需再加固定排空周期。

从仓库根目录复现最终版：

```powershell
python latest/experiments/multiplier/prepare.py
python latest/experiments/multiplier/integrate_windows.py
vivado -mode batch -source latest/experiments/multiplier/synth.tcl -tclargs reference write_window_guarded
python latest/experiments/multiplier/run_units.py write_window_guarded
python latest/experiments/multiplier/integration.py write_window_guarded --cases 100
python latest/experiments/multiplier/integration.py reference --interleaved-host
python latest/experiments/multiplier/integration.py write_window_guarded --interleaved-host
```

## 当前单时钟实验

`single` 在一个 `clk` 上并行处理相邻的两个 512 位半行。稀疏位置的第 9 位选择偶、奇半行的目的地址，其余低位控制两条移位通路。最后一块仅有 261 个有效输入位，同拍的第二条通路可处理剩余进位。每个指数扫描 18 拍。正式源列表使用单时钟向量库和原八路乘法器，实验入口单独替换乘法器。

| 乘法器，125 MHz 布线 | LUT | FF | BRAM36 | DSP | TC eSlice | 权重 67 / 76 周期 | 对应 AT（eSlice·ms） |
|---|---:|---:|---:|---:|---:|---:|---:|
| 八路 | 10053 | 2678 | 2 | 0 | 2938 | 1388 / 1541 | 32.62 / 36.22 |
| single | 10373 | 3436 | 0 | 0 | 2594 | 1358 / 1520 | 28.18 / 31.54 |

`single` 的建立和保持裕量为 +0.385 / +0.089 ns。面积覆盖乘法器内部累加和结果存储；KEM 共享操作数 RAM 在测量边界外。外部端口连线未做整机时序验证。

该候选通过 400 个独立乘积及 22 个边界用例；接入单时钟整机后，100 组 KAT 的 KeyGen / Encaps / 有效 Decaps / 拒绝 Decaps 分别固定为 2000 / 5000 / 8000 / 8000 拍。SAC 表 4 的 W=512 点为 3052 LUT、1618 FF、0 BRAM、763 eSlice，2611 拍 @ 211 MHz。权重 76 时本候选耗时 12.16 µs，论文点为 12.37 µs；AT 的主要差距在面积。[表 4 原文](https://sacworkshop.org/SAC26/preproceedings/SAC2026_1-final51.pdf#page=15)

以下命令在仓库根目录执行。

```powershell
python latest/experiments/multiplier/run_units.py single
python latest/experiments/multiplier/run_units.py single --edges
python latest/experiments/multiplier/integration.py single --cases 100
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl
```

## 历史对照：宽字读入、半宽计算、环内累加

该实验独立替换 KEM 的乘法器实例。每个稀疏索引单独扫描稠密操作数，外部八个 bank 同拍按顺序返回 1024 位；索引决定内部累加地址与位移。实验包含以下三个对照点。

- `wide` 用单时钟 1024 位移位器和双长累加存储。权重 76 需要 1597 个主时钟。400 个独立乘积通过，但正式 KEM 首组封装和解封装分别需要 5070 和 8169 拍，未达到固定发布期限。
- `fold512` 在同源二倍频时钟上将每个外部字拆成两个 512 位计算拍，共用移位流水线。权重 67 / 76 的周期为 1359 / 1521。该版本保留双长累加存储，在 125 / 250 MHz 的独立实现中时序未收敛。
- `ring512` 将每次 XOR 直接写入环内的 35 行分布式 RAM，权重 67 / 76 的服务周期（含初始化）为 1377 / 1539。五位环尾在 128 位字接口体现为第 139 字只有五位，在 512 位内部数据通路则对应最后一行有 261 位。第 34 行溢出的 251 位异或进独立的环首寄存器。对第 35 行及以上的贡献，利用 `35 × 512 − 17669 = 251` 作固定列重排，低 251 列和高 261 列分别使用相邻的行地址。流水线在相邻更新命中同一行时前递刚写入的数据。

| 布线后的乘法器 | 主时钟 / 内部快时钟 MHz | LUT | FF | BRAM36 | TC eSlice | 权重 67 / 76 AT（eSlice·ms） | 建立 / 保持裕量 ns |
|---|---|---:|---:|---:|---:|---:|---:|
| 正式八路 | 125 / — | 10053 | 2678 | 2 | 2938 | 32.62 / 36.22 | +0.397 / +0.100 |
| 环内累加 | 125 / 250 | 6181 | 5402 | 0 | 1546 | 17.03 / 19.03 | +0.093 / +0.101 |
| 环内累加（另一布线工作点） | 100 / 200 | 6177 | 5402 | 0 | 1545 | 21.27 / 23.78 | +0.203 / +0.065 |

三行均为 DSP0，按主时钟周期计算经过时间，快时钟的两个计算拍已包含在内。权重 76 的同频 TC AT 相对正式八路下降 47.45%。SAC 表 4 的 W=128、512、1024 三个点按原始数据与 TC 口径换算分别为 21.20、9.44、8.18 eSlice·ms。该论文 HQC-1 的权重为 66/75，现工程为 67/76。宽度为 512 的论文点与本实验的乘积延迟均约 12.3 µs，面积仍有 1546 对 763 eSlice 的差距。[SAC 表 4](https://sacworkshop.org/SAC26/preproceedings/SAC2026_1-final51.pdf#page=15)

乘法器 OOC 统计包含索引寄存器、宽字移位器、环内累加器和常驻结果存储。外部共享向量 RAM、KEM 控制器及其既有 MMCM 在边界外。该历史版本的 KEM 使用实际 MMCM 输出；独立实现的两个输入时钟分别施加主周期与半周期约束，快时钟的上升沿相对主时钟偏移四分之一主周期，跨域路径参与时序分析。独立模块布线不覆盖 KEM 顶层的端口互连。

额外边界测试 `ring512_boundary` 将共享向量 RAM 的 1024 位带使能输出寄存器纳入布线。125 / 250 MHz 下全设计建立 / 保持裕量为 +0.137 / +0.081 ns，主域到快域检查了 1063 个端点，建立裕量 +0.356 ns。此测试专门检查输入跨域，不把外部寄存器重复计入上述乘法器面积。独立测试验证 400 个环乘积及 22 个边界用例，覆盖零权重、环尾无效位、跨半块、运算中复位和逐样本服务周期。

将 `ring512` 放入正式 KEM 测试台的独立库，100 组 KeyGen、Encaps、有效和拒绝 Decaps 均通过，发布周期为 2000 / 5000 / 8000 / 8000。完整结果记录在 `latest/build/arch_trials/ring512_kem100.txt`。

在仓库根目录运行以下命令。正式工程的源列表继续选择原八路乘法器。

```powershell
python latest/experiments/multiplier/prepare.py
python latest/experiments/multiplier/run_units.py ring512
python latest/experiments/multiplier/run_units.py ring512 --edges
python latest/experiments/multiplier/integration.py ring512 --cases 100
vivado -mode batch -source latest/experiments/multiplier/route_fold512.tcl -tclargs ring512
vivado -mode batch -source latest/experiments/multiplier/route_fold512.tcl -tclargs ring512_boundary
```

## 复现

从仓库根目录执行，环境需要 ModelSim 和 Vivado，设置 `VIVADO_HOME` 指向 Vivado 安装目录。

```powershell
python latest/experiments/multiplier/prepare.py
python latest/experiments/multiplier/run_units.py
vivado -mode batch -source latest/experiments/multiplier/synth.tcl -tclargs reference four_kem phase4 bank1 bank4 packed
python latest/experiments/multiplier/integration.py four
python latest/experiments/multiplier/integration.py four --data-only
python latest/experiments/multiplier/integration.py phase4
python latest/experiments/multiplier/integration.py phase4 --data-only
python latest/scripts/simulate.py --operation all --cases 100
```

`prepare.py` 从固定提交读取历史四路计算核心，加上当前接口适配，并从 100 组 KAT 输入生成 400 个独立环乘积参考值。其中 300 个采用原始权重 76 的索引，另 100 个用各组 r1 的前 67 个索引覆盖权重 67。综合报告和实验仿真日志位于 `latest/build/arch_trials/`。两个不加 `--data-only` 的候选整机命令会返回失败，以保留正式周期检查的结果。
