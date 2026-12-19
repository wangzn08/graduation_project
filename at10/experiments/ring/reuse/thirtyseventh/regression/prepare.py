"""R37 row 仅在独立仿真副本中，以向量运算替换组合原语，保留全部流水边界。"""
from pathlib import Path
import argparse
import sys

HERE = Path(__file__).resolve().parent
R37 = HERE.parent
VERIFY = R37.parent / "thirtyfourth/verification"
BUILD = R37.parents[3] / "build/reuse/thirtyseventh"
sys.path[:0] = [str(VERIFY), str(VERIFY/"accel")]
from common import LIST, digest, dump, identity, require
from vector import carry, packed_hash


def shift(source):
    require("WINDOW=911, LAST=9;" in source and "[895:0] aligned" in source, "need row")
    begin = source.index("    reg [WINDOW-1:0] merged;")
    end = source.index("    // synthesis translate_off", begin)
    first = source[:begin] + """
    reg [910:0] merged;
    reg [907:0] partial;
    always @(posedge clk) begin
        merged <= (fix[LAST][0] ? (shifted[0] >> 6) : shifted[0]) ^
                  (fix[LAST][1] ? (shifted[1] >> 5) : shifted[1]);
        partial <= merged >> fine[10][1:0];
    end
    assign aligned = partial >> {fine[11][3:2],2'b00};
""" + source[end:]
    begin = first.index("    function automatic [3:0] two_of_four")
    return first[:begin] + """
    reg [5:0] amount;
    reg active;
    reg [1023:0] capture, stage, final_q;
    always @(posedge clk) begin
        amount <= turn;
        active <= enable;
        capture <= active ? ({banks,banks} >> {amount,4'b0}) : 0;
        stage <= capture;
        final_q <= stage;
    end
    assign shifted = final_q;
endmodule
"""


def generate(source, dest):
    transforms = {"hqc_keccak_round.v": packed_hash, "hqc_six_product.sv": carry,
                  "hqc_six_select.sv": shift}
    inputs = identity(source)
    changed = []
    dest.mkdir(parents=True)
    for name, sha in inputs["rtl"].items():
        base = R37 / "candidates/row" / name if name.startswith("rtl/shared/multiplier/") else R37.parent / "thirtysixth" / name
        require(digest(base) == sha, ("unexpected design", name))
        content = (source / name).read_text()
        key = Path(name).name
        if key in transforms:
            content = transforms[key](content)
            changed.append(key)
        dst = dest / name
        dst.parent.mkdir(exist_ok=True, parents=True)
        dst.write_text(content)
    require(sorted(changed) == sorted(transforms), changed)
    require(inputs == identity(source), "source changed")
    return dict(official_rtl=inputs, accelerated=identity(dest), transforms=changed,
                script=digest(Path(__file__)), vector=digest(VERIFY / "accel/vector.py"))


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--source", type=Path, default=BUILD / "kem/row")
    cli.add_argument("--out", type=Path, default=BUILD / "regression")
    args = cli.parse_args()
    receipt = generate(args.source, args.out / "generated")
    (args.out / "inputs.json").write_text(dump(receipt))
    print(receipt["official_rtl"]["rtl_sha256"], receipt["accelerated"]["rtl_sha256"])
