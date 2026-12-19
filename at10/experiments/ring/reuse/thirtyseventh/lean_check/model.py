"""R37 lean。单读路径仅在仿真副本向量化，保留原 768 位选窗及每级控制时刻。"""
from pathlib import Path
import argparse
import sys

HERE = Path(__file__).resolve().parent
R37 = HERE.parent
R36 = R37.parent / "thirtysixth"
VERIFY = R37.parent / "thirtyfourth/verification"
BUILD = R37.parents[3] / "build/reuse/thirtyseventh"
sys.path[:0] = [str(VERIFY), str(VERIFY/"accel")]
from common import digest, dump, identity, require
from vector import carry, packed_hash, shift


def select(source):
    # 原版与第36轮的 48 组旋转实现相同，复用其原始变换。单读始终使能 A。
    other = (R36 / "rtl/shared/multiplier/hqc_six_select.sv").read_text()
    marker = "module hqc_six_coarse("
    require(source[source.index(marker):] == other[other.index(marker):], "different coarse rotation")
    require("merged<=shifted[756:0]" in source and "[741:0] aligned" in source, "single lane")
    reduced = shift(other)
    begin = source.index("    for(genvar i=0;i<754;i=i+1)begin: first")
    return source[:begin] + """    always @(posedge clk)partial<=merged >> fine[10][1:0];
    assign aligned=partial >> {fine[11][3:2],2'b00};
endmodule

""" + reduced[reduced.index(marker):]


def generate(source, dest):
    transforms = {"hqc_keccak_round.v": packed_hash, "hqc_six_product.sv": carry,
                  "hqc_six_select.sv": select}
    inputs = identity(source)
    changed = []
    dest.mkdir(parents=True)
    for name, sha in inputs["rtl"].items():
        base = (R37 / "candidates/lean" / name if name.startswith("rtl/shared/multiplier/")
                else R36 / name)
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
    cli.add_argument("--source", type=Path, default=BUILD / "kem/lean")
    cli.add_argument("--out", type=Path, default=BUILD / "lean_check")
    args = cli.parse_args()
    receipt = generate(args.source, args.out / "generated")
    (args.out / "inputs.json").write_text(dump(receipt))
    print(receipt["official_rtl"]["rtl_sha256"], receipt["accelerated"]["rtl_sha256"])
