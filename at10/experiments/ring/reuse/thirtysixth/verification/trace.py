"""第 0 组 KeyGen、Encaps、有效 Decaps。核对每档七次乘法的实际输入与完成边沿。"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import argparse
import csv
import json
import subprocess
import sys

HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
sys.path.insert(0,str(ROOT.parent/'thirtyfourth/verification'))
from check import inspect_log
from common import BUILD, compile_cmd, digest, dump, require, reference, sha, vendor

def run(args):
    source=args.build/'verification'/args.tag
    work=source/'trace'
    records=reference(args.source33,args.data33)[0][:9]
    table=list(csv.DictReader((source/'smoke/measurements.csv').open()))
    blocks=[records[i::3] for i in range(3)]
    if args.run:
        work.mkdir()
        cmd=compile_cmd(source/'snapshot',vendor())
        cmd.insert(cmd.index('-top'),str(HERE/'trace.sv'))
        cmd+=['-top','trace_ring']
        cmd[cmd.index('-o')+1]=str(work/'simv')
        with (work/'compile.log').open('x') as log:
            subprocess.run(cmd,cwd=source,stdout=log,stderr=subprocess.STDOUT,check=True)
    def observe(i):
        entries=blocks[i]
        lev=1+2*i
        payload=b'3\n'+b''.join(row[1] for row in entries)
        target=work/f'level{lev}'
        log=work/f'level{lev}.log'
        if args.run:
            target.mkdir()
            (target/'vectors.txt').write_bytes(payload)
            with log.open('x') as f:
                subprocess.run([work/'simv'],cwd=target,stdout=f,stderr=subprocess.STDOUT,check=True)
        rows=inspect_log(log,entries)
        for j,r in enumerate(rows):
            expected=table[3*j+i]
            require(all(expected[k]==str(r[k]) for k in ('level','case','op','core','elapsed')),r)
        cols='level request pke reuse weight words last_input issues first_output last_output resident'.split()
        products=[dict(zip(cols,map(int,line.split()[1:]),strict=True))
                  for line in log.read_text().splitlines() if line.startswith('PRODUCT ')]
        timeline=[(0,0,0),(1,1,0),(1,1,1),(2,2,0),(2,0,0),(2,1,0),(2,1,1)]
        for r,(request,pke,reuse) in zip(products,timeline,strict=True):
            w=[76,114,150][i] if pke==1 else [67,101,132][i]
            resident = (request==2 and pke==1 and reuse==0)
            require(r['resident']==int(resident),'dense reuse outside re-encryption')
            words=0 if resident else [139,281,451][i]
            require((r['level'],r['request'],r['pke'],r['reuse'],r['weight'],r['words'])==
                    (lev,request,pke,reuse,w,words),r)
            require(r['issues']==[24,49,79][i]*((w+1)//2+2),'schedule')
            if resident:
                require(r['last_input']==0,'resident vector must not reload')
            require(words<=r['last_input']<r['first_output']<r['last_output'],r)
        return dict(log=digest(log),vectors=sha(payload),products=products)
    with ThreadPoolExecutor(max_workers=3) as pool:
        rows=list(pool.map(observe,range(3)))
    data=dict(bench=digest(HERE/'trace.sv'),compile=digest(work/'compile.log'),
              rtl=json.loads((source/'smoke/summary.json').read_text())['rtl_sha256'],levels=rows)
    out=work/'trace.json'
    if args.run:
        with out.open('x') as f:
            f.write(dump(data))
    require(json.loads(out.read_bytes())==data,'trace')
    for r in rows:
        print(r['products'][0]['level'],[p['last_output'] for p in r['products']])

if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('tag')
    cli.add_argument('--run',action='store_true')
    evidence=ROOT.parent.parent/'evidence'
    cli.add_argument('--build',type=Path,default=evidence if evidence.is_dir() else BUILD.parents[1]/'thirtysixth')
    cli.add_argument('--source33',type=Path,default=ROOT.parent/'thirtythird')
    cli.add_argument('--data33',type=Path)
    run(cli.parse_args())
