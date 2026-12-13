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
author_claim = re.compile(r'\b(?:we (?:present|propose|introduce|implement|design|develop)|'
                          r'(?:this (?:paper|work|article)|the authors) (?:presents?|proposes?|introduces?)|'
                          r'(?:architecture|algorithm|scheme|implementation) (?:is|are) proposed)\b', re.I)

def abstract_excerpt(raw):
    # Only a short locator from the authors' own abstract; layout/OCR may interrupt a sentence.
    body = ' '.join(re.sub(r'-\s*\n\s*(?=[a-z])', '', raw).split())
    mark = re.search(r'\babstract\b\s*[.\-—:]?', body, re.I)
    if not mark:
        return ''
    body = re.split(r'\b(?:index terms|key ?words|introduction)\b', body[mark.end():], maxsplit=1, flags=re.I)[0]
    claim = author_claim.search(body)
    if not claim:
        return ''
    phrase = re.split(r'(?<=[.!?])\s+', body[claim.start():], maxsplit=1)[0].split()
    if len(phrase) < 5:
        return ''
    return (' '.join(phrase[:18]) + (' …' if len(phrase)>18 else '')).replace('|', '/')
papers = {p['paper_id']:p for p in load('metrics/papers.json')}
rows = []
for item in load('manifest.json') + load('search/catalog.json'):
    ident = item['id']; record = papers.get(ident); hits = {}; excerpt = ''
    if record:
        with fitz.open(ARCHIVE/record['source_pdf']) as doc:
            for index,page in enumerate(doc, 1):
                raw = page.get_text()
                if index <= 2 and not excerpt:
                    phrase = abstract_excerpt(raw)
                    if phrase:
                        excerpt = f'PDF p.{index} · {phrase}'
                heading = re.search(r'(?im)^\s*(?:(?:[0-9]+\.?|[IVX]+\.)\s+)?(?:references|bibliography)\s*$', raw)
                body = ' '.join((raw[:heading.start()] if heading else raw).split())
                for name,pattern in rules.items():
                    if name not in hits and re.search(pattern,body,re.I):hits[name]=index
                if heading:
                    break
    elif item.get('abstract'):
        phrase = abstract_excerpt('Abstract. ' + item['abstract'])
        if phrase:
            excerpt = '元数据摘要 · ' + phrase
        for name, pattern in rules.items():
            if re.search(pattern, item['abstract'], re.I):
                hits[name] = '元数据摘要'
    rows.append((ident,item['title'],record,hits,excerpt))
assert len(rows)==len({row[0] for row in rows})==190
lines=['# 归档论文的方法定位索引','', '方法线索按正文术语定位，可能来自相关工作。右栏从摘要定位作者自述，仅摘首条匹配的至多 18 个词，供返回原页核对。扫描件、元数据和缺失全文分别保留证据状态。','', '| 文献 | 题名 | 方法线索及 PDF 页码 | 摘要中作者自述的原文定位 |','| --- | --- | --- | --- |']
for ident,title,record,hits,excerpt in rows:
    link=f"[{ident}](../../mian/{record['source_pdf']})" if record else ident
    location='；'.join(f'{name} p.{page}' if isinstance(page,int) else f'{name}（{page}）' for name,page in hits.items()) or ('未识别，待核原页' if record else '未取得原文')
    if ident == 'R034':
        location += '（归档文件仅含摘要）'
    if not record and hits:
        location += '；未取得原文'
    lines.append(f"| {link} | {title.replace('|','/')} | {location} | {excerpt or '待核'} |")
(HERE/'paper-methods.md').write_text('\n'.join(lines)+'\n',encoding='utf8')
print(len(rows),'records;',sum(bool(row[3]) for row in rows),'with text hits')
print(sum(bool(row[4]) for row in rows),'with author-claim locators')
