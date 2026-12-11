"""Publish coverage, usable entry points, and explicit validation limits."""
import collections
import json
import pathlib
import re

OUT=pathlib.Path(__file__).resolve().parent
def load(name):return json.loads((OUT/name).read_text(encoding='utf8'))
c=load('coverage.json');papers=load('papers.json');missing=load('unavailable-papers.json')
ledger=load('numeric-evidence-summary.json');reviewed=load('reviewed-configurations.json')
counts=collections.Counter()
with (OUT/'numeric-evidence.jsonl').open(encoding='utf8') as f:
    for line in f:counts[json.loads(line)['paper_id']]+=1
no_rows=[p for p in papers if not p['rows']]
for file in (OUT/'papers').glob('*/README.md'):
    lines=file.read_text(encoding='utf8').splitlines(keepends=True)
    file.write_text(''.join(line if '[PDF](' in line or '[原表](' in line else re.sub(r'(?<!\\)([\[\]])',r'\\\1',line) for line in lines),encoding='utf8')
coverage=['# 全部文献处理状态\n\n这张表逐篇列出全文状态与提取结果。表格区域含自动检测候选；零行表示没有提取出结构化表格，不能据此断言论文没有性能数据。数值原文段含参数、公式和参考文献，不等于性能结果数量。\n\n',
          '| 论文 | 全文 | 表格区域 | 表格数据行 | 原始单元格 | 数值原文段 | 校核状态 |\n| --- | --- | ---: | ---: | ---: | ---: | --- |\n']
for p in papers:
    status='原文字符/坐标自动校验通过；列含义待逐项复核' if p['rows'] else '未提取出结构化表格；保留正文及数值证据，待查漏'
    if p['paper_id']=='R034':status='已下载的一页文件仅含摘要，无性能数值；不能声称取得了详细性能结果'
    coverage.append(f"| [{p['paper_id']}](papers/{p['paper_id']}/README.md) · {p['title'].replace('|','/')} | 已取得 | {p['tables']} | {p['rows']} | {p['metric_cells']} | {counts[p['paper_id']]} | {status} |\n")
for p in missing:
    coverage.append(f"| {p['paper_id']} · {p['title'].replace('|','/')} | 未取得 | — | — | — | — | 仅有元数据或他文引用；不能标为原文核验通过 |\n")
(OUT/'COVERAGE.md').write_text(''.join(coverage),encoding='utf8')
pending={'primary_fulltext_unavailable':missing,'no_structured_table_rows':[{'paper_id':p['paper_id'],'title':p['title'],'numeric_source_blocks':counts[p['paper_id']],'status':'manual_completeness_review_required'} for p in no_rows],
         'all_table_semantics':'Automatic alignment requires source-table review before cross-paper rankings.',
         'ocr':'OCR values are separately identified; full visual review is not complete.',
         'scope':'Full-source extraction is available for 161 papers. This is not a claim of completed manual metric verification for all 190 records.'}
