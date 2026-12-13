"""Use the TC 2025 eSlice definition, including its ceiling operations."""
import json
import math
import pathlib

OUT=pathlib.Path(__file__).resolve().parent
previous=json.loads((OUT/'best-at.json').read_text(encoding='utf8'))
ranking=[]
for row in previous['ranking']:
    m=row['raw_metrics']
    lut=m['LUT']+848*m['BRAM']+538*m['DSP']
    ff=m['FF']+548*m['BRAM']+232*m['DSP']
    area=max(math.ceil(lut/4),math.ceil(ff/8))
    ranking.append({**row,'effective_LUT_TC':lut,'effective_FF_TC':ff,'eSlices_TC':area,'AT_eSlice_ms_TC':area*row['time_total_ms']})
    ranking[-1].pop('area_EqS_recomputed',None)
    ranking[-1].pop('AT_EqS_ms_recomputed',None)
ranking.sort(key=lambda r:r['AT_eSlice_ms_TC'])
winner=ranking[0]
zhang=next(r for r in ranking if r['record_id']=='Z26-T4-01')
result={'metric':'TC 2025 eSlice, with ceiling as written in the paper',
 'area_formula':'max(ceil((LUT+848*BRAM+538*DSP)/4), ceil((FF+548*BRAM+232*DSP)/8))',
 'source':{'pdf':'2025/2025-UnifiedRTL.pdf','pdf_page':12,'printed_page':2317},
 'AT_formula':'eSlices_TC * (T_KeyGen + T_Encaps + T_Decaps) in milliseconds',
 'scope':previous['scope'],'BRAM_assumption':'Use the papers reported BRAM36-equivalent counts; this must be checked before adding another source.',
 'winner_record_id':winner['record_id'],'ranking':ranking}
(OUT/'best-at-tc.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf8')
lines=['# 按 TC 2025 的 eSlice 定义统一比较 AT\n\n',
'本文件采用用户指定的 TC 2025 面积口径，作为后续 AT 对标口径。来源是 [TC 原文 PDF 第 12 页](../2025/2025-UnifiedRTL.pdf#page=12)，印刷页 2317。\n\n',
'```text\nLUT_eff = LUT + 848 × BRAM + 538 × DSP\nFF_eff  = FF  + 548 × BRAM + 232 × DSP\neSlice  = max(ceil(LUT_eff/4), ceil(FF_eff/8))\nAT_total = eSlice × (T_KeyGen + T_Encaps + T_Decaps) [ms]\n```\n\n',
'BRAM 按论文报告的 BRAM36 等效数量处理。TC 将一个 BRAM 等价为 848 LUT+548 FF，将一个 DSP 等价为 538 LUT+232 FF，再取上述两个向上取整项的最大值。共享硬件实例只计一次。\n\n',
'## 当前最小候选\n\n',
f"在 {len(ranking)} 条有可比数据的整机观测中，{winner['reporting_paper']} 的 {winner['design']}（{winner['record_id']}）以 **{winner['AT_eSlice_ms_TC']:,.3f} eSlice·ms** 排在首位。\n\n",
'## Zhang 与 SAC 的原表核对\n\n',
'Zhang 等人的 TVLSI 2026 统一 HQC 加速器，HQC-1，Artix-7，194 MHz。资源为 22,702 LUT、12,350 FF、18 BRAM、0 DSP。\n\n',
f"```text\neSlice = max(ceil((22702+848×18)/4), ceil((12350+548×18)/8))\n       = max(9492, 2777) = 9492\nT_total = (4767+9112+12361)/194000 = {zhang['time_total_ms']:.12f} ms\nAT_total = {zhang['AT_eSlice_ms_TC']:.9f} eSlice·ms\n```\n\n",
'Zhang 表 IV 自报 1,283.80 EqS·ms。第 [17] 行是 Pandey 的 SAC，Zhang 按其面积口径给出 2,625.48 EqS·ms。用 SAC 表 10 的 0.179 ms 与 14,667 个 TC eSlice 复算为 2,625.393。SAC 同一行自报 1,997，其 11,661 eSlices × 0.179 ms 得到 2,087.319，保留此表内差异。SAC 摘要的 0.020/0.040/0.081 ms 为单项延迟，整机比较采用表 10。[SAC 表 10](../2026/2026-SAC.pdf#page=24) · [Zhang 表 IV](../2026/2026-Zhang-TVLSI.pdf#page=12)\n\n',
'## 部分可追溯对照\n\n| 配置与来源 | TC eSlice 复算 | 总耗时 ms | 总 AT（eSlice·ms） |\n| --- | ---: | ---: | ---: |\n']
chosen=[winner['record_id'],'Z26-T4-01','SAC26-T10-512P-KC0','SAC26-T10-512P-KC1']
for r in ranking:
    if r['record_id'] in chosen or (r['reporting_paper']=='2025-UnifiedRTL'):
        lines.append(f"| {r['reporting_paper']} · {r['design']} | {r['eSlices_TC']:,} | {r['time_total_ms']:.9f} | {r['AT_eSlice_ms_TC']:,.3f} |\n")
lines.extend([f'\n[全部 {len(ranking)} 条配置观测及计算输入](best-at-tc.json)保留来源、配置及计时精度。引用结果与原论文观测可能重复，不能当成同等数量的独立设计。\n\n',
'TC 原文 Table IV 报告自身统一设计为 12,471 eSlice；按同文资源 26,561 LUT、13,636 FF、28 BRAM、0 DSP 及第 12 页换算系数复算为 12,577。此处保留原文报告值，并在统一比较中使用复算值，不能悄悄混用。SAC 的 eSlice 系数也不同，本表一律从其资源向量重新计算。\n\n',
'这个排名仍限于当前已核对的 Artix-7 完整统一 HQC-1 配置；规范版本、密钥压缩、测量边界差异仍保留。它没有证明全球最优，也没有证明赢家整个 KEM 对所有输入周期固定。后者仍需单独验证。\n'])
(OUT/'BEST-AT-TC.md').write_text(''.join(lines),encoding='utf8')
print(json.dumps({'winner':winner['record_id'],'eSlices_TC':winner['eSlices_TC'],'AT_eSlice_ms_TC':winner['AT_eSlice_ms_TC']},indent=2))
