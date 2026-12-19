"""从同一次 Vivado 布线和计拍重建指标，不合并不同设计的最佳值。"""
from math import ceil
from pathlib import Path
import argparse
import json
import re
import gate
from prepare import materialize
from common import BUILD, ROOT, digest, dump, require, identity, rtl_files

HERE=ROOT/'physical'
PAPER = {'1':[4767,9112,12361], '3':[11173,23548,31707], '5':[21783,45650,62765]}


def area(lut,ff,ram,dsp):
    return max(ceil((lut+848*ram+538*dsp)/4),ceil((ff+548*ram+232*dsp)/8))


def resource(hier,name):
    line,=[r for r in hier.splitlines() if r.startswith('|') and r.split('|')[1].strip()==name]
    lut,logic,ram,srl,ff,b36,b18,dsp=map(int,line.split('|')[3:-1])
    require(lut==logic+ram+srl,line)
    bram=b36+b18/2
    return dict(LUT=lut,logic=logic,LUTRAM=ram,SRL=srl,FF=ff,BRAM36=bram,DSP=dsp,
                eSlice=area(lut,ff,bram,dsp))


def utilization(BUILD,top):
    hier=(BUILD/'area_hier.rpt').read_text()
    require('Vivado v.2019.1' in hier and '7a200tfbg484-3' in hier,'device')
    units=[top,'pke','path','mul','sponge','sampler','rs','rm','code','(pke)'] if top=='hqc_tri_kem' else [top,'mem','joint','plan']
    if top=='hqc_tri_decode':
        units=[top,'rm','rs']
    rows={n:resource(hier,n) for n in units}
    flat=(BUILD/'area.rpt').read_text()
    def used(label):
        value,=set(re.findall(r'^\|\s*'+label+r'\*?\s*\|\s*([.\d]+)\s*\|',flat,re.M))
        return float(value)
    total=rows[top]
    for field,label in [('LUT','Slice LUTs'),('FF','Slice Registers'),('BRAM36','Block RAM Tile'),('DSP','DSPs')]:
        require(total[field]==used(label),label)
    total['Slice']=int(used('Slice'))
    route=(BUILD/'route.rpt').read_text()
    def nets(label):
        count,=re.findall(r'# of '+label+r'\.+\s*:\s*(\d+)',route)
        return int(count)
    count=nets('fully routed nets')
    require(count==nets('routable nets')>0 and nets('nets with routing errors')==0,'incomplete routing')
    return rows,count


def timing(path):
    text=path.read_text()
    for term in ('0 register/latch pins with no clock.', '0 pins that are not constrained for maximum delay.',
                 '0 register/latch pins with multiple clocks.'):
        require('There are '+term in text,(path,term))
    period,={round(1000*float(n)) for n in re.findall(r'^clk\s+\{[^}]+\}\s+([.\d]+)',text,re.M)}
    fields=text.split('WNS(ns)',1)[1].splitlines()[2].split()
    w,h,p=(round(1000*float(fields[i])) for i in (0,4,8))
    def match(pattern):
        return re.search(pattern,text,re.M)[1]
    source=match(r'^  Source:\s+(\S+)')
    dest=match(r'^  Destination:\s+(\S+)')
    delay,logic,route=map(float,re.search(r'Data Path Delay: +([.0-9]+)ns +\(logic +([.0-9]+)ns .*?route +([.0-9]+)ns ',text).groups())
    require(abs(delay-logic-route)<.003, 'path')
    return dict(period_ps=period,wns_ps=w,whs_ps=h,wpws_ps=p,failures=int(fields[2]),
                endpoints=int(fields[3]),source=source,destination=dest,logic_ns=logic,route_ns=route,
                missing_input_delay=int(match(r'There are (\d+) input ports with no input delay specified')),
                missing_output_delay=int(match(r'There are (\d+) ports with no output delay specified')))


def compare(user,ref):
    return round(100*(1-user/ref),5)


