"""仅用发布包和留存的 VCS 日志，复核第 37 轮替换乘法器后的三档冒烟数据。"""
import argparse
import json
from pathlib import Path
import re
from run import ARCHIVE, ARCHIVE_SHA, BUILD, LEVELS, require, sha, sources


def events(lines):
    return [s for s in lines if s.startswith(("CONTROL ", "VECTOR ", "TIMING ", "PASS ", "TRI KEM "))]


def compare(actual, baseline, equal_cycles):
    require(len(actual) == len(baseline) == 23, "event count")
    require(actual[0] == baseline[0] and actual[-1] == baseline[-1], "control event")
    core, previous, port = [], [], []
    for index in range(7):
        start = 3 * index + 1
        require(actual[start] == baseline[start], f"vector {index}")
        for offset, marker, variable in ((1, "TIMING", (3, 4)), (2, "PASS", (2,))):
            new, old = actual[start + offset].split(), baseline[start + offset].split()
            require(new[0] == marker and len(old) == len(new), f"missing {marker}")
            for i, value in enumerate(old):
                require(new[i] == value or (not equal_cycles and i in variable), actual[start + offset])
        _, idx, last, first, duration, _, _ = actual[start + 1].split()
        require(int(idx) == index and int(first) - int(last) - 1 == int(duration) > 0, "core timing")
        elapsed = int(actual[start + 2].split()[2])
        words = int(actual[start + 2].split()[-1])
        require(elapsed == 1 + int(last) + int(duration) + words, "port timing")
        core.append(int(duration))
        previous.append(int(baseline[start + 1].split()[4]))
        port.append(elapsed)
    require(len(set(core[2:])) == 1, "reject timing changed")
    total, ref = sum(core[:3]), sum(previous[:3])
    return dict(core=core, ahead=previous, elapsed=port, total=total, ahead_total=ref, saved=ref-total,
                reduction_pct=round(100 * (ref - total) / ref, 5))


def report(work, archive, record=False):
    metadata = json.loads((work / "inputs.json").read_bytes())
    tag = metadata["tag"]
    data = sources(archive, tag)
    expected = {p: sha(v) for p, v in data.items()}
    require(expected == metadata["inputs"] and metadata["archive"] == ARCHIVE_SHA, "input digest")
    for name, content in data.items():
        require((work / name).read_bytes() == content, name)
    require(sha((work / "simv").read_bytes()) == metadata["executable"], "VCS executable")
    logs = ["compile.log", "inputs.json"]
    results = {}
    for level in LEVELS:
        folder = f"hqc{level}"
        require((work / folder / "vectors.txt").read_bytes() == data[f"tb/{folder}/vectors.txt"], folder)
        logs.append(f"{folder}/run.log")
        text = (work / logs[-1]).read_text()
        require(not re.search(r"^(?:Fatal|Error|MISMATCH)|cannot open|Failed to open", text, re.M | re.I)
                and text.count("$finish at simulation time") == 1, logs[-1])
        result = compare(events(text.splitlines()), data[f"tb/{folder}/events.txt"].decode().splitlines(),
                         tag in ("ahead", "wide", "dual"))
        print(tag, folder, result, flush=True)
        results[str(level)] = result
    result = dict(tag=tag, levels=results, archive=ARCHIVE_SHA, inputs=expected,
                  logs={p: sha((work / p).read_bytes()) for p in logs})
    receipt = work / "result.json"
    if record:
        with receipt.open("x") as f:
            f.write(json.dumps(result, indent=2) + "\n")
    else:
        require(json.loads(receipt.read_bytes()) == result, "summary differs")
    print("PASS", tag, "21 commands, 12 rejects, 6 invalid commands, 3 resets", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tags", nargs="+")
    parser.add_argument("--archive", type=Path, default=ARCHIVE)
    parser.add_argument("--out", type=Path, default=BUILD)
    args = parser.parse_args()
    for tag in args.tags:
        report(args.out / tag, args.archive)
