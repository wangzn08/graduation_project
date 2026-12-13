"""Run a focused bench against the compiled ModelSim library of one AT10 trial."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('design', type=Path, help='Prepared and compiled design directory')
parser.add_argument('bench', choices=['keygen-budget','combined-budget','join-refill','public-first','gf-register','decoder-stress','support2-stress','dense-oracle','shared-ct'])
args = parser.parse_args()
build = args.design.resolve()/'build'
vectors = ROOT/'tb/vectors_v51'
extra = []
if args.bench in ('join-refill','public-first'):
    for label, start, size, width in [('secret',0,204,8),('public',32,139,16)]:
        data = hashlib.shake_256(bytes(range(start,start+32))).digest(size*width)
        words = [int.from_bytes(data[i:i+width], 'little') for i in range(0,len(data),width)]
        if label == 'public':
            words[-1] &= 31
        (build/f'{label}_ref.mem').write_text(''.join(f'{word:0{2*width}x}\n' for word in words))
    top, marker, expected = 'tb_join_refill', '# JOIN PASS', 1
elif args.bench == 'keygen-budget':
    top, marker, expected = 'tb_keygen_budget', '# BUDGET y_attempts=', 8
elif args.bench == 'combined-budget':
    top, marker, expected = 'tb_keygen_budget', '# BUDGET y_attempts=', 6
    extra = ['+combined_budget']
elif args.bench == 'gf-register':
    top, marker, expected = 'tb_gf_register', '# GF REGISTER PASS pairs=65536', 1
elif args.bench == 'dense-oracle':
    top, marker, expected = 'tb_dense_oracle', '# DENSE ORACLE PASS', 100
    extra = [f'+vectors={vectors.as_posix()}','+cases=100']
elif args.bench == 'decoder-stress':
    vectors = ROOT.parent/'latest/build/decoder_stress'
    extra = [f'+vectors={vectors.as_posix()}','+cases=6','+decoder_stress']
    top, marker, expected = 'tb_hqc51_decaps', '# HQC51 DECAPS DECODER STRESS PASS:', 1
elif args.bench == 'shared-ct':
    extra = [f'+vectors={vectors.as_posix()}','+cases=2','+shared_ct']
    top, marker, expected = 'tb_hqc51_decaps', '# HQC51 SHARED_CT PASS: cases=2 deadline_equal=1', 1
else:
    extra = [f'+vectors={vectors.as_posix()}','+cases=2','+profile','+stress_support2']
    top, marker, expected = 'tb_hqc51_encaps_stress', '# HQC51 ENCAPS SUPPORT2 STRESS PASS: cases=2', 1
    # Compare synthetic extremes with commit on this implementation's C vectors.
    normal = (build/'tb_hqc51_encaps_encaps.log').read_text(errors='replace')
    commits = set(re.findall(r'^# ENC_DEADLINE_TEST case=\d+ commit=(\d+) release=\d+', normal, re.M))
    if len(commits) != 1 or '# HQC51 ENCAPS PASS:' not in normal:
        raise SystemExit('A passing Encaps C regression with one commit edge is required')
    source = (build.parent/'tb/tb_hqc51_encaps.sv').read_text(encoding='utf8')
    assert source.count('commit_edge!=4958') == 1 and source.count('module tb_hqc51_encaps;') == 1
    source = source.replace('commit_edge!=4958', 'commit_edge!=' + commits.pop())
    bench = build/(top+'.sv')
    bench.write_text(source.replace('module tb_hqc51_encaps;', 'module '+top+';'), encoding='utf8')
    info = json.loads((build.parent/'docs/source.json').read_text(encoding='utf8'))
    defines = ['+define+'+d for d in info['tb_defines']]
    subprocess.run(['vlog','-sv',*defines,str(bench)], cwd=build, check=True)
if args.bench == 'public-first':
    subprocess.run(['vlog','-sv','+define+PUBLIC_FIRST',str(HERE/f'{top}.sv')], cwd=build, check=True)
if args.bench in ('keygen-budget','combined-budget','join-refill','gf-register','dense-oracle'):
    subprocess.run(['vlog','-sv',str(HERE/f'{top}.sv')], cwd=build, check=True)
log = build/f'{args.bench}.log'
subprocess.run(['vsim','-c','-quiet',f'work.{top}','work.glbl',*extra,
                '-l',str(log),'-do','run -all; quit -f'], cwd=build, check=True)
lines = log.read_text(errors='replace').splitlines()
if sum(line.startswith(marker) for line in lines) != expected or not any('# Errors: 0,' in line for line in lines):
    raise SystemExit(f'Missing pass marker or simulator error in {log}')
