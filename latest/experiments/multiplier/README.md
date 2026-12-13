# HQC-1 稀疏乘法器架构实验

## 当前正式乘法器

[直接型稀疏 FIR](../../rtl/shared/multiplier/hqc_mul_fir.v) 在 `latest/rtl/sources.f` 内。KEM 选用两个 512 位抽头，参数为 `TAPS=2, NATIVE_LOAD=1, ONE_STORE=1, SERIAL_RESULT=1`。一个输出块的第 j 位等于所有稀疏位置 s 对应的 `A[(512 × block + j − s) mod 17669]` 的异或。硬件每拍处理两个位置，35 个输出块按次序完成，权重为奇数时屏蔽最后一个无效抽头。

共享向量 RAM 顺序接受 18 个读请求，末组有 3 个有效 bank。两个抽头各保存一份稠密输入以提供独立读地址，奇、偶两个 512 位字存储体在同一上升沿装载。输入末尾拼接环首 511 位。完成一个块时锁存 512 位结果，计算下一块期间逐拍写入同一份 139 × 128 位结果 RAM。每块最多写四拍，末字仅五位有效。从 `start` 到 `done` 由乘法器持有结果 RAM，主机随后可读写。流接口连续发布 139 个字。

```powershell
python latest/experiments/multiplier/run_units.py firserial
python latest/experiments/multiplier/run_units.py firserial --edges
python latest/scripts/simulate.py --operation all --cases 100
vivado -mode batch -source latest/scripts/implement_multiplier_ooc.tcl
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs firserial 6.667
```

### 单时钟布线实测

目标器件为 xc7a200tfbg484-3。面积包含乘法器的输入副本、抽头、结果 RAM 和流接口。上游向量库、索引存储及 KEM 控制器在边界外。最后两列依次为权重 67 / 76 的结果，AT 单位为 eSlice·ms。

| 架构 | MHz | LUT | FF | BRAM36 / DSP | TC eSlice | 周期 | AT |
|---|---:|---:|---:|---:|---:|---:|---:|
| 旧八路 | 125 | 10053 | 2678 | 2 / 0 | 2938 | 1388 / 1541 | 32.62 / 36.22 |
| 上轮 compact | 125 | 10222 | 4956 | 0 / 0 | 2556 | 1305 / 1458 | 26.68 / 29.81 |
| 双抽头 FIR，结果暂存与常驻存储分开 | 125 | 10211 | 5956 | 0 / 0 | 2553 | 1308 / 1461 | 26.71 / 29.84 |
| 双抽头 FIR，四个结果 bank 并写 | 125 | 10664 | 5917 | 0 / 0 | 2666 | 1308 / 1461 | 27.90 / 31.16 |
| 九个输入 bank，每拍装两段 | 125 | 11013 | 5692 | 0 / 0 | 2754 | 1385 / 1513 | 30.51 / 33.33 |
| 九个输入 bank，每拍装三段 | 125 | 11254 | 5799 | 0 / 0 | 2814 | 1337 / 1465 | 30.10 / 32.98 |
| **正式双抽头 FIR，逐字写回** | **125** | **9474** | **6425** | **0 / 0** | **2369** | **1305 / 1458** | **24.73 / 27.63** |
| 上轮 compact | 150 | 10228 | 4961 | 0 / 0 | 2557 | 1305 / 1458 | 22.25 / 24.86 |
| **正式双抽头 FIR，逐字写回** | **150** | **9473** | **6425** | **0 / 0** | **2369** | **1305 / 1458** | **20.61 / 23.03** |

125 MHz 下，四个结果 bank 并写的版本用了 8452 个逻辑 LUT、2212 个存储 LUT。逐字写回使这两项降至 7432、2042，FF 增加 508 个。与 compact 相比节省 748 个 LUT，增加 1469 个 FF，TC eSlice 仍由 LUT 决定。建立 / 保持裕量在 125 MHz 为 +1.005 / +0.064 ns，在 150 MHz 为 +0.339 / +0.076 ns。[125 MHz 资源](../../build/firserial_mul_area.rpt) · [125 MHz 时序](../../build/firserial_mul_timing.rpt) · [150 MHz 时序](../../build/firserial_150m_mul_timing.rpt)

