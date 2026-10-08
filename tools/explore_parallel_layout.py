"""Exact HQC-128 gather/port model; estimates are NOT measured RTL latency.

Each source bank has one read port, canonical word address is 8*row+bank.
Only word 0, the five-bit tail, and one halo word per sparse stream are cached.
Accumulator reads/writes are separate SDP ports; no operand replication.
"""
import argparse
import collections
import json
import random
from pathlib import Path

N, W, BANKS = 17669, 128, 8
WORDS = (N + W - 1) // W
MASK = (1 << W) - 1


def pieces(p, output_word):
    """Return (canonical bit start, length, output bit offset) segments."""
    start = (output_word * W - p) % N
    length = min(W, N - output_word * W)
    first = min(length, N - start)
    result = [(start, first, 0)]
    if first < length:
        result.append((0, length - first, first))
    return result


def required_words(p, output_word):
    return {i for start, length, _ in pieces(p, output_word)
            for i in range(start // W, (start + length - 1) // W + 1)}


def gather(data, p, output_word):
    value = 0
    for start, length, dest in pieces(p, output_word):
        remaining = length
        while remaining:
            source_word, bit = divmod(start, W)
            count = min(remaining, W - bit)
            value |= ((data[source_word] >> bit) & ((1 << count) - 1)) << dest
            start += count
            dest += count
            remaining -= count
    return value


def schedule(indices, parallel_words):
    """Conservative aligned output blocks, broadcasting identical source reads.

    Cache is updated only after all bank requests for a block complete. A bank
    conflict creates another read beat; it cannot be solved by a wide mux.
    Multiple contributions to one output are XORed before one accumulator RMW.
    """
    halo = [None] * len(indices)
    total = 0
    histogram = collections.Counter()
    maximum_words = 0
    for base in range(0, WORDS, parallel_words):
        requested = set()
        for stream, p in enumerate(indices):
            needed = set().union(*(required_words(p, q) for q in
                                 range(base, min(base + parallel_words, WORDS))))
            requested |= needed - {0, WORDS - 1, halo[stream]}
            # The final segment ends at the halo needed by the next block.
            last = pieces(p, min(base + parallel_words, WORDS) - 1)[-1]
            halo[stream] = (last[0] + last[1] - 1) // W
        demand = collections.Counter(word % BANKS for word in requested)
        beats = max(demand.values(), default=1)
        histogram[beats] += 1
        total += beats
        maximum_words = max(maximum_words, len(requested))
    return total, dict(histogram), maximum_words


def validate_gather(rng, tests):
    cases = [(0, 0), (1, WORDS - 1), (127, 1), (128, 138), (N - 1, 138)]
    cases += [(rng.randrange(N), rng.randrange(WORDS)) for _ in range(tests)]
    for p, q in cases:
        a = rng.getrandbits(N)
        data = [(a >> (i * W)) & MASK for i in range(WORDS)]
        rotated = ((a << p) | (a >> (N - p))) & ((1 << N) - 1)
        assert gather(data, p, q) == ((rotated >> (q * W)) & MASK)
        assert all(0 <= word < WORDS for word in required_words(p, q))
    return len(cases)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--random-tests', type=int, default=10000)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    rng = random.Random(0x485143)
    report = {'N': N, 'word_bits': W, 'canonical_words': WORDS,
              'source_copies': 1, 'source_read_ports_per_bank': 1,
              'cache_bits_per_stream': 128 + 5 + 128,
              'gather_tests': validate_gather(rng, args.random_tests),
              'assumptions': [
                  'aligned accumulator output blocks',
                  'identical source words may broadcast',
                  'bank shuffle and funnel area still require synthesis',
                  'RMW pipeline bypass must be verified separately',
                  'clear=18, cache_prefetch=2, drain=139+1, fill=8, descriptor=2 cycles/index-group',
                  'no overlap of descriptor setup with useful reads assumed'],
              'layouts': {}}
    hist = collections.Counter()
    worst = (0, 0)
    maximum_words = 0
    for p in range(N):
        beats, _, words = schedule([p], 8)
        hist[beats] += 1
        worst = max(worst, (beats, p))
        maximum_words = max(maximum_words, words)
    report['layouts']['1x8'] = {
        'exhaustive_indices': N, 'source_beats_histogram': dict(sorted(hist.items())),
        'worst_index': worst[1], 'worst_beats': worst[0],
        'max_uncached_words_per_block': maximum_words,
        'modeled_w66_cycles_at_exhaustive_worst_read_demand': 18 + 2 + 66 * (worst[0] + 2) + 8 + 140,
        'modeled_w75_cycles_at_exhaustive_worst_read_demand': 18 + 2 + 75 * (worst[0] + 2) + 8 + 140}
    for par_idx, par_word in [(2, 4), (8, 1)]:
        hist = collections.Counter()
        worst = (0, [])
        # Same residue, identical shifts, opposite seam and random conflicts.
        adversarial = [[(base + j * 1024) % N for j in range(par_idx)]
                       for base in [0, 1, 127, 128, 129, N - 1]]
        adversarial += [[0] * par_idx, [N - 1] * par_idx]
        groups = adversarial + [[rng.randrange(N) for _ in range(par_idx)]
                                for _ in range(args.random_tests)]
        for indices in groups:
            beats, _, _ = schedule(indices, par_word)
            hist[beats] += 1
            if beats > worst[0]:
                worst = (beats, indices)
        report['layouts'][f'{par_idx}x{par_word}'] = {
            'index_groups_tested': len(groups),
            'source_beats_histogram': dict(sorted(hist.items())),
            'worst_group': worst[1], 'worst_beats': worst[0],
            'note': 'Aligned-output gather schedule, NOT the existing phase-window RTL.',
            'modeled_w75_cycles_at_sampled_worst_read_demand':
                18 + 2 + ((75 + par_idx - 1) // par_idx) * (worst[0] + 2) + 8 + 140}
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2) + '\n', encoding='ascii')
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    main()
