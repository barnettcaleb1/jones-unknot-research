"""Three fixed Watson pairs for the simultaneous finite-probe argument.
From the paper directory run python3 -B checks/finite_probe.py.
The integer TL contractions and exact division use no root evaluations.
"""
from color_ideal import add, div, m, mul, phi, quo, sub
from watson import seeds


def coeff(start, row):
    return {start+i: a for i, a in enumerate(row) if a}


def sym(row):
    return {j: row[abs(j)] for j in range(1-len(row), len(row)) if row[abs(j)]}


def star(a):
    return {-i: v for i, v in a.items()}


def check(a, b, divisor):
    r = sub(a, b)
    if r:
        assert mul(quo(r, divisor), divisor) == r


def main():
    c = sym([0, 1])
    t = sub(m(1), m(-1))
    cycl = {**phi, 3: coeff(0, [1, 1, 1])}
    data = {
        5: (mul(m(-4), phi[10], phi[10]), m()),
        7: (sym([9, -7, 6, -4, 2, -1]), coeff(-2, [-1, 0, 1, -1, -1, 1])),
        11: (sym([17, -15, 13, -10, 7, -4, 2, -1]),
             coeff(-7, [1, -2, -1, 2, -1, -4, 2, 2, -4, -1, 3, -2, -1, 1, 0, -1, 1]))
    }
    for d, (v, g) in data.items():
        left = [1, 1] + [-2]*((d-3)//2) + [1]
        word = left + [(-1 if j > 0 else 1)*(6-abs(j)) for j in left]
        v0, f0 = seeds(word)
        v1, f1 = seeds([3]+word+[-3])
        assert v == v0 == v1 and sub(f0, f1) == mul(div, g)
        for r in (1, 3, 4, 6):
            check(v, m(), cycl[r])
        check(v, m(0, d*d), cycl[2])
        if d == 7:
            check(v, mul(c, c), cycl[10])
            check(v, sym([5, -7]), cycl[5])
            assert sub(g, star(g)) == mul(t, sym([0, 0, 1]))
            assert add(g, star(g)) == sym([2, -1, -2, 1])
        if d == 11:
            check(v, m(), cycl[10])
            check(v, sym([7, -8]), cycl[5])
            check(g, sub(m(), m(2)), cycl[5])
            check(add(g, star(g)), sym([17, -9]), cycl[10])
            check(sub(g, star(g)), mul(t, sym([-14, 9])), cycl[10])
        print(f"D={d}: both contractions and all listed residues agree.")


if __name__ == "__main__":
    main()
