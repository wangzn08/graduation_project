"""第 34 轮。冻结 zeta，分别只禁止提前启动或只替换 RS，再按第 0 组配对计拍。"""
from argparse import ArgumentParser
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import json
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(ROOT/'verification'))
from common import BUILD, digest, dump, identity, reference, require, sha, split, verify_compile
from check import inspect_log, verify
from run import execute, stage

ARCHIVE = (ROOT/'evidence').is_dir()
ZETA = '986826b098376e503737b7fad55cd8bd68547f6e65ebcb964864a011fa4e3cb2'
TOP = 'rtl/kem/hqc_tri_kem.sv'
RS = 'rtl/decaps/decoding/rs/hqc_rs_forward.sv'
CHANGES = {'late': TOP, 'fold': RS}


def altered(source, name):
    files = {key: (source/key).read_bytes() for key in identity(source)['rtl']}
    path = CHANGES[name]
    if name == 'late':
        old = b'if(sample_done || sample_early)'
        require(files[path].count(old) == 1, 'early condition')
        files[path] = files[path].replace(old, b'if(sample_done)')
    else:
        files[path] = (ROOT/'codec/fold/hqc_rs_forward.sv').read_bytes()
    require([k for k in files if files[k] != (source/k).read_bytes()] == [path], name)
    return files


def prepare(args):
    base = args.build/'verification/zeta'
    require(identity(base/'snapshot')['rtl_sha256'] == ZETA, 'unexpected zeta')
    data, _ = reference(args.source33)
    # 复用正式 smoke 的前四个分片。第四个分片只取前两条，刚好止于 HQC-5 的 u 翻转。
    blocks = {}
    for i, (_, records) in enumerate(split(data, 'smoke', 12)[:4]):
        if i == 3:
            records = records[:2]
        raw = f'{len(records)}\n'.encode() + b''.join(entry[1] for entry in records)
        blocks[f'part{i:02d}'] = (raw, records)
    return base, blocks


def simulate(args):
    base, blocks = prepare(args)
    verify_compile(base, live=False)
    work = args.build/'ablation'
    work.mkdir()
    for name in CHANGES:
        with TemporaryDirectory(dir=work) as tmp:
            src = Path(tmp)
            for path, text in altered(base/'snapshot', name).items():
                (src/path).parent.mkdir(parents=True, exist_ok=True)
                (src/path).write_bytes(text)
            meta = stage(work/name, src)
            print(name, meta['snapshot']['rtl_sha256'], flush=True)

    def part(job):
        name, label = job
        target = work/name
        raw, records = blocks[label]
        execute(target, target/label, raw)
        inspect_log(target/label/'run.log', records)
        print('PASS', name, label, flush=True)

    jobs = [(name, key) for key in ('part02', 'part03', 'part01', 'part00') for name in CHANGES]
    with ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(part, jobs))


def predict(name, row):
    op, idx = row['op'], row['level']//2
    if name == 'late':
        # PROBE、w 次 CAPTURE/RESOLVE、NEXT，下一拍才能观察到 done。
        w = (76, 114, 150)[idx]
        return 0 if op == 'keygen' else 2*w + 2
    # compact 对每个消息字节依次扫描定位式、Z 各 G 组，再发出校正消息。
    groups, size = ((2, 16), (3, 24), (4, 32))[idx]
    return -(2*groups*size+1) if op in ('decaps', 'invalid_u') else 0


