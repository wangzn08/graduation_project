"""逐档核对计拍，分开列出综合、独立布线与整机布线。"""
from pathlib import Path
import argparse
import csv
import json
import sys

ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'physical'))
from prepare import BUILD, materialize
from report import area, resource, timing, compare, digest, require, dump

TAGS=('alpha','beta','gamma','delta','epsilon','zeta')
FINAL=('gamma','delta','epsilon','zeta')
OPS=('keygen','encaps','decaps')
LEVELS=('1','3','5')
PUBLISHED_AT=(1283.80,3250.01,6369.97)


def load(path):
    return json.loads(path.read_bytes())


def product_comparison(reports):
    """用整数 eSlice·ps 与每行公布值、按统一面积公式复算值分别比较。"""
    specs=load(ROOT/'physical/zhang-2026.json')['table_III']
    checks={}
    for tag,report in reports.items():
        alone=tag in ('ring','ring2')
        unit=report['units']['hqc_six_product' if alone else 'mul']
        clock=report['checked']['period_ps']
        checks[tag]={}
        for level,spec in specs.items():
            r=report['levels'][level]
            if alone:
                require(r['weight']==spec['weight'],(tag,level))
            cycles=[r['cycles']] if alone else r['products']['cycles']
            require(len(cycles)==(1 if alone else 7),(tag,level))
            cost=max(cycles)*unit['eSlice']*clock
            records=[]
            for name,device,lut,ff,bram,mhz,count,at in spec['rows']:
                units=area(lut,ff,bram,0)
                records.append(dict(name=name,device=device,EqS=units,published=at,
                    recomputed=units*count/(1000*mhz),
                    below_published=cost<round(at*100)*10**7,
                    below_recomputed=cost*mhz<units*count*10**6))
            require(len(set(x['name'] for x in records))==len(records)==(5 if level=='3' else 7),level)
            checks[tag][level]=dict(cost_eSlice_ps=cost,rows=records,
                passes=sum(x['below_published'] and x['below_recomputed'] for x in records))
    return checks


def measure(args):
    data={}
    table={}
    for tag in TAGS:
        v=args.build/'verification'/tag
        p=args.build/'physical'/tag
        h=materialize(tag,p,True)
        receipt=load(v/'fast/receipt.json')
        require(h==receipt['rtl']==materialize(tag,v/'snapshot',True),tag)
        summary=v/'fast/full/summary.json'
        require(receipt['suites']['fast/full']==digest(summary),summary)
        results=load(summary)
        sheet=summary.parent/'measurements.csv'
        require(digest(sheet)==results['measurements'],sheet)
        rows=list(csv.DictReader(sheet.open()))
        require(len(rows)==2100 and results['total']==2100,tag)
        table[tag]=rows
        hier=(p/'synth_hier.rpt').read_text()
        area={name:resource(hier,name) for name in ('hqc_tri_kem','sampler','rs','sponge','rm','code')}
        data[tag]=dict(synthesis=area,summary=digest(summary),rtl=h,
                       wns_ps=timing(p/'synth_timing.rpt')['wns_ps'],
                       totals=[results['levels'][l]['core_total']['mean'] for l in LEVELS])
    for items in zip(*table.values(),strict=True):
        for field in ('level','case','op','stall','saved','checked','hits','retries','patches'):
            require(len({r[field] for r in items})==1,field)
        a,b,c,d,e,f=items
        idx=int(b['level'])//2
        cycles=lambda x:int(x['core'])
        require(cycles(c)-cycles(b)==(0 if b['op'] in OPS[:2] else (66,146,258)[idx]),'RS tail')
        if c['op']=='encaps':
            require(cycles(c)-cycles(d)==(149,225,297)[idx],'overlap')
        require(cycles(d)==cycles(e)==cycles(f),'address prefetch or Keccak')
    reports={tag:load(ROOT/f'physical/{tag}.json') for tag in ('ring','ring2',*FINAL)}
    data['products']=product_comparison(reports)
    baseline=load(args.source33/'physical/parallel.json')
    for tag in FINAL:
        report=reports[tag]
        target=report['units']['hqc_tri_kem']
        require(report['gate']['commands']==42 and report['checked']['wns_ps']>=15,tag)
        details=load(args.build/'verification'/tag/'fast/full/summary.json')['levels']
        data[tag]['decaps']={l:{op:v for op,v in details[l]['operations'].items() if op not in OPS[:2]}
                              for l in LEVELS}
        data[tag]['routed']=target
        data[tag]['MHz']=report['MHz']
        data[tag]['limits']=dict(lut=target['LUT']<=22702,exploration=report['MHz']>=200,
                clock=report['MHz']>=250,latency=report['levels']['1']['us']<=70,
                AT=report['levels']['1']['AT']<=550)
        for i,l in enumerate(LEVELS):
            r=report['levels'][l]
            require(r['cycles']==data[tag]['totals'][i],tag)
            r['published_AT']=PUBLISHED_AT[i]
            r['published_AT_reduction']=compare(r['AT'],r['published_AT'])
            r['relative_to_33']=compare(r['us'],baseline['levels'][l]['core_us']['mean'])
        data[tag]['levels']=report['levels']
    data['baseline']=baseline['units']['hqc_tri_kem']
    data['evidence']={tag:digest(ROOT/f'physical/{tag}.json') for tag in reports}
    return data,reports


