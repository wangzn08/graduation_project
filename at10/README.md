# HQC 固定周期单时钟 AT 优化

## 20,000 LUT 内的 AT 优化

[四版对比、单项耗时与复现](experiments/area20/parallel/README.md)。双抽头 pair384 使用 19,936 LUT、16,306 FF、26.5 个 BRAM36 等效和 0 DSP。整机 OOC 在 8.257 ns 下通过时序，百组回归的密钥生成、封装、解封装分别为 3,220 / 6,120 / 11,100 拍。总 AT 为 1,789.33 eSlice·ms，比原 384 位版下降 45.69%，仍高于 Zhang 39.37%。强制 Y 尝试 300 次会超期，全部合法种子的固定周期仍待证明。

## 当前优先降低整机 LUT

以 HQC-128 v5.1 原 256 位版的 19,932 LUT、27 个 BRAM36 等效及 6,400 / 13,200 / 24,200 拍为基准。下列数据取自 Artix-7 XC7A200T-3 单时钟完整顶层 OOC 布线，均为 0 DSP。

- **保留速度**时，256 位编码 ROM 版使用 17,846 LUT、32.5 个 BRAM36 等效，三项拍数与原版相同，合计耗时从 358.24 降至 338.75 µs。[整机报告](docs/area20-rom256-routed.json)
- **LUT 最低**的 256 位非对称位图版使用 17,499 LUT、34 个 BRAM36 等效，三项拍数与原版相同，合计耗时为 384.26 µs。[整机报告](docs/area20-prefetch256-routed.json)
- **384 位索引直写版**使用 17,989 LUT、36 个 BRAM36 等效，4,900 / 9,900 / 18,000 拍，合计耗时为 271.62 µs。[整机报告](docs/area20-direct384-routed.json)

三版均通过百组回归和复位后连续封装的固定发布拍验证。密钥生成和解封装对全部合法主种子的周期上界仍待证明。[各版结构、资源与复现](experiments/area20/README.md) · [网表和回归核验记录](docs/area20-checks.json)

## 前期 AT 优化

原目标为完整 HQC-128/v5.1 KEM，TC 2025 eSlice 口径的总 AT ≤ **1,155.4797528 eSlice·ms**，比 Zhang HQC-1 论文基线复算值 1,283.866392 降低至少 10%。对比时标明规范版本和密钥重建边界。

在已布线的短周期候选中，采用四抽头、四库写回和共享 Keccak 写入口的完整顶层使用 **44,710 LUT、30,276 FF、3 RAMB36、1 RAMB18、0 DSP**，折合 11,920 eSlice。按百组回归的发布周期计算，总 AT 为 **953.6881 eSlice·ms**。在相同的周期数下，采用串行写回和无效抽头同步清零的版本进一步降至 **43,442 LUT**，总 AT 为 **980.8369**。接口为 HQC v5.1，KeyGen 和 Decaps 对所有合法种子的截止周期仍待证明。[全套 LUT 对照和复现](experiments/fir_wide/LUT.md) · [全种子核验范围](experiments/seed_bound/README.md)

上一轮保留短发布日程的三抽头版本采用串行写回、抽头清零与共享哈希写入口，使用 **39,797 LUT、28,763 FF、3 RAMB36、1 RAMB18、0 DSP**，折合 **10,692 eSlice**。在 8.234 ns 时，百组发布日程为 **1,620 / 3,890 / 6,100 拍**，总 AT 为 **1,022.1203**。与 Zhang 同口径比较，KeyGen、Encaps、Decaps 的 AT 分别降低 **38.85%、23.18%、11.20%**。该版仍比工程最初的 35,956 LUT 多 3,841 个。[整机布线及回归](docs/lut-three-compact-routed.json)

| 操作 | 四抽头实测发布周期 | Zhang AT（eSlice·ms） | 四库＋共享 Keccak AT（eSlice·ms） | 较 Zhang 降幅 |
| --- | ---: | ---: | ---: | ---: |
| KeyGen | 1,400 | 233.2390 | 131.2845 | 43.71% |
| Encaps | 3,400 | 445.8304 | 318.8338 | 28.49% |
| Decaps | 5,370 | 604.7970 | 503.5698 | 16.74% |
| 合计 | 10,170 | 1,283.8664 | 953.6881 | 25.72% |

上述四库版的整机 OOC 布线在 7.867 ns 时建立、保持、脉宽裕量分别为 +0.001、+0.028、+2.883 ns。综合用时 5 分 48 秒，Vivado 启动至布线面积报告用时 16 分 44 秒。有效和拒绝 Decaps 各 100 次均于第 5,370 拍发布。[面积、时序、回归及源码哈希](docs/lut-compact-hash-routed.json)

