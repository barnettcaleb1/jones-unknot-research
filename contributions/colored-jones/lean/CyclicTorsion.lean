import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Order.Lemmas
import Mathlib.Tactic.Linarith

/-!
# Recovering signed residue counts from consecutive differences

The Euler identity of the weighted chain complex supplies the difference
equation, and the free tower supplies the total. Work with the first n
slots on the integer line, allowing slot n to stand for slot zero.
-/
namespace Jones.CyclicTorsion
open Finset

variable (f g : ℕ → ℤ) (n : ℕ)

theorem difference (same : ∀ i < n, f i - f (i+1) = g i - g (i+1)) :
    ∀ i ≤ n, f i - g i = f 0 - g 0 := by
  intro i
  induction i with
  | zero => intro; rfl
  | succ j ih =>
    intro hj
    have h : j < n := hj
    linarith [same j h, ih h.le]

theorem unique (pos : 0 < n)
    (same : ∀ i < n, f i - f (i+1) = g i - g (i+1))
    (total : ∑ i ∈ range n, f i = ∑ i ∈ range n, g i) :
    ∀ i ≤ n, f i = g i := by
  have h := difference f g n same
  have eq : (n : ℤ) * (f 0 - g 0) = 0 := by
    calc
      _ = ∑ _i ∈ range n, (f 0 - g 0) := by simp [mul_sub]
      _ = ∑ i ∈ range n, (f i - g i) :=
        sum_congr rfl (fun i hi => (h i (mem_range.mp hi).le).symm)
      _ = 0 := by rw [sum_sub_distrib, total, sub_self]
  have hz : f 0 - g 0 = 0 := (mul_eq_zero.mp eq).resolve_left (by omega)
  exact fun i hi => sub_eq_zero.mp ((h i hi).trans hz)

/-- Absolute signed counts lose exactly twice the minority multiplicity. -/
theorem slack :
    ∑ i ∈ range n, (f i + g i) =
      (∑ i ∈ range n, |f i - g i|) + 2 * ∑ i ∈ range n, min (f i) (g i) := by
  rw [mul_sum, ← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  rcases le_total (f i) (g i) with h | h
  · rw [min_eq_left h, abs_of_nonpos (sub_nonpos.mpr h)]
    omega
  · rw [min_eq_right h, abs_of_nonneg (sub_nonneg.mpr h)]
    omega

#print axioms difference
#print axioms unique
#print axioms slack
end Jones.CyclicTorsion
