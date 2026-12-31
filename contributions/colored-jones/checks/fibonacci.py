"""Check a marked presentation, inequalities and trace lists for six Fibonacci labels.

Rational intervals with outward square roots. No diagrams are searched.
"""
from fractions import Fraction as Q
from itertools import combinations_with_replacement
from math import isqrt


# Direct marked-trace calculation in the five planar matchings.
def matching(s):
    return tuple(sorted(tuple(sorted(map(int, s[i:i+2]))) for i in (0, 2, 4)))


w, p1, p2, p3, b = map(matching, ('123456', '123645', '162534', '142356', '162345'))


def act(word):
    vec = {(p2, 0): 1}
    for letter in reversed(word):
        d = 1 if letter > 0 else -1
        i = abs(letter)
        j = i % 6 + 1
        pair = tuple(sorted((i, j)))
        out = {}

        def add(key, coeff):
            out[key] = out.get(key, 0) + coeff

        for (m, a), n in vec.items():
            add((m, a+d), n)
            if pair in m:
                for shift in (-2, 2):
                    add((m, a-d+shift), -n)
            else:
                keep = [xy for xy in m if i not in xy and j not in xy]
                other = tuple(sorted(set(range(1, 7)) - set(keep[0]) - {i, j}))
                add((tuple(sorted([pair, other] + keep)), a-d), n)
        vec = {key: n for key, n in out.items() if n}
    return vec


M = [1, 1] + [-4, -3]*3 + [6, 1]
assert act(M) == {(w, 0): 1}
T = act(M + [1, 2]*4)
assert T == {(w, 4): 1, (w, -4): -1, (p1, 2): 1, (p1, -2): -1,
             (p2, -2): -1, (p2, 6): 1, (p2, 10): -1,
             (p3, 2): 1, (p3, -2): -1,
             (b, -4): -1, (b, 0): -1, (b, 4): 2, (b, 8): -1}
closing = {}
for (m, a), n in T.items():
    multiplicities = {0: 1} if m == b else {-2: -1, 2: -1}
    if m == w:
        multiplicities = {-4: 1, 0: 2, 4: 1}
    for shift, mult in multiplicities.items():
        closing[a+shift] = closing.get(a+shift, 0) + n*mult
assert {a: n for a, n in closing.items() if n} == {-8: -1, 4: 1, 12: 1}
print("The marked braid gives the stated Laurent vector and closing row.")


class Interval:
    def __init__(self, a, b=None):
        self.a = Q(a)
        self.b = Q(a if b is None else b)
        assert self.a <= self.b

    def __neg__(self):
        return Interval(-self.b, -self.a)

    def __add__(self, other):
        y = interval(other)
        return Interval(self.a + y.a, self.b + y.b)

    __radd__ = __add__

    def __sub__(self, other):
        return self + (-interval(other))

    def __rsub__(self, other):
        return interval(other) + (-self)

    def __mul__(self, other):
        v = interval(other)
        p = [x*y for x in (self.a, self.b) for y in (v.a, v.b)]
        return Interval(min(p), max(p))

    __rmul__ = __mul__

    def __truediv__(self, other):
        v = interval(other)
        assert v.a > 0
        return self * Interval(1/v.b, 1/v.a)

    def __rtruediv__(self, other):
        return interval(other) / self

    def __pow__(self, n):
        assert n >= 0
        return Interval(1) if n == 0 else self * self**(n-1)

    def __lt__(self, other):
        y = interval(other)
        if self.b < y.a:
            return True
        assert self.a >= y.b, "unresolved comparison"
        return False

    def __gt__(self, other):
        return interval(other) < self


def interval(x):
    return x if isinstance(x, Interval) else Interval(x)


