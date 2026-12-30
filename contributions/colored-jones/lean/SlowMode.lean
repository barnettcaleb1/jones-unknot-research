import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.Ring.Pow
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# A spectral gap for commutator products

The fastest mode has differential x(1-x)^j. Slower modes have
differential (zx)(1-zx)^j with z bounded away from one.
The allowed number j must exceed 1/x near the edge of an interval.
-/
namespace Jones.SlowMode

theorem margin {ρ c z : ℝ} (h : z ≤ ρ) (hρ : ρ < 1)
    (hs : c^2 * ρ < (1-c)^2) :
    z + (1-ρ) * ((1-c)^2 - c^2 * ρ) ≤ (1 - c*(1-z))^2 := by
  have hh := mul_le_mul (show 1-ρ ≤ 1-z by linarith)
    (show (1-c)^2 - c^2 * ρ ≤ (1-c)^2 - c^2 * z by
      exact sub_le_sub_left (mul_le_mul_of_nonneg_left h (sq_nonneg c)) _)
    (by linarith) (by linarith)
  linarith only [hh]

theorem packet {ρ c z x : ℝ} {D j : ℕ} (hj : j ≤ 2*D)
    (hx : 0 ≤ x) (hx' : x < 1) (hz : 0 ≤ z) (h : z ≤ ρ) (hρ : ρ < 1)
    (hc : 0 ≤ c) (hc' : c < 1) (hs : c^2 * ρ < (1-c)^2)
    (budget : (D : ℝ) * x ≤ c * (1-x)) :
    (z + (1-ρ) * ((1-c)^2 - c^2 * ρ)) * (1-z*x)^j ≤ (1-x)^j := by
  let y := (1-x)/(1-z*x)
  have hz' : z ≤ 1 := h.trans hρ.le
  have hd : 0 < 1-z*x := by nlinarith
  have hy : 0 ≤ y := div_nonneg (by linarith) hd.le
  have hy' : y ≤ 1 := (div_le_one hd).mpr (by nlinarith)
  have eq : (y - 1) * (1-z*x) = -(x * (1-z)) := by
    rw [sub_mul, show y*(1-z*x) = 1-x from div_mul_cancel₀ _ hd.ne']
    ring
  have lower : 1 - c*(1-z) ≤ y^D := by
    apply le_trans _ (one_add_mul_sub_le_pow (show -1 ≤ y by linarith) D)
    apply (mul_le_mul_iff_left₀ hd).mp
    have t : (D : ℝ) * x ≤ c * (1-z*x) := budget.trans
      (mul_le_mul_of_nonneg_left (by nlinarith) hc)
    have u := mul_le_mul_of_nonneg_right t (show 0 ≤ 1-z by linarith)
    have e := congrArg (fun r : ℝ => (D : ℝ)*r) eq
    linarith only [u, e]
  have low : 0 ≤ 1 - c*(1-z) := by nlinarith
  have pw : (1-c*(1-z))^2 ≤ y^j := by
    apply le_trans _ (pow_le_pow_of_le_one hy hy' hj)
    rw [Nat.mul_comm, pow_mul]
    exact pow_le_pow_left₀ low lower _
  have e := mul_le_mul_of_nonneg_right
    ((margin h hρ hs).trans pw) (pow_nonneg hd.le j)
  rw [← mul_pow, show y*(1-z*x) = 1-x from div_mul_cancel₀ _ hd.ne'] at e
  exact e

#print axioms margin
#print axioms packet
end Jones.SlowMode
