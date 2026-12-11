"""Keep all numeric text blocks as unclassified evidence, including missed tables.

This is a completeness backstop, not an assertion that every number is a metric.
"""
import json
import pathlib
import re
import sqlite3
import fitz
from build_all_metrics import ocr_words, group_lines

ROOT=pathlib.Path(__file__).resolve().parents[1]
OUT=ROOT/'metrics'
papers=json.loads((OUT/'papers.json').read_text(encoding='utf8'))
tables=json.loads((OUT/'tables.json').read_text(encoding='utf8'))
ledger=[]
for paper in papers:
    doc=fitz.open(ROOT/paper['source_pdf']);records=[]
    for page_index,page in enumerate(doc):
        blocks=[{'bbox':list(b[:4]),'text':b[4],'source_method':'pdf_text'} for b in page.get_text('blocks') if b[6]==0]
        blocks=[b for b in blocks if 'Authorized licensed use limited to:' not in b['text']]
        text=''.join(b['text'] for b in blocks)
        if len(text.strip())<150 or sum(ord(c)<32 and c not in '\n\r\t' for c in text)>10:
            words=ocr_words(f"{paper['paper_id']}-FULL-{page_index+1:03d}",list(page.rect),3)
            if words:
                blocks=[{'bbox':[min(w[0] for w in l['words']),min(w[1] for w in l['words']),max(w[2] for w in l['words']),max(w[3] for w in l['words'])],'text':l['text'],'source_method':'ocr'} for l in group_lines(words)]
        for block in blocks:
            if not re.search(r'\d',block['text']):continue
            linked=[t['table_id'] for t in tables if t['paper_id']==paper['paper_id'] and t['pdf_page']==page_index+1 and fitz.Rect(t['bbox']).intersects(fitz.Rect(block['bbox']))]
            records.append({'evidence_id':f"{paper['paper_id']}-P{page_index+1:03d}-B{len(records)+1:05d}",'paper_id':paper['paper_id'],'pdf_page':page_index+1,'bbox':block['bbox'],'source_method':block['source_method'],'text_raw':block['text'],'overlapping_table_regions':linked,'classification':'unclassified_numeric_source_block; may include bibliography, labels, formulas or measurements','source_pdf':paper['source_pdf'],'source_sha256':paper['source_sha256']})
    doc.close();ledger.extend(records)
    (OUT/'papers'/paper['paper_id']/'numeric-evidence.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf8')
(OUT/'numeric-evidence.jsonl').write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in ledger),encoding='utf8')
db=sqlite3.connect(OUT/'metrics.sqlite')
db.execute('DROP TABLE IF EXISTS numeric_evidence')
keys=list(ledger[0]);db.execute('CREATE TABLE numeric_evidence ('+','.join('"'+k+'" TEXT' for k in keys)+')')
db.executemany('INSERT INTO numeric_evidence VALUES ('+','.join('?' for _ in keys)+')',[tuple(json.dumps(r[k],ensure_ascii=False) if isinstance(r[k],(list,dict)) else r[k] for k in keys) for r in ledger])
db.execute('CREATE INDEX numeric_evidence_paper ON numeric_evidence(paper_id)');db.commit();db.close()
(OUT/'numeric-evidence-summary.json').write_text(json.dumps({'papers_scanned':len(papers),'numeric_source_blocks':len(ledger),'ocr_blocks':sum(r['source_method']=='ocr' for r in ledger),'scope':'unclassified source evidence; not a count of performance measurements'},ensure_ascii=False,indent=2),encoding='utf8')
print('numeric source evidence blocks',len(ledger))
