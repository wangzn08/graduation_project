"""Drive a single three-level HQC v5.1 RTL instance with the repository C API."""
from argparse import ArgumentParser
from hashlib import sha256, shake_256, sha3_256
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import os
import re
import subprocess

import sampling

HERE = Path(__file__).resolve().parent
ARCHIVE = (HERE / "evidence").is_dir()
if ARCHIVE:
    WORK = HERE / "evidence/suite"
    REF = HERE / "reference/model_v51"
    KAT = HERE / "reference/vectors_v51"
else:
    WORK = HERE.parents[3] / "build/reuse/thirtythird/suite"
    REF = HERE.parents[4] / "latest/c_ref/model_v51"
    KAT = HERE.parents[3] / "tb/vectors_v51"
SOURCES = sorted(p for d in ("src/common", "src/ref") for p in (REF / d).glob("*.c"))
SOURCES += [REF / "lib/fips202/fips202.c"]
INC = ["src/common", "src/ref", "lib/fips202"]
PARAMS = {1: (17669, 16), 3: (35851, 24), 5: (57637, 32)}
OPS = ["keygen", "encaps", "valid", "u", "v", "salt", "unused_u"]
TB = HERE / "tb/tb_tri_kem.sv"
CFILE = HERE / "tb/reference.c"
LIST = HERE / "rtl/sources.f"
RTL = [HERE / p for p in LIST.read_text().splitlines()]
RECORD = HERE / "results.json"
VENDOR = ["glbl.v", "unisims/LUT6_2.v"]
FLAGS = ["vcs", "-full64", "-timescale=1ns/1ps", "-sverilog"]
TOP = ["-top", "tb_tri_kem", "-top", "glbl", "-o", "simv"]
FILES = ["commands.json", "compile.log", "vectors.txt", "run.log"]


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def compile_c(level, folder):
    folders = INC + [f"src/{d}/hqc-{level}" for d in ("common", "ref")]
    cmd = ["gcc", "-std=c11", "-O2", "-DREF_MODE", f"-DLEVEL={level}",
           *[f"-I{REF / d}" for d in folders], CFILE, *SOURCES, "-o", folder / f"ref{level}"]
    subprocess.run(cmd, cwd=folder, check=True)


def kat(case, name):
    return bytes.fromhex((KAT / f"case_{case:03d}_{name}.mem").read_text())


def words(*fields):
    return [field[i:i+16][::-1].hex().zfill(32) for field in fields for i in range(0, len(field), 16)]


def generate(level, case, folder):
    n, k = PARAMS[level]
    nu, nv = (n+7)//8, n//128*16
    if level == 1:
        rng = b"".join(kat(case, p) for p in ("dk", "m", "salt"))
    else:
        rng = shake_256(f"tri-kem-v51/{level}/{case}".encode()).digest(48+k)
    seed, m, salt = rng[:32], rng[32:-16], rng[-16:]
    raw = subprocess.check_output([folder / f"ref{level}"], cwd=folder, input=rng)
    ek, dk = raw[:32+nu], raw[32+nu:64+nu]
    ct = raw[64+nu:-192]
    key, valid, *bad = [raw[i:i+32] for i in range(len(raw)-192, len(raw), 32)]
    u, v = ct[:nu], ct[nu:-16]
    require(dk == seed and key == valid and len(v) == nv and ct[-16:] == salt, "C framing")
    if level == 1:
        require([ek, ct, key] == [kat(case, p) for p in ("ek", "ct", "key")], "C vs HQC-1 KAT")
    yield words(seed), words(ek, dk)
    yield words(ek, m, salt), words(u, v, salt, key)
    yield words(dk, u, v, salt), words(valid)
    # Independent J check. The unused high bits of u belong to the received bytes.
    sigma = shake_256(seed+bytes([k])).digest(32+k)[32:]
    prefix = sha3_256(ek+b"\x01").digest() + sigma
    for (i, bit), fallback in zip(((0, 1), (-17, 128), (-1, 1), (nu-1, 128)), bad, strict=True):
        altered = bytearray(ct)
        altered[i] ^= bit
        require(sha3_256(prefix+altered+b"\x03").digest() == fallback != key, "C rejection vs J")
        yield words(dk, altered[:nu], altered[nu:-16], altered[-16:]), words(fallback)


def vectors(folder):
    lines, info = [], []
    for level in PARAMS:
        compile_c(level, folder)
    for case in range(2):
        data = {level: list(generate(level, case, folder)) for level in PARAMS}
        for j, name in enumerate(OPS):
            for level in (1, 3, 5):
                inputs, outputs = data[level][j]
                lines.append(f"{level//2} {min(j, 2)} {max(0, j-2)} {len(inputs)} {len(outputs)} {case%2}")
                lines.extend(inputs + outputs)
                info.append(dict(level=level, case=case, op=name, inputs=len(inputs), outputs=len(outputs)))
    return "\n".join([str(len(info)), *lines, ""]).encode(), info


def snapshot():
    files = [LIST, *RTL, TB, CFILE, Path(__file__).resolve(), Path(sampling.__file__), sampling.TB]
    folders = INC + [f"src/{d}/hqc-{level}" for d in ("common", "ref") for level in PARAMS]
    reference = SOURCES + sorted(p for d in folders for p in (REF / d).glob("*.h"))
    return dict(sources={str(p.relative_to(HERE)): digest(p) for p in files},
                reference={str(p.relative_to(REF)): digest(p) for p in reference})


def models():
    vendor = Path(os.environ["VIVADO_HOME"]) / "data/verilog/src"
    return [vendor / name for name in VENDOR]


