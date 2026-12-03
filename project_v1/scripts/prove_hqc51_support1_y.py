"""Bounded exact Y or X query over derived or master HQC-1 seeds."""

import argparse
from hashlib import shake_256
from pathlib import Path
from time import perf_counter

import z3

from check_hqc51_support1_prefix import X_BUDGET, Y_BUDGET, completion, derive_seed_dk


RC = (
    0x1, 0x8082, 0x800000000000808A, 0x8000000080008000,
    0x808B, 0x80000001, 0x8000000080008081, 0x8000000000008009,
    0x8A, 0x88, 0x80008009, 0x8000000A,
    0x8000808B, 0x800000000000008B, 0x8000000000008089, 0x8000000000008003,
    0x8000000000008002, 0x8000000000000080, 0x800A, 0x800000008000000A,
    0x8000000080008081, 0x8000000000008080, 0x80000001, 0x8000000080008008,
)
ROT = (0, 1, 62, 28, 27, 36, 44, 6, 55, 20, 3, 10, 43, 25, 39, 41, 45, 15, 21, 8, 18, 2, 61, 56, 14)


def shake_prefix(seed, length, reduce, *, rate=17, delimiter=0x1f, domain=None):
    a = list(seed) + [z3.BitVecVal(0, 64)] * 21
    a[4] = z3.BitVecVal(delimiter if domain is None else (delimiter << 8) | domain, 64)
    a[rate-1] ^= 1 << 63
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
        out.extend(z3.Extract(8*i+7, 8*i, lane) for lane in a[:rate] for i in range(8))
    return out[:length]


def derive_seed_lanes(master, bind):
    pke = shake_prefix(master, 32, bind, domain=16)
    pke_lanes = [z3.Concat(*reversed(pke[i:i+8])) for i in range(0, 32, 8)]
    dk = shake_prefix(pke_lanes, 32, bind, rate=9, delimiter=0x06, domain=2)
    return [z3.Concat(*reversed(dk[i:i+8])) for i in range(0, 32, 8)]


def exact_remainder(word):
    return z3.Extract(14, 0, z3.URem(word, 17669))


