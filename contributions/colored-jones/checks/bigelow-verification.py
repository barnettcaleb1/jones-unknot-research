"""One-word check, independent of bigelow-cut.py. Python 3, no imports beyond stdlib.

Compose from TOP to BOTTOM.  The generator is A I + A^(-1) E.
Use two spins +,- encoded by 0,1.  The cup tensor has entries
C[01]=A, C[10]=-A^-1, others zero.  Cap D=-C.  Matrix products
CD=DC=Id give straightening and contraction gives -A^2-A^-2.
Thus E=C D^T (flattening the pairs) is the Temperley-Lieb generator.

On three spins the all-plus entry is exactly the I coefficient.
If zero, only E1,E2,E1 E2,E2 E1 can contribute. The trace on spins
of weight +1 (one minus sign) is then the annular coefficient of z:
the four traces are d,d,1,1 respectively, as are those closures.
A disk through one strand would factor this block through weight +1
on ONE spin, hence force all 2x2 minors to vanish. See Section 154(5).
"""
from collections import defaultdict

# Bigelow, Geometry & Topology 3 (1999), p.403, displayed B5 commutator.
# https://arxiv.org/pdf/math/9904100#page=7  (literal expansion has 122 letters).
def inverse(w):
    return [-i for i in reversed(w)]

p = [-3, 2, 1, 1, 2, 4, 4, 4, 3, 2]
q = [-4, 3, 2, -1, -1, 2, 1, 1, 2, 2, 1, 4, 4, 4, 4, 4]
a = inverse(p) + [4] + p
b = inverse(q) + [4, 3, 2, 1, 1, 2, 3, 4] + q
beta = a + b + inverse(a) + inverse(b)
middle = beta + [2] + inverse(beta)
prefix = [1, 2]

def follow(w, strands):
    s = list(strands)
    writhe = 0
    for k in w:
        j = abs(k)
        writhe += (1 if k > 0 else -1)*s[j-1]*s[j]
        s[j-1], s[j] = s[j], s[j-1]
    return s, writhe

# Read pairs at the two ends after inserting 45 and contracting 12.
# Prefix sends strands 123 into order 231. The smooth case pairs 23
# at both ends and the actual case pairs top 12 and bottom 23.
# With the middle crossing smoothed straight, beta cancels its inverse.
# Strand 1 passes OVER both legs of the 23 bend, removed by RII.
# What remains is E2, closing in the solid torus to a core and a
# separated trivial circle. Undo the smoothing by a half-twisted band
# on distinct components. The movie starts at the core and has just
# one birth and one saddle, hence is a ribbon concordance in the torus.
assert len(beta) == 122
assert follow(beta, range(1, 6))[0] == list(range(1, 6))
assert follow(prefix, [1, 2, 3])[0] == [2, 3, 1]
assert follow(middle, [2, 3, 1, 4, 5])[0] == [2, 1, 3, 4, 5]
seam = [1, -1, 1]
out, w1 = follow(prefix, seam)
out, w2 = follow(middle, out + [-1, 1])
assert out[0] == -out[1] and out[2:] == seam and w1 + w2 == 1
assert sum(seam) == 1

C = {(0, 1): (1, 1), (1, 0): (-1, -1)}  # exponent, coefficient

def braid(w, state):
    # Sparse entries indexed by (spin tuple, Laurent exponent).
    for k in w:
        j, sign = abs(k)-1, (1 if k > 0 else -1)
        new = defaultdict(int)
        for (s, e), v in state.items():
            new[s, e+sign] += v
            if s[j] != s[j+1]:
                h, u = C[s[j:j+2]]
                for pair, (l, r) in C.items():
                    new[s[:j]+pair+s[j+2:], e-sign+h+l] -= v*u*r
        state = {key: v for key, v in new.items() if v}
    return state

def column(s):
    top = braid(prefix, {(s, 0): 1})
    five = {(u+pair, e+h): v*r for (u, e), v in top.items()
            for pair, (h, r) in C.items()}
    result = defaultdict(lambda: defaultdict(int))
    for (u, e), v in braid(middle, five).items():
        if u[0] != u[1]:
            h, r = C[u[:2]]
            result[u[2:]][e+h] -= v*r
    return {w: {k: n for k, n in row.items() if n}
            for w, row in result.items() if any(row.values())}

assert not column((0, 0, 0))
basis = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
M = [column(s) for s in basis]
def entry(i, j):
    return M[j].get(basis[i], {})

minor = defaultdict(int)
for i, j, sgn in [(0, 1, 1), (1, 0, -1)]:
    for k, x in entry(0, i).items():
        for l, y in entry(1, j).items():
            minor[k+l] += sgn*x*y
minor = {k: v for k, v in minor.items() if v}
assert (min(minor), minor[min(minor)], max(minor), minor[max(minor)]) == (-362,-3,342,2)
print('Nonzero minor in A, extreme terms', [(k,minor[k]) for k in (min(minor),max(minor))])

trace = defaultdict(int)
for j in range(3):
    for k, v in entry(j, j).items():
        trace[k] += v
# Writhe +1: divide trace by -A^3.  Jones variable t=A^-4.
assert all((3-k)%4 == 0 for k, v in trace.items() if v)
F = {(3-k)//4: -v for k, v in trace.items() if v}
assert sum(F.values()) == 1 and sum(k*v for k, v in F.items()) == 0
assert sum((-1 if k%2 else 1)*v for k, v in F.items()) == 1
assert max(F)-min(F) == 123
assert (min(F), F[min(F)], max(F), F[max(F)]) == (-61,-1,62,-2)
print('F in t, extreme terms', [(k,F[k]) for k in (min(F), max(F))])
print('F coefficients in ascending order', [F.get(k,0) for k in range(min(F), max(F)+1)])
