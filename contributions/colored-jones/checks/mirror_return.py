"""Local Eisenstein inequality in the reflection descent, using only integers.

This checks the pair of inequalities at a putative positive minimum below 20.
There are no braid or knot inputs.  Coefficients are in the basis 1,u, where
u^2 = u-1.  Run with python3 -I checks/mirror_return.py from the paper.
"""
from math import isqrt
from pathlib import Path
from runpy import run_path

lib = run_path(str(Path(__file__).with_name('cusp_return.py')))
E, u, v = (lib[k] for k in ('E', 'u', 'v'))
units = [u**j for j in range(6)]


def norm(z):
    a, b = z
    return a*a + a*b + b*b


def disk(bound):
    # 4 norm(a+bu) = (2a+b)^2 + 3 b^2, and symmetrically.
    cap = isqrt(4*bound//3)
    return [E(a,b) for b in range(-cap,cap+1) for a in range(-cap,cap+1)
            if 0 < norm(E(a,b)) <= bound]


def verify():
    R = 20
    points = disk(3*R*R)
    sectors = {}
    for a in points:
        if a[0] > 0 and a[1] >= 0:
            sectors.setdefault(norm(a), []).append(a)
    heights = 0
    pairs = 0
    for r in points:
        L = norm(r)
        # Simultaneous rotation and conjugation put r in this sector.
        if not (3 <= L < R*R and r[0] >= r[1] >= 0):
            continue
        heights += 1
        for H in points:
            # H = r z.  The u coefficient of H bar(r) controls Im z.
            k = norm(H+r)-norm(H)-L
            if 3*k < 4*L or k >= 3*L or abs((H*r.bar())[1]) > L:
                continue
            M = min(norm(H+e*r) for e in (u,v))-L
            assert M >= 0
            for Y in sectors:
                X = k+2-Y
                if 3*(Y-2) < 2*L or Y > X or X not in sectors:
                    continue
                gap = X*Y-L*(L+1)
                if gap >= 0 and gap*gap >= 4*L**3:
                    continue
                if (M+X)**2 < 3*X*(M+L):
                    continue

                def admissible(Z):
                    return [a for a in sectors[Z] if all(
                        norm(H+e*r-g*a) >= L for e in (u,v) for g in units)]

                for a in admissible(Y):
                    for b in admissible(X):
                        pairs += 1
                        # Independent horizontal rotations leave a free unit.
                        for f in units:
                            if norm(a*b+f*r) < L*L:
                                raise AssertionError((r,H,a,b,f))
    print('Height representatives', heights, 'before final unit test', pairs)
    assert heights > 0 and pairs > 0
    print('No positive minimum with 3 <= squared height < 400.')


def check_fixed():
    """Moments in q at 1, with the target in order 1,3,2,4."""
    B = run_path(str(Path(__file__).with_name('fixed.py')))['target']()
    moments = [[sum(c*k**j for k,c in p.items()) for p in B]
               for j in range(6)]
    assert moments[:5] == [[1]*4, [0]*4, [0]*4, [1088640,0,0,544320],
                           [513838080,0,0,256919040]]
    assert sum(moments[5][:3])-2*moments[5][3] == 10886400
    print('Fixed column moments through the needed fifth-order combination verified.')


if __name__ == '__main__':
    verify()
    check_fixed()
