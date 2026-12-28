"""Fixed braid witnesses for Jones difference ideals. Python 3.9 or later.

Braid words in section 30, taken from the indicated Knot Atlas entries.
Signed generator indices start at one. Dictionary keys are exponents of A
until jones() converts them to exponents of q = A^-4. All divisions are
exact and require unit leading coefficient after removing Laurent shifts."""
from collections import defaultdict


def clean(a):
    return {i: v for i, v in a.items() if v}


def add(*aa):
    r = defaultdict(int)
    for a in aa:
        for i, v in a.items():
            r[i] += v
    return clean(r)


def m(i=0, c=1):
    return {i: c} if c else {}


def mul(*aa):
    ret = m()
    for a in aa:
        r = defaultdict(int)
        for i, v in ret.items():
            for j, w in a.items():
                r[i + j] += v * w
        ret = clean(r)
    return ret


def sub(a, b):
    return add(a, mul(m(0, -1), b))


def red(a):
    return mul(m(-min(a)), a) if a else {}


def quo(a, b):
    assert a and b and (abs(b[max(b)]) == 1)
    e = min(a) - min(b)
    a, b = (red(a), red(b))
    q = {}
    while a:
        i = max(a) - max(b)
        assert i >= 0, (a, b)
        g = m(i, a[max(a)] * b[max(b)])
        a = sub(a, mul(g, b))
        q = add(q, g)
    return mul(q, m(e))


D = {2: -1, -2: -1}


def close(word, n):
    """Unreduced framed bracket, including a circle value for the last loop."""
    states = {tuple(range(n, 2 * n)) + tuple(range(n)): m()}
    for b in word:
        i = n + abs(b) - 1
        s = 1 if b > 0 else -1
        out = {}
        for matching, a in states.items():
            out[matching] = add(out.get(matching, {}), mul(a, m(s)))
            x, y = matching[i:i + 2]
            p = list(matching)
            p[i], p[i + 1] = (i + 1, i)
            if x == i + 1:
                w = D
            else:
                w = m()
                p[x], p[y] = (y, x)
            q = tuple(p)
            out[q] = add(out.get(q, {}), mul(a, m(-s), w))
        states = {p: v for p, v in out.items() if v}
    ret = {}
    for p, v in states.items():
        unused = set(range(2 * n))
        while unused:
            x = next(iter(unused))
            while x in unused:
                unused.remove(x)
                unused.remove(p[x])
                x = (p[x] + n) % (2 * n)
            v = mul(v, D)
        ret = add(ret, v)
    return ret


def jones(word):
    """Check one-component closure. Return reduced V and J3 in zero framing."""
    n = max(map(abs, word)) + 1
    perm = list(range(n))
    for a in word:
        i = abs(a) - 1
        perm[i], perm[i + 1] = (perm[i + 1], perm[i])
    k = perm[0]
    for i in range(n - 1):
        assert k
        k = perm[k]
    assert k == 0
    w = sum((1 if a > 0 else -1 for a in word))
    # Replace each crossing by the exchange of two two-strand cables.
    cable = [2 * a + i * (1 if a > 0 else -1) for a in word for i in (0, -1, 1, 0)]
    v = quo(mul(m(-3 * w, (-1) ** (w % 2)), close(word, n)), D)
    # Subtract the trivial channel before dividing by the quantum dimension.
    j = quo(mul(m(-8 * w), sub(close(cable, 2 * n), m())), sub(mul(D, D), m()))
    assert all((i % 4 == 0 for i in [*v, *j]))
    return tuple(({-i // 4: c for i, c in f.items()} for f in (v, j)))


phi = {
    1: {0: -1, 1: 1},
    2: {0: 1, 1: 1},
    4: {0: 1, 2: 1},
    5: {i: 1 for i in range(5)},
    6: {0: 1, 1: -1, 2: 1},
    10: {i: (-1) ** i for i in range(5)},
}
div = mul(m(-10, -1), *[phi[i] for i in [1] * 4 + [2] * 4 + [4, 5, 6, 10]])


def main():
    a = jones([-1, 2] * 2)  # 4_1
    b = jones([-1, -1, -1, 2, -1, 2, 2, 2])  # 8_9
    c = jones([-1] * 5)  # 5_1
    d = jones([1, 1, 1, -2, -1, -1, -2, -3, 2, -3, -3])  # 10_132
    assert b[0] == mul(a[0], a[0]) and c[0] == d[0]
    x = quo(sub(b[1], mul(a[1], a[1])), div)
    y = quo(sub(d[1], c[1]), div)
    assert x == m(0, -1) and y == sub(m(-9), m(-11))
    assert a[0] == mul(m(-2), phi[10])
    print('Kwon pair gives -1. Equal HOMFLY pair gives q^-11(q^2-1).')


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Run without -O to enable assertions')
    main()
