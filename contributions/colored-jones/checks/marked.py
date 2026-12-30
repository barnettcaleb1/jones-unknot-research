"""Spin-one contraction on the invariant tensors of six sites."""
from itertools import permutations
from functools import lru_cache

def matching(a):
    return tuple(sorted(tuple(sorted(ij)) for ij in a))

R=matching([(1,2),(3,4),(5,6)])
B=matching([(2,3),(4,5),(6,1)])

def act(s,m):
    return matching((s[i],s[j]) for i,j in m)

def add(u,v,c=1):
    w=u.copy()
    for m,a in v.items():
        w[m]=w.get(m,0)+c*a
    return {m:a for m,a in w.items() if a}

def linear(f,u):
    out={}
    for m,a in u.items():
        out=add(out,f(m),a)
    return out

def memo(f):
    return lru_cache(None)(f)

def G(i,j):
    @memo
    def g(m):
        p=dict(m)
        p.update((b,a) for a,b in m)
        if p[i]==j:
            return {m:-2}
        s=list(range(7))
        s[i],s[j]=j,i
        n=matching([(i,j),(p[i],p[j])]+[ab for ab in m if i not in ab and j not in ab])
        return add({act(s,m):1},{n:1},-1)
    return g

def comm(f,g):
    return memo(lambda m:add(linear(f,g(m)),linear(g,f(m)),-1))

def alt(f):
    @memo
    def result(m):
        out={}
        for p in permutations(range(2,7)):
            s=(0,1)+p
            inv=tuple(s.index(i) for i in range(7))
            sign=(-1)**sum(i>j for k,i in enumerate(p) for j in p[k+1:])
            out=add(out,{act(s,u):n for u,n in f(act(inv,m)).items()},sign)
        return out
    return result

def close(u):
    return sum(a*3**len(set(B).intersection(m)) if m!=B else 9*a for m,a in u.items())

def seed():
    h=G(3,4)
    initial=comm(comm(G(2,3),h),G(4,5))
    return comm(comm(initial,h),h)

if __name__=='__main__':
    assert close({R:1})==1
    a=alt(seed())
    u=a(R)
    f=G(1,2)
    assert len(u)==10
    print("pairing, coefficient, contracted coefficient, after G12")
    for m,n in sorted(u.items()):
        v={m:n}
        print(m,n,close(v),close(linear(f,v)))
    assert (close(u),close(linear(f,u)))==(40,40)
    value=close(comm(a,f)(R))
    assert value==-120
    print("Marked contraction:",value)
    assert 12*(-2)**6*value==-92160


def two_spin():
    """Contract binary singlets in the ordinary representation."""
    from itertools import product
    cup = {(i, 1-i, j, 1-j, k, 1-k): (-1)**(i+j+k)
           for i, j, k in product(range(2), repeat=3)}
    cap = {w[-1:]+w[:-1]: s for w, s in cup.items()}

    def swap(j, v):
        def perm(w):
            w = list(w)
            w[0], w[j-1] = w[j-1], w[0]
            return tuple(w)
        return {perm(w): s for w, s in v.items()}

    def z(v):
        return add(swap(3, swap(4, v)), swap(4, swap(3, v)), -1)

    def pair(v):
        return sum(s * v.get(w, 0) for w, s in cap.items())

    return pair(cup), pair(add(z(swap(2, cup)), swap(2, z(cup)), -1))

if __name__ == '__main__':
    values = two_spin()
    print("Ordinary reference and bracket:", values)
    assert values == (-2, 12)
