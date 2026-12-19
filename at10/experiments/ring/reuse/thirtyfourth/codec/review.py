"""核对第 34 轮编解码器的 RTL 摘要、逐帧日志、时钟拍数与 Yosys 原语计数。"""
import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path

import area
import check


def require(condition, problem):
    if not condition:
        raise ValueError(problem)


def read(file):
    return json.loads(file.read_bytes())


def calculate(root, old):
    runs = read(root/'results.json')
    maps = read(root/'area/results.json')
    versions = {}
    for name in ('previous', 'pipeline', 'fold', 'compact'):
        run = runs[name]
        rtl = old/'rtl' if name == 'previous' else check.ROOT/'rtl'
        alt = name in ('fold', 'compact')
        logs = (root/name/'run.log').read_text().splitlines()
        rs_logs = (root/name/'rs/run.log').read_text().splitlines()
        expected = 'PASS frames=582 bytes=13968 aborts=31 tail='+'/'.join(map(str, check.TAIL[name]))
        require(run['rs'] == expected and rs_logs.count(expected) == 1, (name, 'RS'))
        require(run['stream'] == 'PASS frames=108 words=31248 resets=18'
                and logs.count(run['stream']) == 1, (name, 'streams'))
        data = [list(map(int, s.split()[1:])) for s in logs if s.startswith('FRAME ')]
        require(len(data) == 108, (name, 'count'))
        for i, (frame, m, peak, end, rm, rs, enc) in enumerate(data):
            require((i, i%3) == (frame, m), (name, i))
            level = run[f'HQC-{2*m+1}']
            require(enc == level['encoder'] and rs-rm == level['rs_after_rm'] == check.TAIL[name][m]+1,
                    (name, i, 'latency'))
            if (i//3)%4 != 3:
                idx = (i//3)%4
                require(rm-end == level['rm_after_input'][idx] and rs-end == level['total_tail'][idx],
                        (name, i, 'tail'))
            require(peak <= level['max_fifo'], (name, i, 'FIFO'))
        sources = {}
        counts = Counter()
        chains = {}
        for top, sub in area.TOPS.items():
            slot = name if not alt or top=='hqc_rs_forward' else 'pipeline'
            for path in (rtl/sub).glob('*.sv'):
                if alt and path.stem == 'hqc_rs_forward':
                    path = check.HERE/name/path.name
                sources[path.name] = sha256(path.read_bytes()).hexdigest()
            report = read(root/'area'/slot/top/'cells.json')
            entry = maps[name][top]
            cells = report['design']['num_cells_by_type']
            require(entry['cells'] == cells and entry['version'] == report['creator'],
                    (name, top, 'mapping'))
            counts.update(cells)
            chains[top] = len(entry['primitive_chain'])
        require(sources == run['sha256'], (name, 'RTL'))
        versions[name] = dict(run, primitives={key: counts[key] for key in
                              ('CARRY4', 'MUXF7', 'MUXF8', 'RAM32M', 'RAM64M', 'SRL16E')},
                              logic_lut=sum(counts['LUT'+str(i)] for i in range(1, 7)),
                              ff=sum(v for k,v in counts.items() if k.startswith('FD')),
                              chain_length=chains)
    return dict(versions=versions, yosys=maps['compact']['hqc_rs_forward']['version'],
                fifo_bound=[check.fifo_bound(n,c) for n,_,c in check.LEVELS])


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--build', type=Path, default=check.BUILD)
    parser.add_argument('--source33', type=Path, default=check.ROOT.parent/'thirtythird')
    parser.add_argument('--record', action='store_true', help='首次保存，不覆盖原记录')
    args = parser.parse_args()
    data = calculate(args.build, args.source33)
    dest = check.HERE / 'results.json'
    if args.record:
        with dest.open('x') as file:
            file.write(json.dumps(data, sort_keys=True, indent=2)+'\n')
    require(read(dest) == data, 'stale codec summary')
    for name, row in data['versions'].items():
        print(name, row['logic_lut'], row['ff'], [row[f'HQC-{l}']['total_tail'][1] for l in (1,3,5)])
    print('PASS codec')
