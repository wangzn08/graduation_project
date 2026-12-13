# 完整 HQC-128 的 LUT 对照

对照器件为 XC7A200T-3，顶层为 hqc_kem_top。LUT 一列取布线后包含 LUTRAM 的总 LUT，TC eSlice 同时计入 BRAM 与 DSP。旧四抽头版为 46,645 LUT、12,404 eSlice、1,029.7517 eSlice·ms，三个操作按 1,400 / 3,400 / 5,370 拍发布。原八路版本为 35,956 LUT、40 个 BRAM36 等效。Zhang 表 IV 为 22,702 LUT、18 个 BRAM36 等效。[四抽头基准](../../docs/bitmap-port-routed.json) · [原工程](../../docs/bottlenecks.md) · [文献统一口径](../../../mian/metrics/BEST-AT-TC.md)

## 布线实测

各候选的 BRAM 用量均为 3 个 RAMB36 和 1 个 RAMB18（等效 3.5 个 BRAM36），DSP 均为零。面积取整个 KEM 顶层，AT 单位为 eSlice·ms，时钟周期取通过建立、保持及脉宽检查的最短已测值。按同一口径，Zhang 的总 AT 为 1,283.87，Decaps 为 604.80。

| 实现 | 总 LUT | 较原四抽头变化 | FF | eSlice | KG/E/D 拍数 | 时钟周期 ns | 总 AT | Decaps AT |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [原四抽头](../../docs/bitmap-port-routed.json) | 46,645 | 0 | 30,898 | 12,404 | 1400/3400/5370 | 8.163 | 1,029.75 | 543.73 |
| [四库写回](../../docs/lut-result-banks-routed.json) | 47,257 | +612 | 30,265 | 12,557 | 1400/3400/5370 | 8.085 | 1,032.49 | 545.18 |
| [三抽头＋四库写回](../../docs/lut-three-taps-routed.json) | 43,419 | -3,226 | 28,288 | 11,597 | 1620/3890/6100 | 8.132 | 1,094.90 | 575.27 |
| [四库写回＋共享哈希写入口](../../docs/lut-compact-hash-routed.json) | 44,710 | -1,935 | 30,276 | 11,920 | 1400/3400/5370 | 7.867 | 953.69 | 503.57 |
| [串行写回＋共享哈希写入口＋抽头清零](../../docs/lut-clear-taps-routed.json) | 43,442 | -3,203 | 30,796 | 11,603 | 1400/3400/5370 | 8.312 | 980.84 | 517.91 |
| [三抽头＋串行写回＋共享哈希写入口＋抽头清零](../../docs/lut-three-compact-routed.json) | 39,797 | -6,848 | 28,763 | 10,692 | 1620/3890/6100 | 8.234 | 1,022.12 | 537.03 |

| 布线实例归属（LUT） | 多项式乘法 | 共享哈希 | 向量与密钥存储 | 采样 | 编译码 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 原四抽头 | 17,686 | 9,675 | 5,509 | 3,121 | 3,783 |
| 四库写回 | 18,380 | 10,048 | 5,486 | 3,025 | 3,881 |
| 三抽头＋四库写回 | 14,666 | 10,339 | 5,059 | 2,913 | 3,761 |
| 四库写回＋共享哈希写入口 | 18,548 | 7,184 | 5,176 | 3,012 | 3,919 |
| 串行写回＋共享哈希写入口＋抽头清零 | 17,304 | 7,261 | 5,051 | 2,832 | 3,948 |
| 三抽头＋串行写回＋共享哈希写入口＋抽头清零 | 13,433 | 7,363 | 5,171 | 2,851 | 3,797 |

单改四库写回比原四抽头多用 612 LUT。四库结构配合共享哈希写入口取得 7.867 ns 的收敛周期，是本轮实测总 AT 最低的候选。连续两种改动可能影响 Vivado 对其他实例的优化和布局，表中子模块差值按各自整机网表读取。

全部候选的 100 组 C 向量均通过 KeyGen、Encaps、有效 Decaps 及 FO 拒绝 Decaps。对每个已布线网表验证了复位后连续执行 Encaps 时的发布拍，允许装载公钥期间任意有限停顿。每个候选另外通过六组译码压力测试、两组 Support2 极端输入和共享密文路径检查。KeyGen 与 Decaps 密钥重建使用拒绝采样，所有合法主种子的截止周期仍待证明。每种配置重新生成后核对了 54 个综合输入的 SHA-256。[五个网表的 Encaps 证明、分层面积与压力测试摘要](../../docs/lut-candidate-checks.json) · [全种子核验](../seed_bound/README.md)

