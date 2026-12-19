"""第 35 轮组合 LUT 表穷举与采样器逐沿回归。"""
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import importlib.util
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CELLS = ROOT.parent / "thirtyfourth/verification/accel/cells.sv"
STREAM = HERE.parent / "stream"
BURST = HERE.parent / "burst/hqc_tri_support.sv"
RECEIPT = HERE / "results.json"


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


build = load("lut_source", HERE / "build.py")
stream = load("sampler_reference", STREAM / "check.py")
require = stream.require


def original(path):
    text = path.read_text()
    name = "module "+path.stem
    require(text.count(name) == 1, str(path))
    return text.replace(name, name+"_golden")


def tables():
    build.verify()
    entries = (build.SAMPLER, build.GENERATOR, build.INVERSE)
    with TemporaryDirectory() as tmp:
        golden = Path(tmp) / "originals.sv"
        golden.write_text("\n".join(original(p) for p in (BURST, build.BASE/entries[1], build.BASE/entries[2])))
        subprocess.run(["iverilog", "-g2012", "-Wall", "-s", "tb_tables", "-o", "tables",
                        CELLS, golden, *(HERE/path for path in entries), HERE/"tb_tables.sv"],
                       cwd=tmp, check=True)
        output = subprocess.check_output(["vvp", "tables"], text=True, cwd=tmp)
    expected = "TABLE PASS b=128 c=128 coeff=256 inv=256"
    require(expected in output.splitlines(), output)
    print(expected, flush=True)


def measure(limit):
    # 只替换内存中的路径。标准采样台、数学断言和原文件保持原状。
    watch = stream.watch
    saved = watch.WATCH, watch.alpha.TB, stream.TAGS
    with TemporaryDirectory() as tmp:
        observer = Path(tmp)/"watch.sv"
        observer.write_text(watch.WATCH.read_text()+"\n"+CELLS.read_text()+"\n"+original(BURST))
        bench = Path(tmp)/"bench.sv"
        bench.write_text(watch.alpha.TB.read_text().replace(
            "endmodule", (HERE/"compare.svh").read_text()+"\nendmodule"))
        try:
            watch.WATCH, watch.alpha.TB = observer, bench
            stream.TAGS = ("lut",)
            result = stream.measure("lut", limit=limit)
        finally:
            watch.WATCH, watch.alpha.TB, stream.TAGS = saved
    if limit == 100:
        previous = json.loads((STREAM/"results-burst.json").read_bytes())
        require(previous["rtl"] == stream.digest(BURST), "burst changed")
        for key in ("vectors", "levels", "counts", "trials", "resets", "all_cycles"):
            require(result[key] == previous[key], "burst mismatch "+key)
        sources = (BURST, CELLS, build.BASE/build.GENERATOR, build.BASE/build.INVERSE,
                   HERE/build.GENERATOR, HERE/build.INVERSE, HERE/"compare.svh", HERE/"build.py",
                   HERE/"tb_tables.sv", HERE/"check.py", STREAM/"results-burst.json")
        result["sources"] = dict(previous["sources"])
        for path, digest in result["sources"].items():
            require(stream.digest(ROOT.parent/path) == digest, "source changed "+path)
        for path in sources:
            result["sources"][str(path.relative_to(ROOT.parent))] = stream.digest(path)
        result["addresses"] = dict(b=128, c=128, coefficient=256, inverse=256)
    return result


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    group = cli.add_mutually_exclusive_group()
    group.add_argument("--record", action="store_true", help="首次生成回执")
    group.add_argument("--tables", action="store_true", help="仅穷举四张表")
    group.add_argument("--short", action="store_true", help="穷举、六个首例及全部定向输入")
    args = cli.parse_args()
    tables()
    if not args.tables:
        result = measure(1 if args.short else 100)
        if args.record:
            with RECEIPT.open("x") as out:
                out.write(json.dumps(result, indent=2)+"\n")
        if not args.short:
            require(result == json.loads(RECEIPT.read_bytes()), "lut sampler receipt")
        print("PASS burst vs LUT", result["trials"], "trials, 2 resets, matching cycles")
