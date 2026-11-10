"""Check a data-independent L8 read calendar for the fixed HQC-128 ring."""

from collections import Counter
from dataclasses import dataclass
from random import Random


N, B, BANKS, WORDS = 17669, 128, 8, 139
MASK = (1 << B) - 1


@dataclass(frozen=True)
class Beat:
    tick: int
    bank: int
    source: int | None
    logical: int | None


def calendar(base: int, lane: int):
    """Emit requests including wrap hops and the final zero-extension beat."""
    tick = (base - lane) % BANKS
    for logical in range(base, base + WORDS + 1):
        if logical == 138:
            yield Beat(tick, 2, 138, None)
            for bank in range(3, 8):
                tick += 1
                yield Beat(tick, bank, None, None)
            tick += 1
        source = logical if logical < 138 else logical - 138
        if logical == 277:
            yield Beat(tick, (lane + tick) % BANKS, None, logical)
        else:
            yield Beat(tick, source % BANKS, source, logical)
        tick += 1


def main():
    # An asymmetric pattern exercises every word boundary, including the
    # five-bit last word. Verify constructed windows against a direct rotation.
    operand = Random(0x485143).getrandbits(N)
    operand &= (1 << N) - 1
    words = [(operand >> (B*i)) & MASK for i in range(WORDS)]
    delays = Counter()
    for base in range(WORDS):
        for lane in range(BANKS):
            previous = tail = 0
            logical_words = []
            for beat in calendar(base, lane):
                # A collision implies the same lane residue, independent of
                # the other lanes' indices or wrap phase.
                assert (beat.bank - beat.tick) % BANKS == lane
                assert beat.source is None or 0 <= beat.source < WORDS
                if beat.logical is None:
                    if beat.source is not None:
                        tail = words[beat.source]
                    continue
                count = beat.logical - base
                if count:
                    delays[beat.tick - (count - 1)] += 1
                if beat.source is None:
                    word = 0
                else:
                    word = words[beat.source]
                    if beat.logical >= 138:
                        word = ((word << 5) | (tail if beat.logical == 138 else previous)) & MASK
                    previous = words[beat.source] >> 123
                logical_words.append(word)
            assert len(logical_words) == WORDS + 1
            joined = sum(word << (B*i) for i, word in enumerate(logical_words))
            for fine in range(min(B, N - base*B)):
                start = base*B + fine
                expected = (operand >> start) | ((operand & ((1 << start)-1)) << (N-start))
                assert joined >> fine & ((1 << N)-1) == expected
    print(f'PASS {WORDS*BANKS} calendars; {N*BANKS} alignments; '
          f'contribution request offset {min(delays)}..{max(delays)} ticks')


if __name__ == '__main__':
    main()
