import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

/-!
Avoiding an arrangement on a finite integer grid.
Insert the forms in any order. For a new form, vary a single coordinate
that occurs in it. Each earlier form excludes at most one choice.
-/
namespace Jones.BoundGrid
open Finset

variable {ι J : Type*} [Fintype J]

def form (a : J → ℤ) (b : ℤ) (x : J → ℤ) : ℤ := b + ∑ j, a j * x j

private theorem move [DecidableEq J] (a : J → ℤ) (b : ℤ) (x : J → ℤ)
    (j : J) (t : ℤ) :
    form a b (Function.update x j t) = form a b x + (t - x j) * a j := by
  have eq : (∑ k ∈ univ.erase j, a k * Function.update x j t k) =
      ∑ k ∈ univ.erase j, a k * x k := by
    apply sum_congr rfl
    intro k hk
    rw [Function.update_of_ne (ne_of_mem_erase hk)]
  unfold form
  rw [← add_sum_erase univ (fun k => a k * Function.update x j t k) (mem_univ j),
      ← add_sum_erase univ (fun k => a k * x k) (mem_univ j),
      eq, Function.update_self]
  ring

/-- A grid with more choices per coordinate than nonconstant affine
equations has a point at which none of the equations hold. -/
theorem avoid (E : J → Finset ℤ) (S : Finset ι) (a : ι → J → ℤ) (b : ι → ℤ)
    (size : ∀ j, S.card < (E j).card)
    (active : ∀ i ∈ S, ∃ j, a i j ≠ 0) :
    ∃ x : J → ℤ, (∀ j, x j ∈ E j) ∧ ∀ i ∈ S, form (a i) (b i) x ≠ 0 := by
  classical
  induction S using Finset.induction_on with
  | empty =>
    have existsVal : ∀ j, ∃ t, t ∈ E j :=
      fun j => card_pos.mp (Nat.zero_lt_of_lt (size j))
    choose x hx using existsVal
    exact ⟨x, hx, by simp⟩
  | @insert i S _ ih =>
    obtain ⟨x, hx, hgood⟩ := ih
      (fun j => lt_of_le_of_lt (card_le_card (subset_insert i S)) (size j))
      (fun l hl => active l (mem_insert_of_mem hl))
    obtain ⟨j, hj⟩ := active i (mem_insert_self i S)
    let bad (l : ι) := x j + (-form (a l) (b l) x) / a l j
    obtain ⟨t, ht, avoidBad⟩ := exists_mem_notMem_of_card_lt_card
      (lt_of_le_of_lt (card_image_le (s := insert i S) (f := bad)) (size j))
    refine ⟨Function.update x j t, ?_, ?_⟩
    · intro k
      by_cases hk : k = j
      · subst k
        rwa [Function.update_self]
      · rw [Function.update_of_ne hk]
        exact hx k
    · intro l hl hz
      rw [move] at hz
      by_cases ha : a l j = 0
      · have hs : l ∈ S := (mem_insert.mp hl).resolve_left (by
          intro e
          subst l
          exact hj ha)
        apply hgood l hs
        simpa [ha] using hz
      · have he : -form (a l) (b l) x = (t - x j) * a l j := by omega
        apply avoidBad
        exact mem_image.mpr ⟨l, hl, by
          unfold bad
          rw [Int.ediv_eq_of_eq_mul_left ha he]
          omega⟩

#print axioms avoid
end Jones.BoundGrid
