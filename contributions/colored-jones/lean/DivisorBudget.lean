import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Linarith

/-!
# Summing the local orders of a normalized Wronskian

A finite list of fibers contains all contributions apart from the
two ends, where the Wronskian has nonnegative order.
-/
namespace Jones.DivisorBudget

open Finset
variable {ι κ : Type*} [DecidableEq ι]

def cost (B : Finset ι) (r m : ℤ) (i : ι) :=
  if i ∈ B then m else max (m - r + 1) 0

theorem excess (s B : Finset ι) (T : ι → Finset κ) (e W h : ι → κ → ℤ)
    (m : ι → ℤ) (r d D : ℤ)
    (sub : B ⊆ s)
    (deg : ∀ i ∈ s, ∑ j ∈ T i, e i j = d)
    (balance : ∑ i ∈ s, ∑ j ∈ T i, W i j ≤ 0)
    (special : ∀ i ∈ B, ∀ j ∈ T i,
      e i j * m i - h i j - D * e i j ≤ W i j)
    (ordinary : ∀ i ∈ s, i ∉ B → ∀ j ∈ T i,
      e i j * max (m i - r + 1) 0 ≤ W i j) :
    d * (∑ i ∈ s, cost B r (m i) i) ≤
      B.card * (D*d) + ∑ i ∈ B, ∑ j ∈ T i, h i j := by
  let debit (i : ι) := D*d + ∑ j ∈ T i, h i j
  have localBound : ∀ i ∈ s, d * cost B r (m i) i ≤
      (∑ j ∈ T i, W i j) + (if i ∈ B then debit i else 0) := by
    intro i hi
    by_cases hB : i ∈ B
    · have a := sum_le_sum (s := T i) (special i hB)
      rw [sum_sub_distrib, sum_sub_distrib, ← sum_mul, ← mul_sum, deg i hi] at a
      simp only [cost, hB, ↓reduceIte, debit]
      linarith
    · have a := sum_le_sum (s := T i) (ordinary i hi hB)
      rw [← sum_mul, deg i hi] at a
      simpa [cost, hB] using a
  have c := sum_le_sum localBound
  have filt : s.filter (· ∈ B) = B := by
    ext i
    simp only [mem_filter]
    exact ⟨And.right, fun hB => ⟨sub hB, hB⟩⟩
  rw [← mul_sum, sum_add_distrib, ← sum_filter, filt] at c
  simp only [debit, sum_add_distrib, sum_const, nsmul_eq_mul] at c
  linarith

#print axioms excess
end Jones.DivisorBudget
