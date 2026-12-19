"""第 36 轮。受控中止解封装，用不同档位的 KAT 复验下一条命令。"""
from argparse import ArgumentParser
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
R34 = ROOT.parent/'thirtyfourth'
sys.path[:0] = [str(R34/'verification'), str(R34/'verification/accel')]
from check import inspect_log
from common import BENCH, BUILD, LEVELS, compile_cmd, digest, dump, identity, models, reference, require, sha, vendor
from vector import render, replace

STAGES = ('early_y', 'rs_rebuild', 's_wait', 's_submit', 'resident', 'fo_compare', 'reject_stall')


class Source:
    """同一读取接口适配冻结设计和 verification 快照，两者都从第 34 轮载入原始测试台。"""
    def __init__(self, path):
        self.path = path

    def __truediv__(self, name):
        return (R34 if name == BENCH else self.path)/name


def generate(src):
    files = render(Source(src))
    text = files[BENCH]
    hook = (HERE/'reset.svh').read_text()
    text = replace(text, '    initial begin', hook+'\n    initial begin\n'
                   '        reset_file=$fopen("abort.txt","r");\n'
                   '        if(!reset_file) $fatal(1,"reset vectors");')
    text = replace(text, '            $display("VECTOR ', '            if(!$test$plusargs("baseline")) interrupt_decaps(n);\n'
                   '            $display("VECTOR ')
    files[BENCH] = replace(text, '        $finish;', '        if($fscanf(reset_file,"%d",j)==1)'
                           ' $fatal(1,"trailing reset vector");\n        $finish;')
    return files


def plan(records, i):
    # 先中断第 0 组解封，恢复命令遍历第 1 组七种操作和拒绝输入。
    aborts, rows = [], []
    for n in range(len(STAGES)):
        old = records[(3 if n>=5 else 2)*3+i]
        (level, case, op, ni, _, _), raw, _ = old
        require((level,case,op)==(LEVELS[i],0,2+int(n>=5)), 'abort case')
        words = raw.splitlines(keepends=True)[1:ni+1]
        aborts.append(f'{i} {op-2} {ni}\n'.encode()+b''.join(words))
        rows.append(records[21+n*3+(i+1+n%2)%3])
    return b''.join(aborts), f'{len(rows)}\n'.encode()+b''.join(r[1] for r in rows), rows


def execute(args, src, work, files, triplets):
    work.mkdir(parents=True)
    with TemporaryDirectory(dir=work, prefix='.compile-') as name:
        folder = Path(name)
        for path, text in files.items():
            f = folder/'snapshot'/path
            f.parent.mkdir(exist_ok=True, parents=True)
            f.write_text(text)
        cmd = compile_cmd(src, vendor())
        with (work/'compile.log').open('x') as out:
            subprocess.run(cmd, cwd=folder, stdout=out, stderr=subprocess.STDOUT, check=True)
        meta = dict(command=cmd, models={p:digest(vendor()/p) for p in models(src)},
                    simv=digest(folder/'simv'), library=str(vendor()))
        (work/'compile.json').write_text(dump(meta))

        def simulate(i):
            label = f'level{LEVELS[i]}'
            trial = folder/label
            trial.mkdir()
            abort, live, _ = triplets[i]
            (trial/'vectors.txt').write_bytes(live)
            for name, stimulus, options in ((label, abort, []), ('baseline'+str(LEVELS[i]), b'', ['+baseline'])):
                (trial/'abort.txt').write_bytes(stimulus)
                with (work/(name+'.log')).open('x') as out:
                    subprocess.run([folder/'simv', *options], cwd=trial, stdout=out,
                                   stderr=subprocess.STDOUT, check=True)
                print('finished', name, flush=True)
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            list(pool.map(simulate, range(3)))


