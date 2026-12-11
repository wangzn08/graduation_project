"""Build traceable rows and measurements for every archived paper.

PDF text is retained verbatim. OCR readings and column assignments have separate
validation states so that extraction never silently becomes a verified result.
"""
import collections
import difflib
import hashlib
import json
import pathlib
import re
import sqlite3
import statistics
import unicodedata

import fitz

from prepare_regions import captions

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / 'metrics'
NUMERIC = re.compile(r'^[−–+-]?(?:\d[\d,]*(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?(?:[kKmMG%*†‡×]|[a-z])?$')
CAP = re.compile(r'^\s*(?:TABLE|Table|Tabel|TABEL|Tabla|TABLA|Tabela)\s*([IVXLC]+|\d+(?:[-.]\d+)*)(?:[.:\s]|$)')


def load_json(path, default=None):
    return json.loads(path.read_text(encoding='utf-8-sig')) if path.exists() else default


def normalized(text):
    text = text.replace('ﬁ','fi').replace('ﬂ','fl').replace('ﬃ','ffi')
    return re.sub(r'[^a-z0-9]', '', unicodedata.normalize('NFKD',text).lower())


def is_number(text):
    return bool(NUMERIC.fullmatch(text.strip())) or bool(re.fullmatch(r'\d[\d,.]*(?:/\d[\d,.]*)+',text.strip())) or bool(re.fullmatch(r'\d[\d,.]*\([^()]+\)',text.strip()))


def group_lines(words):
    lines = []
    for word in sorted(words,key=lambda w:((w[1]+w[3])/2,w[0])):
        center=(word[1]+word[3])/2
        line=next((l for l in reversed(lines[-4:]) if abs(l['y']-center)<max(2.1,min(4,(word[3]-word[1])*0.32))),None)
        if line is None:
            line={'y':center,'words':[]}
            lines.append(line)
        line['words'].append(word)
    for line in lines:
        line['words'].sort(key=lambda w:w[0])
        line['text']=' '.join(w[4] for w in line['words'])
        line['numeric_count']=sum(is_number(w[4]) for w in line['words'])
    return sorted(lines,key=lambda l:l['y'])


def ocr_words(job_id, bbox, scale):
    expanded=OUT/'ocr-rapid-expanded'/(job_id+'.json')
    rapid=OUT/'ocr-rapid'/(job_id+'.json')
    refined=OUT/'ocr-refined-v2'/(job_id+'.json')
    data=load_json(expanded if expanded.exists() else rapid if rapid.exists() else refined if refined.exists() else OUT/'ocr-results'/(job_id+'.json'),{})
    bbox=data.get('pdf_bbox',bbox)
    scale=data.get('scale',scale)
    return [[w['bbox'][0]/scale+bbox[0],w['bbox'][1]/scale+bbox[1],w['bbox'][2]/scale+bbox[0],w['bbox'][3]/scale+bbox[1],w['text']] for w in data.get('words',[])]


def numeric_value(raw):
    text=raw.strip().replace('−','-').replace('–','-')
    if '/' in text or '×' in text:
        return None,None
    match=re.fullmatch(r'([+-]?[\d,]+(?:\.\d+)?(?:[eE][+-]?\d+)?)([kKmMG%*†‡]|[a-z]|\([^()]+\))?',text)
    if not match:return None,None
    value=float(match[1].replace(',',''))
    return value,match[2]


def references(doc, archive):
    text='\n'.join(p.get_text() for p in doc)
    headings=list(re.finditer(r'(?im)^\s*(?:\d+\.?\s*)?(?:REFERENCES|References|Bibliography)\s*$',text))
    if not headings:return {}
    tail=text[headings[-1].end():]
    marks=list(re.finditer(r'(?m)^\s*(?:\[([^\]\n]{1,22})\]|(\d{1,3})\.)\s*',tail))
    result={}
    for i,mark in enumerate(marks):
        key=mark[1] or mark[2]
        value=tail[mark.end():marks[i+1].start() if i+1<len(marks) else len(tail)]
        value=re.sub(r'Authorized licensed use limited to:.*?Restrictions apply\.','',value,flags=re.S)
        value=' '.join(value.split())
        compact=normalized(value)
        matches=[x['id'] for x in archive if len(normalized(x.get('title','')))>25 and normalized(x['title']) in compact]
        result[key]={'reference_key':key,'bibliography_text':value,'matched_archive_ids':matches,'match_method':'normalized_title_substring' if matches else None}
    return result


