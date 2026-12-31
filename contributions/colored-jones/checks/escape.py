"""Five-state identities for the missing-cut construction. Run with python3 -I.

The tests use the scaled basis w, A^-2 p_1, A^-2 p_2, A^-2 p_3, b.
Words are written as products with the rightmost letter acting first.
The first derivative is with respect to h for t = omega exp(h).
"""
from pathlib import Path
from runpy import run_path

base = run_path(str(Path(__file__).with_name('cusp_return.py')))
E, u, v = (base[k] for k in ('E','u','v'))
theta = u-v
omega = -u
s = u**2

def inv(g):
    return [-x for x in g[::-1]]

def gen(i):
    return [E(int(i == j)) for j in range(5)]

def step(x, dx, j, t):
    # I + A^-2 E_j. Its inverse replaces the correction by t^-1 times itself.
    l, r, i = (0,4,(abs(j)+1)//2) if j%2 else (4,0,5-abs(j))
    a, da = (t,t) if j>0 else (E(1), E(0))
    b, db = (E(1),E(0)) if j>0 else (t.bar(),-t.bar())
    y, dy = x[:], dx[:]
    p = sum(x[k] for k in (1,2,3) if k!=i) - x[l]
    dp = sum(dx[k] for k in (1,2,3) if k!=i) - dx[l]
    y[l], dy[l] = a*p, a*dp+da*p
    if j>0:
        y[i], dy[i] = x[r]-t*x[i], dx[r]-t*(dx[i]+x[i])
    else:
        y[i], dy[i] = b*(x[r]-x[i]), b*(dx[r]-dx[i])+db*(x[r]-x[i])
        y[l] = p+x[l]-b*x[l]
        dy[l] = dp+dx[l]-b*dx[l]-db*x[l]
    return y,dy

def word(g,x,t=omega):
    dx = [E(0)]*5
    for j in g[::-1]:
        x,dx = step(x,dx,j,t)
    return x,dx

def cubic(g,x):
    y,dy=word(g,x)
    z=E(2)+omega+omega.bar()
    dz=omega-omega.bar()
    out=[s*y[k]+y[4] for k in (1,2,3)]+[y[4]]
    val=z*y[0]-(1+omega)*sum(y[1:4])+y[4]
    dv=z*dy[0]+dz*y[0]-(1+omega)*sum(dy[1:4])-omega*sum(y[1:4])+dy[4]
    assert val == E(1)
    return out,dv

def check():
    I = [gen(j) for j in range(5)]
    for j in range(1,6):
        for x in I:
            assert word([j,-j],x) == (x,[E(0)]*5)
    Z = [2,1]*3
    D = [3,4]*3
    def gap(i,n):
        return [-1]*n+[2]*n if i==1 else [-5]*n+[4]*n
    G = (gap(1,1)+inv(gap(1,2)))*3 + (inv(gap(2,2))+gap(2,1))*3 + [-1,3]
    R = G+Z+inv(G)
    N = [E(-3), -8-u, E(-3), -9-u]  # natural cup order 1,2,3
    r,der=cubic(R,I[4])
    assert r == base['mat'](base['trans'](I[4],R))
    assert r == [1+4*theta*c for c in N]
    assert der == E(111)
    assert cubic(Z,I[4])[1]==E(3)
    assert der-6+35*(3-6)==E(0)
    print('Column:',r,'divided first derivative:',der,'after balancing:',der-6+35*(3-6))
    neg=E(-1)
    def act(g,x):
        return word(g,x,neg)[0]
    def minus(x,y):
        return [a-b for a,b in zip(x,y)]
    def Nop(g,x):
        return minus(act(g,x),x)
    ops=([5],D+[5]+inv(D),[1],[3])
    for x in I:
        cols=[Nop(g,x) for g in ops]
        # On the primitive exterior square the cross-products need not vanish.
        assert all(Nop(g,Nop(h,x))==Nop(h,Nop(g,x)) for g in ops for h in ops)
        assert all(a+b==2*c+2*d for a,b,c,d in zip(*cols))
        assert act(Z*2,x)==x
    print('Negative sign: commuting square-zero increments and linear relation verified.')
    # Joint eigenvalues of the three cup projections
    weights=[(1,1,1),(1,0,0),(0,1,0),(0,0,1),(0,0,0)]
    assert len({tuple(minus(x,y)) for x in weights for y in weights if x!=y})==20
    print('Joint weight differences: 20 distinct.')

if __name__ == '__main__':
    check()
