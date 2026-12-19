"""第 36 轮 · 零 DSP。提取一个已冻结的三档 KEM 和可独立运行的 VCS 冒烟测试。"""
import argparse
import json
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

HERE = Path(__file__).resolve().parent
from score import BUILD, R33 as PRIOR, PLACED as TAGS, R34, check, load
sys.path.insert(0, str(R34/'verification'))
from common import BENCH, LEVELS, digest, plan, reference, require, sha, split, verify_compile
from check import inspect_log


SMOKE = r'''"""独立 RTL 冒烟。单次编译，按档位独立回放，同一档七条命令间不复位。"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import os
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parent


def verify():
    for name in ('SHA256SUMS', 'sources.sha', 'rtl.sha'):
        for row in (ROOT/name).read_text().splitlines():
            checksum, filename = row.split('  ', 1)
            if checksum != sha256((ROOT/filename).read_bytes()).hexdigest():
                raise ValueError(filename)


def run(cmd, folder, name):
    log = folder/name
    with log.open('x') as out:
        status = subprocess.run(cmd, cwd=folder, stdout=out, stderr=subprocess.STDOUT)
    text = log.read_text(errors='replace')
    if status.returncode or re.search(r'^(?:Fatal|Error|MISMATCH)|cannot open|Failed to open', text, re.M|re.I):
        raise RuntimeError(log)
    return text


def simulate(level):
    files = ROOT/f'tb/hqc{level}'
    target = work/f'hqc{level}'
    target.mkdir()
    (target/'vectors.txt').write_bytes((files/'vectors.txt').read_bytes())
    text = run([work/'simv'], target, 'run.log')
    events = [s for s in text.splitlines() if s.startswith(('CONTROL ', 'VECTOR ', 'TIMING ', 'PASS ', 'TRI KEM '))]
    if events != (files/'events.txt').read_text().splitlines() or text.count('$finish at simulation time') != 1:
        raise ValueError(target/'run.log')
    print(f'PASS HQC-{level}  7 commands, 4 rejection cases, 2 invalid commands, 1 reset', flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--jobs', type=int, default=3, choices=(1, 2, 3))
    parser.add_argument('--work', type=Path, default=ROOT/'build/smoke')
    args = parser.parse_args()
    verify()
    lib = Path(os.environ['VIVADO_HOME']).resolve()/'data/verilog/src'
    models = [lib/p for p in __MODELS__]
    for path in models:
        if not path.is_file():
            raise FileNotFoundError(path)
    work = args.work.resolve()
    work.mkdir(parents=True)
    sources = [ROOT/s for s in (ROOT/'rtl/sources.f').read_text().splitlines()]
    run(['vcs', '-full64', '-timescale=1ns/1ps', '-sverilog', *sources, ROOT/'tb/tb_tri_kem.sv',
         *models, '-top', 'tb_tri_kem', '-top', 'glbl', '-o', 'simv'], work, 'compile.log')
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        list(pool.map(simulate, (1, 3, 5)))
    verify()
    print('PASS 21 commands, 12 rejection cases')
'''


README = '''# HQC v5.1 三档 KEM · 第 36 轮 · 零 DSP __TAG__

本包只含选定版次的冻结源码、独立测试和实现输入。综合使用 `-max_dsp 0`。在综合、布线和时序重开三个阶段，脚本会检查网表中是否存在 DSP 单元，发现即报错。在解压后的包根目录运行命令。
`rtl/sources.f` 为完整编译顺序，`rtl.sha` 为冻结 RTL 清单，清单 SHA‑256 如下。

`__SHA__`

## VCS 冒烟

使用 Python 3.11、VCS 和 Vivado 2019.1 的 Verilog 原语库。将 `vcs` 放在 PATH 中，
设置 `VIVADO_HOME` 指向含 `data/verilog/src` 的安装目录。仿真只读库文件，不调用 Vivado。

~~~bash
sha256sum --quiet -c SHA256SUMS
python3 -B smoke.py
~~~

一次编译后并行测试三档。许可或资源有限时加 `--jobs 1`，重跑用 `--work 新目录`。
默认日志为 `build/smoke/compile.log` 和 `build/smoke/hqc{1,3,5}/run.log`。
全部通过时打印 `PASS 21 commands, 12 rejection cases`。

每档取 v5.1.0 官方 KAT 第 0 组，依次完成 KeyGen、Encaps、有效 Decaps 以及
u、v、盐、填充位各一次异常解封装。四类拒绝的返回值来自同版 C 对照。
测试台逐字检查输出和 FO 判定，另检测非法命令、忙时请求与中途复位。
`tb/hqc*/events.txt` 给出冻结版 RTL 的逐条计拍和控制事件。本组不插入端口停顿，
不能代替完整 100 组回归。向量和固定随机输入只用于测试。

## 接口与实现

顶层 `rtl/kem/hqc_tri_kem.sv` 使用唯一上升沿时钟 `clk`、同步低有效复位 `rst_n`。
当 `cmd_ready` 为高时送出 `start`，同时提供 `mode` 和 `op`。
两者的 0、1、2 分别表示 HQC‑1/3/5 和 KeyGen/Encaps/Decaps。
128 位小端数据按 valid/ready 传输。`vectors.txt` 首行是命令数，
随后每条命令以档位、操作、拒绝类型、输入字数、输出字数和停顿开关开头，
后接每行一个十六进制字的输入与预期输出。

以下 Bash 命令在新目录中顺序运行综合、布局布线和同布线时序复核。
共享主机请按所在工程的锁与内存约定排队。

~~~bash
(
  set -eu
  sha256sum --quiet -c SHA256SUMS
  mkdir -p build
  mkdir build/physical
  cp -R rtl clock.xdc guide top build.tcl sources.sha build/physical/
  cd build/physical
  for phase in synth route speed; do
    sha256sum --quiet -c sources.sha
    "$VIVADO_HOME/bin/vivado" -mode batch -source build.tcl -tclargs "$phase" "$(cat top)" > "$phase.log" 2>&1
    grep "^ZERO_DSP_CONFIRMED$" "$phase.log"
    grep "^${phase^^}_COMPLETE" "$phase.log"
  done
  python3 -B ../../ready.py physical.v
  python3 -B ../../ready.py speed.v
)
~~~

目标平台为 XC7A200T‑3。`clock.xdc` 给出 5 ns 的 OOC 内部单时钟约束，
`guide` 指定布局目标 __GUIDE__ ns。`speed.rpt` 在相同布线上复核时序。
ready.py 检查命令就绪和内部接收使能的网表真值，能检出忙时端口错误。新网表还应重做功能仿真。
没有板级 I/O 延迟约束，布局结果会受工具与环境影响。包内不含网表、检查点或厂商模型。
'''


