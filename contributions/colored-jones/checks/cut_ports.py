"""The one tetrahedral control in §308.5. Run python3 -B checks/cut_ports.py.
The first two edge weights are indeterminates. We compute their four
coefficients from the graph definition, before combining parallel edges.
This does not check the geometric argument about the prescribed sphere.
"""
from itertools import product
from color_ideal import add, m, mul, sub

edges = [(1, 2), (3, 4), (1, 3), (1, 4), (2, 3), (2, 4)]
length = [50, -41, 6, -5, -5, 4]
Q = {0: 2, 1: -1, -1: -1}
w = [sub(m(n), m()) for n in length]


def components(chosen):
    label = [0, 1, 2, 3, 4]
    for (i, j), use in zip(edges, chosen):
        if use:
            label = [label[i] if k == label[j] else k for k in label]
    return len(set(label[1:]))


def check():
    odd = [n % 2 for n in length]
    assert sum(odd) == 3 and components(odd) == 1
    determinant = 0
    coefficient = {(i, j): {} for i in (0, 1) for j in (0, 1)}
    for state in product((0, 1), repeat=6):
        c = components(state)
        if c == 1 and sum(state) == 3:
            weight = 1
            for n, use in zip(length, state):
                if use:
                    weight *= n
            determinant += weight
        term = mul(*([Q] * (c-1)), *(w[k] for k in range(2, 6) if state[k]))
        key = state[:2]
        coefficient[key] = add(coefficient[key], term)
    assert determinant == 1
    assert all(coefficient[key] == Q for key in [(1, 0), (0, 1), (1, 1)])
    cycle = add(mul(*(add(Q, v) for v in w[2:])),
                mul(sub(Q, m()), *w[2:]))
    assert mul(Q, coefficient[0, 0]) == cycle
    qf = add(cycle, mul(Q, Q, sub(m(length[0]+length[1]), m())))
    assert (min(qf), max(qf)) == (-12, 12)
    assert qf[-12] == qf[12] == 1
    print("Tetrahedron: tree sum 1, three symbolic coefficients Q, span(QF) 24.")


if __name__ == "__main__":
    check()
