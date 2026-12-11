import pathlib,json,re,html,collections
root=pathlib.Path('mian'); selected={};excluded=[]
def clean(s):return html.unescape(re.sub('<[^>]+>',' ',s))
for f in (root/'search').glob('*.json'):
 d=json.loads(f.read_text(encoding='utf-8'));cat=d['category']
 for x in d['items']:
  title=clean(x.get('title',[''])[0]);t=title.lower();doi=x['DOI'].lower()
  cat2=None
  if re.search(r'hqc|hamming quasi|hamming quasicyclic',t):cat2='HQC'
  elif ('reed' in t and 'solomon' in t) and re.search(r'architect|hardware|vlsi|fpga|systolic|berlekamp|chien|inversionless|euclid|time.domain|decoder|encoder',t) and not re.search(r'blind|recogn|quantum|hull|galois ring|review',t):cat2='RS'
  elif re.search(r'reed.?muller|hadamard',t) and re.search(r'decod|hardware|vlsi|fpga|architect|pipeline|transform',t) and not re.search(r'quantum|spectro|optics|image coding|expansion|fixed polarity|reed.muller.fourier|fixed points|m.bi|dimension|eigen|aida',t):cat2='RM'
  elif re.search(r'keccak|sha.?3|shake(?:128|256)',t) and re.search(r'hardware|fpga|architect|implement|pipeline|compact|coprocess|fault',t) and not re.search(r'fault analysis|cellular|aes|aead',t):cat2='HASH'
  elif re.search(r'binary polynomial|binary field|karatsuba|finite.field|galois.field|gf\(',t) and re.search(r'hardware|fpga|multiplier|architect|vlsi|arithmetic',t) and not re.search(r'photonic|ternary|rns|decimal|montgomery|integer|cortex|saber|ntru|kyber|signature',t):cat2='POLY_GF'
  if not cat2:
   excluded.append({'title':title,'doi':doi,'reason':'题名相关性筛查未纳入，原始检索结果保留'});continue
  if x.get('type') not in ['journal-article','proceedings-article','book-chapter','posted-content']:continue
  year=x.get('published',{}).get('date-parts',[[0]])[0][0]
  if year>2026:continue
  if doi in selected:continue
  selected[doi]={'doi':doi,'title':title,'year':year,'category':cat2,'authors':'; '.join(' '.join([a.get('given',''),a.get('family','')]).strip() for a in x.get('author',[])),'venue':'; '.join(x.get('container-title',[])),'abstract':clean(x.get('abstract','')),'links':x.get('link',[]),'query':d['query']}
records=sorted(selected.values(),key=lambda x:(x['category'],x['year'],x['doi']))
for n,x in enumerate(records,1):
 x['id']=f'R{n:03d}'
 x['path']=f"references/{x['category']}/{x['id']}-{x['year']}.pdf"
 link=next((i['URL'] for i in x['links'] if 'pdf' in i['URL'].lower()),None)
 if link:
  m=re.search(r'arnumber=(\d+)',link)
  if m:link='https://ieeexplore.ieee.org/stampPDF/getPDF.jsp?tp=&arnumber='+m[1]
  elif link.startswith('http://'):link='https://'+link[7:]
 x['pdf_url']=link
(root/'search/screened.json').write_text(json.dumps(records,ensure_ascii=False,indent=2),encoding='utf8')
(root/'search/excluded.json').write_text(json.dumps(excluded,ensure_ascii=False,indent=2),encoding='utf8')
print(len(records),collections.Counter(x['category'] for x in records))
