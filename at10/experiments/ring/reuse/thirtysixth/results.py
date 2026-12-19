"""第 36 轮。要求各候选命令逐笔一致，从完成独立布线的同一份三档硬件选择推荐版本。"""
import argparse
import csv
from pathlib import Path

from score import (PAPER, BUILD, ROOT, R34, LEVELS, OPS, TAGS, PLACED, TOP, compare,
                   digest, dump, load, require)
from physical.prepare import PRIOR


def compare_traces():
    paths={t:BUILD/'verification'/t/'fast/full/measurements.csv' for t in TAGS}
    hashes={t:digest(p) for t,p in paths.items()}
    require(hashes['lead']==load(PRIOR/'results.json')['measurements']['lut'],'prefetch scheduling')
    require(len({hashes[t] for t in TAGS[1:-1]})==1,'local implementation changed schedule')
    def read(name):
        with paths[name].open() as stream:
            return list(csv.DictReader(stream))
    before,after=read('lead'),read('retain')
    require(len(before)==len(after)==2100,'cases')
    timing={'first_output','core','elapsed','elapsed_without_stalls','output_stalls','saved_core'}
    for a,b in zip(before,after,strict=True):
        require(a.keys()==b.keys() and all(a[k]==b[k] for k in a.keys()-timing),'request or sampler')
        if a['op'] in OPS[:2]:
            require(a==b,'changed KeyGen or Encaps')
        else:
            require(int(b['core'])<int(a['core']),'no saving in Decaps')
    for a,b in zip(after,read('quarter'),strict=True):
        require(a.keys()==b.keys() and all(a[k]==b[k] for k in a.keys()-timing),'quarter input')
        delta=0 if a['op'] in OPS[:2] else {'1':38,'3':56,'5':74}[a['level']]
        require(int(a['core'])-int(b['core'])==delta,'quarter overlap')
    return hashes


def changes(refs):
    expected={
        'lead':['hqc_tri_kem'],
        'retain':['hqc_six_product','hqc_tri_kem','hqc_tri_pke','hqc_tri_receive','hqc_tri_support'],
        'codec':['hqc_rs_forward','hqc_tri_rm'],
        'ring':['hqc_six_fetch','hqc_six_product'],
        'pack':['hqc_tri_sponge'],
        'ahead':['hqc_tri_kem'],
        'quarter':['hqc_tri_kem','hqc_tri_support'],
    }
    rows={}
    old=load(refs['theta'])['sources']
    for tag in TAGS:
        now=load(refs[tag])['sources']
        require(now.keys()==old.keys(),tag+' file list')
        diff=sorted(Path(p).stem for p in now if now[p]!=old[p] and p not in ('guide','build.tcl'))
        require(diff==expected[tag],(tag,diff))
        if tag!='lead':
            require(now['build.tcl']==old['build.tcl'],'implementation script')
        guide=float((BUILD/'physical'/tag/'guide').read_text())
        require(guide==4.35,'placement guide')
        rows[tag]=dict(files=diff,guide_ns=guide)
        old=now
    return rows