def fallback_regions(page, existing, full_ocr):
    found=[]
    caplist=captions(page)
    if not caplist:
        for line in group_lines(full_ocr):
            match=CAP.match(line['text'])
            if match:
                words=line['words'];caplist.append({'number':match[1],'text':line['text'],'bbox':[min(w[0] for w in words),min(w[1] for w in words),max(w[2] for w in words),max(w[3] for w in words)]})
    for cap in caplist:
        if any(t.get('caption',{}).get('number')==cap['number'] for t in existing+found):continue
        center=(cap['bbox'][0]+cap['bbox'][2])/2
        width=page.rect.width
        if abs(center-width/2)<width*0.10 or cap['bbox'][2]-cap['bbox'][0]>width*.52:
            x0,x1=25,width-25
        elif center<width/2:x0,x1=25,width/2-5
        else:x0,x1=width/2+5,width-25
        source=[list(w[:4])+[w[4]] for w in page.get_text('words')]
        if len(source)<12:source=full_ocr
        lines=group_lines([w for w in source if x0<w[0] and w[2]<x1])
        dense=[l for l in lines if l['numeric_count']>=2 and abs(l['y']-cap['bbox'][1])<240]
        if not dense:
            # Algebraic hardware-complexity tables can contain symbolic values only.
            y0=max(25,cap['bbox'][1]-105)
            y1=min(page.rect.height-25,cap['bbox'][3]+105)
            rect=fitz.Rect(x0,y0,x1,y1)
            found.append({'bbox':list(rect),'caption':cap,'vector_words':[list(w[:4])+[w[4]] for w in page.get_text('words',clip=rect)],'ocr_needed':False,'region_method':'caption_symbolic_window','boundary_review':'required'})
            continue
        # Locate the closest contiguous numeric run on either side of the caption.
        groups=[]
        for line in dense:
            if not groups or line['y']-groups[-1][-1]['y']>28:groups.append([])
            groups[-1].append(line)
        candidates=[g for g in groups if len(g)>=2]
        if not candidates:candidates=groups
        selected=min(candidates,key=lambda g:min(abs(l['y']-cap['bbox'][1]) for l in g))
        y0=max(25,min(l['y'] for l in selected)-45)
        y1=min(page.rect.height-25,max(l['y'] for l in selected)+12)
        rect=fitz.Rect(x0,y0,x1,y1)
        found.append({'bbox':list(rect),'caption':cap,'vector_words':[list(w[:4])+[w[4]] for w in page.get_text('words',clip=rect)],'ocr_needed':False,'region_method':'caption_numeric_run','boundary_review':'required'})
    return found


def classify_metric(header):
    h=header.lower().replace('μ','µ')
    if re.search(r'\blutram\b|\blut.?ram\b',h):return 'LUTRAM',None
    if re.search(r'parallel\s+slices|\bbw\b|data.?width|bit.?width',h):return None,None
    resource_names={name for name,pattern in [('LUT',r'\blut\w*\b'),('FF',r'\bff\w*\b|flip.?flop'),('DSP',r'\bdsp\w*\b'),('BRAM',r'\bbram\w*\b|\bbr\b|ramb'),('slice',r'\bslices?\b'),('eqslice',r'eslices?|eqs')] if re.search(pattern,h)}
    if len(resource_names)>1:return None,None
    if re.search(r'\blut\w*\b|look.?up',h):return 'LUT','count'
    if re.search(r'\bff\w*\b|flip.?flop|register',h):return 'FF','count'
    if re.search(r'\bdsp\w*\b',h):return 'DSP','count'
    if re.search(r'\bbram\w*\b|\bbr\b|ramb',h):return 'BRAM',None
    if re.search(r'eslices?|eqs|equivalent.*slice',h):return 'equivalent_slice_author',None
    if 'slice' in h:return 'slice',None
    if re.search(r'\b(?:at|atp|adp|eadp|tps)[a-d]?\b',h) or re.search(r't\s*[x×]\s*a',h):return 'efficiency_author',None
    if 'ghz' in h:return 'frequency','GHz'
    if 'mhz' in h:return 'frequency','MHz'
    if 'khz' in h:return 'frequency','kHz'
    if re.search(r'\b(?:freq|fmax|f_max)\b',h):return 'frequency',None
    if re.search(r'k.?cycles',h):return 'cycles','kcycle'
    if re.search(r'cycles?|clocks?|cyc\.',h):return 'cycles','cycle'
    for unit,pattern in [('Gbps',r'gbps|gb/s'),('Mbps',r'mbps|mb/s'),('Kbps',r'kbps|kb/s')]:
        if re.search(pattern,h):return 'throughput',unit
    if 'throughput' in h:return 'throughput',None
    if 'power' in h:return 'power','mW' if 'mw' in h else None
    if 'energy' in h:return 'energy',None
    if 'area' in h:return 'area',None
    for unit in ['ns','µs','us','ms']:
        if re.search(r'(?<![a-z])'+unit+r'(?![a-z])',h):return 'time',unit
    if re.search(r'latency|delay|time',h):return 'time',None
    return None,None


