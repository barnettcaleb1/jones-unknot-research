import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.Defs
import Mathlib.Tactic.Ring

/-!
Interpolation on distinct ordered pairs from a triangular grid of moments.
The diagonal conclusions assume the displayed weighted moment identity.
-/
namespace Jones.ProbeGrid
open Finset
variable {α K : Type*} [Field K]

private theorem isolate [DecidableEq α] (a b : α → K)
    (sep : Function.Injective (fun i => (a i, b i)))
    (i : α) (S : Finset α) (hi : i ∉ S) (c : α → K)
    (grid : ∀ u v : ℕ, u + v ≤ S.card →
      (∑ k ∈ insert i S, c k * a k ^ u * b k ^ v) = 0) :
    c i = 0 := by
  induction S using Finset.induction_on generalizing c with
  | empty => simpa using grid 0 0 (by simp)
  | @insert j S hj ih =>
    have hij : i ≠ j := fun e => hi (mem_insert.mpr (.inl e))
    have his : i ∉ S := fun h => hi (mem_insert_of_mem h)
    have hjs : j ∉ insert i S := by simp [Ne.symm hij, hj]
    rw [card_insert_of_notMem hj] at grid
    have step (d : α → K) (hne : d i ≠ d j)
        (shift : ∀ u v : ℕ, u + v ≤ S.card →
          (∑ k ∈ insert i (insert j S), c k * d k * a k ^ u * b k ^ v) = 0) :
        c i = 0 := by
      let c' (k : α) := c k * (d k - d j)
      have vanish : c' i = 0 := by
        apply ih his c'
        intro u v huv
        have full :
            (∑ k ∈ insert i (insert j S), c' k * a k ^ u * b k ^ v) = 0 := by
          calc
            _ = (∑ k ∈ insert i (insert j S), c k * d k * a k ^ u * b k ^ v) -
                d j * (∑ k ∈ insert i (insert j S), c k * a k ^ u * b k ^ v) := by
                  rw [mul_sum, ← sum_sub_distrib]
                  exact sum_congr rfl fun _ _ => by unfold c'; ring
            _ = 0 := by rw [shift u v huv, grid u v (by omega), mul_zero, sub_zero]
        rw [insert_comm i j, sum_insert hjs] at full
        have hz : c' j = 0 := by simp [c']
        simpa only [hz, zero_mul, zero_add] using full
      exact (mul_eq_zero.mp vanish).resolve_right (sub_ne_zero.mpr hne)
    by_cases ha : a i = a j
    · apply step b (fun hb => hij (sep (Prod.ext ha hb)))
      intro u v huv
      rw [← grid u (v + 1) (by omega)]
      exact sum_congr rfl fun _ _ => by rw [pow_succ]; ring
    · apply step a ha
      intro u v huv
      rw [← grid (u + 1) v (by omega)]
      exact sum_congr rfl fun _ _ => by rw [pow_succ]; ring

variable [Fintype α]

/-- All monomials of total degree below the number of distinct nodes
already separate their coefficients. -/
theorem separate (a b c : α → K)
    (sep : Function.Injective (fun i => (a i, b i)))
    (grid : ∀ u v : ℕ, u + v < Fintype.card α →
      (∑ i, c i * a i ^ u * b i ^ v) = 0) : ∀ i, c i = 0 := by
  classical
  intro i
  apply isolate a b sep i (univ.erase i) (notMem_erase i univ) c
  intro u v huv
  rw [insert_erase (mem_univ i)]
  apply grid
  have h := card_erase_add_one (mem_univ i)
  rw [card_univ] at h
  omega

/-- Differences of neighboring moments detect every off-diagonal coefficient. -/
theorem offDiagonal (a b c : α → K)
    (sep : Function.Injective (fun i => (a i, b i)))
    (grid : ∀ u v : ℕ, u + v < Fintype.card α →
      (∑ i, c i * (a i - b i) * a i ^ u * b i ^ v) = 0) :
    ∀ i, a i ≠ b i → c i = 0 := by
  intro i h
  have hc := separate a b (fun j => c j * (a j - b j)) sep grid i
  exact (mul_eq_zero.mp hc).resolve_right (sub_ne_zero.mpr h)

/-- Any weights constant on the diagonal recover the total times that value. -/
theorem weighted (a b c w : α → K) (d : K)
    (sep : Function.Injective (fun i => (a i, b i)))
    (grid : ∀ u v : ℕ, u + v < Fintype.card α →
      (∑ i, c i * (a i - b i) * a i ^ u * b i ^ v) = 0)
    (hw : ∀ i, a i = b i → w i = d) :
    (∑ i, c i * w i) = (∑ i, c i) * d := by
  rw [sum_mul]
  apply sum_congr rfl
  intro i _
  by_cases h : a i = b i
  · rw [hw i h]
  · rw [offDiagonal a b c sep grid i h, zero_mul, zero_mul]

/-- Any weights vanishing on the diagonal have zero weighted sum. -/
theorem vanishing (a b c w : α → K)
    (sep : Function.Injective (fun i => (a i, b i)))
    (grid : ∀ u v : ℕ, u + v < Fintype.card α →
      (∑ i, c i * (a i - b i) * a i ^ u * b i ^ v) = 0)
    (hw : ∀ i, a i = b i → w i = 0) :
    (∑ i, c i * w i) = 0 := by
  rw [weighted a b c w 0 sep grid hw, mul_zero]

#print axioms separate
#print axioms offDiagonal
#print axioms weighted
#print axioms vanishing
end Jones.ProbeGrid
