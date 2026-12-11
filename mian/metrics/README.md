# HQC 及可复用硬件论文指标库

数据存放于工程的 `mian/metrics/`。本次处理全部 **190 条归档记录**，其中 **161 份已下载 PDF 资料（R034 是一页摘要）**、**29 条未取得原文**。已下载资料逐篇提供表格行、正文指标段、参考文献和来源证据，包含作者数据与论文引用的对比数据。

## 从哪里查

- [全部 190 条文献的处理状态](COVERAGE.md)：逐篇查看是否有全文、提取数量和待核项。
- [161 份资料逐篇数据入口](ALL-PAPERS.md)：每篇有可读表格、原表截图与正文指标、公式原文。
- [按表格原始行汇总的结果](results.json)：4,354 行，含原始配置上下文、指标、引用来源、PDF 页码及截图；[JSONL](results.jsonl) 可逐行读取。
- [原始单元格](measurements.json)：17,282 条观测，包含数字、公式、缺失符号和待解释字段。表格区域共 585 个，包含自动识别候选，不能当成已人工确认的表数。
- [SQLite 数据库](metrics.sqlite)：支持按论文、LUT、FF、BRAM、频率、周期、延迟等查询。
- [测量条件与固定周期证据](conditions.json)：保留器件、规范/配置、计时/面积边界、定时保证范围的原文和页码；未写明不推断为保证成立。
- [全部数值原文段](numeric-evidence.jsonl)：20,566 段，覆盖正文与未结构化表格；每篇另有 `numeric-evidence.json`。这是查漏证据，含公式、引用编号和页码等非性能数字，不能直接作为指标榜单。

## 来源与正确性

每条表格观测保存报告论文、PDF SHA-256、PDF 页序、表号、数值原文、坐标及原始表头。配置行保留前文分组，避免脱离参数集与操作边界。引用数据保留引用方原值，关联该篇自己的参考文献条目；无法匹配到归档原文时保留完整引用文本。

本次核验了全部 161 份源文件哈希，**15,640 条 PDF 文本值与原文字符和坐标完全匹配，字符核验差异为 0**。这只证明转录一致，不代表表头配列、单位或跨论文可比性已全部核准。另有 **1,642 条 OCR 观测**，仍明确标记需目视复核。

[49 个重点配置的人工转录](reviewed-configurations.json)来自 5 篇核心论文，供核对示例；全量数据以 `results.json` 和数据库为准。不能把这 49 个配置的核验状态套用到全部数据。[校验记录](source-validation.json)、[覆盖统计](coverage.json)、[待核清单](pending-review.json)分别给出检查结果。31 篇全文尚无结构化表格行，已列入查漏清单并保留数值原文证据。

## 冲突与计算

[已核实差异](discrepancies.json)记录 7 项转录修正、原文/引用不一致、操作表头冲突和面积/AT 算术差异。例如 FastDesign 原文 FF 为 11,079，Zhang 引用表为 11,097，两者分别保留；FastDesign 的表格操作顺序与正文说明冲突也单独标注。

[自动算术检查](arithmetic-checks.json)有 215 条候选，可能来自表头错配、舍入、不同工作时钟或原文问题，不能直接称为论文错误。EqS、eSlice、Slice、LUT、BRAM 单位和作者 AT 原值不混用；缺失单位保持空缺。`value_raw` 是原始文本，`value` 可能只是带后缀数值的数字部分，禁止直接据此排序带 k/M 后缀的结果。派生结果必须带公式和假设。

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

**R034 的一页摘要没有性能数值，已列为来源形式例外。当前交付是全量来源提取库；全部论文逐单元格人工语义核验尚未完成，不能宣称所有数据已经可以无条件排名或已证明“全球最优”。** 缺失全文列在 [unavailable-papers.json](unavailable-papers.json)，不会用引用方数值冒充已取得的原文。
