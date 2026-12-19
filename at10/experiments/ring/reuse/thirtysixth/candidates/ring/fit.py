"""第 36 轮。Yosys xc7 独立估算，固定六桶调度和移位网络黑盒。"""
from collections import Counter
from pathlib import Path
import json
import tempfile

from check import RETAIN, ORIGINAL, PRODUCT, FETCH, PLAN, SELECT, run, YOSYS


def estimate(product, fetch):
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        (folder / "mul.sv").write_text(product.read_text()+fetch.read_text())
        (folder / "shared.sv").write_text(PLAN.read_text()+SELECT.read_text())
        run(folder, YOSYS, "-p", "read_verilog -lib -sv shared.sv; read_verilog -sv mul.sv; "
            "synth_xilinx -family xc7 -top hqc_six_product -noclkbuf -noiopad -nodsp -nobram; "
            "tee -o cells.json stat -json")
        modules = json.loads((folder / "cells.json").read_text())["modules"]
        result = {}
        for name, data in modules.items():
            cells = Counter(data["num_cells_by_type"])
            lut = sum(cells[f"LUT{i}"] for i in range(1,7))+cells["LUT6_2"]
            ff = sum(v for k,v in cells.items() if k.startswith("FD"))
            result[name] = {"lut": lut, "ff": ff, "cells": dict(cells)}
        return result


def both():
    return {
        "retain": estimate(RETAIN, ORIGINAL),
        "ring": estimate(PRODUCT, FETCH),
    }


if __name__ == "__main__":
    print(json.dumps(both(),indent=2))
