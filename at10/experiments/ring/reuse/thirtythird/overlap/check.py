"""第 33 轮并行调度。在同一三档实例中测量 J 与重加密的重叠。"""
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
SRC = HERE.parent
sys.path.insert(0, str(SRC/'kat'))
from campaign import WORK, PARAMS, RECEIPT, prepare, digest, require, TRIAL, BENCH, LIST

TOP = 'rtl/kem/hqc_tri_kem.sv'
SOURCES = HERE/'rtl/sources.f'
BUILD = WORK.parent/'overlap/main'
BATCHES = ((0,1),(52,59),(98,99))
RESTART = 3
FILES = [SRC/name for name in SOURCES.read_text().splitlines()]


def bench():
    original = BENCH.read_text()
    point = '            sent=0; got=0; waiting=0;'
    require(original.count(point)==1 and original.count('endmodule')==1,'bench insertion')
    return original.replace(point,'''            if($test$plusargs("restart")) restart_parallel();
'''+point).replace('endmodule',(HERE/'watch.svh').read_text()+'\nendmodule')


def requests():
    """保留原分片内的确切命令与背压标志，还原各条基线计数的日志索引。"""
    runs = [[] for _ in range(4)]
    for shard,(raw,meta) in enumerate(prepare()):
        lines = raw.splitlines(keepends=True)
        offset = 1
        for idx,(level,case,op,ni,no,stall) in enumerate(meta):
            stop = offset + 1 + ni + no
            row = (shard,idx,level,case,op,ni,no,stall,b''.join(lines[offset:stop]))
            for j,pair in enumerate(BATCHES):
                if case in pair:
                    runs[j].append(row)
            if case==0 and op==2:
                runs[RESTART].append(row)
            offset = stop
        require(offset==len(lines),shard)
    require([len(v) for v in runs]==[42,42,42,3],'request coverage')
    return [(f'{len(rows)}\n'.encode()+b''.join(r[-1] for r in rows),rows) for rows in runs]


def simulate(path):
    path.mkdir(parents=True)
    (path/'tb.sv').write_text(bench())
    vendor=Path(os.environ['VIVADO_HOME'])/'data/verilog/src'
    models=[vendor/'glbl.v',vendor/'unisims/LUT6_2.v']
    cmd=['vcs','-full64','-timescale=1ns/1ps','-sverilog',*FILES,'tb.sv',*models,
         '-top','tb_tri_kem','-top','glbl','-o','simv']
    with (path/'compile.log').open('x') as out:
        subprocess.run(cmd,cwd=path,stdout=out,stderr=subprocess.STDOUT,check=True)
    print('compiled',flush=True)
    cmds = [[path/'simv', *(['+restart'] if i==RESTART else [])] for i in range(4)]
    (path/'commands.json').write_text(json.dumps([cmd,*cmds],default=str,indent=2)+'\n')
    (path/'vendor.json').write_text(json.dumps({p.name:digest(p) for p in models},indent=2)+'\n')
    def worker(item):
        idx,(vectors,_) = item
        folder = path/f'run{idx}'
        folder.mkdir()
        (folder/'vectors.txt').write_bytes(vectors)
        with (folder/'run.log').open('x') as out:
            subprocess.run(cmds[idx],cwd=folder,stdout=out,stderr=subprocess.STDOUT,check=True,timeout=2400)
        print('complete',idx,flush=True)
    with ThreadPoolExecutor(max_workers=3) as pool:
        list(pool.map(worker,enumerate(requests())))


def sha(raw):
    return sha256(raw).hexdigest()


def dumps(data):
    return json.dumps(data, indent=2, ensure_ascii=False)+'\n'


def capture(path, runs):
    require((path/'tb.sv').read_text()==bench(),'testbench')
    models=json.loads((path/'vendor.json').read_text())
    commands=json.loads((path/'commands.json').read_text())
    require(commands[0][4:4+len(FILES)]==list(map(str,FILES)), 'RTL order')
    require([cmd[1:] for cmd in commands[1:]]==[[],[],[],['+restart']], 'reset switch')
    names=['compile.txt', *[f'run{i}.txt' for i in range(4)]]
    logs=[(path/'compile.log').read_text()]
    for i,(vectors,_) in enumerate(runs):
        folder = path/f'run{i}'
        require((folder/'vectors.txt').read_bytes()==vectors, (folder,'input'))
        logs.append((folder/'run.log').read_text())
    return {**dict(zip(names,logs)), 'commands.json':dumps(commands), 'models.json':dumps(models)}


