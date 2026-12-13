"""Compile Verilog RTL and run the matching SystemVerilog testbench."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / 'build'
INFO = json.loads((ROOT / 'docs/source.json').read_text())

def tool(name):
    if os.environ.get('MODELSIM_BIN'):
        return Path(os.environ['MODELSIM_BIN']) / (name + ('.exe' if os.name == 'nt' else ''))
    path = shutil.which(name)
    if path is None:
        raise SystemExit(f'{name} was not found on PATH. Set MODELSIM_BIN.')
    return path

def invoke(name, *args):
    subprocess.run([str(tool(name)), *map(str,args)], cwd=BUILD, check=True)

def sources():
    files = [ROOT / p for p in (ROOT / 'rtl/sources.f').read_text().splitlines()]
    if not files or any(p.suffix != '.v' or not p.is_file() for p in files):
        raise SystemExit('Invalid RTL source list')
    return files

def run(args):
    if args.decoder_stress:
        if args.operation != 'decaps' or args.cases != 6 or args.first_case:
            raise SystemExit('--decoder-stress requires --operation decaps --cases 6 starting at zero.')
    for rom, digest in INFO['roms'].items():
        path = ROOT / 'rtl/data' / rom
        if not path.is_file():
            raise SystemExit(f'Missing decoder ROM: {path}')
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise SystemExit(f'Decoder ROM checksum mismatch: {path}')
    BUILD.mkdir(exist_ok=True)
    if not (BUILD / 'work').exists():
        invoke('vlib', 'work')
    invoke('vlog', '-vlog01compat', '-work', 'work', *sources())
    if args.compile_only:
        return
    modern = INFO['iteration'].startswith('hqc51')
    vendor = 'HQC_VIVADO' in INFO['rtl_defines']
    if vendor:
        vivado = Path(os.environ['VIVADO_HOME']) if 'VIVADO_HOME' in os.environ else None
        if vivado is None:
            raise SystemExit('Set VIVADO_HOME to the Vivado installation directory, for example E:/vivado/Vivado/2022.2.')
        data = vivado / 'data'
        src = data / 'verilog/src'
        unisim = ['FDRE', 'LUT6', 'LUT6_2', 'RAM32M', 'BUFG', 'MMCME2_BASE',
                  'MMCME2_ADV', 'RAMB18E1']
        invoke('vlog', str(src / 'glbl.v'), *(src / f'unisims/{p}.v' for p in unisim))
        invoke('vlog', '-sv', *(data / f'ip/xpm/xpm_{p}/hdl/xpm_{p}.sv' for p in ('cdc','memory')))
    if modern:
        operations = ('keygen', 'encaps', 'decaps') if args.operation == 'all' else (args.operation,)
        vectors = Path(args.vectors).resolve() if args.vectors else ROOT / 'tb/vectors_v51'
        plusargs = [f'+vectors={vectors.as_posix()}', f'+cases={args.cases}']
        if args.first_case:
            if args.operation != 'decaps' or args.first_case + args.cases > 100:
                raise SystemExit('--first-case requires Decaps and a range inside the 100-case KAT.')
            plusargs.append(f'+first_case={args.first_case}')
        tests = [(f'tb_hqc51_{op}', op, f'HQC51 {op.upper()} PASS: cases={args.cases} ', plusargs)
                 for op in operations]
        if args.decoder_stress:
            plusargs.append('+decoder_stress')
            tests = [('tb_hqc51_decaps', 'stress', 'HQC51 DECAPS DECODER STRESS PASS: cases=6 ', plusargs)]
    else:
        if args.operation != 'all':
            raise SystemExit('--operation is supported by the HQC v5.1 testbenches.')
        if args.vectors:
            vectors = Path(args.vectors).resolve()
        else:
            generator = ROOT / 'scripts/generate_multikem_vectors.ps1'
            subprocess.run(['pwsh', '-NoProfile', '-File', str(generator), '-Cases', str(args.cases)],
                           cwd=ROOT, check=True)
            vectors = BUILD / 'vectors'
        tests = []
        for case in range(args.cases):
            name = f'case_{case:02d}'
            case_dir = vectors if args.cases == 1 and (vectors / 'kgs.mem').is_file() else vectors / name
            if not (case_dir / 'kgs.mem').is_file():
                raise SystemExit(f'Missing KEM C vectors in {case_dir}')
            plusargs = [f'+VEC_DIR={case_dir.as_posix()}', '+RUN_REJECT', '+USE_SERIALIZED_CT',
                        '+PROFILE_CSV=' + (BUILD / f'profile_{name}.csv').as_posix()]
            tests.append(('tb_hqc_kem', name, 'SIM RESULT: ALL TESTS PASSED', plusargs))
    defs = ['+define+' + value for value in INFO['tb_defines']]
    invoke('vlog', '-sv', *defs, *sorted((ROOT/'tb').glob('*_pkg.sv')),
           *(ROOT/'tb'/name for name in INFO['testbench_files']))
    for top, name, marker, plusargs in tests:
        log = BUILD / f'{top}_{name}.log'
        modules = [f'work.{top}']
        if vendor:
            modules.append('work.glbl')
        invoke('vsim', '-c', '-quiet', *modules, *plusargs,
               '-do', 'run -all; quit -f', '-l', log)
        result = log.read_text(errors='replace')
        expected = 1 if modern else 3
        missing_reject = '+RUN_REJECT' in plusargs and 'SIM RESULT: FO REJECT PASSED' not in result
        if (result.count(marker) != expected or missing_reject or
                'Failed to open readmem file' in result or '# Errors: 0,' not in result):
            raise SystemExit(f'FAIL {top}. See {log}')
        print(f'PASS {top} {name}', flush=True)

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--compile-only', action='store_true')
    parser.add_argument('--decoder-stress', action='store_true', help='Run six decoder stress vectors from --vectors.')
    parser.add_argument('--operation', choices=('all','keygen','encaps','decaps'), default='all')
    parser.add_argument('--cases', type=int, choices=range(1,101), metavar='1..100', default=1)
    parser.add_argument('--first-case', type=int, choices=range(100), metavar='0..99', default=0)
    parser.add_argument('--vectors', help='Use vectors generated by the matching C oracle.')
    run(parser.parse_args())
