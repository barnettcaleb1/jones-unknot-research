import ParitySlopes
import Mathlib.Tactic.Linarith

/-!
# Numerical consequences of the odd torsion sequence

The missing monomial squares, the disjoint rectangles, the Euler
formula and the parity counts are written inputs.
-/

namespace Jones.OddLengths
open Jones.ParitySlopes

theorem square (E j j' g s s' a : ℤ)
    (left : s^2 ≤ j) (right : s'^2 ≤ j') (image : 2*s*s' ≤ g)
    (euler : E = j + j' + g - a) :
    (s+s')^2 ≤ E + a := by
  linarith

variable {ι : Type*} [Fintype ι]

def total (l : ι → ℤ) (p q E O : ℤ) := q*E + (q*O + excess l p q)

/-- Recover the even torsion dimension from two total ranks. -/
theorem two_slopes (l : ι → ℤ) (pos : ∀ i, 1 ≤ l i) (E O a : ℤ)
    (euler : (∑ i, l i) + O = E + a) :
    total l 1 2 E O - total l 1 1 E O = 2*E + a := by
  unfold total
  rw [reciprocal l pos 2 E O a (by decide) euler,
      reciprocal l pos 1 E O a (by decide) euler]
  ring

theorem equal_ranks (l : ι → ℤ) (pos : ∀ i, 1 ≤ l i) (E O : ℤ)
    (euler : (∑ i, l i) + O = E + 0) :
    total l 1 2 E O = total l 1 1 E O ↔ E = 0 := by
  have := two_slopes l pos E O 0 euler
  omega

/-- Vanishing of odd torsion would supply a layer of length at least three. -/
theorem mixed (l : ι → ℤ) (p q E O : ℤ) (hq : 0 < q)
    (he : 0 < E) (ho : 0 ≤ O) (long : O = 0 → ∃ i, 3 ≤ l i)
    (small : p < 3*q) : 0 < q*E ∧ 0 < q*O + excess l p q := by
  have a := mul_pos hq he
  refine ⟨a, ?_⟩
  have b := add_nonneg (mul_nonneg hq.le ho) (excess_nonneg l p q)
  by_contra h
  have hz : q*O + excess l p q = 0 := by omega
  rcases (concentrated l p q E O hq ho).mp (.inr hz) with h0|⟨h0,all⟩
  · omega
  · obtain ⟨i,hi⟩ := long h0
    have := (mul_le_mul_of_nonneg_left hi hq.le).trans (all i)
    omega

#print axioms square
#print axioms two_slopes
#print axioms equal_ranks
#print axioms mixed

end Jones.OddLengths