def simulate(folder, data):
    folder.mkdir(parents=True)
    (folder / "vectors.txt").write_bytes(data)
    commands = [list(map(str, [*FLAGS, *RTL, TB, *models(), *TOP])), ["./simv"]]
    (folder / "commands.json").write_text(json.dumps(commands, indent=2)+"\n")
    for name, cmd in zip(("compile.log", "run.log"), commands, strict=True):
        with (folder / name).open("x") as out:
            subprocess.run(cmd, cwd=folder, stdout=out, stderr=subprocess.STDOUT, check=True)


def audit_commands(folder, data):
    require((folder / "vectors.txt").read_bytes() == data, "vectors vs C")
    compile_cmd, run_cmd = json.loads((folder / "commands.json").read_bytes())
    inputs = compile_cmd[len(FLAGS):-len(TOP)]
    require(compile_cmd == FLAGS + inputs + TOP and run_cmd == ["./simv"], "VCS flags")
    paths = [str(p.relative_to(HERE)) for p in [*RTL, TB]] + VENDOR
    require(all(p.endswith("/"+name) for p, name in zip(inputs, paths, strict=True)), "VCS inputs")
    compile_log = (folder / "compile.log").read_text()
    require(re.findall(r"^Parsing design file '(.*)'$", compile_log, re.M) == inputs, "VCS compile log")
    run_log = (folder / "run.log").read_text()
    require(not re.search(r"^(?:Warning|Error|Fatal|MISMATCH)", compile_log+run_log, re.M|re.I),
            "VCS diagnostics")
    require(run_log.count("$finish at simulation time") == 1, "VCS completion")
    return run_log


def transfer_edges(first, count, period, blocked):
    t = first
    while count:
        if t % period not in blocked:
            count -= 1
        t += 1
    return t-first


def audit_rows(log, info):
    lines = [s for s in log.splitlines() if s.startswith(("PASS", "TIMING", "TRI KEM"))]
    require(len(lines) == 2*len(info)+1 and
            lines[-1] == f"TRI KEM PASS commands={len(info)} invalid_commands=2 reset=1", "summary")
    for i, row in enumerate(info):
        t, p = lines[2*i:2*i+2]
        require(t.startswith(f"TIMING {i} ") and p.startswith(f"PASS {i} "), "command order")
        last, first, core, saved, checked = map(int, t.split()[2:])
        elapsed, idle_in, idle_out, hits, rejects, patches, got = map(int, p.split()[2:])
        ni, no = row["inputs"], row["outputs"]
        slow = row["case"] == 1
        require(last == ni+idle_in == (transfer_edges(1, ni, 7, {2}) if slow else ni), "input edges")
        require(first == last+1+core and core > 0 and got == no, "processing edges")
        require(elapsed-first == no+idle_out == (transfer_edges(first, no, 5, {1, 2}) if slow else no),
                "output edges")
        n, w, wr = sampling.SPECS[row["level"]]
        op = min(OPS.index(row["op"]), 2)
        require(saved == (2*w, 3*wr, 2*w+3*wr)[op], "support cardinality")
        require(checked == (2*(n//128)+1 if op == 2 else 0), "FO comparisons")
        require(min(hits, rejects, patches) >= 0 and (op != 0 or not patches) and
                (op != 1 or hits == rejects == 0), "sample statistics")
        row.update(elapsed=elapsed, core=core, input_stalls=idle_in, output_stalls=idle_out,
                   saved=saved, checked=checked, duplicates=hits, rejects=rejects, patches=patches)
    for field in ("duplicates", "rejects", "patches", "output_stalls"):
        require(sum(r[field] for r in info) > 0, "missing coverage for "+field)
    # Four initial reset edges, two invalid commands, one interrupted command,
    # two input beats, 740 processing edges and three reset edges before case 0.
    preamble = 4 + 2 + 1 + 2 + 740 + 3
    picoseconds = 10000 * (preamble + sum(r["elapsed"] for r in info))
    require(re.findall(r"^Time: (\d+) ps$", log, re.M) == [str(picoseconds)], "total simulated time")
    return info


def main():
    cli = ArgumentParser(description=__doc__)
    actions = cli.add_mutually_exclusive_group()
    actions.add_argument("--check", action="store_true", help="replay C and audit stored VCS evidence (default)")
    actions.add_argument("--record", action="store_true", help="write initial receipt once")
    actions.add_argument("--run", type=Path, metavar="NEW_DIR", help="repeat VCS in a new directory")
    args = cli.parse_args()
    require(not args.record or not ARCHIVE, "archive receipts are read-only")
    folder = args.run.resolve() if args.run else WORK
    before = snapshot()
    with TemporaryDirectory() as tmp:
        data, info = vectors(Path(tmp))
    if args.run:
        simulate(folder, data)
    log = audit_commands(folder, data)
    receipt = dict(**before, cases=audit_rows(log, info), sampling=sampling.check())
    require(before == snapshot(), "sources changed while running")
    if args.record or args.run or (not ARCHIVE and "VIVADO_HOME" in os.environ):
        receipt["vendor"] = {p.name: digest(p) for p in models()}
    if not args.run:
        receipt["evidence"] = {f: digest(folder / f) for f in FILES}
    if args.record:
        with RECORD.open("x") as out:
            out.write(json.dumps(receipt, indent=2)+"\n")
    expected = json.loads(RECORD.read_bytes())
    if args.run:
        del expected["evidence"]
    elif "vendor" not in receipt:
        del expected["vendor"]
    require(receipt == expected, "result or source digest changed")
    action = "VCS run" if args.run else "VCS log audit"
    print(f"PASS {action} vs C × {len(info)}, invalid commands × 2, reset × 1, Icarus sampler × 6")


if __name__ == "__main__":
    main()