def validate_build(logs):
    from campaign import snapshot
    expected = LIST.read_text().replace(TOP,'overlap/'+TOP)
    require(SOURCES.read_text()==expected and expected.count(TOP)==1, 'top replacement')
    base = json.loads((TRIAL/'compile.json').read_text())
    require(base['sources']==snapshot() and base['log']==digest(TRIAL/'compile.log'), 'base RTL')
    require(json.loads(logs['models.json'])==base['models'],'models')
    commands=json.loads(logs['commands.json'])
    require(len(commands)==5 and [c[1:] for c in commands[1:]]==[[],[],[],['+restart']], 'simulation commands')
    cmd=commands[0]
    require(cmd[:4]==base['cmd'][:4] and cmd[-6:]==base['cmd'][-6:] and cmd[-9]=='tb.sv', 'VCS options')
    require(len(cmd[4:-9])==len(FILES) and all(s.endswith('/'+str(p.relative_to(SRC)))
            for p,s in zip(FILES,cmd[4:-9])), 'VCS sources')
    text=logs['compile.txt']
    require(not re.search(r'^(?:Warning|Error|Fatal)',text,re.M|re.I) and 'CPU time:' in text,'compile')
    require(all(x in text for x in cmd[4:-6]),'VCS compile inputs')
    extra=[SOURCES,BENCH,RECEIPT,HERE/'watch.svh',SRC/'kat/campaign.py',SRC/'kat/reference.py',HERE/'check.py']
    return dict(sources={str(p.relative_to(SRC)):digest(p) for p in [*FILES,*extra]},
                base_compile=digest(TRIAL/'compile.json'),bench=sha(bench().encode()),
                logs={name:sha(logs[name].encode()) for name in sorted(logs)})


def rows(text,count):
    require(text.splitlines().count(f'TRI KEM PASS commands={count} invalid_commands=2 reset=1')==1 and
            '$finish at simulation time' in text,'incomplete simulation')
    require(not re.search(r'^(?:MISMATCH|Fatal|Warning|Error)|cannot open|failed to open',text,re.I|re.M),
            'simulation error')
    entries = [s.split() for s in text.splitlines() if s.startswith(('TIMING ','PASS '))]
    require(len(entries)==count*2, 'transaction count')
    result=[]
    for i in range(count):
        timing, checks = entries[2*i:2*i+2]
        require(timing[:2]==['TIMING',str(i)] and checks[:2]==['PASS',str(i)], (i,'transaction order'))
        result.append(tuple(map(int,timing[2:]+checks[2:])))
    return result


def audit_row(row,meta):
    shard,idx,level,case,op,ni,no,stall,_ = meta
    last,first,core,saved,checked,total,inp,out,hits,retries,patches,got = row
    x,r = {1:(67,76),3:(101,114),5:(132,150)}[level]
    require(got==no and last==ni+inp and core>0 and first==last+core+1 and total==first+no+out and
            bool(stall)==bool(inp+out), (level,case,op,'handshake'))
    require(saved==(2*x if op==0 else 3*r if op==1 else 2*x+3*r) and checked==(ni-3 if op>=2 else 0),
            (level,case,op,'sampling and FO'))
    return core


def check_runs(runs,logs,baseline=None):
    records, resets = {}, []
    for part,(_,meta) in enumerate(runs):
        text=logs[f'run{part}.txt']
        samples=rows(text,len(meta))
        joins=[list(map(int,s.split()[1:])) for s in text.splitlines() if s.startswith('JOIN ')]
        require([j[0] for j in joins]==[i for i,m in enumerate(meta) if m[4]>=2], 'overlap coverage')
        aborts=[list(map(int,s.split()[1:])) for s in text.splitlines() if s.startswith('ABORT ')]
        require([r[0] for r in aborts]==([0,1,2] if part==RESTART else []) and
                all(r[1]==20 and r[2]>0 for r in aborts), 'reset targets')
        resets.extend(aborts)
        by_index = {i:rest for i,*rest in joins}
        for i,(sample,m) in enumerate(zip(samples,meta)):
            shard,idx,level,case,op,ni,no,stall,_=m
            key=(level,case,op)
            core=audit_row(sample,m)
            if op>=2:
                same,blocked,absorbed,span,reencrypt=by_index[i]
                words = 4 + PARAMS[level][1]//8 + 4*((ni-4)//2) + 3
                rounds = (words+16)//17
                require(absorbed==words and span==5+2*words+24*rounds+blocked and
                        same==min(span,reencrypt)>0 and blocked>0, (key,'J reads or overlap'))
            if part==RESTART:
                require(records[key]['observed']==list(sample) and records[key]['join']==by_index[i],
                        (key,'restart result'))
                continue
            require(key not in records, (key,'duplicate'))
            r = dict(observed=list(sample),join=by_index.get(i))
            if baseline is not None:
                ref=baseline[shard][idx]
                old=audit_row(ref,m)
                require(ref[0]==sample[0] and ref[3:5]==sample[3:5] and ref[6]==sample[6] and
                        ref[8:]==sample[8:],(key,'load, sampler or FO difference'))
                if op<2:
                    require(sample==ref,(key,'unchanged KG/ENC'))
                else:
                    # 串行 J 在块间先用一个 PREP 拍。并行 J 等待海绵就绪后才占读口。
                    serial_j=5+2*words+24*rounds-(rounds-1)
                    require(old-core==serial_j-(span-same)>0,(key,'cycle conservation'))
                r.update(baseline=list(ref),part=shard,index=idx)
            records[key]=r
    require(len(records)==126,'measured population')
    return records,resets


