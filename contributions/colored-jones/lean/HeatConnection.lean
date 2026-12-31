import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.Ring

/-! Scalar parts and initial system of the logarithmic connection. -/
namespace Jones.HeatConnection
section
variable {R : Type} [CommRing R]

theorem cubic (X Y u v : R) (e : Y^2 = X^3+u*X+v) :
    18*X*Y^2 = (3*X^2+u)*(6*X^2+4*u)+18*v*X-4*u^2 := by
  rw [e]
  ring

theorem tangent (u v : R) :
    12*u^2*(18*v)+54*v*(-4*u^2)=0 := by ring

theorem principal (q m : R) :
    2*m - (q+1) + (q+1-2*m)=0 := by ring

theorem crossTerm (s Jm d a : R) (h : Jm = d) :
    -(s*a*d) + (s*a*Jm) = 0 := by rw [h]; ring

theorem scalar (e f g p q : R) :
    (e*p^2 + f*q^2 + g*(p-q)^2) =
    (e+g)*p^2 + (f+g)*q^2 - 2*g*p*q := by ring
end

def wt (a b : ℕ) := 4*a+6*b

theorem lower (a b : ℕ) (h : 0 < a) :
    wt (a-1) (b+1) = wt a b + 2 ∧ (a-1)+(b+1)=a+b := by
  unfold wt
  omega

theorem upper (a b : ℕ) (h : 0 < b) :
    wt (a+2) (b-1) = wt a b + 2 ∧ (a+2)+2*(b-1)=a+2*b := by
  unfold wt
  omega

/-- A path of n differentiations, u of them on the first variable. -/
def ex (a b n u : ℤ) : ℤ × ℤ :=
  (a-u+2*(n-u), b+u-(n-u))

theorem hitV (a b c d u : ℤ)
    (h : a+b ≤ c+d) (w : 4*a+6*b=4*c+6*d)
    (hu : u ≤ a) (hit : (ex c d a u).1=0) :
    u=a ∧ c=a ∧ d=b ∧ (ex c d a u).2=a+b := by
  unfold ex at *
  dsimp at *
  omega

theorem hitU (a b c d u : ℤ)
    (h : a+2*b ≤ c+2*d) (w : 4*a+6*b=4*c+6*d)
    (hu : 0 ≤ u) (hit : (ex c d b u).2=0) :
    u=0 ∧ c=a ∧ d=b ∧ (ex c d b u).1=a+2*b := by
  unfold ex at *
  dsimp at *
  omega

theorem tighter (a b c d : ℕ) (first : a+b ≤ c+d)
    (second : c+2*d ≤ a+2*b) :
    a+b ≤ c+2*d ∧ c+2*d ≤ 2*(a+b) := by omega

def bracket {G : Type} [Ring G] (x y : G) := x*y-y*x

theorem initialDirection {G : Type} [Ring G] (N X Y : G)
    (e₁ : bracket N X = 0) (e₂ : 6*X + bracket N Y = 0) :
    bracket N Y = -(6*X) ∧ bracket N (bracket N Y) = 0 := by
  have e : bracket N Y = -(6*X) := eq_neg_of_add_eq_zero_right e₂
  refine ⟨e, ?_⟩
  rw [e]
  unfold bracket at *
  have hc : N * 6 = 6 * N := by
    simpa using (Nat.cast_commute (6 : ℕ) N).symm.eq
  rw [mul_neg, neg_mul, ← mul_assoc, hc, mul_assoc, mul_assoc, sub_eq_zero.mp e₁, sub_self]

end Jones.HeatConnection

#print axioms Jones.HeatConnection.cubic
#print axioms Jones.HeatConnection.tangent
#print axioms Jones.HeatConnection.principal
#print axioms Jones.HeatConnection.crossTerm
#print axioms Jones.HeatConnection.scalar
#print axioms Jones.HeatConnection.lower
#print axioms Jones.HeatConnection.upper
#print axioms Jones.HeatConnection.hitV
#print axioms Jones.HeatConnection.hitU
#print axioms Jones.HeatConnection.tighter
#print axioms Jones.HeatConnection.initialDirection
