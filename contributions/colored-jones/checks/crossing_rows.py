"""One control for section 326. Run python3 -I checks/crossing_rows.py.

At t = 4, use the five matchings of six endpoints. The computation uses
negative braid crossings and follows the pairings directly. It does not
use the triple projectors or assume the spin lemma. A nonzero minor at
one regular parameter gives a lower bound on the generic rank.
"""
from fractions import Fraction as F

t, d = F(4), F(-5, 2)
# Entries are zero-based partners. Crossing and triple labels below are one-based.
w = (1, 0, 3, 2, 5, 4)
b = (5, 2, 1, 4, 3, 0)
basis = (w, b, (3, 2, 1, 0, 5, 4), (1, 0, 5, 4, 3, 2), (5, 4, 3, 2, 1, 0))


def add(x, y, a=1):
    z = x.copy()
    for r, c in y.items():
        z[r] = z.get(r, 0) + a*c
    return {r: c for r, c in z.items() if c}


def turn(j, x):
    i = j - 1
    z = {}
    for r, c in x.items():
        y = list(r)
        if r[i] == i + 1:
            c *= d
        else:
            y[r[i]], y[r[i+1]] = r[i+1], r[i]
            y[i], y[i+1] = i+1, i
        assert tuple(y) in basis
        z = add(z, {tuple(y): c})
    return z


def close(x):
    result = F(0)
    for r, c in x.items():
        seen = set()
        loops = 0
        for i in range(6):
            if i in seen:
                continue
            loops += 1
            while i not in seen:
                seen.update([i, r[i]])
                i = b[r[i]]
        result += c * d**(loops-1)
    return result


def crossing(j, x, u=t):
    # Multiply the negative crossing by -A^-3, making its cup eigenvalue 1.
    # Replacing t by 1/t gives the inverse crossing with the same convention.
    return add({r: -u*c for r, c in x.items()}, turn(j, x), (1+u)/d)


def move(word, x):
    for j in reversed(word):
        for _ in range(6):
            x = crossing(j, crossing(j+1, x))
        # Twelve factors of -A^-3 give A^-36. Writhe needs A^-12.
        x = {r: c/t**6 for r, c in x.items()}
    return x


def test(x, u=t):
    return close(crossing(5, crossing(5, x, u), u))


def det(rows):
    if len(rows) == 1:
        return rows[0][0]
    return sum((-1)**i * a * det([r[:i]+r[i+1:] for r in rows[1:]])
               for i, a in enumerate(rows[0]))


W = [(), (3,), (3, 2), (3, 2, 1)]
S = [(), (3,), (2,), (1, 2)]


def differences(x):
    return [[test(move(u+v+(3,), x)) - test(move(u+v, x)) for v in S] for u in W]


def verify():
    states = [{p: F(1)} for p in basis]
    rows = [[close(x) for x in states]]
    rows += [[test(move(u, x)) for x in states] for u in W]
    assert det(rows) == F(85212450941584336166671875, 2)
    plain = states[0]
    assert all(move((j,), plain) == plain for j in range(1, 5))
    assert not any(any(row) for row in differences(plain))
    y = crossing(2, crossing(2, plain))
    assert close(y) == test(y) == 1
    assert test(move((3,), y), 1/t) == 1+(2-t-1/t)*(t+1/t)*(t**6-1)
    matrix = differences(y)
    assert det(matrix) == 0
    minor = det([[row[i] for i in (0, 2, 3)] for row in matrix[:3]])
    assert minor == -235694250283516254254273148900000000
    print("Five independent rows. Same unknot, ranks zero and three at t = 4.")


if __name__ == "__main__":
    verify()
