import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Ring

/-! The filtered integral comparison itself is on paper. -/
namespace Jones.SignedPeriod

theorem upper (l a : ℤ) (lpos : 0 < l) (three : a%3=0) (low : a ≤ l) :
    2*a ≤ 3*(l-1) := by omega

theorem indices (l a : ℤ) (three : a%3=0) (lo : l-1 ≤ a)
    (hi : 2*a ≤ 3*(l-1)) :
    let p := l-1-2*a/3
    let q := a-l+1
    0 ≤ p ∧ 0 ≤ q ∧ a=3*(p+q) ∧ l=1+3*p+2*q := by
  dsimp
  omega

theorem parity (m a p q : ℤ) (h : (m-a)%2=0) :
    (m+p+q-(a+3*(p+q)))%2=0 := by omega

theorem axis (m a : ℤ) : (m+a)%2=(a-3*m)%2 := by omega

section Integral
variable {R : Type*} [Ring R]

theorem vertical (p a : R) (pp : p*p=1) (aa : a*a=0) (pa : p*a+a*p=0) :
    (p-a)*(p-a)=1 := by
  calc
    _ = p*p-(p*a+a*p)+a*a := by noncomm_ring
    _ = _ := by rw [pp,pa,aa]; simp

theorem homotopy (p h : R) (ph : p*h+h*p=0) :
    (1+p)*h-h*(1-p)=0 := by
  calc
    _ = p*h+h*p := by noncomm_ring
    _ = _ := ph

theorem contracted (d x y b : R) (hom : d*x+x*d=y+y) (db : d*b=0) :
    d*(x*b)=y*b+y*b := by
  calc
    _ = (d*x+x*d)*b-x*(d*b) := by noncomm_ring
    _ = _ := by rw [hom,db]; noncomm_ring
end Integral

section Binary
variable {R : Type*} [Ring R] [CharP R 2]

private theorem twice (x : R) : x+x=0 := by
  have hh : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  rw [← two_mul,hh,zero_mul]

omit [CharP R 2] in
theorem commuteSq (d t : R) (sym : d*t+t*d=1) :
    d*d*t=t*(d*d) := by
  calc
    _ = d*(d*t+t*d)-(d*t+t*d)*d+t*(d*d) := by noncomm_ring
    _ = _ := by rw [sym]; simp

theorem improve (d t : R) (sym : d*t+t*d=1) :
    (d+t*(d*d))*(d+t*(d*d))=t*t*((d*d)*(d*d)) := by
  calc
    _ = (d*d+(d*t+t*d)*(d*d))+t*(d*d*t)*(d*d) := by noncomm_ring
    _ = _ := by rw [sym,one_mul,twice,commuteSq d t sym,zero_add]; noncomm_ring

theorem stillSymbol (d t : R) (sym : d*t+t*d=1) :
    (d+t*(d*d))*t+t*(d+t*(d*d))=1 := by
  calc
    _ = d*t+t*d+t*(d*d*t+t*(d*d)) := by noncomm_ring
    _ = _ := by rw [commuteSq d t sym,twice,sym]; simp

theorem horizontal (d t : R) (sym : d*t+t*d=1) (sq : d*d=0) :
    d*(1+t*d)=0 := by
  calc
    _ = d+(d*t+t*d)*d-t*(d*d) := by noncomm_ring
    _ = _ := by rw [sym,one_mul,twice,sq]; simp

theorem evenPencil (b r : R) (sq : r*r=0) :
    (1+r)*(b+(r*b+b*r))*(1+r)=b+r*b*r := by
  calc
    _ = b+r*b*r+(r*b+b*r+r*b*r+(r*b+b*r+r*b*r))
        +(r*r)*b*(1+r)+(1+r)*b*(r*r) := by noncomm_ring
    _ = _ := by rw [twice,sq]; simp
end Binary
end Jones.SignedPeriod

#print axioms Jones.SignedPeriod.upper
#print axioms Jones.SignedPeriod.indices
#print axioms Jones.SignedPeriod.parity
#print axioms Jones.SignedPeriod.axis
#print axioms Jones.SignedPeriod.vertical
#print axioms Jones.SignedPeriod.homotopy
#print axioms Jones.SignedPeriod.contracted
#print axioms Jones.SignedPeriod.commuteSq
#print axioms Jones.SignedPeriod.improve
#print axioms Jones.SignedPeriod.stillSymbol
#print axioms Jones.SignedPeriod.horizontal
#print axioms Jones.SignedPeriod.evenPencil
