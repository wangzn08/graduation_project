"""用整数运算独立生成六组采样边界输入，逐位置校验同一份 RTL。"""
from hashlib import shake_256, sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import json
import subprocess

HERE = Path(__file__).resolve().parent
RTL = HERE / "rtl/shared/sampler/hqc_tri_support.sv"
TB = HERE / "tb/tb_hqc51_sampler.sv"
SPECS = {1: (17669, 67, 76), 3: (35851, 101, 114), 5: (57637, 132, 150)}


def sample(level, enc):
    n, w, wr = SPECS[level]
    weight = wr if enc else w
    threshold = (1 << 24) // n * n
    rng = iter(shake_256(f"sampler/{level}".encode()).digest(4096))
    rejects = retries = patches = 0
    stream, support = bytearray(), []
    for group in range(2 + enc):
        positions = []
        if enc:
            # r2 的所有候选均为 n-1，e 逐项选 i，r1 混合高低位及随机值。
            draws = [[0xffffffff] * weight, [0] * weight, [0x80000000, 0x7fffffff, 0, 0xffffffff]][group]
            draws.extend(int.from_bytes(bytes(next(rng) for _ in range(4)), "little")
                         for _ in range(weight-len(draws)))
            for i, value in enumerate(draws):
                stream.extend(value.to_bytes(4, "little"))
                positions.append(i + (n-i)*value // 2**32)
            for i in reversed(range(weight)):
                if positions[i] in positions[i+1:]:
                    patches += 1
                    positions[i] = i
        else:
            draws = [threshold, threshold+1, 0xffffff, threshold-1, n-1, n, 0, 2*n, threshold-2]
            if group:
                draws.reverse()
            while len(positions) < weight:
                value = draws.pop(0) if draws else int.from_bytes(bytes(next(rng) for _ in range(3)), "little")
                stream.extend(value.to_bytes(3, "little"))
                if value >= threshold:
                    rejects += 1
                elif value % n in positions:
                    retries += 1
                else:
                    positions.append(value % n)
        if len(set(positions)) != weight or not all(0 <= x < n for x in positions):
            raise ValueError("invalid expected support")
        support.extend(positions)
    words = [stream[i:i+8][::-1].hex().zfill(16) for i in range(0, len(stream), 8)]
    data = [f"{level//2} {enc} {weight} {len(words)} {n//128}", *words, *map(str, support)]
    expected = [level//2, enc, len(words), len(support), rejects, retries, patches]
    return data, expected


def check():
    lines, expected = [], []
    for enc in (0, 1):
        for level in SPECS:
            data, counts = sample(level, enc)
            lines.extend(data)
            expected.append(counts)
    vectors = ("\n".join(lines)+"\n").encode()
    with TemporaryDirectory() as folder:
        (Path(folder) / "samples.txt").write_bytes(vectors)
        subprocess.run(["iverilog", "-g2012", "-s", "tb_hqc51_sampler", "-o", "sim", RTL, TB],
                       cwd=folder, check=True)
        output = subprocess.check_output(["vvp", "sim"], cwd=folder, text=True)
    rows = [[int(v) for v in s.split()[1:]] for s in output.splitlines() if s.startswith("SAMPLE ")]
    if [r[:-1] for r in rows] != expected or any(r[-1] <= 0 for r in rows):
        raise ValueError(output)
    fields = "mode encryption words saves rejects duplicates patches stalls".split()
    return dict(vectors_sha256=sha256(vectors).hexdigest(),
                cases=[dict(zip(fields, r, strict=True)) for r in rows])


if __name__ == "__main__":
    print(json.dumps(check(), indent=2))