def inspect(path, i, triplet):
    abort, live, rows = triplet
    verified = inspect_log(path, rows)
    baseline = path.with_name(f'baseline{LEVELS[i]}.log')
    require(not re.search(r'^RESET ', baseline.read_text(), re.M), 'baseline was interrupted')
    require(verified==inspect_log(baseline, rows), 'post-reset command timing or counters changed')
    lines = path.read_text().splitlines()
    marks = [line.split() for line in lines if line.startswith(('RESET ','VECTOR ','TIMING ','PASS '))]
    require([row[0] for row in marks]==['RESET','VECTOR','TIMING','PASS']*len(STAGES), path)
    report = []
    for n, (stage, event, row) in enumerate(zip(STAGES, marks[::4], verified, strict=True)):
        index, mode, variant, words, y, t, hold, rs, sampler, written = map(int,event[1:])
        require((index,mode,variant,words,hold)==(n,i,int(n>=5),(280,564,904)[i],1+n%3), stage)
        require(words<y<t<=160000 and row['level']!=LEVELS[i] and row['case']==1, stage)
        require((n!=0 or sampler>0 and t==y+3) and (n!=1 or rs==7) and (written>0)==(n==3), stage)
        report.append(dict(stage=stage,y_ready=y,abort_edge=t,low_edges=hold,
                           next_level=row['level'],op=row['op'],elapsed=row['elapsed']))
    require(len({r['y_ready'] for r in report})==1 and
            [r['abort_edge'] for r in report]==sorted({r['abort_edge'] for r in report}), 'event order')
    return dict(level=LEVELS[i],abort=sha(abort),vectors=sha(live),
                log=digest(path),baseline=digest(baseline),events=report)


def run(args):
    work = args.build/'reset'/args.tag
    choices = [d for d in (args.build/'designs'/args.tag, args.build/'verification'/args.tag/'snapshot')
               if (d/'rtl/sources.f').exists()]
    if args.snapshot:
        choices = [args.snapshot]
    require(choices, 'missing --snapshot or designs/verification snapshot')
    src = choices[0]
    original = identity(src)
    require(all(identity(d)==original for d in choices), 'different verification input')
    files = generate(src)
    records, refs = reference(args.source33,args.data33)
    triplets = [plan(records,i) for i in range(3)]
    if args.run:
        execute(args, src, work, files, triplets)
    meta = json.loads((work/'compile.json').read_text())
    cmd = compile_cmd(src, Path(meta['library']))
    require(meta['command']==cmd and list(meta['models'])==models(src), 'compilation command')
    require(all(re.fullmatch('[0-9a-f]{64}', h) for h in [meta['simv'],*meta['models'].values()]),
            'invalid simulation artifact checksum')
    logs = (work/'compile.log').read_text()
    require('CPU time:' in logs and all(s in logs for s in cmd[4:-6]) and
            not re.search('^(?:Error|Fatal)',logs,re.M|re.I), 'compilation log')
    levels = [inspect(work/f'level{level}.log', i, triplets[i]) for i,level in enumerate(LEVELS)]
    result = dict(tag=args.tag,rtl=original['rtl_sha256'],tb=digest(R34/BENCH),hook=digest(HERE/'reset.svh'),
                  generated={p:sha(s.encode()) for p,s in files.items()},reference=refs,
                  compile=digest(work/'compile.json'),log=digest(work/'compile.log'),
                  aborted=21,recovered=21,baseline=21,warmup=6,levels=levels)
    require(identity(src)==original, 'changed RTL')
    if args.run:
        with (work/'receipt.json').open('x') as out:
            out.write(dump(result))
    require(result==json.loads((work/'receipt.json').read_text()), 'changed reset evidence')
    print('PASS', args.tag, original['rtl_sha256'], '21 interruptions, 21 cross-level recoveries, 21 matched controls')


if __name__=='__main__':
    cli = ArgumentParser(description=__doc__)
    cli.add_argument('tag')
    cli.add_argument('--run', action='store_true', help='运行 VCS 并创建独立结果目录')
    cli.add_argument('--build', type=Path, default=BUILD.parents[1]/'thirtysixth')
    cli.add_argument('--snapshot', type=Path)
    cli.add_argument('--source33', type=Path, default=ROOT.parent/'thirtythird')
    cli.add_argument('--data33', type=Path)
    cli.add_argument('--jobs', type=int, choices=(1,2,3), default=3)
    args = cli.parse_args()
    require(re.fullmatch('[a-z][a-z0-9_]*', args.tag), 'tag')
    args.build = args.build.resolve()
    run(args)
