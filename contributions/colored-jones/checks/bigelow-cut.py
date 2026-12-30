"""Three-string cut from Bigelow's displayed five-strand commutator, p.403.

Work over Z[A,A^-1] on crossingless partial matchings. Evaluate one specified
diagram in the modules with one and three bottom legs respectively. In a fixed
module we quotient out any matching which joins two bottom legs. The surviving
states have no bottom caps, so for fixed n and leg count they are encoded just by
the tuple at the top. See Section 154 for conventions and proof.
"""
from collections import defaultdict
def clean(x):return {e:v for e,v in x.items() if v}
def add(*xs):
    z=defaultdict(int)
    for x in xs:
        for i,v in x.items():z[i]+=v
    return clean(z)
def shift(x,k,c=1):return {i+k:c*v for i,v in x.items()}
def mul(x,y):return add(*(shift(y,i,v) for i,v in x.items()))
d={-2:-1,2:-1}
one={0:1}
def connect(pair,i):
    # Positive entries are paired positions, negative entries go to the bottom
    j=i+1
    p,q=pair[i-1],pair[j-1]
    if p==j:return pair,d
    if p<0 and q<0:return pair,{}
    a=list(pair)
    a[i-1],a[j-1]=j,i
    if p>0:a[p-1]=q
    if q>0:a[q-1]=p
    return tuple(a),one
def act(W,v):
    for k in reversed(W):
        i=abs(k)
        e=1 if k>0 else -1
        result={p:shift(c,e) for p,c in v.items()}
        for p,c in v.items():
            q,f=connect(p,i)
            result[q]=add(result.get(q,{}),shift(mul(c,f),-e))
        v={p:c for p,c in result.items() if c}
    return v
def inv(w):return [-i for i in w[::-1]]
def comm(x,y):return x+y+inv(x)+inv(y)
u=[-3,2,1,1,2,4,4,4,3,2]
v=[-4,3,2,-1,-1,2,1,1,2,2,1]+[4]*5
beta=comm(inv(u)+[4]+u,inv(v)+[4,3,2,1,1,2,3,4]+v)
def cup(i,p):
    bump=lambda j:j+2 if j>=i else j
    return tuple([bump(j) for j in p[:i-1]]+[i+1,i]+[bump(j) for j in p[i-1:]])
def cut(W,p):
    R={}
    for key,c in act(W,{cup(1,p):one}).items():
        q,f=connect(key,4)
        R[q[:3]]=add(R.get(q[:3],{}),mul(c,f))
    return {k:v for k,v in R.items() if v}
middle = beta + [2] + inv(beta)
def columns(p):
    return act([1,2], cut(middle,p))

def at2(f):
    return sum(v*pow(2,k,101) for k,v in f.items())%101

def det(T):
    ((a,b),(c,f))=T
    return add(mul(a,f),shift(mul(b,c),0,-1))

if __name__=='__main__':
    assert len(beta)==122
    assert not columns((-1,-2,-3))
    states = (cup(1,(-1,)),cup(2,(-1,)))
    cols=[columns(p) for p in states]
    M=[[col.get(p,{}) for col in cols] for p in states]
    residue=[[at2(f) for f in row] for row in M]
    assert residue==[[70,93],[7,53]]
    g=det(M)
    assert (min(g),g[min(g)],max(g),g[max(g)],at2(g))==(-362,-3,350,2,29)
    print('Top coefficient zero. Middle matrix at A=2 modulo 101',residue)
    print('Middle determinant at that point', at2(g))
    normalized=shift(add(M[0][0],M[1][1]),-3,-1)
    assert all(i%4==0 for i in normalized)
    F={-i//4:c for i,c in normalized.items()}
    assert (min(F),F[min(F)],max(F),F[max(F)])==(-61,-1,62,-2)
    assert sum(F.values())==sum((-1)**(i%2)*c for i,c in F.items())==1
    assert all(sum(i**j*c for i,c in F.items())==0 for j in [1,2])
    print('F coefficients in ascending order', [F.get(k,0) for k in range(min(F),max(F)+1)])
