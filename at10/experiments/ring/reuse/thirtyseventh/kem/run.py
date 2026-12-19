"""第 37 轮。将候选环乘直接替换进第 36 轮 ahead 发布包，用原版 RTL 冒烟。"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import subprocess
from zipfile import ZipFile


HERE = Path(__file__).resolve().parent
BUILD = HERE.parents[4] / "build/reuse/thirtyseventh/kem"
ARCHIVE = HERE.parents[6] / "artifacts/rounds/36/hqc-thirtysixth-rtl.zip"
ARCHIVE_SHA = "944356693c74a01713fba14c6d005bc0d8be5df7886ea003412773f20ce1c589"
LEVELS = (1, 3, 5)
MODELS = ("glbl.v", "unisims/LUT6_2.v", "unisims/LUT6.v", "unisims/CARRY4.v")


def require(test, note):
    if not test:
        raise ValueError(note)


def sha(data):
    return sha256(data).hexdigest()


def sources(archive, tag):
    require(sha(archive.read_bytes()) == ARCHIVE_SHA, archive)
    with ZipFile(archive) as z:
        files = {s.removeprefix("hqc36-ahead/"): z.read(s) for s in z.namelist()}
    for line in files["SHA256SUMS"].decode().splitlines():
        expected, name = line.split("  ", 1)
        require(sha(files[name]) == expected, name)
    names = files["rtl/sources.f"].decode().splitlines()
    replacement = set()
    for name in names:
        if name.startswith("rtl/shared/multiplier/") and tag != "ahead":
            new = HERE.parent / "candidates" / tag / name
            if new.exists():
                files[name] = new.read_bytes()
                replacement.add(name)
    require(tag == "ahead" or replacement, tag)
    return {k: v for k, v in files.items() if k.startswith(("rtl/", "tb/"))}


def execute(args, target, name):
    with (target / name).open("x") as stream:
        status = subprocess.run(args, cwd=target, stdout=stream, stderr=subprocess.STDOUT)
    text = (target / name).read_text(errors="replace")
    require(status.returncode == 0 and not re.search(
        r"^(?:Fatal|Error|MISMATCH)|cannot open|Failed to open", text, re.M | re.I),
        f"{target / name}\n{text[-900:]}")
    return text


def compile_design(tag, args):
    work = args.out / tag
    data = sources(args.archive, tag)
    work.mkdir(parents=True)
    for name, raw in data.items():
        dst = work / name
        dst.parent.mkdir(exist_ok=True, parents=True)
        dst.write_bytes(raw)
    names = data["rtl/sources.f"].decode().splitlines()
    lib = Path(os.environ["VIVADO_HOME"]).resolve() / "data/verilog/src"
    models = [lib / p for p in MODELS]
    command = ["vcs", "-full64", "-timescale=1ns/1ps", "-sverilog", *names, "tb/tb_tri_kem.sv",
               *map(str, models), "-top", "tb_tri_kem", "-top", "glbl", "-o", "simv"]
    execute(command, work, "compile.log")
    metadata = dict(archive=ARCHIVE_SHA, tag=tag, inputs={p: sha(raw) for p, raw in data.items()},
                    models={p.name: sha(p.read_bytes()) for p in models}, compile=command,
                    executable=sha((work / "simv").read_bytes()))
    (work / "inputs.json").write_text(json.dumps(metadata, indent=2) + "\n")
    print("compiled", work, flush=True)
    return work


def simulate(work, level):
    target = work / f"hqc{level}"
    target.mkdir()
    (target / "vectors.txt").write_bytes((work / "tb" / target.name / "vectors.txt").read_bytes())
    text = execute([work / "simv"], target, "run.log")
    require("TRI KEM PASS commands=7 invalid_commands=2 reset=1" in text and
            text.count("$finish at simulation time") == 1, target)
    print(work.name, target.name, [int(s.split()[4]) for s in text.splitlines()
                                   if s.startswith("TIMING ")], flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tags", nargs="+", help="按顺序送测，例如 row wide")
    parser.add_argument("--jobs", type=int, default=3, choices=(1, 2, 3))
    parser.add_argument("--archive", type=Path, default=ARCHIVE)
    parser.add_argument("--out", type=Path, default=BUILD)
    args = parser.parse_args()
    args.out = args.out.resolve()
    pending = {}
    with ThreadPoolExecutor(args.jobs) as workers:
        for tag in args.tags:
            require(re.fullmatch("[a-z0-9_]+", tag) and tag not in pending, tag)
            work = compile_design(tag, args)
            pending[tag] = [workers.submit(simulate, work, level) for level in reversed(LEVELS)]
        for tag, tasks in pending.items():
            for task in tasks:
                task.result()
            from score import report
            report(args.out / tag, args.archive, record=True)
