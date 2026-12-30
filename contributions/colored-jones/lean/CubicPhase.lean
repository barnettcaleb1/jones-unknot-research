import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring

/-!
# A two-dimensional minor on the punctured tangent space

The variables on a simple-root summand come in equal-sign pairs.
The other summands need not have that sign. In applications B is
symmetric and bilinear. The hypotheses explicitly give the two
properties used, without a choice of coordinates on the full space.
-/
namespace Jones.CubicPhase

variable {V : Type*} [Zero V]
variable (B : V → V → ℝ) (c : ℝ)

/-- The Hessian divided by two at (s,z) of c s³ + s B(z,z). -/
def H (s : ℝ) (z : V) (x y : ℝ × V) : ℝ :=
  3*c*s*x.1*y.1 + x.1 * B z y.2 + y.1 * B z x.2 + s * B x.2 y.2

theorem minor (nondeg : ∀ z : V, z ≠ 0 → ∃ y, B z y ≠ 0)
    (plane : ∃ u v, B u u ≠ 0 ∧ B v v ≠ 0 ∧ B u v = 0)
    {s : ℝ} {z : V} (hne : s ≠ 0 ∨ z ≠ 0) :
    ∃ x y, H B c s z x x * H B c s z y y - H B c s z x y ^ 2 ≠ 0 := by
  by_cases hs : s = 0
  · obtain ⟨y, hy⟩ := nondeg z (hne.resolve_left (not_not.mpr hs))
    refine ⟨(1, 0), (0, y), ?_⟩
    simp [H, hs, hy]
  · obtain ⟨u, v, hu, hv, huv⟩ := plane
    refine ⟨(0, u), (0, v), ?_⟩
    simp [H, huv, hs, hu, hv]

theorem dyadic_cost {k r M : ℝ} (hk : k ≠ 0) (hr : r ≠ 0)
    (budget : ℕ) (h : 3 ≤ budget) :
    k * (M * r ^ budget * (k * r ^ 3)⁻¹) = M * r ^ (budget - 3) := by
  have e : r ^ budget = r ^ (budget - 3) * r ^ 3 := by
    rw [← pow_add, Nat.sub_add_cancel h]
  rw [e, mul_inv_rev]
  calc
    _ = M * r ^ (budget - 3) * (k * k⁻¹) * (r ^ 3 * (r ^ 3)⁻¹) := by ring
    _ = _ := by rw [mul_inv_cancel₀ hk, mul_inv_cancel₀ (pow_ne_zero 3 hr), mul_one, mul_one]

#print axioms minor
#print axioms dyadic_cost

end Jones.CubicPhase