def table_rows(words, table):
    lines=group_lines(words)
    data=[l for l in lines if l['numeric_count']>=2]
    if not data:
        rows=[{'record_id':f"{table['id']}-R{i+1:03d}",'raw_text':line['text'],'cells':[line['text']],'context_rows_before':[],'reference_keys':re.findall(r'\[([^\]]+)\]',line['text']),'result_origin':'unspecified','bbox':[min(w[0] for w in line['words']),min(w[1] for w in line['words']),max(w[2] for w in line['words']),max(w[3] for w in line['words'])]} for i,line in enumerate(lines)]
        return [{'column':1,'header_raw':'原始符号或文字行','metric':None,'unit':None,'x_range':[table['bbox'][0],table['bbox'][2]],'assignment_status':'symbolic_or_text_row'}],rows,[]
    frequencies=collections.Counter(l['numeric_count'] for l in data if l['numeric_count']>=3)
    count=frequencies.most_common(1)[0][0] if frequencies else 2
    samples=[l for l in data if l['numeric_count']==count]
    centers=[]
    for index in range(count):
        positions=[[(w[0]+w[2])/2 for w in l['words'] if is_number(w[4])][index] for l in samples]
        if positions:centers.append(statistics.median(positions))
    if not centers:return [],[],[]
    # Keep a row-label column when numeric columns start to its right.
    if centers[0]-table['bbox'][0]>20:
        centers.insert(0,(table['bbox'][0]+centers[0])/2-5)
    borders=[table['bbox'][0]]+[(a+b)/2 for a,b in zip(centers,centers[1:])]+[table['bbox'][2]]
    minimum=max(2,int(count*.6))
    data=[l for l in data if l['numeric_count']>=minimum]
    first_data=min(l['y'] for l in data)
    headers=[l for l in lines if l['y']<first_data]
    operation_headers=[]
    for line in headers:
        for word in line['words']:
            token=word[4].lower()
            op='keygen' if 'keygen' in token else 'encaps' if 'encap' in token else 'decaps' if 'decap' in token else None
            if op:operation_headers.append(((word[0]+word[2])/2,op))
    columns=[]
    for i in range(len(centers)):
        parts=[w[4] for l in headers for w in l['words'] if borders[i]<=((w[0]+w[2])/2)<borders[i+1]]
        header=' '.join(parts)
        metric,unit=classify_metric(header)
        header_operation='keygen' if re.search(r'key.?gen',header,re.I) else 'encaps' if re.search(r'encap',header,re.I) else 'decaps' if re.search(r'decap',header,re.I) else None
        if metric is None and header_operation:
            if re.search(r'\bcycles?\b',table['caption']['text'],re.I):metric,unit='cycles','cycle'
            else:metric,unit='operation_reported_value',None
        columns.append({'column':i+1,'header_raw':header,'metric':metric,'unit':unit,'x_range':[borders[i],borders[i+1]],'assignment_status':'geometric_header_assignment'})
        if operation_headers and metric in ['cycles','time','operation_reported_value']:
            columns[-1]['operation']=min(operation_headers,key=lambda pair:abs(pair[0]-centers[i]))[1]
    rows=[];facts=[];contexts=[]
    for index,line in enumerate(lines):
        if line['y']<first_data:continue
        if line['numeric_count']<minimum:
            if line['text'].strip():contexts.append(line['text'])
            continue
        row_id=f"{table['id']}-R{len(rows)+1:03d}"
        cells=[]
        for column in columns:
            a,b=column['x_range']
            ws=[w for w in line['words'] if a<=((w[0]+w[2])/2)<b]
            cell=' '.join(w[4] for w in ws)
            cells.append(cell)
            if not ws:continue
            # Retain every numeric token, including parameter and as-yet-unmapped columns.
            # A comma, scale suffix, or slash expression is kept verbatim.
            for token_index,word in enumerate(ws):
                if not is_number(word[4]):continue
                val,suffix=numeric_value(word[4])
                facts.append({'record_id':row_id,'column':column['column'],'token_index':token_index,'metric':column['metric'] or 'reported_column','unit':column['unit'],'operation':column.get('operation'),'value_raw':word[4],'cell_raw':cell,'value':val,'suffix_raw':suffix,'bbox':list(word[:4]),'header_raw':column['header_raw'],'metric_assignment_status':'header_alignment_requires_review' if column['metric'] else 'raw_column_only'})
            missing_or_symbolic=bool(re.search(r'\d|[∑Σ^×=]|log|O\(',cell)) or cell.strip().lower() in ['-','–','—','n/a','na','n','m','t','k','yes','no']
            if column['metric'] and not any(is_number(w[4]) for w in ws) and missing_or_symbolic:
                facts.append({'record_id':row_id,'column':column['column'],'token_index':None,'metric':column['metric'],'unit':column['unit'],'operation':column.get('operation'),'value_raw':cell,'cell_raw':cell,'value':None,'suffix_raw':None,'bbox':[min(w[0] for w in ws),min(w[1] for w in ws),max(w[2] for w in ws),max(w[3] for w in ws)],'header_raw':column['header_raw'],'metric_assignment_status':'symbolic_missing_or_unparsed_value'})
        refs=re.findall(r'\[([^\]]+)\]',line['text'])
        own=bool(re.search(r'\bours?\b|this\s+work|proposed|\bTW\b',line['text'],re.I))
        if not refs and not own:
            for context in reversed(contexts):
                found=re.findall(r'\[([^\]]+)\]',context)
                marked_own=bool(re.search(r'\bours?\b|this\s+work|proposed|\bTW\b',context,re.I))
                if found or marked_own:
                    refs=found;own=marked_own;break
        rows.append({'record_id':row_id,'raw_text':line['text'],'cells':cells,'context_rows_before':list(contexts),'reference_keys':refs,'result_origin':'own' if own else ('cited' if refs else 'unspecified'),'bbox':[min(w[0] for w in line['words']),min(w[1] for w in line['words']),max(w[2] for w in line['words']),max(w[3] for w in line['words'])]})
    return columns,rows,facts


