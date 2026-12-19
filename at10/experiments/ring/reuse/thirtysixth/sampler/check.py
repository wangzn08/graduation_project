"""第 36 轮。逐拍核对采样器、首组位置读取及两种提前启动信号。"""
import argparse
import csv
from hashlib import sha256
import importlib.util
import io
import json
from pathlib import Path
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OLD = ROOT.parent/'thirtyfifth'
BASE = ROOT.parent/'thirtyfourth'
LUT = OLD/'candidates/lut'
STREAM = OLD/'candidates/stream'
SAMPLER = Path('rtl/shared/sampler/hqc_tri_support.sv')
RTL = ROOT/'candidates/retain'/SAMPLER
REF = OLD/SAMPLER
CELLS = BASE/'verification/accel/cells.sv'
TRACE = HERE/'observations.csv'
RECEIPT = HERE/'results.json'
FIELDS = 'trial case enc level weight elapsed stalls last_y y_ready early half_ready done reads y_retry x_retry retry_reads'.split()
spec = importlib.util.spec_from_file_location('stream35', STREAM/'check.py')
stream = importlib.util.module_from_spec(spec)
spec.loader.exec_module(stream)
require, digest = stream.require, stream.digest
alpha = stream.watch.alpha


def run(data, meta):
    """只在临时目录组合标准采样台、旧版、逐拍观测器及新的两个信号。"""
    with tempfile.TemporaryDirectory(dir=HERE) as tmp:
        local = Path(tmp)
        (local/'retain').mkdir()
        (local/'retain/hqc_tri_support.sv').write_bytes(RTL.read_bytes())
        staged = local/'stream'
        staged.mkdir()
        (staged/'stream.svh').write_bytes((STREAM/'stream.svh').read_bytes())
        bench = local/'bench.sv'
        raw = alpha.TB.read_text()
        require(raw.count('wire take, done;') == raw.count('endmodule') == 1, 'standard bench')
        pulses = local/'pulses.txt'
        watch = (HERE/'ready.svh').read_text().replace('PULSE_FILE', str(pulses))
        extra = (LUT/'compare.svh').read_text() + '\n' + watch + '\n'
        bench.write_text(raw.replace('wire take, done;', 'wire y_ready, half_ready;\n    wire take, done;')
                         .replace('endmodule', extra+'endmodule'))
        original = REF.read_text()
        require(original.count('module hqc_tri_support') == 1, 'reference signature')
        observer = local/'observer.sv'
        observer.write_text(stream.watch.WATCH.read_text()+'\n'+CELLS.read_text()+'\n'+
                            original.replace('module hqc_tri_support', 'module hqc_tri_support_golden'))
        saved = stream.HERE, stream.TAGS, stream.watch.WATCH, alpha.TB, tempfile.tempdir
        try:
            stream.HERE, stream.TAGS = staged, ('retain',)
            stream.watch.WATCH, alpha.TB, tempfile.tempdir = observer, bench, str(local)
            stats, counts = stream.simulate('retain', data, meta)
        finally:
            stream.HERE, stream.TAGS, stream.watch.WATCH, alpha.TB, tempfile.tempdir = saved
        lines = pulses.read_text().splitlines()
    output = io.StringIO()
    writer = csv.writer(output, lineterminator='\n')
    writer.writerow(FIELDS)
    for i, ((case, enc, level, _), row) in enumerate(zip(meta, lines, strict=True)):
        index, *events = map(int, row.split())
        require(index == i and len(events) == 9, 'event count')
        writer.writerow([i, case, enc, level, alpha.PARAMS[level][1+enc], *stats[case, enc, level], *events])
    return output.getvalue().encode(), counts


