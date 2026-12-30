"""Check the four color-three channels for the Bigelow knot pattern."""
from collections import defaultdict
from itertools import product
from functools import lru_cache
from sys import argv
p, A = map(int, argv[1:]) if len(argv)>1 else (101,2)
def a(n): return pow(A,n,p)
def inverse(w): return [-i for i in reversed(w)]
u = [-3,2,1,1,2,4,4,4,3,2]
v = [-4,3,2,-1,-1,2,1,1,2,2,1,4,4,4,4,4]
x = inverse(u)+[4]+u
y = inverse(v)+[4,3,2,1,1,2,3,4]+v
beta = x+y+inverse(x)+inverse(y)
middle = beta+[2]+inverse(beta)
C = {(0,1): A, (1,0): -a(-1)}
d = (-a(2)-a(-2))%p
def basis(i):
    return ({(0,0):1}, {(0,1):1,(1,0):a(2)}, {(1,1):1})[i]
def lift(*args):
    ans = {():1}
    for b in args:
        ans = {l+r:v*w%p for l,v in ans.items() for r,w in b.items()}
    return ans
def project(s):
    pair = s[:2]
    return (1 if pair != (1,0) else a(2)) * (pow(1+a(4),-1,p) if sum(pair)==1 else 1) % p
def apply(state,j,trans):
    out = defaultdict(int)
    for key,v in state.items():
        for t,w in trans(key[j:j+2]).items():
            out[key[:j]+t+key[j+2:]] += v*w
    return {t:v%p for t,v in out.items() if v%p}
@lru_cache(None)
def R(i,j,eps):
    state = lift(basis(i),basis(j))
    for h in (1,0,2,1):
        def cross(s):
            out = defaultdict(int)
            out[s] += a(eps)
            for t,w in C.items(): out[t] -= a(-eps)*w*C.get(s,0)
            return out
        state = apply(state,h,cross)
    small = {(sum(t[:2]),sum(t[2:])):v for t,v in state.items() if t[:2] != (1,0) and t[2:] != (1,0)}
    assert {k:v*w%p for t,v in small.items() for k,w in lift(*(basis(i) for i in t)).items()} == state
    return small
def braid(state,w):
    for k in w:
        state = apply(state,abs(k)-1,lambda s: R(*s,1 if k>0 else -1))
    return state
cup, cap = defaultdict(int), defaultdict(int)
for bits in product((0,1), repeat=4):
    l, r = bits[:2], bits[2:]
    indices = sum(l), sum(r)
    v = C.get(bits[::3],0)*C.get(bits[1:3],0)
    cup[indices] += v*project(l)*project(r)
    cap[indices] += v*basis(sum(l)).get(l,0)*basis(sum(r)).get(r,0)
assert sum(cup[s]*cap[s] for s in cup)%p == (d*d-1)%p
def traces(b):
    tr = defaultdict(int)
    for t in product((0,1,2),repeat=3):
        h = 6-2*sum(t)
        if h<0: continue
        init = braid({t:1},[1,2])
        final = braid(lift(init,{k:v%p for k,v in cup.items() if v%p}),b)
        tr[h] += sum(v*cap[s[:2]] for s,v in final.items() if s[2:]==t)
    return [(tr[h]-tr[h+2])%p for h in (0,2,4,6)]
assert traces([2])==[0,a(8),0,0]
t = traces(middle)
delta = [sum(a(2*h-4*i) for i in range(h+1))%p for h in (0,2,4,6)]
c = [v*dim*a(-8)*pow(delta[1],-1,p)%p for v,dim in zip(t,delta)]
print('p, A, traces, dimensions, coefficients',p,A,t,delta,c)
if (p,A)==(101,2):
    assert t==[0,49,82,1]
    assert delta==[1,36,47,94]
    assert c==[0,14,37,28]
    assert pow((-c[2]*pow(c[3],-1,p))%p,25,p)==91
    assert a(24*25)==1

if (p,A)==(101,51):
    assert t==[0,86,33,59]
    assert delta==[1,36,47,94]
    assert c==[0,99,54,37]
    assert (37*c[2]-28*c[3])%101 != 0
