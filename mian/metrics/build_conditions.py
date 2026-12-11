"""Preserve experimental conditions and timing claims at their original locations."""
import json
import pathlib
import re

import fitz

ROOT=pathlib.Path(__file__).resolve().parents[1]
OUT=ROOT/'metrics'
patterns={
 'timing_guarantee':r'constant[ -]?time|fixed[ -]?(?:clock|cycle|latenc)|data[ -]?(?:in)?dependent|early[ -]terminat',
 'measurement_boundary':r'SHAKE.*(?:includ|exclud|shared)|(?:includ|exclud|shared).*SHAKE|standalone|unified|post[ -]rout|post[ -]synth|after.*(?:synth|implement)',
 'area_and_memory_units':r'eSlices?|EqS|equivalent.*(?:LUT|slice)|BRAM.{0,60}(?:18|36|Kb|kb)|(?:18|36).{0,30}(?:BRAM|RAMB)|area.{0,50}(?:formula|comput|defin)',
 'platform_and_process':r'Artix|Kintex|Virtex|UltraScale|Spartan|Cyclone|Stratix|\b\d+(?:\.\d+)?[ -]?(?:nm|µm|um)\b',
 'algorithm_and_configuration':r'key compression|compressed key|specification|bit[ -]?width|datapath width|parallelism|NIST.*(?:level|categor)',
}
papers=json.loads((ROOT/'fulltext-manifest.json').read_text(encoding='utf8'))
output=[]
for paper in papers:
    evidence={key:[] for key in patterns}
    with fitz.open(ROOT/paper['file']) as doc:
        for page_index,page in enumerate(doc):
            for block in page.get_text('blocks'):
                text=' '.join(block[4].split())
                if len(text)<12 or 'Authorized licensed use' in text:continue
                for key,pattern in patterns.items():
                    if re.search(pattern,text,re.I):
                        evidence[key].append({'pdf_page':page_index+1,'bbox':list(block[:4]),'source_text':text})
    output.append({'paper_id':paper['id'],'source_pdf':paper['file'],'source_sha256':paper['sha256'],'evidence':evidence,'interpretation_status':'source statements preserved; scope and guarantees are not inferred from absence'})
(OUT/'conditions.json').write_text(json.dumps(output,ensure_ascii=False,indent=2),encoding='utf8')
print('condition records',len(output),'evidence blocks',sum(len(v) for x in output for v in x['evidence'].values()))
