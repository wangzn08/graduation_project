"""将 row 的原 RTL 三档冒烟、加速模型输入与三档全量回执绑定并比较。"""
from argparse import ArgumentParser
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import json
import subprocess
import sys

from prepare import BUILD, HERE, R37, VERIFY, generate
from common import BENCH, digest, dump, identity, require
from check import verify


def records(path):
    data = (path / "vectors.txt").read_bytes().splitlines()
    events = [line.split() for line in (path / "run.log").read_text().splitlines()
              if line.startswith(("VECTOR ", "TIMING ", "PASS "))]
    count = int(data[0])
    offset = 1
    require(len(events) == 3 * count, path)
    rows = []
    for i in range(count):
        vector, timing, result = events[3 * i:3 * i + 3]
        require([row[:2] for row in (vector, timing, result)] ==
                [[name, str(i)] for name in ("VECTOR", "TIMING", "PASS")], path)
        header = list(map(int, data[offset].split()))
        require(header == list(map(int, vector[2:])), (path, i))
        stop = offset + 1 + header[3] + header[4]
        rows.append((data[offset:stop], timing[2:], result[2:]))
        offset = stop
    require(offset == len(data), path)
    return rows


def compare(src, trial):
    reference = records(trial / "full/part00")
    count = 0
    for level in (1, 3, 5):
        original = records(src / f"hqc{level}")
        require(len(original) == 7, level)
        for op, row in enumerate(original):
            require(row == reference[3 * op + level // 2], ("event mismatch", level, op))
            count += 1
    return count


def main():
    cli = ArgumentParser(description=__doc__)
    cli.add_argument("--source", type=Path, default=BUILD / "kem/row")
    cli.add_argument("--build", type=Path, default=BUILD / "regression")
    cli.add_argument("--record", action="store_true", help="在新目录首次写入对照回执")
    args = cli.parse_args()
    source, build = args.source.resolve(), args.build.resolve()
    trial = build / "row"
    require(source.name == "row", source)
    subprocess.run([sys.executable, "-B", str(R37 / "kem/score.py"), "row", "--out",
                    str(source.parent)], check=True)
    with TemporaryDirectory(dir=build) as tmp:
        meta = generate(source, Path(tmp) / "generated")
    require(meta == json.loads((build / "inputs.json").read_text()), "generation metadata")
    require(identity(build / "generated") == identity(trial / "snapshot") ==
            meta["accelerated"], "model mismatch")
    require(digest(source / BENCH) == digest(trial / "snapshot" / BENCH), "different bench")
    full = verify(SimpleNamespace(tag="row", trial=trial, source33=R37.parent / "thirtythird",
                                  data33=None, suite="full"), live=True, record=False)
    same = compare(source, trial)
    require(same == 21 and full["total"] == 2100 and
            all(lvl["matched_decaps"] == 100 for lvl in full["levels"].values()), "coverage")
    receipt = dict(official_rtl=meta["official_rtl"]["rtl_sha256"],
                   model=meta["accelerated"]["rtl_sha256"],
                   original_run=digest(source / "result.json"), matching_commands=same,
                   model_run=digest(trial / "full/summary.json"), model_commands=full["total"],
                   control_resets=full["resets"], invalid_commands=full["invalid_commands"],
                   model_core={k: x["core_total"] for k, x in full["levels"].items()},
                   model_with_ports={k: x["elapsed_without_stalls_total"] for k, x in full["levels"].items()})
    result = build / "review.json"
    if args.record:
        with result.open("x") as f:
            f.write(dump(receipt))
    require(json.loads(result.read_text()) == receipt, "unexpected summary")
    print("PASS", same, "original vs model commands", full["total"], "model commands")


if __name__ == "__main__":
    main()
