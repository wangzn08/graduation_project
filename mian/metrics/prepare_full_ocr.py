import pathlib,json,fitz,re
r=pathlib.Path('mian');out=r/'metrics';jobs=[]
for x in json.loads((r/'fulltext-manifest.json').read_text(encoding='utf8')):
 d=fitz.open(r/x['file'])
 for i,p in enumerate(d):
  t=p.get_text()
  if not re.search(r'\b[Tt][Aa][Bb][Ll][Ee]\s*[IVX0-9]',t) and not (len(t.strip())<150 and x['id'] in ['R081','R085']):continue
  dest=out/'ocr-input'/x['id']/f'full-{i+1:03d}.png';dest.parent.mkdir(parents=True,exist_ok=True)
  if not dest.exists():p.get_pixmap(matrix=fitz.Matrix(3,3)).save(dest)
  jobs.append({'id':f"{x['id']}-FULL-{i+1:03d}",'paper_id':x['id'],'pdf_page':i+1,'bbox':list(p.rect),'scale':3,'image':str(dest.resolve()),'kind':'full_page'})
(out/'ocr-full-jobs.json').write_text(json.dumps(jobs,ensure_ascii=False,indent=2),encoding='utf8')
print(len(jobs),flush=True)
