import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# The variance of an integral column

The column has already been shifted to its required sum. No assumption
on the prime or on the topology of its source enters the calculation.
-/
namespace Jones.Columns
open Finset
variable {ι : Type*} [Fintype ι]

def cost (w : ι → ℤ) : ℤ := Fintype.card ι * (∑ i, w i ^ 2) - (∑ i, w i) ^ 2

theorem constant_shift (w : ι → ℤ) (z : ℤ) :
    cost (fun i => w i + z) = cost w := by
  have e : ∑ i, (w i + z)^2 =
      (∑ i, w i^2) + (∑ i, w i)*(2*z) + Fintype.card ι * z^2 := by
    simp only [show ∀ a : ℤ, (a + z)^2 = a^2 + a*(2*z) + z^2 by intro a; ring,
      sum_add_distrib, ← sum_mul, sum_const, card_univ, nsmul_eq_mul]
  unfold cost
  rw [e, sum_add_distrib, sum_const, card_univ, nsmul_eq_mul]
  ring

private theorem step (a : ℤ) : 0 ≤ a^2 - a ∧ 2 ∣ a^2 - a := by
  constructor
  · rcases le_or_gt a 0 with h|h
    · exact sub_nonneg.mpr (le_trans h (sq_nonneg _))
    · nlinarith [show 1 ≤ a by omega]
  · have h : 2 ∣ a ∨ 2 ∣ a - 1 := by omega
    rw [sq, ← mul_sub_one]
    exact h.elim (fun e => dvd_mul_of_dvd_left e _) (fun e => dvd_mul_of_dvd_right e _)

theorem positive_sum (w : ι → ℤ) (s : ℤ) (hw : ∑ i, w i = s) :
    ∃ m : ℤ, 0 ≤ m ∧
      cost w = s * (Fintype.card ι - s) + 2 * (Fintype.card ι : ℤ) * m := by
  have h : 2 ∣ ∑ i, (w i^2 - w i) := dvd_sum fun i _ => (step (w i)).2
  have he : 0 ≤ ∑ i, (w i^2 - w i) := sum_nonneg fun i _ => (step (w i)).1
  obtain ⟨m, hm⟩ := h
  refine ⟨m, by omega, ?_⟩
  rw [sum_sub_distrib, hw] at hm
  unfold cost
  rw [hw, show ∑ i, w i^2 = s + 2*m by omega]
  ring

theorem excess (w : ι → ℤ) (s : ℤ) (hw : ∑ i, w i = s) :
    ∃ m : ℤ, 0 ≤ m ∧
      cost w = |s| * (Fintype.card ι - |s|) + 2 * (Fintype.card ι : ℤ) * m := by
  rcases le_total 0 s with h|h
  · rw [abs_of_nonneg h]
    exact positive_sum w s hw
  · have e : cost (fun i => -w i) = cost w := by simp [cost, sum_neg_distrib]
    rw [abs_of_nonpos h, ← e]
    exact positive_sum _ _ (by rw [sum_neg_distrib, hw])

#print axioms constant_shift
#print axioms positive_sum
#print axioms excess
end Jones.Columns
