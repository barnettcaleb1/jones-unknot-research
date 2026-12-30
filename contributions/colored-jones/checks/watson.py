"""Exact ordinary and doubled plat contractions for the two Watson seeds.

Run python3 checks/watson.py in the manuscript directory. Uses the integer
Laurent arithmetic and difference divisor from checks/color_ideal.py.
"""

from color_ideal import D, add, div, m, mul, phi, quo, sub


def plat(word, width):
    """Absolute bracket with both ends paired 16, 23, 45 at cable width 1 or 2."""
    cap = tuple(width * (j + 1) - 1 - k
                for j in (5, 2, 1, 4, 3, 0) for k in range(width))
    states = {cap: m()}
    for letter in word:
        i = abs(letter) - 1
        sign = 1 if letter > 0 else -1
        out = {}
        for p, v in states.items():
            out[p] = add(out.get(p, {}), mul(m(sign), v))
            x, y = p[i:i + 2]
            t = list(p)
            t[i:i + 2] = i + 1, i
            if x != i + 1:
                t[x], t[y] = y, x
            q = tuple(t)
            out[q] = add(out.get(q, {}), mul(m(-sign), v, D if x == i + 1 else m()))
        states = {p: v for p, v in out.items() if v}
    total = {}
    for p, v in states.items():
        unused = set(range(len(cap)))
        while unused:
            j = next(iter(unused))
            while j in unused:
                unused.remove(j)
                unused.remove(p[j])
                j = cap[p[j]]
            v = mul(v, D)
        total = add(total, v)
    return total


def seeds(word):
    # Both diagrams have writhe zero. The second bracket includes the
    # one-dimensional summand of the tensor square exactly once.
    cable = [2 * a + (1 if a > 0 else -1) * j
             for a in word for j in (0, -1, 1, 0)]
    v = quo(plat(word, 1), D)
    f = quo(sub(plat(cable, 2), m()), sub(mul(D, D), m()))
    assert all(a % 4 == 0 for a in [*v, *f])
    return tuple({-a // 4: c for a, c in h.items()} for h in (v, f))


def main():
    beta = [1, 1, -2, 1, -5, -5, 4, -5]
    v0, f0 = seeds(beta)
    v1, f1 = seeds([3] + beta + [-3])
    assert v0 == v1 == mul(m(-4), phi[10], phi[10])
    assert sub(f0, f1) == div
    assert sum(f0.values()) == 1 and sum(j * c for j, c in f0.items()) == 0
    assert sum(j * j * c for j, c in f0.items()) == 32
    assert [sum(c for j, c in f0.items() if j % 3 == k)
            for k in range(3)] == [113, -56, -56]
    print("Watson seeds give V=q^-4 Phi_10^2, f_1-f_0=-M, f_0(zeta_3)=169, curvature 32.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O to enable assertions")
    main()
