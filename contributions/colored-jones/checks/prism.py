"""Two overpass choices on a single shadow from section 308.7.

Check the predicted one-component circuit, the interlacement matrix, and
rank six using one fixed pair of exterior bases. Check that the same
shadow can carry different knot determinants. No diagram search.
"""
from fractions import Fraction

# Vertices 0..4 on the inner pentagon, 5..9 on the outer one.
# For a positive traversal around the center the rays at an
# inner vertex meet the outward spoke first, then the two rim
# neighbors in forward and backward order. Reverse that order
# on the outer ring.
V = range(10)
E = [f"{letter}{i}" for letter in "ULS" for i in range(5)]
ends, dual = {}, {}
rot = {}
for i in range(5):
    j = (i + 1) % 5
    k = (i - 1) % 5
    ends[f"U{i}"] = i, j
    ends[f"L{i}"] = 5+i, 5+j
    ends[f"S{i}"] = i, 5+i
    # The dual vertices are the five squares and two pentagonal faces.
    dual[f"U{i}"] = i, 5
    dual[f"L{i}"] = i, 6
    dual[f"S{i}"] = k, i
    rot[i] = [5+i, j, k]
    rot[5+i] = [i, 5+k, 5+j]

label = {frozenset(ends[e]): e for e in E}
word, orientations = [], []
start = 0, 1, 1
a, b, s = start
for _ in range(30):
    word.append(label[frozenset([a,b])])
    orientations.append(s)
    # Follow opposite strands at the edge midpoint.
    a, b, s = b, rot[b][(rot[b].index(a)+s) % 3], -s
assert (a,b,s) == start
assert all(word.count(e) == 2 for e in E)
def between(e):
    i = word.index(e)
    return word[i+1:word.index(e, i+1)]

assert all(len(between(e)) % 2 == 0 for e in E)
G = {e: {f: between(e).count(f) % 2 for f in E} for e in E}

def rank2(rows):
    base = {}
    for v in rows:
        while v:
            j = v.bit_length()-1
            if j not in base:
                base[j] = v
                break
            v ^= base[j]
    return len(base)

def bits(row):
    return sum(bit << j for j,bit in enumerate(row))

# The projection equals the identity on cuts of the dual.
# It kills the cuts of the prism. The diagonal is forced by the
# first identity evaluated at an incident dual vertex.
for e in E:
    v = dual[e][0]
    G[e][e] = 1 ^ (sum(G[e][f] for f in E if v in dual[f]) % 2)
    for v in range(7):
        assert sum(G[e][f] for f in E if v in dual[f]) % 2 == int(v in dual[e])
    for v in V:
        assert sum(G[e][f] for f in E if v in ends[f]) % 2 == 0
assert rank2(bits(G[e][f] for f in E) for e in E) == 6
left = "U1 U3 L3 S1 S4 L2".split()
star = {"U4","U0","S0"}
right = sorted(set(E) - star - set(left))
assert len(right) == 6
assert rank2(bits(G[e][f] for f in right) for e in left) == 6
assert all(sum(G[e][f] for f in star) % 2 == 0 for e in E if e not in star)

# Binary corner extension before and after toggling this star.
def border(toggle):
    return rank2(bits(G[e][f] ^ int(toggle and e in star and f in star)
                      for f in right + ["S0"]) for e in left + ["U0"])
assert (border(False), border(True)) == (6,7)

def determinant(signs):
    a = [[Fraction(0) for _ in V] for _ in V]
    for e in E:
        i, j = ends[e]
        a[i][i] += signs[e]
        a[j][j] += signs[e]
        a[i][j] -= signs[e]
        a[j][i] -= signs[e]
    value = 1
    for j in range(9):
        p = next(i for i in range(j,9) if a[i][j])
        a[j], a[p] = a[p], a[j]
        value *= a[j][j]
        for i in range(j+1,9):
            c = a[i][j] / a[j][j]
            for k in range(j,9):
                a[i][k] -= c*a[j][k]
    return abs(value)

# At the two ends of an edge, taking the same cyclic turn picks
# opposite corners of the medial crossing. Thus s labels the strand
# relative to the black checkerboard regions, up to global convention.
# Its values on the two visits differ because their indices have odd gap.
# Taking the first over everywhere gives the descending diagram.
# Taking the same local diagonal everywhere gives the alternating one.
descending = {e: orientations[word.index(e)] for e in E}
assert determinant(descending) == 1
assert determinant(dict.fromkeys(E, 1)) == 1805
print("Visits:", " ".join(word))
print("Descending Tait signs in U,L,S order:", "".join("+" if descending[e] > 0 else "-" for e in E))
print("Border ranks 6 and 7. Determinants 1 and 1805.")
