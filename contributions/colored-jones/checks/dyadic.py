"""Two channel calculations for the Eliahou--Fromentin insertion.

No diagram enumeration. Ordinary pairs use Laurent polynomials in A.
Spin one uses one finite extension to certify generic nonvanishing.
"""
from math import factorial
from collections import Counter


def add(*args):
    out = Counter()
    for arg in args:
        out.update(arg)
    return {i: v for i, v in out.items() if v}


def mul(f, g):
    return add(*({i+j: v*w} for i, v in f.items() for j, w in g.items()))


def horizontal(u, v):
    a, b = u
    c, d = v
    return mul(a, c), add(mul(a, d), mul(b, c), mul({2:-1, -2:-1}, mul(b,d)))


def vertical(u, v):
    return horizontal(u[::-1], v[::-1])[::-1]


def mirror(u):
    return tuple({-i: v for i, v in f.items()} for f in u)


def t10(x, plus, stack, neg):
    two = plus(x, x)
    half = stack(x, x)
    neg3 = plus(plus(neg, neg), neg)
    return stack(plus(stack(plus(half, x), two), neg3), two)


ordinary = t10(({1: 1}, {-1: 1}), horizontal, vertical, ({-1: 1}, {1: 1}))
f, g = horizontal(ordinary, mirror(ordinary))
assert f == {0:25, **{e*4*j: v for j,v in
                      enumerate([-18,6,6,-12,10,-6,2],1) for e in [-1,1]}}
assert g == {e*(4*j-2): v for j,v in
             enumerate([12,-30,36,-30,18,-8,2],1) for e in [-1,1]}
for poly, expected, at8 in [(f, [1,0,0,0,16384], {0:1}), (g, [0,0,0,0,8192], {})]:
    assert add(*({i%4: (-1 if (i//4)%2 else 1)*v} for i,v in poly.items())) == at8
    for j, c in enumerate(expected):
        assert sum(v*i**j for i,v in poly.items()) == factorial(j)*c
s = {4: 1, -4: 1}
delta = {2: -1, -2: -1}
s2 = add(s, {0: -2})
H = mul(mul({0: 2}, mul(s, mul(s, s))), mul(add(s, {0: -1}), mul(s2, s2)))
assert g == mul({2: 1, -2: 1}, H)
assert add(f, mul(delta, g)) == {0: 1}
assert 16384 - 2*8192 == 0
assert 16384 + 8192 == 96*4**4
print("Ordinary pair at eighth root (1,0), fourth coefficient per insertion 96")


# In the next calculation a bit in position j denotes the coefficient of q^j.
# The defining polynomial is q^7 + q + 1.
def times(x, y):
    out = 0
    while y:
        if y & 1:
            out ^= x
        y >>= 1
        x <<= 1
        if x & 128:
            x ^= 131
    return out


def power(a, n):
    assert a
    if n < 0:
        n %= 127
    b = 1
    while n:
        if n & 1:
            b = times(a, b)
        n >>= 1
        a = times(a, a)
    return b


assert power(2, 128) == 2   # no F2 roots and 7 prime
q = 2
qi = power(q, -1)
d = q ^ qi ^ 1
f = times(d, d) ^ d ^ 1


def C(v):
    a,b,c = v
    z = times(a ^ times(d,b) ^ times(f,c), power(d,-1))
    w = times(z ^ a, power(1 ^ d,-1))
    return z, b ^ w, c ^ w


def prod(a,b):
    return tuple(times(x,y) for x,y in zip(a,b))


def rotated(a,b):
    return C(prod(C(a),C(b)))


def tr(v):
    a,b,c = v
    return a ^ b ^ c


def chi(v):
    return times(tr(v), tr(tuple(power(x,-1) for x in v))) ^ 1


X = (times(q,q),q,qi)
Xi = (times(qi,qi),qi,q)
e = (1,1,1)
assert C(X) == Xi and C(Xi) == X
assert C(prod(X,X)) != prod(Xi,Xi)
U = t10(X, prod, rotated, Xi)
Ui = t10(Xi, prod, rotated, X)
D = prod(U,Ui)
assert (U,Ui,D) == ((16,91,51),(121,113,82),(1,27,55))
assert (chi(prod(D,X)),chi(prod(D,Xi))) == (15,77)
columns = [prod(X,C(prod(Xi,C(v)))) for v in [(1,0,0),(0,1,0),(0,0,1)]]
trP = tr(tuple(w[i] for i,w in enumerate(columns)))
assert trP == 95
print("Spin one eigenvalues",D,"adjoint traces",chi(prod(D,X)),chi(prod(D,Xi)),
      "closure trace",trP)
