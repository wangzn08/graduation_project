"""Fifteenth-round look-ahead control and differential RM check. Rebuild vectors and timing or run the independent RTL test."""
import argparse
from hashlib import sha256
from io import StringIO
import json
from pathlib import Path
from random import Random
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
CORE, = (HERE / name for name in (HERE / 'sources.f').read_text().splitlines())
TB = HERE / 'tb_rm.sv'
PARAM = ((17669, 19, 46, 3), (35851, 38, 56, 5), (57637, 61, 90, 5))
PRIOR = HERE.parents[1] / 'fourteenth/overlaprm/hqc_tri_rm.sv'
BASE = ('paced', 'full', 'random', 'legacy')
SKEW = {'early':-1, 'deadline':0, 'late':1}
CADENCE = BASE * 3 + ('fused', 'map', *SKEW)


def need(ok, detail):
    if not ok:
        raise ValueError(detail)


def word(x):
    return sum((((x >> 7) ^ (x & (j ^ 7)).bit_count()) & 1) << j for j in range(128))


CODE = [word(s) for s in range(256)]


def examples(rng, off, count, copies):
    # Same seed and draw order as tri_pke/receive/peaks.py. Compare all 256 codewords.
    for x in range(off, off + count):
        if x < 256:
            words = [CODE[x]] * copies
        elif x % 2:
            a, b = rng.sample(range(128), 2)
            mask = CODE[a] ^ CODE[b]
            flip = rng.sample([j for j in range(128) if mask >> j & 1], 32)
            mid = CODE[a] ^ sum(1 << j for j in flip)
            words = [CODE[a], CODE[b]] * (copies // 2) + [mid]
        else:
            words = [rng.getrandbits(128) for _ in range(copies)]
        costs = [sum((w ^ c).bit_count() for w in words) for c in CODE]
        best = min(range(256), key=lambda s: (costs[s], s % 128))
        yield words, best, costs.count(costs[best]) > 1


def schedule(m, frame):
    n, rows, count, c = PARAM[m]
    kind = CADENCE[(frame // 3) % len(CADENCE)]
    rng = Random(1432 + frame)
    arrivals, reads, starts = [], [], []
    free = 0
    b = 0
    for row in range(1, rows + 1):
        end = ((n * row + rows - 1) // rows) // 128
        for i in range(b, end):
            if kind == 'paced':
                # Row begins at b+(8-c) floor(b/c), words inside the row are contiguous.
                t = i + (8 - c) * (b // c)
            elif kind in SKEW:
                # 每组 c 字连续到达，末字分别在可首次读前两拍、前一拍、同拍到达。
                t = i if i < c else free - c + SKEW[kind] + i % c
            elif kind == 'fused':
                t = (row - 1) * (19, 12, 12)[m] + i - b
            elif kind == 'map':
                # Map 每 4 行贡献 31 个整字。
                q,rem = divmod(i,31)
                r = (rem+1)//8
                t = (q*4+r)*(67,101,132)[m] + rem - max(0,8*r-1)
            elif kind == 'legacy':
                t = (i // 8) * (67 + frame % 5) + i % 8
            else:
                t = arrivals[-1] + 1 if i else 0
                if kind == 'random':
                    t += rng.randrange(8)
                # A full FIFO must lose a word before the next arrival.
                if i >= 16:
                    t = max(t, reads[i - 16] + 1)
            arrivals.append(t)
            if (i + 1) % c == 0:
                p = max(t + 1, free)
                starts.append(p)
                reads.extend(range(p, p + c))
                free = p + 8
        b = end
    outputs = [p + c + 19 for p in starts[1:]] + [starts[-1] + c + 27]
    need(len(arrivals) == len(reads) == c * count and len(outputs) == count, m)
    need(all(t < r for t, r in zip(arrivals, reads)), m)
    need(all(t > r for t, r in zip(arrivals[16:], reads)), 'overflow')
    peak = max(i + 1 - sum(r <= t for r in reads) for i, t in enumerate(arrivals))
    if kind == 'full':
        need(peak == 16 and all(b - a == 8 for a, b in zip(starts, starts[1:])), m)
    if kind == 'paced':
        need(peak == 7 and starts == [c + i * 8 for i in range(count)], m)
        need(outputs[-1] - outputs[-2] == 8, m)
    if kind in SKEW:
        need(all(b-a == 8+max(0,SKEW[kind]) for a,b in zip(starts,starts[1:])),kind)
    return kind, arrivals, reads, outputs, peak


def check_table():
    code = CORE.read_text()
    tables = [int(re.search(rf"H{j}=64'h([0-9a-fA-F]+);", code)[1], 16) for j in range(3)]
    for i in range(64):
        five = i >> 5
        v = sum(((t >> i) & 1) << j for j, t in enumerate(tables))
        want = (i & (31 if five else 7)).bit_count() - 2 - five
        need(v == (want & 7), (i, v, want))
    for a in range(-3, 3):
        for b in range(-3, 3):
            x, y = 2 * a + 1, 2 * b + 1
            need(2 * (a + b + 1) == x + y and 2 * (a - b) == x - y, (a, b))


def alignment():
    # 不论新旧两组间隔多久，首次采样前的新装载已覆盖每路全部有效位。
    # 对相邻两段间隔覆盖无空档、部分重叠、无重叠和至少 1 拍空档。
    checked = 0
    for copies in (3, 5):
        for gap_a in range(8, 8 + copies + 2):
            for gap_b in range(8, 8 + copies + 2):
                starts = [0, gap_a, gap_a + gap_b]
                loads = {p + j: (i, j) for i, p in enumerate(starts) for j in range(copies)}
                active = {p + copies + u: (i, u) for i, p in enumerate(starts) for u in range(8)}
                lanes = [[None] * (8 + k) for k in range(copies)]
                for t in range(max(active) + 1):
                    if t in active:
                        idx, vector = active[t]
                        for k, lane in enumerate(lanes):
                            need(lane[0] == (idx, copies - 1 - k, vector), (t, lane, vector))
                            checked += 1
                    for lane in lanes:
                        lane[:] = lane[1:] + [lane[-1]]
                    if t in loads:
                        idx, j = loads[t]
                        k = copies - 1 - j
                        lanes[k][k:] = [(idx, j, u) for u in range(8)]
    return checked


def reachable(count,c):
    """穷举出队控制可达状态。占用等于 16 时和本帧已经接收完时禁止新增输入。"""
    def old(todo,word,q,active):
        return bool(todo and (word or (active<=c and q>=c)))

    stack = [(count,0,0,0)]
    seen,arcs = set(stack),0
    while stack:
        todo,word,q,active=stack.pop()
        pop=old(todo,word,q,active)
        grant=(1 << (c-1-word)) if pop else 0
        for take in (0,1):
            if take and (q==16 or q+word==todo*c):
                continue
            arcs+=1
            done=pop and word==c-1
            successor=(todo-done,(word+pop)%c,q+take-pop,8 if done else max(0,active-1))
            need(0<=successor[2]<=16,successor)
            # RTL 的一拍预约和每通道独热许可，必须等于旧逻辑在下一状态的判定。
            reserve=not pop and todo>0 and active<=c+1 and q+take>=c
            next_grant=(grant>>1) | (int(reserve)<<(c-1))
            next_pop=reserve or grant>1
            expected=(1<<(c-1-successor[1])) if old(*successor) else 0
            need((next_grant,next_pop)==(expected,bool(expected)),(successor,grant,take))
            if successor not in seen:
                seen.add(successor)
                stack.append(successor)
    need((0,0,0,0) in seen,count)
    return dict(states=len(seen),transitions=arcs)


def generate():
    check_table()
    rng = Random(342)
    vectors, logs = StringIO(), []
    frames, symbols, ties, aborts = 3*len(CADENCE), 0, 0, 0
    peaks = {name: [0, 0, 0] for name in CADENCE}
    print(frames, file=vectors)
    for frame in range(frames):
        step, m = divmod(frame, 3)
        _, _, cnt, c = PARAM[m]
        kind, arrivals, reads, outputs, peak = schedule(m, frame)
        peaks[kind][m] = max(peaks[kind][m], peak)
        # Reset after a partial input, while collecting words, during processing,
        # at a symbol output, when the FIFO is busy or just before the end.
        cut = (1, c, c + 6, outputs[0], arrivals[20], outputs[-1] - 2)[step] if step < 6 else -1
        if step>=12:
            cut = (reads[c]-2, reads[c]-1, reads[c], reads[c]+1, outputs[-1]-1)[step-12]
        aborts += int(cut >= 0)
        print(m, cnt, cnt * c, cut, file=vectors)
        data, expected = [], []
        for words, best, tie in examples(rng, step * cnt, cnt, c):
            data.extend(words)
            expected.append(best)
            ties += int(tie)
        for word_in, arrival, read in zip(data, arrivals, reads, strict=True):
            print(f'{word_in:032x}', arrival, read, file=vectors)
        for value, out in zip(expected, outputs, strict=True):
            print(f'{value:02x}', out, file=vectors)
        symbols += cnt
        logs.append(f'RM frame={frame} mode={m} symbols={cnt} peak={peak} last={outputs[-1]}')
        if frame==35:
            need((symbols, ties) == (2304, 916), 'old coverage')
    need(symbols==3264,'full coverage')
    logs.append(f'PASS frames={frames} symbols={symbols} aborts={aborts}')
    payload = vectors.getvalue().encode()
    files = (CORE, TB, HERE / 'sources.f', Path(__file__))
    result = dict(lane_model_checks=alignment(), rtl_vectors=symbols * 8, symbols=symbols, ties=ties, clean=768, frames=frames, aborts=aborts,
                  fifo=peaks, vectors=sha256(payload).hexdigest(), trace=logs,
                  files={p.name: sha256(p.read_bytes()).hexdigest() for p in files})
    result['reference'] = sha256(PRIOR.read_bytes()).hexdigest()
    result['control'] = {str(2*m+1):reachable(n,c) for m,(_,_,n,c) in enumerate(PARAM)}
    return result, payload


def run(engine, vectors):
    with tempfile.TemporaryDirectory(dir=HERE,prefix='.rm-') as d:
        (Path(d) / 'cases.txt').write_bytes(vectors)
        ref = Path(d)/'reference.sv'
        ref.write_text(PRIOR.read_text().replace('hqc_tri_bfly','hqc_tri_bfly_ref').replace('hqc_tri_rm','hqc_tri_rm_ref'))
        def command(*args):
            p = subprocess.run(args, cwd=d, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            need(p.returncode == 0, p.stdout)
            return p.stdout
        if engine == 'vcs':
            command('vcs', '-full64', '-timescale=1ns/1ps', '-sverilog', '-top', 'tb_rm', '+define+COMPARE', CORE, ref, TB)
            log = command('./simv')
        else:
            command('iverilog', '-g2012', '-s', 'tb_rm', '-o', 'sim.vvp', '-DCOMPARE', CORE, ref, TB)
            log = command('vvp', 'sim.vvp')
        need(not re.search(r'Fatal:|FATAL:|Error-|\$error', log), log)
        return re.findall(r'^(?:RM |PASS ).*$', log, re.M)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--rtl', action='store_true', help='run VCS')
    parser.add_argument('--icarus', action='store_true', help='run Icarus Verilog')
    parser.add_argument('--record', action='store_true', help='store a new VCS receipt')
    opt = parser.parse_args()
    result, payload = generate()
    receipt = HERE / 'check.json'
    if opt.rtl or opt.record:
        need(run('vcs', payload) == result['trace'], 'VCS trace')
    if opt.icarus:
        need(run('iverilog', payload) == result['trace'], 'Icarus trace')
    if opt.record:
        receipt.write_text(json.dumps(result, indent=2) + '\n')
    else:
        need(result == json.loads(receipt.read_text()), 'receipt mismatch')
    print(result['trace'][-1], 'ties', result['ties'], 'max occupancy', result['fifo'])


if __name__ == '__main__':
    main()
