import requests,concurrent.futures,json,pathlib,time
queries=[
('HQC','HQC hardware'),('HQC','Hamming quasi cyclic hardware'),('HQC','HQC FPGA accelerator'),('RS','Reed Solomon decoder VLSI architecture'),('RS','Reed Solomon decoder FPGA implementation'),('RS','Reed Solomon encoder hardware'),('RS','Reed Solomon inversionless Berlekamp Massey'),('RS','Reed Solomon Gao decoder hardware'),('RS','Reed Solomon Chien search architecture'),('RM','Reed Muller decoder hardware'),('RM','Reed Muller fast Hadamard transform'),('RM','Hadamard transform FPGA architecture'),('HASH','Keccak FPGA architecture'),('HASH','SHAKE hardware implementation'),('HASH','SHA3 compact hardware'),('HASH','Keccak high throughput hardware'),('HASH','Keccak masking hardware'),('POLY','binary polynomial multiplier FPGA'),('POLY','Karatsuba polynomial multiplication hardware'),('POLY','sparse polynomial multiplier hardware'),('GF','Galois field multiplier Reed Solomon architecture'),('GF','GF 256 multiplier hardware'),('SAMPLER','constant weight sampling hardware'),('HQC','BIKE FPGA implementation')]
root=pathlib.Path('mian/search')
def fetch(item):
 cat,q=item;f=root/(cat+'-'+q.replace(' ','_')+'.json')
 if f.exists():return
 try:
  r=requests.get('https://api.crossref.org/works',params={'query.title':q,'rows':30,'select':'DOI,title,author,published,link,URL,abstract,type,container-title'},timeout=40);r.raise_for_status();f.write_text(json.dumps({'category':cat,'query':q,'items':r.json()['message']['items']},ensure_ascii=False,indent=2),encoding='utf-8');print(q,len(r.json()['message']['items']),flush=True)
 except Exception as e: print(q,str(e),flush=True)
with concurrent.futures.ThreadPoolExecutor(5) as ex:list(ex.map(fetch,queries))

