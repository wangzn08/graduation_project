import pathlib,json,re,hashlib,fitz,collections,unicodedata,csv
r=pathlib.Path('mian'); rows=json.loads((r/'search/screened.json').read_text(encoding='utf8'))
remove=['karatsuba matrix','synthesis comparison','photonic','current mode circuit','approximate computation','fast delta','hadamard-haar','bifore','four level hadamard','fast fourier transform algorithm using hadamard','algorithms for fast reed-muller transform']
# Exact generic chapter titles are retained only in the raw search records.
rows=[x for x in rows if x['title'].lower() != 'walsh-hadamard transform' and not any(z in x['title'].lower() for z in remove)]
old=json.loads((r/'manifest.json').read_text(encoding='utf8'))
def norm(t):return re.sub('[^a-z0-9]','',unicodedata.normalize('NFKD',t).lower().replace('ﬁ','fi'))
seen={norm(x['title']) for x in old};unique=[]
for x in rows:
 key=norm(x['title'])
 if key in seen:continue
 seen.add(key);unique.append(x)
rows=unique
relevance={
'HQC':'直接对应 HQC 架构、运算或防护。比较前需核对规范版本、采样方法及 KEM 功能边界。',
'RS':'对应 rtl/decaps/decoding/rs 和 Encaps 的 RS 编码。检查 GF256 本原多项式、缩短码、纠错能力和失败判定。通信码配置的资源数需重新实现后比较。',
'RM':'对应 rtl/decaps/decoding/rm 的 FHT 蝶形、存储与峰值选择。高阶 RM/RPA 结构用于调度借鉴，HQC 一阶重复 RM 的参数需单独映射。精确译码要求保留整数运算精度。',
'HASH':'对应 rtl/shared/hash。提取轮迭代、展开、状态存储和接口策略；复用到 SHAKE256 时还需实现正确 rate、域分离、padding、吸收及挤出控制。',
'POLY_GF':'对应 rtl/shared/multiplier 和 GF256 算术。二进制多项式与整数乘法进位规则不同，有限域约减和 HQC 循环环约减也需分别处理。'
}
papers=[]; body=['# HQC 可参考硬件文献扩展索引\n\n检索日期为 2026-12-11，年份扩展至早期基础硬件研究。原始查询、返回记录和题名筛查结果在 search/。此文件与年份目录中的 26 篇 HQC 主档合读。\n\n每项写明作者、出版物、DOI、关联模块和性能出处。研究点由题名标识，摘要数值线索由程序提取并单独标记，不能直接作为同口径排行榜。原文性能表通常包含多个设计和基线，进一步引用前要核对具体行。空缺字段明确保留待核对状态。\n\n']
for x in rows:
 if not x['year']:
  match=re.search(r'(?:19|20)[0-9]{2}',x['doi'])
  x['year']=int(match.group()) if match else '年份待核'
 f=r/x['path'];pages=[];count=0;clues=[]
 if f.exists():
  try:
   d=fitz.open(f);count=len(d)
   pages=[i+1 for i,p in enumerate(d) if re.search(r'\bTABLE\b|\bTable\b',p.get_text())]
   first=d[0].get_text()
   a=re.split(r'Abstract[.\s—–-]*',first,flags=re.I)
   abstract=a[1] if len(a)>1 else ''
   abstract=re.split(r'Keywords|Index Terms|INTRODUCTION|\n1\s*\n',abstract,flags=re.I)[0]
   clues=re.findall(r'(?i)\b\d[\d,.]*(?:\s*[×x%]|\s*(?:[kmg]?hz|[kmg]?bps|luts?|slices?|ffs?|brams?|cycles?|clocks?|ns|µs|us|ms|gates?|mm2|mw|gb/s))',abstract)
   x['sha256']=hashlib.sha256(f.read_bytes()).hexdigest();x['pages']=count
   d.close()
  except Exception as e:x['parse_error']=str(e)
 x['downloaded']=bool(count)
 metric='摘要数值线索为 '+ '、'.join(dict.fromkeys(clues[:12]))+'，归属和配置需在原文确认。' if clues else '摘要未提取到可直接归属的硬件数值，性能字段待按原文表格核对。'
 x['abstract_metric_candidates']=clues[:12];x['table_pages']=pages
 author=x['authors'] or '元数据未提供'
 body.append(f"## {x['id']} · {x['title']}\n\n{x['year']} · {author} · {x['venue']}\n\n研究点为题名所述的 {x['title']}。\n\n{relevance[x['category']]}\n\n{metric}\n\n")
 if count:
  body.append(f"已下载并解析，共 {count} 页。")
  if pages:body.append("表格定位 "+'、'.join(f"[PDF {p}]({x['path']}#page={p})" for p in pages[:15])+"。")
  body.append(f" [全文]({x['path']})")
 else:body.append('全文尚未取得，已尝试出版方元数据提供的 PDF 地址。')
 body.append(f" · [DOI](https://doi.org/{x['doi']})\n\n")
 papers.append(x)