def examples(trial, rtl_sha):
    records, previous = reference(PRIOR)
    smoke = trial/'smoke'
    summary = json.loads((smoke/'summary.json').read_bytes())
    manifest = json.loads((smoke/'plan.json').read_bytes())
    blocks = split(records, 'smoke', len(manifest['shards']))
    require(summary['rtl_sha256'] == rtl_sha and summary['plan'] == digest(smoke/'plan.json')
            and manifest == plan(trial.name, 'smoke', previous, trial, blocks), 'smoke plan')
    tests = []
    for n, (_, entries) in enumerate(blocks):
        part = f'part{n:02d}'
        log = smoke/part/'run.log'
        require(summary['logs'][part] == digest(log), part)
        tests.extend(zip(entries, inspect_log(log, entries), strict=True))
    for level in LEVELS:
        subset = [(raw, data) for (_, raw, _), data in tests if data['case']==0 and data['level']==level]
        require(len(subset)==7, level)
        events = ['CONTROL invalid_commands=2 reset=1']
        for op, (raw, row) in enumerate(subset):
            events.append(f'VECTOR {op} '+raw.splitlines()[0].decode())
            for mark, fields in [('TIMING', 'last_load first_output core saved checked'),
                                 ('PASS', 'elapsed input_stalls output_stalls hits retries patches output_words')]:
                events.append(f'{mark} {op} '+' '.join(str(row[k]) for k in fields.split()))
        events.append('TRI KEM PASS commands=7 invalid_commands=2 reset=1')
        yield f'tb/hqc{level}/events.txt', ('\n'.join(events)+'\n').encode()
        yield f'tb/hqc{level}/vectors.txt', b'7\n'+b''.join(raw for raw, _ in subset)


def collect(tag):
    trial, placed = BUILD/'verification'/tag, BUILD/'physical'/tag
    # 发布前必须存在该版全部布线证据以及通过原断言的功能网表回执。
    require(check(tag, BUILD)==load(HERE/'physical'/f'{tag}.json'), 'unverified candidate')
    meta = verify_compile(trial, False)
    frozen = meta['snapshot']
    names = ['build.tcl', 'top', 'clock.xdc', 'rtl/sources.f', 'guide',
             *list(frozen['rtl'])[1:]]
    files = {s:(placed/s).read_bytes() for s in names}
    files['sources.sha'] = (placed/'sources.sha').read_bytes()
    require(files['top']==b'hqc_tri_kem\n' and files['sources.sha']==checksums(files, names), tag)
    files['rtl.sha'] = checksums(files, frozen['rtl'])
    rtl_sha = sha(files['rtl.sha'])
    require(rtl_sha == frozen['rtl_sha256'], 'RTL SHA-256')
    files['ready.py'] = (HERE/'physical/ready.py').read_bytes()
    files[BENCH] = (trial/'snapshot'/BENCH).read_bytes()
    require(sha(files[BENCH]) == meta['bench'], BENCH)
    files.update(examples(trial, rtl_sha))
    files['smoke.py'] = SMOKE.replace('__MODELS__',repr(list(meta['models']))).encode()
    files['README.md'] = README.replace('__TAG__',tag).replace('__SHA__',rtl_sha).replace(
        '__GUIDE__', files['guide'].decode().strip()).encode()
    files['SHA256SUMS'] = checksums(files, sorted(files))
    return files


def checksums(files, names):
    return ''.join(f'{sha(files[s])}  {s}\n' for s in names).encode()


def release(tag, dest):
    if not dest.is_absolute() or dest.suffix.lower() != '.zip':
        raise ValueError('请提供绝对 ZIP 路径')
    if os.path.lexists(dest):
        raise FileExistsError(dest)
    items = collect(tag)
    prefix = f'hqc36-{tag}/'
    dest.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=dest.parent) as folder:
        temp = Path(folder)/'release.zip'
        with ZipFile(temp,'x') as archive:
            for name, data in sorted(items.items()):
                entry = ZipInfo(prefix+name)
                entry.create_system = 3
                entry.external_attr = 0o100644 << 16
                archive.writestr(entry, data, compress_type=ZIP_DEFLATED)
        with ZipFile(temp) as archive:
            require(len(archive.namelist())==len(items) and
                    all(archive.read(prefix+s)==b for s,b in items.items()), temp)
        os.link(temp, dest)
    print('PASS', tag, len(items), 'files', dest, digest(dest))


if __name__ == '__main__':
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('tag', choices=TAGS)
    cli.add_argument('dest', type=Path)
    args = cli.parse_args()
    release(args.tag, args.dest)
