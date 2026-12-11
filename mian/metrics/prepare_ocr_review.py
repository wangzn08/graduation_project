"""Render every OCR numeric observation next to its proposed transcription."""
import hashlib
import json
import math
import pathlib

import fitz
from PIL import Image,ImageDraw,ImageFont

ROOT=pathlib.Path(__file__).resolve().parents[1]
OUT=ROOT/'metrics';folder=OUT/'ocr-review';folder.mkdir(exist_ok=True)
papers={x['paper_id']:x for x in json.loads((OUT/'papers.json').read_text(encoding='utf8'))}
facts=json.loads((OUT/'measurements.json').read_text(encoding='utf8'))
chosen=[];seen=set()
for fact in facts:
    if fact['source_method']=='pdf_text':continue
    key=(fact['paper_id'],fact['pdf_page'],tuple(round(x,1) for x in fact['bbox']),fact['value_raw'])
    if key in seen:continue
    seen.add(key);chosen.append(fact)
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',16)
small=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',13)
docs={};index=[]
for start in range(0,len(chosen),100):
    batch=chosen[start:start+100]
    canvas=Image.new('RGB',(2000,2400),'white');draw=ImageDraw.Draw(canvas)
    for offset,fact in enumerate(batch):
        column=offset%5;row=offset//5;x=column*400;y=row*120
        paper=fact['paper_id']
        if paper not in docs:docs[paper]=fitz.open(ROOT/papers[paper]['source_pdf'])
        page=docs[paper][fact['pdf_page']-1]
        bbox=fitz.Rect(fact['bbox']);bbox.x0-=1;bbox.y0-=1;bbox.x1+=1;bbox.y1+=1
        pix=page.get_pixmap(matrix=fitz.Matrix(4,4),clip=bbox)
        image=Image.frombytes('RGB',[pix.width,pix.height],pix.samples)
        image.thumbnail((380,67))
        canvas.paste(image,(x+5,y+23))
        number=start+offset+1
        draw.text((x+5,y+2),f"{number} {paper} P{fact['pdf_page']}",fill='black',font=small)
        draw.text((x+5,y+92),fact['value_raw'][:36],fill='#174f8a',font=font)
        draw.line((x,y+119,x+399,y+119),fill='#bbb')
        index.append({'review_number':number,'sheet':f'sheet-{start//100+1:02d}.png','record_id':fact['record_id'],'column':fact['column'],'paper_id':paper,'pdf_page':fact['pdf_page'],'bbox':fact['bbox'],'value_raw':fact['value_raw'],'metric':fact['metric']})
    target=folder/f'sheet-{start//100+1:02d}.png';canvas.save(target)
for doc in docs.values():doc.close()
(folder/'index.json').write_text(json.dumps(index,ensure_ascii=False,indent=2),encoding='utf8')
print('OCR review observations',len(index),'sheets',math.ceil(len(index)/100))
