"""第 35 轮采样整数核验。在本轮根目录执行 python3 -B sampler/arithmetic.py。

对照 dual/hqc_tri_support.sv 的 31–78 行、burst/hqc_tri_support.sv 的 73–120 行。
以源码摘要锁定审查版本。24 位的每个区间中，修正前余数与输入之差为 n 的整倍数。
区间内余数逐点加一，按 n 的倍数分段，检查两端即可覆盖所有整数，含阈值拒绝区。
32 位乘法按半字分解，用分配律和非负量的端点给出全域界，另直接测试跨桶进位。

这里只检查稳定无符号整数和同一个候选的低、高半字配对。未解析或仿真 RTL，
无法证明流水有效位、FIFO、停顿、乱序、查重、重启或物理时序。另见采样器回归。
"""
from hashlib import sha256
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "candidates"
DIGESTS = {
    "dual": "22948eb568460c5a15d6f8e2ef6e70c997b9c6b07bc9b9af6c2f9a694337c449",
    "burst": "4c26a094307559d1fd8ac96af7fde02353b5560c1ad7edde7a5427cafd48a906",
}
# 档位、n、加密重量、dual 倒数、两版拒绝阈值。
PARAMS = ((1, 17669, 76, 60769, 16767881),
          (3, 35851, 114, 29950, 16742417),
          (5, 57637, 150, 18629, 16772367))
B = 1 << 16
KEY_LIMIT = 1 << 24
ENC_LIMIT = B*B


def require(ok, message):
    if not ok:
        raise ValueError(message)


def byte_product(byte, factor):
    return (byte & 15)*factor + (((byte >> 4)*factor) << 4)


def limb_product(word, factor):
    return byte_product(word & 255, factor) + (byte_product(word >> 8, factor) << 8)


def prove_limb(factor):
    """每个 16×16 单元先合并两个 4×16 部分积，再合并两个字节积。"""
    require(0 < factor < B and 15*factor < 1 << 20, "20-bit partial")
    for byte in range(256):
        term = byte_product(byte, factor)
        require(term == byte*factor and term < 1 << 24, "24-bit byte product")
    # 高低字节任意独立，合并式等于 (256*h+l)*factor，最大值在 h=l=255。
    require(limb_product(B-1, factor) == (B-1)*factor < ENC_LIMIT, "32-bit half product")