def assemble():
    refs={tag:ROOT/'physical'/f'{tag}.json' for tag in TAGS}
    refs.update({tag:PRIOR/'physical'/f'{tag}.json' for tag in ('lut','theta')})
    refs['ring2']=R34/'physical/ring2.json'
    for name in ('solo','solo2'):
        refs[name]=ROOT/'standalone'/f'{name}.json'
    refs['zhang-2026']=R34/'physical/zhang-2026.json'
    data=dict(evidence={k:digest(p) for k,p in refs.items()}, measurements=compare_traces(), changes=changes(refs))
    for tag in ('lut', *TAGS):
        report=load(refs[tag])
        require(report['tag']==tag and report['synthesis'][TOP]['DSP']==0,tag)
        row=dict(synth=report['synthesis'][TOP],estimate_ps=report['estimate']['wns_ps'])
        data[tag]=row
        u=report['units'][TOP]
        require(u['DSP']==0 and report['no_dsp']==['synth','route','speed'],'DSP policy')
        row.update(routed=u,MHz=report['MHz'],checked=report['checked'],paths=report['paths'],
                   levels=report['levels'],units=report['units'],eligible=(u['LUT']<=22702 and report['MHz']>=200))
    selectable=[t for t in ('lut',*TAGS) if data[t]['eligible']]
    require(selectable,'no eligible implementation')
    winners={l:min(selectable,key=lambda t:data[t]['levels'][l]['AT']) for l in LEVELS}
    tag=winners['1']
    data.update(selected=tag,per_level=winners)
    chosen=data[tag]
    for path,sha in load(refs[tag])['sources'].items():
        if path.startswith('rtl/'):
            require(digest(ROOT/path)==sha,'publish selected RTL first '+tag+' '+path)
    old=data['lut']
    data['prior']=dict(tag='lut',MHz=old['MHz'],area=old['routed'])
    for l,r in chosen['levels'].items():
        z=old['levels'][l]
        data['prior'][l]=dict(AT=z['AT'],us=z['us'],cycles=z['cycles'],AT_reduction=compare(r['AT'],z['AT']),
                              time_reduction=compare(r['us'],z['us']))
    s=load(ROOT/'sampler/results.json')
    require(s['trials']==624 and s['resets']==2,'sampler')
    data['stress']=s['levels']
    quarter=ROOT/'candidates/quarter/results.json'
    data['evidence']['quarter_sampler']=digest(quarter)
    data['quarter_sampler']=load(quarter)['levels']
    require(list(data['quarter_sampler'])==list(LEVELS),'quarter levels')
    timeline=BUILD/'timeline/timeline.json'
    data['evidence']['timeline']=digest(timeline)
    data['timeline']=load(timeline)['levels']
    for l,t in data['timeline'].items():
        q=data['quarter_sampler'][l]
        ahead=q['quarter_to_half']
        require(q['committed']==(q['weight']+3)//4 and q['quarter_to_done']==2*(q['weight']-q['committed'])+1 and
                q['quarter_to_done']-ahead==data['stress'][l]['half_max'],'r1 lead')
        require(ahead=={'1':38,'3':56,'5':74}[l],'r1 cycles')
        require(t['saved']==sum(t['gain'].values())==t['lead']['core']-t['retain']['core'],'stage sum')
        diff=data['lead']['levels'][l]['cycles']-data['retain']['levels'][l]['cycles']
        require(abs(diff-(t['saved']-t['gain']['early_y']+data['stress'][l]['kat_y_mean']+1))<1e-7,
                'KAT schedule')
    for name in ('solo','solo2','ring2'):
        solo=load(refs[name])
        u=solo['units']['hqc_six_product']
        require(u['DSP']==u['BRAM36']==0,'standalone')
        data[name]=dict(area=u,MHz=solo['MHz'],levels=solo['levels'])
    # 选同一份独立布线。两份必须同时给出同样的实测周期，核对三档排序一致。
    best=min(('solo','solo2'),key=lambda t:data[t]['levels']['1']['AT'])
    for k in LEVELS:
        rows=[data[n]['levels'][k] for n in ('solo','solo2','ring2')]
        require(len({r['cycles'] for r in rows})==1 and
                data[best]['levels'][k]['AT']==min(r['AT'] for r in rows[:2]),'ring selection')
    data['standalone']=best
    return data


