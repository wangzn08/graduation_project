"""第 36 轮。打包三档整机的源码与复核证据，离线审计通过后才发布指定 ZIP。"""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PREFIX = "hqc36"


def select(root, patterns, prefix=""):
    """每个模式都必须命中，缺少原始证据时停止。"""
    for pattern in patterns.split():
        matches = [p for p in sorted(root.glob(pattern)) if p.is_file()]
        if not matches:
            raise FileNotFoundError(root / pattern)
        for path in matches:
            yield prefix + path.relative_to(root).as_posix(), path


def files():
    if (HERE.parents[1]/'evidence').exists():
        raise ValueError('请在原工作区生成离线包')
    build=HERE.parents[3]/'build/reuse/thirtysixth'
    from physical.prepare import LAYERS
    for item in sorted(HERE.rglob('*')):
        rel = item.relative_to(HERE)
        # 跳过并行仿真创建的临时目录，避免打入重复输入或中间文件。
        if any(x.startswith(('.', 'tmp')) or x=='__pycache__' for x in rel.parts):
            continue
        if item.is_file() and (item.suffix in {'.md','.v','.sv','.svh','.f','.tcl','.py',
                '.ys','.txt','.sh','.json','.xdc','.html','.csv'} or item.name in {'guide','guide2'}):
            yield 'rounds/thirtysixth/'+rel.as_posix(),item
    yield from select(HERE.parent/'thirtythird', 'rtl/sources.f kat/reference.py kat/campaign.py '
                      'kat/reference.json kat/parallel.json','rounds/thirtythird/')
    yield from select(build.parent/'thirtythird/external','input-*.bin upstream/hqc-*.rsp overlap/part*/run.log',
                      'rounds/thirtythird/evidence/kat/')
    yield from select(HERE.parent/'thirtyfourth','verification/*.py verification/accel/*.py '
                      'verification/accel/*.sv verification/accel/*.ys tb/tb_tri_kem.sv ring/trace.py ring/trace.sv ring/test.py ring/tb_six.sv codec/area.py '
                      'physical/prepare.py physical/report.py physical/gate.py physical/ring2.json '
                      'codec/check.py codec/tb_codec.sv codec/fold/tb_rs.sv codec/results.json '
                      'physical/zhang-2026.json physical/zeta.json sampler/check.py sampler/seeds.txt '
                      'sampler/tb_hqc51_sampler.sv sampler/fast/check.py sampler/fast/watch.sv sampler/finish/early.svh',
                      'rounds/thirtyfourth/')

    yield from select(build.parent/'thirtyfourth/codec/compact','streams.txt rs/input.txt run.log rs/run.log',
                      'rounds/thirtyfourth/evidence/codec/compact/')

    def evidence(folder,patterns):
        yield from select(build/folder,patterns,'evidence/'+folder+'/')

    yield from select(HERE.parent/'thirtyfifth','rtl/sources.f rtl/**/*.sv rtl/**/*.v '
                      'candidates/theta/rtl/shared/hash/hqc_keccak_round.v physical/lut.json physical/theta.json '
                      'results.json codec/results.json candidates/lut/compare.svh candidates/lut/results.json '
                      'candidates/stream/check.py candidates/stream/stream.svh','rounds/thirtyfifth/')

    for name in ('solo','solo2'):
        yield from evidence('physical/'+name,'build.tcl top clock.xdc guide sources.sha rtl/sources.f '
                        'rtl/**/*.sv synth.log route.log speed.log *.rpt physical.v speed.v')
    for kind in ('rtl','gate','gate2'):
        yield from evidence('standalone/'+kind,'*.log commands.json tb_six.sv')

    yield from evidence('timeline','timeline.json lead/*.log retain/*.log')
    for tag in LAYERS:
        if tag!='lead':
            yield from evidence('reset/'+tag,'*.log *.json')
        p='physical/'+tag
        yield from evidence(p,'build.tcl top clock.xdc guide sources.sha rtl/sources.f rtl/**/*.sv rtl/**/*.v '
                             'synth.log synth_hier.rpt synth_area.rpt synth_timing.rpt setup.tsv')
        v='verification/'+tag
        for prefix in ('','/fast'):
            yield from evidence(v+prefix, 'compile.json compile.log snapshot/rtl/sources.f '
                                'snapshot/rtl/**/*.sv snapshot/rtl/**/*.v snapshot/tb/tb_tri_kem.sv')
        for suite in ('smoke','fast/smoke','fast/full'):
            yield from evidence(v+'/'+suite,'plan.json summary.json measurements.csv part*/run.log')
        yield from evidence(v,'fast/receipt.json fast/proof/*.log trace/*.log trace/trace.json')
        yield from evidence(p,'route.log speed.log area.rpt area_hier.rpt route.rpt placement_target.rpt '
                             'timing.rpt speed.rpt top25.rpt clocks.rpt physical.v speed.v '
                             'gate/*.log gate/commands.json gate/receipt.json gate/*.sv')


def archive(path):
    hashes = {}
    with ZipFile(path, "x") as package:
        def write(name, data):
            entry = ZipInfo(f"{PREFIX}/{name}")
            entry.create_system = 3
            entry.external_attr = (0o100755 if name.endswith(".sh") else 0o100644) << 16
            package.writestr(entry, data, compress_type=ZIP_DEFLATED, compresslevel=6)

        for name, source in files():
            if (name in hashes or name == "SHA256SUMS" or source.is_symlink()
                    or Path(name).is_absolute() or ".." in Path(name).parts
                    or any(c in name for c in "\r\n\\")):
                raise ValueError(name)
            data = source.read_bytes()
            hashes[name] = sha256(data).hexdigest()
            write(name, data)
        listing = "".join(f"{h}  {name}\n" for name, h in sorted(hashes.items()))
        write("SHA256SUMS", listing.encode())
    return len(hashes)


def pack(dest):
    if os.path.lexists(dest):
        raise FileExistsError(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=dest.parent) as tmp:
        path = Path(tmp) / "round.zip"
        count = archive(path)
        with ZipFile(path) as package:
            package.extractall(tmp)
        root = Path(tmp) / PREFIX
        env = dict(os.environ, LC_ALL="C", PYTHONUTF8="1", PYTHONDONTWRITEBYTECODE="1")
        env.pop("VIVADO_HOME", None)
        checksum = ["sha256sum", "--quiet", "-c", "SHA256SUMS"]
        for command in (checksum, ["bash", "rounds/thirtysixth/audit.sh"], checksum):
            subprocess.run(command, cwd=root, env=env, check=True)
        os.link(path, dest)
        print(dest, count, "files plus SHA256SUMS", path.stat().st_size, sha256(path.read_bytes()).hexdigest())


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("dest", type=Path, help="要创建的新 ZIP 路径")
    pack(cli.parse_args().dest.absolute())
