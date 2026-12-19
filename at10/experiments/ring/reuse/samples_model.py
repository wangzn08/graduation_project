#!/usr/bin/env python3
"""Run after samples.py from pair384-work.

python3 at10/experiments/ring/reuse/samples_model.py

The figures are two-lane core issue counts, not RTL or elapsed cycles.
Inputs are read once per scheduled pair, including padding. The two partial
result buffers, their RAW hazards, preprocessing, pipelining and packing
must be accounted for separately. See samples.md for definitions.
"""
from bisect import bisect_right
from dataclasses import dataclass, asdict
from functools import lru_cache
from itertools import combinations
from hashlib import shake_256, sha256
import json
from statistics import mean
from samples import OUT, PARAMETERS, CASES


def divup(n, width):
    return (n + width - 1) // width


def require(condition, why):
    if not condition:
        raise ValueError(why)


def worst_pairs(n, w, d):
    """Fewest disjoint pairs at maximum matching, circular distance <= d."""
    if d == 0:
        return 0
    components = max(1, min(w, (n - w) // d))
    return divup(w - components, 2)


def optimal_pairs(n, positions, d):
    """Maximum cardinality for one support, computed without general matching."""
    p = sorted(positions)
    cuts = [i for i, x in enumerate(p) if (x - p[i-1]) % n > d]
    if not cuts:
        return len(p) // 2
    cuts.append(cuts[0] + len(p))
    return sum((b - a) // 2 for a, b in zip(cuts, cuts[1:]))


def small_oracle():
    """Cross-check the circular component bound against exact matching."""
    cases = 0
    for n in range(2, 12):
        for d in range(n // 2 + 1):
            @lru_cache(None)
            def exact(p):
                if not p:
                    return 0
                best = exact(p[1:])
                for i in range(1, len(p)):
                    if min(p[i] - p[0], n - p[i] + p[0]) <= d:
                        best = max(best, 1 + exact(p[1:i] + p[i+1:]))
                return best

            for w in range(1, n + 1):
                worst = w
                for p in combinations(range(n), w):
                    count = exact(p)
                    require(count == optimal_pairs(n, p, d), "component cut")
                    worst = min(worst, count)
                    cases += 1
                require(worst == worst_pairs(n, w, d), "worst pairing bound")
    return cases


def same_block(n, w, supports):
    # Same destination block on both lanes. A pair must fit at *all*
    # alignments in one contiguous D-bit read (16-bit banks).
    def adjacent(p, delta):
        return sum(min(abs(a-b), n-abs(a-b)) <= delta
                   for a, b in zip(p[::2], p[1::2]))

    curve = []
    for d in (64, 128, 192, 256, 257, 384, 512):
        counts = [optimal_pairs(n, p, d) for p in supports]
        curve.append(dict(delta=d, worst_pairs=worst_pairs(n, w, d),
                          raw_order_mean=mean(adjacent(p, d) for p in supports),
                          sorted_mean=mean(adjacent(sorted(p), d) for p in supports),
                          optimal_mean=mean(counts), optimal_min=min(counts),
                          optimal_max=max(counts)))
    sweep = {}
    for D in (512, 768, 1024):
        base = w * divup(n, D-16)
        costs = []
        for width in range(1, D-15):
            d = D-15-width
            p = worst_pairs(n, w, d)
            costs.append((divup(n, width) * (w-p), width, p))
        cost, width, pairs = min(costs)
        guaranteed = min(c[0] for c in costs if c[2] > 0)
        sweep[D] = dict(single_issues=base, best_worst_issues=cost,
                        width=width, guaranteed_pairs=pairs,
                        best_with_at_least_one_pair=guaranteed)
    return dict(n=n, w=w, matching=curve, same_block_sweep=sweep)


@dataclass(frozen=True)
class Geometry:
    mode: str
    n: int
    D: int
    K: int
    W: int
    P: int
    B: int
    g: int

    def budget(self, w):
        return min(w, (w + self.B) // 2)

    def boundaries(self):
        if self.mode == "fixed":
            return [t*self.W for t in range(self.K)] + [self.n]
        return [divup(t*self.n, self.K) for t in range(self.K+1)]


def choose(n, weights, D, mode):
    # For a fixed width / block count the largest fitting power of two P
    # gives the smallest number of bins. Larger K than twice the baseline
    # cannot improve it even if every position is paired.
    candidates = []
    max_k = 2 * divup(n, D-16)
    if mode == "fixed":
        blocks = [(divup(n, w), w) for w in range(1, D-15)]
    else:
        blocks = [(k, divup(n, k)) for k in range(1, max_k+1)]
    for K, W in blocks:
        g = K*W-n if mode == "fixed" else int(n % K != 0)
        room = D-15-W-g+1
        if room < 1 or K > max_k:
            continue
        P = 1 << (room.bit_length()-1)
        candidates.append(Geometry(mode, n, D, K, W, P, divup(W, P), g))

    def score(c):
        return sum(c.K*c.budget(w) for w in weights), c.W, c.K

    return min(candidates, key=score), len(candidates)


def group(c, bounds, positions):
    """At most one pending position per bin. Complete pairs before singles."""
    pending = [None]*c.B
    result = []
    for p in positions:
        k = bisect_right(bounds, p)-1
        z, inner = divmod(p-bounds[k], c.P)
        if pending[z] is None:
            pending[z] = k, inner
        else:
            result.append((z, pending[z], (k, inner)))
            pending[z] = None
    result.extend((z, lane, None) for z, lane in enumerate(pending) if lane is not None)
    require(len(result) <= c.budget(len(positions)), "bin overflow")
    return result


def worst_support(c, bounds, w):
    """Give as many bins odd occupancy as possible, then insert full pairs."""
    slots = [[] for _ in range(c.B)]
    for p in range(c.n):
        k = bisect_right(bounds, p)-1
        slots[(p-bounds[k]) // c.P].append(p)
    odd = 2*c.budget(w)-w
    positions = [s.pop() for s in slots[:odd]]
    for s in slots:
        while len(positions) < w and len(s) >= 2:
            positions.extend((s.pop(), s.pop()))
    require(len(positions) == w and len(group(c, bounds, positions)) == c.budget(w),
            "unattained issue bound")
    return positions


def carries(c, b):
    # c_{tk} = b_t + b_k - b_{t+k}, extended by b_{u+K}=b_u+n.
    # This is tail * wrap in fixed mode, and 0 or 1 in balanced mode.
    rows = []
    for t in range(c.K):
        row = []
        for k in range(c.K):
            wrap, dest = divmod(t+k, c.K)
            carry = b[t] + b[k] - b[dest] - wrap*c.n
            require(0 <= carry <= c.g, "invalid wrap correction")
            row.append((dest, carry))
        rows.append(row)
    return rows


def validate_span(c, b, mapping):
    """Every legal position and every output block, including short blocks."""
    checked = 0
    for t, row in enumerate(mapping):
        for k, (dest, carry) in enumerate(row):
            out_len = b[dest+1]-b[dest]
            for p in range(b[k], b[k+1]):
                z, inner = divmod(p-b[k], c.P)
                start = (b[t]-z*c.P-(c.P-1+c.g)) % c.n
                shift = c.P-1+c.g-inner-carry
                if (shift < 0 or shift + out_len + start % 16 > c.D or
                        (start + shift - b[dest] + p) % c.n):
                    raise ValueError((c, t, k, p))
                checked += 1
    require(checked == c.n*c.K, "uncovered positions")
    return checked


def verify_product(c, b, mapping, positions, groups, dense):
    """Compare two independent partial result stores to direct cyclic XOR."""
    expected = 0
    for p in positions:
        expected ^= (dense << p) | (dense >> (c.n-p))
    expected &= (1 << c.n)-1
    ring = dense | (dense << c.n)
    mask = (1 << c.D)-1
    lane_mask = [(1 << (right-left))-1 for left, right in zip(b, b[1:])]
    lane0, lane1 = [0]*c.K, [0]*c.K
    for z, first, second in groups:
        anchors = b[:-1]
        offset = z*c.P + c.P-1+c.g
        for t, row in enumerate(mapping):
            start = (anchors[t]-offset) % c.n
            f = start % 16
            window = ((ring >> (start-f)) & mask) >> f
            for lane, acc in ((first, lane0), (second, lane1)):
                if lane is not None:
                    k, inner = lane
                    j, carry = row[k]
                    acc[j] ^= (window >> (c.P-1+c.g-inner-carry)) & lane_mask[j]
    actual = sum((a ^ d) << base for a, d, base in zip(lane0, lane1, b))
    require(actual == expected, "ring product mismatch")


def profile(c, weights, samples):
    b = c.boundaries()
    mapping = carries(c, b)
    checked = validate_span(c, b, mapping)
    result = []
    for w in weights:
        counts = []
        test_sets = samples[w] + [worst_support(c, b, w)]
        for case, positions in enumerate(test_sets):
            groups = group(c, b, positions)
            domain = f"reuse-check/{c.n}/{w}/{case}".encode("ascii")
            dense = int.from_bytes(shake_256(domain).digest(divup(c.n, 8)), "little")
            verify_product(c, b, mapping, positions, groups, dense & ((1 << c.n)-1))
            counts.append(len(groups))
        witness = counts.pop()
        require(witness == c.budget(w), "missing worst-case witness")
        single = divup(c.n, c.D-16)*w
        issues = c.K*c.budget(w)
        result.append(dict(w=w, samples=len(counts), min_groups=min(counts),
                           mean_groups=mean(counts), max_groups=max(counts),
                           worst_groups=witness, worst_issues=issues,
                           single_issues=single, dense_bits=issues*c.D,
                           slot_use=c.n*w/(2*c.W*issues)))
    return dict(**asdict(c), spans=checked, weights=result)


def main():
    raw = (OUT / "samples.json").read_bytes()
    samples = json.loads(raw)
    expected_keys = {(level, name, i) for level in PARAMETERS
                     for name in ("y", "r2") for i in range(CASES)}
    keys = {(s["level"], s["operand"], s["case"]) for s in samples}
    require(keys == expected_keys and len(keys) == len(samples), "sample coverage")
    for s in samples:
        n, wy, wr = PARAMETERS[s["level"]]
        w = wy if s["operand"] == "y" else wr
        pos = s["positions"]
        require((s["n"], s["w"]) == (n, w) and len(pos) == len(set(pos)) == w
                and min(pos) >= 0 and max(pos) < n, "invalid support")
    report = dict(samples_sha256=sha256(raw).hexdigest(), oracle=small_oracle(),
                  same_block=[], cross_block=[])
    for level, (n, wy, wr) in PARAMETERS.items():
        weights = wy, wr
        vectors = {w: [s["positions"] for s in samples if s["w"] == w and
                       s["level"] == level] for w in weights}
        for w in weights:
            report["same_block"].append(same_block(n, w, vectors[w]))
        for D in (1024, 768, 512):
            for mode in ("fixed", "balanced"):
                c, count = choose(n, weights, D, mode)
                row = profile(c, weights, vectors)
                row.update(level=level, candidates=count)
                report["cross_block"].append(row)
                print(level, D, mode, c.K, c.W, c.P, c.B,
                      [(r["mean_groups"], r["worst_groups"], r["worst_issues"])
                       for r in row["weights"]], flush=True)
    report["checked_spans"] = sum(row["spans"] for row in report["cross_block"])
    report["checked_products"] = sum(w["samples"]+1 for row in report["cross_block"]
                                     for w in row["weights"])
    (OUT / "samples-model.json").write_text(json.dumps(report, indent=2) + "\n")
    print("PASS", report["checked_spans"], "spans,", report["checked_products"], "products")


if __name__ == "__main__":
    main()
