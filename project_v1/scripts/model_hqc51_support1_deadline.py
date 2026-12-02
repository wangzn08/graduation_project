"""HQC-1 Support1 candidate-count model; not a SHAKE seed-bound proof."""

import argparse
from math import log2
from pathlib import Path
import re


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


def y_service_clocks(candidates, direct_word=False, early_fold=False, query_fold=False):
    """First SHAKE transfer edge to visible done, for aligned folded Y.

    Model the single-word sampler buffer and backpressured single-lane
    SHAKE256 port. There are no extra source stalls after the first transfer.
    """
    if candidates < 1:
        raise ValueError("Y requires at least one candidate")
    transfer_delay = int(not direct_word)
    edge = transfer_delay
    remaining = 8
    word = 0
    word_edge = 0
    for _ in range(candidates):
        need = 3
        while need:
            if not remaining:
                word += 1
                min_gap = 25 if word % 17 == 0 else 1
                word_edge = max(edge, word_edge + min_gap)
                edge = word_edge + transfer_delay
                remaining = 8
            take = min(remaining, need)
            remaining -= take
            need -= take
            edge += 1
        edge += 4 - early_fold - query_fold  # Remaining reduction, query, commit.
    return edge + 1  # FLUSH before SA_DONE is observable.


def check_y_profile(path, direct_word, early_fold, query_fold):
    pattern = r"DECAPS Y SERVICE .* first_word=(\d+) sampler_done=(\d+) bytes=(\d+)"
    samples = re.findall(pattern, path.read_text(encoding="utf-8"))
    if not samples:
        raise ValueError(f"No profiled Y services in {path}")
    for first, done, count in (map(int, sample) for sample in samples):
        if not count or count % 3 or first + y_service_clocks(count // 3, direct_word, early_fold, query_fold) != done:
            raise ValueError(f"Y model mismatch: first={first}, done={done}, bytes={count}")
    print(f"Y_PROFILE_MATCH={len(samples)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("budgets", type=int, nargs="*", default=[134, 144, 160, 192, 256])
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--y-profile", type=Path, action="append", default=[])
    parser.add_argument("--direct-word", action="store_true")
    parser.add_argument("--early-fold", action="store_true")
    parser.add_argument("--query-fold", action="store_true")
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
    # From the paired-H top trace: launch is sampled in Y_COPY at 555.
    # SA_DONE must be sampled at or before 554 to enter Y_COPY by launch.
    first_y_word, last_y_done = 114, 554
    def done_edge(attempts):
        return first_y_word + y_service_clocks(attempts, args.direct_word, args.early_fold, args.query_fold)

    budget = next(i - 1 for i in range(67, 256) if done_edge(i) > last_y_done)
    print(f"PAIR_H_Y_ATTEMPT_BUDGET={budget} (conditional on first word at 114)")
    for attempts in (67, 69, 71, budget, budget + 1):
        print(f"Y_ATTEMPTS={attempts} EXPECTED_DONE={done_edge(attempts)}")
    for path in args.y_profile:
        check_y_profile(path, args.direct_word, args.early_fold, args.query_fold)


if __name__ == "__main__":
    main()
