"""Exact certificates for the six-end incidence theorem. Python 3.

The first calculation tests six polynomials on a continuous cube by
integer coefficients, with no sampling. The second computes the image of
one Laurent column at u = exp(pi i / 3) by five planar matchings. It uses
no hyperbolic geometry and does not certify the monodromy argument.
"""
from math import comb

class P(dict):
    """Sparse polynomial in the three unit-interval parameters."""

    def __init__(self, d):
        if isinstance(d, int):
            d = {(0, 0, 0): d}
        super().__init__(d)

    def __add__(self, y):
        z = P(self)
        y = P(y)
        for k, v in y.items():
            z[k] = z.get(k, 0) + v
        return z
    __radd__ = __add__

    def __mul__(self, y):
        z = P({})
        y = P(y)
        for (a, b, c), v in self.items():
            for (d, e, f), w in y.items():
                k = (a + d, b + e, c + f)
                z[k] = z.get(k, 0) + v * w
        return z
    __rmul__ = __mul__

    def __neg__(self):
        return self * -1

    def __sub__(self, y):
        return self + -y

    def __rsub__(self, y):
        return -self + y

    def __pow__(self, n):
        return 1 if n == 0 else self * self ** (n - 1)

def verify(H):
    """Convert to unnormalized Bernstein coefficients one axis at a time."""
    d = [max((k[i] for k in H)) for i in range(3)]
    C = H
    for i in range(3):
        U = P({})
        for k, v in C.items():
            if v:
                for j in range(k[i], d[i] + 1):
                    h = k[:i] + (j,) + k[i + 1:]
                    U[h] = U.get(h, 0) + v * comb(d[i] - k[i], j - k[i])
        C = U
    assert len(C) == (d[0] + 1) * (d[1] + 1) * (d[2] + 1) and min(C.values()) > 0
    return (tuple(d), min(C.values()))

def forms(i):
    """x,X,y are scaled by 12. The squared heights are scaled by 576."""
    p = P({(1, 0, 0): 1})
    z = P({(0, 1, 0): 1})
    t = P({(0, 0, 1): 1})
    x = p * p * (3 + z * z)
    X = [x, x + 12 - 12 * p, x + 12 - 6 * p - 6 * p * z][i]
    y = x * t
    h = 12 * (3 - p * z) ** 2 if i < 2 else 3 * (6 - 3 * p + p * z) ** 2
    m = (X + y) ** 2 + h
    w = 4 * X * y
    L = (m - w) * (576 + m) + 48 * w * (X + y)
    D = L ** 2 - 2304 * m ** 3
    return (576 - m, D)

class E(tuple):
    """A pair (a,b) represents a+b*u, with u squared equal to u-1."""

    def __new__(cls, a=0, b=0):
        if isinstance(a, tuple):
            return tuple.__new__(cls, a)
        return tuple.__new__(cls, (a, b))

    def __mul__(self, b):
        x, y = self
        m, n = E(b)
        return E(x * m - y * n, x * n + y * m + y * n)
    __rmul__ = __mul__

    def __add__(self, b):
        x, y = self
        m, n = E(b)
        return E(x + m, y + n)
    __radd__ = __add__

    def __neg__(self):
        x, y = self
        return E(-x, -y)

    def __sub__(self, b):
        return self + -E(b)

    def __rsub__(self, b):
        return E(b) + -self

    def bar(self):
        x, y = self
        return E(x + y, -y)

    def __pow__(self, k):
        if k < 0:
            return self.bar() ** (-k)
        return E(1) if not k else self * self ** (k - 1)
u = E(0, 1)
v = u.bar()

def state(z):
    m = [0] * 6
    for c, d in zip(z[0::2], z[1::2]):
        a, b = (int(c) - 1, int(d) - 1)
        m[a] = b
        m[b] = a
    return m
w, p1, p2, p3, bl = states = [state(q) for q in ['123456', '123645', '163425', '142356', '162345']]

