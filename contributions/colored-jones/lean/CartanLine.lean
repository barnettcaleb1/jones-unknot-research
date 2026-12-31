import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.List.Defs

/-!
# A necessary test for two Cartan inversions

The scalar inputs come from the two embeddings and the choice of a
minimum sum of displacements. The integer indices below are positions
in the equally spaced set of centers on a real geodesic.
-/

namespace Jones.CartanLine

/-- A bound for the real scalar sum from one Hurwitz move. -/
theorem cutoff {a b c r t : ℝ}
    (ha : 0 < a) (hab : a ≤ b) (hc : 5 / 2 ≤ c)
    (hr : -16 < r) (ht : t < 4700)
    (eq : 4*a*b*c = (a+b-r)^2+t)
    (step : a+b-r ≤ 2*a*c) (hr' : r < 16) :
    a+b < 125 := by
  by_contra! h
  have h₁ : (b-a+r)*(a+b-r) ≤ t := by
    nlinarith only [eq, mul_le_mul_of_nonneg_left step
      (show 0 ≤ 2*b by linarith)]
  have d : b-a < 60 := by
    by_contra! h'
    nlinarith only [h₁, ht, hr, hr', h, h',
      mul_nonneg (show 0 ≤ b-a+r-44 by linarith)
        (show 0 ≤ a+b-r-109 by linarith)]
  have h₂ := mul_le_mul_of_nonneg_left hc
    (show 0 ≤ 4*a*b from mul_nonneg
      (mul_nonneg (by norm_num) ha.le) (ha.le.trans hab))
  have d₂ : (b-a)^2 ≤ 3600 := by
    nlinarith only [mul_nonneg (show 0 ≤ 60-(b-a) by linarith)
      (show 0 ≤ 60+(b-a) by linarith)]
  have n : (a+b-r)^2 ≤ (a+b+16)^2 := by
    nlinarith only [mul_nonneg (show 0 ≤ r+16 by linarith)
      (show 0 ≤ 2*(a+b)+16-r by linarith)]
  nlinarith only [h₂, eq, d₂, n, ht, h, sq_nonneg (a+b-125)]

/-- The triple identity on a line reduces words of unbounded length. -/
theorem line_reduce {G : Type*} [Monoid G] (R : ℤ → G)
    (step : ∀ i j k, R i * R j * R k = R (i-j+k)) (l : List ℤ) :
    (l.map R).prod = 1 ∨ (∃ i, (l.map R).prod = R i) ∨
      (∃ i j, (l.map R).prod = R i * R j) := by
  induction l with
  | nil => exact Or.inl rfl
  | cons i tail ih =>
    rw [List.map_cons, List.prod_cons]
    rcases ih with h | ⟨j,h⟩ | ⟨j,k,h⟩
    · exact Or.inr (Or.inl ⟨i, by rw [h, mul_one]⟩)
    · exact Or.inr (Or.inr ⟨i,j, by rw [h]⟩)
    · exact Or.inr (Or.inl ⟨i-j+k, by rw [h, ← mul_assoc, step]⟩)

#print axioms cutoff
#print axioms line_reduce
end Jones.CartanLine