def report(data):
    tag=data['selected']
    chosen=data[tag]
    lines=['# 第 36 轮整机结果', '',
           f'本轮发布 **{tag}**。按 0 DSP、布线后不超过 22,702 LUT、至少 200 MHz 筛选，再取 HQC‑1 核心 AT 最小的整机。'
           '三档均在同一份布线上运行。'+('各档单独排序也得到同一结果。' if len(set(data['per_level'].values()))==1
                            else '分档单独排序的首位依次为 '+'、'.join(data['per_level'].values())+'。'), '',
           '## 从综合到布线', '',
           '综合 WNS 取 5 ns 约束。布局目标为 4.350 ns。右侧使用布线后重开检查点的内部单时钟结果，余量单位为 ps。'
           '七版布局目标一致。BRAM 按 36 Kb 块折算。','',
           '| 方案 | 综合 LUT | 综合 WNS (ps) | 布局目标 (ns) | 布线 LUT | FF | BRAM | DSP | eSlice | MHz | 建立 / 保持 / 脉宽余量 |',
           '|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|']
    add=lines.append
    for t in TAGS:
        r=data[t]
        base=f"| {t} | {r['synth']['LUT']:,} | {r['estimate_ps']} |"
        if t in PLACED:
            a,c=r['routed'],r['checked']
            add(base+f" {data['changes'][t]['guide_ns']:.3f} | {a['LUT']:,} | {a['FF']:,} | {a['BRAM36']:g} | {a['DSP']} | {a['eSlice']:,} | "
                f"{r['MHz']:.3f} | {c['wns_ps']} / {c['whs_ps']} / {c['wpws_ps']} |")
        else:
            add(base+' — | — | — | — | — | — | — | — |')
    lines.extend(['', '## 三档核心计时', '',
        '各档 100 组，每组计 KeyGen、Encaps、有效 Decaps 各一次。周期从末次输入握手后计到首次输出有效前，包含全部内部等待。'
        'AT 以 eSlice·ms 计。eSlice 取 (LUT + 848 × BRAM36) / 4 与 (FF + 548 × BRAM36) / 8 的较大者向上取整。','',
        '| 方案 | 档 | 平均拍数 | 核心 µs | 范围 µs | AT | 含端口 µs | 含端口 AT |',
        '|---|---:|---:|---:|---:|---:|---:|---:|'])
    for t in PLACED:
        for l,r in data[t]['levels'].items():
            add(f"| {t} | {l} | {r['cycles']:.2f} | {r['us']:.3f} | {r['min_us']:.3f}–{r['max_us']:.3f} "
                f"| {r['AT']:.2f} | {r['ports_us']:.3f} | {r['ports_AT']:.2f} |")
    lines.extend(['','## 单次解封装分段计拍','',
        '按相同第 0 组的控制边沿分割核心区间。表中五段降幅依次从核心起点、首乘启动、G 启动、'
        '重加密首乘启动及其结束开始。每拍仅计一次，负数表示该段增加的等待。','',
        '| 档 | lead | retain | 提前解密 | 解密与重建至 G | 至重加密 | 复用 h 首乘 | 尾段 | 总节省 |',
        '|---|---:|---:|---:|---:|---:|---:|---:|---:|'])
    for l,t in data['timeline'].items():
        cells=[l,t['lead']['core'],t['retain']['core']]
        cells.extend(t['gain'][k] for k in ('early_y','overlap','reenc_wait','resident','tail'))
        add('| '+' | '.join(map(str,[*cells,t['saved']]))+' |')
    lines.extend(['','quarter 进一步提前首乘。r1 完成 19、29、38 项时便开始读 r2。'
                  '相对 retain 到 ahead 的半程启动，每条解封装再省 38、56、74 拍，已逐条核对有效与拒绝操作。'
                  '重加密两项合计相对 lead 的节省变为 21、105、222 拍。'])
    lines.extend(['','## 发布版与参考结果','',
        '相对降幅为正表示改善。lut 是第 35 轮零 DSP 推荐实现。'
        '[Zhang 等表 IV](https://doi.org/10.1109/TVLSI.2026.3729873)时间由原文三项周期除以 194 MHz 复算，AT 直接取表列。'
        '本文用 HQC v5.1，主机提供随机输入。参数、接口和计时范围有差异，例如 HQC‑1 两类重量为 67/76，论文为 66/75。','',
        '| 档 | 表 IV µs | 表 IV AT | 延迟降幅 | AT 降幅 | lut µs | lut AT | 对 lut 延迟降幅 | 对 lut AT 降幅 |',
        '|---|---:|---:|---:|---:|---:|---:|---:|---:|'])
    for l,r in chosen['levels'].items():
        z=data['prior'][l]
        add(f"| {l} | {r['paper_us']:.3f} | {r['published_AT']:.2f} | {r['time_reduction']:.2f}% | "
            f"{r['published_AT_reduction']:.2f}% | {z['us']:.3f} | {z['AT']:.2f} | "
            f"{z['time_reduction']:.2f}% | {z['AT_reduction']:.2f}% |")
    lines.extend(['','## 启动间隔、拒绝与重试','',
        '论文分项 AT 由各操作周期与 9,491.5 EqS 推算。拒绝路径沿用有效解封装作为参考。同类请求间隔包括命令及全部 128 位端口传输，扣除外部主动停顿。吞吐按一条命令除以该间隔和整机 eSlice。'
        '四类异常输入分别修改 u、v、盐和填充位，每一组均与对应有效解封装同拍，表内合并展示。','',
        '| 档 | 操作 | 核心拍数 | 平均 µs | 最大 µs | 间隔 µs | 命令/s | 命令/s/eSlice | 核心 AT | 占论文同项 |',
        '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|'])
    for l,r in chosen['levels'].items():
        for op in OPS:
            s=r['ops'][op]
            at=s['us']*chosen['routed']['eSlice']/1000
            paper_at=PAPER[l][OPS.index(op)]*9491.5/194000
            label=op if op!='decaps' else 'decaps 与四类拒绝'
            add(f"| {l} | {label} | {s['cycles']:.2f} | {s['us']:.3f} | {s['max_us']:.3f} | "
                f"{s['interval_us']:.3f} | {1e6/s['interval_us']:,.1f} | {s['commands_per_s_per_eSlice']:.3f} | "
                f"{at:.2f} | {100*at/paper_at:.2f}% |")
    lines.extend(['','独立采样器逐拍检查提前读。y 形成后可先做解密，x 的补抽仍继续。'
        '密钥压力例在 x 尾部集中重复 257 次。此处列出 retain 半程基线，quarter 的提前量见前表。以下间隔取自实测，重试没有理论上限。','',
        '| 档 | y 就绪到完成平均拍数 | 压力例 | x 重试时正确读回 y | r1 半程到完成拍数 |',
        '|---|---:|---:|---:|---:|'])
    for l,s in data['stress'].items():
        require(s['half_min']==s['half_max']==s['r1_weight']+1,'schedule')
        add(f"| {l} | {s['kat_y_mean']:.2f} | {s['late_y']} | {s['x_retry_reads']} | {s['half_min']} |")
    lines.extend(['','## 共享实例与关键路径','',
        '每行是实际层次。顶层已计入全部子模块，每个共享实例只计一次。'
        f"编码器共 32 LUTRAM，其中 {chosen['units']['(pke)']['LUTRAM']} 个上提到 (pke) 层，未重复加到 code 行。"
        '','',
        '| 实例 | LUT | LUTRAM | FF | BRAM36 | DSP | eSlice |',
        '|---|---:|---:|---:|---:|---:|---:|'])
    for name in (TOP,'mul','sampler','sponge','code','rm','rs'):
        a=chosen['units'][name]
        add(f"| {name} | {a['LUT']} | {a['LUTRAM']} | {a['FF']} | {a['BRAM36']:g} | {a['DSP']} | {a['eSlice']} |")
    lines.extend(['','取每档第 0 组的七次真实环乘，从请求计到末字输出。按共享实例资源和整机时钟计算，'
                  '取其中最大 AT 与表 III 各行的原列及重算值分别严格比较。'
                  '' + ('第 4、5 笔分别为解密和重建公钥，第 6 笔复用 h。' if tag not in ('lut','lead') else
                  '第 4、5 笔分别为重建公钥和解密。') + '独立完整装载基准另列。','',
                  '| 档 | 七次乘法拍数 | 最大 AT | 严格低于的参考行数 |',
                  '|---|---|---:|---:|'])
    for l,s in chosen['levels'].items():
        p=s['products']
        add(f"| {l} | {', '.join(map(str,p['cycles']))} | {p['max_AT']:.3f} | {len(p['passed'])}/{5 if l=='3' else 7} |")
    best=data['standalone']
    solo=data[best]
    a=solo['area']
    lines.extend(['','## 独立环乘与表 III','',
        f"本轮独立环乘取 {best}，使用 ring、pack、ahead、quarter 的四个乘法器文件。{a['LUT']:,} LUT、{a['FF']:,} FF、"
        f"{a['BRAM36']:g} BRAM、{a['DSP']} DSP、{a['eSlice']:,} eSlice，三档共用 {solo['MHz']:.3f} MHz。"
        '每档用原文重量，从启动到末字有效，稠密字与位置并行完整装载。','',
        '| 档 | 重量 | 拍数 | µs | AT | 表 III 最小 AT | 相对降幅 |',
        '|---|---:|---:|---:|---:|---:|---:|'])
    for l,p in solo['levels'].items():
        add(f"| {l} | {p['weight']} | {p['cycles']} | {p['us']:.3f} | {p['AT']:.3f} | "
            f"{p['best']:.3f} | {compare(p['AT'],p['best']):.2f}% |")
    lines.extend(['','两次布局的 RTL 相同，均用同一布线覆盖三档。从两次结果里选择各档 AT 都较低的一次。'
        '第 34 轮 ring2 单列为历史基准，未参与本轮选择。','',
        '| 独立版 | 目标 ns | LUT | FF | MHz | eSlice | HQC‑1 AT | HQC‑3 AT | HQC‑5 AT |',
        '|---|---:|---:|---:|---:|---:|---:|---:|---:|'])
    for name,period in [('ring2',3.500),('solo',3.500),('solo2',3.350)]:
        r=data[name]
        a=r['area']
        add(f"| {name} | {period:.3f} | {a['LUT']:,} | {a['FF']:,} | {r['MHz']:.3f} | {a['eSlice']:,} | "
            +' | '.join(f"{r['levels'][l]['AT']:.3f}" for l in LEVELS)+' |')
    lines.extend(['','## 布线后关键路径',''])
    for t in PLACED:
        r=data[t]
        c=r['checked']
        add('')
        add(f"**{t}** 的最差建立路径从 {c['source']} 到 {c['destination']}。"
            f"逻辑 {c['logic_ns']:.3f} ns，布线 {c['route_ns']:.3f} ns。前 25 条路径分布为 "+
            '、'.join(f'{k} 共 {n} 条' for k,n in r['paths'].items())+'。')
    lines.extend(['','以上为 Vivado 2019.1、XC7A200T‑3 的 OOC 内部时序，未约束板级输入输出延迟。'
                  '布线后网表做了功能仿真，未反标 SDF。',''])
    return '\n'.join(lines)


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--record',action='store_true')
    args=cli.parse_args()
    data=assemble()
    for name,text in [('results.json',dump(data)), ('RESULTS.md',report(data))]:
        path=ROOT/name
        if args.record:
            with path.open('x') as out:
                out.write(text)
        require(path.read_text()==text,name)
    print('PASS',data['selected'],data['per_level'])
