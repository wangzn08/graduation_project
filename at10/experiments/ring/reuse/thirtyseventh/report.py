"""从本轮的两个复核回执生成对照表。"""
import argparse
import json
from compare import HERE, PREV, TAGS, ROUTES

LABEL = dict(first="R36",single="single",lean="lean",tdp="tdp",dual="dual",wide="wide",row="row")
SOURCE = {"first":"../thirtysixth/standalone/SOLO2.md",
          **{t:f"candidates/{t}/rtl/shared/multiplier/hqc_six_fetch.sv" for t in TAGS[1:]}}


def table(columns, records):
    header = "| " + " | ".join(columns) + " |"
    sep = "|---|" + "---:|"*(len(columns)-1)
    return "\n".join([header,sep,*["| "+" | ".join(map(str,row))+" |" for row in records]])


def paper_tables(versions):
    baseline=json.loads((PREV.parent/"thirtyfourth/physical/zhang-2026.json").read_text())
    data=[]
    for level,spec in baseline["table_III"].items():
        k=3*(int(level)//2)
        fastest=min(spec["rows"], key=lambda x:x[6]/x[5])
        target=fastest[6]/fastest[5]
        published=min(r[7] for r in spec["rows"])
        for tag in ("lean","row"):
            result=versions[tag]["route"]
            delay=result["us"][k]
            at=result["at"][k]
            data.append([level, LABEL[tag], f"`{fastest[0]}`", f"{target:.4f}", f"{delay:.4f}",
                         f"{100*(delay/target-1):+.2f}%", f"{published:.2f}", f"{at:.3f}",
                         f"{100*(at/published-1):+.2f}%"])
    return ["## 独立环乘与表 III",
            table(["档位","候选","最快条目","最快 µs","候选 µs","延迟变化","最低 AT","候选 AT","AT 变化"],data),
            "按[项目留存的表 III](../thirtyfourth/physical/zhang-2026.json)和论文重量复算。最快延迟取同档各行拍数除以 MHz 的最小值，最低 AT 单独取已发表数值。表中最快项使用 UltraScale+，本实验使用 Artix‑7。负值表示下降，未统一各设计的接口和装载条件。"]


def system_tables(prev, systems):
    p=prev["routed"]
    q=prev["units"]["mul"]
    resources=[["R36 ahead",p["LUT"],p["FF"],int(p["BRAM36"]),p["Slice"],p["eSlice"],f'{prev["MHz"]:.3f}',q["LUT"],q["FF"]]]
    margins=[]
    packing=[]
    times=[]
    intervals=[]
    for tag, system in systems.items():
        a=system["route"]["hqc_tri_kem"]
        m=system["route"]["mul"]
        f=system["timing"]
        resources.append([tag,a["lut"],a["ff"],int(a["bram36"]),f["slice"],a["eslice"],f'{f["mhz"]:.3f}',m["lut"],m["ff"]])
        margins.append([tag,f["ps"],f["setup_ps"],f["hold_ps"],f["pulse_ps"]])
    for lev,old in prev["levels"].items():
        times.append([lev,"ahead",f'{old["cycles"]:.2f}',f'{old["us"]:.3f}',f'{old["ports_us"]:.3f}',
                      f'{old["AT"]:.2f}',"—","—"])
        for tag, system in systems.items():
            r=system["levels"][lev]
            packing.append([lev,tag,f'{p["Slice"]*old["us"]/1000:.2f}',f'{r["slice_ms"]:.2f}',
                            f'{-r["slice_ms_saved_pct"]:+.2f}%', f'{old["published_AT"]:.2f}', f'{-r["published_AT_saved_pct"]:+.2f}%'])
            times.append([lev,tag,f'{r["cycles"]:.2f}',f'{r["core_us"]:.3f}',f'{r["port_us"]:.3f}',
                          f'{r["at"]:.2f}',f'{-r["time_saved_pct"]:+.2f}%',f'{-r["at_saved_pct"]:+.2f}%'])
        for tag, item in [("ahead",old)]+[(t,s["levels"][lev]) for t,s in systems.items()]:
            ops=[item["ops"][op] for op in ("keygen","encaps","decaps")]
            intervals.append([lev,tag,*[f'{op["interval_us"]:.3f}' for op in ops],
                              *[f'{op["commands_per_s_per_eSlice"]:.3f}' for op in ops]])
    return ["## 三档统一 KEM 布线结果",
            table(["版本","整机 LUT","FF","BRAM36","实占 Slice","eSlice","MHz","其中环乘 LUT","环乘 FF"], resources),
            "整机只计一次共享实例。BRAM 均在乘法器以外。时钟复核规则与独立实现相同。对照来自[上一轮整机](../thirtysixth/results.json)。",
            table(["候选","复核周期 ps","建立 ps","保持 ps","脉宽 ps"], margins),
            "## 整机平均耗时",
            table(["档位","版本","核心拍","核心 µs","含端口 µs","核心 AT","延迟变化","AT 变化"],times),
            "每档取 100 组密钥生成、封装、有效解封装的三项合计均值。核心计时从最后一个输入字后到第一个输出字前，含端口列扣除测试台人为停顿。AT 使用核心延迟。最后两列相对 ahead，负值表示下降。",
            "## 面积口径对结论的影响",
            table(["档位","候选","ahead 实占 Slice·ms","候选实占 Slice·ms","变化","表 IV 已发表 AT","候选等效 AT 相对表 IV"],packing),
            "前三项数值用实际占用的 Slice 乘以核心耗时，只比较 BRAM 用量相同的整机。它反映物理装箱成本，不含 BRAM 折算。最后两项沿用第 36 轮留存的论文表 IV 和 eSlice 口径，版本、重量、接口和随机输入有差异。",
            "## 同类命令启动间隔与单位面积吞吐",
            table(["档位","版本","密钥 µs","封装 µs","解封 µs","密钥吞吐","封装吞吐","解封吞吐"],intervals),
            "按含端口且无额外停顿的平均占用时间估算连续命令间隔。单位面积吞吐按每秒命令数除以 eSlice 计算。四类拒绝均与该组有效解封装的核心拍数相同。各操作均值和最大耗时见[整机记录](system.json)。",
            "周期来自与原始 RTL 对照的向量化仿真。按对应的布线周期折算时间，未上板，未包含板级 I/O 约束。功能网表无 SDF。一次布线无法说明多次布局的分布。"]


def render(versions, system):
    prev=json.loads((PREV/"results.json").read_text())["ahead"]
    parts=["# 第 37 轮测量结果", "同一 XC7A200T‑3，Vivado 2019.1。各版运行时支持三档，单时钟、0 DSP。独立乘法器和整机分开计分。"]
    area=[]
    for tag in TAGS:
        s=versions[tag]["synth"]
        store = versions[tag]["storage"]
        area.append([f"[{LABEL[tag]}]({SOURCE[tag]})",f'{store["count"]} × {store["primitive"]}',s["dense_ram"],s["lutram"],s["logic"],s["srl"],s["lut"],s["ff"],s["bram36"],s["eslice"]])
    parts.extend(["## 独立乘法器综合",
                  table(["候选","稠密阵列","稠密 LUTRAM","总 LUTRAM","逻辑 LUT","SRL","总 LUT","FF","BRAM36","eSlice"], area),
                  "稠密 LUTRAM 已计入总 LUTRAM。总 LUT 包含逻辑 LUT、LUTRAM 和 SRL。等效面积取 ⌈(LUT + 848 × BRAM36) / 4⌉ 与 ⌈(FF + 548 × BRAM36) / 8⌉ 的较大值。"])
    weights = ["1 / 66","1 / 67","1 / 76","3 / 100","3 / 101","3 / 114","5 / 131","5 / 132","5 / 150"]
    parts.extend(["## 独立完整装载拍数",
                  "位置与 128 位稠密字并行连续输入，启动沿计 0，计至最后一个字和 done 同时有效。各档按论文、密钥、加密重量排列。single 与 lean 全部同拍，dual、tdp、wide 与 R36 全部同拍。",
                  table(["档位 / 重量","R36、dual、tdp、wide","single、lean","row","row 减少"],
                         [[level,old,one,new,f"{100*(1-new/old):.2f}%"] for level,old,one,new in zip(weights,versions["first"]["cycles"],versions["lean"]["cycles"],versions["row"]["cycles"],strict=True)])])
    routes=[]
    for tag in ROUTES:
        s=versions[tag]["route"]
        routes.append([LABEL[tag],s["lut"],s["ff"],s["slice"],s["eslice"],s["ps"],f'{s["mhz"]:.3f}',
                       f'{s["setup_ps"]} / {s["hold_ps"]} / {s["pulse_ps"]}'])
    parts.extend(["## 独立乘法器布线后复查",
                  table(["候选","LUT","FF","实占 Slice","eSlice","周期 ps","MHz","建立 / 保持 / 脉宽裕量 ps"],routes),
                  "三档来自每版的同一次布线。四个独立实现均未使用 BRAM。时钟按 25 ps 步长复查并重开检查点，建立裕量至少 15 ps，保持和脉宽无违例。实占 Slice 体现布局装箱成本，不能用 eSlice 替代。"])
    for lev in (1,3,5):
        k=3*(lev//2)
        compare=[]
        for tag in ROUTES:
            s=versions[tag]["route"]
            compare.append([LABEL[tag],*[f"{n:.4f}" for n in s["us"][k:k+3]],
                            *[f"{n:.3f}" for n in s["at"][k:k+3]]])
        w=[x.split()[-1] for x in weights[k:k+3]]
        parts.append(table([f"HQC‑{lev}", *[f"w={i} µs" for i in w], *[f"w={i} AT" for i in w]],compare))
    parts.append("周期数由 RTL 计拍。延迟按该设计的布线周期计算，AT 单位为 eSlice·ms。门级功能回放另检查每档论文重量一笔。")
    parts.extend(paper_tables(versions))
    parts.extend(system_tables(prev, system))
    return "\n\n".join(parts)+"\n"


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--record",action="store_true")
    args=parser.parse_args()
    target=HERE/"RESULTS.md"
    text=render(*[json.loads((HERE/name).read_text()) for name in ("results.json","system.json")])
    if args.record and not target.exists():
        with target.open("x") as f:
            f.write(text)
    if text!=target.read_text():
        raise ValueError(target)
    print("PASS",target)
