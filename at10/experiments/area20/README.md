# HQC v5.1 整机 20,000 LUT 实验

## 20,000 LUT 内的 AT 优化

[四版对比、单项耗时与复现](parallel/README.md)。双抽头 pair384 使用 19,936 LUT、16,306 FF、26.5 个 BRAM36 等效和 0 DSP。整机 OOC 在 8.257 ns 下通过时序，百组回归的密钥生成、封装、解封装分别为 3,220 / 6,120 / 11,100 拍。总 AT 为 1,789.33 eSlice·ms，比原 384 位版下降 45.69%，仍高于 Zhang 39.37%。强制 Y 尝试 300 次会超期，全部合法种子的固定周期仍待证明。

目标为 XC7A200T-3 上完整 `hqc_kem_top` 布线后总 LUT ≤20,000，包含 LUTRAM。保持 HQC-128 v5.1 的输入输出和一个全局时钟。本轮按 LUT 和实际耗时选型，原 AT 指标仅保留在报告中。BRAM36 等效数按 RAMB36 + RAMB18/2 计算，同一共享实例只计一次。[前版口径与文献基线](../../README.md)

## 减少 LUT 并控制耗时

**优先保留速度时选 17,846 LUT 的编码 ROM 版**。与原版相比少 2,086 LUT，增加 5.5 个 BRAM36 等效，三项合计耗时缩短 5.44%。最低 LUT 版为 17,499 LUT，合计耗时增加 7.26%。384 位版比 17,846 LUT 版多用 143 LUT 和 3.5 个 BRAM36 等效，合计耗时再缩短 67.13 µs。

本轮以原 256 位版的 6,400 / 13,200 / 24,200 拍为参照。排序优先考虑布线后的 LUT，再看三项的发布拍数和实际耗时。每项从接受启动到结果发布计时，合计耗时按三项拍数之和乘以布线后通过时序检查的时钟周期计算。表中均为相同器件、单个顶层 `clk`、0 DSP，BRAM 按 36 Kb 折算。各行的报告记录完整顶层面积和时序裕量。

| 实现 | LUT | FF | BRAM36 等效 | 三项发布拍数 | 周期 ns | 合计 µs |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [原 256 位](../../docs/area20-low256-routed.json) | 19,932 | 15,072 | 27 | 6,400 / 13,200 / 24,200 | 8.179 | 358.24 |
| [窗口存储与共享位图](../../docs/area20-sweep2-routed.json) | 17,984 | 14,795 | 28 | 6,400 / 13,200 / 24,200 | 7.875 | 344.93 |
| [增加编码 ROM，复用吸收通路](../../docs/area20-rom256-routed.json) | 17,846 | 14,776 | 32.5 | 6,400 / 13,200 / 24,200 | 7.734 | 338.75 |
| [256 位索引直写](../../docs/area20-direct256-routed.json) | 17,500 | 14,453 | 32.5 | 6,400 / 13,200 / 24,200 | 8.687 | 380.49 |
| [256 位非对称位图与预取](../../docs/area20-prefetch256-routed.json) | 17,499 | 14,398 | 34 | 6,400 / 13,200 / 24,200 | 8.773 | 384.26 |
| [384 位索引直写](../../docs/area20-direct384-routed.json) | 17,989 | 15,230 | 36 | 4,900 / 9,900 / 18,000 | 8.281 | 271.62 |

### 节省 LUT 的位置

- 每个输入字带来两个相差 64 位的重叠窗口，双端口 BRAM 同时写入两个窗口。乘法时用高位地址选择窗口，低 6 位控制移位。256 位输出使用 320 位窗口，384 位输出使用 448 位窗口。两种宽度分别计算 70 和 47 个块，末字只保留 5 个有效位。
- Support1 查重和 Support2 稠密向量共用 139×128 位 BRAM，逐行清零与等待随机输入或环乘重叠。去除每个位置组的有效位、低 128 位寄存器和旁路选择器后，首个对照中的 `u_sampler` 从 2,144 降到 1,072 LUT。
- 两个种子共用 SHAKE 的消息吸收异或器。编码器用同步 ROM 预取每次 RS 反馈的 30 个域乘积和下一组 RM 码字，输出受阻时保持当前码字。两个编码表由 v5.1 生成多项式和坐标映射生成。[生成及比较程序](encode_tables.py)
- 索引直写版将采样位置写入乘法器的 128×15 位 BRAM，同一位置集可以跨多次乘法使用。省去 `u_y_idx` 和八路索引搬运。分层统计中编码器属于 `u_codec`，汇总以顶层一行计数。[各共享实例、回归与网表检查](../../docs/area20-checks.json)

- 最低 LUT 版把 Support2 查重位图分为四个 RAMB18E1，每个 A 口逐位读写，B 口每拍清空 16 位，候选序列另用一个 RAMB18E1 预取。首个实现把两个读地址直接写在不同分支，Vivado 用寄存器实现候选序列，整机为 17,829 LUT。改用一个读口并提前选好地址，布线降到 17,499 LUT。[预取改动前的整机报告](../../docs/area20-bitram256-routed.json)

