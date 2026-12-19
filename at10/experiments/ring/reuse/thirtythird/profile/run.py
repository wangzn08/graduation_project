"""只编译一个 VCS 仿真实例，记录官方样本 0 的九条整机命令。"""
import argparse
from pathlib import Path
import json
import os
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "kat"))
import campaign as kat

FOLDER = kat.WORK.parent / "profile"
MONITOR = HERE / "monitor.sv"
FLAGS = ["vcs", "-full64", "-timescale=1ns/1ps", "-sverilog"]
TOPS = ["-top", "tb_tri_kem", "-top", "hqc_profile", "-top", "glbl", "-o", "simv"]


def vectors():
    data, meta = kat.prepare()[0]
    selected = meta[:9]
    expected = [(level, 0, op, 0) for op in range(3) for level in (1, 3, 5)]
    kat.require([(l, case, op, stall) for l, case, op, _, _, stall in selected] == expected,
                "expected unstalled KAT 0 in operation-major order")
    size = sum(1 + ni + no for _, _, _, ni, no, _ in selected)
    return b"\n".join([b"9", *data.splitlines()[1:1+size], b""]), selected


def sources():
    files = (MONITOR, HERE / "run.py", kat.HERE / "campaign.py", kat.HERE / "reference.py")
    return {**kat.snapshot(), **{str(p.relative_to(kat.SRC)): kat.digest(p) for p in files}}


def run(folder):
    kat.require(not kat.ARCHIVE, "run from workspace")
    folder.mkdir(parents=True)
    before = sources()
    data, _ = vectors()
    (folder / "vectors.txt").write_bytes(data)
    vendor = Path(os.environ["VIVADO_HOME"]) / "data/verilog/src"
    models = [vendor / "glbl.v", vendor / "unisims/LUT6_2.v"]
    cmd = [*FLAGS, *kat.RTL, kat.BENCH, MONITOR, *models, *TOPS]
    for name, args in (("compile.log", cmd), ("run.log", ["./simv"])):
        with (folder / name).open("x") as out:
            subprocess.run(args, cwd=folder, check=True, stdout=out, stderr=subprocess.STDOUT)
    kat.require(sources() == before, "source changes during run")
    meta = dict(sources=before, models={p.name: kat.digest(p) for p in models},
                cmd=list(map(str, cmd)), run=["./simv"], executable=kat.digest(folder / "simv"),
                vectors=kat.digest(folder / "vectors.txt"))
    (folder / "commands.json").write_text(json.dumps(meta, indent=2)+"\n")
    print("VCS completed", folder)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("folder", nargs="?", type=Path, default=FOLDER, help="新建的 VCS 工作目录")
    run(cli.parse_args().folder.resolve())
