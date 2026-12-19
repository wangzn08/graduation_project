"""复算同一份三档 KEM 布线的资源、时序和逐档计拍。"""
from math import ceil
from pathlib import Path
import argparse
import json
import re

import gate
from campaign import SRC, WORK, ARCHIVE, RESULT, LIST, RTL, digest, require

HERE, BUILD = gate.HERE, gate.BUILD
OUTPUT = HERE/('parallel.json' if gate.PARALLEL else 'results.json')
DOC = HERE/('PARALLEL.md' if gate.PARALLEL else 'RESULTS.md')
ALTERNATE = RESULT.with_name('parallel.json')
# Zhang 等，TVLSI 2026，表 IV。由论文给出的整数周期与 194 MHz 重算。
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


def utilization():
    hier=(BUILD/'area_hier.rpt').read_text()
    require('Vivado v.2019.1' in hier and '7a200tfbg484-3' in hier,'device')
    units=['hqc_tri_kem','pke','path','mul','sponge','sampler','rs','rm','code']
    rows={n:resource(hier,n) for n in units}
    flat=(BUILD/'area.rpt').read_text()
    def used(label):
        value,=set(re.findall(r'^\|\s*'+label+r'\*?\s*\|\s*([.\d]+)\s*\|',flat,re.M))
        return float(value)
    total=rows['hqc_tri_kem']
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


def receipts():
    originals=[HERE/'clock.xdc',LIST,*RTL]
    expected={('clock.xdc' if p.parent==HERE else str(p.relative_to(SRC))):digest(p) for p in originals}
    if gate.PARALLEL:
        expected['rtl/kem/hqc_tri_kem.sv']=digest(SRC/'overlap/rtl/kem/hqc_tri_kem.sv')
    require((BUILD/'sources.sha').read_text()==''.join(f'{h}  {k}\n' for k,h in expected.items()),'source list')
    require(digest(BUILD/'clock.xdc')==expected['clock.xdc'],'clock file')
    if not ARCHIVE:
        require(all(digest(BUILD/k)==v for k,v in expected.items()),'staged sources')
    metadata=json.loads(gate.RECEIPT.read_bytes())
    require(metadata==gate.verify(),'functional checks')
    logs={name:(BUILD/(name+'.log')).read_text(errors='replace') for name in ('synth','route','speed')}
    for name,text in logs.items():
        require(len(re.findall('^'+name.upper()+r'_COMPLETE(?: \d+)?$',text,re.M))==1 and
                not re.search(r'^ERROR:',text,re.M),name)
    warnings={n:[s for s in log.splitlines() if s.startswith('CRITICAL WARNING:')] for n,log in logs.items()}
    speed=logs['speed']
    ps=int(re.search(r'^SPEED_COMPLETE (\d+)$',speed,re.M)[1])
    sweep=[[int(p),round(float(w)*1000),round(float(h)*1000)]
           for p,w,h in re.findall(r'^TRIAL (\d+) (\S+) (\S+)$',speed,re.M)]
    require(sweep and sweep[-1][0]==ps and sweep[-1][1]>=15 and
            all(w<15 for _,w,h in sweep[:-1]) and all(h>=0 for _,w,h in sweep) and
            list(range(sweep[0][0],ps+1,25))==[p for p,w,h in sweep],'clock sweep')
    hashes={p.name:digest(p) for p in sorted(BUILD.iterdir()) if p.suffix in ('.log','.rpt','.sha','.xdc')}
    hashes.update({'gate/receipt.json':digest(gate.RECEIPT),'kat/hardware.json':digest(RESULT)})
    if not ARCHIVE:
        net,check=[(BUILD/p).read_bytes().split(b'`timescale',1) for p in ['physical.v','speed.v']]
        require(len(net)==len(check)==2 and net[1]==check[1], 'speed netlist changed')
        local={p:digest(BUILD/p) for p in ['synth.dcp','routed.dcp','speed.dcp','physical.v','speed.v']}
    else:
        local=json.loads(OUTPUT.read_bytes())['local_only']
    require(local['physical.v']==metadata['netlist'],'netlist binding')
    return sweep,hashes,local,warnings


