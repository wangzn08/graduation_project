import pathlib,json,fitz
r=pathlib.Path('mian');out=r/'metrics'
papers=json.loads((out/'papers.json').read_text(encoding='utf8'));index={x['id']:x for x in json.loads((r/'fulltext-manifest.json').read_text(encoding='utf8'))}
jobs=[]
for paper in papers:
 if paper['tables']>0:continue
 x=index[paper['paper_id']]
 d=fitz.open(r/x['file'])
 for i,p in enumerate(d):
  dest=out/'ocr-input'/x['id']/f'full-{i+1:03d}.png';dest.parent.mkdir(parents=True,exist_ok=True)
  if not dest.exists():p.get_pixmap(matrix=fitz.Matrix(3,3)).save(dest)
  jobs.append({'id':f"{x['id']}-FULL-{i+1:03d}",'paper_id':x['id'],'pdf_page':i+1,'bbox':list(p.rect),'scale':3,'image':str(dest.resolve()),'kind':'full_page'})
(out/'ocr-remaining-jobs.json').write_text(json.dumps(jobs,ensure_ascii=False,indent=2),encoding='utf8')
print(len(jobs))
