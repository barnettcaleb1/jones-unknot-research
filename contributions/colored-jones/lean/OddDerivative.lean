import Mathlib.Algebra.CharP.Lemmas
import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Ring

/-! Divided derivative identities. The knot and curve input is on paper. -/
namespace Jones.OddDerivative

section Binary
variable {R : Type*} [CommRing R] [CharP R 2]

theorem shift (l t : R) :
    (l+t)^3+l^3 = t*l^2+t^2*l+t^3 := by
  have h : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  grind

theorem exchange (l m t : R) :
    t^3+(l+t+m)^3+(l+t)^3+m^3 =
    (l+t)^3+l^3+(l+t)*(m+t)*(l+m) := by
  have h : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  grind

theorem productShift (x y : R) :
    (x+y)^3+x^3+y^3=x*y*(x+y) := by
  have h : (2:R)=0 := by simpa using CharP.cast_eq_zero R 2
  grind
end Binary

section Frame
variable {R : Type*} [CommRing R]

theorem poleChange (x y m n : R) :
    2*(m-n*x*y)+(x+y)*(n*(x+y))=2*m+n*(x^2+y^2) := by ring

theorem squareCompletion (x y t : R) (e : t*t=0) :
    (2*y+t*x)^2=4*(y*y+t*x*y) := by
  have h : t^2=0 := by rw [pow_two, e]
  rw [add_sq, mul_pow t, h]
  ring
end Frame

section Lifts
variable {R : Type*} [Ring R]

theorem conjugation (d r : R) (e : r*d*r=0) :
    (1-r)*d*(1+r)=d+(d*r-r*d) := by
  calc
    _ = d+(d*r-r*d)-r*d*r := by noncomm_ring
    _ = _ := by rw [e, sub_zero]

theorem normalize (t c a g : R) (change : g+g=c-a) :
    (a*t-t*a)+g*(t+t)-(t+t)*g=c*t-t*c := by
  calc
    _ = (a+(g+g))*t-t*(a+(g+g)) := by noncomm_ring
    _ = _ := by rw [change]; noncomm_ring

theorem compatibility (t c y : R) (st : t*t=0) (sc : c*c=0)
    (two : (t+t)*y+(c*t-t*c)*(c*t-t*c)+y*(t+t)=0) :
    t*(c*t*c+(y+y))+(c*t*c+(y+y))*t=0 := by
  calc
    _ = ((t+t)*y+(c*t-t*c)*(c*t-t*c)+y*(t+t))
        +c*(t*t)*c+t*(c*c)*t := by noncomm_ring
    _ = _ := by rw [two,st,sc]; simp

theorem bockstein (d a x : R) (rel : d*a-a*d=x+x)
    (p i t : R) (proj : p*d=(t+t)*p) (incl : d*i=i*(t+t)) :
    p*x*i+p*x*i = t*(p*a*i)-(p*a*i)*t+(t*(p*a*i)-(p*a*i)*t) := by
  calc
    _ = p*(x+x)*i := by noncomm_ring
    _ = p*d*a*i-p*a*(d*i) := by rw [← rel]; noncomm_ring
    _ = _ := by rw [proj,incl]; noncomm_ring

end Lifts
end Jones.OddDerivative

#print axioms Jones.OddDerivative.shift
#print axioms Jones.OddDerivative.exchange
#print axioms Jones.OddDerivative.productShift
#print axioms Jones.OddDerivative.poleChange
#print axioms Jones.OddDerivative.squareCompletion
#print axioms Jones.OddDerivative.conjugation
#print axioms Jones.OddDerivative.normalize
#print axioms Jones.OddDerivative.compatibility
#print axioms Jones.OddDerivative.bockstein