def evaluate():
    sweep,hashes,local,warnings=receipts()
    units,routed=utilization()
    synthesis=timing(BUILD/'synth_timing.rpt')
    estimate=resource((BUILD/'synth_hier.rpt').read_text(),'hqc_tri_kem')
    mapped=timing(BUILD/'placement_target.rpt')
    require(synthesis['period_ps']==5000 and mapped['period_ps']==10000,'synth and place constraints')
    initial=timing(BUILD/'timing.rpt')
    checked=timing(BUILD/'speed.rpt')
    ps=checked['period_ps']
    require(initial['period_ps']==5000 and initial['endpoints']==checked['endpoints'] and
            ps%25==0 and ps==sweep[-1][0] and checked['wns_ps']>=15 and
            min(checked['whs_ps'],checked['wpws_ps'])>=0 and checked['failures']==0,'clock closure')
    kem=units['hqc_tri_kem']
    paper_area=area(22702,12350,18,0)
    rows={}
    samples=json.loads((ALTERNATE if gate.PARALLEL else RESULT).read_bytes())['levels']
    if gate.PARALLEL:
        hashes.update({f'overlap/run{i}':digest(gate.parallel_log(i)) for i in range(3)})
        hashes['kat/parallel.json']=digest(ALTERNATE)
        baseline=json.loads(RESULT.read_bytes())['levels']
        previous=json.loads((HERE/'results.json').read_bytes())
        hashes['base']=digest(HERE/'results.json')
    for level,record in samples.items():
        groups=record['operations']
        cycles=record['core_total']
        times={k:v*ps/1e6 for k,v in cycles.items()}
        tc=kem['eSlice']*times['mean']/1000
        compare=sum(PAPER[level])/194
        ref=paper_area*compare/1000
        ops={}
        for name,value in groups.items():
            interval=value['elapsed_without_stalls']['mean']
            rate=1e12/(ps*interval)
            ops[name]=dict(mean_core=value['core']['mean'],core_us=value['core']['mean']*ps/1e6,
                mean_interval=interval,rate_per_s=rate,rate_per_s_per_eSlice=rate/kem['eSlice'])
        rows[level]=dict(core_cycles=cycles,core_us=times,operations=ops,matched=record['matched_decaps'],
            AT_eSlice_ms=tc,AT_physical_Slice_ms=kem['Slice']*times['mean']/1000,
            paper=dict(cycles=PAPER[level],eSlice=paper_area,us=compare,AT_eSlice_ms=ref),
            latency_change_percent=100*(times['mean']/compare-1),at_change_percent=100*(tc/ref-1),
            equal_at_MHz=cycles['mean']*kem['eSlice']/(1000*ref))
        if gate.PARALLEL:
            bc=baseline[level]['core_total']['mean']
            bt=bc*previous['checked']['period_ps']/1e6
            ba=bt*previous['units']['hqc_tri_kem']['eSlice']/1000
            rows[level]['control']=dict(cycles=bc,us=bt,AT_eSlice_ms=ba,
                cycles_saved=bc-cycles['mean'],latency_change_percent=100*(times['mean']/bt-1),
                at_change_percent=100*(tc/ba-1))
    diagnostic=(BUILD/'synth.log').read_text()
    unmapped=sorted(set(re.findall(r'WARNING: \[Synth 8-6849\].*?RAM "([^"]+)"',diagnostic)))
    return dict(bram_warnings=unmapped,device='xc7a200tfbg484-3',MHz=1e6/ps,units=units,sweep=sweep,initial=initial,
                checked=checked,routed=routed,levels=rows,sha256=hashes,local_only=local,
                synth_resources=estimate,synthesis=synthesis,mapped=mapped,critical_warnings=warnings)


