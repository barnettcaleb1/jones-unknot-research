"""One transfer test on the closure of (sigma_1 sigma_2)^4.
Python 3.10+, binary coefficients. Positions increase down the positive braid.
"""
from functools import cache
from itertools import combinations

word = (0, 1) * 4
n = len(word)
I = range(n)
bit = [1 << i for i in I]
# Store exponent vectors as base 16 integers; no degree exceeds twelve.
c = [1 << (4 * i) for i in I]


def members(mask):
    return (i for i in I if mask & bit[i])


def product(x, y):
    return (x & y).bit_count() & 1


def apply(rows, x):
    return sum(bit[i] for i in I if product(rows[i], x))


def interlace():
    visits = [[] for i in I]
    line = 0
    step = 0
    for lap in range(3):
        for i, j in enumerate(word):
            if line in (j, j + 1):
                visits[i].append(step)
                line = j + (1 - (line - j))
                step += 1
        assert (line == 0) == (lap == 2)
    return [sum(bit[i] for i, pair in enumerate(visits)
                if sum(a < u < b for u in pair) == 1)
            for a, b in visits]


adj = interlace()
black = sum(bit[i] for i in I if word[i] == 0)


def form(state):
    return [adj[i] ^ (state & bit[i]) for i in I]


P = form(black)
assert all(apply(P, P[i]) == P[i] for i in I)


def split(rows):
    """Columns B with B^t rows B diagonal, ones first.
    Require a nonalternating form. Our heights are positive.
    """
    def go(vectors):
        images = [apply(rows, v) for v in vectors]
        if not any(images):
            return 0, vectors
        for i, v in enumerate(vectors):
            y = images[i]
            if product(v, y):
                rem = [x ^ (v if product(x, y) else 0)
                       for j, x in enumerate(vectors) if i != j]
                if any(apply(rows, x) for x in rem) and not any(
                        product(x, apply(rows, x)) for x in rem):
                    continue
                ans = go(rem)
                if ans:
                    return 1 + ans[0], [v] + ans[1]
        # The diagonal vector might have only one basis witness.
        for i, v in enumerate(vectors):
            if product(v, images[i]):
                for j in range(len(vectors)):
                    if i != j and images[j] and not product(vectors[j], images[j]):
                        alt = vectors.copy()
                        alt[i] ^= vectors[j]
                        y = apply(rows, alt[i])
                        rem = [x ^ (alt[i] if product(x, y) else 0)
                               for k, x in enumerate(alt) if i != k]
                        if not any(product(x, apply(rows, x)) for x in rem):
                            continue
                        rank, cols = go(rem)
                        return rank + 1, [alt[i]] + cols
    r, cols = go(bit.copy())
    assert all(apply(cols, apply(rows, v)) == (bit[i] if i < r else 0)
               for i, v in enumerate(cols))
    return r, cols

def mul(a, b):
    out = set()
    for y in b:
        out.symmetric_difference_update(x + y for x in a)
    return out


def shear(f, i, j):
    """Substitute c_i -> c_i + c_j in every monomial."""
    a = c[i]
    delta = c[j] - a
    g = f.copy()
    for x in f:
        e = x // a & 15
        k = e
        while k:
            y = x + k * delta
            if y in g:
                g.remove(y)
            else:
                g.add(y)
            k = (k - 1) & e
    return g


@cache
def basis(s):
    r, cols = split(form(s))
    # Clear B by adding columns. Substitution by B is reversed.
    moves = []
    def step(i, j):
        cols[j] ^= cols[i]
        moves.append((i, j))
    for i in I:
        if not cols[i] & bit[i]:
            step(next(j for j in range(i + 1, n) if cols[j] & bit[i]), i)
        for j in I:
            if j != i and cols[j] & bit[i]:
                step(i, j)
    assert cols == bit
    return r, moves


def to_diag(s, f):
    for i, j in reversed(basis(s)[1]):
        f = shear(f, i, j)
    return f


def from_diag(s, f):
    for i, j in basis(s)[1]:
        f = shear(f, i, j)
    return f


def decompose(s, f):
    """Projection, and contracting homotopy on first nonsurvivor."""
    r = basis(s)[0]
    p = set()
    h = set()
    for x in to_diag(s, f):
        for i in I:
            e = x // c[i] & 15
            if (e == 1 if i < r else e in (0, 2)):
                continue
            if e >= 3 and e % 2 == (i < r):
                h.add(x - 3 * c[i])
            break
        else:
            p.add(x)
    return p, from_diag(s, h)