### 固定周期核验

上述各版都通过 100 组 C 参考向量，有效解封装和 FO 拒绝各 100 次同拍发布。环乘回归覆盖权重 0 至 76。同步 ROM 编码器和原编码器逐拍对照 384 组输入，含输出反压和分段写入。另跑 6 组译码压力测试、两种 Support2 重复模式、公开与秘密 SHAKE 流反压及同密文测试。[编码对照测试台](tb_encode_rom.sv)

网表验证覆盖复位后任意多次连续封装、任意公钥数据和有限装载停顿，封装时不并行上传密文。256 位版在第 13,200 拍发布，384 位版在第 9,900 拍发布。对两个索引直写版本，在采样接口分别注入 Y、X 各 202 次尝试，KeyGen 在第 6,246 / 4,706 拍提交，于第 6,400 / 4,900 拍发布。KeyGen 和 Decaps 对全部合法主种子的 Support1 尝试次数上界仍待证明。[全种子核验范围](../seed_bound/README.md)

## 上一轮布线结果

发布周期按 KeyGen / Encaps / Decaps 顺序。各配置均为零 DSP。时钟周期取同一网表上通过建立、保持、脉宽和约束完整性检查的最短已测工作点。总 AT 单位为 eSlice·ms。表中的所有结果均通过 100 组 C 参考向量，有效和 FO 拒绝解封装分别计 100 次。

| 配置 | LUT | FF | BRAM36 等效 | TC eSlice | 发布拍数 | 时钟周期 ns | 总 AT | 生成附加参数 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| [原三抽头仅换 BRAM](../../docs/area20-vector-routed.json) | 36,332 | 27,748 | 35.5 | 16,609 | 1620 / 3890 / 6100 | 8.062 | 1,554.60 | — |
| [w128 (128 位)](../../docs/area20-w128-routed.json) | 21,002 | 15,804 | 17 | 8,855 | 10800 / 23700 / 43700 | 8.312 | 5,755.74 | — |
| [w256 (256 位)](../../docs/area20-w256-routed.json) | 22,007 | 16,474 | 21 | 9,954 | 6200 / 13200 / 24000 | 8.484 | 3,665.12 | — |
| [w512 (512 位)](../../docs/area20-w512-routed.json) | 24,359 | 17,762 | 29 | 12,238 | 4000 / 8400 / 14500 | 8.898 | 2,929.24 | — |
| [lane512 (512 位)](../../docs/area20-lane512-routed.json) | 22,798 | 17,719 | 29 | 11,848 | 3850 / 7900 / 14000 | 8.984 | 2,740.89 | --lane-enables |
| [row256 (256 位)](../../docs/area20-row256-routed.json) | 19,750 | 16,778 | 21 | 9,390 | 14000 / 28500 / 47300 | 13.484 | 11,370.01 | --lane-enables --row-keccak --area-map |
| [hard256 (256 位)](../../docs/area20-hard256-routed.json) | 20,524 | 16,437 | 21 | 9,583 | 6200 / 13200 / 24000 | 9.890 | 4,113.27 | --lane-enables --hard-state --area-map |
| [scan128 (128 位)](../../docs/area20-scan128-routed.json) | 19,105 | 14,689 | 18 | 8,593 | 11000 / 23800 / 44200 | 9.984 | 6,777.61 | --lane-enables --hard-state --area-map --bitmap-scan |
| [scan256 (256 位)](../../docs/area20-scan256-routed.json) | 20,292 | 15,311 | 22 | 9,737 | 6400 / 13200 / 24200 | 8.734 | 3,724.88 | --lane-enables --hard-state --bitmap-scan |
| [ram256 (256 位)](../../docs/area20-ram256-routed.json) | 20,118 | 15,208 | 27 | 10,754 | 6400 / 13200 / 24200 | 8.531 | 4,018.32 | --lane-enables --hard-state --bitmap-scan --index-decoder-bram |
| [low256 (256 位)](../../docs/area20-low256-routed.json) | 19,932 | 15,072 | 27 | 10,707 | 6400 / 13200 / 24200 | 8.179 | 3,835.68 | --lane-enables --hard-state --bitmap-scan --index-decoder-bram --compact-low-bitmap |

原 39,797 LUT 候选为 3.5 BRAM36 等效、10,692 eSlice，1,620 / 3,890 / 6,100 拍，在 8.234 ns 的总 AT 为 1,022.12。原八库仅换 BRAM 的分支复现时，在 39,797 LUT 的生成参数后追加 `--vector-bram`。[原三抽头参数](../fir_wide/LUT.md) · [分层资源、压力测试、封装发布边沿与 DCP 哈希](../../docs/area20-checks.json)

补充的 512 位整轮 Keccak 位图配置（scan512）通过百组仿真，布线过程在输出完整报告和 DCP 前中断。其面积、时序和 AT 暂无可核验数值。

## 结构与边界

