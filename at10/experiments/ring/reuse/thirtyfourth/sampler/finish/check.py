"""第四版复用前版向量、位图检查和正式测试台，另查提前发射期间的支撑读口。"""
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import importlib.util
import json

HERE = Path(__file__).resolve().parent
RTL = HERE / "hqc_tri_support.sv"
EARLY = HERE / "early.svh"
RECEIPT = HERE / "results.json"
spec = importlib.util.spec_from_file_location("beta", HERE.parent / "fast/check.py")
beta = importlib.util.module_from_spec(spec)
spec.loader.exec_module(beta)
require = beta.require


def check():
    previous = json.loads(beta.RECEIPT.read_bytes())
    for path, digest in previous["sources"].items():
        require(sha256((beta.alpha.TOP / path).read_bytes()).hexdigest() == digest, path)
    data, meta = beta.alpha.vectors()
    require(len(meta) == previous["trials"] == 624 and
            sha256(data).hexdigest() == previous["vectors_sha256"], "different inputs")
    # 公用测试台用 .* 实例化。仅在临时目录补声明、附加早读检查，保留原台全部断言。
    source = beta.alpha.TB.read_text()
    require(source.count("wire take, done;") == source.count("endmodule") == 1, "bench signature")
    with TemporaryDirectory() as tmp:
        beta.RTL = RTL
        bench = Path(tmp) / "bench.sv"
        bench.write_text(source.replace("wire take, done;", "wire take, done, early;")
                         .replace("endmodule", EARLY.read_text()+"\nendmodule"))
        standard = beta.alpha.TB
        try:
            beta.alpha.TB = bench
            stats, watch = beta.simulate(data, meta)
        finally:
            beta.alpha.TB = standard
    for key in ("probes", "clear_edges", "clear_words", "forwards", "patches"):
        require(watch[key] == previous["watch"][key], "bitmap "+key)
    levels = {}
    for level, (_, _, weight) in beta.alpha.PARAMS.items():
        rows = dict(early_to_done=2*weight+2)
        for enc, name in enumerate(("secret", "ephemeral")):
            old = previous["levels"][str(level)][name]["beta"]
            series = [stats[i, enc, level][0] for i in range(100)]
            rows[name] = dict(first=series[0], min=min(series), max=max(series), total=sum(series))
            if enc:
                require(min(series) == max(series) == old["first"]+3, "ephemeral cycles")
                rows["to_early"] = series[0]-rows["early_to_done"]
        levels[str(level)] = rows
    extremes = [dict(case=c, enc=e, level=l, elapsed_wait=stats[c, e, l])
                for c, e, l, _ in meta if isinstance(c, str)]
    trace = json.dumps([stats[c, e, l] for c, e, l, _ in meta]).encode()
    return dict(trials=len(meta), levels=levels, watch=watch, extremes=extremes,
                timing_sha256=sha256(trace).hexdigest(), vectors_sha256=sha256(data).hexdigest(),
                sources={str(p.relative_to(beta.alpha.TOP)): sha256(p.read_bytes()).hexdigest()
                         for p in (RTL, EARLY, beta.RECEIPT, beta.alpha.TB, beta.alpha.SEEDS,
                                   Path(__file__).resolve())})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--record", action="store_true", help="首次记录结果")
    args = parser.parse_args()
    result = check()
    if args.record:
        with RECEIPT.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    require(result == json.loads(RECEIPT.read_bytes()), "delta sampler receipt")
    print("PASS delta sampler", result["trials"], "trials, 2 interruptions, early r2 port")
    for level, row in result["levels"].items():
        print(level, row)
