"""从三档 v5.1 C 编解码器生成独立向量，按 128 位流比较每个中间值和消息字节。"""
import argparse
from bisect import bisect_right
import ctypes
from hashlib import sha256
import json
import os
from pathlib import Path
from random import Random
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
AT10 = (ROOT/'../../../..').resolve()
BUILD = AT10 / 'build/reuse/thirtyfourth/codec'
MODEL = AT10.parent / 'latest/c_ref/model_v51'
OLD = ROOT.parent / 'fourteenth/rs'
LEVELS = ((46, 16, 3), (56, 24, 5), (90, 32, 5))
TAIL = {'previous': (501, 621, 1255), 'pipeline': (471, 589, 1197),
        'fold': (434, 549, 1122), 'compact': (499, 694, 1379)}


def model(level, folder):
    lib = folder / f'reference-{level}.so'
    paths = ['common', 'ref', f'common/hqc-{level}', f'ref/hqc-{level}']
    subprocess.run([os.environ.get('CC', 'cc'), '-std=c11', '-O2', '-fPIC', '-shared', '-DREF_MODE',
                    *(f'-Isrc/{p}' for p in paths), 'src/common/crypto_memset.c', 'src/ref/gf.c',
                    'src/ref/reed_solomon.c', 'src/ref/reed_muller.c', '-o', lib],
                   cwd=MODEL, check=True, env=dict(os.environ, TMPDIR=str(folder)))
    c = ctypes.CDLL(str(lib))
    for fn in (c.reed_solomon_encode, c.reed_solomon_decode, c.reed_muller_encode, c.reed_muller_decode):
        fn.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
        fn.restype = None
    return c


def call(fn, size, src):
    dest = ctypes.create_string_buffer(size + 8)
    data = ctypes.create_string_buffer(src, len(src) + 8)
    fn(dest, data)
    return dest.raw[:size]