def root(x):
    v = interval(x)
    k = 10**16
    assert v.a >= 0
    return Interval(Q(isqrt((v.a*k*k)//1), k), Q(1+isqrt((v.b*k*k)//1), k))


p = (1+root(5))/2
cosine, sine = root(2+p)/2, (p-1)/2
R = root(1-1/p**4)
K = 2*p*root(p)
assert K*cosine > '3.91487' and R**2 > '.854'
assert 2*Q('.787')*cosine > R*(1+Q('.787')**2)
assert root((3+p)/p) > '1.689'
assert K > '4.116'


def g(t, k):
    return root(Q('2.619')+Q('1.619')*t**2-k*t)


for l, r, k in [('0.57', '.672', '3.914'), ('.672', '.68', '3.98'),
                ('.68', '.72', '4.025'), ('.72', '.787', '4.09')]:
    l, r, k = map(Q, (l, r, k))
    if l > Q('.57'):
        d = R*(l+1/l)/2
        assert cosine < d < 1
        assert K*(cosine*d+sine*root(1-d**2)) > k
    assert k**2 < 4*Q('2.619')*Q('1.619')
    for t in (l, r):
        if r <= Q('.68'):
            assert t+root(1+Q('.854')*Q('.16')**2-2*t*t)-Q('.16') > g(t, k)
        else:
            for h in map(Q, ('.148', '.31')):
                assert Q('.689')*h+root(1-t*t-2*h*h) > g(t, k)
print("Continuous bounds passed")


# c = |C|^2 and the three b_i = |B_i|^2.
def lengths():
    for k in range(1, 7):
        for m in range(k % 2, 15, 2):
            b = (2+5*k+m*root(5))/2
            a = 2+5*k-b
            if p < b < '29.3' and 0 < a < 2+p:
                yield b, a


vals = list(lengths())
assert len(vals) == 8
kept = []
for indices in combinations_with_replacement(range(len(vals)), 3):
    if sum(vals[i][1] for i in indices) > 2+p:
        continue
    c = (sum(vals[i][0] for i in indices)-3+p)/p
    h = 1/root(c)
    j, k, t = [root(vals[i][0]/(p*c)) for i in indices]
    if h < '.16' or t > '.68':
        continue
    name = ''.join(map(str, indices))
    kept.append(name)
    coef = Q('3.98' if t > '.672' else '3.91487')
    gap = (j+k-h)**2 - Q('2.618034') - Q('1.618034')*t*t + coef*t
    assert j+k > h
    if name == '011':
        assert gap + (Q('4.116')-coef)*t > 0
    elif name != '111':
        assert gap > '.0002'
print("Cup traces:", *kept)
assert kept == '011 111 112 122 144 177 244 444 445 447'.split()


# D=p(3+eta)-p^2. Test the ten possible phases of B_2.
def co(k):
    j = k % 10
    return [1, p/2, (p-1)/2, (1-p)/2, -p/2, -1][min(j, 10-j)]


q = 3*p-p**2
d2 = q*q+p*p+2*q*p*co(2)
for k in range(10):
    gap = (d2-1)**2 - 4*p**3*(d2+1-2*q*co(k)-2*p*co(k-2))
    assert (gap > 0) == (k == 1)
print("Residual phase: xi")


# Height comparison with any star of lower line w.
C2 = 7+3*p
assert root(p**3/C2) < '.598'
assert root(C2)/p**3 < '0.82'
assert Q(5, 2)-p > '0.88'


def transverse():
    for k in range(1, 33):
        for m in range(k % 2, 74, 2):
            a = (5*k+m*root(5))/2
            b = a-5*k
            if 0 < b < 1 and a < Q('12.7')**2:
                yield k, a, b


rows = list(transverse())
for k in (2, 3):
    possible = []
    for I in combinations_with_replacement(rows, k):
        if sum(r[2] for r in I) > 1:
            continue
        x = root(1+sum(r[1] for r in I))
        if x > ('6.6' if k == 2 else '12.7'):
            continue
        if x-Q('.598')*sum(root(r[1]) for r in I) > 1:
            continue
        possible.append(tuple(r[0] for r in I))
        if k == 3:
            b, c, t = [root(r[1])/x for r in I]
            assert b+c > g(t, Q('3.914'))
    print("Star traces before the disk and phase tests:", *possible)
    assert possible == [(3, 3)] if k == 2 else len(possible) == 10
