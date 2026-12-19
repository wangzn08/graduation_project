"""第 36 轮。以冻结整机运行三档正式 RTL、完整向量、独立局部证明和七次乘法观测。"""
from argparse import ArgumentParser
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import json
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
R34 = ROOT.parent/'thirtyfourth'
R33 = ROOT.parent/'thirtythird'
VERIFY = R34/'verification'
ACCEL = VERIFY/'accel'
sys.path[:0] = [str(VERIFY), str(ACCEL)]
from common import LIST, digest, identity, require, verify_compile
from run import stage
from vector import generate
from audit import proof


def defaults():
    pack = ROOT.parent.parent
    for path in (ROOT/'evidence', pack/'evidence', pack/'evidence/thirtysixth'):
        if (path/'verification').is_dir():
            return path
    return (ROOT/'../../../../build/reuse/thirtysixth').resolve()


def invoke(script, *args):
    command = [sys.executable, '-B', str(script), *map(str, args)]
    print('RUN', *command[2:], flush=True)
    subprocess.run(command, check=True)


def confirm(args):
    """离线可仅凭送测快照复查，存在冻结设计或物理副本时逐一比对。"""
    trial = args.build/'verification'/args.tag
    tested = identity(trial/'snapshot')
    if (args.snapshot/LIST).is_file():
        require(identity(args.snapshot) == tested, 'different frozen design')
    # 物理清单还含时钟约束与脚本，逐文件比较同一组 RTL。
    physical = args.build/'physical'/args.tag
    if (physical/LIST).is_file():
        for name, expected in tested['rtl'].items():
            require(digest(physical/name) == expected, ('different physical input', name))
    trace = json.loads((trial/'trace/trace.json').read_bytes())
    receipt = json.loads((trial/'fast/receipt.json').read_bytes())
    require(trace['rtl'] == tested['rtl_sha256'] == receipt['rtl'], 'trace against wrong design')
    for key, n in [('smoke', 42), ('fast/smoke', 42), ('fast/full', 2100)]:
        report = json.loads((trial/key/'summary.json').read_bytes())
        require((report['total'], report['shards'], report['resets'], report['invalid_commands']) ==
                (n, 12, 12, 24), ('coverage', key))
    require([len(group['products']) for group in trace['levels']] == [7]*3, 'product coverage')
    print('PASS', args.tag, receipt['rtl'], 'RTL 42, fast 42 + 2100, 3 x 7 products', flush=True)


def fresh_proof(trial, tool):
    """调用第 34 轮 --prove 同一接口。独立执行本 TAG 的 UNISIM 和三项 SAT。"""
    args = SimpleNamespace(trial=trial, prove=True, reuse=None, live=True, record=True, yosys=tool)
    proof(args, verify_compile(trial, live=True))


def run(args):
    build = args.build/'verification'
    trial = build/args.tag
    common = [args.tag, '--build', build, '--source33', args.source33]
    trace = [args.tag, '--build', args.build, '--source33', args.source33]
    runner = (R34/'ring' if args.tag=='lead' else ROOT/'verification')/'trace.py'
    if not args.run:
        invoke(ACCEL/'audit.py', *common, *(['--live'] if args.live else []))
        invoke(runner, *trace)
        confirm(args)
        return

    require(not trial.exists(), ('existing results', trial))
    require(shutil.which(args.yosys), ('missing Yosys', args.yosys))
    require((args.snapshot/'sources.sha').is_file(), 'freeze the candidate before simulation')
    meta = stage(trial, args.snapshot)
    print('RTL', meta['snapshot']['rtl_sha256'], flush=True)
    with TemporaryDirectory(dir=trial) as tmp:
        generated = Path(tmp)/'generated'
        generate(trial/'snapshot', generated)
        stage(trial/'fast', generated)
    opts = [*common, '--snapshot', args.snapshot, '--parts', '12']
    # 每个任务使用独立构建区。预留一个进程做证明，观测时另留三个进程。
    with ThreadPoolExecutor(max_workers=2) as pool:
        formal = pool.submit(fresh_proof, trial, args.yosys)
        invoke(VERIFY/'run.py', *opts, '--suite', 'smoke', '--jobs', '11')
        monitor = pool.submit(invoke, runner, *trace, '--run')
        invoke(ACCEL/'launch.py', *opts, '--jobs', '8')
        monitor.result()
        formal.result()
    # 写回执前再次核验所有原始日志、局部证明输入、测试向量和可执行程序。
    invoke(ACCEL/'audit.py', *common, '--record')
    confirm(args)


if __name__ == '__main__':
    cli = ArgumentParser(description=__doc__)
    cli.add_argument('tag')
    cli.add_argument('--run', action='store_true', help='新建验证目录并从头运行各项测试')
    cli.add_argument('--live', action='store_true', help='额外复查本机构建文件、仿真器和原语')
    cli.add_argument('--build', type=Path, default=defaults(), help='含 verification/ 的构建根')
    cli.add_argument('--source33', type=Path, default=R33)
    cli.add_argument('--snapshot', type=Path, help='默认采用构建根下 designs/TAG')
    cli.add_argument('--yosys', default=str((ROOT/'../../../../../../tools/proof/bin/yowasp-yosys').resolve()))
    args = cli.parse_args()
    require(re.fullmatch(r'[a-z][a-z0-9_]*', args.tag), 'invalid tag')
    args.build = args.build.resolve()
    args.snapshot = (args.snapshot or args.build/'designs'/args.tag).resolve()
    run(args)
