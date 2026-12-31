"""Fixed six-end target. Run with python3 -I. No braid search.

For the compensating word record signed pair counts and the first
derivative at a primitive sixth root. These are additive on the words
used. The table specifies powers of conjugates of Y in product order.
"""
from itertools import combinations
from pathlib import Path
from runpy import run_path

lib = run_path(str(Path(__file__).with_name('escape.py')))
word, cubic, gen, inv, E, u, theta = (lib[k] for k in
    'word cubic gen inv E u theta'.split())

TABLE = """11 0
-20 2
22 4
-26 12
-4 22
19 32
24 42
1 34
11 44
16 54
7 112
27 312
2 412
-2 122
-2 322
3 422
-5 332
-2 432
-9 442
9 542
9 234
-34 334
-7 534
-14 544
8 554
1 1112
-2 2112
-8 4112
-16 4312
6 4412
9 5412
2 3122
-6 4322
15 3422
9 1234"""


def data(g):
    positions = list(range(6))
    pairs = dict.fromkeys(combinations(range(6), 2), 0)
    for j in g:
        i = abs(j)-1
        pair = tuple(sorted(positions[i:i+2]))
        pairs[pair] += 1 if j > 0 else -1
        positions[i:i+2] = positions[i:i+2][::-1]
    assert positions == list(range(6))
    out = list(pairs.values())
    for k in range(5):
        c, dc = word(g, gen(k), u)
        assert c == gen(k)
        out.extend(r for z in dc for r in z)
        c1,dc1 = word(g, gen(k), E(1))
        assert c1 == gen(k)
        out.extend(r for z in dc1 for r in z)
        assert word(g, gen(k), E(-1))[0] == gen(k)
    return out


def check_seed():
    a = [-1,-2,1,1]
    ap = [-4,-4,5,4]
    g = a*36 + ap*36
    z1 = [2,3]*3
    w = g + z1*4 + inv(g) + inv(z1)*4
    D = 36
    n = [D+1, D*D+D, D, D*D+D+1]
    target = [1 + 4*D*(1-D)*theta*j for j in n]
    assert not any(data(w))
    col, first = cubic(w,gen(4))
    assert col == target and first == E(3*4*D*D*(D*D-1))
    T = [3,4]*3
    Y = [5]*6 + T + [5]*6 + inv(T) + [-1]*12 + [-3]*12
    Z = [2,1]*3
    # Z^108 followed by the product in the table.
    values = [54*x for x in data(Z*2)]
    exp = 0
    for row in TABLE.splitlines():
        k, label = row.split()
        h = [] if label == '0' else list(map(int,label))
        term = h + Y + inv(h)
        values = [x+int(k)*y for x,y in zip(values,data(term))]
        exp += int(k)*sum(1 if j>0 else -1 for j in term)
    assert not any(values) and exp == -6*108
    assert cubic(Z,gen(4))[1] == E(3)
    turns = 4*D*D*(D*D-1)//108
    assert first + turns*(3*108 + exp) == E(0)
    print('Braid column in natural order', col)
    print('Initial derivative', first, 'compensator exponent', turns)
    print('Pair counts, both signs and sixth-root matrix jets verified.')

class Poly(dict):
    """Laurent polynomials in q=-t."""
    def __init__(self,x=0):
        if isinstance(x,int):
            x = {0:x}
        super().__init__({i:c for i,c in x.items() if c})

    def __add__(self,b):
        z = Poly(self)
        for k,c in Poly(b).items():
            z[k] = z.get(k,0)+c
        return Poly(z)
    __radd__ = __add__

    def __neg__(self):
        return Poly({k:-c for k,c in self.items()})

    def __sub__(self,b):
        return self + -b

    def __rsub__(self,b):
        return -self+b

    def __mul__(self,b):
        z = {}
        for i,c in self.items():
            for j,d in Poly(b).items():
                z[i+j] = z.get(i+j,0)+c*d
        return Poly(z)
    __rmul__ = __mul__

    def bar(self):
        return Poly({-i:c for i,c in self.items()})

    def at(self,x,derivative=False):
        return sum((c*(k if derivative else 1)*x**k
                    for k,c in self.items()),E(0))

def power(k):
    return Poly({k:1})

q = power(1)
L = q+q.bar()


def apply(x,ops):
    # A list in product order. Here positions are i,j,k,4.
    x = x[:]
    for cmd,i,a in reversed(ops):
        j = 1-i
        if cmd == 'phase':
            b = a
            x[i] *= power(b)
            x[2] *= power(b)
            x[3] *= power(b)
        elif cmd == 'reflect':
            x[i] *= power(-a)
            x[2] *= power(a-2)
            x[3] *= power(-1)
            def swap():
                x[i],x[3] = (-(1+L)*x[i]+L*(1+q.bar())*x[3],
                             -(1+q)*x[i]+(1+L)*x[3])
            swap()
            x[i],x[j] = power(3)*x[i].bar(),power(-3)*x[j].bar()
            swap()
            x[i] *= power(a)
            x[2] *= power(2-a)
            x[3] *= q
        elif cmd == 'twist':
            c = power(-2)*(1+q)
            if a < 0:
                c = c.bar()
            for _ in range(abs(a)):
                r = c*(x[3]-x[i])
                x[i] += L*r
                x[3] += r
        else:
            raise ValueError(cmd)
    return x


def reverse(ops):
    return [(c,i,a if c=='reflect' else -a) for c,i,a in ops[::-1]]


def translation():
    ops = []
    for i,steps in [(0,(0,1,2)), (1,(2,1,0))]:
        def block(a):
            t,r = ('twist',2,2), ('reflect',i,a)
            return [t,r]+reverse([t])+reverse([r])
        for k in steps:
            d = [('phase',i,k)]
            ops += d+block(1)+reverse(block(2))+reverse(d)
    return ops


def target():
    U = translation()
    right = [('twist',0,-70)]
    return apply([Poly(1)]*4, U+right+reverse(U)+reverse(right))


def check_formal():
    U = translation()
    for j in range(4):
        for k in (0,1):
            x = [power(k) if i==j else Poly() for i in range(4)]
            r = apply(x,U)
            a,b,c,d = [f.at(u) for f in x]
            s = 36*(c-d)
            h = 36*(a+b-s)
            assert [f.at(u) for f in r] == [a-s,b-s,c+h,d+h]
    B = target()
    assert sum(f*f.bar() for f in B[:3])-L*B[3]*B[3].bar() == 3-L
    for x in (E(1),E(-1),u**2):
        for f in B:
            assert f.at(x)==E(1) and f.at(x,True)==E(0)
    N = [37,36,1332,1333]
    assert [f.at(u) for f in B] == [1-5040*theta*j for j in N]
    print('Formal support intervals in order 1,3,2,4:',
          [(min(f),max(f)) for f in B])
    print('Translation, integrality, norm and common cubic column verified.')

if __name__ == '__main__':
    check_seed()
    check_formal()
