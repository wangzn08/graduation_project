"""第 36 轮。先核对源清单与 DSP 禁用记录，再从同一份布线和计拍重算成绩。"""
import argparse
from collections import Counter
import json
from pathlib import Path
import re
import sys
from types import SimpleNamespace

from physical.ready import verify as check_ready
from physical.prepare import ROOT, BUILD, materialize, LAYERS
R34=ROOT.parent/'thirtyfourth'
R33=ROOT.parent/'thirtythird'
sys.path.insert(0,str(R34/'physical'))
import gate
from report import area, compare, digest, dump, PAPER, require, resource, timing, utilization

if (ROOT.parents[1]/'evidence').is_dir():
    BUILD=ROOT.parents[1]/'evidence'
TOP='hqc_tri_kem'
TAGS=PLACED=tuple(LAYERS)
LEVELS=('1','3','5')
OPS=('keygen','encaps','decaps')
PUBLISHED={'1':1283.80, '3':3250.01, '5':6369.97}

def load(path):
    return json.loads(path.read_bytes())

def zero_check(work,phases):
    """检查实际用量，不把器件的可用 DSP 数当作设计用量。"""
    script=work/'build.tcl'
    require(script.read_bytes()==(ROOT/'physical/build.tcl').read_bytes() and
            '-max_dsp 0' in script.read_text(),'synthesis policy')
    for phase in phases:
        log=(work/(phase+'.log')).read_text()
        require(log.splitlines().count('ZERO_DSP_CONFIRMED')==1 and
                len(re.findall('^'+phase.upper()+r'_COMPLETE(?: \d+)?$',log,re.M))==1 and
                not re.search('^ERROR:',log,re.M),phase)
        if phase=='synth':
            require('User specified maximum number of block DSP allowed in design is 0' in log,
                    'DSP budget not applied')
        if phase=='route':
            require('Processed net cmd_ready. Rewired' not in log,'cmd_ready rewire')
            require(log.splitlines().count('CMD_READY_DRIVER_PROTECTED')==1,
                    'cmd_ready driver protection')
        if phase=='speed':
            continue
        prefix='synth_' if phase=='synth' else ''
        flat=(work/(prefix+'area.rpt')).read_text()
        used,=re.findall(r'^\|\s+DSPs\s*\|\s*(\d+)\s*\|',flat,re.M)
        require(int(used)==0,phase+' DSPs')
        hierarchy=(work/('synth_hier.rpt' if prefix else 'area_hier.rpt')).read_text()
        rows=[s.split('|')[-2].strip() for s in hierarchy.splitlines() if s.startswith('|') and
              len(s.split('|'))==12 and s.split('|')[3].strip().isdigit()]
        require(len(rows)>5 and set(rows)=={'0'},phase+' hierarchy DSPs')
    if 'route' in phases:
        for file in ['physical.v','speed.v']:
            netlist=(work/file).read_text()
            require(not re.search(r'\bDSP(?:48|58)\w*\b',netlist,re.I),file+' DSP primitive')
            require(re.findall(r'^  hqc_six_product (\S+)',netlist,re.M)==['mul'],'ring instance')
            require(len(re.findall(r'^  RAM128X1S #',netlist,re.M))>=1536,'dense store')

def attribution(work,units):
    # 确认 1536 个存储原语全在六库内，并追踪被 Vivado 提至父层的编码器 RAM。
    netlist=(work/'physical.v').read_text()
    ring=units['mul']
    def rams(module):
        body,=re.findall(r'^module '+module+r'\s([\s\S]*?)^endmodule',netlist,re.M)
        return re.findall(r'^  (RAM\w+) #\([\s\S]*?\)\s+([^\s()]+)\s+\(',body,re.M)
    banks=rams('hqc_six_fetch')
    require(len(banks)==1536 and all(kind=='RAM128X1S' for kind,_ in banks) and
            ring['LUTRAM']==3276 and units['path']['LUTRAM']==3276+units['code']['LUTRAM'],
            'ring RAM attribution')
    lifted=rams('hqc_tri_receive')
    require(units['(pke)']['LUTRAM']+units['code']['LUTRAM']==32 and
            all(name.startswith('\\code/') for _,name in lifted) and
            sorted(kind for kind,_ in lifted)==(['RAM32X1D']*8+['RAM64M']*6
                                                if units['(pke)']['LUTRAM']==32 else []),
            'lifted encoder memory')