extras=json.loads((r/'search/additional.json').read_text(encoding='utf-8-sig'))
extras.append(['HQC-Protected','HQC','https://opencryptology.org/2026/2359.pdf','Area-Efficient Hardware Architecture of the Post-Quantum HQC Cryptosystem with Side-Channel Protection'])
manual={
'RS-Massey':('给出移位寄存器综合与 BCH 译码的 Berlekamp-Massey 关系，作为 RS 关键方程求解器的算法基础。','基础算法论文，硬件面积和频率需通过后续实现论文比较。'),
'RM-SoftOutput':('采用符号数值计算和修改后的比较器，构建流水一阶 RM 软输出译码器。','出版方/摘要报告码长不超过 32 时达到 350 MHz；HQC RM(1,7) 的 128 长度需要重新映射。全文尚未取得。'),
'POLY-RacingBIKE':('优化稀疏乘法和基于扩展欧几里得的多项式求逆，并在 KEM 操作间共享资源。','Artix-7，轻量核 3,777 slices，KG/E/D 为 3,797/443/6,896 µs；高速核 7,332 slices，为 1,672/132/1,892 µs。属于 BIKE 整机指标，HQC 可参考其乘法与存储设计。'),
'POLY-LargeBinary':('面向不同 Artix-7 容量给出可扩展大规模二进制多项式乘法模板。','多种器件和参数配置，面积、延迟和带宽需按原文对应行记录。'),
'HQC-GMD':('结合 RM 可靠性和 GMD RS 译码，优化短码低码率硬件。','HQC-128 RS 码长从 46 缩至 36；解密延迟降低 20%，面积降低 15%。修改码参数，需与标准兼容实现分别比较。'),
'HQC-NPU':('把 FHT、GF 运算、综合和求根向量化到 Hexagon HVX。','Snapdragon 8 Gen 2 实机及模拟器；能效最多改善 18.13 倍。算力来自 HVX，属于可编程处理器协同参考。'),
'HQC-Protected':('复用译码期间空闲的 Keccak 产生动态功耗，减弱功耗相关性。','Artix-7 139 MHz、11,489 LUT、6,785 FF、4 DSP；防护逻辑面积开销小于 0.5%，16 BRAM36；带防护 HQC-128 KG/E/D 为 93,442/211,819/414,864 周期，672.245/1,523.878/2,984.633 µs（表 III）。'),
'HQC-Sensitivity':('敏感变量分析和 MIMO-SNI 可组合高阶掩码。','偏重软件掩码及安全组合，性能按正文软件基准解释，不能当作 FPGA 整机面积。'),
'RS-Gao':('插值、部分扩展欧几里得和消息恢复的 Gao 译码算法。','基础算法论文；没有可直接对比的 FPGA LUT、布线频率或完整 KEM AT。'),
'HASH-Overview':('Keccak 团队实现指南，覆盖轮函数、位交织和多种硬件粒度。','按具体状态宽度、轮数和接口参数读取硬件结果，作为实现规范与架构参考。')}
for id,cat,url,title in extras:
 f=r/f'references/{cat}/{id}.pdf';count=0;pages=[]
 if f.exists():
  with fitz.open(f) as d:
   count=len(d);pages=[i+1 for i,p in enumerate(d) if re.search(r'\bTABLE\b|\bTable\b',p.get_text())]
 innovation,metric=manual.get(id,('研究题名所述的 '+title+'，用于对应算子的架构比较。','硬件数值待逐表核对，参见本地全文。'))
 body.append(f"## {id} · {title}\n\n创新点为{innovation}\n\n性能指标为{metric}\n\n{relevance[cat]}\n\n")
 if count:body.append(f"[全文](references/{cat}/{id}.pdf)，{count} 页，表格页序 {', '.join(map(str,pages)) or '无表格标记'}。")
 else:body.append('全文下载尚未成功。')
 body.append(f" [来源]({url})\n\n")
 papers.append({'id':id,'category':cat,'title':title,'downloaded':bool(count),'path':f'references/{cat}/{id}.pdf','pages':count,'source':url,'sha256':hashlib.sha256(f.read_bytes()).hexdigest() if count else None})
(r/'REFERENCES.md').write_text(''.join(body),encoding='utf8')
(r/'search/catalog.json').write_text(json.dumps(papers,ensure_ascii=False,indent=2),encoding='utf8')
print('New unique records',len(papers),'PDF',sum(x['downloaded'] for x in papers),'plus original',len(old))
