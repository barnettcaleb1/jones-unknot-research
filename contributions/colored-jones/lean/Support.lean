import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Ring

/-!
Counting supports of pairs of cycles. The construction of the cycle space,
the covering of supports and the estimate on their ranks are paper inputs.
Only the individual coordinate counts are needed.
-/
namespace Jones.Support
open Finset

variable {D : ℕ} {C T : Type*} [Fintype C] [Fintype T]

/-- The visible coordinates of the union of two cycles. -/
def visible (s : C → Finset (Fin D)) (p : C × C) : Finset (Fin D) :=
  s p.1 ∪ s p.2

/-- A balanced coordinate occurs in three quarters of all ordered pairs. -/
theorem coordinate (s : C → Finset (Fin D)) (i : Fin D)
    (h : 2 * #{c | i ∈ s c} = Fintype.card C) :
    4 * #{p : C × C | i ∈ visible s p} = 3 * Fintype.card (C × C) := by
  let A := univ.filter fun c => i ∉ s c
  have half : 2 * A.card = Fintype.card C := by
    have eq := card_filter_add_card_filter_not (s := univ) (fun c => i ∈ s c)
    rw [card_univ] at eq
    unfold A
    omega
  have missing : (univ.filter fun p => i ∉ visible s p) = A ×ˢ A := by
    ext p
    simp [visible, A]
  have total := card_filter_add_card_filter_not (s := univ) (fun p => i ∈ visible s p)
  rw [missing, card_product, card_univ] at total
  have four : Fintype.card (C × C) = 4 * (A.card * A.card) := by
    rw [Fintype.card_prod, ← half]
    ring
  omega

/-- Count incidences in the two orders, allowing dependent coordinates. -/
theorem incidence (s : C → Finset (Fin D))
    (half : ∀ i, 2 * #{c | i ∈ s c} = Fintype.card C) :
    4 * (∑ p, (visible s p).card) = 3 * D * Fintype.card (C × C) := by
  have doubleCount : (∑ p, (visible s p).card) =
      ∑ i, #{p : C × C | i ∈ visible s p} := by
    simp only [card_filter]
    rw [sum_comm (s := (univ : Finset (Fin D)))]
    simp
  rw [doubleCount, mul_sum]
  simp_rw [fun i => coordinate s i (half i)]
  simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_id]
  ring

/-- Different supports require different representatives. The relation may
be partial, and the rank estimate need only hold for one witness per support. -/
theorem count (s : C → Finset (Fin D)) (β : T → ℕ) (rep : C × C → T → Prop)
    (size : Fintype.card C = 2 ^ D)
    (half : ∀ i, 2 * #{c | i ∈ s c} = Fintype.card C)
    (unique : ∀ p t u, rep p t → rep p u → t = u)
    (cover : ∀ t, ∃ p, rep p t ∧ β t ≤ (visible s p).card) :
    2 * (∑ t, (2 * β t + 1)) ≤ 2 * 4 ^ D + 3 * D * 4 ^ D := by
  classical
  choose f hf hb using cover
  have inj : Function.Injective f := by
    intro t u eq
    exact unique (f u) t u (eq ▸ hf t) (hf u)
  have bound : (∑ t, (2 * β t + 1)) ≤ ∑ p, (2 * (visible s p).card + 1) := by
    calc
      _ ≤ ∑ t, (2 * (visible s (f t)).card + 1) := by
        apply sum_le_sum
        intro t _
        have := hb t
        omega
      _ = ∑ p ∈ univ.image f, (2 * (visible s p).card + 1) :=
        by rw [sum_image inj.injOn]
      _ ≤ _ := sum_le_sum_of_subset (subset_univ _)
  have pairs : Fintype.card (C × C) = 4 ^ D := by
    rw [Fintype.card_prod, size, ← mul_pow]
    rfl
  have total := incidence s half
  rw [pairs] at total
  conv_rhs at bound =>
    rw [sum_add_distrib, ← mul_sum, sum_const, card_univ, pairs, nsmul_eq_mul,
        Nat.cast_id, mul_one]
  omega

#print axioms coordinate
#print axioms incidence
#print axioms count
end Jones.Support
