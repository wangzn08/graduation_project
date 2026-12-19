"""分开计量调度、存储和局部电路变化，避免把不同布线的收益相加。"""
import argparse

from results import PRIOR
from score import TOP, ROOT, LEVELS, TAGS, compare, digest, load, require


def render():
    data = load(ROOT/'results.json')
    chosen = data['selected']
    rows = {tag: load(ROOT/'physical'/f'{tag}.json') for tag in TAGS}
    old = load(PRIOR/'physical/theta.json')
    require(digest(PRIOR/'physical/theta.json') == data['evidence']['theta'], 'parent')
    require(load(PRIOR/'results.json')['changes']['theta']['guide_ns'] == 4.35, 'parent guide')
    for tag in TAGS:
        require(digest(ROOT/'physical'/f'{tag}.json') == data['evidence'][tag],tag)
    lines = ['# 逐步对照与论文数据边界', '',
        '从第 35 轮 theta 开始，每行只与上一版比较。首行对照是 theta，上轮发布的 lut 另列在整机报告中。'
        '所有整机都用相同 FPGA、单时钟、零 DSP 和 4.350 ns 布局目标。每版只测了一次布局，频率变化也包含布局波动。'
        '下表为新版减旧版，资源和周期为负表示节省，频率为正表示提高。','',
        '| 新增步骤 | LUT | FF | BRAM36 | eSlice | MHz | HQC‑1 拍数 | HQC‑1 AT | HQC‑3 AT | HQC‑5 AT |',
        '|---|---:|---:|---:|---:|---:|---:|---:|---:|']
    add = lines.append
    for tag, new in rows.items():
        counts = [new['units'][TOP][k] - old['units'][TOP][k] for k in ('LUT','FF','BRAM36','eSlice')]
        at = [new['levels'][k]['AT'] - old['levels'][k]['AT'] for k in LEVELS]
        cycles = new['levels']['1']['cycles'] - old['levels']['1']['cycles']
        add('| '+tag+' | '+' | '.join(f'{d:+g}' for d in counts)
            +f" | {new['MHz']-old['MHz']:+.3f} | {cycles:+.2f} | "
            +' | '.join(f'{d:+.2f}' for d in at)+' |')
        old = new
    lines.extend(['','## 布线后局部面积','',
        '以整机网表的真实层次为界。RM 和 RS 共用上层接口，表内分别取各自译码实例。'
        'mul 包括位置预排、稠密存储、双路读取、选移和结果拼接。sponge 含 Keccak 轮函数。'
        '这些模块的改动保持整机计拍逐条一致。','',
        '| 模块 | 前 → 后 | LUT | LUTRAM | FF | BRAM36 |',
        '|---|---|---:|---:|---:|---:|'])
    for unit, start, end in [('rm','retain','codec'),('rs','retain','codec'),('mul','codec','ring'),
                             ('sponge','ring','pack')]:
        a,b = [rows[tag]['units'][unit] for tag in (start,end)]
        add(f'| {unit} | {start} → {end} | '
            +' | '.join(f'{a[k]:g} → {b[k]:g}' for k in ('LUT','LUTRAM','FF','BRAM36'))+' |')
    lines.extend(['','## 数据依赖与重叠','',
        '第 0 组从最后输入握手沿开始计。lead 的后一个乘积是解密，retain 的后一个乘积是重建。'
        '分别从第二次环乘结束沿算到 G 启动沿。这个间隔包含控制器交接。','',
        '| 档 | lead 等待 | retain 等待 | 减少 | 提前解密 | 半程启动增加等待 | 复用 h 节省 | quarter 再省 | 总节省 |',
        '|---|---:|---:|---:|---:|---:|---:|---:|---:|'])
    for level in LEVELS:
        t = data['timeline'][level]
        g = t['gain']
        lead = t['lead']['events']['g_start'] - t['lead']['products']['decrypt']['end']
        retain = t['retain']['events']['g_start'] - t['retain']['products']['rebuild']['end']
        early = data['quarter_sampler'][level]['quarter_to_half']
        require(lead-retain == g['overlap'] and g['tail']==0,level)
        require(t['retain']['events']['rs_done'] < t['retain']['events']['public_done'],level)
        add(f"| {level} | {lead} | {retain} | {lead-retain} | {g['early_y']} | {-g['reenc_wait']} | "
            f"{g['resident']} | {early} | {t['saved']+early} |")
    lines.extend(['','三档均在 h 展开结束前完成 RS。调度收益来自改变先后关系，译码内部每帧的尾段长度保持不变。'
        '提前解密包含一次启动交接的节省。不同种子的密钥采样重试数会改变该项，以整机 100 组均值评价性能。','',
        '## 三项收益如何合成','',
        f'用同一份 **{chosen}** 布线与上轮 lut 对照。核心 AT 的比值等于等效面积比 × 周期数比 × 时钟周期比。'
        '表内比值越小越好。对应关系采用未舍入的测量值复核。','',
        '| 档 | 等效面积比 | 周期数比 | 时钟周期比 | 核心 AT 比 | 相对 lut 降幅 | 相对表 IV 降幅 |',
        '|---|---:|---:|---:|---:|---:|---:|'])
    a,b = data['lut'],data[chosen]
    size = b['routed']['eSlice']/a['routed']['eSlice']
    period = a['MHz']/b['MHz']
    for l in LEVELS:
        x,y = a['levels'][l], b['levels'][l]
        n,at = y['cycles']/x['cycles'],y['AT']/x['AT']
        require(abs(at-size*period*n)<1e-10, 'ratio')
        add(f"| {l} | {size:.5f} | {n:.5f} | {period:.5f} | {at:.5f} | "
            f"{compare(y['AT'],x['AT']):.2f}% | {y['published_AT_reduction']:.2f}% |")
    lines.extend(['','表 IV 的三项计时按原文周期与 194 MHz 换算。HQC 版本、重量、随机输入和端口边界有差异。'
        '表 III 与表 IV 分别针对单次环乘和整机三项。独立模块与整机实例各自计量，不能跨版组合。'
        '门级验证使用功能网表，未上板，未做延迟反标或侧信道评估。',''])
    return '\n'.join(lines)


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--record',action='store_true')
    args=parser.parse_args()
    out=ROOT/'ABLATION.md'
    report=render()
    if args.record:
        with out.open('x') as f:
            f.write(report)
    require(out.read_text()==report,'ablation report')
    print('PASS',out.name)
