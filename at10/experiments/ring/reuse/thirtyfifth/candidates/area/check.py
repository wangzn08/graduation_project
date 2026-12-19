"""第 35 轮。分开复核顶层字段存储和末行之前的 χ 对，避免把局部映射当作布线数据。"""
from argparse import ArgumentParser
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
BASE = HERE.parents[1]
R34 = BASE.parent/'thirtyfourth'
ACCEL = R34/'verification/accel'
sys.path[:0] = [str(ACCEL), str(ACCEL.parent)]
from common import compile_cmd, digest, require, vendor, verify_compile
from vector import generate

TOP = 'rtl/kem/hqc_tri_kem.sv'
HASH = 'rtl/shared/hash/hqc_keccak_round.v'
PORTS = ['rtl/kem/hqc_tri_receive.sv','rtl/shared/hash/hqc_tri_sponge.sv','rtl/shared/sampler/hqc_tri_support.sv']
ZETA = (R34/'../../../../build/reuse/thirtyfourth/verification/zeta').resolve()


def run(cmd, folder, name):
    with (folder/name).open('x') as f:
        result = subprocess.run(cmd, cwd=folder, stdout=f, stderr=subprocess.STDOUT)
    if result.returncode:
        raise RuntimeError((folder/name).read_text()[-1500:])


def replay(work, suite, jobs):
    """以第 34 轮加速快照为对照，只覆盖顶层字段读写，按事件核对全部输入。"""
    source = ZETA/'snapshot'
    old = ZETA/'fast'
    baseline = verify_compile(old, False)
    require((source/TOP).read_bytes()==(HERE.parent/'base'/TOP).read_bytes(), 'top differs from zeta')
    generate(source, work/'snapshot')
    for name, value in baseline['snapshot']['rtl'].items():
        require(digest(work/'snapshot'/name)==value, name)
    shutil.copyfile(HERE/TOP,work/'snapshot'/TOP)
    run(compile_cmd(work/'snapshot',vendor()),work,'compile.log')
    group = old/suite
    summary = json.loads((group/'summary.json').read_bytes())
    plan = json.loads((group/'plan.json').read_bytes())
    require(digest(group/'plan.json')==summary['plan'] and summary['rtl_sha256']==baseline['snapshot']['rtl_sha256'], 'accelerated vectors')

    def simulate(name):
        target = work/name
        target.mkdir()
        previous = group/name
        require(digest(previous/'vectors.txt')==plan['shards'][name]['vectors']
                and digest(previous/'run.log')==summary['logs'][name], name)
        shutil.copyfile(previous/'vectors.txt',target/'vectors.txt')
        run([work/'simv'],target,'run.log')

        def events(path):
            log = (path/'run.log').read_text()
            require(log.count('$finish at simulation time')==1 and 'MISMATCH' not in log, path)
            return re.findall(r'^(?:TIMING|VECTOR|PASS|TRI KEM|CONTROL) .*',log,re.M)

        test = events(target)
        count = plan['shards'][name]['commands']
        require(test==events(previous) and len(test)==count*3+2, name)
        return count

    with ThreadPoolExecutor(max_workers=jobs) as workers:
        count = sum(workers.map(simulate,plan['shards']))
    require(count==summary['total'],suite)
    return dict(suite=suite, commands=count, summary=digest(group/'summary.json'))


def mapping(work, tool, source):
    """仅保留顶层逻辑，子模块按原端口视作黑盒。"""
    headers = []
    for name in PORTS:
        definition = (ZETA/'snapshot'/name).read_text().split('module ',1)[1].split(');',1)[0]
        headers.append('module '+definition+');\nendmodule\n')
    (work/'ports.sv').write_text(''.join(headers))
    shutil.copyfile(source,work/'top.sv')
    (work/'map.ys').write_text('''read_verilog -lib -sv ports.sv
read_verilog -sv top.sv
synth_xilinx -family xc7 -top hqc_tri_kem -noiopad -noclkbuf -nodsp
tee -o cells.json stat -json -tech xilinx
''')
    run([tool,'-Q','map.ys'],work,'map.log')
    record = json.loads((work/'cells.json').read_bytes())
    types = record['design']['num_cells_by_type']
    require(not any(kind.startswith('DSP') for kind in types), 'DSP')
    return dict(tool=record['creator'], ff=sum(n for k,n in types.items() if k.startswith('FD')),
                lut=sum(types.get(f'LUT{i}',0) for i in range(1,7)), cells=types)


def prove(work, tool):
    for name in ('hash.ys','hash.sv','cells.sv'):
        shutil.copyfile(ACCEL/name,work/name)
    original = (HERE.parent/'base'/HASH).read_text()
    require(original==(ZETA/'snapshot'/HASH).read_text(), 'hash differs from zeta')
    (work/'vector.v').write_text(original.replace('module hqc_keccak_round (','module vector_round ('))
    shutil.copyfile(HERE/'hash'/HASH,work/'original.v')
    run([tool,'-Q','hash.ys'],work,'hash.log')
    log = (work/'hash.log').read_text()
    require('SAT proof finished - no model found: SUCCESS!' in log and
            'Final constraint equation: { } = { }' in log, 'hash SAT')
    return dict(success=True, script=digest(ACCEL/'hash.ys'), models=digest(ACCEL/'cells.sv'))


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('task',choices=['smoke','full','map','sat'])
    parser.add_argument('--yosys',default=shutil.which('yosys') or 'yowasp-yosys')
    parser.add_argument('--jobs',type=int,default=4)
    args = parser.parse_args()
    with TemporaryDirectory(dir=HERE,prefix='.tmp-') as name:
        work = Path(name)
        if args.task=='sat':
            result = prove(work,args.yosys)
        elif args.task=='map':
            result = {}
            for tag, src in [('zeta',HERE.parent/'base'/TOP), ('area',HERE/TOP)]:
                (work/tag).mkdir()
                result[tag] = mapping(work/tag,args.yosys,src)
        else:
            result = replay(work,args.task,args.jobs)
    print(json.dumps(dict(result=result,top=digest(HERE/TOP),hash=digest(HERE/'hash'/HASH)),indent=2))


if __name__=='__main__':
    main()
