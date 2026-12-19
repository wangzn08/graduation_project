"""第 35 轮流式采样器独立回归。沿用第 34 轮种子、Python 参考及早读检查。"""
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import importlib.util
import json

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
BASE = ROOT.parent / "thirtyfourth/sampler"
TAGS = ("stream", "burst")
spec = importlib.util.spec_from_file_location("watch", BASE / "fast/check.py")
watch = importlib.util.module_from_spec(spec)
spec.loader.exec_module(watch)
require = watch.require


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def simulate(tag, data, meta):
    # 旧清表检查按双写计数。预清时每偶地址记一对，校验后单独还原实际拍数。
    preclear = """if(tb_hqc51_sampler.dut.prune) begin
                if(wa[9]===tb_hqc51_sampler.dut.bank || wa[8:0]!==tb_hqc51_sampler.dut.count ||
                   tb_hqc51_sampler.dut.data!==0 || wa===wb) $fatal(1,"preclear mismatch");
                clear_words=clear_words+1;
                if(!wa[0]) clear_cycles=clear_cycles+1;
            end
            if(phase==5) begin"""
    original = watch.WATCH, watch.alpha.TB, watch.RTL
    monitor = watch.WATCH.read_text()
    standard = watch.alpha.TB.read_text()
    require(monitor.count("if(phase==5) begin") == 1, "bitmap monitor signature")
    require(standard.count("wire take, done;") == standard.count("endmodule") == 1, "bench signature")
    additions = (BASE / "finish/early.svh").read_text()
    require(tag in TAGS, "unsupported sampler")
    additions += "\n"+(HERE / "stream.svh").read_text()
    with TemporaryDirectory() as tmp:
        bench = Path(tmp) / "bench.sv"
        probes = Path(tmp) / "watch.sv"
        bench.write_text(standard.replace("wire take, done;", "wire take, done, early;")
                         .replace("endmodule", additions+"\nendmodule"))
        probes.write_text(monitor.replace("if(phase==5) begin", preclear))
        try:
            watch.WATCH = probes
            watch.alpha.TB = bench
            watch.RTL = HERE.parent / tag / "hqc_tri_support.sv"
            stats, counts = watch.simulate(data, meta)
        finally:
            watch.WATCH, watch.alpha.TB, watch.RTL = original
    pairs = sum(watch.alpha.PARAMS[l][2] for _, enc, l, _ in meta if enc)
    counts["clear_edges"] -= pairs
    counts["overlap_clear_edges"] = 2*pairs
    return stats, counts


def measure(tag="stream", limit=100):
    source = HERE.parent / tag / "hqc_tri_support.sv"
    data, meta = watch.alpha.vectors(limit)
    require(len(meta) == 6*limit+24, "coverage")
    stats, counts = simulate(tag, data, meta)
    levels = {}
    for level in (1, 3, 5):
        rows = []
        for enc in (0, 1):
            series = [stats[i, enc, level][0] for i in range(limit)]
            rows.append(dict(min=min(series), max=max(series), mean=sum(series)/limit,
                             late=stats["late", enc, level][0]))
        levels[str(level)] = rows
    trace = json.dumps(list(stats.values())).encode()
    return dict(tag=tag, rtl=digest(source), vectors=sha256(data).hexdigest(),
                levels=levels, counts=counts, trials=len(stats), resets=2,
                all_cycles=sha256(trace).hexdigest())


def report(tag):
    result = measure(tag)
    sources = (BASE / "check.py", BASE / "seeds.txt", BASE / "tb_hqc51_sampler.sv",
               BASE / "fast/check.py", BASE / "fast/watch.sv", BASE / "finish/early.svh",
               HERE / "stream.svh", HERE / "check.py")
    result["sources"] = {str(p.relative_to(ROOT.parent)): digest(p) for p in sources}
    return result


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("tag", nargs="?", default="stream", choices=TAGS)
    mode = cli.add_mutually_exclusive_group()
    mode.add_argument("--record", action="store_true", help="首次写入回执")
    mode.add_argument("--short", action="store_true", help="六个首例和全部定向输入")
    args = cli.parse_args()
    receipt = HERE / ("results.json" if args.tag=="stream" else f"results-{args.tag}.json")
    result = measure(args.tag, limit=1) if args.short else report(args.tag)
    if args.record:
        with receipt.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    if not args.short:
        require(result == json.loads(receipt.read_bytes()), "stream sampler receipt")
    print("PASS", args.tag, result["trials"], "trials, 2 resets", result["levels"], result["counts"])
