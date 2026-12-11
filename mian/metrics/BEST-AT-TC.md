# 按 TC 2025 的 eSlice 定义统一比较 AT

本文件采用用户指定的 TC 2025 面积口径，作为后续 AT 对标口径。来源是 [TC 原文 PDF 第 12 页](../2025/2025-UnifiedRTL.pdf#page=12)，印刷页 2317。

```text
LUT_eff = LUT + 848 × BRAM + 538 × DSP
FF_eff  = FF  + 548 × BRAM + 232 × DSP
eSlice  = max(ceil(LUT_eff/4), ceil(FF_eff/8))
AT_total = eSlice × (T_KeyGen + T_Encaps + T_Decaps) [ms]
```

BRAM 按论文报告的 BRAM36 等效数量处理。TC 将一个 BRAM 等价为 848 LUT+548 FF，将一个 DSP 等价为 538 LUT+232 FF，再取上述两个向上取整项的最大值。共享硬件实例只计一次。

## 当前最小候选

Zhang 等人的 TVLSI 2026 统一 HQC 加速器，HQC-1，Artix-7，194 MHz。资源为 22,702 LUT、12,350 FF、18 BRAM、0 DSP。

```text
eSlice = max(ceil((22702+848×18)/4), ceil((12350+548×18)/8))
       = max(9492, 2777) = 9492
T_total = (4767+9112+12361)/194000 = 0.135257731959 ms
AT_total = 1283.866391753 eSlice·ms
```

因此用于当前工程对标的最小候选为 **9,492 eSlice、1,283.87 eSlice·ms**。这是按 TC 定义重新计算的数值；Zhang 原文表格的 9,491.50 EqS、1,283.80 EqS·ms 使用了小数面积，两者不可混写。

## 部分可追溯对照

| 配置与来源 | TC eSlice 复算 | 总耗时 ms | 总 AT（eSlice·ms） |
| --- | ---: | ---: | ---: |
| 2026-Zhang-TVLSI · This work | 9,492 | 0.135257732 | 1,283.866 |
| 2026-SAC · Ours(P) W=512, key compression=False | 14,667 | 0.179000000 | 2,625.393 |
| 2025-UnifiedRTL · our unified HQC-128 | 12,577 | 0.249000000 | 3,131.673 |

[全部 24 条配置观测及计算输入](best-at-tc.json)保留来源、配置及计时精度。引用结果与原论文观测可能重复，不能当成 24 个独立设计。

TC 原文 Table IV 报告自身统一设计为 12,471 eSlice；按同文资源 26,561 LUT、13,636 FF、28 BRAM、0 DSP 及第 12 页换算系数复算为 12,577。此处保留原文报告值，并在统一比较中使用复算值，不能悄悄混用。SAC 的 eSlice 系数也不同，本表一律从其资源向量重新计算。

这个排名仍限于当前已核对的 Artix-7 完整统一 HQC-1 配置；规范版本、密钥压缩、测量边界差异仍保留。它没有证明全球最优，也没有证明赢家整个 KEM 对所有输入周期固定。后者仍需单独验证。