def compare(runs,logs):
    from campaign import SHARDS
    shards = sorted({m[0] for _,meta in runs for m in meta})
    saved = {}
    base = {}
    for shard in shards:
        path = TRIAL/f'part{shard:02d}/run.log'
        count = ((shard+1)*100//SHARDS-shard*100//SHARDS)*21
        base[shard] = rows(path.read_text(),count)
        saved[str(shard)] = digest(path)
    records,resets=check_runs(runs,logs,base)
    cases = [i for group in BATCHES for i in group]
    levels={}
    for level in PARAMS:
        stats=[]
        for case in cases:
            ops = [records[level,case,i] for i in range(7)]
            times=[]
            for kind in ('baseline','observed'):
                ticks = [op[kind][2] for op in ops]
                require(len(set(ticks[2:]))==1, (level,case,kind,'valid versus rejection'))
                times.extend([ticks[2],sum(ticks[:3])])
            require(all(op['join']==ops[2]['join'] for op in ops[3:]), (level,case,'overlap differences'))
            stats.append(times)
        join = records[level,cases[0],2]['join']
        require(all(records[level,i,2]['join']==join for i in cases), (level,'J timing'))
        savings={before-after for before,_,after,_ in stats}
        require(len(savings)==1, (level,'savings'))
        levels[str(level)] = dict(before_dec=[v[0] for v in stats],before_sum=[v[1] for v in stats],
                                  after_dec=[v[2] for v in stats],after_sum=[v[3] for v in stats],
                                  saved=savings.pop(),join=join)
    fields = dict(measurement='last_load first_output core saved checked elapsed input_stalls output_stalls hits retries patches output_words'.split(),
                  join='common blocked absorbed hash_clocks pke_clocks'.split(),
                  reset='mode next_absorption_index common'.split(),
                  key='level/case/operation', operations=['keygen','encaps','decaps','invalid_u',
                                                         'invalid_v','invalid_salt','invalid_padding'])
    return dict(cases=cases,levels=levels,resets=resets,baseline_logs=saved,columns=fields,
                vectors=[sha(raw) for raw,_ in runs],
                measurements={f'{l}/{c}/{op}':r for (l,c,op),r in records.items()})


def report(summary):
    def span(values):
        lo,hi=min(values),max(values)
        return str(lo) if lo==hi else f'{lo}–{hi}'
    timing=[]
    conflicts=[]
    for level,item in summary['levels'].items():
        before=sum(item['before_sum'])
        after=sum(item['after_sum'])
        measurements=[span(item[name]) for name in ('before_dec','after_dec','before_sum','after_sum')]
        timing.append('| '+ ' | '.join([f'HQC-{level}',*measurements,str(item['saved']),
                                        f'{100*(before-after)/before:.2f}%'])+' |')
        same,blocked,absorbed,j,pke = item['join']
        conflicts.append(f'| HQC-{level} | {absorbed} | {blocked} | {j} | {pke} | {same} | {j-same} |')
    return f"""# 第 33 轮补充 · 拒绝哈希与重加密并行

[候选顶层](rtl/kem/hqc_tri_kem.sv)在解封装启动重加密的同一拍安排哈希 J。保留一套海绵和原有端口。重加密独占 s 读口，逐字比较优先使用 u、v 读口。J 只在海绵可接收且读口空闲时准备下一字。两项任务及末次比较均完成后才输出密钥。

## 同向量 RTL 计拍

取 v5.1.0 官方 KAT 第 0、1、52、59、98、99 组，沿用原始分片的输入和背压。三档共 126 条命令全部通过，含 18 条有效解封装和 72 条单比特篡改。每个样本的四种拒绝与有效解封装计算拍数相同，密钥生成和封装计拍均保持不变。

| 档位 | 原解封装 | 并行解封装 | 原三项合计 | 并行三项合计 | 每组节省 | 三项平均降幅 |
|---|---:|---:|---:|---:|---:|---:|
{chr(10).join(timing)}

计算区间从最后一字输入握手后到首字可输出前。每组将密钥生成、封装和一次有效解封装相加。表中给出六组极值，降幅按两版均值计算。总拍数、输入与输出等待另见[测量记录](results.json)。这些 RTL 拍数未计入布线频率，六组样本不能证明全输入恒时。

## 端口争用与复位

| 档位 | J 吸收字数 | 比较抢占准备拍 | J 总拍 | 重加密总拍 | 重叠拍 | J 剩余拍 |
|---|---:|---:|---:|---:|---:|---:|
{chr(10).join(conflicts)}

HQC-1 在重加密完成后仍需等待 J，HQC-3/5 的 J 在重加密结束前完成。原串行 J 每个吸收字需要两拍，每块执行 24 轮，块间有一拍准备与轮运算重叠，初始化和取出摘要共五拍。复核脚本用原 J 拍数减去表中剩余拍，逐条核对两版实测差值。

三档分别比较 277、561、901 个密文字。另用第 0 组在 J 已吸收 20 字且重加密仍活动时复位，每档各一次。复位后检查无过期响应，再重放原请求，输出和计拍均与未中断请求相同。这三次重放不计入上表。

## 复核与重跑

在 `thirtythird/` 或解压后的对应目录运行 `python3 -B overlap/check.py`。程序用 [campaign.prepare](../kat/campaign.py) 重建输入并核对[日志](logs/)及原分片。前 3 份日志各 42 条，第 4 份专测复位。`JOIN` 依次记录请求序号、重叠拍、比较抢占准备拍、J 吸收字数、J 总拍和重加密总拍。

需重跑时配置 VCS 与 `VIVADO_HOME`，执行 `python3 -B overlap/check.py --run "$(mktemp -d)/trial"`。[完整 RTL 清单](rtl/sources.f)使用相对本轮根目录的路径，仅替换同名顶层。[监视器](watch.svh)在构建时插入原测试台。已有工作区可用 `--live` 复核构建区。
"""


def keep(path, body, record):
    if record and not path.exists():
        path.parent.mkdir(parents=True,exist_ok=True)
        with path.open('x') as out:
            out.write(body)
    require(path.read_text()==body,path)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    group=parser.add_mutually_exclusive_group()
    group.add_argument('--capture',action='store_true',help='保存并验证候选日志，不等待串行基准')
    group.add_argument('--record',action='store_true',help='保存日志与对照结果')
    group.add_argument('--live',action='store_true',help='对照原构建区复核')
    group.add_argument('--run',type=Path,help='在新目录重编并回归')
    args=parser.parse_args()
    if args.run:
        simulate(args.run.resolve())
    runs=requests()
    if args.record or args.capture or args.live or args.run:
        logs=capture(args.run.resolve() if args.run else BUILD,runs)
    else:
        logs={p.name:p.read_text() for p in (HERE/'logs').iterdir() if p.is_file()}
    receipt=validate_build(logs)
    if args.capture:
        check_runs(runs,logs)
    if not args.run:
        for name,data in logs.items():
            keep(HERE/'logs'/name,data,args.record or args.capture)
    if args.capture:
        print('PASS candidate VCS 126 commands and 3 parallel resets')
        return
    summary=compare(runs,logs)
    if args.run:
        prior=json.loads((HERE/'results.json').read_text())
        require(prior['measurements']==summary['measurements'] and prior['resets']==summary['resets'],
                'different recompiled measurements')
    else:
        summary['receipt']=receipt
        keep(HERE/'results.json',dumps(summary),args.record)
        keep(HERE/'README.md',report(summary),args.record)
    print('PASS 126 commands, 3 resets, Decaps savings',
          [x['saved'] for x in summary['levels'].values()])


if __name__=='__main__':
    main()