pending['source_form_exceptions']=[{'paper_id':'R034','source_form':'one_page_abstract','performance_numbers_available':False,'evidence':'references/POLY_GF/R034-0.pdf; PDF page 1'}]
(OUT/'pending-review.json').write_text(json.dumps(pending,ensure_ascii=False,indent=2),encoding='utf8')
readme=f'''# HQC 及可复用硬件论文指标库

数据存放于工程的 `mian/metrics/`。本次处理全部 **{len(papers)+len(missing)} 条归档记录**，其中 **{len(papers)} 份已取得全文**、**{len(missing)} 条未取得原文**。全文逐篇提供表格行、正文指标段、参考文献和来源证据，包含作者数据与论文引用的对比数据。

## 从哪里查

- [全部 190 条文献的处理状态](COVERAGE.md)：逐篇查看是否有全文、提取数量和待核项。
- [161 篇全文逐篇数据入口](ALL-PAPERS.md)：每篇有可读表格、原表截图与正文指标、公式原文。
- [按配置行汇总的结果](results.json)：{c['raw_data_rows']:,} 行，含原始配置上下文、指标、引用来源、PDF 页码及截图；[JSONL](results.jsonl) 可逐行读取。
- [原始单元格](measurements.json)：{c['measurement_cells_total']:,} 条观测，包含数字、公式、缺失符号和待解释字段。表格区域共 {c['table_regions']} 个，包含自动识别候选，不能当成已人工确认的表数。
- [SQLite 数据库](metrics.sqlite)：支持按论文、LUT、FF、BRAM、频率、周期、延迟等查询。
- [测量条件与固定周期证据](conditions.json)：保留器件、规范/配置、计时/面积边界、定时保证范围的原文和页码；未写明不推断为保证成立。
- [全部数值原文段](numeric-evidence.jsonl)：{ledger['numeric_source_blocks']:,} 段，覆盖正文与未结构化表格；每篇另有 `numeric-evidence.json`。这是查漏证据，含公式、引用编号和页码等非性能数字，不能直接作为指标榜单。

## 来源与正确性

每条表格观测保存报告论文、PDF SHA-256、PDF 页序、表号、数值原文、坐标及原始表头。配置行保留前文分组，避免脱离参数集与操作边界。引用数据保留引用方原值，关联该篇自己的参考文献条目；无法匹配到归档原文时保留完整引用文本。

本次核验了全部 {len(papers)} 份源文件哈希，**{c['exact_pdf_text_values_verified']:,} 条 PDF 文本值与原文字符和坐标完全匹配，字符核验差异为 0**。这只证明转录一致，不代表表头配列、单位或跨论文可比性已全部核准。另有 **{c['ocr_values']:,} 条 OCR 观测**，仍明确标记需目视复核。

[49 个重点配置的人工转录](reviewed-configurations.json)来自 5 篇核心论文，供核对示例；全量数据以 `results.json` 和数据库为准。不能把这 49 个配置的核验状态套用到全部数据。[校验记录](source-validation.json)、[覆盖统计](coverage.json)、[待核清单](pending-review.json)分别给出检查结果。{len(no_rows)} 篇全文尚无结构化表格行，已列入查漏清单并保留数值原文证据。

## 冲突与计算

[已核实差异](discrepancies.json)记录 7 项转录修正、原文/引用不一致、操作表头冲突和面积/AT 算术差异。例如 FastDesign 原文 FF 为 11,079，Zhang 引用表为 11,097，两者分别保留；FastDesign 的表格操作顺序与正文说明冲突也单独标注。

[自动算术检查](arithmetic-checks.json)有 {c['automated_arithmetic_flags']} 条候选，可能来自表头错配、舍入、不同工作时钟或原文问题，不能直接称为论文错误。EqS、eSlice、Slice、LUT、BRAM 单位和作者 AT 原值不混用；缺失单位保持空缺。`value_raw` 是原始文本，`value` 可能只是带后缀数值的数字部分，禁止直接据此排序带 k/M 后缀的结果。派生结果必须带公式和假设。

## 查询示例

在工程根目录运行：

```powershell
python mian/metrics/query_metrics.py --reviewed --paper 2026-SAC --metric LUT --limit 20
python mian/metrics/query_metrics.py --paper 2026-SAC --metric LUT --limit 20
python mian/metrics/query_metrics.py --metric cycles --operation decaps --limit 30 --json
python mian/metrics/query_metrics.py --contains SHAKE --limit 30
python mian/metrics/query_metrics.py --evidence --paper R081 --contains decoder --limit 10
```

数据库的 `papers`、`tables`、`rows`、`measurements`、`bibliography`、`source_statements`、`numeric_evidence` 表可以连接查询。同一资源向量及其时间必须来自同一配置；整机共享实例只计一次。比较前核准安全级别、规范版本、器件/工艺、是否包含哈希/存储/I/O、操作顺序和固定周期保证范围。

## 重建

OCR 原始响应和截图缓存保留。更改提取规则后按下面顺序重建，禁止并发运行两个主构建器：

```powershell
python mian/metrics/build_all_metrics.py
python mian/metrics/build_results.py
python mian/metrics/build_conditions.py
python mian/metrics/build_reviewed_configs.py
python mian/metrics/audit_metrics.py
python mian/metrics/build_evidence_ledger.py
python mian/metrics/publish_dataset.py
```

**当前交付是全量来源提取库；全部论文逐单元格人工语义核验尚未完成，不能宣称所有数据已经可以无条件排名或已证明“全球最优”。** 缺失全文列在 [unavailable-papers.json](unavailable-papers.json)，不会用引用方数值冒充已取得的原文。
'''
readme=readme.replace('161 份已取得全文','161 份已下载 PDF 资料（R034 是一页摘要）')
readme=readme.replace('全文逐篇提供','已下载资料逐篇提供')
readme=readme.replace('161 篇全文逐篇数据入口','161 份资料逐篇数据入口')
readme=readme.replace('当前交付是全量来源提取库','R034 的一页摘要没有性能数值，已列为来源形式例外。当前交付是全量来源提取库')
readme=readme.replace('按配置行汇总的结果','按表格原始行汇总的结果')
(OUT/'README.md').write_text(readme,encoding='utf8')
(OUT/'TABLE-IV-NOTES.md').write_text('# Zhang Table IV 转录子集\n\n`checked-records.json` 含 11 个配置，是历史子集。全量数据及核验边界见 [README](README.md)。其中引用行必须同时检查 [原文差异](discrepancies.json)，派生 eSlice 的 BRAM 单位假设不能用于未经核准的跨论文排名。\n',encoding='utf8')
root=OUT.parent/'README.md';text=root.read_text(encoding='utf8')
marker='## 全量指标数据库'
if marker not in text:
    text=text.replace('## 扩展检索与归档',marker+'\n\n[指标库入口](metrics/README.md)提供全部全文的表格行、原文证据、引用数据及查询数据库；[逐篇覆盖状态](metrics/COVERAGE.md)明确列出未取得全文和待复核项。自动提取与人工核验状态分别标记。\n\n## 扩展检索与归档',1)
    root.write_text(text,encoding='utf8')
print('Published',len(papers),'fulltexts and',len(missing),'unavailable entries;',len(no_rows),'papers without structured rows')
