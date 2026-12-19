"""第三版复用第二版相同的输入及旁路断言，额外核对逐请求周期和等待拍数。"""
from hashlib import sha256
from pathlib import Path
import argparse
import importlib.util
import json

HERE = Path(__file__).resolve().parent
RTL = HERE / "hqc_tri_support.sv"
RECEIPT = HERE / "results.json"
spec = importlib.util.spec_from_file_location("beta", HERE.parent / "fast/check.py")
beta = importlib.util.module_from_spec(spec)
spec.loader.exec_module(beta)


def check():
    expected = json.loads(beta.RECEIPT.read_bytes())
    for path, digest in expected["sources"].items():
        beta.require(sha256((beta.alpha.TOP / path).read_bytes()).hexdigest() == digest, path)
    beta.RTL = RTL
    current = beta.summarize()
    # 逐条比对位图写回、前递、拍数、停顿和极端输入，代码文件名和摘要另记。
    for key in ("trials", "levels", "extremes", "watch", "timing_sha256", "vectors_sha256"):
        beta.require(current[key] == expected[key], "beta vs gamma "+key)
    return dict(trials=current["trials"], timing_sha256=current["timing_sha256"],
                vectors_sha256=current["vectors_sha256"], watch=current["watch"],
                files={str(p.relative_to(beta.alpha.TOP)): sha256(p.read_bytes()).hexdigest()
                       for p in (RTL, beta.RECEIPT, Path(__file__).resolve())})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--record", action="store_true", help="首次保存核对结果")
    args = parser.parse_args()
    result = check()
    if args.record:
        with RECEIPT.open("x") as f:
            f.write(json.dumps(result, indent=2)+"\n")
    beta.require(result == json.loads(RECEIPT.read_bytes()), "gamma sampler receipt")
    print("PASS gamma sampler vs beta", result["trials"], "trials, matching cycles and stalls")