def table_check(level,cycles,ps,size):
    data=load(R34/'physical/zhang-2026.json')['table_III'][level]
    rows=data['rows']
    require(len(rows)==(5 if level=='3' else 7),'reference rows')
    cost=max(cycles)*ps*size
    passed=[]
    for ref,device,lut,ff,bram,mhz,count,at in rows:
        if cost<round(at*100)*10**7 and cost*mhz<area(lut,ff,bram,0)*count*10**6:
            passed.append(ref)
    return dict(cycles=cycles,max_AT=cost/1e9,passed=passed,all_rows=len(passed)==len(rows))

def metrics(tag,base,units,ps):
    folder=base/'verification'/tag
    full=load(folder/'fast/full/summary.json')
    trace=load(folder/'trace/trace.json')
    levels={}
    freq=1e6/ps
    for level in LEVELS:
        r=full['levels'][level]
        require(r['matched_decaps']==100,level)
        samples=r['operations']
        dec=samples['decaps']['core']
        require(all(v['count']==100 and (op in OPS[:2] or v['core']==dec)
                    for op,v in samples.items()),'reject timing')
        size=units[TOP]['eSlice']
        ops={}
        for op,s in samples.items():
            count=s['core']['mean']
            interval=s['elapsed_without_stalls']['mean']/freq
            ops[op]=dict(cycles=count,us=count/freq,interval_us=interval,min_us=s['core']['min']/freq,
                         max_us=s['core']['max']/freq,commands_per_s_per_eSlice=1e6/interval/size)
        cycles=r['core_total']['mean']
        us=cycles/freq
        ports_us=r['elapsed_without_stalls_total']['mean']/freq
        require(abs(sum(ops[k]['us'] for k in OPS)-us)<1e-8 and
                abs(sum(ops[k]['interval_us'] for k in OPS)-ports_us)<1e-8,'transaction totals')
        cost=us*size/1000
        published=sum(PAPER[level])/194
        tx=trace['levels'][int(level)//2]['products']
        require(len(tx)==7 and all(p['level']==int(level) for p in tx),'product trace')
        product=table_check(level,[p['last_output'] for p in tx],ps,units['mul']['eSlice'])
        levels[level]=dict(cycles=cycles,us=us,AT=cost,ports_us=ports_us,ports_AT=ports_us*size/1000,
                min_us=r['core_total']['min']/freq,max_us=r['core_total']['max']/freq,
                paper_us=published,published_AT=PUBLISHED[level],time_reduction=compare(us,published),
                published_AT_reduction=compare(cost,PUBLISHED[level]),ops=ops,products=product)
    return levels

def check(tag,base):
    work=base/'physical'/tag
    applied=materialize(tag,work,True)
    listed={}
    for line in (work/'sources.sha').read_text().splitlines():
        sha,name=line.split()
        require(digest(work/name)==sha and name not in listed,name)
        listed[name]=sha
    require(set(listed)==set(['top','guide','clock.xdc','build.tcl','rtl/sources.f',
                    *(work/'rtl/sources.f').read_text().splitlines()]),'source coverage')
    require((work/'top').read_text().strip()==TOP and
            listed['clock.xdc']==digest(ROOT/'physical/clock.xdc'),'top or clock')
    ring=load(R34/'physical/ring2.json')['sources']
    changed=[n for n,d in sorted(ring.items()) if n.endswith('.sv') and listed[n]!=d]
    expected=[]
    if 'retain' in LAYERS[tag]:
        expected.append('rtl/shared/multiplier/hqc_six_product.sv')
    if 'ring' in LAYERS[tag]:
        expected.append('rtl/shared/multiplier/hqc_six_fetch.sv')
    require(changed==sorted(expected),('unexpected change vs R34 ring2',changed))
    phases=['synth','route','speed']
    zero_check(work,phases)
    synth=(work/'synth_hier.rpt').read_text()
    result=dict(tag=tag,ring_changes=changed,top=TOP,rtl=applied,sources=listed,
                synthesis={key:resource(synth,key) for key in (TOP,'sampler','('+TOP+')','sponge','mul')},
                estimate=timing(work/'synth_timing.rpt'),no_dsp=phases,
                receipts={p.name:digest(p) for p in sorted(work.iterdir())
                        if p.suffix in ('.v','.log','.rpt','.sha') and not p.name.startswith('vivado')})
    v=base/'verification'/tag
    full=v/'fast/full/summary.json'
    cert=load(v/'fast/receipt.json')
    require(applied==cert['rtl']==load(v/'trace/trace.json')['rtl'] and
            digest(full)==cert['suites']['fast/full'] and load(full)['total']==2100,
            'validation and synthesis disagree')
    result.update(summary=digest(full),cycles=[load(full)['levels'][l]['core_total']['mean'] for l in LEVELS])
    settings=SimpleNamespace(build=base,tag=tag,run=False,source33=R33,data33=None)
    check_ready(work/'physical.v',False)
    receipt=gate.verify(settings)
    require(receipt['commands']==42 and not receipt['sdf'],'gate simulation')
    units,nets=utilization(work,TOP)
    attribution(work,units)
    require(units['mul']['LUTRAM']>=3072 and units[TOP]['DSP']==0,'area')
    log=(work/'speed.log').read_text()
    trials=[[int(p),round(float(w)*1000),round(float(h)*1000)]
            for p,w,h in re.findall(r'^TRIAL (\d+) (\S+) (\S+)$',log,re.M)]
    t=timing(work/'speed.rpt')
    ps=t['period_ps']
    initial=timing(work/'timing.rpt')
    guide=timing(work/'placement_target.rpt')
    require(initial['period_ps']==5000 and initial['endpoints']==t['endpoints'] and
            guide['period_ps']==round(1000*float((work/'guide').read_text())),'clock basis')
    require([a[0] for a in trials]==list(range(trials[0][0],ps+1,25)) and
            all(w<15 for _,w,h in trials[:-1]) and min(h for _,w,h in trials)>=0 and
            trials[-1]==[ps,t['wns_ps'],t['whs_ps']] and ps%25==0 and
            t['wns_ps']>=15 and min(t['whs_ps'],t['wpws_ps'])>=0 and t['failures']==0 and
            f'SPEED_COMPLETE {ps}' in log.splitlines(),'timing closure')
    require((work/'physical.v').read_bytes().split(b'`timescale',1)[1]==
            (work/'speed.v').read_bytes().split(b'`timescale',1)[1],'netlist changed')
    paths=(work/'top25.rpt').read_text()
    start=re.findall(r'^  Source:\s+(\S+)',paths,re.M)
    end=re.findall(r'^  Destination:\s+(\S+)',paths,re.M)
    require(len(start)==len(end)==25 and (start[0],end[0])==(t['source'],t['destination']),'paths')
    def owner(pin):
        return pin.split('/')[0] if pin.split('/')[0] in ('sampler','sponge','pke') else 'top'
    groups=Counter(f'{owner(a)} → {owner(b)}' for a,b in zip(start,end))
    result.update(MHz=1e6/ps,units=units,routed=nets,initial=initial,checked=t,
                  sweep=trials,gate=receipt,paths=dict(groups),levels=metrics(tag,base,units,ps))
    return result

if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('tag',choices=TAGS)
    cli.add_argument('--build',type=Path,default=BUILD)
    cli.add_argument('--record',action='store_true')
    cli.add_argument('--output',type=Path)
    a=cli.parse_args()
    result=check(a.tag,a.build)
    out=a.output or ROOT/'physical'/f'{a.tag}.json'
    if a.record:
        with out.open('x') as f:
            f.write(dump(result))
    require(load(out)==result,'report mismatch')
    print('PASS',a.tag,'DSP 0',result.get('MHz'),result.get('units',result['synthesis'])[TOP])
    for level,r in result.get('levels',{}).items():
        print('HQC',level,r['cycles'],r['us'],r['AT'],r['published_AT_reduction'])
