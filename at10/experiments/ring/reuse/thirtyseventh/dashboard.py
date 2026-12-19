"""离线交互图。可在同一档比较单副本和双读，所有时间来自各自的布线。"""
from argparse import ArgumentParser
from html import escape
import json

from compare import HERE, PREV

NAMES = {"first":"原版双读", "lean":"单副本单读", "wide":"八库双读", "row":"八库双读"}
LABELS = {"first":"R36", "lean":"lean", "wide":"wide", "row":"row"}
TAGS = ("first", "lean", "row")
SOLO = ("first", "lean", "wide", "row")
TIERS = ("1", "3", "5")


def get_data():
    baseline=json.loads((PREV/"results.json").read_text())["ahead"]
    products=json.loads((HERE/"results.json").read_text())
    systems=json.loads((HERE/"system.json").read_text())
    old=baseline["routed"]
    data={}
    for level in TIERS:
        idx=3*(int(level)//2)
        prev=baseline["levels"][level]
        rows={"first":dict(us=prev["us"], ports=prev["ports_us"], cycles=prev["cycles"],
                           at=prev["AT"], eslice=old["eSlice"], slice=old["Slice"], lut=old["LUT"],
                           ff=old["FF"], mhz=baseline["MHz"])}
        for name,x in systems.items():
            stats=x["levels"][level]
            hw=x["route"]["hqc_tri_kem"]
            rows[name]=dict(us=stats["core_us"], ports=stats["port_us"], cycles=stats["cycles"],
                            at=stats["at"], eslice=hw["eslice"], slice=x["timing"]["slice"],
                            lut=hw["lut"], ff=hw["ff"], mhz=x["timing"]["mhz"])
        solo={}
        for name in SOLO:
            trial=products[name]
            area=trial["route"]
            solo[name]={k:area[k] for k in ("lut","ff","slice","eslice","mhz","dense_ram")}
            solo[name].update(us=area["us"][idx], cycles=trial["cycles"][idx], at=area["at"][idx])
        data["kem"+level]=rows
        data["mul"+level]=solo
    return data


def chart(rows, key, label, unit, digits=2):
    vals={name:r[key] if key!="placed" else r["slice"]*r["us"]/1000 for name,r in rows.items()}
    lines=[f"<article><h3>{label}<span>{unit}</span></h3>"]
    for name,value in vals.items():
        width=100*value/max(vals.values())
        change="基线" if name=="first" else f"{100*(value/vals['first']-1):+.2f}%"
        lines.append(f'<div class="entry {name}"><b>{LABELS[name]}</b><div class="track"><div style="width:{width:.4f}%"></div></div>'
                     f'<strong>{value:,.{digits}f}</strong><span>{change}</span></div>')
    return "".join(lines)+"</article>"


def pane(key, rows):
    assert tuple(rows)==(TAGS if key.startswith("kem") else SOLO)
    kem=key.startswith("kem")
    lead="密钥生成、封装、有效解封装各一次，取 100 组均值。共享一套环乘，整机用 10 块 BRAM36。" if kem else (
        "论文重量 "+{"1":"66","3":"100","5":"131"}[key[-1]]+"，包含稠密向量和稀疏位置的连续装载。四版均用 0 块 BRAM。")
    text=[f'<section class="{key}"><p>{lead}</p><div class="plots">',
          chart(rows,"us","核心延迟" if kem else "完整环乘延迟","µs",3),
          chart(rows,"ports","含端口延迟","µs",3) if kem else chart(rows,"dense_ram","稠密存储","LUT",0),
          chart(rows,"at","等效面积 × 时间","eSlice·ms",3),
          chart(rows,"placed","实占面积 × 时间","Slice·ms",3),
          '</div><div class="scroll"><table><thead><tr><th>版本</th><th>读法</th><th>行步长</th><th>核心拍数</th>'
          '<th>MHz</th><th>LUT</th><th>FF</th><th>实占 Slice</th><th>eSlice</th></tr></thead><tbody>']
    for name,r in rows.items():
        width=896 if name=="row" else 736
        cells=[LABELS[name],NAMES[name],str(width)+" 位",f'{r["cycles"]:,.2f}' if kem else f'{r["cycles"]:,}',
               f'{r["mhz"]:.3f}',*[f'{r[k]:,}' for k in ("lut","ff","slice","eslice")]]
        text.append(f'<tr class="{name}">'+"".join(f"<td>{escape(c)}</td>" for c in cells)+"</tr>")
    return "".join(text)+"</tbody></table></div></section>"


def render():
    data=get_data()
    inputs=[]
    links=[]
    rules=[]
    for group, choices in [("scope", [("kem","整机 KEM"),("mul","独立环乘")]),
                           ("tier", [("h"+n,"HQC-"+n) for n in TIERS])]:
        links.append("<div>")
        for index,(value,label) in enumerate(choices):
            inputs.append(f'<input type="radio" name="{group}" id="{value}"'+(" checked" if index==0 else "")+">")
            links.append(f'<label for="{value}">{label}</label>')
            rules.append(f'#{value}:checked~nav [for="{value}"]'+'{background:#16304a;color:white}')
            rules.append(f'#{value}:focus-visible~nav [for="{value}"]'+'{outline:3px solid #d99643}')
        links.append("</div>")
    for key in data:
        rules.append(f'#{key[:3]}:checked~#h{key[-1]}:checked~.{key}'+'{display:block}')
    return (HEADER+"".join(rules)+"</style></head><body><main>"
            "<header>HQC V5.1　 /　R37　 /　XC7A200T-3　 /　0 DSP</header>"
            "<h1>稠密多项式只存一份，代价有多大？</h1>"
            '<p>lean 每拍读一个位置。row 保留两路并行读，将 128 页改为 64 页，每行输出 7 个完整字。</p>'
            +"".join(inputs)+"<nav>"+"".join(links)+"</nav>"
            +"".join(pane(k,v) for k,v in data.items())+FOOTER)


HEADER="""<!doctype html>
<html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>HQC · 第 37 轮存储与延迟对照</title>
<style>
*{box-sizing:border-box}body{margin:0;color:#16304a;background:#f2f5f7;font:16px/1.55 system-ui,sans-serif;font-variant-numeric:tabular-nums}
main{max-width:1060px;margin:auto;padding:34px 20px}header{font:bold 13px monospace;letter-spacing:1px;color:#356583}
h1{font-size:clamp(21px,3.5vw,32px);margin:12px 0 0}p{margin:8px 0 18px;color:#405467;font-size:15px}
nav{display:flex;justify-content:space-between;gap:8px;flex-wrap:wrap;margin:20px 0 13px}
nav div{background:#dfe7ee;padding:4px;border-radius:8px}input{position:absolute;opacity:0;width:1px;height:1px}
label{display:inline-block;border-radius:5px;font-size:14px;cursor:pointer;font-weight:600;padding:5px 15px}
section{display:none}.plots{display:grid;grid-template-columns:repeat(2,1fr);gap:14px}
article,.scroll{background:white;border:1px solid #dbe3ea;border-radius:10px;padding:14px 20px}
h3{font-size:17px;margin:0 0 9px}h3 span{float:right;color:#506982;font-weight:400;font-size:14px}
.first{--ink:#547092}.lean{--ink:#a54b12}.row{--ink:#007061}.wide{--ink:#7356a3}
.entry{display:grid;grid-template-columns:42px 1fr 78px 70px;gap:6px;align-items:center;text-align:right;font-size:14px;padding:5px 0}
.entry b{color:var(--ink);text-align:left}.entry span{font-size:13px;color:#4b6075}
.track{background:#e9eef3;overflow:hidden;border-radius:3px}.track div{background:var(--ink);height:11px;border-radius:3px}
.scroll{overflow-x:auto;margin:14px 0;padding:9px 15px}table{width:100%;border-collapse:collapse;text-align:right;font-size:14px}
th,td{white-space:nowrap;padding:8px 7px}th{color:#506982}td{border-top:1px solid #e4e9ef}
th:first-child,td:first-child{text-align:left;color:var(--ink);font-weight:bold}footer{font-size:13px;color:#465b70}
@media(max-width:790px){.plots{grid-template-columns:1fr}main{padding:20px 12px}article{padding:15px 12px}.entry{grid-template-columns:38px 1fr 70px 63px;gap:3px}}
"""
FOOTER="""<footer>每幅图从零开始，负值表示低于 R36。实占 Slice 反映布局结果，等效面积按 LUT、FF 和 BRAM 折算。两种面积时间积都使用核心延迟。<br>
基于 Vivado 2019.1 单次布线复核时钟和功能仿真计拍。含端口延迟扣除测试台主动停顿。未含板级 I/O，未上板。</footer></main></body></html>
"""


if __name__=="__main__":
    parser=ArgumentParser(description=__doc__)
    parser.add_argument("--record",action="store_true")
    args=parser.parse_args()
    output=HERE/"dashboard.html"
    html=render()
    if args.record and not output.exists():
        with output.open("x") as f:
            f.write(html)
    if output.read_text()!=html:
        raise ValueError(output)
    print("PASS",output)