def check_block(x, size, raw, n, threshold, counts):
    """在 [x,x+size) 中，修正前余数从 raw 到 raw+size-1，逐修正次数核查。"""
    last = raw+size-1
    require(0 <= raw <= last < len(counts)*n and (x-raw) % n == 0, "residue bound")
    covered = 0
    for steps in range(raw//n, last//n+1):
        lo = max(raw, steps*n)
        hi = min(last, (steps+1)*n-1)
        # 同一段两侧都是斜率 1 的整数函数。下段从下一次回绕处开始。
        for r in (lo, hi):
            y = r-n if r >= n else r
            if len(counts) == 3:
                require(y < 1 << 17, "burst corrected")
                y = y-n if y >= n else y
            require(y == (x+r-raw) % n and 0 <= y < n < B, "key modulo")
        covered += hi-lo+1
        # 计数只含通过阈值的候选，区间核验仍覆盖被拒绝的输入。
        counts[steps] += max(0, min(hi+1, threshold-x+raw)-lo)
    require(covered == size, "incomplete residue block")
    return last


def key_dual(n, mu, threshold):
    # 固定 x[23:8] 后 q 不变。17 位低段相减在模 2^17 下等价于完整相减。
    require(mu == (1 << 30)//n, "reciprocal")
    counts, peak = [0, 0], 0
    mask = (1 << 17)-1
    for high in range(B):
        x = high << 8
        q = limb_product(high, mu) >> 22
        require(q < 1 << 10, "10-bit quotient")
        qn = limb_product(q, n)
        raw = x-qn
        require(0 <= raw and raw+255 < 2*n <= mask+1, "dual quotient error")
        for edge in (x, x+255):
            require((((edge & mask)-(qn & mask)) & mask) == edge-qn, "17-bit residue")
        peak = max(peak, check_block(x, 256, raw, n, threshold, counts))
    require(sum(counts) == threshold, "dual accepted count")
    return peak, counts


def key_burst(n, threshold):
    # 高 10 位拆为两个 5 位索引，低 14 位任取。两表分别是乘 2^14、2^19 的余数。
    counts, peak = [0, 0, 0], 0
    for high in range(1 << 10):
        b = ((high & 31) << 14) % n
        c = ((high >> 5) << 19) % n
        pair = b+c
        require(pair < 1 << 17 and pair+(1 << 14)-1 < 1 << 18, "burst sum width")
        peak = max(peak, check_block(high << 14, 1 << 14, pair, n, threshold, counts))
    require(sum(counts) == threshold, "burst accepted count")
    return peak, counts


def check_span(n, index):
    """对所有高低半字证明高积截断，再直接比较双路和分时两种求值次序。"""
    f = n-index
    prove_limb(f)
    # x=B*h+l，l*f=B*c+r，其中 0<=r<B。故 x*f=B*(h*f+c)+r。
    # 再将 h*f+c 写成 B*t+s，0<=B*s+r<B²，故 t 就是完整积高 16 位。
    # 所有量非负且随 h、l 单调不减，最大值取 h=l=B-1。
    endpoint = limb_product(B-1, f)
    carry_max = endpoint >> 16
    scaled_max = endpoint+carry_max
    require(carry_max == f-1 < B, "16-bit carry")
    require(scaled_max == B*f-1 < ENC_LIMIT, "scaled overflow")
    require(0 <= index <= (scaled_max >> 16)+index == n-1 < B, "candidate range")

    # 额外取首个、中间和末个输出跳变的相邻输入，显式观察低半字引起的进位。
    points = {0, 1, B-1, B, ENC_LIMIT-2, ENC_LIMIT-1}
    for k in (1, f//2, f-1):
        first = (k*ENC_LIMIT+f-1)//f
        points.update((first-1, first, first+1))
    changed = False
    for x in sorted(points):
        h, l = divmod(x, B)
        hi, lo = limb_product(h, f), limb_product(l, f)
        dual = (hi+(lo >> 16)) >> 16
        # burst 先送低半字。前一个候选留下的进位只影响被丢弃的低半字拍。
        carry = B-1
        for word in (l, h):
            product = limb_product(word, f)
            scaled = (product+carry) & (ENC_LIMIT-1)
            carry = product >> 16
        burst = scaled >> 16
        require(dual == burst == (x*f) >> 32, "high product")
        changed |= dual != hi >> 16
    require(changed, "missing carry-sensitive sample")
    return len(points)


def main():
    for variant, digest in DIGESTS.items():
        rtl = SOURCE/variant/"hqc_tri_support.sv"
        require(sha256(rtl.read_bytes()).hexdigest() == digest, f"review changed RTL {variant}")
    spans = points = 0
    for level, n, weight, mu, threshold in PARAMS:
        require(threshold == KEY_LIMIT//n*n, "rejection threshold")
        prove_limb(n)
        prove_limb(mu)
        dmax, dc = key_dual(n, mu, threshold)
        bmax, bc = key_burst(n, threshold)
        points += sum(check_span(n, i) for i in range(weight))
        spans += weight
        print(f"HQC-{level} accepted={threshold} rejected={KEY_LIMIT-threshold} "
              f"dual_peak={dmax} corrections_0_1={dc} burst_peak={bmax} corrections_0_1_2={bc}")
    print(f"PASS integer bounds key_domain_per_variant={len(PARAMS)*KEY_LIMIT} "
          f"spans={spans} enc_domain_per_variant={spans*ENC_LIMIT} explicit_enc_checks={points}")


if __name__ == "__main__":
    main()
