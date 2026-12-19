"""三档整机。对布线后功能网表执行 42 条端口命令，并与同向量 RTL 计拍逐条比对。"""
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from pathlib import Path
import argparse
import json
import os
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/'kat'))
from campaign import ARCHIVE, BENCH, TRIAL, WORK, digest, prepare, require

VARIANT = os.environ.get('HQC33_BUILD','physical')
require(VARIANT in ('physical','parallel'),'variant')
BUILD = WORK.parent/VARIANT
PARALLEL = VARIANT=='parallel'
RTL_RUNS = HERE.parent/'overlap/logs' if ARCHIVE else WORK.parent/'overlap/main'
def parallel_log(index):
    return RTL_RUNS/(f'run{index}.txt' if ARCHIVE else f'run{index}/run.log')
GATE = BUILD/'gate'
NET = BUILD/'physical.v'
PORTS = GATE/'tb_ports.sv'
RECEIPT = GATE/'receipt.json'
# 每个分组都含档位切换。各组独立复位，交错分配高档命令。
GROUPS = [list(range(i,i+7)) for i in range(0,42,7)]


def port_bench():
    text = BENCH.read_text()
    i = text.index('    always @(posedge clk)')
    j = text.index('    task automatic command')
    text = text[:i]+text[j:]
    text = text.replace('repeat(4)', "wait(glbl.GSR===1'b0); repeat(4)")
    text = text.replace('dut.sampler.phase==0 || ', '')
    text = text.replace('state %d job %d",n,dut.state,dut.job','",n')
    text = ''.join(s for s in text.splitlines(keepends=True) if 'dut.mismatch' not in s)
    require('dut.' not in text and 'glbl.GSR' in text, 'external signals only')
    return text.encode()


def vectors():
    data,meta = prepare()[0]
    lines = iter(data.splitlines()[1:])
    entries=[]
    for level,case,op,ni,no,stall in meta[:42]:
        entries.append([next(lines) for _ in range(1+ni+no)])
    return [b'\n'.join([str(len(group)).encode(),*(s for i in group for s in entries[i]),b''])
            for group in GROUPS]


def observations(log):
    text=log.read_text()
    require(not re.search(r'^(?:MISMATCH|Error|Fatal)|cannot open|Failed to open',text,re.M|re.I),log)
    out=[]
    for s in text.splitlines():
        if s.startswith('TIMING '):
            _,seq,load,output,core,_,_=s.split()
            require(int(seq)==len(out),log)
        elif s.startswith('PASS '):
            _,seq2,elapsed,inp,stall,_,_,_,got=s.split()
            require(seq==seq2 and int(seq)==len(out),log)
            out.append(list(map(int,(load,output,core,elapsed,inp,stall,got))))
    return out


def models():
    parts=sorted(set(re.findall(r'^  ([A-Z][A-Z0-9_]+) ',NET.read_text(),re.M)))
    vendor=Path(os.environ['VIVADO_HOME'])/'data/verilog/src'
    files=[vendor/'glbl.v']+[vendor/f'unisims/{p}.v' for p in parts]
    require('FDRE' in parts and all(p.is_file() for p in files),parts)
    return files


def execute():
    require(not ARCHIVE and 'ROUTE_COMPLETE' in (BUILD/'route.log').read_text().splitlines(),'route')
    GATE.mkdir()
    PORTS.write_bytes(port_bench())
    files=models()
    before=digest(NET)
    cmds=dict(unisim=['vlogan','-full64','+v2k','-timescale=1ns/1ps',*files,NET],
              bench=['vlogan','-full64','-sverilog','-timescale=1ns/1ps',PORTS],
              compile=['vcs','-full64','-timescale=1ns/1ps','tb_tri_kem','glbl','-o','simv'])
    def run(name,cmd,folder):
        with (GATE/(name+'.log')).open('x') as log:
            subprocess.run(cmd,cwd=folder,stdout=log,stderr=subprocess.STDOUT,check=True)
        print('complete',name,flush=True)
    for name,cmd in cmds.items():
        run(name,cmd,GATE)
    with ThreadPoolExecutor(max_workers=len(GROUPS)) as pool:
        jobs=[]
        for i,payload in enumerate(vectors()):
            name=f'group{i}'
            folder=GATE/name
            folder.mkdir()
            (folder/'vectors.txt').write_bytes(payload)
            cmds[name]=[GATE/'simv']
            jobs.append(pool.submit(run,name,cmds[name],folder))
        for job in jobs:
            job.result()
    require(before==digest(NET),'netlist changed')
    meta=dict(models={p.name:digest(p) for p in files},netlist=before,
              commands={k:list(map(str,v)) for k,v in cmds.items()},simv=digest(GATE/'simv'))
    (GATE/'commands.json').write_text(json.dumps(meta,indent=2)+'\n')


def verify():
    require(PORTS.read_bytes()==port_bench(),'port bench')
    cmds=json.loads((GATE/'commands.json').read_bytes())
    require(Path(cmds['commands']['unisim'][-1]).name=='physical.v' and
            Path(cmds['commands']['bench'][-1]).name==PORTS.name and
            cmds['commands']['compile'][-4:]==['tb_tri_kem','glbl','-o','simv'],'compilation')
    if not ARCHIVE:
        require(cmds['netlist']==digest(NET) and cmds['simv']==digest(GATE/'simv') and
                cmds['models']=={p.name:digest(p) for p in models()},'vendor inputs')
    rtl=observations(parallel_log(0) if PARALLEL else TRIAL/'part00/run.log')
    hashes={}
    for i,(group,data) in enumerate(zip(GROUPS,vectors(),strict=True)):
        name=f'group{i}'
        log=GATE/(name+'.log')
        text=log.read_text()
        require(Path(cmds['commands'][name][0]).name=='simv' and
                text.splitlines().count(f'TRI KEM PASS commands={len(group)} invalid_commands=2 reset=1')==1
                and '$finish at simulation time' in text,log)
        require(observations(log)==[rtl[index] for index in group],(log,'timing vs RTL'))
        if not ARCHIVE:
            require(data==(GATE/name/'vectors.txt').read_bytes(),'gate inputs')
        hashes[name]=sha256(data).hexdigest()
    return dict(sdf=False,commands=sum(map(len,GROUPS)),resets=len(GROUPS),
                netlist=cmds['netlist'],vectors=hashes,
                sha256={p.name:digest(p) for p in [PORTS,GATE/'commands.json',*sorted(GATE.glob('*.log'))]})


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--run',action='store_true')
    args=parser.parse_args()
    if args.run:
        execute()
        with RECEIPT.open('x') as out:
            out.write(json.dumps(verify(),indent=2)+'\n')
    require(verify()==json.loads(RECEIPT.read_bytes()),'gate receipt')
    print('PASS functional netlist vs RTL, 42 commands, 6 interrupts, no SDF')
