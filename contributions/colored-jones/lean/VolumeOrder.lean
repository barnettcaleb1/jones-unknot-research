import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Tactic.Linarith

/-! Ordered volume drops. The geometric expansions, order on primitive
slopes and passage to the real directions are supplied separately. -/
namespace Jones.VolumeOrder

/-- Test the positive semidefinite difference on (1,0) and (-b,1),
where b is the real part of the second shape. -/
theorem shape {a y b w : ℝ} (hy : 0 < y) (hw : 0 < w)
    (le : ∀ p q : ℝ, ((p + q*a)^2 + (q*y)^2) / y ≤
      ((p + q*b)^2 + (q*w)^2) / w) : a = b ∧ y = w := by
  have h := le 1 0
  have g := le (-b) 1
  simp only [zero_mul, add_zero, zero_pow (by decide : 2 ≠ 0), one_pow] at h
  have wy : w ≤ y := by
    have := (div_le_div_iff₀ hy hw).mp h
    simpa using this
  have g' := (div_le_div_iff₀ hy hw).mp g
  have h' : (a-b)^2 + y^2 ≤ w*y := by
    apply le_of_mul_le_mul_right _ hw
    nlinarith only [g']
  have h'' := mul_le_mul_of_nonneg_right wy hy.le
  constructor
  · nlinarith [sq_nonneg (a-b)]
  · apply le_antisymm _ wy
    apply le_of_mul_le_mul_right _ hy
    nlinarith [sq_nonneg (a-b)]

/-- After positive rescaling the first difference on a dense set of rays
has this sign. Algebraic closure realizes an opposite sign unless it vanishes. -/
theorem no_first_difference {S : Set ℂ} (hd : Dense S) {a : ℂ} {n : ℕ}
    (hn : 0 < n) (h : ∀ z ∈ S, 0 ≤ (a * z^n).im) : a = 0 := by
  let H := {z : ℂ | 0 ≤ (a * z^n).im}
  have hc : IsClosed H := isClosed_le continuous_const
    (Complex.continuous_im.comp (continuous_const.mul (continuous_id.pow n)))
  have hh : S ⊆ H := fun z hz => h z hz
  by_contra ha
  obtain ⟨z,hz⟩ := IsAlgClosed.exists_pow_nat_eq (-Complex.I / a) hn
  have g : 0 ≤ (a * z^n).im := closure_minimal hh hc (hd z)
  rw [hz, mul_div_cancel₀ _ ha] at g
  norm_num at g

#print axioms shape
#print axioms no_first_difference
end Jones.VolumeOrder