def retries(words, n, weight):
    """按字节流重新区分 y 和 x 的重复抽样。阈值截断不计入重复。"""
    raw = b''.join(bytes.fromhex(s)[::-1] for s in words)
    offset = 0
    losses = []
    for _ in range(2):
        have = set()
        repeated = 0
        while len(have) < weight:
            require(offset+3 <= len(raw), 'short secret stream')
            candidate = int.from_bytes(raw[offset:offset+3], 'little')
            offset += 3
            if candidate < (2**24 // n)*n:
                accepted = candidate % n
                repeated += int(accepted in have)
                have.add(accepted)
        losses.append(repeated)
    return losses


def summarize(data, meta, raw, counts):
    previous = json.loads((LUT/'results.json').read_bytes())
    require(previous['rtl'] == digest(REF), 'reference RTL')
    files = [BASE/'sampler'/f for f in ('check.py', 'seeds.txt', 'tb_hqc51_sampler.sv',
             'fast/check.py', 'fast/watch.sv', 'finish/early.svh')]
    files.extend([STREAM/'check.py', STREAM/'stream.svh', LUT/'compare.svh', CELLS])
    sources = {str(p.relative_to(ROOT.parent)): digest(p) for p in files}
    require(all(previous['sources'][k] == v for k, v in sources.items()), 'reference bench')
    for path in (REF, RTL, LUT/'results.json', HERE/'check.py', HERE/'ready.svh'):
        sources[str(path.relative_to(ROOT.parent))] = digest(path)
    require(previous['trials'] == len(meta) == 624 and previous['resets'] == 2, 'coverage')
    require(sha256(data).hexdigest() == previous['vectors'] and counts == previous['counts'],
            'input or assertion totals')
    lines = iter(data.decode().splitlines())
    require(next(lines) == '624', 'vector count')
    table = csv.reader(io.StringIO(raw.decode()))
    require(next(table) == FIELDS, 'columns')
    stats = []
    levels = {}
    for level in alpha.PARAMS:
        levels[str(level)] = dict(secret=[], ephemeral=[])
    for index, ((case, enc, level, expected), row) in enumerate(zip(meta, table, strict=True)):
        n, ws, we = alpha.PARAMS[level]
        weight = we if enc else ws
        require(row[:5] == list(map(str, [index, case, enc, level, weight])), 'metadata')
        elapsed, waits, last_y, y, early, half, done, reads, dy, dx, hits = map(int, row[5:])
        require(0 <= waits < elapsed == done+1, ('duration', index))
        stats.append([elapsed, waits])
        header = next(lines).split()
        require(int(header[3]) == expected[0], 'word count')
        words = [next(lines) for _ in range(expected[0])]
        for _ in range(expected[1]):
            next(lines)
        target = levels[str(level)]
        if enc:
            require(last_y == y == -1 and early > 0 and half-early == done-half == weight+1,
                    ('half', index))
            require(reads == weight and dy == dx == hits == 0, ('half reads', index))
            target['ephemeral'].append(done-half)
        else:
            require(early == half == -1 and y == last_y+1 and last_y > 0, ('y', index))
            require(reads == done-y-1 and reads >= weight and hits == dx, ('y reads', index))
            require(retries(words, n, weight) == [dy, dx] and dy+dx == expected[3], ('retry', index))
            target['secret'].append([done-y, reads, hits])
    require(next(lines, None) is None, 'extra vectors')
    all_cycles = sha256(json.dumps(stats).encode()).hexdigest()
    require(all_cycles == previous['all_cycles'], 'elapsed and stalls')
    summary = {}
    for level, (_, ws, we) in alpha.PARAMS.items():
        rows = levels[str(level)]
        secret = rows['secret']
        intervals, checked, hits = zip(*secret, strict=True)
        require(len(secret) == len(rows['ephemeral']) == 104 and hits[102] == 257, 'directed coverage')
        summary[str(level)] = dict(y_weight=ws, y_min=min(intervals), y_max=max(intervals),
                kat_y_mean=sum(intervals[:100])/100, late_y=intervals[102], y_reads=sum(checked),
                x_retry_reads=sum(hits), max_x_retries=max(hits), r1_weight=we,
                half_min=min(rows['ephemeral']), half_max=max(rows['ephemeral']), r2_reads=104*we)
    return dict(sources=sources, vectors=previous['vectors'], all_cycles=all_cycles,
                observations=sha256(raw).hexdigest(), trials=624, resets=2, levels=summary, counts=counts)


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    group = cli.add_mutually_exclusive_group()
    group.add_argument('--simulate', action='store_true', help='Icarus 逐拍重跑两个版本')
    group.add_argument('--record', action='store_true', help='首次运行并写入实测记录')
    args = cli.parse_args()
    vectors, events = alpha.vectors()
    if args.simulate or args.record:
        observed, watched = run(vectors, events)
    else:
        observed = TRACE.read_bytes()
        watched = json.loads(RECEIPT.read_bytes())['counts']
    result = summarize(vectors, events, observed, watched)
    if args.record:
        require(not TRACE.exists() and not RECEIPT.exists(), 'existing receipt')
        with TRACE.open('xb') as out:
            out.write(observed)
        with RECEIPT.open('x') as out:
            out.write(json.dumps(result, indent=2)+'\n')
    require(observed == TRACE.read_bytes() and result == json.loads(RECEIPT.read_bytes()), 'receipt')
    print('PASS retain vs LUT, 624 requests, 2 interruptions')
    for key, row in result['levels'].items():
        print('HQC-'+key, 'y to done', row['y_min'], row['y_max'], 'half to done', row['half_max'],
              'reads during x retries', row['x_retry_reads'])
