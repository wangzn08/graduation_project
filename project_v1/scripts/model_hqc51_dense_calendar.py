"""Executable public-shape ring multiply and word-address traffic screen."""
import argparse
import hashlib
import json
from collections import Counter
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from random import Random

N = 17669
MAX_BANKS = 32


@dataclass(frozen=True)
class Span:
    base: int
    length: int

    def slice(self, start, end):
        return Span(self.base + start, end - start)


@dataclass(frozen=True)
class Evaluation:
    terms: tuple[Span, ...]
    length: int


@lru_cache(None)
def plan(size, hybrid):
    if size == 1:
        return 1, 1
    half = (size + 1) // 2
    binary = 2 * plan(half, hybrid)[0] + plan(size - half, hybrid)[0]
    third = (size + 2) // 3
    last = size - 2 * third
    if hybrid and last > 0:
        ternary = 5 * plan(third, hybrid)[0] + plan(last, hybrid)[0]
        if ternary < binary:
            return ternary, 3
    return binary, 2


def clmul(a, b):
    out = 0
    while b:
        bit = b & -b
        out ^= a << (bit.bit_length() - 1)
        b ^= bit
    return out


class Calendar:
    def __init__(self, width, hybrid, resident_words, fuse_tile_input, first_touch):
        self.width = width
        self.mask = (1 << width) - 1
        self.hybrid = hybrid
        self.resident_words = resident_words
        self.fuse_tile_input = fuse_tile_input
        self.first_touch = first_touch
        self.mem = []
        self.peak = 0
        self.trace = hashlib.sha256()
        self.ops = Counter()
        self.port = (Counter(), Counter())
        self.core_port = (Counter(), Counter())

    def alloc(self, length):
        new = Span(len(self.mem), length)
        self.mem.extend([None] * length)
        self.peak = max(self.peak, len(self.mem))
        return new

    def free(self, span):
        assert span.base + span.length == len(self.mem)
        del self.mem[span.base:]

    def access(self, write, address, phase):
        self.trace.update((2 * address + write).to_bytes(4, "little"))
        self.port[write][address % MAX_BANKS] += 1
        if phase != "input":
            self.core_port[write][address % MAX_BANKS] += 1
        self.ops[(phase, "write" if write else "read")] += 1

    def read(self, span, i, phase):
        assert 0 <= i < span.length
        if isinstance(span, Evaluation):
            value = 0
            for term in span.terms:
                if i < term.length:
                    value ^= self.read(term, i, "fused_transform")
            return value
        addr = span.base + i
        self.access(0, addr, phase)
        value = self.mem[addr]
        assert value is not None, f"uninitialized {phase} read at {addr}"
        return value

    def write(self, span, i, value, phase):
        assert 0 <= i < span.length and 0 <= value <= self.mask
        addr = span.base + i
        self.access(1, addr, phase)
        self.mem[addr] = value

    def evaluate(self, chunks, indices, width):
        if len(indices) == 1:
            return chunks[indices[0]], False
        if self.fuse_tile_input and width <= self.resident_words:
            return Evaluation(tuple(chunks[i] for i in indices), width), False
        out = self.alloc(width)
        for i in range(width):
            value = 0
            for j in indices:
                if i < chunks[j].length:
                    value ^= self.read(chunks[j], i, "transform")
            self.write(out, i, value, "transform")
        return out, True

    def multiply(self, a, b, out, offsets=(0,), root=False):
        size = a.length
        assert size == b.length and len(offsets) == len(set(offsets))
        if size <= self.resident_words:
            x = sum(self.read(a, i, "leaf") << (self.width * i) for i in range(size))
            y = sum(self.read(b, i, "leaf") << (self.width * i) for i in range(size))
            p = clmul(x, y)
            self.ops[("tile", str(size))] += 1
            self.ops[("leaf", "products")] += plan(size, self.hybrid)[0]
            self.retire(2 * size, lambda j: (p >> (self.width * j)) & self.mask, out, offsets)
            return

        arms = plan(size, self.hybrid)[1]
        m = (size + arms - 1) // arms
        ac = [a.slice(i * m, min((i + 1) * m, size)) for i in range(arms)]
        bc = [b.slice(i * m, min((i + 1) * m, size)) for i in range(arms)]
        # Per evaluation: operand chunks to XOR, then interpolation shifts.
        if arms == 3:
            schedule = [((0,), (0, 3)), ((2,), (1, 4)), ((0, 1, 2), (1, 2, 3)),
                        ((0, 2), (1, 3)), ((1, 2), (1, 2)), ((0, 1), (2, 3))]
        else:
            schedule = [((0,), (0, 1)), ((1,), (1, 2)), ((0, 1), (1,))]
        acc = out if root else self.alloc(2 * size)
        if not self.first_touch:
            for i in range(acc.length):
                self.write(acc, i, 0, "zero")
        for indices, weights in schedule:
            ea, own_a = self.evaluate(ac, indices, m)
            eb, own_b = self.evaluate(bc, indices, m)
            self.multiply(ea, eb, acc, tuple(i * m for i in weights))
            if own_b:
                self.free(eb)
            if own_a:
                self.free(ea)
        if not root:
            self.retire(acc.length, lambda j: self.read(acc, j, "retire"), out, offsets)
            self.free(acc)

    def retire(self, length, word_at, dst, offsets):
        end = min(dst.length, max(offsets) + length)
        for i in range(min(offsets), end):
            rows = [i - j for j in offsets if 0 <= i - j < length]
            if not rows:
                continue
            # None means this address has not appeared in the public write schedule.
            # A stored numeric zero is still read on all later updates.
            if self.first_touch and self.mem[dst.base + i] is None:
                value = 0
                self.ops[("retire", "first_touch")] += 1
            else:
                value = self.read(dst, i, "retire")
            for j in rows:
                value ^= word_at(j)
            self.write(dst, i, value, "retire")

    def ring_product(self, a, b):
        words = (N + self.width - 1) // self.width
        a_s, b_s = self.alloc(words), self.alloc(words)
        for i in range(words):
            self.write(a_s, i, (a >> (i * self.width)) & self.mask, "input")
            self.write(b_s, i, (b >> (i * self.width)) & self.mask, "input")
        raw = self.alloc(2 * words)
        self.multiply(a_s, b_s, raw, root=True)
        high_word, shift = divmod(N, self.width)
        result = 0
        for i in range(words):
            low = self.read(raw, i, "fold")
            hi = self.read(raw, high_word + i, "fold") >> shift
            if shift and high_word + i + 1 < raw.length:
                hi |= self.read(raw, high_word + i + 1, "fold") << (self.width - shift)
            word = (low ^ hi) & self.mask
            if i == words - 1 and shift:
                word &= (1 << shift) - 1
            result |= word << (i * self.width)
            self.write(a_s, i, word, "fold")
        assert self.ops[("leaf", "products")] == plan(words, self.hybrid)[0]
        self.free(raw)
        self.free(b_s)
        self.free(a_s)
        return result

    def summary(self):
        # Lower bound only: independent 1R+1W per bank, ignoring all dependencies.
        def floors(ports):
            return {banks: max(sum(p[b] for b in range(i, MAX_BANKS, banks))
                               for p in ports for i in range(banks))
                    for banks in (1, 2, 4, 8, 16, 32)}

        return {
            "architecture": "hybrid" if self.hybrid else "binary",
            "word_bits": self.width,
            "resident_tile_words": self.resident_words,
            "fused_tile_input": self.fuse_tile_input,
            "first_touch": self.first_touch,
            "peak_words_including_inputs_and_output": self.peak,
            "peak_bits": self.peak * self.width,
            "operations": {f"{p}_{o}": n for (p, o), n in sorted(self.ops.items())},
            "port_cycle_floor_including_input_writes": floors(self.port),
            "core_port_cycle_floor": floors(self.core_port),
            "address_trace_sha256": self.trace.hexdigest(),
        }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--width", type=int, choices=(32, 64, 128, 256), default=128)
    parser.add_argument("--profile", choices=("hybrid", "binary", "both"), default="both")
    parser.add_argument("--resident-words", type=int, choices=(1, 2, 3, 4, 8), default=1,
                        help="at or below this fixed subtree size, use local operand and result registers")
    parser.add_argument("--fuse-tile-input", action="store_true")
    parser.add_argument("--first-touch", action="store_true")
    parser.add_argument("--random", type=int, default=1, choices=range(1, 101), metavar="COUNT")
    parser.add_argument("--vectors-out", type=Path, help="write 64-bit words for the independent C checker")
    args = parser.parse_args()
    rng = Random(51)
    # x^(N-1) times x plus high and low terms tests the non-word-aligned fold.
    vectors = [((1 << (N - 1)) | 1, 3)]
    vectors.extend((rng.getrandbits(N), rng.getrandbits(N)) for _ in range(args.random))
    mask = (1 << N) - 1
    report = []
    c_records = []
    for profile in ("binary", "hybrid") if args.profile == "both" else (args.profile,):
        traces = []
        for a, b in vectors:
            ref = clmul(a, b)
            expected = (ref ^ (ref >> N)) & mask
            calendar = Calendar(args.width, profile == "hybrid", args.resident_words,
                                args.fuse_tile_input, args.first_touch)
            actual = calendar.ring_product(a, b)
            if actual != expected:
                raise ValueError(f"ring product mismatch: {profile}, W={args.width}")
            if args.vectors_out:
                c_records.extend((a, b, actual))
            traces.append(calendar.summary())
        if any(trace != traces[0] for trace in traces):
            raise ValueError(f"public memory trace changed with the operands: {profile}")
        report.append(traces[0])
    if args.vectors_out:
        def words(value):
            return " ".join(f"{(value >> i) & ((1 << 64) - 1):016x}" for i in range(0, N, 64))

        args.vectors_out.write_text("\n".join(map(words, c_records)) + "\n", encoding="ascii")
    print(json.dumps({"ring_bits": N, "matched_vectors": len(vectors), "screens": report}, indent=2))


if __name__ == "__main__":
    main()
