"""第 33 轮。打包三档整机的源码与复核证据，离线审计通过后才发布指定 ZIP。"""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PREFIX = "hqc33"


def select(root, patterns, prefix=""):
    """每个模式都必须命中，缺少原始证据时停止。"""
    for pattern in patterns.split():
        matches = [p for p in sorted(root.glob(pattern)) if p.is_file()]
        if not matches:
            raise FileNotFoundError(root / pattern)
        for path in matches:
            yield prefix + path.relative_to(root).as_posix(), path


def files():
    if (HERE / "evidence").exists():
        raise ValueError("请在原工作区生成离线包")
    at10 = HERE.parents[3]
    build = at10 / "build/reuse/thirtythird"
    ref = at10.parent / "latest/c_ref/model_v51"
    yield from select(HERE, "*.md *.py *.sh results.json rtl/sources.f tb/*.sv tb/*.c")
    yield from select(HERE, "profile/README.md profile/*.py profile/monitor.sv profile/results.json")
    for name in (HERE / "rtl/sources.f").read_text().splitlines():
        if not name.startswith("rtl/") or Path(name).suffix not in (".sv", ".v"):
            raise ValueError(name)
        yield name, HERE / name
    # 只从实验源码树选脚本、测试台、文档和结果。构建目录单独列举证据。
    suffixes = {".py", ".sh", ".tcl", ".xdc", ".sv", ".svh", ".c", ".h",
                ".md", ".txt", ".json", ".html", ".csv", ".tsv"}
    suffixes.update({".f", ".rpt", ".v"})
    for folder in ("kat", "physical", "overlap", "memory"):
        for path in sorted((HERE / folder).rglob("*")):
            rel = path.relative_to(HERE)
            if any(p.startswith(".") or p == "__pycache__" for p in rel.parts):
                continue
            if path.is_file() and path.suffix in suffixes:
                yield rel.as_posix(), path

    yield from select(ref, "LICENSE README.md CHANGELOG src/common/*.c src/common/**/*.h "
                      "src/ref/*.c src/ref/**/*.h lib/fips202/fips202.c lib/fips202/fips202.h",
                      "reference/model_v51/")
    for case in (0, 1):
        for field in ("dk", "m", "salt", "ek", "ct", "key"):
            yield from select(at10 / "tb/vectors_v51", f"case_{case:03d}_{field}.mem",
                              "reference/vectors_v51/")
    yield from select(build / "suite", "commands.json compile.log vectors.txt run.log", "evidence/suite/")
    yield from select(build / "profile", "commands.json compile.log edges.hex run.log", "evidence/profile/")
    kat = build / "external"
    for level in (1, 3, 5):
        yield from select(kat, f"input-{level}.bin upstream/hqc-{level}.rsp", "evidence/kat/")
    for trial in ("hardware", "overlap"):
        yield from select(kat, f"{trial}/compile.json {trial}/compile.log", "evidence/kat/")
        for part in range(12):
            yield from select(kat, f"{trial}/part{part:02d}/run.log", "evidence/kat/")
    for variant in ("physical", "parallel"):
        yield from select(build / variant, "*.rpt *.log sources.sha clock.xdc "
                          "gate/*.log gate/*.json gate/*.sv", f"evidence/{variant}/")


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
