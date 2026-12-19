"""第 36 轮。三档 codec 逐帧与第 35 轮 LUT 版比较，支持独立 Icarus 和 Yosys 重跑。"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROUNDS = HERE.parents[2]
OLD = ROUNDS/'thirtyfifth'
PRIOR = ROUNDS/'thirtyfourth'
DATA = PRIOR/'evidence/codec/compact'
if not DATA.is_dir():
    DATA = ROUNDS.parents[2]/'build/reuse/thirtyfourth/codec/compact'
RM = Path('rtl/decaps/decoding/rm/hqc_tri_rm.sv')
RS = Path('rtl/decaps/decoding/rs/hqc_rs_forward.sv')
LUT = OLD/'rtl'
INV = LUT/'decaps/decoding/rs/hqc_rs_inverse.sv'
TX = [OLD/'rtl/shared/codec/hqc_tri_encode.sv', LUT/'shared/codec/hqc_tri_generator.sv']
CELLS = PRIOR/'verification/accel/cells.sv'
BENCHES = [PRIOR/'codec/tb_codec.sv', PRIOR/'codec/fold/tb_rs.sv']
INPUT = ['streams.txt', 'rs/input.txt']
MAPPER = PRIOR/'codec/area.py'
BASE = OLD/'codec/results.json'
RESULTS = HERE/'results.json'


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def simulate(i):
    files = [CELLS, HERE/RS, INV]
    if i == 0:
        files.extend([HERE/RM, *TX])
    tb = BENCHES[i]
    with TemporaryDirectory(dir=HERE) as tmp:
        shutil.copyfile(DATA/INPUT[i], Path(tmp)/Path(INPUT[i]).name)
        subprocess.run(['iverilog', '-g2012', '-s', tb.stem, '-o', 'sim.vvp', *files, tb],
                       cwd=tmp, check=True)
        output = subprocess.check_output(['vvp', 'sim.vvp'], cwd=tmp, text=True)
    require('FATAL' not in output, tb)
    return [line for line in output.splitlines() if line.startswith(('FRAME ', 'PASS '))]


def mapping(yosys):
    spec = importlib.util.spec_from_file_location('codec_area', MAPPER)
    area = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(area)
    tool = yosys or shutil.which('yosys') or shutil.which('yowasp-yosys') or area.WASM
    reports = {}
    with TemporaryDirectory(dir=HERE) as tmp:
        for name, base in [('lut', OLD), ('codec', HERE)]:
            reports[name] = {}
            source = Path(tmp)/name
            for path, top in [(base/RM, RM.stem), (base/RS, RS.stem), (INV, RS.stem)]:
                dest = source/area.TOPS[top]
                dest.mkdir(exist_ok=True, parents=True)
                shutil.copyfile(path, dest/path.name)
            for top in (RM.stem, RS.stem):
                info = area.synth(tool, source, top, source/top)
                info['primitive_chain'] = list(info['primitive_chain'])
                reports[name][top] = info
    return reports


def receipt(log, reports):
    reference = json.loads(BASE.read_bytes())
    require(log == reference['log'], 'different FRAME or PASS record')
    require(len(log[0]) == 109 and log[0][-1] == 'PASS frames=108 words=31248 resets=18'
            and log[1] == ['PASS frames=582 bytes=13968 aborts=31 tail=499/694/1379'], 'coverage')
    sources = {}
    for path in [OLD/RM, OLD/RS, INV, *TX, CELLS, *BENCHES]:
        key = str(path.relative_to(ROUNDS))
        sources[key] = digest(path)
        original = key.replace('thirtyfifth/rtl/', 'thirtyfifth/candidates/lut/rtl/') if path in (INV, TX[1]) else key
        require(sources[key] == reference['sources'][original], key)
    for path in [HERE/RM, HERE/RS, MAPPER, BASE, Path(__file__).resolve()]:
        sources[str(path.relative_to(ROUNDS))] = digest(path)
    streams = {f: digest(DATA/f) for f in INPUT}
    for f in INPUT:
        require(streams[f] == reference['compact'][f], f)
    for tag in ('lut', 'codec'):
        for name in (RM.stem, RS.stem):
            row = reports[tag][name]
            cells = row['cells']
            require(not any(key.startswith(('DSP', 'RAMB')) for key in cells), name)
            require(sum(cells.get(f'LUT{i}', 0) for i in range(1, 7)) == row['lut']
                    and sum(v for k, v in cells.items() if k.startswith('FD')) == row['ff'], name)
    return dict(sources=sources, streams=streams, log=log, mapping=reports)


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--simulate', action='store_true', help='用 Icarus 重跑两套测试')
    cli.add_argument('--map', action='store_true', help='用 Yosys 0.48 重跑两组独立映射')
    cli.add_argument('--yosys', help='Yosys 0.48 或 yowasp-yosys 的绝对路径')
    cli.add_argument('--record', action='store_true', help='重跑后写入全新回执')
    args = cli.parse_args()
    old = {} if args.record else json.loads(RESULTS.read_bytes())
    if args.simulate or args.record:
        with ThreadPoolExecutor(max_workers=2) as pool:
            log = list(pool.map(simulate, range(2)))
    else:
        log = old['log']
    mapped = mapping(args.yosys) if args.map or args.record else old['mapping']
    result = receipt(log, mapped)
    if args.record:
        with RESULTS.open('x') as file:
            file.write(json.dumps(result, indent=2) + '\n')
    require(result == json.loads(RESULTS.read_bytes()), 'codec receipt')
    for name in (RM.stem, RS.stem):
        for tag in ('lut', 'codec'):
            info = mapped[tag][name]
            print(tag, name, 'LUT1-6', info['lut'], 'FF', info['ff'],
                  'primitive chain', len(info['primitive_chain']))
    print(*(test[-1] for test in log), sep='\n')