组合三抽头的 39,797 LUT 比原四抽头少 6,848 个（14.68%），比最初的工程基线多 3,841 个，比 Zhang 表 IV 多 17,095 个。其总 AT 为 1,022.12，较 Zhang 降低 20.39%。KeyGen、Encaps、Decaps 三项分别降低 38.85%、23.18%、11.20%。若维持 1,400 / 3,400 / 5,370 拍，表中最低 LUT 用量为串行写回四抽头的 43,442 个。

## 电路改动

- **四个结果字库**。每个 512 位乘积块并行写四个 128 位字库。外部写和清零仍按单字寻址，末块只更新三个有效字，最后一字只保留低五位。取消 512 位暂存和串行写回的字选择。这条思路沿用了工程早期四库设计，当前对照统一了写地址并缩短了末库深度。[字库实现](banked/hqc_fir_result_store.v)
- **三个抽头**。将每拍处理的稀疏位置从四个减至三个，少用一套操作数副本、移位网络与流水寄存器。三个位置可能跨越八项索引字边界，每个抽头分别按完整索引确定字地址和字内位置。单组正确性仿真测得 KG/E/D 在 1,440 / 3,830 / 5,880 拍提交，公开发布日程选为 1,620 / 3,890 / 6,100，沿用四抽头版在参考向量上的 180 / 60 / 220 拍余量。这个余量没有涵盖所有合法主种子的证明。[候选生成](../vector_store/run.py)
- **共享 Keccak 的输出与写回**。在四库版上固定保存 SHAKE 每块最后一轮的 1,088 位输出，按拍号抽取 128 位，省去整块移位。按 lane 预译码清除、置换、种子装入和上下文恢复，将两种哈希任务的轮结果接入同一个写入口。[生成代码](../vector_store/compact_sponge.py)
- **抽头寄存器同步清零**。在原串行结果存储上使用上述 Keccak 改动。四个抽头在对齐寄存器处清除无效数据，累加器在每个输出块的首拍屏蔽旧值，使末级 XOR 直接消费有效抽头。[候选生成](../vector_store/run.py)

## 复现

在仓库根目录运行。下面的五套参数各自从同一份基准 RTL 生成独立复现目录。需要 Vivado 2022.2、ModelSim、Python，网表验证另需 Yosys 或 Python 可导入的 yowasp_yosys。每次试验都用 C 模型向量验证完整 KEM，并对同版网表的建立、保持和脉宽作检查。

```powershell
$env:VIVADO_HOME='E:/vivado/Vivado/2022.2'
$run='at10/experiments/vector_store/run.py'
$common=@('--specialize-ready','--sampler-lutram','--refill','--gf-linear','--wide-fir','--short-calendar','--serial-result','--tail-at-ram','--scan-dense','--shared-bitmap','--root-pipeline','--local-replay','--single-bitmap-port')
$variants=@{
    lut_result_banks=@('--banked-result')
    lut_three_taps=@('--banked-result','--three-taps')
    lut_compact_hash=@('--banked-result','--compact-sponge')
    lut_clear_taps=@('--compact-sponge','--clear-inactive-taps')
    lut_three_compact=@('--compact-sponge','--clear-inactive-taps','--three-taps')
}
foreach ($variant in $variants.Keys) {
    $extra=$variants[$variant]
    $candidate="at10/build/lut_reproduce/$variant"
    python $run prepare @common @extra --build-dir $candidate
    if ($LASTEXITCODE) { throw "生成候选失败" }
    python $run simulate --build-dir $candidate
    if ($LASTEXITCODE) { throw "C 向量回归失败" }
    python $run route --build-dir $candidate
    if ($LASTEXITCODE) { throw "整机布线失败" }
    $receipt=Join-Path $candidate 'metrics-reproduced.json'
    python at10/experiments/vector_store/report.py $candidate > $receipt
    if ($LASTEXITCODE) { throw "指标提取失败" }
    $tests=@('decoder-stress','support2-stress','shared-ct','combined-budget')
    if ($extra -contains '--compact-sponge') { $tests+='join-refill' }
    foreach ($test in $tests) {
        python at10/experiments/vector_store/diagnose.py $candidate $test
        if ($LASTEXITCODE) { throw "$test 失败" }
    }
    python at10/experiments/seed_bound/encaps_gate_trace.py $candidate --route-receipt $receipt --vivado "$env:VIVADO_HOME/bin/vivado.bat"
    if ($LASTEXITCODE) { throw "Encaps 网表检查失败" }
}
```
