"""Find source table regions without altering any reported numeric values."""
import json
import pathlib
import re
import statistics

import fitz

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / 'metrics'
CAPTION = re.compile(r'^\s*(?:TABLE|Table|Tabel|TABEL|Tabla|TABLA|Tabela)\s*([IVXLC]+|\d+(?:[-.]\d+)*)(?:[.:\s]|$)')


def horizontal_rules(page):
    rules = []
    for drawing in page.get_drawings():
        for item in drawing['items']:
            if item[0] == 'l':
                a, b = item[1:3]
                if abs(a.y - b.y) < 1 and abs(a.x - b.x) > 80:
                    rules.append((min(a.x, b.x), a.y, max(a.x, b.x)))
            elif item[0] == 're':
                box = item[1]
                if box.width > 80 and box.height < 2:
                    rules.append((box.x0, box.y0, box.x1))
    groups = []
    for x0, y, x1 in sorted(rules):
        group = next((g for g in groups if abs(g['x0']-x0)<4 and abs(g['x1']-x1)<4), None)
        if group is None:
            group = {'x0': x0, 'x1': x1, 'ys': []}
            groups.append(group)
        if not any(abs(v-y)<1 for v in group['ys']):
            group['ys'].append(y)
    return groups


def captions(page):
    result = []
    for block in page.get_text('dict')['blocks']:
        if 'lines' not in block:
            continue
        for line in block['lines']:
            text = ''.join(s['text'] for s in line['spans']).strip()
            match = CAPTION.match(text)
            if match:
                # A sentence referring to a table has lowercase prose immediately after the number.
                suffix = text[match.end():].strip()
                if suffix and re.match(r'(?:shows|is|are|and|of|summar|present|we|compares|provides|lists|reports)\b', suffix):
                    continue
                result.append({'number': match[1], 'text': text, 'bbox': list(line['bbox'])})
    return result


def regions(page):
    caps = captions(page)
    found = []
    for group in horizontal_rules(page):
        if len(group['ys']) < 2 or group['x1']-group['x0'] < 130:
            continue
        ys = sorted(group['ys'])
        chunks = [[]]
        for y in ys:
            if chunks[-1] and (y-chunks[-1][-1] > 190 or any(chunks[-1][-1] < c['bbox'][1] < y-4 for c in caps)):
                chunks.append([])
            chunks[-1].append(y)
        for chunk in chunks:
            if len(chunk)<2 or chunk[-1]-chunk[0]<18:
                continue
            rect = fitz.Rect(group['x0']-2, chunk[0]-2, group['x1']+2, chunk[-1]+2)
            candidates = [c for c in caps if c['bbox'][0] < rect.x1 and c['bbox'][2] > rect.x0 and rect.y0-160 < c['bbox'][1] < rect.y1+100]
            if not candidates:
                continue
            cap = min(candidates, key=lambda c: min(abs(c['bbox'][3]-rect.y0),abs(c['bbox'][1]-rect.y1)))
            found.append({'bbox': list(rect), 'caption': cap, 'rules': chunk})
    # Remove contained fragments such as sub-header underlines.
    found = [a for a in found if not any(a is not b and fitz.Rect(b['bbox']).contains(fitz.Rect(a['bbox'])) and fitz.Rect(b['bbox']).get_area()>fitz.Rect(a['bbox']).get_area()*1.1 for b in found)]
    return sorted(found, key=lambda a:(a['bbox'][1],a['bbox'][0])), caps


def main():
    papers = json.loads((ROOT/'fulltext-manifest.json').read_text(encoding='utf8'))
    result = []
    jobs = []
    for item in papers:
        tables = []
        scanned = []
        doc = fitz.open(ROOT/item['file'])
        for index, page in enumerate(doc):
            found, caps = regions(page)
            text = page.get_text()
            if len(text.strip())<150:
                scanned.append(index+1)
                if item['id'] in ['R081','R085']:
                    folder = OUT/'ocr-input'/item['id']
                    folder.mkdir(parents=True,exist_ok=True)
                    target = folder/f'page-{index+1:03d}.png'
                    if not target.exists():page.get_pixmap(matrix=fitz.Matrix(2,2)).save(target)
                    jobs.append({'id':f"{item['id']}-P{index+1:03d}",'paper_id':item['id'],'pdf_page':index+1,'bbox':list(page.rect),'scale':2,'image':str(target),'kind':'scanned_page'})
            for n, region in enumerate(found,1):
                region.update({'id':f"{item['id']}-P{index+1:03d}-T{n:02d}",'pdf_page':index+1})
                rect = fitz.Rect(region['bbox'])
                words = page.get_text('words',clip=rect)
                numeric = [w for w in words if re.search(r'\d',w[4])]
                region['vector_words'] = [list(w[:4])+[w[4]] for w in words]
                region['numeric_word_count'] = len(numeric)
                folder = OUT/'tables'/item['id']
                folder.mkdir(parents=True,exist_ok=True)
                target = folder/(region['id']+'.png')
                if not target.exists():page.get_pixmap(matrix=fitz.Matrix(3,3),clip=rect).save(target)
                region['image'] = str(target.relative_to(OUT)).replace('\\','/')
                region['ocr_needed'] = len(numeric)<4
                if region['ocr_needed']:
                    jobs.append({'id':region['id'],'paper_id':item['id'],'pdf_page':index+1,'bbox':region['bbox'],'scale':3,'image':str(target),'kind':'table'})
                tables.append(region)
        result.append({**item,'tables':tables,'scanned_pages':scanned})
        doc.close()
    (OUT/'regions.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf8')
    (OUT/'ocr-jobs.json').write_text(json.dumps(jobs,ensure_ascii=False,indent=2),encoding='utf8')
    print('papers',len(result),'table regions',sum(len(x['tables']) for x in result),'OCR jobs',len(jobs),flush=True)


if __name__=='__main__':
    main()
