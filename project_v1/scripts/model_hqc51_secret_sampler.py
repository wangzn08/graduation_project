"""Independent integer model, exact bias bounds and A/B ModelSim vectors."""

import argparse
from collections import Counter
from fractions import Fraction
from hashlib import shake_256
from itertools import product
from math import comb, log2, prod
from pathlib import Path

N, W = 17669, 67
CASES = 132


def repair(candidates):
    used = set()
    result = list(candidates)
    for i in reversed(range(len(result))):
        if result[i] in used:
            result[i] = i
        assert result[i] not in used
        used.add(result[i])
    return result


def mixed_digits(rank, bases):
    digits = []
    for base in reversed(bases):
        rank, digit = divmod(rank, base)
        digits.append(digit)
    assert rank == 0
    return list(reversed(digits))


def sample(data, grouped):
    choices = []
    if grouped:
        for offset in range(0, W, 8):
            bases = [N-i for i in range(offset, min(offset+8, W))]
            block = data[4*offset:4*offset+32]
            assert len(block) == 32
            rank = (int.from_bytes(block, "little") * prod(bases)) >> 256
            choices.extend(mixed_digits(rank, bases))
    else:
        choices = [(int.from_bytes(data[4*i:4*i+4], "little") * (N-i)) >> 32 for i in range(W)]
    return repair([i+d for i, d in enumerate(choices)])


def bias(block_bits, bases):
    m = 1 << block_bits
    distance = Fraction()
    ratio = Fraction(1)
    for d in bases:
        r = m % d
        distance += Fraction(r * (d-r), m*d)
        ratio *= Fraction(((m+d-1)//d)*d, m)
    return distance, ratio


def check_small():
    for n in range(2, 8):
        for w in range(1, n+1):
            bases = [n-i for i in range(w)]
            histogram = Counter(tuple(sorted(repair(c))) for c in
                                product(*(range(i, n) for i in range(w))))
            assert len(histogram) == comb(n, w)
            assert set(histogram.values()) == {prod(range(1, w+1))}
            d = prod(bases)
            for r in range(64):
                tail = r
                digits = []
                for base in bases:
                    hi, tail = divmod(tail*base, 64)
                    digits.append(hi)
                assert digits == mixed_digits(r*d//64, bases)


def vectors(out):
    data = [bytes(288), bytes([255])*288, bytes(range(256))+bytes(range(32)),
            bytes(32)+bytes([255])*256]
    data.extend(shake_256(b"HQC-1 experiment inputs" + i.to_bytes(4, "little")).digest(288)
                for i in range(CASES-len(data)))
    for grouped in (False, True):
        words = 72 if grouped else 67
        tag = "b" if grouped else "a"
        with (out / f"{tag}_rng.mem").open("w", encoding="ascii") as rng, \
             (out / f"{tag}_indices.mem").open("w", encoding="ascii") as expected:
            for stream in data:
                for i in range(words):
                    print(f"{int.from_bytes(stream[4*i:4*i+4], 'little'):08x}", file=rng)
                for index in sample(stream, grouped):
                    print(f"{index:04x}", file=expected)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--vectors", type=Path)
    args = parser.parse_args()
    check_small()
    bases = [N-i for i in range(W)]
    for tag, bits, ranges in (("A", 32, bases),
                              ("B", 256, [prod(bases[i:i+8]) for i in range(0, W, 8)])):
        distance, ratio = bias(bits, ranges)
        print(f"{tag} TV_SINGLE_LOG2_UPPER={log2(distance):.6f} "
              f"TV_PAIR_LOG2_UPPER={log2(2*distance):.6f} "
              f"PAIR_RATIO_EXCESS_LOG2_UPPER={log2(ratio**2-1):.6f}")
    if args.vectors:
        vectors(args.vectors)
    print("SAMPLER MODEL PASS")