def vector(c, m, case, rng):
    n, k, copies = LEVELS[m]
    total = copies * n * 16
    t = (n-k)//2
    msg = bytes([255*case])*k if case<2 else bytes(range(k)) if case==2 else rng.randbytes(k)
    rs = call(c.reed_solomon_encode, n, msg)
    tx = call(c.reed_muller_encode, total, rs)
    rx = bytearray(tx)
    kind = case % 12
    if kind in (3, 4, 5, 6, 7):
        # 先改变 1、t、t+1 个符号，再单独测试每个 RM 块的纠错半径。
        distance = {3: 1, 4: t, 5: t, 6: t+1, 7: 0}[kind]
        positions = rng.sample(range(n), distance)
        if kind == 4:
            positions = list(range(n-t, n))
        corrupted = bytearray(rs)
        for idx in positions:
            corrupted[idx] ^= rng.randrange(1, 256)
        rx = bytearray(call(c.reed_muller_encode, total, bytes(corrupted)))
        if kind in (5, 7):
            for j in range(n):
                for bit in rng.sample(range(128*copies), 32*copies-1):
                    rx[16*copies*j + bit//8] ^= 1 << (bit%8)
    elif kind == 8:
        # 零码字与斜率 1 的码字等距，检验相同峰值保留下标最小者。
        rx = bytearray((b'\x55'*16*(copies//2) + b'\x55'*8 + bytes(8*copies))*n)
    elif kind in (9, 10, 11):
        rx = bytearray(rng.randbytes(total))
    assert len(rx) == total
    symbols = call(c.reed_muller_decode, n, bytes(rx))
    decoded = call(c.reed_solomon_decode, k, symbols)
    if kind in (0, 1, 2, 3, 4, 5, 7) and decoded != msg:
        raise ValueError((m, case, 'C correction'))
    if kind in (3, 4, 5, 6, 7) and symbols != corrupted:
        raise ValueError((m, case, 'RM correction'))
    if kind == 8 and any(symbols):
        raise ValueError((m, case, 'tie'))
    return msg, tx, bytes(rx), symbols, decoded


def arrivals(m, case, count, rng):
    cycle = 0
    times = []
    while len(times) < count:
        length = rng.randrange(1, 7) if case%4 == 3 else 6
        period = (24, (35, 52, 68)[m], 80, rng.randrange(24, 81))[case%4]
        times.extend(range(cycle, cycle + length))
        cycle += period
    return times[:count]


def fifo_bound(n, c):
    """任意连续 24 拍至多 6 字。验证打印深度足以避免写入沿遇到满队列。"""
    for depth in range(c, 65):
        for i in range(depth, n*c):
            b, lane = divmod(i-depth, c)
            for s in range(b+1):
                q, r = divmod(i-((s+1)*c-1), 6)
                if 24*q+r <= 1+16*(b-s)+lane:
                    break
            else:
                continue
            break
        else:
            return depth
    raise ValueError('FIFO capacity')


def timing(times, copies, previous):
    reads, free = [], 0
    for t in times[copies-1::copies]:
        start = max(free, t+1)
        reads.extend(range(start, start+copies))
        free = start + (8 if previous else 16)
    peak = max(i+1-bisect_right(reads, t) for i, t in enumerate(times))
    return peak, times[-1], start+copies+(27 if previous else 42)


def streams(name, models, folder, cases):
    rng = Random(3400831)
    text = [str(cases * 3)]
    expected = []
    for case in range(cases):
        for m, (n, k, copies) in enumerate(LEVELS):
            msg, tx, rx, symbols, decoded = vector(models[m], m, case, rng)
            times = arrivals(m, case, n*copies, rng)
            expected.append(timing(times, copies, name=='previous'))
            latency = k * ((n-k)+2 if name!='previous' else 2*(n-k)+1)
            cut = (1, 5, 31, latency-1+k, times[-1], times[-1]+120)[case] if case<6 else -1
            text.append(f'{m} {n} {k} {n*copies} {cut} {latency} {TAIL[name][m]} '
                        f'{msg[::-1].hex()} {symbols[::-1].hex()} {decoded[::-1].hex()}')
            for j, cycle in enumerate(times):
                block = slice(16*j, 16*j+16)
                text.append(f'{cycle} {rx[block][::-1].hex()} {tx[block][::-1].hex()}')
    (folder / 'streams.txt').write_text('\n'.join(text) + '\n')
    return expected


def simulate(folder, sources, top, icarus):
    cmds = ([['iverilog', '-g2012', '-s', top, '-o', 'sim.vvp', *sources], ['vvp', 'sim.vvp']]
            if icarus else [['vcs', '-full64', '-timescale=1ns/1ps', '-sverilog', '-top', top, *sources],
                            ['./simv']])
    for cmd, log in zip(cmds, ('compile.log', 'run.log'), strict=True):
        with (folder / log).open('w') as f:
            result = subprocess.run(cmd, cwd=folder, stdout=f, stderr=subprocess.STDOUT, timeout=600)
        output = (folder / log).read_text()
        if result.returncode or re.search(r'Fatal:|FATAL:|Error-', output):
            raise ValueError((folder, output[-1300:]))
    line, = re.findall(r'^PASS .*$', output, re.M)
    print(folder, line, flush=True)
    return line, output


def run(name, rtl, models, args):
    work = BUILD / name
    work.mkdir(exist_ok=True)
    schedule = streams(name, models, work, args.cases)
    decoder = HERE / name if name in ('fold', 'compact') else rtl / 'decaps/decoding/rs'
    rs = [decoder/'hqc_rs_forward.sv', rtl/'decaps/decoding/rs/hqc_rs_inverse.sv']
    files = [*rs, rtl / 'decaps/decoding/rm/hqc_tri_rm.sv', *sorted((rtl / 'shared/codec').glob('*.sv'))]
    line, log = simulate(work, files+[HERE/'tb_codec.sv'], 'tb_codec', args.icarus)
    records = [list(map(int, row.split()[1:])) for row in log.splitlines() if row.startswith('FRAME ')]
    if len(records) != 3*args.cases:
        raise ValueError('missing frame')
    for i, row in enumerate(records):
        if row[:5] != [i, i%3, *schedule[i]]:
            raise ValueError(('RM timing', i, row[:5], schedule[i]))
    summary = dict(stream=line, sha256={f.name: sha256(f.read_bytes()).hexdigest() for f in files})
    for m in range(3):
        samples = [r for r in records if r[1]==m]
        first = samples[:4]
        summary[f'HQC-{1+2*m}'] = dict(encoder=first[0][6], max_fifo=max(r[2] for r in samples),
                                      rm_after_input=[r[4]-r[3] for r in first[:3]],
                                      rs_after_rm=first[0][5]-first[0][4],
                                      total_tail=[r[5]-r[3] for r in first[:3]])
    if not args.short:
        extra = work / 'rs'
        extra.mkdir(exist_ok=True)
        (extra/'input.txt').write_bytes(b''.join((OLD/'test'/p).read_bytes() for p in ('vectors.txt','corners.txt')))
        tb = (HERE/'fold' if name in ('fold', 'compact') else OLD)/'tb_rs.sv'
        summary['rs'], _ = simulate(extra, rs+[tb], 'tb_rs', args.icarus)
        if summary['rs'] != 'PASS frames=582 bytes=13968 aborts=31 tail='+'/'.join(map(str, TAIL[name])):
            raise ValueError(summary['rs'])
    return summary


def main():
    global BUILD
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--icarus', action='store_true')
    parser.add_argument('--short', action='store_true', help='只测完整流，跳过额外 582 帧 RS 校验')
    parser.add_argument('--cases', type=int, default=36, help='每档流式帧数')
    args = parser.parse_args()
    if args.cases < 4:
        parser.error('每档至少四帧')
    if args.icarus or args.short or args.cases != 36:
        BUILD = BUILD / f'cases_{args.cases}_{"vvp" if args.icarus else "vcs"}_{"stream" if args.short else "all"}'
    BUILD.mkdir(parents=True, exist_ok=True)
    print('FIFO bound', [fifo_bound(n, c) for n, _, c in LEVELS], flush=True)
    models = [model(level, BUILD) for level in (1, 3, 5)]
    rows = {name: run(name, rtl, models, args) for name, rtl in (
        ('compact', ROOT/'rtl'), ('fold', ROOT/'rtl'), ('pipeline', ROOT/'rtl'),
        ('previous', ROOT.parent/'thirtythird/rtl'))}
    (BUILD / 'results.json').write_text(json.dumps(rows, indent=2, sort_keys=True) + '\n')


if __name__ == '__main__':
    main()
