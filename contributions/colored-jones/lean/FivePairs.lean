import Mathlib.Data.Finset.Max
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-!
# Geometric constraints for five pairs of Alexander levels

The variables here are ordinary integers. Knot Floer homology
and the directions of the available arrows enter as hypotheses.
-/

namespace Jones.FivePairs

/-- An integral square cannot lie strictly between consecutive
squares. -/
theorem between {n x : ℤ} (low : n^2 < x^2)
    (high : x^2 < (n+1)^2) : False := by
  by_cases hi : n + 1 ≤ x
  · nlinarith
  by_cases lo : x ≤ -(n+1)
  · nlinarith
  nlinarith [show x ≤ n by omega, show -n ≤ x by omega]

/-- A right triangle with the two legs very close to its hypotenuse
would require a perfect square of the form 2ab. The given bounds
on the two gaps follow from the allowed vertical contacts. -/
theorem short_legs {g s z : ℤ} (tri : s^2 + z^2 = g^2)
    (a : g - s = 2 ∨ g - s = 4)
    (b : g - z = 3 ∨ g - z = 5) : False := by
  have eq : (s+z-g)^2 = 2*(g-s)*(g-z) := by
    linear_combination tri
  suffices bad : ∀ x : ℤ, x^2 = 2*(g-s)*(g-z) → False from bad _ eq
  intro x h
  clear tri eq
  rcases a with a | a <;> rcases b with b | b <;> rw [a,b] at h
  · exact between (n := 3) (x := x) (by linarith) (by linarith)
  · exact between (n := 4) (x := x) (by linarith) (by linarith)
  · exact between (n := 4) (x := x) (by linarith) (by linarith)
  · exact between (n := 6) (x := x) (by linarith) (by linarith)

/-- If the center and the leg at -w both meet higher pairs, the
index a exceeds w by at least two. This contradicts the moment. -/
theorem two_high {t w a h u : ℤ} (hw : 2 ≤ w) (hh : 2 ≤ h)
    (hu : u ≤ 1) (gap : w + 2 ≤ a) (drop : t = 2*a-w+u)
    (moment : a^2 + h^2 - w^2 ≤ 2*t-1) : False := by
  nlinarith [mul_nonneg (show 0 ≤ a-w-2 by omega) (show 0 ≤ a+w-2 by omega)]

/-- The positive partner cannot hit the distant W. -/
theorem high_source {t s w z : ℤ} (hw : 2 ≤ w) (hz : 2 ≤ z)
    (gap : w + 3 ≤ s) (bound : t ≤ s-w+z+2)
    (moment : 2*t = s^2-w^2+z^2+1) : False := by
  nlinarith [mul_nonneg (show 0 ≤ s-w-3 by omega) (show 0 ≤ s+w-2 by omega)]

/-- A drop by two at the top forces the remaining positive
indices and the sign of the top. -/
theorem near_drop {t b w s z : ℤ}
    (hw : 2 ≤ w) (hz : 2 ≤ z) (drop : s = t - 2)
    (shape : (b = t+1 ∧ w ≤ t-1) ∨ (b = t-1 ∧ w ≤ t-3))
    (moment : t^2 + w^2 = b^2 + s^2 + z^2) :
    b = t-1 ∧ w = t-3 ∧ z = 2 := by
  rcases shape with ⟨hb, bound⟩ | ⟨hb, bound⟩ <;> subst b s
  · exfalso
    nlinarith [sq_nonneg z]
  · have val : z = 2 := by
      by_contra h
      nlinarith [show 3 ≤ z by omega]
    refine ⟨rfl, ?_, val⟩
    subst z
    by_contra h
    nlinarith [show w ≤ t-4 by omega]

/-- In a finite lower row it is impossible for each slot to have
a strictly increasing arrow up while every upper slot has a strictly
increasing arrow down. No compatibility of the two maps is needed.
This applies to the quadratic marked map and the plane pairing. -/
theorem opposite_rows {ι : Type*} (lower upper : Finset ι)
    (a : ι → ℤ) (nonempty : lower.Nonempty)
    (up : ∀ i ∈ lower, ∃ j ∈ upper, a i < a j)
    (down : ∀ j ∈ upper, ∃ k ∈ lower, a j < a k) : False := by
  obtain ⟨i, hi, hmax⟩ := lower.exists_max_image a nonempty
  obtain ⟨j, hj, hij⟩ := up i hi
  obtain ⟨k, hk, hjk⟩ := down j hj
  exact (not_lt_of_ge (hmax k hk)) (lt_trans hij hjk)

#print axioms opposite_rows
#print axioms between
#print axioms near_drop
#print axioms short_legs
#print axioms two_high
#print axioms high_source

end Jones.FivePairs