def Q(s, f):
    # Direct formula, independent of the changes of variables.
    out = set()
    for i in I:
        a = c[i]
        out.symmetric_difference_update(x + 3 * a for x in f
                                        if ((x // a) ^ (s >> i)) & 1)
        for j in members(adj[i]):
            out.symmetric_difference_update(x + a + 2 * c[j] for x in f)
    return out


def poly_sum(terms):
    out = set()
    for t in terms:
        out ^= t
    return out


def trim(f):
    return {s: a for s, a in f.items() if a}


def combine(f, g):
    return trim({s: f.get(s, set()) ^ g.get(s, set()) for s in f.keys() | g.keys()})


def edge(f):
    out = {}
    for s, a in f.items():
        for i in members(~s):
            out.setdefault(s ^ bit[i], set()).symmetric_difference_update(x + c[i] for x in a)
    return trim(out)


def solve(f):
    ans = {}
    for s, a in f.items():
        p, z = decompose(s, a)
        assert not p and Q(s, z) == a
        ans[s] = z
    return ans


def project(f):
    out = set()
    for s, a in f.items():
        p, z = decompose(s, a)
        assert from_diag(s, p) ^ Q(s, z) == a
        out.update((s, v) for v in p)
    return out

def correction():
    """Solve common quadratic interpolation exactly on this one cube."""
    terms = [0] + bit + [bit[i] | bit[j] for i, j in combinations(I, 2)]
    rows = {}
    for g in range(1 << n):
        off = apply(adj, g)
        if off & g:
            continue
        pg = apply(P, g)
        # Take state off. All indicators of the link are positive.
        lines = sum((1 + 2 * (black >> i & 1)) for i in members(pg))
        lines += sum((4 - 3 * (black >> i & 1)) for i in members(g))
        assert (lines + off.bit_count()) % 4 == 0
        k = (lines + off.bit_count()) // 4
        k += sum((P[i] & g).bit_count() // 2 for i in members(~pg))
        rel = {i for i, t in enumerate(terms) if (t & g) == t}
        b = k % 2
        while rel:
            j = max(rel)
            if j not in rows:
                rows[j] = (rel, b)
                break
            rel ^= rows[j][0]
            b ^= rows[j][1]
        else:
            assert b == 0
    sol = set()
    for j in sorted(rows):
        rel, b = rows[j]
        if (len(rel & sol) ^ b) & 1:
            sol.add(j)
    return {sum(2*c[l] for l in members(terms[j])) for j in sol
            if terms[j].bit_count() == 2}


def extra():
    g = correction()
    for row in P:
        g ^= mul({2 * c[j] for j in members(row)},
                 {c[i] + c[j] for i, j in combinations(members(row), 2)})
    return g


m = extra()


@cache
def thom(s):
    pol = [{0}, set(), set(), set(), set()]
    for i in I:
        d = black >> i & 1
        lines = ([{c[j] for j in members(P[i])}] * (1 + 2*d)
                 + [{c[i]}] * (4 - 3*d - (s >> i & 1)))
        for line in lines:
            for j in range(4, 0, -1):
                pol[j] ^= mul(line, pol[j-1])
    pol[4] ^= m
    for i in members(s):
        pol[4] ^= {4 * c[i]}  # sum of fourth powers of all characters
    return pol


def A(s, f):
    out = [f, set(), set(), set(), set()]
    for i in I:
        a = c[i]
        for k in range(4, 0, -1):
            for j in range(1, k+1):
                out[k].symmetric_difference_update(x + j*a for x in out[k-j]
                                                   if (x // a) & j == j)
        out[4].symmetric_difference_update(x + 4*a for x in f if (x // a) & 1)
    return poly_sum(mul(out[4-i], a) for i, a in enumerate(thom(s)))


def fourth(f):
    return {s: A(s, a) for s, a in f.items()}

def basis_at(height, index):
    deg = 2*n + height - 2*index
    for supp in combinations(I, height):
        s = sum(bit[i] for i in supp)
        r = basis(s)[0]
        if deg >= r and (deg-r) % 2 == 0:
            for pair in combinations(range(r, n), (deg-r)//2):
                yield (s, sum(c[:r]) + sum(2*c[i] for i in pair))


def lift(terms):
    return trim({s: from_diag(s, {y for x, y in terms if s == x}) for s, _ in terms})


def reduce_with(rows, col, vec):
    while col:
        pivot = max(col)
        if pivot not in rows:
            rows[pivot] = col, vec
            return col, vec
        col ^= rows[pivot][0]
        vec ^= rows[pivot][1]
    return col, vec


def kh(h, a):
    image = {}
    for t in basis_at(h-1, a):
        reduce_with(image, project(edge(lift({t}))), set())
    quotient = image.copy()
    nxt = {}
    for t in basis_at(h, a):
        col, vec = reduce_with(nxt, project(edge(lift({t}))), {t})
        if not col:
            reduce_with(quotient, vec, set())
    assert len(quotient) - len(image) == 1
    cycle = min((quotient[i][0] for i in quotient.keys() - image.keys()), key=len)
    assert not project(edge(lift(cycle)))
    return cycle, image


def main():
    source, _ = kh(2, 5)
    _, target = kh(4, 6)
    x0 = lift(source)
    print('source monomials', sum(map(len, x0.values())))
    x1 = solve(edge(x0))
    x2 = solve(edge(x1))
    y0 = solve(fourth(x0))
    y1 = solve(combine(fourth(x1), edge(y0)))
    z = project(combine(fourth(x2), edge(y1)))
    assert not project(edge(lift(z)))
    print('output before Kh reduction', len(z))
    # The following coordinate sums independently rule out incoming boundaries.
    C, Dp = 537989393, 34672913
    alpha = {(160, Dp)}
    beta = {(108, C), (172, C), (180, Dp), (184, Dp), (216, Dp), (232, Dp), (232, C)}
    for h, a, phi in ((2, 5, alpha), (4, 6, beta)):
        assert phi <= set(basis_at(h, a))
        for t in basis_at(h-1, a):
            assert len(phi & project(edge(lift({t})))) % 2 == 0
    assert alpha & source == {(160, Dp)}
    assert beta & z == {(184, Dp)}
    print('both non-boundary checks passed')
    result, _ = reduce_with(target, z, set())
    assert result
    print('M on the indicated groups', int(bool(result)))


if __name__ == '__main__':
    main()
