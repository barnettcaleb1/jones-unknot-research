import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring

/-! Nodal coordinates, conjugation contributions, and the weight of a cellular section. -/
namespace Jones.HeatResidue

section Scalar
variable {R : Type} [CommRing R]

theorem baseTangent (b : R) :
    6*(2*b^3)+4*b*(-3*b^2)=0 ∧
    -4*(-3*b^2)^2+18*b*(2*b^3)=0 := by constructor <;> ring

theorem coordinateLift (b w : R) :
    2*(w^2-2*b)^2-4*b^2+2*b*(w^2-2*b)=2*w^2*(w^2-3*b) := by ring

theorem groupLaw (p q r a : R) (h : p*q+p*r+q*r= -a^2) :
    (p-a)*(q-a)*(r-a) = (p+a)*(q+a)*(r+a) := by
  calc
    _ = (p+a)*(q+a)*(r+a)-2*a*(p*q+p*r+q*r+a^2) := by ring
    _ = _ := by rw [h]; ring

theorem slope (p q g : R) :
    p*(p^2-g^2)+q*(q^2-g^2) =
    (p+q)*((p-q)^2+p*q-g^2) := by ring

theorem derivativeShift (p q g : R) :
    (p-q)^2+p*q-g^2 - (p-g)*(q+g) = (p-q)*(p-q-g) := by ring

theorem internal (p q b : R) :
    -(p-q)^2 - 2*(p*q-3*b)+(p^2-2*b)+(q^2-2*b) = 2*b := by ring

theorem root (p b : R) :
    -p^2 + 2*p^2-(p^2-2*b) = 2*b := by ring

theorem scalarShift (f n v r A : R) (h : 2*A=n+f+r-3*v) :
    r+2*(2*f-n)-2*A = 3*(f-n+v) := by rw [h]; ring

theorem relativeQuadratic (q x y : R) :
    q*(x+y)^2-q*x^2=2*q*x*y+q*y^2 := by ring

theorem splitValue (cut mu : R) :
    3*cut-3*(cut+8*mu) = -24*mu := by ring
end Scalar

theorem monomialOrder (j mu b : ℤ) :
    (j-mu-b)+b = j-mu := by omega

theorem restriction (j mu nu : ℤ) :
    j + (nu-mu) - nu = j-mu := by omega

theorem multiplicityBound (h r e : ℕ) (hh : h ≤ e+r) :
    h ≤ e+min h r := by omega

end Jones.HeatResidue

#print axioms Jones.HeatResidue.baseTangent
#print axioms Jones.HeatResidue.coordinateLift
#print axioms Jones.HeatResidue.groupLaw
#print axioms Jones.HeatResidue.slope
#print axioms Jones.HeatResidue.derivativeShift
#print axioms Jones.HeatResidue.internal
#print axioms Jones.HeatResidue.root
#print axioms Jones.HeatResidue.scalarShift
#print axioms Jones.HeatResidue.relativeQuadratic
#print axioms Jones.HeatResidue.splitValue
#print axioms Jones.HeatResidue.monomialOrder
#print axioms Jones.HeatResidue.restriction
#print axioms Jones.HeatResidue.multiplicityBound
