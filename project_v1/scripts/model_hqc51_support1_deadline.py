"""HQC-1 Support1 candidate-count model; not a SHAKE seed-bound proof."""

import argparse
from math import log2


def incomplete_prefixes(budget, jobs, n=17669, weight=67, candidate_space=1 << 24):
    """Count incomplete prefixes in a uniform, independent candidate model."""
    if budget < 0 or jobs < 1 or not 0 < weight <= n <= candidate_space:
        raise ValueError("Invalid candidate model")
    valid_per_residue = candidate_space // n
    target = jobs * weight
    mass = [1] + [0] * (target - 1)
    for t in range(budget):
        for k in range(min(t, target - 1), -1, -1):
            good = valid_per_residue * (n - k % weight)
            if k + 1 < target:
                mass[k + 1] += mass[k] * good
            mass[k] *= candidate_space - good
    return sum(mass)


def check_model():
    from itertools import product

    for jobs in (1, 2):
        for budget in range(7):
            misses = 0
            for words in product(range(4), repeat=budget):
                need, seen = jobs, set()
                for word in words:
                    if word < 3:
                        seen.add(word)
                    if len(seen) == 2:
                        need -= 1
                        seen.clear()
                        if not need:
                            break
                misses += bool(need)
            assert incomplete_prefixes(budget, jobs, 3, 2, 4) == misses


def assembly_clocks(candidates):
    """Count GET clocks, excluding word handshakes, for an aligned job."""
    if candidates < 1:
        return 0
    interior_word_cuts = (3 * candidates - 1) // 8
    coincident_cuts = (3 * candidates - 1) // 24
    return candidates + interior_word_cuts - coincident_cuts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("budgets", type=int, nargs="*", default=[134, 144, 160, 192, 256])
    parser.add_argument("--jobs", type=int, default=2)
    args = parser.parse_args()
    check_model()
    for candidates in range(257):
        assert assembly_clocks(candidates) == sum(
            1 + (3 * i // 8 != (3 * i + 2) // 8) for i in range(candidates)
        )
    print("MODEL=independent uniform 24-bit words; NOT an all-seed SHAKE proof")
    print("candidates,log2_p_incomplete")
    for budget in args.budgets:
        misses = incomplete_prefixes(budget, args.jobs)
        print(f"{budget},{log2(misses) - 24 * budget:.6f}")
    print("An all-zero prefix of any length accepts at most one position.")
    print("Aligned 67-candidate assembly: "
          f"{assembly_clocks(67)} GET clocks, excluding word handshakes")


if __name__ == "__main__":
    main()
