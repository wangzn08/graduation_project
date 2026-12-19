"""第 34 轮。针对冻结的 RTL 副本编译一次 VCS，按套件分片测试。"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import argparse
import json
import shutil
import subprocess

from common import (BENCH, ROOT, arguments, compile_cmd, digest, dump, identity,
                    models, plan, reference, require, split, vendor, verify_compile)


def stage(trial, source):
    initial=identity(source)
    if trial.exists():
        meta=verify_compile(trial,live=True)
        require(meta['snapshot']==initial, 'different RTL under an existing tag')
        return meta
    trial.mkdir(parents=True)
    target=trial/'snapshot'
    for name in initial['rtl']:
        (target/name).parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(source/name,target/name)
    if (source/'sources.sha').is_file():
        shutil.copyfile(source/'sources.sha',target/'sources.sha')
    (target/'tb').mkdir()
    shutil.copyfile(ROOT/BENCH,target/BENCH)
    require(identity(target)==initial==identity(source),'changed inputs during copy')
    cmd=compile_cmd(target,vendor())
    with (trial/'compile.log').open('x') as out:
        subprocess.run(cmd,cwd=trial,stdout=out,stderr=subprocess.STDOUT,check=True)
    report=dict(snapshot=initial,bench=digest(target/BENCH),log=digest(trial/'compile.log'),
                executable=digest(trial/'simv'),command=cmd,
                models={s:digest(vendor()/s) for s in models(target)})
    (trial/'compile.json').write_text(dump(report))
    return verify_compile(trial,live=True)


def execute(trial, folder, data):
    folder.mkdir()
    (folder/'vectors.txt').write_bytes(data)
    with (folder/'run.log').open('x') as out:
        subprocess.run([trial/'simv'],cwd=folder,stdout=out,stderr=subprocess.STDOUT,check=True)
    print('complete',folder.name,flush=True)


def run(args):
    from check import inspect_log, verify
    trial=args.trial
    source=args.snapshot.resolve()
    if args.rtl_sha256:
        require(identity(source)['rtl_sha256']==args.rtl_sha256, 'unexpected source snapshot')
    records,ref=reference(args.source33,args.data33)
    blocks=split(records,args.suite,args.parts)
    meta=stage(trial,source)
    print('snapshot',meta['snapshot']['rtl_sha256'],flush=True)
    folder=trial/args.suite
    schedule=plan(args.tag,args.suite,ref,trial,blocks)
    if folder.exists():
        require(args.resume,'existing suite, supply --resume for a verified continuation')
        require(json.loads((folder/'plan.json').read_text())==schedule, 'different run plan')
    else:
        folder.mkdir()
        (folder/'plan.json').write_text(dump(schedule))

    def run_part(item):
        i,(data,rows)=item
        path=folder/f'part{i:02d}'
        if path.exists():
            require((path/'vectors.txt').read_bytes()==data,'different vectors')
            prior=(path/'run.log').read_text()
            if '$finish at simulation time' in prior and 'TRI KEM PASS' in prior:
                inspect_log(path/'run.log',rows)
                print('checked',path.name,flush=True)
                return
            # 仅恢复调用者确认已停止的分片，旧日志完整保留。
            k=1
            while (folder/f'interrupted-{i:02d}-{k}').exists():
                k+=1
            path.rename(folder/f'interrupted-{i:02d}-{k}')
        execute(trial,path,data)
        inspect_log(path/'run.log',rows)

    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        list(pool.map(run_part,enumerate(blocks)))
    require(identity(source)==meta['snapshot'],'source changed after snapshot')
    verify(args,live=True,record=True)


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--snapshot',type=Path,required=True,help='含 rtl/sources.f 的快照根目录')
    cli.add_argument('--rtl-sha256',help='可选的完整 RTL 指纹')
    cli.add_argument('--parts',type=int,help='分片数，完整默认 12，快速默认至多 6')
    cli.add_argument('--jobs',type=int,help='同时运行的 VCS 进程上限')
    cli.add_argument('--resume',action='store_true',help='确认上次运行已结束，复验成功分片并重跑未完分片')
    args=arguments(cli)
    if args.jobs is None:
        args.jobs=6 if args.suite=='smoke' else 12
    require(args.jobs>0,'jobs')
    if args.parts is None:
        args.parts=min(args.jobs,6) if args.suite=='smoke' else 12
    run(args)
