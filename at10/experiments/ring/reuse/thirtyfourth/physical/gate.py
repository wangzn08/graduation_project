"""复核同一布线网表的功能、握手和完整时延。仅使用公开端口，不反标 SDF。"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import json
import os
import re
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'verification'))
from common import BUILD, digest, dump, reference, require, split, sha, vendor
from check import inspect_log

def execute(work, group, tb, vectors, jobs):
    group.mkdir()
    net = work/'physical.v'
    before = digest(net)
    require('ROUTE_COMPLETE' in (work/'route.log').read_text().splitlines(),'route')
    parts = sorted(set(re.findall(r'^  ([A-Z][A-Z0-9_]+) ',net.read_text(),re.M)))
    files = [vendor()/'glbl.v'] + [vendor()/f'unisims/{p}.v' for p in parts]
    require('FDRE' in parts and all(f.is_file() for f in files),parts)
    (group/tb.name).write_bytes(tb.read_bytes())
    cmds = dict(unisim=['vlogan','-full64','+v2k','-timescale=1ns/1ps',*files,net],
                bench=['vlogan','-full64','-sverilog','-timescale=1ns/1ps','+define+TRI_PORTS',tb.name],
                compile=['vcs','-full64','-timescale=1ns/1ps',tb.stem,'glbl','-o','simv'])
    def run(name,cmd,folder):
        with (group/(name+'.log')).open('x') as log:
            subprocess.run(cmd,cwd=folder,stdout=log,stderr=subprocess.STDOUT,check=True)
        print('complete',name,flush=True)
    for name,cmd in cmds.items():
        run(name,cmd,group)
    def simulate(item):
        i,(data,_)=item
        name=f'part{i:02d}'
        folder=group/name
        folder.mkdir()
        (folder/('input.txt' if tb.stem=='tb_six' else 'vectors.txt')).write_bytes(data)
        run(name,[group/'simv'],folder)
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        list(pool.map(simulate,enumerate(vectors)))
    require(digest(net)==before,'netlist changed')
    info=dict(commands={k:list(map(str,v)) for k,v in cmds.items()},netlist=before,
              models={p.name:digest(p) for p in files},simv=digest(group/'simv'))
    (group/'commands.json').write_text(dump(info))

def verify(args):
    work=args.build/'physical'/args.tag
    group=work/'gate'
    ring=(work/'top').read_text().strip()=='hqc_six_product'
    if ring:
        tb=ROOT/'ring/tb_six.sv'
        sys.path.insert(0,str(ROOT/'ring'))
        from test import generate
        with TemporaryDirectory() as tmp:
            path=Path(tmp)/'input.txt'
            generate(path,1)
            vectors=[(path.read_bytes(),None)]
    else:
        tb=ROOT/'tb/tb_tri_kem.sv'
        smoke=args.build/'verification'/args.tag/'smoke'
        vectors=split(reference(args.source33,args.data33)[0],'smoke',
                      len(json.loads((smoke/'plan.json').read_bytes())['shards']))
    if args.run:
        execute(work,group,tb,vectors,args.jobs)
    require(tb.read_bytes()==(group/tb.name).read_bytes(),'port bench')
    info=json.loads((group/'commands.json').read_bytes())
    require(info['commands']['compile'][-4:]==[tb.stem,'glbl','-o','simv'] and
            info['commands']['unisim'][-1].endswith('/physical.v') and
            info['commands']['bench'][-2:]==['+define+TRI_PORTS',tb.name],'gate commands')
    if (work/'physical.v').exists():
        require(info['netlist']==digest(work/'physical.v'),'netlist')
    if (group/'simv').exists():
        require(info['simv']==digest(group/'simv'),'simv')
    for i,(data,part) in enumerate(vectors):
        name=f'part{i:02d}'
        log=group/(name+'.log')
        if ring:
            rtl=(args.build/'ring'/('a' if args.tag=='ring' else 'b')/'sim.log').read_text()
            text=log.read_text()
            require(re.findall(r'^RING .*',text,re.M)==re.findall(r'^RING .*',rtl,re.M)[:3]
                    and 'PASS 3' in text.splitlines() and '$finish at simulation time' in text,'ring')
        else:
            rtl=inspect_log(smoke/name/'run.log',part)
            gate=inspect_log(log,part,ports=True)
            for a,b in zip(rtl,gate,strict=True):
                require(all(a[k]==b[k] for k in ('last_load','first_output','core','elapsed',
                       'input_stalls','output_stalls')),('gate timing',name,a,b))
    receipt=dict(sdf=False,commands=3 if ring else 42,netlist=info['netlist'],bench=digest(tb),
                 logs={p.name:digest(p) for p in [group/'commands.json',*sorted(group.glob('*.log'))]},
                 vectors=[sha(d) for d,_ in vectors])
    path=group/'receipt.json'
    if args.run:
        with path.open('x') as f:
            f.write(dump(receipt))
    require(json.loads(path.read_bytes())==receipt,'gate receipt')
    return receipt

if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('tag')
    cli.add_argument('--run',action='store_true')
    cli.add_argument('--jobs',type=int,default=10)
    cli.add_argument('--build',type=Path,default=BUILD.parent)
    cli.add_argument('--source33',type=Path,default=ROOT.parent/'thirtythird')
    cli.add_argument('--data33',type=Path)
    ans=verify(cli.parse_args())
    print('PASS functional netlist vs RTL',ans['commands'],'commands, no SDF')
