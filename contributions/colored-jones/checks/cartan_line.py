"""A certificate excluding two Cartan inversions for the column of §320.
Only fixed scalar inequalities and the indicated linear certificates are checked.
Run with python3 -I cartan_line.py from checks/, next to partial_bar.py.
"""
from fractions import Fraction
from functools import total_ordering


@total_ordering
class E:
    """An integer a+b*phi in the real fifth cyclotomic subfield."""
    def __init__(self, a, b=0):
        self.a, self.b = (a.a, a.b) if isinstance(a, E) else (a, b)
    def __repr__(self):
        return f"({self.a},{self.b})"
    def __add__(x, y):
        y = E(y)
        return E(x.a+y.a, x.b+y.b)
    __radd__ = __add__
    def __neg__(x):
        return E(-x.a, -x.b)
    def __sub__(x, y):
        return x + -E(y)
    def __rsub__(x, y):
        return E(y) + -x
    def __mul__(x, y):
        y = E(y)
        return E(x.a*y.a+x.b*y.b, x.b*y.a+x.a*y.b+x.b*y.b)
    __rmul__ = __mul__
    def bar(x):
        return E(x.a+x.b, -x.b)
    def div(x, y):
        d = (y*y.bar()).a
        a = x*y.bar()
        if a.a % d == a.b % d == 0:
            return E(a.a//d, a.b//d)
    def __lt__(x, y):
        v = x-y
        a, b = 2*v.a+v.b, v.b
        return (a if a*a > 5*b*b else b) < 0
    def __eq__(x, y):
        v = x-y
        return v.a == v.b == 0
    def divisible(x, n):
        return x.a % n == x.b % n == 0


p = E(0, 1)
L, z = p-1, 3-p
s2 = 1288+2084*p
assert 3+7*p < 16 and 6+6*p < 16 and s2 < 4700

def valid(A):
    return 0 < A < 125 and -z.bar() <= A.bar() < 0 and \
        (not A.divisible(2) or A.divisible(4))

def triples(sign):
    r, parity = (-6-6*p, E(0)) if sign > 0 else (3+7*p, 1+p)
    possible = [E(a, b) for b in range(1, 59) for a in range(-4, b+1)
                if valid(E(a, b))]
    for A in possible:
        for B in possible:
            S = A+B
            if A > B or S >= 125 or not (S-parity).divisible(2):
                continue
            n = (S-r)*(S-r)+s2
            if 2*B*(S-r) > n:
                continue
            C = n.div(4*A*B)
            if C is None or C < p*p or not 0 < C.bar() < 1:
                continue
            defect = z*(C-1)-r
            if defect >= 0 and defect.bar() <= 0:
                yield A, B, C


def dot(v, w):
    return sum(a*b for a,b in zip(v,w))

def matvec(M, v):
    return [dot(m,v) for m in M]

def inv(M):
    n = len(M)
    rows = [[Fraction(t) for t in row] + [int(i == j) for j in range(n)]
            for i,row in enumerate(M)]
    for i in range(n):
        j = next(k for k in range(i,n) if rows[k][i])
        rows[i], rows[j] = rows[j], rows[i]
        rows[i] = [v/rows[i][i] for v in rows[i]]
        for j in range(n):
            if j != i and rows[j][i]:
                rows[j] = [a-rows[j][i]*b for a,b in zip(rows[j],rows[i])]
    return [row[n:] for row in rows]

def real(x):
    return [x.a, 0, -x.b, -x.b]

eta = [[int(i == j) for j in range(4)] for i in range(4)] + [[-1]*4]

def times_eta(v, k):
    return [sum(c*eta[(i+k)%5][j] for i,c in enumerate(v)) for j in range(4)]

def gram(i, j):
    a, k = divmod(i,4)
    b, l = divmod(j,4)
    if a == b:
        v = real(z)
    elif (a in (0,4)) == (b in (0,4)):
        v = eta[0]
    else:
        v = [-1,1,0,0] if a in (0,4) else [-2,-1,-1,-1]
    return times_eta(v, l-k)

G = [[gram(i,j) for j in range(20)] for i in range(20)]
M = [[dot(row,[4,-1,-1,-1]) for row in Gi] for Gi in G]
assert M == list(map(list,zip(*M)))

def pairing_rows(v):
    return [[sum(c*Gi[j][k] for c,Gi in zip(v,G)) for j in range(20)]
            for k in range(4)]

x = [143,186,69,-46, 31,115,136,64, 69,144,121,32, 53,107,86,20, 73,72,-2,-47]
y = [1,0,-1,0, 1,1,0,0, 1,2,1,0, 1,1,0,0, 1,0,-2,-1]
def check_inputs():
    # Perform the three rows, then specialize the column in the scaled basis.
    from pathlib import Path
    import runpy
    lib = runpy.run_path(str(Path(__file__).with_name('partial_bar.py')))
    U, move = lib['power'], lib['move']
    def specialize(q):
        return [sum(c*eta[i%5][j] for i,c in q.items()) for j in range(4)]
    b, c = [U(0)]*3, U(0)
    for i,word in enumerate([[(1,1),(3,-1)],
                             [(0,1),(4,-1),None,(0,1),(0,1),(2,-1),(2,-1)],
                             [(6,1),(2,-1),None,(3,1),(1,-1)]]):
        for step in word:
            if step is None:
                b[2-i] = b[2-i].bar()
            else:
                b[2-i], c = move(b[2-i], c, *step)
    b = [(q*U(k)).bar() for q,k in zip(b, [-5,-4,-5])]
    c = (c*U(-7)).bar()
    v = [-U(1)*(1-sum(b)+2*c).divide_by_one_minus_u().divide_by_one_minus_u()]
    v += [(c-q).divide_by_one_minus_u() for q in b]+[c]
    assert sum(map(specialize,v),[]) == x
    v = [1-U(2),1+U(1),U(1)-U(-1)-U(-2),1+U(1),-U(2)+U(1)+2+U(-1)]
    assert sum(map(specialize,v),[]) == y

    # Explicit descent to b at u of order five, with tracked labels.
    a = b + [c]
    for i, k in [(1,4),(2,4),(1,2),(2,0),(1,1),(2,1),(2,0),
                 (1,1),(2,4),(2,3),(2,2),(2,1),(1,2),(3,2)]:
        q, c, l = a[i-1], a[3], lib['L']
        a[i-1] = -(1+l)*q + l*(1+U(-1))*U(k)*c
        a[3] = -(1+U(1))*U(-k)*q + (1+l)*c
    assert list(map(specialize,a)) == [specialize(U(n)) for n in [3,4,2,2]]

    # The divided fifth power on three consecutive strands is -R_e.
    # Compute the twist directly on the five columns.
    ell = U(1)+U(-1)
    d0 = 2-ell
    q = 2+ell
    e = [q*(1-U(1)),q,U(0),q,q*(1-U(1))]
    en = sum(map(specialize,e),[])
    assert matvec(pairing_rows(en),en) == real(-L)
    def cross(v,j):
        # (target index, coefficient) of the reconnection term,
        # using -1 as a marker for an already matched pair.
        lut = ((-1,-1,0,0,1), (3,4,4,-1,-1))
        out = v.copy()
        for i,k in enumerate(lut[j]):
            if k == -1:
                out[i] += (U(1)-1)*v[i]
            else:
                out[k] += (1 if i in (0,4) else -U(1))*v[i]
        return out
    for i in range(5):
        unit = [int(j==i)*U(0) for j in range(5)]
        col = unit
        for _ in range(15):
            col = cross(cross(col,1),0)
        # <e,P_2>=-L and <e,other>=0 in this basis.
        expect = [(2*a if i==2 else 0)-b for a,b in zip(e,unit)]
        assert list(map(specialize,col)) == list(map(specialize,expect))

    # Verify both gamma values and all real scalar inputs to the cutoff.
    phi = 1+ell
    alpha = 3+7*phi-(40+64*phi)*U(1)
    assert specialize(alpha) == matvec(pairing_rows(y),x)
    for sign, r, parity in [(1, -6-6*p, E(0)),(-1,3+7*p,1+p)]:
        twice = sign*alpha-d0
        assert specialize(twice+twice.bar()) == real(4*r)
        assert specialize(twice*twice.bar()) == real(4*(r*r+s2))
        assert all((j-2*k)%4 == 0 for j,k in zip(specialize(twice),real(parity)))
assert matvec(pairing_rows(x),x) == matvec(pairing_rows(y),y) == real(z)
assert matvec(pairing_rows(y),x) == [-61,-104,-71,-7]

# Integral linear functionals on D. Each accepted obstruction is a strict
# lower bound for the distance to the affine lattice in a single direction.
rows = [
    [1,0,-1,1, -2,0,0,0, 0,-1,1,0, 0,1,-2,2, 0,0,-1,-1],
    [1,0,-2,0, -1,1,1,0, 0,-1,0,1, -1,0,-1,2, -2,0,2,0],
    [1,0,0,-2, -1,0,1,1, 0,0,-1,1, 0,-1,0,0, -1,-2,1,2],
    [0,-1,0,0, 0,1,-1,1, -1,0,1,0, 1,-2,2,0, 0,1,-1,1],
]

def halves(a):
    assert all(v%2 == 0 for v in a)
    return [v//2 for v in a]

def check(sign):
    t = halves([sign*a-b for a,b in zip(x,y)])
    F = pairing_rows(y) + pairing_rows(t)
    block = [m+list(f) for m,f in zip(M,zip(*F))] + [f+[0]*8 for f in F]
    H = inv(block)
    q = [dot(row,matvec(H,row+[0]*8)[:20]) for row in rows]
    assert min(q) > 0
    def verify(A,B):
        g = matvec(pairing_rows(t),y)
        h = real(A) + halves([v-c for v,c in zip(real(B-A),g)])
        D = matvec(H,[0]*20+h)[:20]
        radius2 = -2*(2*A.a+A.b)-dot(D,matvec(M,D))
        valid_rows = []
        for i, row in enumerate(rows):
            d = dot(row,D)
            if (d-round(d))**2 > radius2*q[i]:
                valid_rows.append(i+1)
        assert valid_rows
        return valid_rows[0]
    count = 0
    for A,B,C in triples(sign):
        print(sign,A,B,C,verify(A,B),verify(B,A))
        count += 1
    assert count == (5 if sign > 0 else 2)

if __name__ == '__main__':
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    check_inputs()
    check(1)
    check(-1)
