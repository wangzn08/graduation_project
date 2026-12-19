#!/usr/bin/env python3
"""Run `python3 at10/experiments/ring/reuse/samples.py` from the project root.

Requires Python 3.9+ and a C11 compiler on a little-endian host. Build the
unmodified v5.1 reference three ways. HQC-1 replays the 100 KAT inputs from
at10/tb/vectors_v51. HQC-3/5 use deterministic SHAKE256 test randomness
instead of official KATs. Positions are in the sampler's original order.
"""
import hashlib
import io
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
REFERENCE = ROOT / "latest/c_ref/model_v51"
KATS = ROOT / "at10/tb/vectors_v51"
OUT = ROOT / "at10/build/reuse"
CASES = 100
PARAMETERS = {1: (17669, 67, 76), 3: (35851, 101, 114), 5: (57637, 132, 150)}


def kat(case, name):
    return bytes.fromhex((KATS / f"case_{case:03d}_{name}.mem").read_text())


def stimulus(level, case):
    if level == 1:
        return b"".join(kat(case, s) for s in ("dk", "m", "salt"))
    domain = f"HQC-v5.1-ring-reuse/{level}/{case}".encode("ascii")
    return hashlib.shake_256(domain).digest(32 + {3: 24, 5: 32}[level] + 16)


def build_and_run(level):
    sources = sorted(REFERENCE.glob("src/*/*.c"))
    sources = [f for f in sources if f.parent.name in ("ref", "common")]
    inc = ["-Ilib/fips202"]
    for dirname in ("src/common", "src/ref"):
        inc.extend([f"-I{dirname}", f"-I{dirname}/hqc-{level}"])
    with tempfile.TemporaryDirectory() as directory:
        binary = Path(directory) / f"samples{level}"
        subprocess.run([os.environ.get("CC", "cc"), "-std=c11", "-O2", "-DREF_MODE",
                        *inc, HERE / "samples.c", *sources, "lib/fips202/fips202.c",
                        "-o", binary], cwd=REFERENCE, check=True)
        data = b"".join(stimulus(level, i) for i in range(CASES))
        return io.BytesIO(subprocess.check_output([binary], input=data))


def check_output(h, support, addend, expected, n):
    # Verify the whole polynomial independently of the C sampler's replay.
    value = sum(1 << p for p in addend)
    for p in support:
        value ^= (h << p) | (h >> (n - p))
    if value & ((1 << n) - 1) != int.from_bytes(expected, "little"):
        raise ValueError("C polynomial and exported positions disagree")


def generate(level):
    data = build_and_run(level)
    n, wy, wr, n_in, n_ek, n_ct = map(int, data.readline().split())
    if (n, wy, wr) != PARAMETERS[level] or n_in != len(stimulus(level, 0)):
        raise ValueError("unexpected HQC parameters")
    width = (n + 7) // 8

    def read_positions(w):
        positions = struct.unpack(f"<{w}I", data.read(4 * w))
        if len(set(positions)) != w or max(positions) >= n:
            raise ValueError("invalid support")
        return positions

    for case in range(CASES):
        ek, ct = data.read(n_ek), data.read(n_ct)
        y, x = read_positions(wy), read_positions(wy)
        r2, r1 = read_positions(wr), read_positions(wr)
        if level == 1 and (ek != kat(case, "ek") or ct != kat(case, "ct") or
                           struct.pack(f"<{wr}H", *r2) != kat(case, "r2")):
            raise ValueError(f"KAT mismatch in case {case}")
        h = int.from_bytes(hashlib.shake_256(ek[:32]).digest(width), "little")
        h &= (1 << n) - 1
        check_output(h, y, x, ek[32:], n)
        check_output(h, r2, r1, ct[:width], n)
        for operand, positions in (("y", y), ("r2", r2)):
            yield dict(n=n, w=len(positions), level=level, case=case,
                       operand=operand, positions=positions)
    if data.read():
        raise ValueError("unexpected data after final sample")


def main():
    if sys.byteorder != "little":
        raise SystemExit("little-endian C reference required")
    manifest = REFERENCE.parent / "hqc51_sha256.txt"
    for record in manifest.read_text().splitlines():
        digest, name = record.split(maxsplit=1)
        if hashlib.sha256((REFERENCE / name).read_bytes()).hexdigest() != digest:
            raise SystemExit(f"reference checksum mismatch for {name}")
    OUT.mkdir(exist_ok=True, parents=True)
    samples = [row for level in PARAMETERS for row in generate(level)]
    payload = json.dumps(samples, separators=(",", ":")) + "\n"
    (OUT / "samples.json").write_text(payload)
    print(len(samples), "supports verified", hashlib.sha256(payload.encode()).hexdigest())


if __name__ == "__main__":
    main()
