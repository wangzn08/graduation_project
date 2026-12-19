"""第 34 轮。离线重建向量化副本与局部证明输入，核对原始日志和全部整机统计。"""
from argparse import ArgumentParser
from copy import copy
from pathlib import Path
import csv
import json
import re
import shutil
import subprocess

from vector import render
from common import arguments, digest, dump, require, sha, vendor
from launch import compare, select
from extract import HERE, PROOFS, inputs
from check import verify

LOGS=tuple(p+'.log' for p in PROOFS)+('compile.log','run.log')
MODELS=('glbl.v','unisims/LUT6_2.v','unisims/LUT6.v','unisims/CARRY4.v')


def primitive_cmd(library):
    return ['vcs','-full64','-timescale=1ns/1ps','-sverilog',
            'original_carry.sv','vector_carry.sv','tb_cells.sv',
            *[str(library/s) for s in MODELS],'-top','tb_cells','-top','glbl','-o','simv']


def execute(folder,tool):
    def run(cmd,log):
        print('run',cmd[0],log,flush=True)
        with (folder/log).open('x') as out:
            subprocess.run(cmd,cwd=folder,stdout=out,stderr=subprocess.STDOUT,check=True)
    run(primitive_cmd(vendor()),'compile.log')
    run(['./simv'],'run.log')
    for name in PROOFS:
        run([tool,'-Q',name+'.ys'],name+'.log')


def validate_logs(folder,files,library):
    for name in PROOFS:
        text=(folder/(name+'.log')).read_text()
        steps={'hash':1,'coarse':4,'fine':3}[name]
        require(text.count('SAT proof finished - no model found: SUCCESS!')==1 and
                text.count('Final constraint equation: { } = { }')==steps and
                text.count("Import proof-constraint: \\bad = 1'0")==1 and
                f"Executing script file `{name}.ys'" in text and
                f'compare_{name}' in text and 'End of script.' in text and
                'ERROR:' not in text and 'FAIL!' not in text, (name,'SAT'))
        if steps>1:
            require('No constraints for initial state found.' in text,(name,'initial state'))
        for filename in files[name+'.ys'].splitlines()[0].split()[2:]:
            require(filename in files and f'frontend: {filename}' in text,(name,filename))
    log=(folder/'compile.log').read_text()
    require('CPU time:' in log and 'Error' not in log and 'Fatal' not in log,'VCS validation compile')
    for name in primitive_cmd(library)[4:-6]:
        require(f"Parsing design file '{name}'" in log,('VCS input',name))
    text=(folder/'run.log').read_text()
    witness=re.search(r'\$display\("(PASS CARRY4 [^"]+)"\)',files['tb_cells.sv']).group(1)
    require(text.splitlines().count(witness)==1 and text.count('$finish at simulation time')==1
            and not re.search(r'^(?:Error|Fatal|Warning)',text,re.M|re.I),'UNISIM truth tables')
    return {name:digest(folder/name) for name in LOGS}


def proof(args,meta):
    folder=args.trial/'fast/proof'
    files=inputs(args.trial)
    commands=meta['command']
    lib=Path(next(v for v in commands if v.endswith('/glbl.v'))).parent
    signature=dict(inputs={k:sha(v.encode()) for k,v in files.items()},
                   models={name:meta['models'][name] for name in MODELS},
                   compile=primitive_cmd(lib))
    if args.reuse or args.prove:
        require(not folder.exists(), 'proof already present')
        if args.reuse:
            require(re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9._-]*',args.reuse),'source tag')
            base=args.trial.parent/args.reuse
            prior=base/'fast'
            old=json.loads((prior/'receipt.json').read_text())['proof']
            require(files==inputs(base) and signature==old['signature'],'changed proof inputs')
            require(validate_logs(prior/'proof',files,lib)==old['logs'],'damaged previous proofs')
        folder.mkdir()
        for name,text in files.items():
            (folder/name).write_text(text)
        if args.prove:
            execute(folder,args.yosys)
        else:
            for log in LOGS:
                shutil.copyfile(prior/'proof'/log,folder/log)
    if args.record or args.live:
        for name,text in files.items():
            require((folder/name).read_bytes()==text.encode(),(name,'changed proof input'))
    return dict(signature=signature,logs=validate_logs(folder,files,lib))


def measurements(path):
    with path.open() as f:
        return [{k:v for k,v in row.items() if k not in ('part','seq')} for row in csv.DictReader(f)]


def audit(args):
    original=copy(args)
    original.suite='smoke'
    smoke=verify(original,live=args.live)
    fast=args.trial/'fast'
    for name,text in render(args.trial/'snapshot').items():
        require((fast/'snapshot'/name).read_bytes()==text.encode(),('transformed snapshot',name))
    repeat=verify(select(args,'smoke'),live=args.live)
    require(smoke['shards']==repeat['shards'],'mismatched smoke shards')
    compare(smoke,fast)
    full=verify(select(args,'full'),live=args.live)
    require(measurements(args.trial/'smoke/measurements.csv')==
            measurements(fast/'full/measurements.csv')[:smoke['total']], 'smoke and full prefix mismatch')
    require(all(v['matched_decaps']==100 for v in full['levels'].values()),'decaps timing')
    meta=json.loads((args.trial/'compile.json').read_text())
    other=json.loads((fast/'compile.json').read_text())
    for name,value in other['models'].items():
        require(meta['models'].get(name)==value,(name,'testbench model'))
    verification=proof(args,meta)
    scripts=('audit.py','launch.py','vector.py','extract.py','cells_test.sv')
    summary=dict(tag=args.tag,rtl=smoke['rtl_sha256'],simulation_copy=full['rtl_sha256'],
                 scripts={name:digest(HERE/name) for name in scripts},
                 suites={s:digest(args.trial/s/'summary.json') for s in ('smoke','fast/smoke','fast/full')},
                 proof=verification)
    receipt=fast/'receipt.json'
    if args.record:
        with receipt.open('x') as out:
            out.write(dump(summary))
    require(receipt.read_bytes()==dump(summary).encode(),'aggregate receipt')
    print('PASS',args.tag,'three SAT proofs, CARRY4 and LUT tables, 42 matching RTL commands, 2100 fast commands')


if __name__=='__main__':
    cli=ArgumentParser(description=__doc__)
    cli.add_argument('--live',action='store_true',help='检查本地可执行文件、库、向量和证明输入')
    cli.add_argument('--yosys',default='yosys',help='与 --prove 同用，可传 yowasp-yosys 绝对路径')
    group=cli.add_mutually_exclusive_group()
    group.add_argument('--prove',action='store_true',help='运行 VCS 原语校验和三项 Yosys 证明，生成回执')
    group.add_argument('--reuse',help='按输入全文及摘要复用给定 TAG 的局部证明，生成回执')
    group.add_argument('--record',action='store_true',help='核对已手动运行的同名局部证明并写首次回执')
    args=arguments(cli)
    args.record=bool(args.record or args.prove or args.reuse)
    args.live=args.live or args.record
    audit(args)