def ring_benchmark(base,tag,units,ps):
    data=base/'ring'/('a' if tag=='ring' else 'b')
    trials=[list(map(int,x.split()[1:])) for x in (data/'sim.log').read_text().splitlines()
            if x.startswith('RING ')]
    require(len(trials)==36 and 'PASS 36' in (data/'sim.log').read_text().splitlines(),'ring count')
    evidence=json.loads((HERE/'zhang-2026.json').read_text())['table_III']
    records={}
    for (level,spec),trial in zip(evidence.items(),trials[:3],strict=True):
        _,length,w,keep,stall,first,cycles,words=trial
        require((length,w,keep,stall,words)==(spec['n'],spec['weight'],0,0,(length+127)//128),trial)
        us=cycles*ps/1e6
        at=us*units['hqc_six_product']['eSlice']/1000
        ref=min(row[-1] for row in spec['rows'])
        records[level]=dict(weight=w,first=first,cycles=cycles,us=us,AT=at,best=ref,
                            AT_reduction=compare(at,ref),all_rows=all(at<r[-1] for r in spec['rows']))
    return records


def kem_benchmark(base,tag,units,ps):
    v=base/'verification'/tag
    full=v/'fast/full/summary.json'
    if not full.exists():
        full=v/'full/summary.json'
    stats=json.loads(full.read_bytes())
    require(stats['total']==2100 and stats['tag']==tag,'full suite')
    rtl=base/'physical'/tag
    snap=identity(v/'snapshot')
    require(all(digest(rtl/p)==h for p,h in snap['rtl'].items()),'mismatched simulation and hardware')
    require(json.loads((v/'smoke/summary.json').read_bytes())['rtl_sha256']==snap['rtl_sha256'],'tag')
    receipt=json.loads((v/'fast/receipt.json').read_bytes())
    require(receipt['rtl']==snap['rtl_sha256'] and receipt['suites']['fast/full']==digest(full),'vector copy')
    sequence=json.loads((v/'trace/trace.json').read_bytes())
    require(sequence['rtl']==receipt['rtl'],'trace RTL')
    size=units['hqc_tri_kem']['eSlice']
    ring=units['mul']
    # Vivado 可能把编码器的消息和余数 RAM 提到 receive 层。逐个核对其名称和原语，
    # 同时确认整机中只有一个六库乘法器，两组读库和计划表均计入该实例。
    netlist=(rtl/'physical.v').read_text()
    require(re.findall(r'^  hqc_six_product (\S+)',netlist,re.M)==['mul'],'shared instance')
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
    ring2=base/'physical/ring2'
    require(all(digest(rtl/f)==digest(ring2/f) for f in rtl_files(ring2)),'standalone core')
    bench=json.loads((HERE/'zhang-2026.json').read_bytes())['table_III']
    paper_size=area(22702,12350,18,0)
    records={}
    for level,info in stats['levels'].items():
        require(info['matched_decaps']==100,level)
        cycles=info['core_total']['mean']
        us=cycles*ps/1e6
        host=info['elapsed_without_stalls_total']['mean']*ps/1e6
        at=us*size/1000
        ref=sum(PAPER[level])/194
        ref_at=ref*paper_size/1000
        products=sequence['levels'][int(level)//2]['products']
        times=[p['last_output']*ps/1e6 for p in products]
        mul_ats=[ring['eSlice']*x/1000 for x in times]
        best=min(r[-1] for r in bench[level]['rows'])
        mult=dict(cycles=[p['last_output'] for p in products],us=times,AT=mul_ats,
                  all_below_reference=max(mul_ats)<best,reference=best,
                  max_AT=max(mul_ats),max_AT_reduction=compare(max(mul_ats),best))
        ops={}
        for name,op in info['operations'].items():
            count=op['core']['mean']
            interval=(op['elapsed_without_stalls']['mean'])*ps/1e6
            ops[name]=dict(cycles=count,us=count*ps/1e6,max_us=op['core']['max']*ps/1e6,
                           interval_us=interval,commands_per_s=1e6/interval,commands_per_s_per_eSlice=1e6/interval/size)
        records[level]=dict(ops=ops,products=mult,cycles=cycles,us=us,AT=at,ports_us=host,
                            paper_us=ref,paper_AT=ref_at,time_reduction=compare(us,ref),
                            AT_reduction=compare(at,ref_at),ports_AT=host*size/1000,
                            ports_AT_reduction=compare(host*size/1000,ref_at))
    return records


def evaluate(args):
    tag=args.tag
    work=args.build/'physical'/tag
    materialize(tag,work,True)
    top=(work/'top').read_text().strip()
    hashes={}
    for line in (work/'sources.sha').read_text().splitlines():
        expected,name=line.split()
        require(digest(work/name)==expected,name)
        hashes[name]=expected
    require(set(["rtl/sources.f",*rtl_files(work)])<=set(hashes),'sources')
    require((work/'clock.xdc').read_bytes()==(HERE/'clock.xdc').read_bytes(),'clock constraints')
    for name in ['synth','route','speed']:
        log=(work/(name+'.log')).read_text()
        require(len(re.findall('^'+name.upper()+r'_COMPLETE(?: \d+)?$',log,re.M))==1 and
                not re.search(r'^ERROR:',log,re.M),name)
    speed=(work/'speed.log').read_text()
    ps=int(re.search(r'^SPEED_COMPLETE (\d+)$',speed,re.M)[1])
    sweep=[[int(p),round(float(w)*1000),round(float(h)*1000)]
           for p,w,h in re.findall(r'^TRIAL (\d+) (\S+) (\S+)$',speed,re.M)]
    require(sweep and sweep[-1][0]==ps and sweep[-1][1]>=15 and
            all(w<15 for _,w,h in sweep[:-1]) and all(h>=0 for _,w,h in sweep) and
            list(range(sweep[0][0],ps+1,25))==[p for p,w,h in sweep],'clock sweep')
    units,nets=utilization(work,top)
    initial=timing(work/'timing.rpt')
    checked=timing(work/'speed.rpt')
    placement=timing(work/'placement_target.rpt')
    guide=work/'guide'
    require(placement['period_ps']==(round(1000*float(guide.read_text())) if guide.exists() else 5000),
            'placement target')
    require(initial['period_ps']==5000 and initial['endpoints']==checked['endpoints'] and
            ps==checked['period_ps'] and ps%25==0 and checked['wns_ps']>=15 and
            min(checked['whs_ps'],checked['wpws_ps'])>=0 and checked['failures']==0,'closure')
    require((work/'physical.v').read_bytes().split(b'`timescale',1)[1]==
            (work/'speed.v').read_bytes().split(b'`timescale',1)[1],'speed netlist')
    if top=='hqc_tri_decode':
        info=json.loads((args.build/'codec/standalone/results.json').read_bytes())
        require(info['frames']==33 and info['equivalent'] and info['resets']==9,'decoder regression')
        require(info['netlist']==digest(work/'physical.v') and
                info['rtl_sha256']==materialize(tag,work,True),'decoder identity')
        require(all(digest(work/f)==digest(args.build/'physical/gamma'/f)
                    for f in rtl_files(work) if not f.endswith('/hqc_tri_decode.sv')),'decoder sources')
    else:
        info=gate.verify(args)
    qs={}
    for name in ('synth','route','speed'):
        qs[name]=[x for x in (work/(name+'.log')).read_text().splitlines()
                  if x.startswith('CRITICAL WARNING:')]
    if top=='hqc_tri_decode':
        levels={}
        for tier in ['1','3','5']:
            levels[tier]={}
            for pattern in ['gamma','tight']:
                r=info['timing'][pattern][tier]
                require(r['latency']==r['last_output']-r['first_input'] and
                        r['tail']==r['last_output']-r['last_input'],'cycle boundaries')
                us=r['latency']*ps/1e6
                levels[tier][pattern]=dict(**r,us=us,AT=us*units[top]['eSlice']/1000)
    elif top=='hqc_six_product':
        levels=ring_benchmark(args.build,tag,units,ps)
        trial=args.build/'ring'/('a' if tag=='ring' else 'b')
        for file in rtl_files(work):
            require(digest(work/file)==digest(trial/file),file)
        require(digest(trial/'tb_six.sv')==digest(ROOT/'ring/tb_six.sv'),'driver')
    else:
        levels=kem_benchmark(args.build,tag,units,ps)
    return dict(tag=tag,top=top,MHz=1e6/ps,units=units,levels=levels,initial=initial,
                checked=checked,routed=nets,gate=info,critical_warnings=qs,sweep=sweep,
                sources=hashes,receipts={p.name:digest(p) for p in sorted(work.iterdir())
                    if p.suffix in ('.log','.rpt','.sha','.v')})


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('tag')
    cli.add_argument('--build',type=Path,default=BUILD.parent)
    cli.add_argument('--source33',type=Path,default=ROOT.parent/'thirtythird')
    cli.add_argument('--data33',type=Path)
    cli.add_argument('--record',action='store_true')
    cli.add_argument('--output',type=Path)
    args=cli.parse_args()
    args.run=False
    result=evaluate(args)
    out=args.output or HERE/(args.tag+'.json')
    if args.record:
        with out.open('x') as stream:
            stream.write(dump(result))
    require(json.loads(out.read_text())==result,'report differs')
    print('PASS',result['tag'],result['MHz'],result['units'][result['top']])
    for level,vals in result['levels'].items():
        print(level,{k:v for k,v in vals.items() if k not in ('ops','products')})
