"""第 35 轮。对齐逐请求计时，并从同一版的实测时序和资源选择三档硬件。"""
import argparse
import csv
from pathlib import Path

from score import (PROTECTED, PAPER, BUILD, ROOT, R34, LEVELS, OPS, TAGS, PLACED, TOP, compare,
                   digest, dump, load, require)


def compare_traces():
    """原始日志复核由 verification/check.py 负责。这里只比较变体之间的语义和计拍。"""
    traces = {t: BUILD/'verification'/t/'fast/full/measurements.csv' for t in TAGS[1:]}
    hashes = {t: digest(p) for t,p in traces.items()}
    require(hashes['dual']==hashes['ram'], 'storage changed schedule')
    require(hashes['burst']==hashes['fused']==hashes['lut']==hashes['theta'], 'logic changed schedule')
    def read(name):
        with traces[name].open() as f:
            return list(csv.DictReader(f))
    old,new = read('ram'),read('burst')
    require(len(old)==len(new)==2100, 'cases')
    timing = {'first_output','core','elapsed','elapsed_without_stalls','output_stalls','saved_core'}
    for a,b in zip(old,new,strict=True):
        require(a.keys()==b.keys() and all(a[k]==b[k] for k in a.keys()-timing), 'request or sampler')
    return hashes


def changes(refs):
    """防止把其他模块或时钟策略的变化归于当前步骤。"""
    expected={
        'dual':['hqc_tri_support'],
        'ram':['hqc_tri_kem'],
        'burst':['hqc_tri_support'],
        'fused':['hqc_keccak_round'],
        'lut':['hqc_rs_inverse','hqc_tri_generator','hqc_tri_support'],
        'theta':['hqc_keccak_round'],
    }
    rows={}
    for tag in TAGS:
        now=load(refs[tag])['sources']
        if rows:
            require(now.keys()==old.keys(),tag+' file list')
            diff=sorted(Path(path).stem for path in now if now[path]!=old[path] and path not in ('guide','build.tcl'))
            require(diff==expected[tag],tag+' source changes')
        else:
            diff=[]
        guide=(BUILD/'physical'/tag/'guide').read_text()
        rows[tag]=dict(files=diff,guide_ns=float(guide),protected=tag in PROTECTED)
        old=now
    require(rows['fused']['guide_ns']==rows['lut']['guide_ns']==rows['theta']['guide_ns'], 'placement guide')
    return rows


def assemble():
    refs = {tag:ROOT/'physical'/f'{tag}.json' for tag in TAGS}
    for name in ('ring2','zeta','zhang-2026'):
        refs[name] = R34/'physical'/f'{name}.json'
    data = dict(evidence={k:digest(p) for k,p in refs.items()}, measurements=compare_traces(), changes=changes(refs))
    for tag in TAGS:
        report = load(refs[tag])
        require(report['tag']==tag and report['synthesis'][TOP]['DSP']==0,tag)
        row = dict(synth=report['synthesis'][TOP], estimate_ps=report['estimate']['wns_ps'])
        data[tag] = row
        if tag not in PLACED:
            continue
        u = report['units'][TOP]
        require(u['DSP']==0 and report['no_dsp']==['synth','route','speed'], 'DSP policy')
        row.update(routed=u, MHz=report['MHz'], checked=report['checked'], paths=report['paths'],
                   levels=report['levels'], units=report['units'],
                   eligible=(u['LUT']<=22702 and report['MHz']>=200))
    selectable = [t for t in PLACED if data[t]['eligible']]
    require(selectable,'no eligible implementation')
    winners = {l:min(selectable,key=lambda t:data[t]['levels'][l]['AT']) for l in LEVELS}
    tag = winners['1']
    data.update(selected=tag, per_level=winners)
    chosen = data[tag]
    for path,sha in load(refs[tag])['sources'].items():
        if path.startswith('rtl/'):
            require(digest(ROOT/path)==sha, 'publish selected RTL first: '+tag+' '+path)
    old = load(refs['zeta'])
    data['prior'] = dict(tag='zeta', MHz=old['MHz'], area=old['units'][TOP])
    for l,r in chosen['levels'].items():
        z = old['levels'][l]
        data['prior'][l] = dict(AT=z['AT'], us=z['us'], cycles=z['cycles'],
                               AT_reduction=compare(r['AT'],z['AT']),
                               time_reduction=compare(r['us'],z['us']))
    data['stress'] = {}
    for t in ('dual','burst'):
        s = load(ROOT/'sampler'/f'{t}.json')
        require(s['trials']==624 and s['rtl']==digest(ROOT/'candidates'/t/'hqc_tri_support.sv'),t)
        data['stress'][t] = s['levels']
    return data


