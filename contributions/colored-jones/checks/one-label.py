"""Exact control for §313. The sole input is one word of centered cup passes.

Use exponents in u = -t. Convert the relative indices of the trimmed
presentation into indices of (7) in §312. Use only that centered formula
for the actual computation. Requires Python 3.10 or later.
"""

from collections import Counter


def linear(*terms):
    out = Counter()
    for sign, first, length, poly in terms:
        for index, coefficient in poly.items():
            for exponent in range(first, first+length):
                out[exponent+index] += sign * coefficient
    return {k: v for k, v in out.items() if v}


def centered(b, c, n):
    f = linear((-1, 4*n+1, 3, b), (1, 3*n, 4, c))
    g = linear((-1, 3*n+1, 2, b), (1, 2*n, 3, c))
    for poly in f, g:
        assert sum(poly.values()) == 1
        assert sum(i*x for i, x in poly.items()) == 0
    return f, g


def summary(poly):
    return (max(poly)-min(poly), poly[min(poly)], poly[max(poly)], poly.get(max(poly)-1, 0))


word = [(2, 6), (3, 2), (2, -6), (1, -3), (1, 1), (1, -6),
        (2, 6), (2, -6), (3, -6), (1, 24), (2, 0), (1, 0)]
states = [{0: 1} for _ in range(4)]  # C first
passes = []
for i, relative in word:
    n = relative - 1 + min(states[0]) - min(states[i])
    states[i], states[0] = centered(states[i], states[0], n)
    passes.append((i, n))
print('Centered indices', passes)
rows = [summary(states[j]) for j in [1, 2, 3, 0]]
assert rows == [(59, 2, -1, -7), (59, -1, -1, -7),
                (52, -1, 1, 8), (58, 1, -1, -8)]
print('Span, low, high, next', rows)
for i, n in reversed(passes):
    states[i], states[0] = centered(states[i], states[0], -1-n)
assert states == [{0: 1}]*4
print('The inverse word returns all four entries to 1.')
