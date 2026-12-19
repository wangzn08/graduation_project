"""复核 lean 的原版 RTL 冒烟、全量加速仿真和与 R36 ahead 的逐笔差异。"""
from argparse import ArgumentParser
from pathlib import Path
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import json
import subprocess
import sys

from model import BUILD, R37, generate
from common import BENCH, LEVELS, OPS, digest, dump, identity, require
from check import stats, verify
sys.path.insert(0, str(R37 / "regression"))
from review import compare as original_comparison
from compare import load


def confirm(trial, tag):
    args = SimpleNamespace(tag=tag, trial=trial, source33=R37.parent / "thirtythird",
                           data33=None, suite="full")
    checked = verify(args, live=True, record=False)
    summary, plan, rows = load(trial / "full")
    require(checked == summary and summary["tag"] == tag, ("summary", tag))
    require(all(lvl["matched_decaps"] == 100 for lvl in summary["levels"].values()), "rejects")
    return summary, plan, rows


def paired(ref, trial):
    old, prior, x = confirm(ref, "ahead")
    new, current, y = confirm(trial, "lean")
    require(prior["shards"] == current["shards"] and prior["reference"] == current["reference"],
            "different test data")
    fields = ("part", "seq", "level", "case", "op", "stall", "input_words", "output_words",
              "last_load", "input_stalls", "saved", "checked", "hits", "retries", "patches")
    diff = {}
    for i, (a, b) in enumerate(zip(x, y, strict=True)):
        require(all(a[k] == b[k] for k in fields), ("different event", i))
        key = (a["level"], int(a["case"]), a["op"])
        require(key not in diff, key)
        diff[key] = int(b["core"]) - int(a["core"])
        require(diff[key] == int(b["elapsed_without_stalls"]) - int(a["elapsed_without_stalls"]),
                ("port boundary", key))
    result = {}
    for level in map(str, LEVELS):
        whole = [sum(diff[level, case, op] for op in OPS[:3]) for case in range(100)]
        per = {op: stats([diff[level, case, op] for case in range(100)]) for op in OPS}
        base = old["levels"][level]
        lean = new["levels"][level]
        inc = stats(whole)
        require(abs(lean["core_total"]["mean"] - base["core_total"]["mean"] - inc["mean"])
                < 1e-8, ("core delta", level))
        result[level] = dict(ahead_core=base["core_total"],
                             ahead_with_ports=base["elapsed_without_stalls_total"],
                             extra_cycles=inc, extra_by_operation=per,
                             increase_pct=round(100 * inc["mean"] / base["core_total"]["mean"], 5))
    return new, result


def main():
    cli = ArgumentParser(description=__doc__)
    cli.add_argument("--source", type=Path, default=BUILD / "kem/lean")
    cli.add_argument("--build", type=Path, default=BUILD / "lean_check")
    cli.add_argument("--ahead", type=Path,
                     default=BUILD.parent / "thirtysixth/verification/ahead/fast")
    cli.add_argument("--record", action="store_true", help="首次新建 review.json")
    args = cli.parse_args()
    source, build = args.source.resolve(), args.build.resolve()
    trial = build / "lean"
    require(source.name == "lean", source)
    subprocess.run([sys.executable, "-B", str(R37 / "kem/score.py"), "lean", "--out",
                    str(source.parent)], check=True)
    with TemporaryDirectory(dir=build) as tmp:
        meta = generate(source, Path(tmp) / "generated")
    require(meta == json.loads((build / "inputs.json").read_text()), "generation metadata")
    require(identity(build / "generated") == identity(trial / "snapshot") ==
            meta["accelerated"], "model mismatch")
    require(digest(source / BENCH) == digest(trial / "snapshot" / BENCH), "different bench")
    full, compared = paired(args.ahead.resolve(), trial)
    same = original_comparison(source, trial)
    require(same == 21 and full["total"] == 2100, "coverage")
    receipt = dict(official_rtl=meta["official_rtl"]["rtl_sha256"],
                   model=meta["accelerated"]["rtl_sha256"],
                   original_run=digest(source / "result.json"), matching_commands=same,
                   model_run=digest(trial / "full/summary.json"), model_commands=full["total"],
                   control_resets=full["resets"], invalid_commands=full["invalid_commands"],
                   model_core={k: x["core_total"] for k, x in full["levels"].items()},
                   model_with_ports={k: x["elapsed_without_stalls_total"] for k, x in full["levels"].items()},
                   matched_decaps={k: x["matched_decaps"] for k, x in full["levels"].items()},
                   ahead_run=digest(args.ahead / "full/summary.json"),
                   matched_ahead_commands=2100, lean_vs_ahead=compared)
    result = build / "review.json"
    if args.record:
        with result.open("x") as f:
            f.write(dump(receipt))
    require(json.loads(result.read_text()) == receipt, "unexpected summary")
    for tier, values in compared.items():
        print("HQC-" + tier, "extra cycles", values["extra_cycles"], "pct", values["increase_pct"])
    print("PASS", same, "original vs model commands", full["total"], "model vs ahead commands")


if __name__ == "__main__":
    main()
