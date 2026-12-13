"""Rank checked unified HQC-1 configurations under an explicit common area metric.

This does not promote automatic raw column assignments to verified measurements.
"""
import hashlib
import json
import pathlib

OUT=pathlib.Path(__file__).resolve().parent
records=json.loads((OUT/'reviewed-configurations.json').read_text(encoding='utf8'))
ranking=[]
for record in records:
    if record.get('parameter_set') not in ['HQC-1','HQC-128']:continue
    platform=record.get('platform') or record.get('conditions',{}).get('platform','')
    if 'artix-7' not in platform.lower() or record['measurement_scope'].replace('_',' ').lower()!='unified kem':continue
    m=record['raw_metrics']
    if not all(k in m for k in ['LUT','FF','BRAM','DSP']):continue
    # TC 2025 PDF p12: BRAM -> 848 LUT, 548 FF; DSP -> 538 LUT, 232 FF.
    # Use fractional equivalent slices to reproduce Zhang Table IV's convention.
    area=max((m['LUT']+848*m['BRAM']+538*m['DSP'])/4,
             (m['FF']+548*m['BRAM']+232*m['DSP'])/8)
    timing_basis=None
    if isinstance(m.get('cycles_KG_E_D'),list) and all(isinstance(n,(float,int)) for n in m['cycles_KG_E_D']):
        total_ms=sum(m['cycles_KG_E_D'])/m['frequency_MHz']/1000
        timing_basis='published integer RTL cycles / frequency; no use of rounded latency entries'
    elif 'latency_us_KG_E_D' in m:
        total_ms=sum(m['latency_us_KG_E_D'])/1000;timing_basis='sum of published operation latencies'
    elif 'total_time_ms_reported' in m:
        total_ms=m['total_time_ms_reported'];timing_basis='published total time rounded to 0.001 ms'
    elif 'time_us_KG_E_D' in m:
        total_ms=sum(m['time_us_KG_E_D'])/1000;timing_basis='sum of published operation latencies'
    elif len(m.get('reported_time_ms_in_header_order',[]))==3:
        total_ms=sum(m['reported_time_ms_in_header_order']);timing_basis='sum of three published millisecond latencies, independent of column order'
    else:continue
    source=record['source']
    assert hashlib.sha256((OUT.parent/source['pdf']).read_bytes()).hexdigest()==source['pdf_sha256']
    ranking.append({'record_id':record['record_id'],'reporting_paper':record['reporting_paper'],'design':record['design_label_raw'],'result_origin':record['result_origin'],'parameter_set':record['parameter_set'],'area_EqS_recomputed':area,'time_total_ms':total_ms,'AT_EqS_ms_recomputed':area*total_ms,'timing_basis':timing_basis,'raw_metrics':m,'source':source,'comparison_limitations':['BRAM entries treated as the same BRAM36-equivalent resource unit; no cross-process comparison','Algorithm/specification versions and compression support are retained, not assumed identical','Source boundaries and source-citation discrepancies remain applicable','Full-input fixed-cycle KEM property is not established by this ranking']})
