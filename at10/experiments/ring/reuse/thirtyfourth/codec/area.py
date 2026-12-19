"""独立映射到 Xilinx 7 系列原语。计数只作 RTL 比较，不外推频率。"""
from pathlib import Path
import argparse
from functools import lru_cache
import json
import os
import shutil
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
AT10 = (ROOT/'../../../..').resolve()
OUT = AT10 / 'build/reuse/thirtyfourth/codec/area'
WASM = AT10 / '../../tools/proof/bin/yowasp-yosys'
TOPS = {'hqc_tri_rm': 'decaps/decoding/rm', 'hqc_rs_forward': 'decaps/decoding/rs',
        'hqc_tri_encode': 'shared/codec'}


def cone(netlist, top):
    """从寄存器或输入到下一寄存器或输出的最长原语链。异步存储只跟随相应读地址。"""
    module = json.loads(netlist.read_bytes())['modules'][top]
    arcs = {}
    sinks = []
    for cell in module['cells'].values():
        kind = cell['type']
        if kind == '$scopeinfo':
            continue
        ports = cell['connections']
        direction = cell['port_directions']
        inputs = [v for pin, values in ports.items() if direction[pin] == 'input' for v in values]
        if kind.startswith(('FD', 'RAM', 'SRL')):
            sinks.extend(inputs)
        if kind.startswith('FD'):
            continue
        if not kind.startswith(('LUT', 'MUXF', 'INV', 'CARRY4', 'RAM', 'SRL')):
            raise ValueError(kind)
        for pin, values in ports.items():
            if direction[pin] == 'output':
                refs = inputs
                if kind in ('RAM32M', 'RAM64M'):
                    refs = ports['ADDR' + pin[-1]]
                elif kind == 'SRL16E':
                    refs = [ports[f'A{i}'][0] for i in range(4)]
                for v in values:
                    arcs[v] = (kind, refs)

    @lru_cache(None)
    def longest(bit):
        if bit not in arcs:
            return ()
        cell, refs = arcs[bit]
        return max((longest(b) for b in refs), key=len, default=()) + (cell,)

    for port in module['ports'].values():
        if port['direction'] == 'output':
            sinks.extend(port['bits'])
    return max((longest(bit) for bit in sinks), key=len)


def synth(tool, path, top, folder, alternate=None):
    folder.mkdir(exist_ok=True, parents=True)
    sources = sorted((path / TOPS[top]).glob('*.sv'))
    if alternate:
        sources = [HERE / alternate / p.name if p.stem == top else p for p in sources]
    for source in sources:
        shutil.copyfile(source, folder / source.name)
    script = ('read_verilog -sv ' + ' '.join(p.name for p in sources)
              + f'\nsynth_xilinx -family xc7 -flatten -top {top} -noiopad -noclkbuf'
              + '\ntee -o cells.json stat -json -tech xilinx\nwrite_json mapped.json\n')
    (folder / 'map.ys').write_text(script)
    with (folder / 'map.log').open('w') as log:
        subprocess.run([tool, '-Q', 'map.ys'], cwd=folder, stdout=log, stderr=subprocess.STDOUT, check=True)
    report = json.loads((folder / 'cells.json').read_bytes())
    row = report['design']
    cells = row['num_cells_by_type']
    chain = cone(folder / 'mapped.json', top)
    (folder / 'mapped.json').unlink()
    return dict(version=report['creator'], lc=row['estimated_num_lc'],
                primitive_chain=chain,
                lut=sum(cells.get(f'LUT{i}', 0) for i in range(1, 7)),
                ff=sum(n for k, n in cells.items() if k.startswith('FD')), cells=cells)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--yosys', default=os.environ.get('YOSYS', shutil.which('yosys') or
                                                          shutil.which('yowasp-yosys') or WASM))
    args = parser.parse_args()
    cases = {'previous': ROOT.parent / 'thirtythird/rtl', 'pipeline': ROOT / 'rtl',
             'fold': ROOT / 'rtl', 'compact': ROOT / 'rtl'}
    summary = {}
    for name, path in cases.items():
        summary[name] = {}
        for top in TOPS:
            alternate = name if name in ('fold', 'compact') else None
            if alternate and top != 'hqc_rs_forward':
                row = summary['pipeline'][top]
            else:
                row = synth(args.yosys, path, top, OUT / name / top, alternate)
            print(name, top, row['lut'], row['ff'], len(row['primitive_chain']), flush=True)
            summary[name][top] = row
    (OUT / 'results.json').write_text(json.dumps(summary, indent=2, sort_keys=True) + '\n')


if __name__ == '__main__':
    main()
