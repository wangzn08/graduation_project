"""Locate architecture concepts in the archived sources for subsequent review."""
import json
from pathlib import Path
import re
import fitz

HERE = Path(__file__).resolve().parent
ARCHIVE = HERE.parents[1] / 'mian'

def load(path):
    return json.loads((ARCHIVE / path).read_text(encoding='utf8'))

rules = {
    '存储分块或共享': r'shared.{0,25}(?:bank|memor|register)|banked memor|memory sharing|memory reuse',
    '调度重叠': r'overlap|fine.grained schedul|concurrent execution',
    '寄存器与轮函数复用': r'iterative architect|round.unroll|unrolled architect|resource shar|folded architect',
    '采样与重复检测': r'duplicate detection|duplicate check|rejection sampl|constant.weight word',
    '多项式与有限域并行': r'karatsuba|barrel shift|sparse.dense|digit.serial|digit.parallel|bit.serial multiplier',
    'RS 译码': r'chien search|berlekamp|key equation|euclidean algorithm|forney',
    'RM 译码': r'walsh.hadamard|fast hadamard|reed.muller decod',
    '哈希实现': r'keccak.f|sponge construction|keccak permutation|theta step',
}
papers = {p['paper_id']:p for p in load('metrics/papers.json')}
rows = []
for item in load('manifest.json') + load('search/catalog.json'):
    ident = item['id']; record = papers.get(ident); hits = {}
    if record:
        with fitz.open(ARCHIVE/record['source_pdf']) as doc:
            for index,page in enumerate(doc, 1):
                body = ' '.join(page.get_text().split())
                body = re.split(r'\bREFERENCES\b',body,maxsplit=1)[0]
                for name,pattern in rules.items():
                    if name not in hits and re.search(pattern,body,re.I):hits[name]=index
    rows.append((ident,item['title'],record,hits))
assert len(rows)==len({row[0] for row in rows})==190
lines=['# 归档论文的方法定位索引','', '按可搜索 PDF 正文定位术语首次出现的页码。命中可能来自相关工作；本表不把术语归为作者创新，也不把未命中理解为论文没有讨论。扫描件和缺失全文保留待核。','', '| 文献 | 题名 | 方法线索及 PDF 页码 |','| --- | --- | --- |']
for ident,title,record,hits in rows:
    link=f"[{ident}](../../mian/{record['source_pdf']})" if record else ident
    location='；'.join(f'{name} p.{page}' for name,page in hits.items()) or ('未识别，待核原页' if record else '未取得原文')
    lines.append(f"| {link} | {title.replace('|','/')} | {location} |")
(HERE/'paper-methods.md').write_text('\n'.join(lines)+'\n',encoding='utf8')
print(len(rows),'records;',sum(bool(row[3]) for row in rows),'with text hits')
