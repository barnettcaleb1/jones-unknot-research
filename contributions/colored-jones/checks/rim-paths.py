"""One six-end control for section 301. Standard library only.

Read a word in time order. Compute paths without logarithms and Jones
coefficients without spin tensors. The binary ring in the proof is the
reduction of the integral squarefree ring used here.
"""
from collections import Counter, defaultdict

def inverse(word):
    return [-c for c in reversed(word)]

def localized(labels, twist):
    order = list(range(6))
    route = []
    for target, label in enumerate(labels):
        j = order.index(label)
        while j > target:
            route.append(j)
            order[j-1], order[j] = order[j], order[j-1]
            j -= 1
    return route + twist + inverse(route)

def commutator(i, j, k):
    z = localized([2*i, 2*i+1, 2*j], [1, 2]*6)
    a = localized([2*i, 2*k], [1, 1])
    return z + a + inverse(z) + inverse(a)

word = commutator(1, 0, 2) + commutator(1, 2, 0)
cups = (1, 0, 3, 2, 5, 4)

# A site displacement is 1 + sign*s_a. A term records the row and
# the set of variables in the squarefree monomial as a bit mask.
def shift(v, label, power=1, difference=False):
    a, parity = divmod(label, 2)
    out = Counter() if difference else v.copy()
    for (row, mask), n in v.items():
        if mask & (1 << a) == 0:
            out[row, mask | (1 << a)] += (-1)**parity * power * n
    return out

def plus(v, w):
    u = v.copy()
    u.update(w)
    return u

def paths():
    order = list(range(6))
    v = []
    for a in range(3):
        # Incoming words x_a, x_a^{-1}
        v.extend([Counter({(a, 0): 1}), Counter({(a, 0): -1, (a, 1 << a): 1})])
    for c in word:
        i = abs(c)-1
        a, b = order[i:i+2]
        x, y = v[i:i+2]
        if c > 0:
            v[i:i+2] = plus(shift(y, a), shift(x, b, -1, True)), x
        else:
            v[i:i+2] = y, shift(plus(x, shift(y, a, 1, True)), b, -1)
        order[i:i+2] = b, a
    assert order == list(range(6))
    full = {}
    for j in range(3):
        rim = plus(v[2*j], shift(v[2*j+1], 2*j))
        for (row, mask), n in rim.items():
            assert not n or mask & (1 << row)
            if n % 2:
                full[row, j, mask] = 1
    assert full == {(0, 1, 7): 1, (0, 2, 7): 1, (2, 1, 7): 1, (2, 0, 7): 1}
    print("Reduced integral paths vanish. Full binary (row, column, mask)", sorted(full))

# q=-A^-2. Use d=q+q^-1, T=1-q e and T^-1=1-q^-1 e.
def bracket():
    state = {(cups, 0): 1}
    for c in word:
        i = abs(c)-1
        j, power = i+1, 1 if c > 0 else -1
        nxt = Counter(state)
        for (p, h), n in state.items():
            a, b = p[i], p[j]
            if a == j:
                for r in (-1, 1):
                    nxt[p, h+power+r] -= n
            else:
                u = list(p)
                u[a], u[b], u[i], u[j] = b, a, j, i
                nxt[tuple(u), h+power] -= n
        state = {k:n for k,n in nxt.items() if n}
    at_i, jets = Counter(), defaultdict(lambda: [0,0,0])
    for (p, h), n in state.items():
        at_i[p, h % 2] += n * (-1)**((h % 4)//2)
        for j, v in enumerate([1, h, h*(h-1)//2]):
            jets[p][j] += n*v
    assert {p:v for p,v in at_i.items() if v} == {(cups, 0): 1}
    assert jets[cups][0] == 1
    assert all(p == cups or a[:2] == [0,0] for p,a in jets.items())
    defect = [(p,a[2]) for p,a in jets.items() if p != cups and a[2]]
    assert defect
    print("Off-cup quadratic coefficients at q=1", sorted(defect))

if __name__ == "__main__":
    paths()
    bracket()
