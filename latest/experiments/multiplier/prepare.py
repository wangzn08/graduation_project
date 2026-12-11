"""Prepare pinned four-lane sources and independent HQC-1 ring-product fixtures."""
from pathlib import Path
import re
import struct
import subprocess

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build/arch_trials"
REV = "b77e05aa71e1d23de656e89efdf4f28c546b72ae"
N = 17669
MASK = (1 << N) - 1


def prepare_four():
    paths = ["src/rtl/core/hqc_sparse_mul_b128_l4_screen.sv",
             "src/rtl/mem/hqc_mul_idx_store8.sv", "sim/tb_sparse_mul_b128_four.sv"]
    for path in paths:
        name = "project_v1/" + path
        data = subprocess.check_output(["git", "show", REV + ":" + name], cwd=ROOT)
        out = BUILD / name
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_bytes(data)
    bench = (BUILD / name).read_text()
    bench = re.sub(r"\b75\b", "76", re.sub(r"\b66\b", "67", bench))
    bench = bench.replace(".WINDOW_MODE(WINDOW_MODE), .BRAM_ACCUM(BRAM_ACCUM)",
                          ".MAX_W(76), .RESIDENT_PRODUCT(1), .WINDOW_MODE(WINDOW_MODE), .BRAM_ACCUM(BRAM_ACCUM)")
    (BUILD / "tb_four.sv").write_text(bench)


def words(value):
    return " ".join(f"{(value >> (128*i)) & ((1<<128)-1):032x}" for i in range(139))


def fixtures():
    with (BUILD / "phase_products.txt").open("w") as out:
        for case in range(100):
            prefix = ROOT / f"tb/vectors_v51/case_{case:03}_ek.mem"
            operand = int.from_bytes(bytes.fromhex(prefix.read_text())[32:], "little")
            assert 0 <= operand <= MASK
            for field in ("r1", "r2", "e"):
                data = prefix.with_name(f"case_{case:03}_{field}.mem")
                indices = [v for v, in struct.iter_unpack("<H", bytes.fromhex(data.read_text()))]
                assert len(indices) == 76 and all(v < N for v in indices)
                sets = [indices]
                if field == "r1":
                    sets.append(indices[:67])  # derived, not a secret sampled from the KAT
                for subset in sets:
                    write_product(out, operand, subset)


def write_product(out, operand, indices):
    product = 0
    for index in indices:
        product ^= ((operand << index) & MASK) ^ (operand >> (N-index))
    print(len(indices), words(operand), *(f"{v:x}" for v in indices),
          words(product), file=out)



def four_adapter():
    """Map four logical banks to the eight physical banks and expose streamed retirement."""
    historical = BUILD / "project_v1/src/rtl/core/hqc_sparse_mul_b128_l4_screen.sv"
    text = historical.read_text()
    engine = "module hqc_sparse_mul_b128_l4_engine" + text.split("module hqc_sparse_mul_b128_l4_engine",1)[1]
    engine = engine.replace("input  logic product_re, product_we,",
        "output wire preview, output wire [7:0] preview_addr, input wire stream_result,\n    input  logic product_re, product_we,")
    engine = engine.replace("assign product_rvalid = RESIDENT_PRODUCT && product_valid_q;",
        "assign preview = state == ST_RUN && group_q+1'b1==group_count_q && window_cycle_q>=RETIRE_DELAY-3 && window_cycle_q<WORDS+RETIRE_DELAY-3;\n        assign preview_addr=window_cycle_q-(RETIRE_DELAY-3);\n        assign product_rvalid = RESIDENT_PRODUCT && (product_valid_q || (stream_result && window_output_valid));")
    engine = engine.replace("RESIDENT_PRODUCT ? result_raw_q : '0;",
        "RESIDENT_PRODUCT ? ((stream_result && window_output_valid) ? window_output_data : result_raw_q) : '0;")
    core_file = BUILD / "four_engine.sv"
    core_file.write_bytes(engine.encode())
    header = (ROOT / "rtl/shared/multiplier/hqc_sparse_mul_b128_l8.v").read_text("utf-8")
    header = header[:header.index("localparam [B - 1:0] LAST_MASK")].replace("output reg ", "output wire ")
    adapter = header + (Path(__file__).with_name("four_interface.svh")).read_text("utf-8-sig")
    top = BUILD / "four_top.sv"
    top.write_bytes(adapter.encode())
    return [core_file,top]


if __name__ == "__main__":
    BUILD.mkdir(parents=True, exist_ok=True)
    prepare_four()
    four_adapter()
    fixtures()
