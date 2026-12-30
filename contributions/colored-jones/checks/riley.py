"""Exact calculation on the Riley matrices of arXiv:2609.15415v1 §4. Standard library."""
from collections import defaultdict
class R(dict):
    """Z[L,L^-1,u] with exponents (i,j)."""
    def __init__(self,d):
        if isinstance(d,int): d={(0,0):d}
        super().__init__((k,v) for k,v in d.items() if v)
    def __add__(self,other):
        d=defaultdict(int,self)
        for k,v in R(other).items():d[k]+=v
        return R(d)
    __radd__=__add__
    def __neg__(self):return self*(-1)
    def __sub__(self,other):return self+(-other)
    def __rsub__(self,other):return other+(-self)
    def __mul__(self,other):
        d=defaultdict(int)
        for (i,j),a in self.items():
            for (l,r),b in R(other).items(): d[i+l,j+r]+=a*b
        return R(d)
    __rmul__=__mul__
    def __pow__(self,m):
        assert m>=0
        return R(1) if m==0 else self*self**(m-1)
def prod(*matrices):
    a,b,c,d=R(1),R(0),R(0),R(1)
    for e,f,g,h in matrices: a,b,c,d=a*e+b*g,a*f+b*h,c*e+d*g,c*f+d*h
    return a,b,c,d
def inv(mat):
    a,b,c,d=mat
    assert a*d-b*c==R(1)
    return d,-b,-c,a
L,Linv,u=[R({p:1}) for p in [(1,0),(-1,0),(0,1)]]
M,N=L**2,Linv**2
X=M,N,R(0),N
Y=M,R(0),-M*u,N
A=prod(Y,inv(X),inv(Y),X)
B=prod(X,inv(Y),inv(X),Y)
w=prod(A,A)
f=-(w[0]+(1-M**2)*w[1])
assert f==(M**4+N**4)*u-(N**2+M**2)*(2+3*u+2*u**2)+(3+6*u+3*u**2+u**3)
ell=prod(B,B,w)[0]
def reduce(p):
    while p and max(j for i,j in p)>=3:
        k=max(j for i,j in p)
        p-=R({(i,j-3):v for (i,j),v in p.items() if j==k})*f
    return p
a,b,c=[reduce((ell-L)*u**j) for j in range(3)]
def row(p):return tuple(R({(i,0):v for (i,j),v in p.items() if j==k}) for k in range(3))
def det(a,b,c):
    a,b,c=row(a),row(b),row(c)
    return sum(a[i]*(b[(i+1)%3]*c[(i+2)%3]-b[(i+2)%3]*c[(i+1)%3]) for i in range(3))
d=det(a,b,c)
Z=L+Linv
p2=Z**2-Z-1
p4=Z**4-2*Z**3-3*Z**2+6*Z-1
p6=Z**6-Z**5-4*Z**4+3*Z**3+3*Z**2-2*Z+1
print('det=',sorted(d.items()))
print('multiplier',min(i for i,j in d)+12, d[max(d)])
assert d==L**14*(L+1)**3*p2*p4*p6
assert d==L**2-L**3-2*L**6-L**9-2*L**10+L**13+L**18-2*L**21-L**22-2*L**25-L**28+L**29
s=L**4
assert a==1-L-2*s+s**2+s**3-2*s**4+(-2*s+2*s**2+s**3-2*s**4+s**5)*u+(s**2-s**4)*u**2
print('remainder=',sorted(a.items()))
def rem(f,g,p):
    f=list(f)
    while len(f)>=len(g):
        for i in range(1,len(g)): f[-i-1]=(f[-i-1]-f[-1]*g[-i-1])%p
        f.pop()
    return [x%p for x in f]
for p,h,gs in [(2,[1,-2,3,3,-4,-1,1],[[0,1],[1,1],[1,1,1],[1,1,0,1],[1,0,1,1]]),(3,[-1,6,-3,-2,1],[[0,1],[1,1],[2,1],[1,0,1],[-1,-1,1],[-1,1,1]])]:
    for g in gs:
        r=rem(h,g,p)
        print('prime',p,'modulus',g,'remainder',r)
        assert any(r)

# det of the trace form on the power basis of the sextic field
from fractions import Fraction
coeff=[1,-2,3,3,-4,-1,1]
traces=[6]
for k in range(1,11):
    traces.append(-sum(coeff[-1-i]*traces[k-i] for i in range(1,min(k,7)))
                  -(k*coeff[6-k] if k<=6 else 0))
print('traces',traces)
A=[[Fraction(traces[i+j]) for j in range(6)] for i in range(6)]
D=1
for j in range(6):
    d=A[j][j]
    assert d
    D*=d
    for i in range(j+1,6):
        c=A[i][j]/d
        A[i]=[x-c*y for x,y in zip(A[i],A[j])]
print('discriminant',D)
assert D<0
