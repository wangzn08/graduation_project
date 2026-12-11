import pathlib,json,hashlib
r=pathlib.Path('mian');out=r/'metrics'
rows=[]
data=[
('This work','own','HQC-1',22702,12350,0,18,9491.5,194,[4767,9112,12361],[24.57,46.97,63.72],1283.80,None),
('[8] BAL','cited','HQC-1',13865,6897,8,22,9206.25,164,['20k','30k','50k'],[121.95,182.93,304.88],5613.57,'2023-Deshpande'),
('[8] HS','cited','HQC-1',15214,7293,8,24,9967.5,178,['20k','20k','40k'],[112.36,112.36,224.72],4479.78,'2023-Deshpande'),
('[9]','cited','HQC-1',19794,11097,0,68,19364.5,178,['20k','40k','70k'],[112.36,224.72,393.26],14142.61,'2023-FastDesign'),
('[10]','cited','HQC-1',26561,13636,0,28,12576.25,143,[5577,11726,18304],[39,82,128],3131.49,'2025-UnifiedRTL'),
('[16]','cited','HQC-1',20201,13685,0,62.5,18300.25,157,[12355,17885,32512],[78.69,113.92,207.08],7314.51,None),
('[17]','cited','HQC-1',26802,17430,8,32.5,14666.5,162,['5k','8k','16k'],[30.86,49.38,98.77],2625.48,'2026-SAC'),
('This work','own','HQC-3',22702,12350,0,18,9491.5,194,[11173,23548,31707],[57.59,121.38,163.44],3250.01,None),
('[10]','cited','HQC-3',26561,13636,0,28,12576.25,143,[13728,28600,43615],[96,200,305],7558.33,'2025-UnifiedRTL'),
('This work','own','HQC-5',22702,12350,0,18,9491.5,194,[21783,45650,62765],[112.28,235.31,323.53],6369.97,None),
('[10]','cited','HQC-5',26561,13636,0,28,12576.25,143,[25883,55341,82082],[181,387,574],14362.08,'2025-UnifiedRTL')]
pdf='2026/2026-Zhang-TVLSI.pdf'
for i,x in enumerate(data,1):
 label,role,param,lut,ff,dsp,bram,eqs,f,cycles,times,at,origin=x
 row={'record_id':f'Z26-T4-{i:02d}','reporting_paper':'2026-Zhang-TVLSI','result_origin':role,'design_label_raw':label,'original_paper_id':origin,'original_source_crosscheck':'pending' if role=='cited' else 'primary_result','parameter_set':param,'platform':'Artix-7','measurement_scope':'unified KEM','raw_metrics':{'LUT':lut,'FF':ff,'DSP':dsp,'BRAM':bram,'EqS_author_definition':eqs,'frequency_MHz':f,'cycles_KG_E_D':cycles,'latency_us_KG_E_D':times,'ATP_author_definition':at},'source':{'pdf':pdf,'pdf_sha256':hashlib.sha256((r/pdf).read_bytes()).hexdigest(),'pdf_page':12,'printed_page':3843,'table':'IV','row_label':label,'parameter_group':param},'review_status':'table_transcription_checked','comparison_status':'requires_scope_and_formula_alignment','notes':['k-suffixed cycles retained as rounded published values','Preserve reported latency independently from cycles/frequency','Cited rows retain reporting-paper figures until primary-source reconciliation']}
 row['derived']={'eSlice_SAC':max(lut/4+128*bram+100*dsp,ff/8),'AT_eSlice_ms_KG_E_D':[max(lut/4+128*bram+100*dsp,ff/8)*t/1000 for t in times],'formula':'eSlice=max(LUT/4+128*BRAM+100*DSP,FF/8); AT=eSlice*latency_us/1000','assumption':'BRAM treated as BRAM36 equivalents; confirm footnotes before cross-paper ranking'}
 rows.append(row)
(out/'checked-records.json').write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf8')
(out/'TABLE-IV-NOTES.md').write_text("""# 论文指标数据与来源

checked-records.json 保存已逐行转录核对的表 IV 数据，包括作者设计和文献对照行。原始数值与派生数值分别保存。SOURCES.md 与 source-tables.json 覆盖本地全文中的表格证据页和单元格提取结果。

## 当前核对状态

表 IV 的 9 个配置已转录，包含 27 个操作延迟。引用结果保留引用方原值，原始论文复核状态为 pending。其余论文表格目前为原文证据及自动提取状态，仍需逐行核对后进入 checked-records.json。此次尚未完成全部论文的指标人工核验。

## 来源追溯

每个配置关联报告论文、原始论文标识、PDF SHA-256、PDF 页序、印刷页码、表号和原始行名。对照行与原文出现差异时，两组观测分别保存，记录差异原因，禁止用一篇的面积配另一篇的频率或周期。

## 使用约束

比较配置需要同时核对安全级别、规范版本、压缩密钥、执行操作、共享实例边界、器件和速度等级、综合或布线阶段、固定周期保证、输入输出计时边界。缺失字段保持空缺。

EqS、eSlice、Slice、ELUT 和 LUT 各自保留作者定义。统一换算结果记录公式、输入值和假设。作者报告时间与周期/频率推算时间并存，舍入造成的差异保留。k 周期保留原精度。

当前派生 eSlice 按 SAC 公式计算，并假定表 IV 的 BRAM 为 BRAM36 等效数。原文各论文的 BRAM 单位和面积公式仍需逐项核验。比较榜单仅使用核验完成且边界对齐的记录。

固定周期字段需要记录保证范围和证据。测试向量上相同周期、采样子模块固定循环和全输入端到端固定周期分别注明各自证据。
""",encoding='utf8')
print(len(rows))
