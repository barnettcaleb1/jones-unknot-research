import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Order.Lemmas
import Mathlib.Tactic.Ring

/-!
# Slopes of concentrated reduced homology

The column heights of the free ideal are input as positive lengths.
The mapping cone formula and its parity identification are external.
-/

namespace Jones.ParitySlopes
open Finset

/-- Two intervals of residues counted from opposite ends. -/
theorem layer (a b p : ℤ) (ha : 0 ≤ a) (hb : 0 ≤ b) (hp : 0 ≤ p) :
    a+b-(min a p + min b p - max 0 (min a p + min b p - p)) =
      max 0 (a+b-p) := by omega

variable {ι : Type*} [Fintype ι]

/-- The parameters l i are the odd lengths 2νᵢ − 1. -/
def excess (l : ι → ℤ) (p q : ℤ) : ℤ := ∑ i, max 0 (q*l i - p)

theorem excess_nonneg (l : ι → ℤ) (p q : ℤ) : 0 ≤ excess l p q :=
  Finset.sum_nonneg (fun _ _ => le_max_left _ _)

theorem vanish (l : ι → ℤ) (p q : ℤ) :
    excess l p q = 0 ↔ ∀ i, q*l i ≤ p := by
  unfold excess
  rw [Finset.sum_eq_zero_iff_of_nonneg (fun i _ => le_max_left (0:ℤ) (q*l i-p))]
  simp only [mem_univ, forall_true_left]
  constructor
  · intro h i
    have := h i
    omega
  · intro h i
    have := h i
    omega

/-- Which values have a zero in one of the two parities? -/
theorem concentrated (l : ι → ℤ) (p q E O : ℤ) (hq : 0 < q) (ho : 0 ≤ O) :
    (q*E = 0 ∨ q*O + excess l p q = 0) ↔
      E = 0 ∨ (O = 0 ∧ ∀ i, q*l i ≤ p) := by
  have hn := excess_nonneg l p q
  have hz := vanish l p q
  have hm := mul_nonneg hq.le ho
  have hq' : q ≠ 0 := ne_of_gt hq
  rw [← hz, mul_eq_zero, or_iff_right hq']
  constructor
  · rintro (h|h)
    · exact Or.inl h
    · have hh : q*O = 0 := by omega
      exact Or.inr ⟨(mul_eq_zero.mp hh).resolve_left hq', by omega⟩
  · rintro (h|⟨rfl,h⟩)
    · exact Or.inl h
    · exact Or.inr (by simp [h])


theorem first_difference (l : ι → ℤ) (p : ℤ) :
    excess l p 1 - excess l (p+1) 1 = ∑ i, if p < l i then (1 : ℤ) else 0 := by
  unfold excess
  rw [← sum_sub_distrib]
  refine sum_congr rfl (fun i _ => ?_)
  split <;> omega

theorem first_layer (l : ι → ℤ) (pos : ∀ i, 1 ≤ l i) :
    excess l 1 2 - 2 * excess l 1 1 = Fintype.card ι := by
  unfold excess
  rw [mul_sum, ← sum_sub_distrib]
  have h : ∀ i, max 0 (2*l i - 1) - 2*max 0 (1*l i - 1) = 1 := by
    intro i
    have := pos i
    omega
  simp_rw [h]
  simp

theorem reciprocal (l : ι → ℤ) (pos : ∀ i, 1 ≤ l i) (q E O a : ℤ) (hq : 0 < q)
    (euler : (∑ i, l i) + O = E + a) :
    q*O + excess l 1 q = q*(E+a) - Fintype.card ι := by
  have h : ∀ i, 0 ≤ q*l i - 1 := by
    intro i
    have := mul_le_mul_of_nonneg_left (pos i) hq.le
    omega
  unfold excess
  simp_rw [fun i => max_eq_right (h i)]
  rw [sum_sub_distrib, ← mul_sum, ← euler]
  simp
  ring

#print axioms layer
#print axioms excess_nonneg
#print axioms vanish
#print axioms concentrated
#print axioms first_difference
#print axioms first_layer
#print axioms reciprocal
end Jones.ParitySlopes