def cup(m, i):
    m = m[:]
    i = (i - 1) % 6
    j = (i + 1) % 6
    a, b = (m[i], m[j])
    m[a], m[b], m[i], m[j] = (b, a, j, i)
    return m

def trans(s, g):
    """Apply a braid rightmost first. Each crossing has loop value one."""
    for k in g[::-1]:
        A = v if k > 0 else u
        r = [x * A for x in s]
        for j, (m, x) in enumerate(zip(states, s)):
            r[states.index(cup(m, abs(k)))] += x * A.bar()
        s = r
    return s

def perm(g):
    return [trans([E(i == j) for i in range(5)], g).index(E(1)) for j in range(5)]
delta = sum((list(range(1, l + 1)) for l in range(5, 0, -1)), [])
cyc = [1, 2, 3, 4, 5]

def inv(g):
    return [-k for k in g[::-1]]

def count(idx, k):
    return [idx if k >= 0 else -idx] * abs(k)

def mat(z):
    B = [x + z[4] for x in z[1:4]] + [z[4]]
    assert sum(z) == E(1)
    return B

def raw(t):
    B = t[:3]
    c = t[-1]
    return [1 - sum(B) + 2 * c] + [x - c for x in B] + [c]

def formal():
    """The three words, partial conjugations, phases and final conjugation of §320."""
    B = [E(1)] * 3
    c = E(1)
    for i, steps in [(2, [1, -3]), (1, [0, -4, None, 0, 0, -2, -2]), (0, [6, -2, None, 3, -1])]:
        for k in steps:
            if k is None:
                B[i] = B[i].bar()
                continue
            m = abs(k)
            s = (v ** 2 + v) * (1 if k >= 0 else -1)
            b = B[i]
            B[i] = (1 - s) * b + s * v ** m * c
            c = -s * u ** m * b + (1 + s) * c
    return [(u ** k * b).bar() for k, b in zip([-5, -4, -5, -7], B + [c])]

def diag(e):
    a, b, c, y = e
    assert a + b + c == 2 * y
    return count(1, a - y) + count(3, b - y) + count(5, c - y)

def Q(i, k):
    """A cup pass with the interchange undone, conjugated by phases."""
    q = delta + cyc * 2 + [2, 1, -3, -2]
    P = cyc * (2 * (i - 1))
    D = diag([k, -k, 0, 0])
    return P + D + q + inv(D) + inv(P)

def R(i, k):
    return count([None, 4, 6, 2][i], k)

def check():
    if not __debug__:
        raise RuntimeError("Run with Python assertions enabled")
    for i, minimum in enumerate([432, 324, 324]):
        low, high = map(verify, forms(i))
        assert low == ((4, 4, 2), minimum)
        assert high == ((16, 16, 8), 80805888)
        print("Cube", i, low, high)

    # The full transformations on the five basis vectors are permutations.
    for word, image in [(delta, [0, 3, 2, 1, 4]), (cyc, [4, 3, 1, 2, 0])]:
        for j, k in enumerate(image):
            assert trans([E(i == j) for i in range(5)], word) == [
                E(i == k) for i in range(5)]
    B = formal()
    assert B == [(-626, 1463), (-123, -22), (-2, -1), (-1194, -155)]
    column = raw(B)
    print("Input", B)
    for i, k in [(1,5), (1,0), (1,5), (2,1), (2,2), (2,3), (1,1), (1,2), (1,3)]:
        column = trans(column, Q(i, k))
    assert mat(column) == [(13,-28), (-15,5), (-2,-1), (-15,32)]
    print("After passes", mat(column))
    for phases, j, n in [([3,5,-8,0],3,3), ([0,2,-2,0],3,4), ([2,-2,0,0],2,5)]:
        column = trans(column, R(j, n) + diag(phases))
    a, b, c, y = mat(column)
    assert mat(column) == [(-1,-1), (0,0), (4,-2), (0,0)]
    assert b == y and y - a*c == E(6)
    print("Final", mat(column), "defect", y - a*c)


if __name__ == "__main__":
    check()
