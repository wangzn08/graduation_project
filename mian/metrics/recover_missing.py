import json,pathlib,subprocess,concurrent.futures,shutil,fitz,hashlib
root=pathlib.Path('mian');catalog=json.loads((root/'search/catalog.json').read_text(encoding='utf8'))
urls={
'R003':'https://www.ijcee.org/papers/640-E020.pdf',
'R007':'https://ijettjournal.org/volume-21/number-6/IJETT-V21P289.pdf',
'R014':'https://ieeexplore.ieee.org/stampPDF/getPDF.jsp?tp=&arnumber=8706419',
'R025':'https://ieeexplore.ieee.org/stampPDF/getPDF.jsp?tp=&arnumber=10813440',
'R015':'https://www.scielo.cl/pdf/ingeniare/v27n1/0718-3305-ingeniare-27-01-00043.pdf',
'R039':'https://www.scitepress.org/PublishedPapers/2007/21261/21261.pdf',
'R064':'https://bsj-ojs.uobaghdad.edu.iq/index.php/BSJ/article/download/1047/978',
'R068':'https://www.ijcaonline.org/research/volume124/number3/agrawal-2015-ijca-904528.pdf',
'R146':'https://research.ijcaonline.org/volume68/number16/pxc3887263.pdf',
'R151':'https://past.date-conference.com/date19/files/proceedings/2014/pdffiles/08.4_3.pdf',
'R155':'https://karya.brin.go.id/id/eprint/10847/1/Jurnal%20TD_Patria_Pusteksat_2014.pdf'}
def fetch(item):
 id,url=item;x=next(v for v in catalog if v['id']==id);dest=(root/x['path']).resolve()
 if dest.exists():return {'id':id,'status':'exists'}
 ps=shutil.which('pwsh') or 'pwsh'
 quote=lambda s:"'"+str(s).replace("'","''")+"'"
 script="$ErrorActionPreference='Stop';$r=Invoke-WebRequest -Uri "+quote(url)+" -TimeoutSec 30 -UseBasicParsing;$b=$r.RawContentStream.ToArray();if($b.Length -gt 5 -and [Text.Encoding]::ASCII.GetString($b,0,4) -eq '%PDF'){[IO.File]::WriteAllBytes("+quote(dest)+",$b)}"
 try:
  result=subprocess.run([ps,'-NoProfile','-Command',script],capture_output=True,timeout=45)
  if dest.exists():
   with fitz.open(dest) as d:
    title=d[0].get_text()[:240];pages=len(d)
   print(id,pages,title[:80].replace('\n',' '),flush=True)
   return {'id':id,'status':'downloaded','source':url,'file':x['path'],'pages':pages,'sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'title_preview':title}
  return {'id':id,'status':'failed','error':result.stderr.decode(errors='replace')[-350:]}
 except Exception as e:return {'id':id,'status':'failed','error':str(e)}
with concurrent.futures.ThreadPoolExecutor(4) as pool:results=list(pool.map(fetch,urls.items()))
(root/'metrics/recovered-downloads.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf8')
