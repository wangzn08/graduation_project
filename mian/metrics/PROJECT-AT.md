# 工程当前可追溯的速度与 TC AT 指标

检查日期：2026-12-11。历史验收的 `fastest/` 与当前 `latest/` 分开记录，不能把两版面积、频率和周期拼接。

## fastest 历史验收配置

来源：[pkanc/r8p 验收记录](../../fastest/docs/upstream/research/kem-memory-reuse-checklist.md)，上游提交 `4e2ab7b`，配置 `pkanc/r8p`，HQC-128。记录载明完整 KEM 布线后 25,315 LUT、15,935 FF、25 BRAM36 等效、0 DSP；125 MHz OOC 的 WNS +0.011 ns、WHS +0.071 ns。该结论沿用原快照验收，本次未对转换整理后的 RTL 重新综合布线。

十组配对测试的最大周期为 KeyGen 2,724、Encaps 4,960、Decaps/FO reject 7,760。当前本地第一组日志为 2,715/4,960/7,751，说明这些是测试最大值，不能称为所有输入固定周期。来源：[本地第一组日志](../../fastest/build/tb_hqc_kem_case_00.log)。

```text
eSlice_TC = max(ceil((25315+848*25)/4), ceil((15935+548*25)/8))
          = max(11629,3705) = 11629
T_KG/E/D  = 2724/125, 4960/125, 7760/125 us
          = 21.792, 39.680, 62.080 us
T_total   = 123.552 us
AT_total  = 11629*0.123552 = 1436.786208 eSlice*ms
```

这里总时间是三个操作各自测试最大值之和，不宣称这些最大值出现在同一组输入，也不宣称是全输入最坏情况。整机资源只计一次；尚无原始资源报告在当前 fastest/build 中可独立复核，面积来源为归档验收文档。

与 [TC 口径的 Zhang 基线](BEST-AT-TC.md)比较：资源等效面积高 22.51%，总耗时低 8.65%，总 AT 高 11.91%。当前历史方案速度占优，AT 尚未占优；HQC 规范版本和内部时钟结构不同，该比较只能作为工程对标，不能视为同规范同约束实验。fastest 使用内部倍频存储时钟，也不能作为当前 latest 单时钟架构满足约束的证据。

## latest 当前固定周期回归

[验证记录](../../docs/verification.md)与 100 组仿真日志报告 KeyGen 2,000、Encaps 5,000、Decaps/FO reject 8,000 周期。当前 RTL 已改为单主时钟存储结构。测试集同周期不等于全输入形式证明。

现有 `latest/build/ooc_area.rpt`、`ooc_timing.rpt` 对应较早双时钟实现，报告 35,102 LUT、22,473 FF、24 BRAM tile、0 DSP，150 MHz 约束下 WNS -3.043 ns。它们没有证明当前单时钟 RTL 的面积和可用频率。不得将这份面积与当前周期、名义 150 MHz 组合成可验收 AT；也不得把独立乘法器的布线报告当整机报告。

因此当前可追溯的物理验收对标仍为最快版历史配置的 **1,436.79 eSlice·ms**；当前单时钟 latest 的有效 AT 尚需匹配版本的整机布线报告。
