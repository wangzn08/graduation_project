"""第 34 轮。复核 Keccak 末行融合的输入绑定，按需重跑两组 SAT 和原语计数。"""
from argparse import ArgumentParser
from collections import Counter
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ACCEL = HERE.parent/'verification/accel'
sys.path.insert(0, str(ACCEL))
from vector import packed_hash, replace
from common import digest, require, sha

RTL = 'rtl/shared/hash/hqc_keccak_round.v'
EVIDENCE = HERE/'evidence.json'
SHAPE = """read_verilog -sv -lib cells.sv
read_verilog -sv original.v
chparam -set PACKED_UPDATE 1 -set FUSED_CHI 0 hqc_keccak_round
prep -top hqc_keccak_round
write_json net.json
"""


def prepare(baseline):
    original = baseline.read_text()
    candidate = (HERE/RTL).read_text()
    require(candidate != original, 'baseline must be the original round')
    common = {name: (ACCEL/name).read_text() for name in ('cells.sv', 'hash.ys', 'hash.sv')}
    common['original.v'] = candidate
    comparisons = {'baseline': original, 'fast': packed_hash(candidate)}
    tests = {}
    for key, other in comparisons.items():
        other = replace(other, 'module hqc_keccak_round (', 'module vector_round (')
        tests[key] = {**common, 'vector.v': other}
    return tests


def signature(baseline, tests):
    return dict(original=digest(baseline), candidate=digest(HERE/RTL),
                generator=digest(ACCEL/'vector.py'), count_script=sha(SHAPE.encode()),
                inputs={key: {k: sha(v.encode()) for k, v in files.items()}
                        for key, files in tests.items()})


def execute(tool, files, script, decode):
    with TemporaryDirectory(dir=HERE) as folder:
        directory = Path(folder)
        for name, text in files.items():
            (directory/name).write_text(text)
        result = subprocess.run([tool, '-Q', script], cwd=directory,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if result.returncode:
            raise RuntimeError(result.stdout[-2000:].decode(errors='replace'))
        return decode(directory, result.stdout)


def summarize(_, raw):
    text = raw.decode()
    tokens = ('Import proof-constraint:', 'Solving problem with ', 'SAT proof finished',
              'End of script. Logfile hash:', 'Yosys ')
    selected = [line for line in text.splitlines() if line.startswith(tokens)]
    require('ERROR:' not in text and 'FAIL!' not in text, 'Yosys failure')
    return dict(log_sha256=sha(raw), result=selected)


def metrics(directory, _):
    design = json.loads((directory/'net.json').read_bytes())['modules']['hqc_keccak_round']
    cells = design['cells']
    counts = Counter(k.split('.')[-1] for k, c in cells.items() if c['type'] in ('LUT6', 'LUT6_2'))
    delta = {pin for k, v in design['netnames'].items() if k.startswith('d[') for pin in v['bits']}
    degree = Counter(bit for cell in cells.values() for port, bits in cell['connections'].items()
                     if port.startswith('I') for bit in bits if bit in delta)
    require(len(delta) == 320 and set(degree) == delta and len(set(degree.values())) == 1, 'delta')
    if 'u_chi' in counts:
        state = set(design['ports']['state_in']['bits'])
        outputs = set()
        for name, cell in cells.items():
            if not name.endswith('.u_chi'):
                continue
            wires = cell['connections']
            for j in range(6):
                require(wires['I'+str(j)][0] in (delta if j % 2 else state), name)
            outputs.update(wires['O'])
        require(outputs == set(design['ports']['state_out']['bits'][1280:]), 'last row drivers')
    return dict(primitives=dict(sorted(counts.items())), delta_consumers=degree.most_common(1)[0][1],
                inferred_and=sum(cell['type']=='$and' for cell in cells.values()))


def structure(tool, path):
    return execute(tool, {'cells.sv': (ACCEL/'cells.sv').read_text(), 'original.v': path.read_text(),
                          'count.ys': SHAPE}, 'count.ys', metrics)


def validate(record, expected):
    require(record['signature'] == expected, 'source or SAT inputs changed')
    require(record['structure'] == {
        'original': dict(primitives=dict(u_chi_pair=192, u_delta=160, u_theta=800, u_update=1088),
                         delta_consumers=5, inferred_and=128),
        'candidate': dict(primitives=dict(u_chi=320, u_chi_pair=64, u_delta=160, u_theta=640, u_update=1088),
                          delta_consumers=7, inferred_and=64),
    }, 'primitive counts')
    for key in ('baseline', 'fast'):
        receipt = record['proofs'][key]
        lines = receipt['result']
        require(re.fullmatch('[0-9a-f]{64}', receipt['log_sha256']) and
                lines.count("Import proof-constraint: \\bad = 1'0") == 1 and
                lines.count('SAT proof finished - no model found: SUCCESS!') == 1 and
                any(v.startswith('End of script. Logfile hash:') for v in lines), key)


def main(args):
    tests = prepare(args.baseline)
    expected = signature(args.baseline, tests)
    record = json.loads(EVIDENCE.read_bytes())
    validate(record, expected)
    print('PASS input hashes and archived SAT summaries')
    if args.replay:
        fresh = dict(signature=expected,
                     structure={k: structure(args.yosys, path)
                                for k, path in [('original', args.baseline), ('candidate', HERE/RTL)]},
                     proofs={k: execute(args.yosys, files, 'hash.ys', summarize)
                             for k, files in tests.items()})
        validate(fresh, expected)
        print('PASS regenerated cell counts and SAT for baseline and accelerated model')


if __name__ == '__main__':
    cli = ArgumentParser(description=__doc__)
    cli.add_argument('--baseline', type=Path, default=HERE.parent/RTL)
    cli.add_argument('--replay', action='store_true')
    cli.add_argument('--yosys', default='yosys')
    main(cli.parse_args())
