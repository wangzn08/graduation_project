"""第 34 轮。由冻结源码和原始握手日志离线核验 KAT 及配对周期统计。"""
from statistics import mean
import argparse
import csv
import io
import json
import re

from common import (LEVELS, OPS, SUITES, HERE, arguments, digest, dump, plan, reference,
                    require, sha, split, verify_compile)


def wait_count(start,stop,period,slots):
    """在半开区间 [start, stop) 中统计指定相位的等待拍。"""
    return sum((stop-1-p)//period-(start-1-p)//period for p in slots)


def inspect_log(path,rows,ports=False):
    text=path.read_text()
    require(not re.search(r'^(?:Fatal|Warning|MISMATCH|Error)|cannot open|Failed to open',text,re.I|re.M),path)
    require(text.splitlines().count('CONTROL invalid_commands=2 reset=1')==1 and
            text.splitlines().count(f'TRI KEM PASS commands={len(rows)} invalid_commands=2 reset=1')==1 and
            text.count('$finish at simulation time')==1,(path,'completion'))
    entries=[s.split() for s in text.splitlines() if s.startswith(('VECTOR ','PASS ','TIMING '))]
    require(len(entries)==3*len(rows),(path,'coverage'))
    out=[]
    for i,((level,case,op,ni,no,stall),_,base) in enumerate(rows):
        key=(path,i,level,case,OPS[op])
        vector,timing,passed=entries[3*i:3*i+3]
        require(vector[0]=='VECTOR' and list(map(int,vector[1:]))==
                [i,level//2,min(op,2),max(0,op-2),ni,no,stall],(*key,'input order'))
        require(timing[:2]==['TIMING',str(i)] and passed[:2]==['PASS',str(i)],(*key,'output order'))
        load,first,core,saved,checked=map(int,timing[2:])
        elapsed,inp,back,hits,retries,patches,got=map(int,passed[2:])
        require(got==no and core>0 and load==ni+inp and first==load+core+1 and
                elapsed==first+no+back,(*key,'timing boundaries'))
        require(inp==stall*wait_count(1,load+1,7,(2,)) and
                back==stall*wait_count(first,elapsed,5,(1,2)), (*key,'backpressure'))
        if ports:
            require(not any((saved,checked,hits,retries,patches)),(*key,'port-only bench'))
        else:
            x,r={1:(67,76),3:(101,114),5:(132,150)}[level]
            require(saved==(2*x if op==0 else 3*r if op==1 else 2*x+3*r),(*key,'sample writes'))
            require(checked==(ni-3 if op>=2 else 0),(*key,'FO words'))
            require((saved,checked,hits,retries,patches)==(*base[3:5],*base[8:11]),
                    (*key,'sampler/FO change versus round 33'))
        out.append(dict(level=level,case=case,op=OPS[op],stall=stall,seq=i,
                        input_words=ni,output_words=no,last_load=load,first_output=first,
                        core=core,elapsed=elapsed,elapsed_without_stalls=elapsed-inp-back,
                        input_stalls=inp,output_stalls=back,saved=saved,checked=checked,
                        hits=hits,retries=retries,patches=patches,core33=base[2],
                        elapsed33=base[5],saved_core=base[2]-core))
    return out


def stats(values):
    return dict(min=min(values),max=max(values),mean=mean(values))


def summarize(rows,count):
    require(len(rows)==21*count,'total commands')
    by_level={}
    for level in LEVELS:
        subset=[r for r in rows if r['level']==level]
        lookup={(r['case'],r['op']):r for r in subset}
        require(len(lookup)==7*count, (level,'unique cases'))
        operations={}
        for op in OPS:
            series=[lookup[i,op] for i in range(count)]
            require(sum(r['stall'] for r in series)==count//2,(level,op,'stall coverage'))
            operations[op]=dict(count=count,**{k:stats([r[k] for r in series]) for k in
                                 ('core','elapsed','elapsed_without_stalls','core33','saved_core')})
        totals={}
        for name in ('core','core33','elapsed','elapsed_without_stalls','saved_core'):
            totals[name+'_total']=stats([sum(lookup[i,op][name] for op in OPS[:3]) for i in range(count)])
        matched=sum(len({lookup[i,op]['core'] for op in OPS[2:]})==1 for i in range(count))
        percent=100*totals['saved_core_total']['mean']/totals['core33_total']['mean']
        by_level[str(level)]=dict(operations=operations,**totals,matched_decaps=matched,
            core_reduction_percent=round(percent,6),
            observed={k:sum(r[k] for r in subset) for k in
                      ('input_stalls','output_stalls','saved','checked','hits','retries','patches')})
    return by_level


def verify(args,live=False,record=False):
    trial=args.trial
    compile_info=verify_compile(trial,live)
    folder=trial/args.suite
    schedule=json.loads((folder/'plan.json').read_text())
    records,refs=reference(args.source33,args.data33)
    blocks=split(records,args.suite,len(schedule['shards']))
    require(schedule==plan(args.tag,args.suite,refs,trial,blocks),'input or plan mismatch')
    require(sorted(p.name for p in folder.glob('part*') if p.is_dir())==sorted(schedule['shards']),
            'missing or extra shard')
    rows,logs=[],{}
    for i,(payload,part) in enumerate(blocks):
        name=f'part{i:02d}'
        target=folder/name
        if live:
            require((target/'vectors.txt').read_bytes()==payload,(name,'vectors'))
        measured=inspect_log(target/'run.log',part)
        rows.extend(dict(part=name,**r) for r in measured)
        logs[name]=digest(target/'run.log')
    levels=summarize(rows,SUITES[args.suite])
    buf=io.StringIO()
    writer=csv.DictWriter(buf,fieldnames=list(rows[0]),lineterminator='\n')
    writer.writeheader()
    writer.writerows(rows)
    table=buf.getvalue().encode()
    summary=dict(tag=args.tag,suite=args.suite,total=len(rows),levels=levels,
                 shards=len(blocks),invalid_commands=2*len(blocks),resets=len(blocks),
                 rtl_sha256=compile_info['snapshot']['rtl_sha256'],plan=digest(folder/'plan.json'),
                 scripts={p:digest(HERE/p) for p in ('run.py','common.py','check.py')},
                 measurements=sha(table),logs=logs)
    for name,body in [('measurements.csv',table),('summary.json',dump(summary).encode())]:
        p=folder/name
        if record and not p.exists():
            with p.open('xb') as f:
                f.write(body)
        require(p.read_bytes()==body,p)
    print('PASS',args.tag,args.suite,len(rows),'commands',summary['invalid_commands'],
          'invalid commands',summary['resets'],'resets',flush=True)
    for level,rec in levels.items():
        print('HQC-'+level,'core',rec['core_total'],'ports',rec['elapsed_without_stalls_total'],
              'saved_vs_33',rec['saved_core_total'],'dec_equal',rec['matched_decaps'],flush=True)
    return summary


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--live',action='store_true',help='同时校验 simv、UNISIM 文件和原始向量文件')
    args=arguments(cli)
    verify(args,live=args.live)
