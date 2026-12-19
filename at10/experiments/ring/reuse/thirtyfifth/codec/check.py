"""第 35 轮。核对 compact 测试记录，或用 Icarus 重跑 LUT 版 RS/RM 编解码器。"""
from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse
import importlib.util
import json
import shutil

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
PRIOR = ROOT.parent / "thirtyfourth"
OLD = PRIOR / "codec"
WORK = PRIOR / "evidence/codec/compact"
if not WORK.is_dir():
    WORK = ROOT.parents[3] / "build/reuse/thirtyfourth/codec/compact"
LUT = ROOT / "candidates/lut/rtl"
RTL = ROOT / "rtl"
CELLS = PRIOR / "verification/accel/cells.sv"
RS = [RTL / "decaps/decoding/rs/hqc_rs_forward.sv", LUT / "decaps/decoding/rs/hqc_rs_inverse.sv"]
RM = [RTL / "decaps/decoding/rm/hqc_tri_rm.sv"]
TX = [RTL / "shared/codec/hqc_tri_encode.sv", LUT / "shared/codec/hqc_tri_generator.sv"]
DRIVERS = (OLD / "tb_codec.sv", OLD / "fold/tb_rs.sv")
CASES = ("streams.txt", "rs/input.txt")
LOGS = ("run.log", "rs/run.log")
RECEIPT = HERE / "results.json"

spec = importlib.util.spec_from_file_location("codec34", OLD / "check.py")
driver = importlib.util.module_from_spec(spec)
spec.loader.exec_module(driver)


def require(ok, why):
    if not ok:
        raise ValueError(why)


def digest(file):
    return sha256(file.read_bytes()).hexdigest()


def normalized(text):
    return [line for line in text.splitlines() if line.startswith(("FRAME ", "PASS "))]


def run(model=None):
    """所有编译产物和向量副本仅存在于临时目录。"""
    with TemporaryDirectory() as tmp:
        folder = Path(tmp)
        if model:
            driver.MODEL = model.resolve()
            models = [driver.model(level, folder) for level in (1, 3, 5)]
            driver.streams("compact", models, folder, 36)
            require(digest(folder/CASES[0]) == digest(WORK/CASES[0]), "C stream regeneration")
            print("PASS regenerated 108 v5.1 C streams", flush=True)
        else:
            shutil.copyfile(WORK/CASES[0], folder/CASES[0])
        (folder/"rs").mkdir()
        shutil.copyfile(WORK/CASES[1], folder/CASES[1])
        _, full = driver.simulate(folder, [CELLS, *RS, *RM, *TX, DRIVERS[0]], "tb_codec", True)
        _, extra = driver.simulate(folder/"rs", [CELLS, *RS, DRIVERS[1]], "tb_rs", True)
        return [normalized(full), normalized(extra)]


def validate(output):
    old = json.loads((OLD/"results.json").read_bytes())["versions"]["compact"]
    logs = [normalized((WORK/file).read_text()) for file in LOGS]
    require(output == logs, "trace differs from round 34")
    require(len(output[0]) == 109 and output[0][-1] == old["stream"] ==
            "PASS frames=108 words=31248 resets=18", "stream count")
    require(output[1] == [old["rs"]] == ["PASS frames=582 bytes=13968 aborts=31 tail=499/694/1379"],
            "RS count")
    for path in RS+RM+TX:
        if LUT in path.parents:
            require("LUT6 #(" in path.read_text() and digest(path) != old["sha256"][path.name],
                    "missing LUT overlay")
        else:
            require(digest(path) == old["sha256"][path.name], path.name)
    # 从输入时间表重算逐帧峰值、末个输入、RM、RS 和编码器的完成沿。
    lines = iter((WORK/CASES[0]).read_text().splitlines())
    require(next(lines) == "108", "frame count")
    peaks = [0, 0, 0]
    words = cuts = 0
    for frame, row in enumerate(output[0][:-1]):
        header = next(lines).split()
        m, n, k, length, cut, latency, tail = map(int, header[:7])
        size, count, copies = driver.LEVELS[frame % 3]
        require((m, n, k, length) == (frame%3, size, count, size*copies), ("mode", frame))
        require(len(header) == 10 and [len(bytes.fromhex(x)) for x in header[7:]] == [k, n, k],
                ("header", frame))
        times = []
        for _ in range(length):
            t, rx, tx = next(lines).split()
            require(len(bytes.fromhex(rx)) == len(bytes.fromhex(tx)) == 16, "word width")
            times.append(int(t))
        require(all(b > a for a,b in zip(times, times[1:])) and
                all(b-a >= 24 for a,b in zip(times, times[6:])), ("arrival", frame))
        peak, end, rm = driver.timing(times, copies, False)
        stats = old[f"HQC-{2*m+1}"]
        require(latency == k*(n-k+2) == stats["encoder"] and
                tail == driver.TAIL["compact"][m] == stats["rs_after_rm"]-1, "pipeline")
        require(row == f"FRAME {frame} {m} {peak} {end} {rm} {rm+tail+1} {latency}",
                ("timing", frame))
        peaks[m] = max(peaks[m], peak)
        words += length
        cuts += cut >= 0
    require(next(lines, None) is None and (words,cuts,peaks) == (31248,18,[36,6,6]), "frame totals")
    rs = (WORK/CASES[1]).read_text().splitlines()
    require(len(rs) == 582, "RS input count")
    levels = [0, 0, 0]
    for line in rs:
        level, received, decoded = line.split()
        m = ("1", "3", "5").index(level)
        require((len(bytes.fromhex(received)), len(bytes.fromhex(decoded))) ==
                driver.LEVELS[m][:2], "RS widths")
        levels[m] += 1
    require(levels == [194,194,194], "RS levels")
    sources = [Path(__file__).resolve(), OLD/"check.py", OLD/"results.json", *DRIVERS,
               CELLS, *RS, *RM, *TX]
    return dict(sources={str(p.relative_to(ROOT.parent)): digest(p) for p in sources},
                compact={name: digest(WORK/name) for name in CASES+LOGS}, log=output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--simulate", action="store_true", help="Icarus 重跑全部测试")
    parser.add_argument("--model", type=Path, help="另从 v5.1 C 模型重建流式向量并重跑")
    parser.add_argument("--record", action="store_true", help="首次运行并写入记录")
    args = parser.parse_args()
    if args.record or args.simulate or args.model:
        result = validate(run(args.model))
    else:
        result = validate(json.loads(RECEIPT.read_bytes())["log"])
    if args.record:
        with RECEIPT.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    require(result == json.loads(RECEIPT.read_bytes()), "LUT codec receipt")
    print("PASS LUT codec trace", *(log[-1] for log in result["log"]), sep="\n")
