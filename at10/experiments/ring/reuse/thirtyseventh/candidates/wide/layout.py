"""第 37 轮。穷举 wide 与 row 的页号、环尾、粗移借位、精移和有效位标签。"""
import argparse
from array import array
from pathlib import Path
import os
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
RTL = Path("rtl/shared/multiplier")
CASES = (
    # 行步长，取窗有效位数，三档的行数、写入字和末行位数
    ("wide", 736, 742, [(24, 144, 741), (49, 286, 523), (79, 457, 229)]),
    ("row", 896, 896, [(20, 146, 645), (41, 288, 11), (65, 458, 293)]),
)


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


def check_origins(n, width, words):
    # 每位标记为 16 位源坐标，未写区标记为 65535。预期标签独立按环长回绕。
    prefix = array("H", range(n)).tobytes()
    require(len(prefix) == 2 * n, "need 16-bit unsigned short")
    expected = prefix + prefix
    require(words == (n + width - 1 + 127) // 128, (n, words))
    labels = expected[:256 * words] + b"\xff\xff" * (65536 - words * 128)
    crosses = borrows = 0
    for s in range(n):
        page, phase = divmod(s, 1024)
        # 起始库之前的各库取下一页，其余取本页。每库 128 个 16 位标签。
        cut = (phase >> 7) * 256
        current = labels[2048 * page:2048 * (page + 1)]
        following = labels[2048 * (page + 1):2048 * (page + 2)]
        banks = following[:cut] + current[cut:]
        crosses += phase + width > 1024
        for fix in (0, 5, 6):
            borrow = (phase & 15) < fix
            borrows += borrow
            turn = ((phase >> 4) - borrow) & 63
            fine = ((phase & 15) - fix) & 15
            shifted = banks[32 * turn:] + banks[:32 * turn]
            lo = 2 * (fix + fine)
            require(shifted[lo:lo + 2 * width] == expected[2 * s:2 * (s + width)],
                    (n, width, s, fix, borrow))
    return crosses, borrows


def check_layout():
    for name, step, width, cases in CASES:
        total = 0
        for n, (rows, words, last) in zip((17669, 35851, 57637), cases, strict=True):
            require(step * (rows - 1) + last == n and 0 < last <= width, (name, n))
            crosses, borrows = check_origins(n, width, words)
            total += 3 * n
            print(name, n, "starts", n, "cross-page", crosses, "borrows", borrows)
        print("PASS", name, "windows", total, "bits", total * width, flush=True)


def run_simulation():
    # 两个候选共用页选择与粗移 RTL 才允许复用本项局部仿真。
    select = HERE / RTL / "hqc_six_select.sv"
    row = HERE.parent / "row" / RTL
    for name in ("hqc_six_select.sv", "hqc_six_fetch.sv"):
        first = (HERE / RTL / name).read_text()
        second = (row / name).read_text()
        marker = "module hqc_six_coarse(" if name == "hqc_six_select.sv" else "module hqc_six_fetch("
        require(first[first.index(marker):] == second[second.index(marker):], name)
    lib = Path(os.environ["VIVADO_HOME"]) / "data/verilog/src"
    with tempfile.TemporaryDirectory(prefix="wide-turn-") as tmp:
        subprocess.run(["vcs", "-full64", "-timescale=1ns/1ps", "-sverilog", select,
                        HERE / "tb_turn.sv", lib / "glbl.v", lib / "unisims/LUT6_2.v",
                        "-top", "tb_turn", "-top", "glbl", "-o", "simv"],
                       check=True, cwd=tmp)
        out = subprocess.run(["./simv"], check=True, cwd=tmp,
                             stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        print(out.stdout, end="")
        require("PASS 128 control states x 64 lanes" in out.stdout.splitlines(), "coarse rotation")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--simulate", action="store_true", help="用 VCS 核对两版共用的粗移 RTL")
    opts = parser.parse_args()
    check_layout()
    if opts.simulate:
        run_simulation()
