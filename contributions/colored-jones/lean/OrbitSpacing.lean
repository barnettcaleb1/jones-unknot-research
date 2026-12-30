import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Int.Order.Basic
import Mathlib.Tactic.Ring

/-!
# Dispersion from a single spacing constraint

Use the first n and last n positions of a list of length d+n with
n ≤ d. Each disjoint pair contributes at least its gap to the sum
of distances from any center. The doubled center z can be odd.
-/
namespace Jones.OrbitSpacing

open Finset

theorem paired (w : ℕ → ℤ) (n d : ℕ) (z g : ℤ) (nd : n ≤ d)
    (gap : ∀ i < n, g ≤ w (d+i) - w i) :
    2 * g * n ≤ ∑ i ∈ range (d+n), |2 * w i - z| := by
  rw [sum_range_add]
  calc
    _ = ∑ _i ∈ range n, 2 * g := by rw [sum_const, card_range, nsmul_eq_mul, mul_comm]
    _ ≤ ∑ i ∈ range n, (|2 * w i - z| + |2 * w (d+i) - z|) := by
      apply sum_le_sum
      intro i hi
      have := gap i (mem_range.mp hi)
      have h₁ := neg_le_abs (2 * w i - z)
      have h₂ := le_abs_self (2 * w (d+i) - z)
      omega
    _ ≤ _ := by
      rw [sum_add_distrib]
      exact add_le_add
        (sum_le_sum_of_subset_of_nonneg (range_mono nd) (fun _ _ _ => abs_nonneg _)) le_rfl

theorem spacing (w : ℕ → ℤ) (p r c B : ℕ) (z : ℤ) (hp : 2 ≤ p)
    (gap : ∀ i m : ℕ, 0 < m → m < p → i + m*r + c < p*r+c →
      (m : ℤ) * B ≤ w (i + m*r + c) - w i) :
    2 * (B:ℤ) * r * ↑(p/2) * ↑(p-p/2) ≤ ∑ i ∈ range (p*r+c), |2*w i-z| := by
  let m := p-p/2
  have hpm : m+p/2 = p := by unfold m; omega
  have nd : p/2*r ≤ m*r+c :=
    le_trans (Nat.mul_le_mul_right r (show p/2 ≤ m by unfold m; omega)) (Nat.le_add_right _ _)
  have e : m*r+c+p/2*r = p*r+c := by
    rw [add_right_comm, ← Nat.add_mul, hpm]
  have hs : ∀ i < p/2*r, (m : ℤ)*B ≤ w (m*r+c+i) - w i := by
    intro i hi
    rw [Nat.add_comm _ i, ← Nat.add_assoc]
    apply gap i m (by unfold m; omega) (by unfold m; omega)
    omega
  have h := paired w _ _ z _ nd hs
  rw [e, Nat.cast_mul] at h
  exact le_trans (le_of_eq (by unfold m; ring)) h

#print axioms paired
#print axioms spacing
end Jones.OrbitSpacing
