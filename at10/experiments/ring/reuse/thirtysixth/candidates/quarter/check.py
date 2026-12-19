"""第 36 轮 quarter。在原采样台保留全部检查，增测四分之一处的 r2 重读。"""
import argparse
import csv
import io
import importlib.util
import json
from pathlib import Path
from tempfile import TemporaryDirectory
from hashlib import sha256

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PREV = ROOT/'sampler'
RTL = HERE/'rtl/shared/sampler/hqc_tri_support.sv'
TRACE = HERE/'quarter.csv'
RECEIPT = HERE/'results.json'
HEADERS = 'trial early quarter_ready committed next_index half_ready done r2_reads first_read last_read r1_total'
spec = importlib.util.spec_from_file_location('retain_sampler', PREV/'check.py')
retain = importlib.util.module_from_spec(spec)
spec.loader.exec_module(retain)
require = retain.require


def simulate(data, meta):
    """首个实例运行原有监视器，副本独立读取，测试数据和驱动时钟相同。"""
    save = retain.HERE, retain.RTL, retain.alpha.TB
    with TemporaryDirectory(dir=HERE) as temp:
        stage = Path(temp)
        standard = retain.alpha.TB.read_text()
        require(standard.count('wire take, done;') == 1, 'unexpected bench')
        bench = stage/'bench.sv'
        bench.write_text(standard.replace('wire take, done;', 'wire quarter_ready;\n    wire take, done;'))
        log = stage/'quarter.txt'
        probe = (HERE/'quarter.svh').read_text().replace('QUARTER_FILE', str(log))
        (stage/'ready.svh').write_text((PREV/'ready.svh').read_text()+'\n'+probe)
        try:
            retain.HERE, retain.RTL, retain.alpha.TB = stage, RTL, bench
            old, counts = retain.run(data, meta)
        finally:
            retain.HERE, retain.RTL, retain.alpha.TB = save
        rows = [','.join(line.split()) for line in log.read_text().splitlines()]
    raw = '\n'.join([HEADERS.replace(' ', ','), *rows, '']).encode()
    return raw, old, counts


def verify(data, meta, raw, old, counts):
    require(old == retain.TRACE.read_bytes(), 'retain pulse timing')
    prior = json.loads(retain.RECEIPT.read_bytes())
    require(retain.summarize(data, meta, old, counts) == prior, 'retain receipt')
    traces = csv.reader(io.StringIO(raw.decode()))
    reference = csv.DictReader(io.StringIO(old.decode()))
    require(next(traces) == HEADERS.split(), 'quarter columns')
    groups = {str(level): [] for level in retain.alpha.PARAMS}
    for i, ((case, enc, level, _), row, base) in enumerate(zip(meta, traces, reference, strict=True)):
        ix, early, q, committed, slot, half, done, reads, first, last, total = map(int, row)
        require(ix == i and [early, half, done] == [int(base[k]) for k in ('early', 'half_ready', 'done')],
                ('previous events', i))
        if enc:
            w = retain.alpha.PARAMS[level][2]
            n = (w+3)//4
            require((committed, slot, total) == (n, w-n-1, w), ('r1 count', i))
            require(q-early == 2*n+1 and half-q == w-2*n and done-q == 2*(w-n)+1, ('interval', i))
            require((reads, first, last) == (w, q+2, q+w+1) and last < done, ('r2 timing', i))
            groups[str(level)].append((reads, committed, slot, half-q, done-q, done-last))
        else:
            require((q, committed, slot, reads, first, last, total) == (-1, 0, -1, 0, -1, -1, 0),
                    ('unexpected quarter pulse', i))
    levels = {}
    for level, group in groups.items():
        require(len(group) == 104 and len(set(group)) == 1, ('fixed length', level))
        weight, committed, slot, advance, tail, margin = group[0]
        levels[level] = dict(weight=weight, committed=committed, next_index=slot,
                quarter_to_half=advance, quarter_to_done=tail, last_read_to_done=margin,
                trials=len(group), r2_reads=weight*len(group))
    paths = [RTL, Path(__file__).resolve(), HERE/'quarter.svh', retain.RECEIPT, retain.TRACE]
    sources = {str(p.relative_to(ROOT.parent)): retain.digest(p) for p in paths}
    return dict(trials=prior['trials'], resets=prior['resets'], sources=sources, levels=levels,
                vectors=prior['vectors'], all_cycles=prior['all_cycles'], quarter=sha256(raw).hexdigest())


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    group = cli.add_mutually_exclusive_group()
    group.add_argument('--simulate', action='store_true', help='用 Icarus 重跑两种提前读取时序')
    group.add_argument('--record', action='store_true', help='首次运行并写入回执')
    args = cli.parse_args()
    data, meta = retain.alpha.vectors()
    if args.record or args.simulate:
        events, previous, assertions = simulate(data, meta)
    else:
        events, previous = TRACE.read_bytes(), retain.TRACE.read_bytes()
        assertions = json.loads(retain.RECEIPT.read_bytes())['counts']
    result = verify(data, meta, events, previous, assertions)
    if args.record:
        require(not TRACE.exists() and not RECEIPT.exists(), 'existing quarter trace')
        with TRACE.open('xb') as out:
            out.write(events)
        with RECEIPT.open('x') as out:
            out.write(json.dumps(result, indent=2)+'\n')
    require(events == TRACE.read_bytes() and result == json.loads(RECEIPT.read_bytes()), 'quarter receipt')
    print('PASS quarter, 624 requests, 2 interruptions')
    for level, info in result['levels'].items():
        print('HQC-'+level, 'quarter to half', info['quarter_to_half'],
              'quarter to done', info['quarter_to_done'], 'r2 reads', info['r2_reads'])
