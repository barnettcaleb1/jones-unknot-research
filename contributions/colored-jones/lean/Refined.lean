import Support

/-!
A refinement by counting the ordered bases of each two-dimensional space.
The fibre lower bound is supplied by the graph argument.
-/
namespace Jones.Support
open Finset

variable {C S : Type*} [Fintype C] [Fintype S] [DecidableEq S]

private theorem byFibre {A : Type*} [Fintype A] (w : S → ℕ) (f : A → S) :
    (∑ s, #{x | f x = s} * w s) = ∑ x, w (f x) := by
  rw [← sum_fiberwise univ f (fun x => w (f x))]
  apply sum_congr rfl
  intro s _
  calc
    _ = ∑ _x ∈ univ.filter (fun x => f x = s), w s := by
      rw [sum_const, nsmul_eq_mul, Nat.cast_id]
    _ = _ := by
      apply sum_congr rfl
      intro x hx
      rw [(mem_filter.mp hx).2]

/-- A support has at least six representatives after adding the corrections
for single cycles and the empty support. Weights need only be nonnegative. -/
theorem weighted (w : S → ℕ) (rep : C × C → S) (single : C → S) (e : S)
    (fibres : ∀ s, 6 ≤ #{p | rep p = s} + 3 * #{c | single c = s} +
      (if s = e then 2 else 0)) :
    6 * (∑ s, w s) ≤ (∑ p, w (rep p)) + 3 * (∑ c, w (single c)) + 2 * w e := by
  rw [mul_sum]
  calc
    _ ≤ ∑ s, (#{p | rep p = s} + 3 * #{c | single c = s} +
        (if s = e then 2 else 0)) * w s := by
      exact sum_le_sum (fun s _ => Nat.mul_le_mul_right _ (fibres s))
    _ = _ := by
      simp only [add_mul, mul_assoc, ite_mul, zero_mul, sum_add_distrib]
      rw [← mul_sum, byFibre, byFibre, sum_ite_eq']
      simp

omit [Fintype S] [DecidableEq S] in
private theorem sumBound {A : Type*} [Fintype A] (w : S → ℕ) (f : A → S)
    (v : A → ℕ) (bound : ∀ x, w (f x) ≤ 2 * v x + 1) :
    (∑ x, w (f x)) ≤ 2 * (∑ x, v x) + Fintype.card A := by
  calc
    _ ≤ ∑ x, (2 * v x + 1) := sum_le_sum (fun x _ => bound x)
    _ = _ := by
      rw [sum_add_distrib, ← mul_sum, sum_const, card_univ, nsmul_eq_mul,
          Nat.cast_id, mul_one]

/-- The refined bound with denominators cleared. Take the weight to be
twice the cycle rank plus one, and the coordinates to be the non-tree edges. -/
theorem refinedCount {D : ℕ} (s : C → Finset (Fin D)) (w : S → ℕ)
    (rep : C × C → S) (single : C → S) (e : S)
    (size : Fintype.card C = 2 ^ D)
    (half : ∀ i, 2 * #{c | i ∈ s c} = Fintype.card C)
    (fibres : ∀ t, 6 ≤ #{p | rep p = t} + 3 * #{c | single c = t} +
      (if t = e then 2 else 0))
    (pairBound : ∀ p, w (rep p) ≤ 2 * (visible s p).card + 1)
    (singleBound : ∀ c, w (single c) ≤ 2 * (s c).card + 1)
    (emptyBound : w e ≤ 1) :
    12 * (∑ t, w t) ≤ (2 + 3 * D) * 4 ^ D + 6 * (1 + D) * 2 ^ D + 4 := by
  have singleTotal : 2 * (∑ c, (s c).card) = D * Fintype.card C := by
    have doubleCount : (∑ c, (s c).card) = ∑ i, #{c | i ∈ s c} := by
      simp only [card_filter]
      rw [sum_comm (s := (univ : Finset (Fin D)))]
      simp
    rw [doubleCount, mul_sum]
    simp_rw [half]
    rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_id]
  have singles := sumBound w single (fun c => (s c).card) singleBound
  rw [singleTotal, size] at singles
  have pairSize : Fintype.card (C × C) = 4 ^ D := by
    rw [Fintype.card_prod, size, ← mul_pow]
    rfl
  have pairTotal := incidence s half
  rw [pairSize] at pairTotal
  have pairs := sumBound w rep (fun p => (visible s p).card) pairBound
  rw [pairSize] at pairs
  have cover := weighted w rep single e fibres
  rw [add_mul, mul_assoc 6, add_mul 1 D, one_mul]
  omega

#print axioms weighted
#print axioms refinedCount
end Jones.Support
