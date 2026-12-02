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


def service_edges(candidates, direct_word=False, early_fold=False, query_fold=False, first_word=0):
    """Visible done and last transfer edges relative to first transfer.

    Model the single-word sampler buffer and backpressured single-lane
    SHAKE256 port. There are no extra source stalls after the first transfer.
    """
    if candidates < 1:
        raise ValueError("Support1 requires at least one candidate")
    transfer_delay = int(not direct_word)
    edge = transfer_delay
    remaining = 8
    word = first_word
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
    return edge + 1, word_edge  # FLUSH before SA_DONE is observable.


def y_service_clocks(candidates, direct_word=False, early_fold=False, query_fold=False):
    return service_edges(candidates, direct_word, early_fold, query_fold)[0]


def consume_prefetched(candidates, edge, pushed, popped, overlap=False):
    """Consume one sampler job, retaining the producer phase and FIFO history."""
    remaining = 0
    for attempt in range(candidates):
        need = 3
        while need:
            if not remaining:
                word = len(pushed)
                ready = pushed[-1] + (25 if word % 17 == 0 else 1) if word else 0
                # A pop frees capacity on the following edge, not the same edge.
                pushed.append(max(ready, popped[word-4]+1) if word >= 4 else ready)
                edge = max(edge, pushed[-1]+1)
                popped.append(edge)
                remaining = 8
            take = min(remaining, need)
            remaining -= take
            need -= take
            edge += 1
        edge += 2  # QueryFold reduction/query and commit.
        if overlap and attempt+1 < candidates:
            edge -= 1  # Next assembly may share this commit edge.
    return edge+1, popped[-1]


def prefetched_y_edges(candidates, overlap=False):
    """Done/last consume relative to first raw SHAKE word entering the FIFO."""
    return consume_prefetched(candidates, 0, [], [], overlap)


def prefetched_x_service(y_attempts, x_attempts, overlap=False):
    pushed, popped = [], []
    y_done, _ = consume_prefetched(y_attempts, 0, pushed, popped, overlap)
    x_launch = max(556, 114 + y_done + 2)
    next_word = len(popped)
    x_done, _ = consume_prefetched(x_attempts, x_launch+1-114, pushed, popped, overlap)
    return 114 + popped[next_word], 114 + x_done


def x_service(y_attempts, x_attempts, *, first_y=114):
    """Profile calendar for the QueryFold Y/H launch.

    X words are logically realigned but issued at the continued SHAKE
    rate phase, based on how many physical words Y already accepted.
    """
    y_done, y_last = service_edges(y_attempts, True, True, True)
    x_launch = max(556, first_y + y_done + 2)
    prior_words = (3*y_attempts + 7)//8
    x_first = max(x_launch + 1, first_y + y_last + (25 if prior_words % 17 == 0 else 1))
    x_done, _ = service_edges(x_attempts, True, True, True, prior_words)
    return x_first, x_first + x_done


