"""Check two HQC multiplier identities; this is not a cycle-accurate RTL model."""

import argparse
import json
import random
from collections import defaultdict
from pathlib import Path

N = 17669
B = 128
L = 8
WORDS = (N + B - 1) // B
MASK = (1 << B) - 1
RING_MASK = (1 << N) - 1
RAW_WORDS = (2 * N - 1 + B - 1) // B


def rotate(value, amount):
    if not amount:
        return value
    return ((value << amount) | (value >> (N - amount))) & RING_MASK


def oracle(value, indices):
    result = 0
    for index in indices:
        result ^= rotate(value, index)
    return result


def window_group(value, indices, window=32, flush_slack=19):
    events = defaultdict(list)
    latest_offsets = []
    for lane, index in enumerate(indices):
        base = ((N - index) % N) // B
        delay = (base - lane) % L
        rotated = rotate(value, index)
        for address in range(WORDS):
            # One extra tail read and five fixed neighbor hops at the wrap.
            cycle = delay + address + 2 + 6 * (base + address + 1 >= 138)
            bank = (lane + cycle - 1) % L
            data = (rotated >> (B * address)) & MASK
            events[cycle].append((bank, address, data))
            latest_offsets.append(cycle - address)

    slots = [dict() for _ in range(L)]
    result_words = [0] * WORDS
    max_live = 0
    dual_read_cycles = 0
    for cycle in range(WORDS + flush_slack + 1):
        seen_banks = set()
        for bank, address, data in events[cycle]:
            assert bank not in seen_banks, "source phase collision"
            seen_banks.add(bank)
            key = address % window
            old_address, old_data = slots[bank].get(key, (address, 0))
            assert old_address == address, "window overwrites an unretired word"
            slots[bank][key] = (address, old_data ^ data)

        retiring = cycle - flush_slack
        if 0 <= retiring < WORDS:
            # The physical implementation needs an RMW read plus a retire read.
            dual_read_cycles += bool(seen_banks)
            for bank in range(L):
                item = slots[bank].pop(retiring % window, None)
                if item:
                    address, data = item
                    assert address == retiring
                    result_words[retiring] ^= data
        max_live = max(max_live, max(map(len, slots)))

    assert all(not bank for bank in slots)
    result = sum(word << (B * i) for i, word in enumerate(result_words))
    return result, max_live, max(latest_offsets), dual_read_cycles


def factored_product(value, indices, shared_bits):
    buckets = defaultdict(list)
    for index in indices:
        buckets[index & ((1 << shared_bits) - 1)].append(index)
    raw = [0] * RAW_WORDS
    source = [(value >> (i * B)) & MASK for i in range(WORDS)] + [0]
    for low_shift, bucket in buckets.items():
        common = []
        previous = 0
        for word in source:
            common.append(((word << low_shift) |
                           (previous >> (B - low_shift))) & MASK)
            previous = word
        for index in bucket:
            coarse_shift = (index & (B - 1)) - low_shift
            word_offset = index // B
            previous = 0
            for i, word in enumerate(common):
                shifted = ((word << coarse_shift) |
                           (previous >> (B - coarse_shift))) & MASK
                destination = word_offset + i
                if destination < RAW_WORDS:
                    raw[destination] ^= shifted
                else:
                    assert shifted == 0
                previous = word

    result = 0
    for i in range(WORDS):
        high0 = raw[i + 138] if i + 138 < RAW_WORDS else 0
        high1 = raw[i + 139] if i + 139 < RAW_WORDS else 0
        folded = raw[i] ^ (high0 >> 5) ^ ((high1 << 123) & MASK)
        if i == WORDS - 1:
            folded &= 31
        result |= folded << (i * B)
    return result


def group_limit(weight, buckets):
    occupied = min(weight, buckets)
    return occupied + (weight - occupied) // L


def verify_group_limit():
    for buckets in (1, 2, 4, 8, 16):
        best = [-10000] * 76
        best[0] = 0
        for _ in range(buckets):
            updated = [-10000] * 76
            for weight in range(76):
                updated[weight] = max(
                    best[weight - count] + (count + L - 1) // L
                    for count in range(weight + 1)
                )
            best = updated
        for weight in range(1, 76):
            assert best[weight] == group_limit(weight, buckets)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path)
    parser.add_argument("--random-cases", type=int, default=100)
    args = parser.parse_args()
    rng = random.Random(20261008)
    cases = [
        [0], [1], [127], [128], [17668],
        [0, 1, 127, 128, 17668],
        [128 * i for i in range(75)],
        [128 * i + 127 for i in range(75)],
    ]
    cases += [rng.sample(range(N), (66, 75)[i % 2])
              for i in range(args.random_cases)]
    max_live = max_offset = dual_reads = 0
    window_passes = factor_passes = 0
    for indices in cases:
        value = rng.getrandbits(N)
        expected = oracle(value, indices)
        result = 0
        for start in range(0, len(indices), L):
            partial, live, offset, dual = window_group(value, indices[start:start + L])
            result ^= partial
            max_live = max(max_live, live)
            max_offset = max(max_offset, offset)
            dual_reads += dual
        assert result == expected
        window_passes += 1
        for bits in (0, 2, 3, 4):
            assert factored_product(value, indices, bits) == expected
            factor_passes += 1
    verify_group_limit()

    sweep = []
    for bits in (0, 2, 3, 4):
        bucket_count = 1 << bits
        stages = bits + L * (7 - bits)
        limit = group_limit(75, bucket_count)
        # Deliberately includes cold clear, raw-product fold, bucket construction.
        conservative_cycles = 2 * RAW_WORDS + 2 * 75 + limit * 144 + 24
        sweep.append({
            "shared_bits": bits, "buckets": bucket_count,
            "mux_stage_bit_proxy": B * stages,
            "proxy_reduction_percent": round(100 * (1 - stages / 56), 1),
            "weight75_fixed_group_bound": limit,
            "illustrative_cycles_NOT_RTL": conservative_cycles,
        })
    result = {
        "scope": "mathematical identities and simplified timing only; NOT RTL/PPA",
        "window_identity_cases_passed": window_passes,
        "factorization_identity_cases_passed": factor_passes,
        "window_slots_per_bank": 32,
        "max_live_slots_observed_per_bank": max_live,
        "latest_contribution_offset_in_simplified_model": max_offset,
        "cycles_requiring_RMW_and_retire_reads": dual_reads,
        "requires_independent_RTL_trace_and_physical_port_verification": True,
        "window_storage_bits": 8 * 32 * 128,
        "current_partial_storage_bits": 8 * 139 * 128,
        "logical_window_storage_reduction_percent": round(100 * (1 - 32 / 139), 2),
        "factorization_sweep": sweep,
    }
    print(json.dumps(result, indent=2))
    if args.output:
        args.output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
