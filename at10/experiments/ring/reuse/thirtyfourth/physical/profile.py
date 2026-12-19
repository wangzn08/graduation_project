"""逐版检查关键路径、共享模块占用与 HQC-1 的时序预算。"""
from collections import Counter
from pathlib import Path
import argparse
import json
import re
from statistics import median

from report import digest, require, ROOT
from prepare import BUILD


def paths(work, report):
    path=work/'top25.rpt'
    require(digest(path)==report['receipts']['top25.rpt'], path)
    raw=path.read_text()
    def block(pin):
        parts=pin.split('/')
        return parts[0] if parts[0] in ('pke','sponge','sampler','joint','plan','mem','rm','rs') else 'top'
    sources=re.findall(r'^  Source:\s+(\S+)',raw,re.M)
    destinations=re.findall(r'^  Destination:\s+(\S+)',raw,re.M)
    delays=re.findall(r'^  Data Path Delay: +([.0-9]+)ns +\(logic +([.0-9]+)ns .*?route +([.0-9]+)ns ',raw,re.M)
    require(len(sources)==len(destinations)==len(delays)==25,path)
    require((sources[0],destinations[0])==(report['checked']['source'],report['checked']['destination']),path)
    pairs=Counter()
    fractions=[]
    for s,t,d in zip(sources,destinations,delays,strict=True):
        total,logic,route=map(float,d)
        require(abs(total-logic-route)<.003,d)
        pairs[block(s)+' → '+block(t)]+=1
        fractions.append(100*route/total)
    label='、'.join(f'{k} × {v}' for k,v in pairs.most_common())
    return f"| {work.name} | {label} | {fractions[0]:.1f}% | {median(fractions):.1f}% |"


def profile(build):
    tags=('gamma','delta','epsilon','zeta')
    stats={tag:json.loads((ROOT/f'physical/{tag}.json').read_bytes())
           for tag in (*tags,'ring2','decoder')}
    lines=['# 三档整机的时序与资源分解','',
           '## 布线决定了哪条路径最慢','',
           '按时序复核时 Vivado 给出的 25 条最慢建立路径统计起点与终点。'
           'top 包含顶层控制寄存器和接口缓存，pke 包含乘法和编解码。'
           '占比为布线延时除以数据路径延时，未计入时钟偏移与建立时间。'
           '这些路径可能共用寄存器，统计结果只用于定位本版瓶颈。','',
           '| 版本 | 起点 → 终点及条数 | 最慢路径布线占比 | 25 条占比中位数 |',
           '|---|---|---:|---:|']
    lines.extend(paths(build/'physical'/tag,r) for tag,r in stats.items())
    lines+=['','## 共享资源归属','',
            '从同一份整机层次报告取互不包含的实例。其余包括位图与密文读写控制、接口、'
            'FO 校验及收发器外层逻辑。每个共享实例只计一次，单元格是 LUT / FF。','',
            '| 版本 | 六库环乘 | 采样 | Keccak | 编码 | RM 译码 | RS 译码 | 其余 |',
            '|---|---:|---:|---:|---:|---:|---:|---:|']
    for tag in tags:
        units=stats[tag]['units']
        modules=['mul','sampler','sponge','code','rm','rs']
        counts=[' / '.join(str(units[name][k]) for k in ('LUT','FF')) for name in modules]
        rest={k:units['hqc_tri_kem'][k]-sum(units[n][k] for n in modules)
              for k in ('LUT','FF','BRAM36','DSP')}
        require(min(rest.values())>=0,tag)
        counts.append(f"{rest['LUT']} / {rest['FF']}")
        lines.append('| '+tag+' | '+' | '.join(counts)+' |')
        require(units['sampler']['DSP']==3 and rest['DSP']==0 and rest['BRAM36']==8 and
                units['sampler']['BRAM36']==4 and units['code']['BRAM36']==units['rs']['BRAM36']==.5,
                (tag,rest))
    lines+=['','每版顶层缓存占 8 个 BRAM36，采样器占 4 个 BRAM36 和 3 个 DSP。'
            '编码器和 RS 译码器各自使用一个 BRAM18。表中编码栏按 Vivado 的 code 实例统计。'
            '布局工具会把编码器使用的 8 个 RAM32X1D 与 6 个 RAM64M 提至上层。这种情况下，'
            '对应的 32 个存储 LUT 计入其余。网表中已逐项核对这些存储器的名称与归属。','',
            '## HQC‑1 的剩余预算','',
            '按 100 组输入的核心平均计拍，固定本版 eSlice 与算法顺序，倒推两项指标所需的最低频率。'
            '最后一列固定已复核的实际频率和面积，给出达到 AT 目标所需减少的周期数。'
            '这些是设计预算，不能视为新频率的实测结果。','',
            '| 版本 | 实测 MHz | 达到 70 µs 所需 MHz | 达到 550 eSlice·ms 所需 MHz | 还需节省的平均拍数 |',
            '|---|---:|---:|---:|---:|']
    for tag in tags:
        report=stats[tag]
        n=report['levels']['1']['cycles']
        f=report['MHz']
        size=report['units']['hqc_tri_kem']['eSlice']
        lines.append(f'| {tag} | {f:.3f} | {n/70:.3f} | {n*size/550000:.3f} | {max(0,n-550000*f/size):.2f} |')
    lines+=['','另有独立的 250 MHz 频率目标。改变一项设计后，面积、拍数和布线都可能变化，'
            '必须在同一份布线下重新评估三者。[返回整机实测](../RESULTS.md)','']
    return '\n'.join(lines)


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--build',type=Path,default=BUILD)
    cli.add_argument('--record',action='store_true')
    args=cli.parse_args()
    text=profile(args.build)
    dest=Path(__file__).with_name('PROFILE.md')
    if args.record:
        with dest.open('x') as f:
            f.write(text)
    require(dest.read_text()==text,'timing profile')
    print('PASS resource partition and 150 routed paths')