def main():
    papers=load_json(OUT/'regions.json',[])
    catalog=load_json(ROOT/'manifest.json',[])+load_json(ROOT/'search/catalog.json',[])
    by_id={x['id']:x for x in catalog}
    all_papers=[];all_tables=[];all_rows=[];all_facts=[];all_refs=[];text_facts=[]
    for paper in papers:
        folder=OUT/'papers'/paper['id'];folder.mkdir(parents=True,exist_ok=True)
        doc=fitz.open(ROOT/paper['file'])
        refs=references(doc,catalog)
        for ref in refs.values():all_refs.append({'reporting_paper':paper['id'],**ref})
        tables=list(paper['tables'])
        for index,page in enumerate(doc):
            job=f"{paper['id']}-FULL-{index+1:03d}"
            full=ocr_words(job,[0,0,page.rect.width,page.rect.height],3)
            additions=fallback_regions(page,[t for t in tables if t['pdf_page']==index+1],full)
            for n,t in enumerate(additions,1):
                t.update({'id':f"{paper['id']}-P{index+1:03d}-F{n:02d}",'pdf_page':index+1})
                tables.append(t)
            # Preserve prose metrics and formulas as source statements, independently of table recovery.
            blocks=page.get_text('blocks')
            controls=sum(ord(c)<32 and c not in '\n\r\t' for c in page.get_text())
            if len(page.get_text().strip())<150 or controls>20:
                blocks=[]
                for line in group_lines(full):
                    ws=line['words']
                    blocks.append([min(w[0] for w in ws),min(w[1] for w in ws),max(w[2] for w in ws),max(w[3] for w in ws),line['text']])
            for block in blocks:
                text=block[4]
                if re.search(r'\d',text) and re.search(r'(?i)\b(?:LUT\w*|FF\w*|BRAM\w*|DSP\w*|MHz|GHz|Gbps|Mbps|throughput|latency|area|gates?|cycles?|power|energy|ADP|ATP|complexity|critical\s+path|XOR|AND|NAND)\b',text):
                    if re.search(r'Authorized licensed use',text):continue
                    text_facts.append({'paper_id':paper['id'],'pdf_page':index+1,'bbox':list(block[:4]),'text':text,'kind':'source_statement','status':'ocr_source_statement' if controls>20 or len(page.get_text().strip())<150 else 'verbatim_pdf_text'})
        paper_rows=[];paper_facts=[]
        for t in sorted(tables,key=lambda t:(t['pdf_page'],t['bbox'][1],t['bbox'][0])):
            page=doc[t['pdf_page']-1]
            original_bbox=list(t['bbox'])
            # Some publishers draw the first full-width rule below the headers.
            # Include the header band rather than treating that separator as the table top.
            t['bbox'][1]=max(20,t['bbox'][1]-40)
            table_rect=fitz.Rect(t['bbox'])
            words=[list(w[:4])+[w[4]] for w in page.get_text('words') if table_rect.contains(fitz.Point((w[0]+w[2])/2,(w[1]+w[3])/2))];method='pdf_text'
            if t.get('ocr_needed') or len(words)<4 or sum(ord(c)<32 for w in words for c in w[4])>10:
                words=ocr_words(t['id'],original_bbox,3);method='ocr'
            if not words:
                full=ocr_words(f"{paper['id']}-FULL-{t['pdf_page']:03d}",[0,0,page.rect.width,page.rect.height],3)
                rect=fitz.Rect(t['bbox']);words=[w for w in full if rect.contains(fitz.Rect(w[:4]))];method='ocr'
            columns,rows,facts=table_rows(words,t)
            crop=folder/(t['id']+'.png')
            page.get_pixmap(matrix=fitz.Matrix(3,3),clip=fitz.Rect(t['bbox'])).save(crop)
            for row in rows:
                row.update({'paper_id':paper['id'],'table_id':t['id'],'pdf_page':t['pdf_page'],'table_number_raw':t['caption']['number'],'source_method':method,'source_value_status':'verbatim_pdf_text' if method=='pdf_text' else 'ocr_requires_review','bibliography':[refs[k] for k in row['reference_keys'] if k in refs]})
            for fact in facts:
                fact.update({'paper_id':paper['id'],'table_id':t['id'],'pdf_page':t['pdf_page'],'source_method':method,'pdf_sha256':paper['sha256']})
            table={'table_id':t['id'],'paper_id':paper['id'],'pdf_page':t['pdf_page'],'caption_raw':t['caption']['text'],'table_number_raw':t['caption']['number'],'bbox':t['bbox'],'image':str(crop.relative_to(OUT)).replace('\\','/'),'columns':columns,'rows':rows,'source_method':method,'source_pdf':paper['file'],'source_sha256':paper['sha256'],'region_method':t.get('region_method','horizontal_rules'),'status':'raw_rows_transcribed; column_semantics_pending'}
            all_tables.append(table);all_rows.extend(rows);all_facts.extend(facts);paper_rows.extend(rows);paper_facts.extend(facts)
        info={'paper_id':paper['id'],'title':by_id.get(paper['id'],{}).get('title',paper['id']),'source_pdf':paper['file'],'source_sha256':paper['sha256'],'pdf_pages':len(doc),'tables':len([t for t in all_tables if t['paper_id']==paper['id']]),'rows':len(paper_rows),'metric_cells':len(paper_facts),'source_statements':sum(x['paper_id']==paper['id'] for x in text_facts),'scanned_pages':paper['scanned_pages'],'bibliography_count':len(refs),'record_status':'source_rows_available' if paper_rows else 'source_statements_available'}
        all_papers.append(info)
        (folder/'records.json').write_text(json.dumps({'paper':info,'tables':[t for t in all_tables if t['paper_id']==paper['id']],'measurements':paper_facts,'bibliography':refs,'source_statements':[x for x in text_facts if x['paper_id']==paper['id']]},ensure_ascii=False,indent=2),encoding='utf8')
        lines=[f"# {info['title']}\n\n[PDF](../../../{paper['file']}) · SHA-256 {paper['sha256']}\n\n共 {info['tables']} 个表格区域、{info['rows']} 行、{info['metric_cells']} 个指标单元格。表格列按坐标恢复，原文数字与 OCR 数字各自标记。\n\n"]
        for t in [v for v in all_tables if v['paper_id']==paper['id']]:
            lines.append(f"## {t['table_id']} · PDF 第 {t['pdf_page']} 页 · Table {t['table_number_raw']}\n\n{t['caption_raw']}\n\n[原表]({pathlib.Path(t['image']).name}) · 提取方式 {t['source_method']}\n\n")
            def safe(s):return s.replace('|',' / ').replace('\n',' ').replace('[','\\[').replace(']','\\]')
            if t['rows']:
                lines.append('| 行号 | '+' | '.join(safe(c['header_raw']) or f"列{c['column']}" for c in t['columns'])+' |\n')
                lines.append('| --- | '+' | '.join('---' for _ in t['columns'])+' |\n')
                for row in t['rows']:lines.append('| '+row['record_id']+' | '+' | '.join(safe(c) for c in row['cells'])+' |\n')
                lines.append('\n')
        statements=[x for x in text_facts if x['paper_id']==paper['id']]
        if statements:
            lines.append('## 正文指标与公式原文\n\n')
            for st in statements:lines.append(f"### PDF 第 {st['pdf_page']} 页\n\n"+st['text'].replace('\n',' ').replace('[','\\[').replace(']','\\]')+'\n\n')
        (folder/'README.md').write_text(''.join(lines),encoding='utf8')
        doc.close()
        print(paper['id'],info['tables'],info['rows'],info['metric_cells'],flush=True)
    for name,data in [('papers',all_papers),('tables',all_tables),('rows',all_rows),('measurements',all_facts),('bibliography',all_refs),('source-statements',text_facts)]:
        (OUT/(name+'.json')).write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding='utf8')
    db=sqlite3.connect(OUT/'metrics.sqlite')
    for name,data in [('papers',all_papers),('tables',all_tables),('rows',all_rows),('measurements',all_facts),('bibliography',all_refs),('source_statements',text_facts)]:
        db.execute('DROP TABLE IF EXISTS "'+name+'"')
        if not data:continue
        keys=list(data[0]);db.execute('CREATE TABLE "'+name+'" ('+','.join('"'+k+'" '+('REAL' if k=='value' else 'TEXT') for k in keys)+')')
        values=[tuple(json.dumps(x.get(k),ensure_ascii=False) if isinstance(x.get(k),(list,dict)) else x.get(k) for k in keys) for x in data]
        db.executemany('INSERT INTO "'+name+'" VALUES ('+','.join('?' for _ in keys)+')',values)
    db.execute('CREATE INDEX IF NOT EXISTS measurement_metric ON measurements(metric,paper_id)')
    db.commit();db.close()
    index=['# 全部论文指标逐篇索引\n\n表格原始行覆盖作者结果及引用结果，引用键关联每篇论文自己的参考文献。PDF 文本数值保留原字形和坐标，OCR 数值保留独立状态。表头自动配列的语义仍需对照原表，使用排名前必须核对单位和设计边界。\n\n| 论文 | 表格区域 | 数据行 | 指标单元格 | 正文指标段 |\n| --- | ---: | ---: | ---: | ---: |\n']
    for x in all_papers:index.append(f"| [{x['paper_id']}](papers/{x['paper_id']}/README.md) | {x['tables']} | {x['rows']} | {x['metric_cells']} | {x['source_statements']} |\n")
    (OUT/'ALL-PAPERS.md').write_text(''.join(index),encoding='utf8')
    print('TOTAL',len(all_papers),len(all_tables),len(all_rows),len(all_facts),flush=True)


if __name__=='__main__':
    main()
