import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith

/-!
Counting pairs of reciprocal filling coefficients and colors. The row with
index r is a polynomial in the squared color, of degree at most r. Its top
coefficient is the r-th derivative of the slope polynomial times a unit.
The geometric input and the construction of these rows are in the paper.
-/
namespace Jones.Surgery
open Polynomial

variable {F : Type} [Field F] [CharZero F]

theorem first_derivative {p : F[X]} (hp : p ≠ 0) (x : F) :
    (derivative^[p.rootMultiplicity x] p).eval x ≠ 0 := by
  intro h
  have ht : p.rootMultiplicity x < p.rootMultiplicity x := by
    apply lt_rootMultiplicity_of_isRoot_iterate_derivative hp
    intro i hi
    rcases hi.eq_or_lt with eq | lt
    · rw [eq]
      exact h
    · exact isRoot_iterate_derivative_of_lt_rootMultiplicity lt
  exact (lt_irrefl _ ht)

structure Rows (p : F[X]) (x : F) where
  row : ℕ → F[X]
  bound : ∀ r, (row r).natDegree ≤ r
  diagonal : ∀ r, ∃ u : F, u ≠ 0 ∧
    (row r).coeff r = u * (derivative^[r] p).eval x

theorem one_slope {p : F[X]} (hp : p ≠ 0) {x : F}
    (a : Rows p x) (colors : Finset F)
    (zero : ∀ z ∈ colors, ∀ r, (a.row r).eval z = 0) :
    colors.card ≤ p.rootMultiplicity x := by
  by_contra! hn
  let e := p.rootMultiplicity x
  have hz : a.row e = 0 := eq_zero_of_natDegree_lt_card_of_eval_eq_zero'
    (a.row e) colors (fun z h => zero z h e) (lt_of_le_of_lt (a.bound e) hn)
  obtain ⟨u, hu, eq⟩ := a.diagonal e
  rw [hz, coeff_zero] at eq
  exact mul_ne_zero hu (first_derivative hp x) eq.symm

theorem count {p : F[X]} (hp : p ≠ 0)
    (slopes : Finset F) (a : ∀ x, Rows p x) (colors : F → Finset F)
    (zero : ∀ x ∈ slopes, ∀ z ∈ colors x, ∀ r, ((a x).row r).eval z = 0) :
    ∑ x ∈ slopes, (colors x).card ≤ p.natDegree := by
  classical
  calc
    _ ≤ ∑ x ∈ slopes, p.roots.count x := by
      refine Finset.sum_le_sum (fun x hx => ?_)
      rw [count_roots]
      exact one_slope hp (a x) _ (zero x hx)
    _ ≤ ∑ x ∈ slopes ∪ p.roots.toFinset, p.roots.count x :=
      Finset.sum_le_sum_of_subset_of_nonneg Finset.subset_union_left
        (by intros; exact Nat.zero_le _)
    _ = p.roots.card := Multiset.sum_count_eq_card
      (by intro x hx; exact Finset.mem_union_right _ (Multiset.mem_toFinset.mpr hx))
    _ ≤ _ := card_roots' p

end Jones.Surgery
#print axioms Jones.Surgery.first_derivative
#print axioms Jones.Surgery.one_slope
#print axioms Jones.Surgery.count
