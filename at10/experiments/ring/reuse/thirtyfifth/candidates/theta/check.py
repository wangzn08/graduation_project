"""第 35 轮。以 fused 和原有向量模型为对照，复核共享哈希的全部组合输出。"""
from argparse import ArgumentParser
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
import re
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ACCEL = HERE.parents[2]/'thirtyfourth/verification/accel'
sys.path.insert(0, str(ACCEL))
from vector import packed_hash, replace
from extract import unisim

RTL = Path('rtl/shared/hash/hqc_keccak_round.v')


def prove(tool, candidate, name, reference):
    with TemporaryDirectory(dir=HERE, prefix='.proof-') as tmp:
        root = Path(tmp)
        for path in ('hash.ys','hash.sv','cells.sv'):
            shutil.copyfile(ACCEL/path,root/path)
        (root/'original.v').write_text(candidate)
        (root/'vector.v').write_text(replace(reference,'module hqc_keccak_round (','module vector_round ('))
        run = subprocess.run([tool,'-Q','hash.ys'],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        log = run.stdout.decode(errors='replace')
        if run.returncode or 'SAT proof finished - no model found: SUCCESS!' not in log or 'Final constraint equation: { } = { }' not in log:
            raise RuntimeError(log[-1500:])
        print('PASS',name,re.search(r'Solving problem .*',log)[0],flush=True)


if __name__=='__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--yosys',default=shutil.which('yosys') or 'yowasp-yosys')
    args = parser.parse_args()
    candidate = (HERE/RTL).read_text()
    unisim({'original.v':candidate,'original_coarse.sv':'','cells.sv':(ACCEL/'cells.sv').read_text()})
    refs = {'fused':(HERE.parent/'fused'/RTL).read_text(), 'vector':packed_hash(candidate)}
    with ThreadPoolExecutor(max_workers=2) as pool:
        tests = [pool.submit(prove,args.yosys,candidate,name,ref) for name,ref in refs.items()]
        for test in tests:
            test.result()