def barrett_remainder(word):
    n = 17669
    product = z3.ZeroExt(18, word) * ((1 << 32) // n)
    quotient = z3.Extract(41, 32, product)
    remainder = word - z3.ZeroExt(14, quotient) * n
    return z3.Extract(14, 0, z3.If(z3.UGE(remainder, n), remainder-n, remainder))


def first_valid_positions(prefix, reduce=exact_remainder, bind=lambda value: value):
    raw = [z3.Concat(prefix[i+2], prefix[i+1], prefix[i]) for i in range(0, len(prefix), 3)]
    valid = [bind(z3.ULT(word, 16767881)) for word in raw]
    pos = [bind(reduce(word)) for word in raw]
    return [bind(z3.And(valid[i], *[z3.Or(z3.Not(valid[j]), pos[i] != pos[j]) for j in range(i)]))
            for i in range(len(raw))]


def pb_count_check(flags, *, equal=False):
    terms = [(flag, 1) for flag in flags]
    return z3.PbEq(terms, 66) if equal else z3.PbLe(terms, 66)


def tree_count_check(flags, *, equal=False):
    level = [z3.If(flag, z3.BitVecVal(1, 1), z3.BitVecVal(0, 1)) for flag in flags]
    if not level:
        return z3.BoolVal(not equal)
    while len(level) > 1:
        next_level = []
        for left, right in zip(level[::2], level[1::2]):
            width = max(left.size(), right.size()) + 1
            next_level.append(z3.ZeroExt(width-left.size(), left) + z3.ZeroExt(width-right.size(), right))
        if len(level) % 2:
            next_level.append(level[-1])
        level = next_level
    total = level[0]
    if total.size() < 7:
        total = z3.ZeroExt(7-total.size(), total)
    return total == 66 if equal else z3.ULE(total, 66)


def sorted_misses(prefix, bind, reduce=exact_remainder, count=pb_count_check):
    invalid = z3.BitVecVal(32767, 15)
    raw = [z3.Concat(prefix[i+2], prefix[i+1], prefix[i]) for i in range(0, len(prefix), 3)]
    keys = [bind(z3.If(z3.ULT(word, 16767881), reduce(word), invalid))
            for word in raw]
    size = 1 << (len(keys)-1).bit_length()
    keys += [invalid] * (size-len(keys))
    block = 2
    while block <= size:
        stride = block // 2
        while stride:
            for i in range(size):
                j = i ^ stride
                if j > i:
                    left, right = keys[i], keys[j]
                    ordered = z3.ULE(left, right) if (i & block) == 0 else z3.UGE(left, right)
                    keys[i] = bind(z3.If(ordered, left, right))
                    keys[j] = bind(z3.If(ordered, right, left))
            stride //= 2
        block *= 2
    first = [keys[0] != invalid] + [z3.And(key != invalid, key != prev)
                                   for prev, key in zip(keys, keys[1:])]
    return count(first)


def misses(prefix, reduce=exact_remainder, bind=lambda value: value, count=pb_count_check):
    return count(first_valid_positions(prefix, reduce, bind))


def x_misses(prefix, y_end, miss=misses, reduce=exact_remainder, bind=lambda value: value, count=pb_count_check):
    y = first_valid_positions(prefix[:3*y_end], reduce, bind)
    return z3.And(count(y[:-1], equal=True), y[-1],
                  miss(prefix[3*y_end:]))


def joint_miss(prefix, reduce, bind):
    """Follow both jobs on the same stream; the X deadline follows the actual Y stop."""
    assert len(prefix) == 3 * (Y_BUDGET + X_BUDGET)
    empty = z3.K(z3.BitVecSort(15), z3.BoolVal(False))
    seen = empty
    count = z3.BitVecVal(0, 8)
    x_due = z3.BitVecVal(0, 10)
    late = []
    for i in range(1, len(prefix)//3 + 1):
        word = z3.Concat(*reversed(prefix[3*i-3:3*i]))
        pos = bind(reduce(word))
        take = bind(z3.And(count != 134, z3.ULT(word, 16767881), z3.Not(z3.Select(seen, pos))))
        last_y = bind(z3.And(count == 66, take))
        count = bind(count + z3.If(take, z3.BitVecVal(1, 8), z3.BitVecVal(0, 8)))
        seen = bind(z3.If(last_y, empty, z3.If(take, z3.Store(seen, pos, True), seen)))
        if i <= Y_BUDGET:
            x_due = bind(z3.If(last_y, i + z3.BitVecVal(X_BUDGET, 10), x_due))
        if i == Y_BUDGET:
            late.append(z3.ULT(count, 67))
        if i >= 67 + X_BUDGET:
            late.append(z3.And(x_due == i, count != 134))
    return z3.Or(*late)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--timeout-ms", type=int, default=2000)
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--master", action="store_true", help="Encode the official KEM master-seed derivation")
    parser.add_argument("--bitblast", action="store_true", help="Use explicit bit-vector to SAT conversion")
    parser.add_argument("--barrett", action="store_true", help="Use the reference C's Barrett remainder")
    parser.add_argument("--tree-count", action="store_true", help="Count distinct positions with a BV adder tree")
    parser.add_argument("--stats", action="store_true", help="Print solver version, timing and search statistics")
    parser.add_argument("--joint", action="store_true", help="Check both deadlines with one continuous-stream array query")
    parser.add_argument("--export-smt2", type=Path, metavar="PATH", help="Export the lowered query without solving")
    parser.add_argument("--sorted", action="store_true", help="Use a bitonic network for the miss predicate")
    parser.add_argument("--x-after", type=int, choices=range(67, Y_BUDGET+1), metavar="CANDIDATES")
    args = parser.parse_args()
    if args.joint and (args.x_after is not None or args.sorted or args.tree_count or args.bitblast):
        parser.error("--joint uses a single array query, without partition or BV-only options")
    length = Y_BUDGET * 3
    if args.self_test:
        if args.joint:
            good = list(range(67))
            for ypad, xpad in ((0, 0), (135, 485), (136, 0), (0, 486), (134, 486)):
                words = [0xffffff]*ypad + good + [17669]*xpad + good
                horizon = Y_BUDGET + X_BUDGET
                words = (words + [0xffffff]*horizon)[:horizon]
                raw = b"".join(w.to_bytes(3, "little") for w in words)
                y = completion(raw, 0, Y_BUDGET)
                expected = y is None or completion(raw, y, X_BUDGET) is None
                actual = joint_miss([z3.BitVecVal(b, 8) for b in raw], exact_remainder, z3.simplify)
                assert z3.eq(z3.simplify(actual), z3.BoolVal(expected))
        if args.barrett:
            for word in range(1 << 24):
                remainder = word - (((word * ((1 << 32) // 17669)) >> 32) * 17669)
                assert remainder - (17669 if remainder >= 17669 else 0) == word % 17669
            for word in (0, 17668, 17669, 17670, 16767880, 16767881, 16777215):
                assert z3.simplify(barrett_remainder(z3.BitVecVal(word, 24))).as_long() == word % 17669
        for weight in (66, 67):
            words = list(range(weight)) + [0xffffff] * (Y_BUDGET - weight)
            raw = b"".join(word.to_bytes(3, "little") for word in words)
            prefix = [z3.BitVecVal(byte, 8) for byte in raw]
            for predicate in (misses(prefix), sorted_misses(prefix, z3.simplify),
                              misses(prefix, count=tree_count_check)):
                assert z3.is_true(z3.simplify(predicate)) == (weight == 66)
        for seed in (bytes(32), bytes(range(32)), bytes([255])*32):
            lanes = [z3.BitVecVal(int.from_bytes(seed[i:i+8], "little"), 64) for i in range(0, 32, 8)]
            dk = b"".join(z3.simplify(lane).as_long().to_bytes(8, "little")
                           for lane in derive_seed_lanes(lanes, z3.simplify))
            assert dk == derive_seed_dk(seed)
            prefix = shake_prefix(lanes, length, z3.simplify)
            concrete = bytes(z3.simplify(byte).as_long() for byte in prefix)
            assert concrete == shake_256(seed).digest(length)
            assert z3.is_true(z3.simplify(misses(prefix))) == (completion(concrete, 0, Y_BUDGET) is None)
            assert z3.eq(z3.simplify(misses(prefix)), z3.simplify(sorted_misses(prefix, z3.simplify)))
        words = list(range(67)) + [0]*67 + list(range(1, 67))
        raw = b"".join(word.to_bytes(3, "little") for word in words)
        prefix = [z3.BitVecVal(byte, 8) for byte in raw]
        assert z3.is_true(z3.simplify(x_misses(prefix[:-3], 67)))
        assert z3.is_false(z3.simplify(x_misses(prefix, 67)))
        assert z3.is_false(z3.simplify(x_misses(prefix[:-3], 68)))
        for size in (0, 7, 66, 67, 202, 552):
            for ones in {0, min(66, size), min(67, size), size}:
                flags = [z3.BoolVal(i < ones) for i in range(size)]
                assert z3.is_true(z3.simplify(tree_count_check(flags))) == (ones <= 66)
                assert z3.is_true(z3.simplify(tree_count_check(flags, equal=True))) == (ones == 66)
        print("EXACT_SUPPORT1_SELF_TEST_PASS")
        return 0
    query = "Y" if args.x_after is None else f"X_AFTER_{args.x_after}"
    if args.x_after is not None:
        length = 3 * (args.x_after + X_BUDGET)
    if args.joint:
        query = "JOINT"
        length = 3 * (Y_BUDGET + X_BUDGET)
    seed = [z3.BitVec(f"seed_{i}", 64) for i in range(4)]
    solver = (z3.Then("simplify", "propagate-values", "card2bv", "bit-blast", "sat").solver()
              if args.bitblast else z3.Solver())
    solver.set(timeout=args.timeout_ms)
    build_start = perf_counter()
    def bind(val):
        lane = z3.FreshConst(val.sort(), "word")
        solver.add(lane == val)
        return lane

    domain = "MASTER_SEED" if args.master else "DERIVED_SEED"
    prefix = shake_prefix(derive_seed_lanes(seed, bind) if args.master else seed, length, bind)
    reduce = barrett_remainder if args.barrett else exact_remainder
    count = tree_count_check if args.tree_count else pb_count_check
    miss = ((lambda words: sorted_misses(words, bind, reduce, count)) if args.sorted else
            (lambda words: misses(words, reduce, bind, count)))
    if args.joint:
        solver.add(joint_miss(prefix, reduce, bind))
    else:
        solver.add(miss(prefix) if args.x_after is None else x_misses(prefix, args.x_after, miss, reduce, bind, count))
    print(f"EXACT_{query}_QUERY_READY bytes={length}", flush=True)
    if args.export_smt2 is not None:
        goal = z3.Goal()
        goal.add(*solver.assertions())
        lowered = z3.Tactic("card2bv")(goal)
        if len(lowered) != 1:
            raise RuntimeError("Expected one lowered query")
        portable = z3.Solver()
        portable.add(*lowered[0])
        with args.export_smt2.open("x", encoding="ascii") as output:
            output.write(("(set-logic QF_ABV)\n" if args.joint else "(set-logic QF_BV)\n") + portable.to_smt2())
        print(f"EXPORTED_UNSOLVED={args.export_smt2}")
        return 0
    check_start = perf_counter()
    result = solver.check()
    print(f"{domain}_{query}_QUERY={result}")
    if args.stats:
        print(f"Z3={z3.get_version_string()} BUILD_SECONDS={check_start-build_start:.3f} "
              f"CHECK_SECONDS={perf_counter()-check_start:.3f}")
        print(solver.statistics())
    if result == z3.unknown:
        print(solver.reason_unknown())
        return 2
    if result == z3.sat:
        model = solver.model()
        value = b"".join(model.eval(lane, model_completion=True).as_long().to_bytes(8, "little") for lane in seed)
        stream = shake_256(derive_seed_dk(value) if args.master else value).digest(length)
        y = completion(stream, 0, Y_BUDGET)
        if args.joint:
            assert y is None or completion(stream, y, X_BUDGET) is None
        elif args.x_after is None:
            assert y is None
        else:
            assert y == args.x_after and completion(stream, y, X_BUDGET) is None
        print(f"{domain}_WITNESS={value.hex()}")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
