"""按相同 eSlice 算式复算 HOST 2024 表 IV 的级联译码器。"""
from pathlib import Path
import argparse
import json
from math import ceil

ROOT=Path(__file__).resolve().parents[2]
# 原表的 our RS-RM decoder 三行，各档独立实现。原文无需 DSP。
HOST={1:(5896,3364,2.5,212,1293),3:(7219,3561,2.5,219,1685),5:(10090,4472,2.5,225,2705)}


def markdown():
    report=json.loads((ROOT/'physical/decoder.json').read_bytes())
    size=report['units']['hqc_tri_decode']
    lines=['# 独立三档串联译码器的实测对照','',
        '本次为单一可切换的 RM 与 RS 串联实例，包含输入 FIFO、逆元表与输出逻辑。'
        '同一份 Artix‑7 布线的 33 帧均与 RTL 逐字、逐拍一致，另有 9 次中断测试。'
        'gamma 节奏取自整机第 0 组解密，紧凑输入为每 24 拍连续 6 字。','',
        f"布线后占用 {size['LUT']:,} LUT（含 {size['LUTRAM']} 存储 LUT 和 {size['SRL']} SRL）、"
        f"{size['FF']:,} FF、{size['BRAM36']:g} BRAM36、{size['DSP']} DSP、{size['Slice']} 个实占 Slice。"
        f"单时钟内部复核为 {report['MHz']:.3f} MHz。","",
        '| HQC | 实现与输入 | LUT | FF | BRAM36 | eSlice | MHz | 拍数 | µs | AT |',
        '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|']
    for tier,(lut,ff,bram,freq,cycles) in HOST.items():
        units=max(ceil((lut+848*bram)/4),ceil((ff+548*bram)/8))
        lines.append(f'| {tier} | HOST 2024 | {lut} | {ff} | {bram} | {units} | {freq} | {cycles} | '
                     f'{cycles/freq:.3f} | {units*cycles/freq/1000:.3f} |')
        for mode,label in [('tight','本轮紧凑输入'),('gamma','本轮整机输入节奏')]:
            rec=report['levels'][str(tier)][mode]
            lines.append(f"| {tier} | {label} | {size['LUT']} | {size['FF']} | {size['BRAM36']:g} | "
                         f"{size['eSlice']} | {report['MHz']:.3f} | {rec['latency']} | "
                         f"{rec['us']:.3f} | {rec['AT']:.3f} |")
    lines+=['','[HOST 2024 表 IV](https://doi.org/10.1109/HOST55342.2024.10545409)为不同参数集分别实现。'
            '本表只取其中作者设计的三行原始资源、频率、周期，DSP 按 0 计。'
            '原表 eSlice 对 BRAM 的折算权重与本仓库不同。两边都按本项目公式复算 AT，单位为 eSlice·ms。','',
            '本轮计时从首输入到末消息字节。两种输入节奏都含中间供数等待。'
            '第二种仅采用实测突发间距，频率仍是独立译码器的时钟。整机用时须见[整机结果](../../RESULTS.md)。'
            '论文的接口、参数版本和缓冲假设不同，因此本表不支持等接口领先的结论。'
            '未反标 SDF，未测板级 I/O。完整边界和中断检查见[测量说明](README.md)。','']
    return '\n'.join(lines)


if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--record',action='store_true')
    args=cli.parse_args()
    page=Path(__file__).with_name('RESULTS.md')
    text=markdown()
    if args.record:
        with page.open('x') as stream:
            stream.write(text)
    if page.read_text()!=text:
        raise ValueError('decoder table')
    print('PASS decoder timing and HOST recalculation')
