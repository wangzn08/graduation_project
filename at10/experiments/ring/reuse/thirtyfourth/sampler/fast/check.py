"""按首版同一组 624 个请求重跑快版，另校验双口清表、前递和逐字写回。"""
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import importlib.util
import json
import subprocess

HERE = Path(__file__).resolve().parent
RTL = HERE / "hqc_tri_support.sv"
WATCH = HERE / "watch.sv"
RECEIPT = HERE / "results.json"
spec = importlib.util.spec_from_file_location("alpha", HERE.parent / "check.py")
alpha = importlib.util.module_from_spec(spec)
spec.loader.exec_module(alpha)
require = alpha.require


def simulate(data, meta):
    with TemporaryDirectory() as tmp:
        (Path(tmp) / "samples.txt").write_bytes(data)
        subprocess.run(["iverilog", "-g2012", "-Wall", "-s", "tb_hqc51_sampler",
                        "-s", "tb_sampler_watch", "-o", "sim", RTL, alpha.TB, WATCH],
                       check=True, cwd=tmp)
        proc = subprocess.run(["vvp", "sim"], cwd=tmp, text=True, stdout=subprocess.PIPE)
    output = proc.stdout.splitlines()
    require(not proc.returncode and f"SAMPLER PASS trials={len(meta)} resets=2" in output,
            proc.stdout[-700:])
    stats = {}
    observations = [s.split()[1:] for s in output if s.startswith("SAMPLE ")]
    for i, ((case, enc, level, expected), row) in enumerate(zip(meta, observations, strict=True)):
        idx, *counts, waits, elapsed = map(int, row)
        require(idx == i and counts == expected and elapsed > waits >= 0, (case, enc, level))
        stats[case, enc, level] = [elapsed, waits]
    watch, = [s for s in output if s.startswith("WATCH ")]
    clear, words, probes, forward, patches, simultaneous = map(int, watch.split()[1:])
    expected_clear = sum((2+e)*(alpha.PARAMS[l][0]//256+1) for _, e, l, _ in meta)
    expected_words = sum((2+e)*(alpha.PARAMS[l][0]//128+1) for _, e, l, _ in meta)
    require((clear, words) == (expected_clear, expected_words), "clear count")
    require(probes == sum(c[1]+c[3] for _, _, _, c in meta) and
            patches == sum(c[4] for _, _, _, c in meta), "support probes")
    require(forward > 0 and simultaneous > 0, "no bypass or overlapping transfers")
    return stats, dict(clear_edges=clear, clear_words=words, probes=probes, forwards=forward,
                       patches=patches, simultaneous=simultaneous)


def summarize():
    base = json.loads(alpha.RECEIPT.read_bytes())
    for path, digest in base["sources"].items():
        require(sha256((alpha.TOP / path).read_bytes()).hexdigest() == digest, "stale source "+path)
    data, meta = alpha.vectors()
    require(len(meta) == base["trials"] == 624 and
            sha256(data).hexdigest() == base["vectors_sha256"], "different inputs")
    stats, watch = simulate(data, meta)
    by_level = {}
    for level in alpha.PARAMS:
        rows = {}
        for enc, name in enumerate(("secret", "ephemeral")):
            old = base["levels"][str(level)][name]["r34"]
            series = [stats[i, enc, level][0] for i in range(100)]
            rows[name] = dict(alpha=old, beta=dict(first=series[0], min=min(series), max=max(series),
                                                  total=sum(series)))
        by_level[str(level)] = rows
    extremes = [dict(case=r["case"], level=r["level"], enc=r["enc"], alpha=r["new"],
                     beta=stats[r["case"], r["enc"], r["level"]]) for r in base["extremes"]]
    trace = json.dumps([stats[c, e, l] for c, e, l, _ in meta]).encode()
    return dict(trials=len(meta), levels=by_level, extremes=extremes, watch=watch,
                timing_sha256=sha256(trace).hexdigest(), vectors_sha256=base["vectors_sha256"],
                sources={str(p.relative_to(alpha.TOP)): sha256(p.read_bytes()).hexdigest()
                         for p in (RTL, WATCH, alpha.RECEIPT, Path(__file__).resolve())})


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--record", action="store_true", help="首次记录快版结果")
    args = cli.parse_args()
    result = summarize()
    if args.record:
        with RECEIPT.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    require(result == json.loads(RECEIPT.read_bytes()), "beta sampler receipt")
    print("PASS beta sampler", result["trials"], "trials, 2 interruptions", result["watch"])
    for level, rows in result["levels"].items():
        print(level, *(f'{name} {s["alpha"]["total"]/100:.2f} -> {s["beta"]["total"]/100:.2f}'
                       for name, s in rows.items()))