- **向量存储**。八个分布式读库改为 1,024×128 位双端口存储。A 口服务标量，B 口服务比较或逐字装入乘法器。乘法器按词寻址，原控制器的读响应延迟不变。[RTL](rtl/platform/memory/hqc_vec128_single_clock.v)
- **环乘**。新乘法器将相邻稠密块存入偶、奇两组存储体，用一套移位器和异或累加器处理每个稀疏位置。17669 位环尾同向量开头拼接，只输出 139 个有效字。乘积保存在可供后续访问的 BRAM，主机写入保留完整 128 位。缩小每拍的位数会增加完整 KEM 的周期数。[RTL](rtl/shared/multiplier/hqc_mul_fir_word.v)
- **共享 Keccak**。密钥重建和生成先写公有向量，再连续提供秘密 SHAKE 流。两项操作共用同一份状态，释放备用 1,600 位状态和宽输出缓冲。用例另核对 139 个公开字和 204 个秘密字，并插入反压。[双流控制](rtl/shared/hash/hqc51_public_first.v)
- **资源折中试验**。五列 Keccak 实验在同一轮的五行之间复用列运算。位图版 Support2 用 BRAM 记录已选位置，倒序查重后选择原候选或当前索引。每次采样清空高位图，低 128 位单独处理。使用 `--compact-low-bitmap` 时，低 128 位存入可逐位写入的 LUTRAM，在清空高位图的同时完成初始化。[五列引擎](rtl/shared/hash/hqc_keccak_row_engine.v) · [Support2 位图](rtl/shared/sampler/hqc_support2_bitmap_scan.v)
- **乘法索引与译码存储**。`--index-decoder-bram` 在装入稠密向量期间，将每组八个稀疏位置逐个写入 128×15 位 BRAM，运算时提前一拍读出下一位置。RM 译码的同步前缀表、暂存库与 RS 译码的系数存储也移入块 RAM。[配置生成代码](prepare.py)
- **发布时序**。每种配置分别指定 KeyGen、Encaps、Decaps 的发布拍数，提交超期时维持 v5.1 的正常运算。百组端到端结果与采样器注入测试各自记录。全体合法主种子使用 Support1 拒绝采样的界仍待证明。[原全种子核验](../seed_bound/README.md)

## 复现

在仓库根目录使用 PowerShell 7、Vivado 2022.2、ModelSim 和 Python。下例重建 17,500 LUT 的 256 位索引直写版。生成路径下的 `rtl/kem/hqc_kem_top.v` 为完整 KEM 入口，`rtl/sources.f` 为对应文件列表。每个配置使用独立目录。换成 384 位时传入 `--width 384 --cycles 4900 9900 18000`，并把乘法验证的宽度改成 384。硬件使用 FDRE 的配置在 ModelSim 中等待 UNISIM 的配置全局复位结束，再启动同一套每种操作 100 组 C 参考向量。

```powershell
$env:VIVADO_HOME='E:/vivado/Vivado/2022.2'
$trial='at10/build/reproduce_area20_direct256'
$opts=@('--lane-enables','--hard-state','--bitmap-scan','--index-decoder-bram','--compact-low-bitmap','--window-bram','--sweep-bitmap','--seed-absorb','--encode-rom','--direct-positions')
python at10/experiments/area20/prepare.py $trial --width 256 --cycles 6400 13200 24200 @opts
python at10/experiments/vector_store/run.py simulate --build-dir $trial
python at10/experiments/vector_store/run.py route --build-dir $trial
python at10/experiments/vector_store/report.py $trial
python at10/experiments/area20/word_edges.py $trial 256
python at10/experiments/area20/encode_tables.py $trial
foreach ($case in 'public-first','decoder-stress','support2-stress','shared-ct','combined-budget') {
    python at10/experiments/vector_store/diagnose.py $trial $case
    if ($LASTEXITCODE) { throw "$case 失败" }
}
```

还原 17,846 LUT 版时去掉 `--direct-positions`。继续去掉 `--seed-absorb` 和 `--encode-rom` 即为 17,984 LUT 版，后者使用原编码器，跳过编码 ROM 对照。把 17,500 LUT 版的 `--compact-low-bitmap` 换成 `--bit-ports` 可复现 17,499 LUT 版。各版具体参数见[核验记录](../../docs/area20-checks.json)中的 `options`。

[候选生成入口](prepare.py) 复用原三抽头系列的 v5.1 代码，按候选更新 `rtl/sources.f`。环乘边界回归用独立整数循环移位计算预期值，覆盖 0 至 76 每个权重、环尾无效位、复位中断、流式输出和常驻结果的主机写回。[乘法边界验证](word_edges.py)

复核此版本的封装发布时序时，先将本次重新布线的整机报告保存为 UTF-8，再把该报告和同一份 DCP 交给网表检查。检查需要 Yosys 或可导入的 `yowasp_yosys`、Vivado 和 ModelSim。

```powershell
python at10/experiments/vector_store/report.py $trial | Set-Content -Encoding utf8NoBOM "$trial/routed.json"
python at10/experiments/seed_bound/encaps_gate_trace.py $trial --vivado "$env:VIVADO_HOME/bin/vivado.bat" --route-receipt "$trial/routed.json"
```