SAC 表 4 的 W=512 点为 3052 LUT、1618 FF、0 BRAM、763 eSlice，2611 拍 @ 211 MHz，折算 AT 为 9.44。W=1024 点为 4579 LUT、3146 FF、0 BRAM、1145 eSlice，1472 拍 @ 206 MHz，AT 为 8.18。以上两组论文周期均对应权重 66。按论文公式推算权重 76 时，两个论文点的 AT 分别为 10.85 和 9.40；本工程双抽头 FIR 在 150 MHz 的 AT 为 23.03。[SAC 表 4](https://sacworkshop.org/SAC26/preproceedings/SAC2026_1-final51.pdf#page=15) · [TC 面积口径](https://doi.org/10.1109/TC.2025.3558044)

正式配置通过 400 个独立环乘积和 31 个边界用例，包括流式结果以及主机对常驻结果 RAM 的覆写和读回。整机回归按 100 组 KAT 检查 KeyGen、Encaps、有效 Decaps 和拒绝 Decaps，逐项固定为 2000、5000、8000 和 8000 拍。[乘积测试](../../build/firserial_unit.txt) · [边界测试](../../build/firserial_edges.txt) · [整机记录](../../build/fir_serial_release_kem100.txt)

## 单通路 W=1024 对照实验

[候选 RTL](../../rtl/shared/multiplier/experiments/hqc_mul_sac1024.sv) 采用指数外循环，一个指数用 18 拍更新 18 行部分和。控制器从该指数之后的第一个输出块边界起步，沿环扫描全部输出块。两级移位器共用相邻输入行，累加器按 18 行 × 1024 位组织，首个指数直接覆盖旧值。输入端从 KEM 共享向量库读取，保留首行以拼接环尾。末行只有 261 个有效位，跨越输出末行时输入位置递增 261。扫描顺序和外部请求地址取决于指数，给定权重时周期固定。结果通过现有的 128 位 KEM 接口连续发布并写入常驻 RAM。

125 MHz 布线后，候选使用 10647 LUT、5772 FF、0 BRAM、0 DSP，对应 2662 TC eSlice。权重 67 / 76 分别耗时 1360 / 1522 拍，AT 为 28.96 / 32.41 eSlice·ms。与同频正式 FIR 相比，权重 76 的 AT 上升 17.3%。存储 LUT 从 2042 降至 1364，逻辑 LUT 从 7432 增至 9283。在候选布线网表中按单元名前缀统计，粗移、细移分别关联 3772、3084 个 LUT 原语，相邻行选择与保存关联 2065 个。原语计数可包含映射到同一物理 LUT 的逻辑。[面积](../../build/sac1024_mul_area.rpt) · [时序](../../build/sac1024_mul_timing.rpt) · [原语名称](../../build/sac1024_logic_names.txt)

125、150 和 206 MHz 的 WNS 分别为 +0.365、−0.197 和 −1.437 ns，三个约束中只有 125 MHz 达到时序。后两次布线的最差建立路径都是从状态寄存器到输入位置寄存器。400 个参考乘积和 36 个边界用例通过。100 组整机 KAT 中，KeyGen、Encaps、有效与拒绝 Decaps 分别固定为 2000、5000、8000 和 8000 拍。[150 MHz 报告](../../build/sac1024_150m_mul_timing.rpt) · [206 MHz 报告](../../build/sac1024_206m_mul_timing.rpt) · [整机回归](../../build/sac1024_kem100.txt)

复现实验时在工程根目录运行以下命令。候选通过独立入口替换测试实例，正式 KEM 的 `rtl/sources.f` 仍选择双抽头 FIR。

```powershell
python latest/experiments/multiplier/run_units.py sac1024
python latest/experiments/multiplier/run_units.py sac1024 --edges
python latest/experiments/multiplier/integration.py sac1024 --cases 100
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs sac1024 8.000
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs sac1024 6.667
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs sac1024 4.854
```

SAC 公式为 `L = w × (D + 4) + D + 2`，其中 `D = ceil(n/W)`。W=1024 的 1472 拍对应 w=66，在 w=76 时推算为 1692 拍；使用论文的 1145 eSlice 与 206 MHz，分别得到 8.18 与 9.40 eSlice·ms。同权重下正式 FIR 在 150 MHz 的 AT 是论文 W=1024 点的 2.45 倍。[论文第 4.1 节与表 4](https://sacworkshop.org/SAC26/preproceedings/SAC2026_1-final51.pdf#page=14)

## fused1024

[融合候选 RTL](../../rtl/shared/multiplier/experiments/hqc_mul_fused1024.sv) 沿用 SAC 候选的指数外循环和 18 × 1024 位原位累加器。输入端从双抽头 FIR 借用顺序预装载和环首补位。每次非零权重的乘法顺序读取共享向量库 18 行，随后仅访问本地存储。32 个物理列各读本列和相邻列的 32 位数据，完成列内细移后按整列循环置换，输出一个 1024 位片段。每个指数遍历 18 个输出片段，首个指数覆盖累加器。完整乘积经过现有的 139 字连续流和主机常驻读写接口交付。

权重 67 / 76 分别实测 1376 / 1538 拍。125 MHz 的布线结果为 10800 LUT、3648 FF、0 BRAM、0 DSP（2700 TC eSlice），对应 AT 为 29.72 / 33.22 eSlice·ms。相对上一个直接读取外部 RAM 的单通路候选，组合逻辑从 9283 降至 8039 LUT，存储从 1364 增至 2761 LUT，总计多用 153 LUT 和 16 拍。150 MHz 约束下为 10821 LUT、3655 FF、2706 TC eSlice，权重 76 的 AT 为 27.75。125 / 150 MHz 的建立裕量分别为 +0.200 / +0.113 ns，保持裕量分别为 +0.146 / +0.108 ns。相同频率下正式 FIR 的权重 76 AT 为 27.63 / 23.03，继续作为默认实现。[125 MHz 资源](../../build/fused1024_mul_area.rpt) · [150 MHz 时序](../../build/fused1024_150m_mul_timing.rpt)

在工程根目录调用以下独立入口。资源边界包括输入预装载存储、对齐电路、累加器和输出接口，外部共享向量库由 KEM 提供。

```powershell
python latest/experiments/multiplier/run_units.py fused1024
python latest/experiments/multiplier/run_units.py fused1024 --edges
python latest/experiments/multiplier/integration.py fused1024 --cases 100
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs fused1024 8.000
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs fused1024 6.667
```

## 历史八路对照与候选

下列早期候选使用 KEM 的八个操作数 bank 和索引接口，支持结果预告、流式输出和常驻结果回读。历史八路实现通过独立仿真库的 `reference` 入口复现。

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

## 单时钟输出块求和实验

`chunk` / `chunk32` 顺序装入一个 1024 位稠密块，让所有稀疏项复用它，以读地址完成粗对齐。为赶上 Decaps 的 8000 拍期限，按奇偶行并行初始化累加器。`gather` 系列改为逐块生成环内输出，每次乘法按序读取稠密操作数的 18 个块，在末尾拼接环首。输出起点按 `(1024 * tile − index) mod 17669` 寻址。各物理 bank 将结果按粗偏移分别 XOR，再按输出字次序归并。最后一个块的计算与连续 139 字的输出重叠。该轮测试以原八路乘法器为正式对照。

下表为 xc7a200tfbg484-3 乘法器独立布线，面积包含本地缓存、累加和常驻结果存储。所有配置 DSP 均为 0。周期和 AT 两栏按权重 67 / 76 排列。单时钟 150 MHz 使用工程现有 6.667 ns 约束，未进行整机布线。

| 乘法器 | MHz | LUT | FF | BRAM36 | TC eSlice | 周期 | AT（eSlice·ms） | 建立 / 保持裕量 ns |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 上轮 single | 125 | 10373 | 3436 | 0 | 2594 | 1358 / 1520 | 28.18 / 31.54 | +0.385 / +0.089 |
| chunk，64 位 | 125 | 11971 | 4149 | 0 | 2993 | 1374 / 1536 | 32.90 / 36.78 | +0.201 / +0.059 |
| chunk32，32 位 | 125 | 12245 | 4261 | 0 | 3062 | 1374 / 1536 | 33.66 / 37.63 | +0.415 / +0.063 |
| gather，128 位 | 125 | 10831 | 4884 | 2 | 3132 | 1305 / 1458 | 32.70 / 36.53 | +0.120 / +0.081 |
| gather64，64 位 | 125 | 10142 | 4956 | 2 | 2960 | 1305 / 1458 | 30.90 / 34.53 | +0.703 / +0.057 |
| gather32，32 位 | 125 | 10431 | 4984 | 2 | 3032 | 1305 / 1458 | 31.65 / 35.37 | +0.219 / +0.061 |
| compact，64 位，索引使用 LUTRAM | 125 | 10222 | 4956 | 0 | 2556 | 1305 / 1458 | 26.68 / 29.81 | +0.501 / +0.080 |
| 上轮 single | 150 | 10400 | 3441 | 0 | 2600 | 1358 / 1520 | 23.54 / 26.35 | +0.207 / +0.088 |
| compact | 150 | 10228 | 4961 | 0 | 2557 | 1305 / 1458 | 22.25 / 24.86 | +0.148 / +0.072 |

`gather64` 的 2 个 RAMB36E1 用于存储 10 组 120 位索引。`compact` 明确使用分布式 RAM，综合映射为 20 个 RAM32M。独立测试通过 400 个参考乘积与 31 个边界用例，含零权重、中途复位、环尾、同桶碰撞和短权重交界。100 组整机 KeyGen / Encaps / 有效及拒绝 Decaps 保持 2000 / 5000 / 8000 / 8000 拍。直接分块发布的 `burst` 在第一组 Decaps 的 FO 比较第 0 字失败；提前开始连续发布的中间版本在 Decaps 状态 37 超时。上表使用通过固定期限验收的连续发布时机。

细移位诊断使用独立的两次综合。保持全部运算时使用 11728 个综合 LUT；把可变 64 位细移位替换为固定选段后为 7651 个，相差 4077 个，其中组合逻辑差 3373、存储 LUT 差 704。该差值包含综合工具同时删除的跨字输入路径。固定选段无法生成正确乘积。可工作的 compact 在 125 MHz 布线后仍有 3965 个 LUT 用于存储。按权重 76 的 1458 拍，即使在 150 MHz，达到 SAC W=512 的 9.44 eSlice·ms 也要求面积约在 971 eSlice 以内，折合约 3884 个 LUT（0 BRAM、0 DSP 且 LUT 主导）。[SAC 表 4](https://sacworkshop.org/SAC26/preproceedings/SAC2026_1-final51.pdf#page=15)

在仓库根目录执行下列命令可复现最终候选。布线报告位于 `latest/build/compact_mul_*.rpt` 和 `latest/build/compact_150m_mul_*.rpt`，诊断报告位于 `latest/build/arch_trials/gather_diagnosis/`。

```powershell
python latest/experiments/multiplier/run_units.py compact
python latest/experiments/multiplier/run_units.py compact --edges
python latest/experiments/multiplier/integration.py compact --cases 100
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs compact 8.0
vivado -mode batch -source latest/experiments/multiplier/route_single.tcl -tclargs compact 6.667
vivado -mode batch -source latest/experiments/multiplier/diagnose_gather.tcl
```

## 当前单时钟实验

`single` 在一个 `clk` 上并行处理相邻的两个 512 位半行。稀疏位置的第 9 位选择偶、奇半行的目的地址，其余低位控制两条移位通路。最后一块仅有 261 个有效输入位，同拍的第二条通路可处理剩余进位。每个指数扫描 18 拍。该轮对照使用单时钟向量库和原八路乘法器，实验入口单独替换乘法器。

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

在仓库根目录运行以下命令。此处为历次架构的独立复现入口。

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
