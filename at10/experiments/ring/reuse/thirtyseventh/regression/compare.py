"""核对 R36 ahead 与 R37 row 加速版的 2100 条输入、计拍和参考回执。"""
from pathlib import Path
from statistics import mean
import csv
import json

from prepare import BUILD
from common import OPS, LEVELS, digest, require


def load(directory):
    summary = json.loads((directory / "summary.json").read_text())
    require(summary["plan"] == digest(directory / "plan.json"), directory)
    require(summary["measurements"] == digest(directory / "measurements.csv"), directory)
    plan = json.loads((directory / "plan.json").read_text())
    with (directory / "measurements.csv").open() as f:
        rows = list(csv.DictReader(f))
    require(len(rows) == summary["total"] == 2100, "command count")
    return summary, plan, rows


def compare(ahead, row):
    old, op, x = load(ahead)
    new, np, y = load(row)
    require((old["tag"], new["tag"]) == ("ahead", "row"), "candidate labels")
    require(op["shards"] == np["shards"] and op["reference"] == np["reference"], "different vectors")
    fields = ("part", "seq", "level", "case", "op", "stall", "input_words", "output_words",
              "last_load", "input_stalls", "saved", "checked", "hits", "retries", "patches")
    for i, (a, b) in enumerate(zip(x, y, strict=True)):
        require(all(a[k] == b[k] for k in fields), ("different record", i))
    for level in map(str, LEVELS):
        totals = dict()
        for case in range(100):
            pairs = [(int(a["core"]), int(b["core"])) for a, b in zip(x, y, strict=True)
                     if a["level"] == level and a["case"] == str(case) and a["op"] in OPS[:3]]
            require(len(pairs) == 3, "triple")
            totals[case] = tuple(map(sum, zip(*pairs, strict=True)))
        first, second = map(mean, zip(*totals.values(), strict=True))
        diffs = {a - b for a, b in totals.values()}
        require(first == old["levels"][level]["core_total"]["mean"], "ahead")
        require(second == new["levels"][level]["core_total"]["mean"], "row")
        print(f"HQC-{level} ahead={first:.2f} row={second:.2f} saved={sorted(diffs)} "
              f"mean reduction={100*(first-second)/first:.4f}%")
    print("PASS 2100 matching reference records")


if __name__ == "__main__":
    compare(BUILD.parent / "thirtysixth/verification/ahead/fast/full", BUILD / "regression/row/full")
