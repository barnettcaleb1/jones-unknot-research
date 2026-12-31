"""Six-end formal control with two coordinate conjugations. Python 3, exact arithmetic.

Check the integral matching and the marked and unmarked targets of the
single displayed construction. No topological realization is assumed.
"""
from collections import Counter


class Laurent(dict):
    def __init__(self, coefficients):
        if isinstance(coefficients, int):
            coefficients = {0: coefficients}
        super().__init__((i, a) for i, a in coefficients.items() if a)

    def __add__(self, other):
        other = Laurent(other)
        return Laurent({i: self.get(i, 0) + other.get(i, 0)
                        for i in self.keys() | other.keys()})

    __radd__ = __add__

    def __neg__(self):
        return Laurent({i: -a for i, a in self.items()})

    def __sub__(self, other):
        return self + -Laurent(other)

    def __rsub__(self, other):
        return Laurent(other) + -self

    def __mul__(self, other):
        result = Counter()
        for i, a in self.items():
            for j, b in Laurent(other).items():
                result[i + j] += a * b
        return Laurent(result)

    __rmul__ = __mul__

    def bar(self):
        return Laurent({-i: a for i, a in self.items()})

    def norm(self):
        return self * self.bar()

    def val(self, sign):
        return sum(a * sign ** (i % 2) for i, a in self.items())

    def derivative(self, sign):
        return sum(i * a * sign ** ((i - 1) % 2) for i, a in self.items())

    def at_xi(self):
        # ξ^5 = -1, ξ^4 = ξ^3 - ξ^2 + ξ - 1
        out = [0] * 5
        for i, a in self.items():
            out[i % 5] += (-1) ** ((i // 5) % 2) * a
        return tuple(out[i] - (-1) ** i * out[4] for i in range(4))

    def divide_by_one_minus_u(self):
        out = {}
        total = 0
        if self:
            for k in range(min(self), max(self) + 1):
                total += self.get(k, 0)
                out[k] = total
        assert total == 0
        return Laurent(out)


def power(k):
    return Laurent({k: 1})


L = power(1) + power(-1)
s = power(-2) + power(-1)
assert (1 - L) * s == -power(-3) - 1


def move(b, c, k, n):
    z = (s if n == 1 else power(3) * s) * (c - power(k) * b)
    return b + L * power(-k) * z, c + z


def run():
    b = [power(0)] * 3
    c = power(0)
    expected = [
        -power(2) * L * (2 + power(4)),
        power(6) * (2 + power(1)),
        -power(2) * (3 + power(2)),
    ]
    derivatives = [[0, 0, -8, -4], [0, 16, -8, -12], [-8, 16, -8, 0]]
    before_bar = [
        ((-14, 12, -1, 22), (-3, -10, -8, -7), -16, -12),
        ((-20, -5, -17, 7), (1, -13, -6, -13), 16, -4),
    ]
    words = [
        [(1, 1), (3, -1)],
        [(0, 1), (4, -1), None, (0, 1), (0, 1), (2, -1), (2, -1)],
        [(6, 1), (2, -1), None, (3, 1), (1, -1)],
    ]
    for j, word in enumerate(words):
        i = 2 - j
        for step in word:
            if step is None:
                assert (b[i].at_xi(), c.at_xi(), b[i].derivative(1),
                        c.derivative(1)) == before_bar[j-1]
                b[i] = b[i].bar()
            else:
                b[i], c = move(b[i], c, *step)
            assert sum(x.norm() for x in b) - L * c.norm() == 3 - L
        assert b[i].at_xi() == (-L * L).at_xi()
        assert c.at_xi() == expected[j].at_xi()
        assert all(q.val(e) == 1 for q in b + [c] for e in (-1, 1))
        assert all(q.derivative(-1) == 0 for q in b + [c])
        assert [x.derivative(1) for x in b + [c]] == derivatives[j]

    b = [x * power(k) for x, k in zip(b, [-5, -4, -5])]
    c = c * power(-7)
    target = [L * L, power(1) * L * L, L * L, 3 + power(2)]
    assert [x.at_xi() for x in b + [c]] == [x.at_xi() for x in target]
    assert [x.val(-1) for x in b + [c]] == [-1, 1, -1, -1]
    assert sum(x.derivative(1) for x in b) == 2 * c.derivative(1)

    # §317.6 uses A = ξ^-1, or u = ξ^-1, hence conjugate all four.
    b = [q.bar() for q in b]
    c = c.bar()
    assert [x.bar().at_xi() for x in b + [c]] == [x.at_xi() for x in target]

    # Convert each Laurent polynomial in u to one in A, u = -A^-4.
    def convert(q):
        return Laurent({-4 * i: (-1) ** (i % 2) * a for i, a in q.items()})

    # d=-A^2(1-u), d²=−(1−u)²/u.
    U = -power(1) * (1 - sum(b) + 2*c).divide_by_one_minus_u().divide_by_one_minus_u()
    P = [-power(-2) * convert((v-c).divide_by_one_minus_u()) for v in b]
    v = [convert(U)] + P + [convert(c)]
    assert [x.val(1) for x in v] == [0, 0, -1, 0, -1]
    # Order w, p_1, p_2, p_3, b.
    d = -power(2) - power(-2)

    def gram(i, j):
        if i == j:
            return d * d
        if (i in (0, 4)) == (j in (0, 4)):
            return power(0)
        return d

    def check(vec, closing):
        assert sum(gram(closing, i) * x for i, x in enumerate(vec)) == power(0)
        assert sum(gram(i, j) * x.bar() * y for i, x in enumerate(vec)
                   for j, y in enumerate(vec)) == d * d

    check(v, 0)
    def at_place(q):
        return q.bar().at_xi()  # A = ξ^-1
    expected = [power(4) - power(-4), power(2) - power(-2),
                -power(-2) + power(6) - power(10), power(2) - power(-2),
                -power(-4) - 1 + 2*power(4) - power(8)]
    assert [at_place(x * power(4)) for x in v] == [at_place(x) for x in expected]
    # M^-1 = σ_1^-1 σ_6^-1 (σ_3 σ_4)^3 σ_1^-2.
    pairs = [(2, 1, 4, 3, 6, 5), (2, 1, 6, 5, 4, 3),
             (6, 5, 4, 3, 2, 1), (4, 3, 2, 1, 6, 5), (6, 3, 2, 5, 4, 1)]
    for crossing in [-1, -1, 4, 3, 4, 3, 4, 3, -6, -1]:
        i = abs(crossing) - 1
        j = (i + 1) % 6
        sign = 1 if crossing > 0 else -1
        out = [x * power(sign) for x in v]
        for m, x in enumerate(v):
            a = list(pairs[m])
            if a[i] == j + 1:
                out[m] += x * power(-sign) * d
            else:
                k, l = a[i] - 1, a[j] - 1
                a[i], a[j], a[k], a[l] = j + 1, i + 1, l + 1, k + 1
                out[pairs.index(tuple(a))] += x * power(-sign)
        v = out
    check(v, 2)
    for q, parity in zip(v, [2, 0, 0, 0, 2]):
        assert all(i % 4 == parity for i in q)
    print("Exact formal state verified. No tangle realization inferred.")


if __name__ == '__main__':
    run()
