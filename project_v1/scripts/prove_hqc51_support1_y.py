"""Bounded exact query for the Y prefix over arbitrary derived HQC-1 seeds."""

import argparse
from hashlib import shake_256

import z3

from check_hqc51_support1_prefix import Y_BUDGET, completion


RC = (
    0x1, 0x8082, 0x800000000000808A, 0x8000000080008000,
    0x808B, 0x80000001, 0x8000000080008081, 0x8000000000008009,
    0x8A, 0x88, 0x80008009, 0x8000000A,
    0x8000808B, 0x800000000000008B, 0x8000000000008089, 0x8000000000008003,
    0x8000000000008002, 0x8000000000000080, 0x800A, 0x800000008000000A,
    0x8000000080008081, 0x8000000000008080, 0x80000001, 0x8000000080008008,
)
ROT = (0, 1, 62, 28, 27, 36, 44, 6, 55, 20, 3, 10, 43, 25, 39, 41, 45, 15, 21, 8, 18, 2, 61, 56, 14)


def shake_prefix(seed, length, reduce):
    a = list(seed) + [z3.BitVecVal(x, 64) for x in
                      [0x1f] + [0]*11 + [1 << 63] + [0]*8]
    out = []
    while len(out) < length:
        for rc in RC:
            c = [a[x] ^ a[x+5] ^ a[x+10] ^ a[x+15] ^ a[x+20] for x in range(5)]
            d = [c[(x-1)%5] ^ z3.RotateLeft(c[(x+1)%5], 1) for x in range(5)]
            b = [None] * 25
            for y in range(5):
                for x in range(5):
                    i = x + 5*y
                    b[y + 5*((2*x+3*y)%5)] = z3.RotateLeft(a[i] ^ d[x], ROT[i])
            a = [b[x+5*y] ^ (~b[(x+1)%5+5*y] & b[(x+2)%5+5*y])
                 for y in range(5) for x in range(5)]
            a[0] ^= rc
            a = [reduce(val) for val in a]
        out.extend(z3.Extract(8*i+7, 8*i, lane) for lane in a[:17] for i in range(8))
    return out[:length]


def y_misses(prefix):
    raw = [z3.Concat(prefix[i+2], prefix[i+1], prefix[i]) for i in range(0, len(prefix), 3)]
    valid = [z3.ULT(word, 16767881) for word in raw]
    pos = [z3.URem(word, 17669) for word in raw]
    first = [z3.And(valid[i], *[z3.Or(z3.Not(valid[j]), pos[i] != pos[j]) for j in range(i)])
             for i in range(len(raw))]
    return z3.PbLe([(found, 1) for found in first], 66)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--timeout-ms", type=int, default=2000)
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    length = Y_BUDGET * 3
    if args.self_test:
        for weight in (66, 67):
            words = list(range(weight)) + [0xffffff] * (Y_BUDGET - weight)
            raw = b"".join(word.to_bytes(3, "little") for word in words)
            assert z3.is_true(z3.simplify(y_misses([z3.BitVecVal(byte, 8) for byte in raw]))) == (weight == 66)
        for seed in (bytes(32), bytes(range(32)), bytes([255])*32):
            lanes = [z3.BitVecVal(int.from_bytes(seed[i:i+8], "little"), 64) for i in range(0, 32, 8)]
            prefix = shake_prefix(lanes, length, z3.simplify)
            concrete = bytes(z3.simplify(byte).as_long() for byte in prefix)
            assert concrete == shake_256(seed).digest(length)
            assert z3.is_true(z3.simplify(y_misses(prefix))) == (completion(concrete, 0, Y_BUDGET) is None)
        print("EXACT_Y_SELF_TEST_PASS")
        return
    seed = [z3.BitVec(f"seed_{i}", 64) for i in range(4)]
    solver = z3.Solver()
    solver.set(timeout=args.timeout_ms)
    def bind(val):
        lane = z3.FreshConst(z3.BitVecSort(64), "lane")
        solver.add(lane == val)
        return lane

    solver.add(y_misses(shake_prefix(seed, length, bind)))
    print(f"EXACT_Y_QUERY_READY bytes={length}", flush=True)
    result = solver.check()
    print(f"DERIVED_SEED_Y_QUERY={result}")
    if result == z3.unknown:
        print(solver.reason_unknown())
    if result == z3.sat:
        model = solver.model()
        value = b"".join(model.eval(lane, model_completion=True).as_long().to_bytes(8, "little") for lane in seed)
        assert completion(shake_256(value).digest(length), 0, Y_BUDGET) is None
        print(f"DERIVED_SEED_ONLY={value.hex()}")


if __name__ == "__main__":
    main()