def markdown(data):
    s=data['checked']
    kem=data['units']['hqc_tri_kem']
    rows=data['levels']
    doc=['# 第 33 轮 · 单时钟三档 KEM 的物理结果','',
         f"Vivado 2019.1，{data['device']}，同一份布线。复核周期 {s['period_ps']/1000:.3f} ns，"
         f"{data['MHz']:.3f} MHz。建立、保持、脉宽裕量分别为 {s['wns_ps']}、{s['whs_ps']}、{s['wpws_ps']} ps。"
         f"完成 {data['routed']} 条可布线网络，{s['endpoints']} 个建立端点。整机实占 {kem['Slice']} 个 Slice。",
         '', '## 资源归属','',
         '| 实例 | LUT | FF | BRAM36 | DSP | eSlice |','|---|---:|---:|---:|---:|---:|']
    for name,u in data['units'].items():
        doc.append(f"| `{name}` | {u['LUT']} | {u['FF']} | {u['BRAM36']:g} | {u['DSP']} | {u['eSlice']} |")
    doc+=['','整机只用首行。收发器 `pke` 包含 `path`、`rs` 与 `rm`，其中 `path` 又包含 `mul` 和 `code`。'
          '同一个物理实例用于不同操作或档位时只计一次。',
          '','## 对照张等人的表 IV','',
          '每档按相同编号的密钥生成、封装与有效解封装相加，再对 100 组取平均。延迟从最后一字输入后算到第一字输出前。'
          '单独列出无背压时的接口开销。正差值表示本轮更高。论文与本轮版本、接口及计时边界存在差别。',
          '', '| 档位 | 核心总拍数范围 | 平均拍数 | 平均 µs | AT | 实占 AT | 论文 µs | 论文 AT | 延迟变化 | AT 变化 |',
          '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    for l,r in rows.items():
        c,p=r['core_cycles'],r['paper']
        doc.append(f"| HQC-{l} | {c['min']}–{c['max']} | {c['mean']:.2f} | {r['core_us']['mean']:.3f} "
                   f"| {r['AT_eSlice_ms']:.3f} | {r['AT_physical_Slice_ms']:.3f} | {p['us']:.3f} | {p['AT_eSlice_ms']:.3f} "
                   f"| {r['latency_change_percent']:+.2f}% | {r['at_change_percent']:+.2f}% |")
    doc+=['','论文整机为 22,702 LUT、12,350 FF、18 BRAM36、0 DSP、194 MHz。'
          '三档均按 [Zhang 等，TVLSI 2026，表 IV](https://doi.org/10.1109/TVLSI.2026.3729873) 的整数周期复算。'
          '统一采用 TC 2025 等效口径，B 表示 BRAM36，D 表示 DSP。'
          '`eSlice = max(ceil((LUT + 848B + 538D)/4), ceil((FF + 548B + 232D)/8))`。'
          '等效 AT 用 eSlice·ms，实占 AT 用 Slice·ms。','',
          '## 每种操作的 100 组均值','',
          '| 档位 | 路径 | 核心拍数 | 核心 µs | 含接口拍数 | 请求/s | 请求/(s·eSlice) |',
          '|---|---|---:|---:|---:|---:|---:|']
    for l,r in rows.items():
        for op,o in r['operations'].items():
            doc.append(f"| {l} | {op} | {o['mean_core']:.2f} | {o['core_us']:.3f} | {o['mean_interval']:.2f} "
                       f"| {o['rate_per_s']:.1f} | {o['rate_per_s_per_eSlice']:.3f} |")
    syn=data['synthesis']
    area_est=data['synth_resources']
    doc+=['','接口拍数包含一次启动、输入、内部计算和输出。扣除测试台主动插入的输入停顿和输出背压。'
          '请求率按串行连续发起、平均间隔和 OOC 时钟估算。每档 100 组中，四种拒绝与有效解封装核心计拍全部相同的组数依次为 '
          +'、'.join(str(r['matched']) for r in rows.values())+'。本次验证没有给出所有种子的执行时间上界。',
          '','## 时钟与验证边界','',
          f"5 ns 综合得到 {area_est['LUT']} LUT，其中 {area_est['LUTRAM']} LUT 用于存储。"
          f"估算建立裕量 {syn['wns_ps']} ps，最长路径从 `{syn['source']}` 到 `{syn['destination']}`，"
          f"仅逻辑延迟就有 {syn['logic_ns']:.3f} ns。两版以 10 ns 引导放置和布线，此时建立裕量为 {data['mapped']['wns_ps']} ps。"
          f"同一布线恢复 5 ns 后建立裕量为 {data['initial']['wns_ps']} ps，共 {data['initial']['failures']} 个违规端点。"
          '按 25 ps 步长搜索，要求建立裕量至少 15 ps，'
          '保持和脉宽不违例。重开检查点后复核，功能网表正文与原布线一致。没有多周期或伪路径例外。',
          '',f"最慢路径从 `{s['source']}` 到 `{s['destination']}`，逻辑 {s['logic_ns']:.3f} ns，走线 {s['route_ns']:.3f} ns。",
          '',f"OOC 边界有 {s['missing_input_delay']} 个输入与 {s['missing_output_delay']} 个输出未指定外部延迟。"
          '报告针对芯片内部路径。网表功能仿真使用官方向量 0、1，六组共 42 条操作，未回标 SDF。没有板级测试。',
          '', '归档保存报告与回执。网表和 DCP 只保留在工作区，离线复核读取其记录摘要，无法对这些二进制数据重新实现或重新仿真。']
    if gate.PARALLEL:
        doc[0]='# 第 33 轮 · 拒绝函数 J 与重加密重叠的布线对照'
        doc[2:2]=['本表与原版逐档配对，分别使用相同 100 组输入与各自的布线结果。'
                  '带仲裁和重启观测的专项试验另取其中 6 组。完整基线见[主表](RESULTS.md)。','']
        doc+=['','## 与原版配对比较','',
              '| 档位 | 原版平均拍数 | 节省拍数 | 原版 µs | 原版等效 AT | 延迟变化 | AT 变化 |',
              '|---|---:|---:|---:|---:|---:|---:|']
        for l,r in rows.items():
            c=r['control']
            doc.append(f"| {l} | {c['cycles']:.2f} | {c['cycles_saved']:.0f} | {c['us']:.3f} "
                       f"| {c['AT_eSlice_ms']:.3f} | {c['latency_change_percent']:+.2f}% "
                       f"| {c['at_change_percent']:+.2f}% |")
    thresholds='、'.join(f"{v['equal_at_MHz']:.3f}" for v in rows.values())
    doc+=['','## 资源和频率限制','',
          f"若各档平均周期数及当前物理实现的等效面积都保持不变，达到论文对应 AT 所需的频率依次为 {thresholds} MHz。"
          '仅用于反推目标。在插入寄存器或更换存储资源后，需要按新周期数和新面积重算。','',
          'Vivado 8-6849 警告涉及 '+ '、'.join(f"`{n}`" for n in data['bram_warnings'])+
          '。上述面积采用实际映射结果。参见[独立 RAM 写法对照](../memory/README.md)。']
    return '\n'.join(doc)+'\n'


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--record',action='store_true')
    opt=cli.parse_args()
    result=evaluate()
    doc=markdown(result)
    if opt.record and not ARCHIVE:
        for path,value in ((OUTPUT,json.dumps(result,indent=2,ensure_ascii=False)+'\n'),(DOC,doc)):
            if not path.exists():
                with path.open('x') as out:
                    out.write(value)
    require(json.loads(OUTPUT.read_bytes())==result and DOC.read_text()==doc,'physical receipts')
    print('PASS routed KEM',result['units']['hqc_tri_kem'],round(result['MHz'],3),'MHz')
    for level,r in result['levels'].items():
        print(level,round(r['core_us']['mean'],4),round(r['AT_eSlice_ms'],3))
