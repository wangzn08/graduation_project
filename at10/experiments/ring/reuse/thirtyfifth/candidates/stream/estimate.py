"""单独统计零 DSP 采样器的 XC7 映射。资源回执按 Yosys 0.48 生成。"""
from hashlib import sha256
from pathlib import Path
import argparse
import json
import re
import subprocess

HERE = Path(__file__).resolve().parent
STAT = HERE / "area.json"
COMMAND = ("read_verilog -sv hqc_tri_support.sv; synth_xilinx -family xc7 "
           "-top hqc_tri_support -nodsp -noiopad -noclkbuf; check; stat")


def parse(log):
    report = log.rsplit("=== hqc_tri_support ===", 1)[1]
    cells = {cell: int(n) for cell, n in re.findall(r"^ +([A-Z0-9_]+) +(\d+)$", report, re.M)}
    if sum(cells.values()) != int(re.search(r"Number of cells:\s+(\d+)", report)[1]):
        raise ValueError("incomplete cell list")
    if any(key.startswith("DSP") for key in cells):
        raise ValueError("DSP inferred")
    if "Found and reported 0 problems." not in log:
        raise ValueError("failed Yosys check")
    logic = sum(cells.get(f"LUT{k}", 0) for k in range(1, 7))
    memory = 4*(cells["RAM32M"]+cells["RAM64M"])+cells["SRL16E"]
    return dict(tool=re.search(r"Yosys [0-9.]+ \(git sha1 [a-f0-9]+", report)[0]+")",
                command=COMMAND, rtl=sha256((HERE/"hqc_tri_support.sv").read_bytes()).hexdigest(),
                logic=logic, memory=memory, lut_estimate=logic+memory, cells=cells)


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--yosys", default="yowasp-yosys", help="Yosys 命令名或绝对路径")
    cli.add_argument("--record", action="store_true", help="首次生成回执")
    args = cli.parse_args()
    output = subprocess.check_output([args.yosys, "-Q", "-p", COMMAND], text=True, cwd=HERE)
    result = parse(output)
    print(json.dumps(result, indent=2))
    if args.record:
        with STAT.open("x") as out:
            out.write(json.dumps(result, indent=2)+"\n")
    if result != json.loads(STAT.read_bytes()):
        raise ValueError("mapping changed from reference")