原四抽头版使用 46,645 LUT、12,404 eSlice，总 AT 为 1,029.7517。以下命令复现这一对照版本。新候选的附加参数见 [LUT 对照](experiments/fir_wide/LUT.md)。[原四抽头报告](docs/bitmap-port-routed.json)

```powershell
$env:VIVADO_HOME='E:/vivado/Vivado/2022.2'
$flags=@('--specialize-ready','--sampler-lutram','--refill','--gf-linear','--wide-fir','--short-calendar','--serial-result','--tail-at-ram','--scan-dense','--shared-bitmap','--root-pipeline','--local-replay','--single-bitmap-port')
$run='at10/experiments/vector_store/run.py'
$dest='at10/build/reproduce_best_at'
python $run prepare @flags --build-dir $dest
python $run simulate @flags --build-dir $dest
python $run route @flags --build-dir $dest
python at10/experiments/vector_store/report.py $dest
```

面积取匹配源码的整机布线资源：
`eSlice=max(ceil((LUT+848*BRAM36+538*DSP)/4),ceil((FF+548*BRAM36+232*DSP)/8))`。
`AT=eSlice*(KG_cycles+E_cycles+D_cycles)/frequency_MHz/1000`。
所有共享实例只计一次；LUT 包含 LUTRAM。只接受时序收敛的工作频率。

为核对“全面占优”，另列三个操作各自的 AT。Zhang 的 KG/E/D 复算值依次为 233.2390、445.8304、604.7970 eSlice·ms。若要求每项也降低 10%，对应上限为 209.9151、401.2474、544.3173。按现有 2,000/5,000/8,000 拍和 150 MHz，总目标允许 11,554 eSlice，而三项均改善 10% 时由 Decaps 限制到 10,205 eSlice。这两种结论单独报告。[原始周期、频率和面积](../mian/metrics/BEST-AT-TC.md)

设计只用一个顶层全局 clk，不使用内部倍频、分频或逻辑门控时钟。验收要求为每种操作从接受 start 至结果发布均使用固定周期，有效与 FO 拒绝 Decaps 同周期。密钥、密文须在接受 start 前装载完成；板外输入任意停顿不能作为算法周期的一部分。

候选必须通过全部 100 组 C KAT、有效/拒绝解封装、六组译码压力向量、非法输入及采样边界检查。百组相同周期不能替代全输入时序论证；如存在无界拒绝采样或 deadline 超限路径，必须明确记录，不能以固定 done 包装冒充满足全部输入的固定周期。

本版本从 latest/ 的单时钟 RTL 独立复制，保留其算法目录和编译入口。算法入口为 `rtl/kem/hqc_kem_top.v`，KeyGen 在 `rtl/keygen/`，Encaps 在 `rtl/encaps/`，Decaps 在 `rtl/decaps/`，基础算子在 `rtl/shared/`。源列表为 `rtl/sources.f`。

```powershell
$env:VIVADO_HOME='E:/vivado/Vivado/2022.2'
python at10/scripts/simulate.py --cases 100
& 'E:/vivado/Vivado/2022.2/bin/vivado.bat' -mode batch -source at10/scripts/implement_ooc.tcl
```

当前基线已完成百组正确性回归和整机布线。面积为 17,469 eSlice，6.667 ns 约束下 WNS 为 −2.819 ns。详细的瓶颈、候选与周期边界见 [分析记录](docs/bottlenecks.md)。文献基线采用[已核验配置排名](../mian/metrics/BEST-AT-TC.md)，其余文献的方法定位见[逐篇索引](docs/paper-methods.md)。

保持基线 15,000 拍日程时，向量与采样 LUTRAM 加上 RS 域乘寄存位置调整的候选达到 11,056 eSlice，在收敛的 8.340 ns 内部时钟周期下，总 AT 为 1,383.1056 eSlice·ms。四抽头候选在百组 C 回归中把三种操作的发布周期降到 1,400/4,150/6,100，总计 11,650 拍。其资源、时序和采样预算另行核算。[四抽头实验与复现](experiments/fir_wide/README.md)

三个 Support2 任务共用同一扫描器的独立位图版，整机布线为 12,523 eSlice，9.202 ns 通过建立、保持和脉宽检查。按百组 C 向量的 1,400/3,540/5,490 拍计算，总 AT 为 **1,201.9182 eSlice·ms**，较 Zhang 复算值降低 6.38%。KG/E/D 分别为 161.3313/407.9377/632.6492。该次 Vivado 单独综合用时 5 分 30 秒，启动到生成布线面积报告用时 15 分 40 秒。[源码与报告哈希、面积、时序及仿真统计](docs/support2-scan-routed.json) · [三阶段采样与周期边界](experiments/fir_wide/README.md#三个-support2-支撑集复用反向扫描器)
