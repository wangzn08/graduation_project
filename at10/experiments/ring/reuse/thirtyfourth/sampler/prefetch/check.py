"""对第四、第五版施加同一输入，逐拍比对端口和内部关键状态。"""
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import importlib.util
import json

HERE = Path(__file__).resolve().parent
RTL = HERE / "hqc_tri_support.sv"
COMPARE = HERE / "compare.svh"
RECEIPT = HERE / "results.json"
spec = importlib.util.spec_from_file_location("delta", HERE.parent / "finish/check.py")
delta = importlib.util.module_from_spec(spec)
spec.loader.exec_module(delta)
beta = delta.beta
require = beta.require


def check():
    previous = json.loads(delta.RECEIPT.read_bytes())
    for path, digest in previous["sources"].items():
        require(sha256((beta.alpha.TOP / path).read_bytes()).hexdigest() == digest, path)
    data, meta = beta.alpha.vectors()
    require(len(meta) == previous["trials"] == 624 and
            sha256(data).hexdigest() == previous["vectors_sha256"], "different inputs")
    standard = beta.alpha.TB
    source = standard.read_text()
    require(source.count("wire take, done;") == source.count("endmodule") == 1, "bench signature")
    old = delta.RTL.read_text()
    require(old.count("module hqc_tri_support (") == 1, "delta signature")
    with TemporaryDirectory() as tmp:
        beta.RTL = RTL
        bench = Path(tmp) / "bench.sv"
        compare = delta.EARLY.read_text()+"\n"+COMPARE.read_text()
        bench.write_text(old.replace("module hqc_tri_support (", "module hqc_tri_support_delta (")+
                         "\n"+source.replace("wire take, done;", "wire take, done, early;")
                         .replace("endmodule", compare+"\nendmodule"))
        try:
            beta.alpha.TB = bench
            stats, watch = beta.simulate(data, meta)
        finally:
            beta.alpha.TB = standard
    require(watch == previous["watch"], "delta bitmap events")
    trace = json.dumps([stats[c, e, l] for c, e, l, _ in meta]).encode()
    digest = sha256(trace).hexdigest()
    require(digest == previous["timing_sha256"], "delta cycles or waits")
    return dict(trials=len(meta), timing_sha256=digest, vectors_sha256=previous["vectors_sha256"],
                watch=watch, sources={str(p.relative_to(beta.alpha.TOP)): sha256(p.read_bytes()).hexdigest()
                                      for p in (RTL, COMPARE, delta.RECEIPT, beta.WATCH,
                                                Path(beta.__file__), Path(beta.alpha.__file__),
                                                Path(__file__).resolve())})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--record", action="store_true", help="首次记录结果")
    args = parser.parse_args()
    result = check()
    if args.record:
        with RECEIPT.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    require(result == json.loads(RECEIPT.read_bytes()), "prefetch sampler receipt")
    print("PASS prefetch vs delta", result["trials"], "trials, 2 interruptions, matching edges")
