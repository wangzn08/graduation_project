"""从已核对的第 36 轮布线报告生成可独立打开的中文对照页。"""
import argparse
from hashlib import sha256
import json
from math import isclose
from pathlib import Path

ROOT = Path(__file__).resolve().parent
TAGS = ('lut', 'lead', 'retain', 'codec', 'ring', 'pack', 'ahead', 'quarter')
OPS = ('keygen', 'encaps', 'decaps')
# Zhang 等，TVLSI 2026，表 IV 的整数周期。各项 AT 按原文 EqS 推算。
EDGES = {'1': (4767, 9112, 12361), '3': (11173, 23548, 31707), '5': (21783, 45650, 62765)}


def require(ok, field):
    if not ok:
        raise ValueError(f'数据不一致，检查 {field}')


def dataset():
    raw = (ROOT/'results.json').read_bytes()
    src = json.loads(raw)
    paper, designs = {}, []
    best = src['standalone']
    require(best in ('solo','solo2'),best)
    for tag in (*TAGS, best):
        base = ROOT.parent/'thirtyfifth' if tag=='lut' else ROOT
        buf = (base/('standalone' if tag==best else 'physical')/f'{tag}.json').read_bytes()
        report = json.loads(buf)
        require(report['tag'] == tag and src['evidence'][tag] == sha256(buf).hexdigest(), tag)
        if tag == best:
            ring = dict(tag=tag,area=report['units']['hqc_six_product'], mhz=report['MHz'],
                        levels=report['levels'])
            continue
        item = src[tag]
        size = report['units']['hqc_tri_kem']
        require(size['DSP']==0 and size == item['routed'] and report['MHz'] == item['MHz'], tag)
        levels = {}
        for level, cycles in EDGES.items():
            r = item['levels'][level]
            require(all(r[k] == v for k, v in report['levels'][level].items()), tag+level)
            ref = dict(us=r['paper_us'], at=r['published_AT'],
                       ops=[count*9491.5/194000 for count in cycles])
            require(isclose(ref['us'], sum(cycles)/194) and paper.setdefault(level, ref) == ref, level)
            row = {}
            for name, prefix, key in [('core', '', 'us'), ('ports', 'ports_', 'interval_us')]:
                us, at = r[prefix+'us'], r[prefix+'AT']
                ops = [r['ops'][op][key] for op in OPS]
                require(isclose(sum(ops), us) and isclose(at, us*size['eSlice']/1000), tag+level+name)
                row[name] = dict(us=us, at=at, ops=ops)
            row['cycles'] = r['products']['cycles']
            levels[level] = row
        designs.append(dict(tag=tag, area=size, mhz=item['MHz'], levels=levels))
    return dict(quarter=src['quarter_sampler'],designs=designs, paper=paper, ring=ring, timeline=src['timeline'], hash=sha256(raw).hexdigest())