def report(data):
    tag=data['selected']
    chosen=data[tag]
    lines=['# 第 35 轮整机结果', '',
           f'本轮发布 **{tag}**。按 0 DSP、布线后不超过 22,702 LUT、至少 200 MHz 筛选，再取 HQC‑1 核心 AT 最小的整机。'
           '三档均在同一份布线上运行。'+('各档单独排序也得到同一结果。' if len(set(data['per_level'].values()))==1
                            else '分档单独排序的首位依次为 '+'、'.join(data['per_level'].values())+'。'), '',
           '## 从综合到布线', '',
           '综合 WNS 取 5 ns 约束。布局目标可更紧，表中以 ns 计。右侧使用布线后重开检查点的内部单时钟结果，余量单位为 ps。'
           '未布线的实验只列综合数据。BRAM 按 36 Kb 块折算。','',
           '| 方案 | 综合 LUT | 综合 WNS | 布局目标 | 布线 LUT | FF | BRAM | DSP | eSlice | MHz | 建立 / 保持 / 脉宽余量 |',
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
    lines.extend(['','## 发布版与参考结果','',
        '相对降幅为正表示改善。zeta 是第 34 轮历史对照，使用 3 个 DSP。'
        '[Zhang 等表 IV](https://doi.org/10.1109/TVLSI.2026.3729873)时间由原文三项周期除以 194 MHz 复算，AT 直接取表列。'
        '本文用 HQC v5.1，主机提供随机输入。参数、接口和计时范围有差异，例如 HQC‑1 两类重量为 67/76，论文为 66/75。','',
        '| 档 | 表 IV µs | 表 IV AT | 延迟降幅 | AT 降幅 | zeta µs | zeta AT | 对 zeta 延迟降幅 | 对 zeta AT 降幅 |',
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
    lines.extend(['','独立采样器另测末尾集中重试和供数停顿。密钥采样压力例包含 257 次重复。'
        '这些拍数只覆盖采样器。整机耗时仍可能随种子和重试变化。','',
        '| 采样器 | 档 | 密钥平均拍数 | 密钥压力例 | 加密平均拍数 | 加密压力例 |',
        '|---|---:|---:|---:|---:|---:|'])
    for t,levels in data['stress'].items():
        for l,(key,enc) in levels.items():
            add(f"| {t} | {l} | {key['mean']:.2f} | {key['late']} | {enc['mean']:.2f} | {enc['late']} |")
    lines.extend(['','## 共享实例与关键路径','',
        '每行是实际层次。顶层已计入全部子模块，每个共享实例只计一次。','',
        '| 实例 | LUT | LUTRAM | FF | BRAM36 | DSP | eSlice |',
        '|---|---:|---:|---:|---:|---:|---:|'])
    for name in (TOP,'mul','sampler','sponge','code','rm','rs'):
        a=chosen['units'][name]
        add(f"| {name} | {a['LUT']} | {a['LUTRAM']} | {a['FF']} | {a['BRAM36']:g} | {a['DSP']} | {a['eSlice']} |")
    lines.extend(['','取每档第 0 组的七次真实环乘，从请求计到末字输出。按共享实例资源和整机时钟计算，'
                  '取其中最大 AT 与表 III 各行的原列及重算值分别严格比较。'
                  '不同任务会复用向量，独立完整装载基准另见第 34 轮 ring2。','',
                  '| 档 | 七次乘法拍数 | 最大 AT | 严格低于的参考行数 |',
                  '|---|---|---:|---:|'])
    for l,s in chosen['levels'].items():
        p=s['products']
        add(f"| {l} | {', '.join(map(str,p['cycles']))} | {p['max_AT']:.3f} | {len(p['passed'])}/{5 if l=='3' else 7} |")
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
