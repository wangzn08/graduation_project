import pathlib,json,collections,re,hashlib,fitz
r=pathlib.Path('mian')
old=json.loads((r/'manifest.json').read_text(encoding='utf8'))
new=json.loads((r/'search/catalog.json').read_text(encoding='utf8'))
counts=collections.Counter(x['category'] for x in new)
n=sum(x['downloaded'] for x in new)+len(old)
intro=f"""## 扩展检索与归档

2026-12-11 第二轮已把年份扩展到早期基础论文。按 DOI 与规范化题名去重后，本档与扩展索引合计 **{len(old)+len(new)} 条文献记录**，已取得并解析 **{n} 份全文**。其中包含少量实现指南、基础算法和软件协同参考，均按用途标记。

[扩展文献逐项索引](REFERENCES.md) 给出新增 {len(new)} 条记录的作者、年份、出版物、DOI、工程关联、全文状态和表格页码。[完整元数据](search/catalog.json) 与 [原始检索记录](search/) 可用于复核。扩展部分的研究点按题名标识，摘要数值线索由程序提取；尚未逐表确认的指标均保留待核对标记。下方 26 篇原有主档保存人工整理的创新点及代表指标。

| 扩展方向 | 新增记录数 | 工程用途 |
| --- | ---: | --- |
| HQC 整机、译码及防护 | {counts['HQC']} | 版本、端到端调度、固定周期和侧信道实现 |
| RS 编码与译码 | {counts['RS']} | 编码、综合、关键方程、求根与错误值恢复 |
| RM 与 Hadamard | {counts['RM']} | FHT、蝶形、数据重排及峰值选择 |
| Keccak、SHA-3、SHAKE | {counts['HASH']} | 轮展开、迭代、存储和接口 |
| 二进制多项式与 GF 算术 | {counts['POLY_GF']} | 乘法器、有限域运算及面积时序折中 |

题名筛查共检视了原始查询返回的记录，未纳入项目保存在 search/excluded.json。Crossref 检索存在无关词命中，原始返回数量不会当作相关论文数量。开放网络检索及引用回溯仍无法证明全球文献零遗漏，未获取全文的记录会继续显示其状态。

本轮补入的直接 HQC 研究包括 2026/2359 防护整机、GMD RS 译码、HVX 译码，以及敏感变量分析。GMD 的码长变化和 HVX 的执行平台均需在 AT 比较时说明。对基础算子，统一采用完整 KEM 的实例测量边界，复用算子只计一次。

"""
p=r/'README.md';s=p.read_text(encoding='utf8')
s=re.sub(r'## 扩展检索与归档.*?(?=## 阅读与比较)',lambda _:intro,s,flags=re.S) if '## 扩展检索与归档' in s else s.replace('## 阅读与比较',intro+'## 阅读与比较')
p.write_text(s,encoding='utf8')
all_records=list(old)+[x for x in new if x['downloaded']]
checks=[]
for x in all_records:
 path=x.get('file',x.get('path'));f=r/path
 with fitz.open(f) as d:assert len(d)>0
 sha=hashlib.sha256(f.read_bytes()).hexdigest()
 assert sha==x['sha256'],str(f)
 checks.append({'id':x['id'],'file':path,'sha256':sha,'pages':x['pages']})
for name in ['README.md','REFERENCES.md']:
 for link in re.findall(r'\]\(([^)]+)\)',(r/name).read_text(encoding='utf8')):
  if link.startswith('http'):continue
  assert (r/link.split('#')[0]).exists(),link
(r/'fulltext-manifest.json').write_text(json.dumps(checks,ensure_ascii=False,indent=2),encoding='utf8')
(r/'search/coverage.json').write_text(json.dumps({'date':'2026-12-11','original_records':len(old),'new_records':len(new),'indexed_fulltext_count':n,'new_by_topic':dict(counts),'doi_dedup':True,'title_dedup':True,'summary_status':'Original main entries have manually recorded representative metrics. Expanded entries identify title-based research scope and automatically extracted abstract metric candidates. Individual configuration/table attribution remains pending where marked.'},ensure_ascii=False,indent=2),encoding='utf8')
print('verified',len(checks),'PDF hashes, parsing and Markdown links')