def markdown(data,reports):
    lines=['# 第 34 轮实测结果','',
           '## 整机布线与时序','',
           'Vivado 2019.1 在 XC7A200T‑3 上进行 OOC 实现。每版的三档共用同一份布线。'
           '只约束内部单时钟，未约束板级 I/O 延时。布线后重开检查点，以 25 ps 步长复核建立、保持和脉宽。'
           '所有时间来自实际计拍乘以复核周期。','',
           '| 版本 | LUT | FF | BRAM36 | DSP | 实占 Slice | eSlice | MHz | 建立 / 保持 / 脉宽余量 ps |',
           '|---|---:|---:|---:|---:|---:|---:|---:|---:|']
    for tag in FINAL:
        r=data[tag]['routed']
        t=reports[tag]['checked']
        lines.append(f"| {tag} | {r['LUT']:,} | {r['FF']:,} | {r['BRAM36']:g} | {r['DSP']} | {r['Slice']:,} | "
                     f"{r['eSlice']:,} | {data[tag]['MHz']:.3f} | {t['wns_ps']} / {t['whs_ps']} / {t['wpws_ps']} |")
    lines+=['','共享单元面积按整机顶层计一次。B 为 BRAM36 数，BRAM18 折半。D 为 DSP 数。'
            '计算 eSlice 时取向上取整后的逻辑侧与触发器侧较大值。','',
            '~~~text','A = max(ceil((LUT + 848B + 538D) / 4), ceil((FF + 548B + 232D) / 8))',
            'AT = A × (KG + Encaps + Decaps 的总周期) / (1000 × MHz)','~~~','',
            '## 与 Zhang 表 IV 的对标','',
            '三项计算分别从末次输入握手到首次输出有效，计入所有内部等待，按每档 100 组平均。'
            '含接口列另加每次启动和全部输入、输出传输，扣除外部主动停顿。'
            '总计只取一次有效解封装。AT 单位为 eSlice·ms。降幅以论文表 IV 的原列为基准。','',
            '| 版本 | HQC | KG µs | Enc µs | Dec µs | 核心 µs | 含接口 µs | 延迟降幅 | AT | AT 降幅 | 含接口 AT |',
            '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    for i,l in enumerate(LEVELS):
        a=data['gamma']['levels'][l]
        lines.append(f"| Zhang | {l} | — | — | — | {a['paper_us']:.3f} | — | — | {PUBLISHED_AT[i]:.2f} | — | — |")
        for tag in FINAL:
            r=data[tag]['levels'][l]
            times=' | '.join(f"{r['ops'][op]['us']:.3f}" for op in OPS)
            lines.append(f"| {tag} | {l} | {times} | {r['us']:.3f} | {r['ports_us']:.3f} | "
                         f"{r['time_reduction']:.2f}% | {r['AT']:.2f} | {r['published_AT_reduction']:.2f}% | {r['ports_AT']:.2f} |")
    lines+=['','[Zhang 等，TVLSI 2026，表 IV](https://doi.org/10.1109/TVLSI.2026.3729873)给出 194 MHz、'
            '22,702 LUT、12,350 FF、18 BRAM、0 DSP、9,491.5 EqS。表中论文延迟用三项整数周期之和除以 194。'
            '论文 AT 直接取原文。物理报告另存按项目取整至 9,492 eSlice 重算的数值。'
            '论文与本项目的参数版本、接口和计时边界有差异，应视作工程对标。','',
            '## 分档计拍与连续请求','',
            '每格依次给出 KeyGen、Encaps、有效 Decaps。连续请求间隔包含启动、无停顿的端口传输及内部等待。'
            '吞吐按每秒请求数除以整机 eSlice。有效解封装与四种拒绝输入在同档同密钥下逐组同拍。'
            '密钥采样存在重试，跨密钥的周期数有差异。','',
            '| 版本 | HQC | 核心平均周期 | 无停顿启动间隔 µs | 每秒请求 / eSlice | 解封装最大 µs |',
            '|---|---:|---:|---:|---:|---:|']
    for tag in FINAL:
        for l in LEVELS:
            r=data[tag]['levels'][l]['ops']
            def show(key):
                return ' / '.join(f"{r[op][key]:.3f}" for op in OPS)
            lines.append(f"| {tag} | {l} | {show('cycles')} | {show('interval_us')} | "
                         f"{show('commands_per_s_per_eSlice')} | {r['decaps']['max_us']:.3f} |")
    lines+=['','## 拒绝与采样重试','',
            '四种拒绝分别翻转 u、v、salt 或 u 的尾字节填充位。列出每类 100 组的平均核心拍数。'
            '范围为有效解封装和四种拒绝的实测最小值至最大值。','',
            '| 版本 | HQC | 有效 | 改 u | 改 v | 改 salt | 改填充 | 范围 |',
            '|---|---:|---:|---:|---:|---:|---:|---:|']
    for tag in FINAL:
        for level in LEVELS:
            rows=data[tag]['decaps'][level]
            names=('decaps','invalid_u','invalid_v','invalid_salt','invalid_padding')
            samples=[rows[n] for n in names]
            require(all(s['count']==100 and s['core']==samples[0]['core'] for s in samples),tag)
            values=' | '.join(f"{s['core']['mean']:.2f}" for s in samples)
            lo,hi=samples[0]['core']['min'],samples[0]['core']['max']
            lines.append(f'| {tag} | {level} | {values} | {lo}–{hi} |')
    lines+=['','[独立采样压力测试](sampler/finish/README.md)在两组密钥支撑集各缺一项时连续送入 '
            '257 个重复候选。delta、epsilon、zeta 的采样器含供数停顿需要 7,329、7,718、8,056 拍。'
            '这些是单元压力测试，无法给出整机常数时间保证。']
    lines+=['','## 迭代对照','',
            '本表只比较综合资源和实际 RTL 计拍。前两版未布线，不能据此推算工作频率。'
            'RS 栏包括该实例的 LUTRAM 与 SRL。各版有多处改动，整机差值不能完全归因于某一项改动。','',
            '| 版本 | 总 LUT | FF | RS LUT | 采样 LUT | 综合 WNS ns | HQC‑1 拍 | HQC‑3 拍 | HQC‑5 拍 |',
            '|---|---:|---:|---:|---:|---:|---:|---:|---:|']
    for tag in TAGS:
        h=data[tag]['synthesis']
        top=h['hqc_tri_kem']
        count=' | '.join(f'{n:.2f}' for n in data[tag]['totals'])
        lines.append(f"| {tag} | {top['LUT']:,} | {top['FF']:,} | {h['rs']['LUT']} | {h['sampler']['LUT']} | "
                     f"{data[tag]['wns_ps']/1000:.3f} | {count} |")
    lines+=['','## 乘法器的两个测量边界','',
            '表 III 对应用同一份独立布线逐档加载 66、100、131 个支撑位置，位置和稠密字并行输入。'
            '计入配对、延拓、发射、拼接，测到最后一字有效。','',
            '| 独立版本 | LUT | FF | MHz | HQC‑1 AT | HQC‑3 AT | HQC‑5 AT |',
            '|---|---:|---:|---:|---:|---:|','| 表 III 最低值 | — | — | — | 29.21 | 85.01 | 178.20 |']
    for tag in ('ring','ring2'):
        r=reports[tag]
        a=r['units']['hqc_six_product']
        ats=' | '.join(f"{r['levels'][l]['AT']:.3f}" for l in LEVELS)
        lines.append(f"| {tag} | {a['LUT']} | {a['FF']} | {r['MHz']:.3f} | {ats} |")
    lines+=['','整机内部仅一份乘法器。下表按第 0 组向量跟踪该实例的七次完整交易，'
            '从接收启动到最后一字有效，包括等候 h 展开的时间。七列依次为密钥生成、封装 u/v、解封装重建、'
            '解密、重加密 u/v。权重是 v5.1 的 67/76、101/114、132/150。'
            '最大 AT 使用本版整机时钟和整机内乘法实例的层次资源，计入实际等待。','',
            '| 整机 | HQC | 乘法 LUT / FF | 七笔周期 | 最大 AT |',
            '|---|---:|---:|---:|---:|']
    for tag in FINAL:
        unit=reports[tag]['units']['mul']
        for l in LEVELS:
            r=data[tag]['levels'][l]['products']
            count=' / '.join(map(str,r['cycles']))
            lines.append(f"| {tag} | {l} | {unit['LUT']} / {unit['FF']} | {count} | {r['max_AT']:.3f} |")
    lines+=['','以整数 eSlice·ps 分别对比表 III 各行的原始 ATP 和统一公式重算值。'
            '两者均严格降低才记一次。表中未列 DSP，复算按 0 处理。整机取七笔中最慢一笔，权重和供数条件与独立测试不同。'
            '表内包含不同 FPGA 系列，数字只作对照。','',
            '| 乘法器所在实现 | HQC‑1 / 7 行 | HQC‑3 / 5 行 | HQC‑5 / 7 行 |',
            '|---|---:|---:|---:|']
    for tag,levels in data['products'].items():
        lines.append('| '+tag+' | '+' | '.join(str(levels[l]['passes']) for l in LEVELS)+' |')
    lines+=['','完整资源、时序路径、分项数据、网表验证记录与源文件摘要见 '
            '[gamma](physical/gamma.json)、[delta](physical/delta.json)、[epsilon](physical/epsilon.json)、[zeta](physical/zeta.json) 和 [汇总](results.json)。'
            '所有门级仿真均为布线网表功能仿真，未反标 SDF，未上板。','']
    return '\n'.join(lines)


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--build',type=Path,default=BUILD)
    cli.add_argument('--source33',type=Path,default=ROOT.parent/'thirtythird')
    cli.add_argument('--record',action='store_true')
    args=cli.parse_args()
    data,reports=measure(args)
    for name,text in [('results.json',dump(data)),('RESULTS.md',markdown(data,reports))]:
        dest=ROOT/name
        if args.record:
            with dest.open('x') as f:
                f.write(text)
        require(dest.read_text()==text,name)
    print('PASS all implementations, hardware and transaction totals')
