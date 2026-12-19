"""将两种环乘的解密输出节奏送入未修改的 R36 RM，核对 FIFO 占用。"""
import argparse
import json
from pathlib import Path
from run import ARCHIVE, BUILD, HERE, execute, require, sha, sources


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path, default=ARCHIVE)
    parser.add_argument("--out", type=Path, default=BUILD / "fifo")
    parser.add_argument("--check", action="store_true", help="复核已有的队列日志")
    args = parser.parse_args()
    work = args.out.resolve()
    rtl = work / "hqc_tri_rm.sv"
    src = sources(args.archive, "ahead")["rtl/decaps/decoding/rm/hqc_tri_rm.sv"]
    bench = HERE / "tb_rm_fifo.sv"
    if not args.check:
        work.mkdir(parents=True)
        rtl.write_bytes(src)
        execute(["vcs", "-full64", "-timescale=1ns/1ps", "-sverilog", rtl, bench,
                 "-top", "tb_rm_fifo", "-o", "simv"], work, "compile.log")
        execute(["./simv"], work, "run.log")
    require(rtl.read_bytes() == src, rtl)
    text = (work / "run.log").read_text()
    rows = [list(map(int, s.split()[1:])) for s in text.splitlines() if s.startswith("FIFO ")]
    require("RM FIFO PASS" in text and len(rows) == 6, work)
    result = dict(rows=rows, inputs={p.name: sha(p.read_bytes()) for p in [rtl, bench, work / "run.log"]})
    receipt = work / "result.json"
    if not args.check:
        receipt.write_text(json.dumps(result, indent=2) + "\n")
    require(json.loads(receipt.read_text()) == result, "FIFO evidence")
    print(rows)


if __name__ == "__main__":
    main()
