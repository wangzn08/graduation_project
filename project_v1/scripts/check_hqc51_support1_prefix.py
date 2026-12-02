"""Replay a concrete HQC-1 Support1 prefix; not an all-seed proof."""

import argparse
from hashlib import sha3_512, shake_256

Y_BUDGET, X_BUDGET = 202, 552
PREFIX_BYTES = 3 * (Y_BUDGET + X_BUDGET)


def derive_seed_dk(master_seed):
    seed_pke = shake_256(master_seed + b"\x10").digest(32)
    return sha3_512(seed_pke + b"\x02").digest()[:32]


def completion(prefix, start, budget):
    seen = set()
    for i in range(start, start + budget):
        candidate = int.from_bytes(prefix[3*i:3*i+3], "little")
        if candidate < 16767881:
            seen.add(candidate % 17669)
            if len(seen) == 67:
                return i + 1
    return None


def check_prefix(prefix):
    if len(prefix) != PREFIX_BYTES:
        raise ValueError(f"Expected the full {PREFIX_BYTES}-byte prefix")
    y = completion(prefix, 0, Y_BUDGET)
    end = None if y is None else completion(prefix, y, X_BUDGET)
    return y, None if end is None else end - y


def self_test():
    def pack(words):
        return b"".join(word.to_bytes(3, "little") for word in words)

    reject = 16767881
    unique = list(range(67))
    y_at_limit = [reject] * (Y_BUDGET - len(unique)) + unique
    # x must reset the seen set while preserving the exact stream offset.
    x_at_limit = [0] * (X_BUDGET - len(unique)) + unique
    assert check_prefix(pack(y_at_limit + x_at_limit)) == (Y_BUDGET, X_BUDGET)
    assert check_prefix(pack([reject] * (Y_BUDGET + X_BUDGET))) == (None, None)
    assert check_prefix(pack(y_at_limit + [0] * X_BUDGET)) == (Y_BUDGET, None)
    assert check_prefix(pack(unique + unique + [reject] * (Y_BUDGET + X_BUDGET - 134))) == (67, 67)
    # The last accepted raw value reduces to 17668; the threshold itself rejects.
    assert completion(pack([reject] + unique[:66] + [reject - 1]), 0, 67) is None
    assert completion(pack([reject] + unique[:66] + [reject - 1]), 0, 68) == 68


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("seed", nargs="*", help="32-byte hexadecimal KEM master seeds")
    parser.add_argument("--derived", action="store_true", help="Supply seed_dk instead")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        self_test()
        print("PREFIX_SELF_TEST_PASS")
    elif not args.seed:
        parser.error("Supply a seed or use --self-test")
    failed = False
    for value in args.seed:
        try:
            seed = bytes.fromhex(value)
        except ValueError:
            parser.error("Expected a 32-byte hexadecimal seed")
        if len(seed) != 32:
            parser.error("Expected a 32-byte hexadecimal seed")
        if not args.derived:
            seed = derive_seed_dk(seed)
        y, x = check_prefix(shake_256(seed).digest(PREFIX_BYTES))
        passed = y is not None and x is not None
        failed |= not passed
        print(f"PREFIX_{'PASS' if passed else 'MISS'} seed={value} Y={y} X={x}")
    return int(failed)


if __name__ == "__main__":
    raise SystemExit(main())
