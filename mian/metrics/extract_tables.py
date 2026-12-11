import pathlib,json,re,hashlib,fitz,concurrent.futures
root=pathlib.Path('mian');out=root/'metrics';papers=json.loads((root/'fulltext-manifest.json').read_text(encoding='utf8'))
def extract(item):
 folder=out/'evidence'/item['id'];folder.mkdir(parents=True,exist_ok=True)
 result={'paper_id':item['id'],'pdf':item['file'],'sha256':item['sha256'],'pages':[]}
 with fitz.open(root/item['file']) as d:
  for i,p in enumerate(d):
   t=p.get_text()
   if not re.search(r'\bTABLE\s+[IVX0-9]|\bTable\s+[IVX0-9]',t):continue
   name=f'page-{i+1:03d}';(folder/(name+'.txt')).write_text(t,encoding='utf8')
   img=folder/(name+'.png')
   if not img.exists():p.get_pixmap(matrix=fitz.Matrix(1.5,1.5)).save(img)
   tables=[]
   try:
    for n,table in enumerate(p.find_tables().tables,1):
     tables.append({'table_candidate':n,'bbox':list(table.bbox),'cells':table.extract(),'status':'unverified_extraction'})
   except Exception as e:result.setdefault('warnings',[]).append(str(e))
   result['pages'].append({'pdf_page':i+1,'image':str(img.relative_to(out)).replace('\\','/'),'text':str((folder/(name+'.txt')).relative_to(out)).replace('\\','/'),'captions':re.findall(r'(?:TABLE|Table)\s+[IVX0-9]+[^\n]*',t),'tables':tables})
 (folder/'index.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf8')
 return result
with concurrent.futures.ThreadPoolExecutor(4) as ex:
 results=list(ex.map(extract,papers))
(out/'source-tables.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf8')
lines=['# 原文表格证据索引\n\n每项保留 PDF 哈希、页序、整页图、原始文本及自动提取的单元格。自动提取保留 unverified_extraction 状态，引用数据前需目视核对表头、跨行表头、单位和脚注。\n\n']
for x in results:
 lines.append(f"## {x['paper_id']}\n\n[原文](../{x['pdf']})\n\n")
 for p in x['pages']:lines.append(f"- PDF 第 {p['pdf_page']} 页，{' / '.join(p['captions'])}。[图像]({p['image']}) · [文本]({p['text']})\n")
 lines.append('\n')
(out/'SOURCES.md').write_text(''.join(lines),encoding='utf8')
print('papers',len(results),'pages',sum(len(x['pages']) for x in results),'table candidates',sum(len(p['tables']) for x in results for p in x['pages']),flush=True)
