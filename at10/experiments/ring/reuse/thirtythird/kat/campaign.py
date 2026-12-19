"""第三十三轮。在同一份 VCS 程序中交错运行三档 v5.1.0 KAT 与四类拒绝输入。"""
from concurrent.futures import ThreadPoolExecutor, as_completed
from hashlib import sha256
from pathlib import Path
import argparse
import json
import os
import re
import subprocess

from reference import ARCHIVE, WORK, HERE, SRC, PARAMS, RECEIPT, inputs, load, require, digest, fallback

TRIAL = WORK/'hardware'
LIST = SRC/'rtl/sources.f'
BENCH = SRC/'tb/tb_tri_kem.sv'
RTL = [SRC/p for p in LIST.read_text().splitlines()]
OPS = ('keygen','encaps','decaps','invalid_u','invalid_v','invalid_salt','invalid_padding')
SHARDS = 12
RESULT = HERE/'hardware.json'


def words(*fields):
    return [field[i:i+16][::-1].hex().zfill(32)
            for field in fields for i in range(0,len(field),16)]


def task(level, case, data, op):
    n,k = PARAMS[level]
    split = (n+7)//8
    dk,ek,key = case['sk'],case['pk'],case['ss']
    require(dk==data[:32] and len(data)==48+k, 'seed')
    if op==0:
        return words(dk), words(ek,dk)
    ct = case['ct']
    if op==1:
        return words(ek,data[32:-16],data[-16:]), words(ct[:split],ct[split:-16],ct[-16:],key)
    if op>2:
        ct,key = fallback(level,case,op-3)
    return words(dk,ct[:split],ct[split:-16],ct[-16:]), words(key)


def vector_set(shard, cases, streams):
    commands, meta = [], []
    # 轮换档位，同一分片内不在请求间复位。每档、每种操作一半样本带背压。
    lo,hi = shard*100//SHARDS,(shard+1)*100//SHARDS
    for i in range(lo,hi):
        for op in range(len(OPS)):
            for level in PARAMS:
                req,ans = task(level,cases[level][i],streams[level][i],op)
                stall = i%2
                commands.append(f'{level//2} {min(op,2)} {max(0,op-2)} {len(req)} {len(ans)} {stall}')
                commands.extend(req+ans)
                meta.append((level,i,op,len(req),len(ans),stall))
    return ('\n'.join([str(len(meta)),*commands,''])).encode(),meta


def snapshot():
    return {str(p.relative_to(SRC)):digest(p) for p in [LIST,*RTL,BENCH,RECEIPT]}


def compile_sim():
    vendor=Path(os.environ['VIVADO_HOME'])/'data/verilog/src'
    models=[vendor/'glbl.v',vendor/'unisims/LUT6_2.v']
    before=snapshot()
    cmd=['vcs','-full64','-timescale=1ns/1ps','-sverilog',*RTL,BENCH,*models,
         '-top','tb_tri_kem','-top','glbl','-o','simv']
    with (TRIAL/'compile.log').open('x') as out:
        subprocess.run(cmd,cwd=TRIAL,stdout=out,stderr=subprocess.STDOUT,check=True)
    require(snapshot()==before, 'source changed while compiling')
    meta=dict(sources=before,models={p.name:digest(p) for p in models},cmd=list(map(str,cmd)),
              executable=digest(TRIAL/'simv'),log=digest(TRIAL/'compile.log'))
    (TRIAL/'compile.json').write_text(json.dumps(meta,indent=2)+'\n')


def execute(shard, vectors):
    folder = TRIAL/f'part{shard:02d}'
    folder.mkdir()
    (folder/'vectors.txt').write_bytes(vectors)
    with (folder/'run.log').open('x') as out:
        subprocess.run([TRIAL/'simv'],cwd=folder,stdout=out,stderr=subprocess.STDOUT,check=True)
    print(f'VCS complete part{shard:02d}',flush=True)


def prepare():
    reference=json.loads(RECEIPT.read_bytes())
    cases={l:load(l) for l in PARAMS}
    streams={l:inputs(l,reference) for l in PARAMS}
    return [vector_set(i,cases,streams) for i in range(SHARDS)]


def run(jobs):
    require(not ARCHIVE,'execution requires working tree')
    TRIAL.mkdir()
    compile_sim()
    print('compiled',flush=True)
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        futures=[pool.submit(execute,i,v) for i,(v,meta) in enumerate(prepare())]
        for job in as_completed(futures):
            job.result()
    require(json.loads((TRIAL/'compile.json').read_bytes())['sources']==snapshot(),'source changed')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--jobs',type=int,default=SHARDS,choices=range(1,SHARDS+1))
    run(parser.parse_args().jobs)
