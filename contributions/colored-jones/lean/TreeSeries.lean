import Mathlib.Algebra.Field.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Chart arithmetic of the signed tree exchange, over arbitrary fields. -/
namespace Jones.TreeSeries
variable {K : Type} [Field K]

theorem cuspPole (b : K) (hb : b ≠ 0) :
    1 + b * (-1 / b) = 0 := by field_simp; ring

theorem nodePole (b : K) (hb : 1-b ≠ 0) :
    -1 + 1 / (1-b) = b * (1 / (1-b)) := by field_simp; ring

theorem thetaLeading (x b : K) (hx : x-1 ≠ 0) (hb : 1-b ≠ 0) :
    (x-b) / ((x-1)*(1-b)) = 1/(x-1)+1/(1-b) := by field_simp; ring

theorem overlapConstant (x b : K) (hb : b ≠ 0)
    (hx : 1-x ≠ 0) (hc : 1-b ≠ 0) :
    1/(1-b) - x/(b*(1-x)) = b⁻¹ * (1/(1-b)+1/(x-1)) := by
  rw [show x-1 = -(1-x) by ring]
  field_simp
  ring

theorem overlapPower (X Y iY b ib q : K) (m n : ℕ)
    (h : iY*Y = 1) (b1 : b*ib = 1) (hc : X*Y = q) :
    q^(m*(n+1))*iY^m*ib^(n+1)*b = q^(m*n)*X^m*ib^n := by
  rw [Nat.mul_succ, pow_add, pow_succ ib]
  have hj : q^m*iY^m = X^m := by
    rw [←mul_pow, ←hc, mul_assoc, mul_comm Y, h, mul_one]
  rw [show q^(m*n)*q^m*iY^m*(ib^n*ib)*b =
    q^(m*n)*(q^m*iY^m)*ib^n*(b*ib) by ring, hj, b1, mul_one]

theorem seriesShift (b q Y : K) (m n : ℕ) :
    b * (q^(m*n)*(q*Y)^m*b^(n+1)) =
    q^(m*(n+1))*Y^m*b^(n+1+1) := by
  rw [Nat.mul_succ, pow_add q, mul_pow, pow_succ b (n+1)]
  ring

theorem onTorus (b q iX : K) (m n : ℕ) :
    q^(m*n)*(q*iX)^m*b^(n+1) =
    q^(m*(n+1))*iX^m*b^(n+1) := by
  rw [Nat.mul_succ, pow_add q, mul_pow]
  ring

theorem inversionPolynomial (x z u : K) (h : x*z=1) :
    (1-x*u)*(1-z*u)=1-(x+z)*u+u^2 := by
  calc
    _ = 1-(x+z)*u+(x*z)*u^2 := by ring
    _ = _ := by rw [h, one_mul]

theorem dualCoefficient (coeff : ℕ → K) (d m : ℕ) (bound : m ≤ 2*d)
    (early : ∀ i ≤ d, coeff i = 0)
    (recip : coeff m = coeff (2*d-m)) : coeff m = 0 := by
  by_cases h : m ≤ d
  · exact early m h
  · rw [recip]
    exact early _ (by omega)

end Jones.TreeSeries

#print axioms Jones.TreeSeries.cuspPole
#print axioms Jones.TreeSeries.nodePole
#print axioms Jones.TreeSeries.thetaLeading
#print axioms Jones.TreeSeries.overlapConstant
#print axioms Jones.TreeSeries.overlapPower
#print axioms Jones.TreeSeries.seriesShift
#print axioms Jones.TreeSeries.onTorus
#print axioms Jones.TreeSeries.inversionPolynomial
#print axioms Jones.TreeSeries.dualCoefficient
