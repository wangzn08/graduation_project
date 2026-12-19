"""第 36 轮。与 theta 的 sponge 逐拍对照，按需做 Xilinx 无 DSP 结构估算。"""
from argparse import ArgumentParser
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import os
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
PRIOR = HERE.parents[2]/'thirtyfifth'
sys.path.insert(0, str(PRIOR.parent/'thirtyfourth/verification/accel'))
from vector import packed_hash, replace

BASE = Path('rtl/shared/hash/hqc_tri_sponge.sv')
ROUND = PRIOR/'candidates/theta/rtl/shared/hash/hqc_keccak_round.v'


def run(root, command):
    result = subprocess.run(command, cwd=root, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, errors='replace')
    if result.returncode:
        raise RuntimeError(result.stdout[-2000:])
    return result.stdout


def simulate(root):
    before = (PRIOR/BASE).read_text()
    (root/'old.sv').write_text(replace(before, 'module hqc_tri_sponge (', 'module reference_sponge ('))
    (root/'packed.v').write_text(packed_hash(ROUND.read_text()))
    unisim = Path(os.environ['VIVADO_HOME'])/'data/verilog/src/unisims'

    def branch(name, options):
        run(root, ['iverilog', '-g2012', '-s', 'tb_sponge', '-o', name+'.vvp',
                   HERE/'tb_sponge.sv', 'old.sv', HERE/BASE, 'packed.v', *options])
        output = run(root, ['vvp', name+'.vvp'])
        if 'PASS frames=24 ' not in output:
            raise RuntimeError(output)
        print(name, output.splitlines()[0], flush=True)

    with ThreadPoolExecutor(max_workers=2) as pool:
        rtl = pool.submit(branch, 'rtl', [])
        synth = pool.submit(branch, 'unisim', ['-DSYNTHESIS', unisim/'MUXF7.v', unisim/'MUXF8.v'])
        rtl.result()
        synth.result()


def mapping(root, tool, name, design):
    shutil.copyfile(ROUND, root/'round.v')
    shutil.copyfile(design, root/'sponge.sv')
    run(root, [tool, '-Q', '-p', 'read_verilog -sv -DSYNTHESIS round.v sponge.sv; '
               'synth_xilinx -family xc7 -top hqc_tri_sponge -noiopad -noclkbuf -nodsp -flatten; '
               'write_json mapped.json'])
    cells = json.loads((root/'mapped.json').read_text())['modules']['hqc_tri_sponge']['cells']
    types = Counter(cell['type'] for cell in cells.values())
    counts = [sum(n for kind, n in types.items() if kind.startswith(prefix))
              for prefix in ('LUT', 'FD', 'MUXF7', 'MUXF8', 'DSP')]
    print(name, 'LUT=%d FF=%d MUXF7=%d MUXF8=%d DSP=%d' % tuple(counts), flush=True)
    if counts[-1]:
        raise RuntimeError('unexpected DSP')
    if name == 'hash':
        signal = lambda cell, pin: cell['connections'][pin][0]
        drivers = {signal(cell, 'O'): cell['type'] for cell in cells.values()
                   if 'O' in cell['connections']}
        taps = Counter((cell['type'], drivers.get(signal(cell, pin))) for key, cell in cells.items()
                       if 'read_group' in key and cell['type'] in ('MUXF7', 'MUXF8')
                       for pin in ('I0','I1'))
        if taps != {('MUXF7','LUT6'): 1024, ('MUXF8','MUXF7'): 512}:
            raise RuntimeError(('unexpected read_group inputs', taps))
        print('read_group inputs', dict(taps), flush=True)


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--map', action='store_true', help='额外运行两份无 DSP 映射')
    parser.add_argument('--yosys', default=shutil.which('yosys') or 'yowasp-yosys')
    args = parser.parse_args()
    with TemporaryDirectory(dir=HERE, prefix='.trial-') as tmp:
        root = Path(tmp)
        simulate(root)
        if args.map:
            mapping(root, args.yosys, 'theta', PRIOR/BASE)
            mapping(root, args.yosys, 'hash', HERE/BASE)
