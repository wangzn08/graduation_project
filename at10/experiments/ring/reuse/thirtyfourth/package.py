"""第 34 轮。打包三档整机的源码与复核证据，离线审计通过后才发布指定 ZIP。"""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PREFIX = "hqc34"


def select(root, patterns, prefix=""):
    """每个模式都必须命中，缺少原始证据时停止。"""
    for pattern in patterns.split():
        matches = [p for p in sorted(root.glob(pattern)) if p.is_file()]
        if not matches:
            raise FileNotFoundError(root / pattern)
        for path in matches:
            yield prefix + path.relative_to(root).as_posix(), path


def files():
    if (HERE/"evidence").exists():
        raise ValueError("请在原工作区生成离线包")
    old = HERE.parent/"thirtythird"
    build = HERE.parents[3]/"build/reuse/thirtyfourth"
    previous = build.parent/"thirtythird/external"
    for item in sorted(HERE.rglob("*")):
        rel = item.relative_to(HERE)
        if any(x.startswith(".") or x=="__pycache__" for x in rel.parts):
            continue
        if item.is_file() and (item.suffix in {".md",".v",".sv",".svh",".f",".tcl",".py",
                ".ys",".txt",".sh",".json",".xdc",".html",".csv"} or item.name=="guide"):
            yield rel.as_posix(), item
    yield from select(old, "rtl/sources.f rtl/decaps/decoding/*/*.sv rtl/shared/codec/*.sv "
                      "kat/reference.py kat/campaign.py kat/reference.json kat/parallel.json "
                      "physical/parallel.json", "reference/thirtythird/")
    yield from select(previous, "input-*.bin upstream/hqc-*.rsp overlap/part*/run.log",
                      "reference/thirtythird/evidence/kat/")
    def evidence(folder,patterns):
        yield from select(build/folder,patterns,"evidence/"+folder+"/")
    yield from evidence("physical/polish","inputs.sha polish.tcl polish.log initial*.rpt final*.rpt initial.v final.v")
    yield from evidence("ablation","results.json */compile.json */compile.log */snapshot/rtl/sources.f "
                        "*/snapshot/rtl/**/*.sv */snapshot/rtl/**/*.v */snapshot/tb/tb_tri_kem.sv */part*/run.log")
    yield from evidence("codec","results.json area/results.json area/*/*/cells.json")
    for name in ("previous","pipeline","fold","compact"):
        yield from evidence("codec/"+name,"run.log rs/run.log")
    yield from evidence("codec","compact/streams.txt standalone/*.json standalone/*/*.log standalone/*/commands.json")
    for name in ("a","b"):
        yield from evidence("ring/"+name,
                            "compile.log sim.log test.py tb_six.sv sources.f sources.sha rtl/shared/multiplier/*.sv")
    for tag in ("alpha","beta","gamma","delta","epsilon","zeta","ring","ring2","decoder"):
        placed = tag not in ("alpha","beta")
        p="physical/"+tag
        yield from evidence(p,"build.tcl top clock.xdc sources.sha rtl/sources.f rtl/**/*.sv "
                            "synth.log synth_hier.rpt synth_area.rpt synth_timing.rpt")
        if tag not in ("ring","ring2","decoder"):
            yield from evidence(p,"rtl/**/*.v")
        if tag in ("gamma","delta","epsilon","zeta","ring2","decoder"):
            yield from evidence(p,"guide")
        if tag in ("beta","gamma","delta","epsilon","zeta","decoder"):
            yield from evidence(p,"setup.tsv")
        if tag in ("gamma","decoder"):
            yield from evidence(p,"interrupted/build.tcl interrupted/route.log interrupted/sources.sha")
            yield from evidence(p,"interrupted/guide" if tag=="gamma" else "interrupted/hs_err_pid*.log")
        if placed:
            yield from evidence(p,"route.log speed.log vivado*.log area.rpt area_hier.rpt route.rpt placement_target.rpt "
                                "timing.rpt speed.rpt top25.rpt clocks.rpt physical.v speed.v")
            if tag=="decoder":
                yield from evidence(p,"hs_err_pid*.log")
                continue
            yield from evidence(p,"gate/*.log gate/commands.json gate/receipt.json gate/*.sv")
        if tag.startswith("ring"):
            continue
        v="verification/"+tag
        for prefix in ("","/fast"):
            yield from evidence(v+prefix, "compile.json compile.log snapshot/rtl/sources.f "
                                "snapshot/rtl/**/*.sv snapshot/rtl/**/*.v snapshot/tb/tb_tri_kem.sv")
        for suite in ("smoke","fast/smoke","fast/full"):
            yield from evidence(v+"/"+suite,"plan.json summary.json measurements.csv part*/run.log")
        yield from evidence(v,"fast/receipt.json fast/proof/*.log")
        if placed:
            yield from evidence(v,"trace/*.log trace/trace.json")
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
        for command in (checksum, ["bash", "audit.sh"], checksum):
            subprocess.run(command, cwd=root, env=env, check=True)
        os.link(path, dest)
        print(dest, count, "files plus SHA256SUMS", path.stat().st_size, sha256(path.read_bytes()).hexdigest())


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("dest", type=Path, help="要创建的新 ZIP 路径")
    pack(cli.parse_args().dest.absolute())