PAGE = r'''<!doctype html>
<html lang="zh-CN">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>HQC 三档硬件对照 · 第 36 轮</title>
<style>
:root{--ink:#142e44;--muted:#51677a;--line:#dbe3e7;--teal:#006e65;--mist:#e6f6f2;--rust:#a64019;--blue:#295bb1}
*{box-sizing:border-box}
body{margin:0;background:#f2f5f6;color:var(--ink);font:14px/1.55 Inter,"Segoe UI",Arial,"PingFang SC","Microsoft YaHei","Noto Sans CJK SC","WenQuanYi Micro Hei",sans-serif;font-variant-numeric:tabular-nums}
main{width:min(1240px,95%);margin:auto;padding:22px 0}
h1,h2,h3,p{margin:0}
h1{font-size:clamp(23px,2.2vw,32px);letter-spacing:-.02em}
h2{font-size:18px}h3{font-size:16px}
a{color:var(--blue);text-underline-offset:3px}
header,.flex,.tools,.brand,.switch,.meter{display:flex;align-items:center;gap:10px}
header,.flex,.tools{justify-content:space-between;flex-wrap:wrap}
header{margin-bottom:16px}
small,.sub,th,footer{font-size:13px;color:var(--muted)}
.brand svg{width:40px;color:var(--teal)}
button{font:inherit;color:inherit;cursor:pointer;border:0;background:none;padding:0;border-radius:6px}
button:focus-visible,summary:focus-visible{outline:3px solid #d47c07;outline-offset:2px}
.switch{gap:4px;background:#dfe7ea;padding:4px;border-radius:10px}
.switch button{padding:5px 13px;font-weight:600}
.switch button[aria-pressed=true]{background:var(--ink);color:white}
.switch button:hover:not([aria-pressed=true]){background:#f0f5f6}
#scope{margin:0 0 15px}
.grid{display:grid;grid-template-columns:minmax(0,1.95fr) minmax(334px,1fr);gap:16px}
section{background:white;border:1px solid var(--line);border-radius:14px;padding:18px 21px;min-width:0}
.pill{font-size:12px;padding:3px 8px;border-radius:5px;font-weight:600;background:var(--mist);color:var(--teal)}
.blue{color:var(--blue);background:#eaf0fc}
.lead{font-size:15px;margin:7px 0 10px}
strong{color:var(--teal)}.warn{color:var(--rust)}
.scroll{overflow-x:auto}
table{width:100%;border-spacing:0;white-space:nowrap;text-align:right;font-size:14px}
th,td{padding:9px 6px;border-bottom:1px solid var(--line)}
th{font-weight:500}
th:first-child,td:first-child{text-align:left}
td:first-child,td:last-child{font-weight:600}
tbody tr:last-child td{border-bottom:0}
.choices tr{cursor:pointer}
.choices tr:hover td{background:#edf2fb}
.chosen{background:var(--mist)}
.chosen td:first-child{box-shadow:inset 3px 0 var(--teal)}
.choices button{font-weight:bold;color:var(--blue);text-decoration:underline dotted;text-underline-offset:4px;padding:0 3px}
.ref{color:var(--muted);background:#f5f7f9}
.metric{font-weight:700}
.delta{color:var(--teal)}
.meter{gap:8px;justify-content:end}
.track{display:block;background:#edf1f5;height:7px;border-radius:3px;overflow:hidden}
.track i{display:block;background:var(--teal);height:100%}
.meter .track{flex:1;min-width:36px}.meter b{min-width:67px}
.ref i{background:#8897a5}
#ring .track{margin:4px 0 10px;height:10px}
#ring .track i{background:var(--blue)}
#ring .track.base i{background:#91a1b6}
#ring .metric{font-size:18px}
.stats{display:grid;grid-template-columns:repeat(3,1fr);gap:8px 12px;margin:14px 0;padding:11px 0;border-block:1px solid var(--line)}
.stats b{display:block;font-size:17px}
#detail{margin-top:16px;padding:0;overflow:hidden}
.strip{background:#17364c;color:white;padding:14px 21px}
.strip small{color:#d1e3ee}
.strip button{color:white;border:1px solid #91aab9;padding:4px 10px;font-size:13px}
.strip button:hover{background:#315369}
.pair{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:28px;padding:16px 21px 10px}
.pair>div{min-width:0}
.rule{padding:0 21px 13px}
footer{padding:13px 4px}
details{padding:7px 0}
summary{color:var(--ink);font-weight:600;cursor:pointer}
details p{margin-top:6px}
#proof{overflow-wrap:anywhere}
@media(max-width:1080px){main{width:97%}.grid{grid-template-columns:minmax(0,1.9fr) minmax(290px,1fr)}section{padding:15px 13px}td,th{padding:8px 4px}.meter .track{display:none}.pair{gap:16px}.meter b{min-width:0}}
@media(max-width:940px){.grid,.pair{grid-template-columns:1fr}.tools{justify-content:flex-start}.stats{grid-template-columns:repeat(6,1fr)}.meter .track{display:block}.pair{padding:14px}}
@media(max-width:620px){main{width:94%;padding-top:15px}header{gap:12px}.switch button{padding:5px 10px}.brand svg{width:32px}.tools{gap:6px}.stats{grid-template-columns:repeat(3,1fr)}.strip,.rule{padding:10px 14px}.strip h2{font-size:15px}.strip small{font-size:12px}.meter .track{display:none}table{font-size:13px}.optional{display:none}.choices button{padding:1px 3px}.scroll table{min-width:315px}td,th{padding:8px 3px}.lead{font-size:14px}h2{font-size:17px}}
@media print{body{background:white}main{width:100%}.grid,.pair{display:block}section,.pair>div{break-inside:avoid;margin-bottom:8px}.strip,.strip small{background:white;color:#123}.strip button,.tools{display:none}}
#schedule{margin-top:16px}
.phase{display:grid;grid-template-columns:54px minmax(150px,1fr) 90px;align-items:center;gap:9px;margin:.6em 0}
.phase b{text-align:right}
.flow{display:flex;background:#edf2f5;border-radius:4px;overflow:hidden;height:22px}
.flow span{display:block}
.legend{display:flex;gap:6px 20px;flex-wrap:wrap;padding-top:6px}
.legend i{display:inline-block;width:10px;height:10px;border-radius:2px;margin-right:6px}
</style>
<main>
<header>
<div class="brand"><svg viewBox="0 0 40 40" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="3.5">
<path d="M3 14V7h12l10 10h12v-7M3 23v-7h10l10 10h14v-5M3 32v-7h9l10 10h15v-5"/></svg>
<div><small>第 36 轮　/　HQC v5.1　/　XC7A200T-3　/　0 DSP</small><h1>零 DSP 三档整机与环乘实测</h1></div></div>
<div class="tools">
<div class="switch" role="group" aria-label="安全档位"><button data-level="1">HQC-1</button><button data-level="3">HQC-3</button><button data-level="5">HQC-5</button></div>
<div class="switch" role="group" aria-label="整机计时口径"><button data-mode="core">核心</button><button data-mode="ports">含端口</button></div>
</div></header>
<noscript>请使用支持 JavaScript 的浏览器打开本页。</noscript>
<p id="scope" class="sub"></p>
<div class="grid">
<section><div class="flex"><h2 id="kem"></h2><span class="pill">表 IV · AT 单位 eSlice·ms</span></div>
<div id="decision" class="lead" role="status"></div>
<div class="scroll"><table aria-label="整机版次比较">
<thead><tr><th>版次</th><th class="optional">LUT</th><th class="optional">MHz</th><th>耗时 µs</th><th>总 AT</th><th>较表 IV</th><th>筛选</th></tr></thead>
<tbody id="rows" class="choices"></tbody><tbody id="baseline"></tbody>
</table></div>
<p class="sub">lut 为上轮推荐。lead 从上轮 theta 开始，后续六版逐项叠加。按 DSP = 0、LUT ≤ 22,702 且频率 ≥ 200 MHz 筛选，再取当前档三项合计 AT 最小值。点击版次查看同一布线的三档数据。</p>
</section>
<section><div class="flex"><h2 id="soloTitle">独立环乘</h2><span class="pill blue">表 III · 单次</span></div>
<div id="ring"></div>
<p class="sub">与 ring、pack、ahead、quarter 共用乘法器源码，独立布线。支撑位置与稠密字并行输入，从启动到末字有效。切换整机计时口径不改变独立环乘结果。</p>
</section></div>
<section id="detail">
<div class="strip flex"><div id="identity"></div><button type="button" id="reset">跟随本档优选</button></div>
<div class="pair"><div><h3>同版三档 · 每档三项合计</h3><div id="tiers" class="scroll"></div></div>
<div><h3 id="opTitle"></h3><div id="ops" class="scroll"></div></div></div>
<p class="sub rule">表 IV 仅列总 AT。各项参考 AT 按论文周期 × 9,491.5 EqS ÷ 194,000 推算。总值直接取论文原列，存在取整差异。</p>
</section>
<section id="schedule">
<div class="flex"><h2 id="phaseTitle">解封装计拍</h2><span class="pill blue">第 0 组 · 有效密文</span></div>
<div id="phasePlot"></div>
<p id="phaseInfo" class="sub"></p>
</section>
<footer>
<p>AT 单位为 eSlice·ms，越低越好。每档取 100 组均值。论文与本项目的版本、接口和计时边界有差异，百分比仅作工程参考。</p>
<details><summary>查看计时、整机内乘法与验证范围</summary>
<p id="trace"></p>
<p>每版三档共用一份布线。AT = eSlice × 耗时（µs）÷ 1,000。B 为 BRAM36 等效块，D 为 DSP 个数。eSlice 取 (LUT + 848B + 538D) / 4 和 (FF + 548B + 232D) / 8 中较大者向上取整。实占 Slice 单列。</p>
<p>Vivado 2019.1 仅约束 OOC 内部单时钟。计拍乘复核周期得到延迟。未约束板级 I/O，门级功能仿真未做 SDF 反标，未上板。仅比较完成布线的整机版次。</p>
<p id="proof"></p></details>
<a href="https://doi.org/10.1109/TVLSI.2026.3729873" target="_blank" rel="noopener noreferrer">Zhang 等 · TVLSI 2026 · 表 III 与表 IV ↗</a>
</footer></main>
<script>
const db=__DATA__;
const byId=id=>document.getElementById(id);
const show=(id,html)=>byId(id).innerHTML=html;
const fmt=(x,n=2)=>x.toLocaleString("en-US",{minimumFractionDigits:n,maximumFractionDigits:n});
const diff=(x,ref)=>`<span class="${x<=ref?'delta':'warn'}">${x===ref?'':x<ref?'−':'+'}${fmt(Math.abs(x/ref-1)*100)}%</span>`;
const reasons=d=>[d.area.DSP!==0?'含 DSP':'',d.area.LUT>22702?'LUT 超限':'',d.mhz<200?'频率低':''].filter(Boolean);
const bar=(x,cap,extra='')=>`<span class="track ${extra}" aria-hidden="true"><i style="width:${100*x/cap}%"></i></span>`;
const table=(first,ref,body)=>`<table><thead><tr><th>${first}</th><th>耗时 µs</th><th>本版 AT</th><th>${ref}</th><th>较参考</th></tr></thead><tbody>${body}</tbody></table>`;
const line=(name,us,at,ref,highlight=false)=>`<tr class="${highlight?'chosen':''}"><td>${name}</td><td>${fmt(us,3)}</td><td>${fmt(at)}</td><td>${fmt(ref)}</td><td>${diff(at,ref)}</td></tr>`;
let level='1', mode='core', pinned='';
function render(){
    const ref=db.paper[level], core=mode==='core', scope=core?'核心':'含端口';
    const at=d=>d.levels[level][mode].at;
    const fits=db.designs.filter(d=>!reasons(d).length).sort((a,b)=>at(a)-at(b));
    const best=fits[0], chosen=db.designs.find(d=>d.tag===pinned)||best||db.designs[0];
    const cap=Math.max(ref.at,...db.designs.map(at));
    document.querySelectorAll('[data-level]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.level===level));
    document.querySelectorAll('[data-mode]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.mode===mode));
    byId('scope').textContent=core?'核心计时从末次输入握手后至首次输出有效前，含内部等待。每档各计一次 KeyGen、Encaps 与有效 Decaps。':
        '含端口计时包括启动、传输和内部等待，扣除外部主动停顿。表 IV 未提供同口径端口数据，仍显示原文参考值。';
    byId('kem').textContent=`HQC-${level} 整机 · ${scope}`;
    show('decision',best?`<strong>本档优选 ${best.tag}</strong>　总 AT ${fmt(at(best))}　较表 IV ${diff(at(best),ref.at)}`:
         '<b class="warn">无版次同时满足面积与频率要求，暂不推荐。</b>');
    show('rows',db.designs.map(d=>{
        const status=reasons(d).join('、') || (d===best?'优选':'通过');
        return `<tr data-tag="${d.tag}" class="${d===chosen?'chosen':''}"><td><button aria-pressed="${d===chosen}">${d.tag}</button></td>
        <td class="optional">${fmt(d.area.LUT,0)}</td><td class="optional">${fmt(d.mhz,3)}</td>
        <td>${fmt(d.levels[level][mode].us,3)}</td><td><span class="meter">${bar(at(d),cap)}<b>${fmt(at(d))}</b></span></td>
        <td>${diff(at(d),ref.at)}</td><td class="${reasons(d).length?'warn':'delta'}">${status}</td></tr>`;
    }).join(''));
    show('baseline',`<tr class="ref"><td>Zhang IV</td><td class="optional">22,702</td><td class="optional">194</td>
    <td>${fmt(ref.us,3)}</td><td><span class="meter">${bar(ref.at,cap)}<b>${fmt(ref.at)}</b></span></td><td>—</td><td>参考</td></tr>`);
    const tm=db.timeline[level];
    const labels=[['early_y','首次环乘前','#67859a'],['overlap','前两乘至 G','#2856a2'],['reenc_wait','G 至重加密','#d19527'],['resident','重加密首乘','#077569'],['tail','尾段','#83bcb8']];
    byId('phaseTitle').textContent='HQC-'+level+' 解封装 · lead → retain 节省 '+fmt(tm.saved,0)+' 拍';
    show('phasePlot',['lead','retain'].map(name=>{
        const row=tm[name];
        const cells=labels.map(([k,label,color])=>`<span title="${label} ${row.phases[k]} 拍" style="width:${100*row.phases[k]/tm.lead.core}%;background:${color}"></span>`).join('');
        return `<div class="phase"><strong>${name}</strong><div class="flow">${cells}</div><b>${fmt(row.core,0)} 拍</b></div>`;
    }).join('')+'<div class="legend">'+labels.map(([k,label,color])=>
        `<span><i style="background:${color}"></i>${label}　${tm.gain[k]<0?'增加':'节省'} ${Math.abs(tm.gain[k])} 拍</span>`).join('')+'</div>');
    const net=tm.gain.resident+tm.gain.reenc_wait, earlier=db.quarter[level].quarter_to_half;
    byId('phaseInfo').textContent=`两行共用核心周期刻度。retain 先解密，RS 译码尾段与重建公钥所需的 h 展开并行。复用 h 省下 ${tm.gain.resident} 拍，同时为了等位图就绪，首乘推迟 ${-tm.gain.reenc_wait} 拍。两项合计${net<0?'增加':'节省'} ${Math.abs(net)} 拍。quarter 在此基础上再提前 ${earlier} 拍，重加密两项合计净省 ${net+earlier} 拍。`;
    const r=db.ring, x=r.levels[level], limit=Math.max(x.AT,x.best);
    byId('soloTitle').textContent='独立环乘 · '+r.tag;
    const stats=[['LUT',fmt(r.area.LUT,0)],['MHz',fmt(r.mhz,3)],['eSlice',fmt(r.area.eSlice,0)],['权重',x.weight],['周期',fmt(x.cycles,0)],['耗时 µs',fmt(x.us,3)]];
    show('ring',`<p class="lead">HQC-${level}　较表 III 最低值 ${diff(x.AT,x.best)}</p>
    <div class="flex">${r.tag} AT <b class="metric">${fmt(x.AT,3)}</b></div>${bar(x.AT,limit)}
    <div class="flex">表 III 最低 AT <b class="metric">${fmt(x.best)}</b></div>${bar(x.best,limit,'base')}
    <div class="stats">${stats.map(([k,v])=>`<div><small>${k}</small><b>${v}</b></div>`).join('')}</div>`);
    const a=chosen.area, unit=chosen.levels[level], y=unit[mode];
    show('identity',`<h2>${pinned?'锁定':best?'查看':'浏览'} ${chosen.tag}　·　${fmt(chosen.mhz,3)}&nbsp;MHz　·　${fmt(a.eSlice,0)}&nbsp;eSlice</h2>
    <small>${fmt(a.LUT,0)} LUT　 ${fmt(a.FF,0)} FF　 ${a.BRAM36} BRAM36　 ${a.DSP} DSP　 实占 ${fmt(a.Slice,0)}&nbsp;Slice</small>`);
    byId('reset').hidden=!pinned;
    byId('reset').textContent=best?'跟随本档优选':'取消锁定';
    show('tiers',table('档位','表 IV AT',['1','3','5'].map(l=>{
        const z=chosen.levels[l][mode];
        return line('HQC-'+l,z.us,z.at,db.paper[l].at,l===level);
    }).join('')));
    byId('opTitle').textContent=`HQC-${level} · ${scope}分项`;
    show('ops',table('操作','推算 AT',['KeyGen','Encaps','Decaps'].map((op,i)=>
        line(op,y.ops[i],y.ops[i]*a.eSlice/1000,ref.ops[i])).join('')));
    byId('trace').textContent=`${chosen.tag} 的 HQC-${level} 第 0 组只使用一个环乘实例。密钥生成、封装 u/v、${['lut','lead'].includes(chosen.tag)?'密钥重建、解密':'解密、密钥重建'}、重加密 u/v 七笔依次耗时 ${unit.cycles.join(' / ')} 拍，含等待。独立 ${r.tag} 采用论文权重，单次数据不能直接相加得到整机耗时。`;
}
document.querySelectorAll('[data-level]').forEach(b=>b.onclick=()=>{level=b.dataset.level; render()});
document.querySelectorAll('[data-mode]').forEach(b=>b.onclick=()=>{mode=b.dataset.mode; render()});
byId('rows').onclick=e=>{
    const row=e.target.closest('[data-tag]');
    if(row){pinned=row.dataset.tag; render(); document.querySelector(`[data-tag="${pinned}"] button`).focus({preventScroll:true})}
};
byId('reset').onclick=()=>{pinned='';render()};
byId('proof').textContent='汇总数据 results.json · SHA-256 '+db.hash;
render();
</script>
</html>
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--record', action='store_true', help='新建 dashboard.html，拒绝覆盖')
    args = parser.parse_args()
    data = json.dumps(dataset(), sort_keys=True, separators=(',', ':'), allow_nan=False)
    body = PAGE.replace('__DATA__', data.replace('<', r'\u003c')).encode()
    target = ROOT/'dashboard.html'
    if args.record:
        with target.open('xb') as f:
            f.write(body)
    require(target.read_bytes() == body, target.name)
    print('PASS dashboard.html')


if __name__ == '__main__':
    main()
