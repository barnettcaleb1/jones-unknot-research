import Mathlib.Algebra.Ring.Equiv
import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.Ring

/-!
# A correction by three conjugates
Work modulo X^(r+2), r ≥ 1. The three increments are a = φ(e),
b = φ⁻¹(e), e for conjugation by a crossing. The equation on a+b-e
separates the diagonal term d from h=X*e. In this quotient we allow
the nonzero diagonal product a*b when r=1.
-/

namespace Jones.CubicFilter
section
variable {A : Type*} [Ring A]

def triple (a b wi : A) := (1+a)*(1+b)*wi

theorem triple_exact (a b e wi d h : A)
    (right : (1+e)*wi = 1)
    (lin : a+b-e = d-h) (kill : (d-h+a*b)*e = 0) :
    triple a b wi = 1 + (d-h+a*b) := by
  have m : (1+a)*(1+b) = (1+(d-h+a*b))*(1+e) := by
    calc
      _ = 1+e+(a+b-e+a*b) := by noncomm_ring
      _ = 1+e+(d-h+a*b) + (d-h+a*b)*e := by rw [kill, lin, add_zero]
      _ = _ := by noncomm_ring
  unfold triple
  rw [m, mul_assoc, right, mul_one]

/-- The last commutator kills the invariant quadratic term. -/
theorem raise_order (φ : A ≃+* A) (a b e wi d h di : A)
    (right : (1+e)*wi = 1)
    (inv : triple a b wi * di = 1)
    (lin : a+b-e = d-h) (kill : (d-h+a*b)*e = 0)
    (fixed : φ d = d) (quad : φ (a*b) = a*b)
    (last : (h-φ h)*(d-h+a*b) = 0) :
    φ (triple a b wi) * di = 1 + (h-φ h) := by
  have q := triple_exact a b e wi d h right lin kill
  have step : φ (triple a b wi) = (1+(h-φ h))*triple a b wi := by
    rw [q, map_add, map_one, map_add, map_sub, fixed, quad]
    calc
      _ = 1+(d-φ h+a*b) + (h-φ h)*(d-h+a*b) := by rw [last, add_zero]
      _ = _ := by noncomm_ring
  rw [step, mul_assoc, inv, mul_one]
end

section
variable {R : Type*} [CommRing R]

theorem off_diagonal (u v x a : R) (p : x = 1-u-v) (unit : u*v = 1) :
    u*a + v*a - a = -x*a ∧ (1-v)*(1-u) = 1+x := by
  subst x
  constructor
  · ring
  · calc
      _ = 1 + (1-u-v) + (u*v - 1) := by ring
      _ = _ := by rw [unit, sub_self, add_zero]

theorem protection (u : R) (hu : u^2 = u-1) :
    (-u-1)^2*((-u)^2-(-u)+1)^2 = -12 := by
  calc
    _ = (u^2-(u-1))*(u^4+5*u^3+12*u^2+17*u+13)-12 := by ring
    _ = _ := by rw [hu, sub_self, zero_mul, zero_sub]
end
#print axioms triple_exact
#print axioms raise_order
#print axioms off_diagonal
#print axioms protection
end Jones.CubicFilter