ranking.sort(key=lambda r:r['AT_EqS_ms_recomputed'])
winner=ranking[0]
zhang=next(r for r in ranking if r['record_id']=='Z26-T4-01')
assert abs(zhang['AT_EqS_ms_recomputed']-1283.80)<.01
data={'scope':'checked unified full-hardware HQC-1/128 Artix-7 configurations; currently archived evidence, not a worldwide optimum certificate','formula_area':'max((LUT + 848*BRAM + 538*DSP)/4, (FF + 548*BRAM + 232*DSP)/8); fractional EqS without ceiling to match Zhang Table IV','formula_time':'T = T_KeyGen + T_Encaps + T_Decaps, milliseconds','formula_AT':'EqS * total milliseconds','formula_source':{'pdf':'2025/2025-UnifiedRTL.pdf','pdf_page':12},'winner_record_id':winner['record_id'],'configurations_screened':len(ranking),'ranking':ranking}
(OUT/'best-at.json').write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf8')
table_rows=[r for r in ranking if r['reporting_paper']=='2026-Zhang-TVLSI']
lines=['# 当前归档证据中的最小整机 AT 候选\n\n',
f"当前有可比资源和三项延迟的 Artix-7 HQC-1/128 整机记录共 {len(ranking)} 条，最低值为 **{winner['AT_EqS_ms_recomputed']:,.2f} EqS·ms**，来自 {winner['reporting_paper']} 的 {winner['design']}（{winner['record_id']}）。\n\n",
'## 数据与复算\n\n',
'来源：[原文 PDF 第 12 页 Table IV](../2026/2026-Zhang-TVLSI.pdf#page=12)，印刷页 3843；[完整原页图](zhang-at-page12.png)。器件 xc7a200tfbg484-3，194 MHz。资源 22,702 LUT、12,350 FF、0 DSP、18 BRAM；原文报告 9,491.50 EqS。\n\n',
'| 操作 | RTL 周期数 | 原文延迟（µs） |\n| --- | ---: | ---: |\n| KeyGen | 4,767 | 24.57 |\n| Encaps | 9,112 | 46.97 |\n| Decaps | 12,361 | 63.72 |\n\n',
'Table IV 脚注定义 AT = 10⁻³ × EqS × (KeyGen µs + Encaps µs + Decaps µs)。使用整数周期复算可避免延迟列舍入：\n\n',
f"```text\nT_total = (4767 + 9112 + 12361) / 194000 = {zhang['time_total_ms']:.12f} ms\nAT = 9491.5 × T_total = {zhang['AT_EqS_ms_recomputed']:.9f} EqS·ms\n```\n\n",
'结果四舍五入为 1,283.80，与原文一致。直接相加已舍入的延迟得到 135.26 µs，乘积为 1,283.82；该微小差异来自延迟列舍入。理论调度分析的 17,531 周期不是整机 RTL 总周期，不能代替此处 26,240 周期。\n\n',
'## 同一张表的比较\n\n引用行保留 Zhang 的报告值，不能当作已完成原始论文独立复核。\n\n',
'| Table IV 配置 | 作者报告 EqS | 作者报告总 AT（EqS·ms） |\n| --- | ---: | ---: |\n']
for r in table_rows:
    m=r['raw_metrics'];lines.append(f"| {r['design']} | {m['EqS_author_definition']:,.2f} | {m['ATP_author_definition']:,.2f} |\n")
lines.extend(['\n## 跨论文口径及固定周期限制\n\n',
'[同口径复算清单](best-at.json)包含 '+str(len(ranking))+' 个已转录配置（有原文行和引用行重复观测）。面积按 TC 2025 第 12 页给出的 BRAM=848 LUT+548 FF、DSP=538 LUT+232 FF 折算，并保留小数 EqS 以匹配 Zhang 表格口径。它是资源等价指标，不是布线后实际物理面积；BRAM 单位按各表的 BRAM36 等效计数处理。\n\n',
'SAC 2026 的 eSlice 公式为 max(LUT/4+128×BRAM+100×DSP, FF/8)，与上述 EqS 不同。SAC 的 1,997 不能直接与 Zhang 的 1,283.80 相除；其 W=512/P/无密钥压缩行还有 11,661×0.179=2,087.319 与报告 1,997 不一致的问题。该配置按 Zhang 口径和 SAC 原文总耗时复算为 2,625.3035 EqS·ms。统一口径后仍高于 Zhang 候选。\n\n',
'按 SAC 公式对 Zhang 资源重新计算为 7,979.5 eSlice，乘整数周期推导总时间得到 1,079.289072 eSlice·ms；这是带面积换算假设的派生值，不是原文报告的 AT。\n\n',
'LEAH 分别给 KeyGen/Encaps/Decaps 的独立架构；HOST/ACNS 部分表排除 SHAKE256；PHOENIX、HORCRUX、TYRCA 等为软硬件协同或共享加速器；编码器、译码器、采样和乘法等子模块不能与完整统一 KEM 直接混排。ASIC 结果也不能与 Artix-7 EqS 直接混排。规范版本、密钥压缩等仍需按工程目标对齐，当前比较属于归档报告结果对比。\n\n',
'**固定周期：尚未证明该最小 AT 候选满足用户要求的整个算法对所有允许输入周期固定。** Zhang 原文第 11、13 页只明确保证 CWW 重复检查控制路径进行完整扫描、无提前退出；这些证据不足以保证采样生成、非法密文/译码失败、FO 判定及接口等待等端到端路径都同周期。故可选其为 AT 对标基线，不能把它标为“已证明全输入端到端固定周期的最优设计”。\n\n',
'全量数据中还有缺全文、OCR 以及列含义待核项，见 [覆盖状态](COVERAGE.md) 和 [待核清单](pending-review.json)。因此此结论的正确措辞是“当前已核对的统一整机配置中 AT 最小的候选”。\n'])
(OUT/'BEST-AT.md').write_text(''.join(lines),encoding='utf8')
print('ranked',len(ranking),'winner',winner['record_id'],'AT',winner['AT_EqS_ms_recomputed'])