def audit(args):
    import csv
    base, blocks = prepare(args)
    smoke = SimpleNamespace(tag='zeta', trial=base, suite='smoke', source33=args.source33, data33=None)
    certified = verify(smoke)
    require(certified['shards'] == 12 and certified['rtl_sha256'] == ZETA, 'smoke')
    with (base/'smoke/measurements.csv').open() as f:
        original = list(csv.DictReader(f))[:12]
    signatures = verify_compile(base, live=False)
    work = args.build/'ablation'
    report = dict(zeta=ZETA, smoke=digest(base/'smoke/summary.json'), generator=digest(Path(__file__)),
                  sessions={}, levels={})
    for name in CHANGES:
        trial = work/name
        compiled = verify_compile(trial, live=args.run)
        for key in ('bench', 'command', 'models'):
            require(compiled[key] == signatures[key], (name, key))
        expected = altered(base/'snapshot', name)
        require(set(compiled['snapshot']['rtl']) == set(expected), 'RTL file list')
        for path, data in expected.items():
            require((trial/'snapshot'/path).read_bytes() == data, (name, path))
        item = dict(change=CHANGES[name], rtl=compiled['snapshot']['rtl_sha256'],
                    before=signatures['snapshot']['rtl'][CHANGES[name]],
                    after=compiled['snapshot']['rtl'][CHANGES[name]],
                    compile=digest(trial/'compile.json'), shards={})
        report['sessions'][name] = item
        require({p.name for p in trial.glob('part*')} == set(blocks), 'shard set')
        offset = 0
        for label, (raw, entries) in blocks.items():
            folder = trial/label
            if args.run:
                require((folder/'vectors.txt').read_bytes() == raw, (label, 'vectors'))
            log = folder/'run.log'
            measured = inspect_log(log, entries)
            item['shards'][label] = dict(commands=len(entries), vectors=sha(raw), log=digest(log))
            for row in measured:
                old = original[offset]
                offset += 1
                level, op = str(row['level']), row['op']
                tag = (name, label, level, op)
                require(row['case'] == 0 and row['stall'] == 0 and old['part'] == label, tag)
                # 除启动和输出时刻外，操作次序、输入停顿、采样及 FO 统计逐项相同。
                delta = row['core'] - int(old['core'])
                require(delta == predict(name, row), (tag, 'unexpected delta', delta))
                for key, value in row.items():
                    if key in ('core', 'first_output', 'elapsed', 'elapsed_without_stalls'):
                        require(value == int(old[key])+delta, (tag, key))
                    elif key == 'saved_core':
                        require(value == int(old[key])-delta, (tag, key))
                    else:
                        require(str(value) == old[key], (tag, key))
                group = report['levels'].setdefault(level, {})
                cell = group.setdefault(op, dict(zeta=int(old['core']), zeta_elapsed=int(old['elapsed'])))
                cell[name] = row['core']
                cell[name+'_elapsed'] = row['elapsed']
                cell[name+'_delta'] = delta
        require(offset == len(original) == 12, 'missing commands')
    require(set(report['levels']) == {'1', '3', '5'}, 'missing level')
    ops = ('keygen', 'encaps', 'decaps', 'invalid_u')
    for level, group in report['levels'].items():
        require(tuple(group) == ops and group['decaps'] == group['invalid_u'], level)
        group['valid_total'] = {key:sum(group[op][key] for op in ops[:3]) for key in group['keygen']}
        print('HQC-'+level, group['valid_total'])
    output = work/'results.json'
    if args.run:
        with output.open('x') as f:
            f.write(dump(report))
    require(output.read_bytes() == dump(report).encode(), 'ablation summary')
    print('PASS zeta #0, 12 controls and 24 single-variable RTL commands')


def main():
    cli = ArgumentParser(description=__doc__)
    cli.add_argument('--run', action='store_true', help='在新建 ablation 构建目录下编译并运行两版原语 RTL')
    cli.add_argument('--build', type=Path, default=ROOT/'evidence' if ARCHIVE else BUILD.parent)
    cli.add_argument('--source33', type=Path,
                     default=ROOT/'reference/thirtythird' if ARCHIVE else ROOT.parent/'thirtythird')
    args = cli.parse_args()
    args.build = args.build.resolve()
    if args.run:
        simulate(args)
    audit(args)


if __name__ == '__main__':
    main()