def check_x_profile(path, lookahead, overlap):
    pattern = r"DECAPS X SERVICE (.+) first_word=(\d+) sampler_done=(\d+) bytes=(\d+) y_bytes=(\d+)"
    trace = path.read_text(encoding="utf-8")
    y_edges = {name: int(first) for name, first in re.findall(r"DECAPS Y SERVICE (.+) first_word=(\d+)", trace)}
    samples = re.findall(pattern, trace)
    if not samples:
        raise ValueError(f"No profiled X services in {path}")
    for name, *fields in samples:
        first, done, x_bytes, y_bytes = map(int, fields)
        timing = (prefetched_x_service(y_bytes//3, x_bytes//3, overlap) if lookahead else
                  x_service(y_bytes//3, x_bytes//3, first_y=y_edges[name]))
        if x_bytes % 3 or y_bytes % 3 or timing != (first, done):
            raise ValueError(f"X model mismatch: first={first}, done={done}, x={x_bytes}, y={y_bytes}")
    print(f"X_PROFILE_MATCH={len(samples)}")


def check_y_profile(path, direct_word, early_fold, query_fold, lookahead, overlap):
    pattern = r"DECAPS Y SERVICE .* first_word=(\d+) sampler_done=(\d+) bytes=(\d+)(?: last_word=(\d+))?"
    samples = re.findall(pattern, path.read_text(encoding="utf-8"))
    if not samples:
        raise ValueError(f"No profiled Y services in {path}")
    for first_text, done_text, count_text, last_text in samples:
        first, done, count = map(int, (first_text, done_text, count_text))
        if not count or count % 3:
            raise ValueError(f"Invalid Y byte count in profile: {count}")
        origin = first - int(lookahead)
        predicted_done, predicted_last = (prefetched_y_edges(count//3, overlap) if lookahead else
                                          service_edges(count//3, direct_word, early_fold, query_fold))
        if origin + predicted_done != done or (last_text and origin + predicted_last != int(last_text)):
            raise ValueError(f"Y model mismatch: first={first}, done={done}, bytes={count}")
    print(f"Y_PROFILE_MATCH={len(samples)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("budgets", type=int, nargs="*", default=[134, 144, 160, 192, 256])
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--y-profile", type=Path, action="append", default=[])
    parser.add_argument("--x-join", action="store_true", help="Evaluate the QueryFold X join")
    parser.add_argument("--direct-x", action="store_true", help="Skip dense writeback at the X join")
    parser.add_argument("--decaps-release-model", action="store_true", help="Include the 19-clock public release margin")
    parser.add_argument("--x-profile", type=Path, action="append", default=[])
    parser.add_argument("--direct-word", action="store_true")
    parser.add_argument("--early-fold", action="store_true")
    parser.add_argument("--query-fold", action="store_true")
    parser.add_argument("--lookahead", action="store_true", help="Evaluate the four-word Support1 FIFO")
    parser.add_argument("--commit-overlap", action="store_true")
    args = parser.parse_args()
    if args.commit_overlap and not args.lookahead:
        parser.error("The commit-overlap model requires lookahead")
    if args.decaps_release_model and not (args.direct_word and args.early_fold and args.query_fold and args.direct_x):
        parser.error("The release calendar requires direct word, early fold, query fold and direct X")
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
        if args.lookahead:
            return first_y_word + prefetched_y_edges(attempts, args.commit_overlap)[0]
        return first_y_word + y_service_clocks(attempts, args.direct_word, args.early_fold, args.query_fold)

    budget = next(i - 1 for i in range(67, 256) if done_edge(i) > last_y_done)
    print(f"PAIR_H_Y_ATTEMPT_BUDGET={budget} (conditional on first word at 114)")
    for attempts in (67, 69, 71, budget, budget + 1):
        print(f"Y_ATTEMPTS={attempts} EXPECTED_DONE={done_edge(attempts)}")
    for path in args.y_profile:
        check_y_profile(path, args.direct_word, args.early_fold, args.query_fold, args.lookahead, args.commit_overlap)

    def x_timing(y, x):
        return prefetched_x_service(y, x, args.commit_overlap) if args.lookahead else x_service(y, x)
    if args.x_join or args.x_profile or args.direct_x:
        # Dense X needs 144 clocks; direct X checks readiness at bitmap read.
        # The first h*y product preview is at 1798 in the on-time profile.
        x_last_done = 1798 + (2 + int(args.commit_overlap) if args.direct_x else -144)
        y_launch_cap = next(y-1 for y in range(67, 256) if done_edge(y) > 554)
        budget, worst_y = min((next(x-1 for x in range(67, 640) if x_timing(y, x)[1] > x_last_done), y)
                              for y in range(67, y_launch_cap+1))
        print(f"X_ATTEMPT_BUDGET={budget} WORST_Y_ATTEMPTS={worst_y} LAST_X_DONE={x_last_done}")
        for attempts in (budget, budget + 1):
            print(f"X_ATTEMPTS={attempts} FIRST_WORD,DONE={x_timing(worst_y, attempts)}")
    for path in args.x_profile:
        check_x_profile(path, args.lookahead, args.commit_overlap)
    if args.decaps_release_model:
        release_margin = 8000 - 7981
        y_budget = next(y-1 for y in range(67, 256) if done_edge(y) > 554 + release_margin)
        x_budgets = [
            (next(x-1 for x in range(67, 640)
                  if x_timing(y, x)[1] > 1800 + int(args.commit_overlap) + max(0, done_edge(y)-554)), y)
            for y in range(67, y_budget+1)
        ]
        x_budget, worst_y = min(x_budgets)
        print(f"DECAPS_CONDITIONAL_RELEASE Y_BUDGET={y_budget} X_BUDGET={x_budget} WORST_Y_FOR_X={worst_y}")
        prefix_words = max(x + y for x, y in x_budgets)
        print(f"DECAPS_CALENDAR_PREFIX BYTES={3*prefix_words} RATE_BLOCKS={(3*prefix_words+135)//136} "
              f"X_BUDGET_MIN={x_budget} X_BUDGET_MAX={max(x for x, _ in x_budgets)}")
        # In the ideal IID stream, bytes after Y's stopping point remain IID.
        # Use a common integer denominator for the two miss probabilities.
        bits = 24 * max(y_budget, x_budget)
        y_misses = incomplete_prefixes(y_budget, 1) << (bits-24*y_budget)
        x_misses = incomplete_prefixes(x_budget, 1) << (bits-24*x_budget)
        # Union over both jobs and then over an ideal 256-bit seed domain.
        # No independence across seeds is needed for the union bound.
        union_log2 = log2(y_misses+x_misses)-bits
        print(f"IDEAL_SOURCE_ONLY LOG2_TWO_JOB_MISS_UPPER={min(0, union_log2):.6f} "
              f"LOG2_ANY_256BIT_SEED_MISS_UPPER={min(0, 256+union_log2):.6f}")
        print("DETERMINISTIC_SHAKE_ALL_SEED_DEADLINE=UNPROVEN")
        for y in (y_budget, y_budget+1):
            print(f"RELEASE_Y_ATTEMPTS={y} Y_DONE={done_edge(y)} PROJECTED_COMMIT={7981 + max(0, done_edge(y)-554)}")


if __name__ == "__main__":
    main()
