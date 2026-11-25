"""Exhaustive address and bit-window screen for physical HQC-1 wrap rephasing."""

from collections import Counter
from random import Random


N = 17669
B = 128
BANKS = 8
WORDS = (N + B - 1) // B
TAIL_ROW = WORDS - 1
TAIL_BITS = N % B
# Physical row 138 is bank 2; then five empty hops reach bank 0.
HEAD_AGE = TAIL_ROW + BANKS - TAIL_ROW % BANKS
READ_AHEAD = 2
WINDOW_SLOTS = 16
RETIRE_DELAY = WINDOW_SLOTS + READ_AHEAD
OLD_TAIL = WORDS + RETIRE_DELAY - 153
RING_MASK = (1 << N) - 1


def window(words, start, width):
    """Return logical bits using canonical physical words, and read addresses."""
    low_width = min(width, N - start)
    high_width = width - low_width
    row, fine = divmod(start, B)
    value = words[row] >> fine
    reads = [row]
    if fine + low_width > B:
        reads.append(row + 1)
        value |= words[row + 1] << (B - fine)
    value &= (1 << low_width) - 1
    if high_width:
        reads.append(0)
        value |= (words[0] & ((1 << high_width) - 1)) << low_width
    return value, reads, bool(high_width)


def main():
    polynomial = Random(0x17669).getrandbits(N)
    words = tuple((polynomial >> (B * j)) & ((1 << B) - 1) for j in range(WORDS))
    counts = Counter()
    earlier = 0
    minimum, maximum = RETIRE_DELAY, 0
    for origin in range(N):
        expected = ((polynomial >> origin) | (polynomial << (N - origin))) & RING_MASK
        seam_count = 0
        base, fine = divmod(origin, B)
        previous_age = -1
        for j in range(WORDS):
            width = min(B, N - j * B)
            start = (origin + j * B) % N
            value, reads, crosses_wrap = window(words, start, width)
            if value != (expected & ((1 << width) - 1)):
                raise AssertionError(f"Origin {origin}, output word {j} differs")
            expected >>= width
            seam_count += crosses_wrap
            if any(not 0 <= r < WORDS for r in reads):
                raise AssertionError(f"Noncanonical read at origin {origin}, word {j}")
            if len({r % BANKS for r in reads}) != len(reads):
                raise AssertionError(f"Intra-window bank alias at origin {origin}, word {j}")
            if not crosses_wrap and len(reads) > 2:
                raise AssertionError(f"Normal window has more than two words at {origin}:{j}")
            counts[crosses_wrap, len(reads)] += 1
            # Age is relative to a read of physical row zero before wrapping.
            # Keep the original bank calendar, including the holes at the seam.
            q = base + j
            old_age = q + 1 if q < TAIL_ROW - 1 else HEAD_AGE + q - (TAIL_ROW - 1)
            age = old_age
            if fine < TAIL_BITS and q >= TAIL_ROW - 1:
                age = TAIL_ROW if q == TAIL_ROW - 1 else old_age - 1
                earlier += 1
            if age <= previous_age:
                raise AssertionError(f"Multiple outputs on one token edge at {origin}:{j}")
            if age > HEAD_AGE + TAIL_ROW:
                raise AssertionError(f"Output needs a synthetic final response at {origin}:{j}")
            previous_age = age
            if age < TAIL_ROW:
                available = {age - 1, age}
            elif age == TAIL_ROW:
                available = {TAIL_ROW - 1, TAIL_ROW}
            else:
                row = age - HEAD_AGE
                available = {TAIL_ROW, row, row - 1 if row else TAIL_ROW - 1}
            if not set(reads) <= available:
                raise AssertionError(f"Window needs an extra data register/read at {origin}:{j}")
            # One issue register plus READ_AHEAD; injection skew spans 0..7.
            # Any contribution to word j must follow retirement of j-16
            # and must strictly precede retirement of j.
            first = age - q + 1 + READ_AHEAD
            last = first + BANKS - 1
            minimum, maximum = min(minimum, first), max(maximum, last)
            if first <= RETIRE_DELAY - WINDOW_SLOTS or last >= RETIRE_DELAY:
                raise AssertionError(f"Possible live-slot collision at {origin}:{j}")
            if j + first < OLD_TAIL:
                raise AssertionError(f"Possible old-group collision at {origin}:{j}")
        if seam_count > 1:
            raise AssertionError(f"Origin {origin} has multiple in-word wraps")
    for (crosses_wrap, reads), count in sorted(counts.items()):
        print(f"crosses_wrap={int(crosses_wrap)} physical_words={reads} windows={count}")
    print(f"PHYSICAL REPHASE PASS: {N} origins, {N * WORDS} windows")
    print(f"Earlier output opportunities on the unchanged read calendar: {earlier}")
    print(f"Modeled contribution phase minus word address: {minimum}..{maximum}")
    print("Scope: algebraic calendar bounds, not integrated RTL retirement.")


if __name__ == "__main__":
    main()
