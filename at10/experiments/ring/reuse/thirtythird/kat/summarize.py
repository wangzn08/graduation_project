"""重放三档整机仿真日志。将计算周期与主机和背压时间分开计量。"""
from collections import Counter
from statistics import mean
from campaign import *


def inspect(folder, data, meta):
    text = (folder/'run.log').read_text()
    require(not re.search(r'^(?:MISMATCH|Error|Fatal|Warning)|cannot open|Failed to open',text,re.I|re.M),folder)
    require(text.splitlines().count(f'TRI KEM PASS commands={len(meta)} invalid_commands=2 reset=1')==1
            and '$finish at simulation time' in text, (folder,'completion'))
    if not ARCHIVE:
        require((folder/'vectors.txt').read_bytes()==data,folder)
    lines = [s.split() for s in text.splitlines() if s.startswith(('TIMING ', 'PASS '))]
    require(len(lines)==len(meta)*2, 'observations')
    results=[]
    for n,(l,case,op,ni,no,stall) in enumerate(meta):
        first,second=lines[2*n:2*n+2]
        require(first[0]=='TIMING' and second[0]=='PASS', n)
        seq,load,output,core,saved,checked = map(int,first[1:])
        seq2,elapsed,inp,out,hits,retries,patches,got = map(int,second[1:])
        require(seq==seq2==n and got==no and core>0 and load==ni+inp and
                output==load+core+1 and elapsed==output+no+out, (folder,n,'counts'))
        require((not stall and not inp+out) or (stall and inp+out>0), (folder,n,'stall'))
        x,r = {1:(67,76),3:(101,114),5:(132,150)}[l]
        require(saved==(2*x if op==0 else 3*r if op==1 else 2*x+3*r), (n,'sampling'))
        require(checked==(ni-3 if op>=2 else 0), (n,'ciphertext compare'))
        results.append(dict(level=l,case=case,op=OPS[op],elapsed=elapsed,core=core,
                            stalls=inp+out,collisions=hits,retries=retries,patches=patches))
    return results


def stats(values):
    return dict(min=min(values),max=max(values),mean=mean(values))


def summarize():
    build = json.loads((TRIAL/'compile.json').read_bytes())
    require(build['sources']==snapshot() and build['log']==digest(TRIAL/'compile.log'),'RTL binding')
    require([Path(p).name for p in build['cmd'][4:4+len(RTL)]]==[p.name for p in RTL], 'compiled RTL')
    if not ARCHIVE:
        vendor=Path(os.environ['VIVADO_HOME'])/'data/verilog/src'
        require({p.name:digest(p) for p in [vendor/'glbl.v',vendor/'unisims/LUT6_2.v']}==build['models'],'models')
        require(build['executable']==digest(TRIAL/'simv'),'simv')
    records,shards=[],{}
    for i,(data,meta) in enumerate(prepare()):
        folder=TRIAL/f'part{i:02d}'
        rows=inspect(folder,data,meta)
        records+=rows
        shards[folder.name]=dict(commands=len(meta),log=digest(folder/'run.log'),vectors=sha256(data).hexdigest())
    require(len(records)==len(PARAMS)*100*len(OPS),'coverage')
    by_level={}
    for l in PARAMS:
        rows=[r for r in records if r['level']==l]
        unique={(r['case'],r['op']):r for r in rows}
        require(len(unique)==700,'duplicate')
        operations={}
        for op in OPS:
            series=[unique[i,op] for i in range(100)]
            require(sum(bool(r['stalls']) for r in series)==50,'backpressure coverage')
            operations[op]=dict(count=len(series),core=stats([r['core'] for r in series]),
                    elapsed_without_stalls=stats([r['elapsed']-r['stalls'] for r in series]))
        totals=[sum(unique[i,name]['core'] for name in OPS[:3]) for i in range(100)]
        matched=sum(len({unique[i,name]['core'] for name in OPS[2:]})==1 for i in range(100))
        by_level[str(l)]=dict(operations=operations, core_total=stats(totals), matched_decaps=matched,
            backpressured=sum(bool(r['stalls']) for r in rows),
            observed={k:sum(r[k] for r in rows) for k in ('collisions','retries','patches')})
    return dict(total=len(records),levels=by_level,shards=shards,build=digest(TRIAL/'compile.json'),
                reference=digest(RECEIPT),protocol_errors=0,invalid_commands=2*SHARDS,resets=SHARDS)


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--record', action='store_true')
    args=cli.parse_args()
    result=summarize()
    if args.record and not ARCHIVE and not RESULT.exists():
        with RESULT.open('x') as f:
            f.write(json.dumps(result,indent=2)+'\n')
    require(json.loads(RESULT.read_bytes())==result, 'stale receipt')
    print('PASS VCS', result['total'],'commands,',result['invalid_commands'],'invalid requests,',result['resets'],'resets')
    for level,r in result['levels'].items():
        print(level, r['core_total'], 'valid/rejected equal core count', r['matched_decaps'])
