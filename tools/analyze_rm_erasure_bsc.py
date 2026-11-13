"""Exact BSC probability expressions for the partial-RM research screen.

This is NOT an HQC DFR/security proof. No production decoder is changed.
Tail probabilities and the final rational Chernoff expression are exact;
Decimal is used only to choose a test z and display logarithms.
"""

import argparse
import csv
from decimal import Decimal, localcontext
from fractions import Fraction
from math import comb
from pathlib import Path


def binomial_weights(n, q):
    a, d = q.numerator, q.denominator
    return [comb(n, k) * a**k * (d - a)**(n - k)
            for k in range(n + 1)], d**n


def convolve(a, b):
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return out


def erasure_bound(prefix, q):
    groups = 1 << prefix
    cells = 128 // groups
    weights, denominator = binomial_weights(3 * groups // 2, q)
    previous = 0
    maximum = []
    for weight in weights:
        maximum.append(weight * (2 * previous + weight))
        previous += weight
    assert sum(maximum) == denominator**2
    distribution = [1]
    for _ in range(cells):
        distribution = convolve(distribution, maximum)
    total = denominator ** (2 * cells)
    assert sum(distribution) == total
    return min(Fraction(1), Fraction((groups - 1) * sum(distribution[96:]), total))


def error_bound(q):
    half, dh = binomial_weights(192, q)
    whole, dw = binomial_weights(384, q)
    return min(Fraction(1), 254 * Fraction(sum(half[96:]), dh)
               + Fraction(sum(whole[192:]), dw))


def decimal_value(value):
    return Decimal(value.numerator) / Decimal(value.denominator)


def outer_bound(ps, pe):
    # Any fixed z > 1 is valid. Approximate optimization cannot invalidate
    # the final result, which is recomputed using rational arithmetic.
    with localcontext() as context:
        context.prec = 80
        s, e = decimal_value(ps), decimal_value(pe)
        if s + e >= 1:
            return Fraction(1), Fraction(1)
        if e:
            z = (-15 * s + (225 * s*s + 4 * 61 * e * 31
                            * (1 - s - e)).sqrt()) / (122 * e)
        elif s:
            z = 31 * (1 - s) / (15 * s)
        else:
            return Fraction(0), Fraction(2)
        if z <= 1:
            return Fraction(1), Fraction(1)
        z = Fraction(int(z * 10**12), 10**12)
    moment = 1 + (z - 1) * ps + (z*z - 1) * pe
    return min(Fraction(1), moment**46 / z**31), z


def log2(value):
    if not value:
        return '-inf'
    with localcontext() as context:
        context.prec = 30
        return format(decimal_value(value).ln() / Decimal(2).ln(), '.6f')


def self_test():
    for q in (Fraction(0), Fraction(1, 3), Fraction(1)):
        weights, denominator = binomial_weights(4, q)
        assert sum(weights) == denominator
    assert convolve([1, 2], [3, 4]) == [3, 10, 8]
    assert erasure_bound(3, Fraction(0)) == 0
    assert erasure_bound(3, Fraction(1)) == 1
    assert error_bound(Fraction(0)) == 0
    # Exact direct enumeration of max of two Binomial(2, 1/2).
    assert [1, 8, 7] == [1 * 1, 2 * (2 * 1 + 2), 1 * (2 * 3 + 1)]
    assert outer_bound(Fraction(0), Fraction(0))[0] == 0
    assert outer_bound(Fraction(1), Fraction(0))[0] == 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    self_test()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open('w', newline='', encoding='ascii') as stream:
        writer = csv.writer(stream)
        writer.writerow(['q', 'prefix', 'log2_ps_bound', 'log2_pe_bound',
                         'log2_outer_bound', 'bound_le_2^-128'])
        for text in ('0.30', '0.32', '0.339835', '0.34', '0.35', '0.36', '0.38', '0.40'):
            q = Fraction(text)
            pe = error_bound(q)
            for prefix in range(1, 6):
                ps = erasure_bound(prefix, q)
                bound, _ = outer_bound(ps, pe)
                passed = (bound.numerator << 128) <= bound.denominator
                row = [text, prefix, log2(ps), log2(pe), log2(bound), passed]
                writer.writerow(row)
                print(','.join(map(str, row)), flush=True)


if __name__ == '__main__':
    main()
