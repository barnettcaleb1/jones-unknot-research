import Mathlib.Data.Fintype.Card

/-!
# Capacity of a diagonal in an adjacent pairing

Each index is one slot, so equal degrees may have multiplicity. We assume
that all but one slot are paired across adjacent diagonals. The proof uses
only the sizes of a set and its image, without choosing arrow orientations.
-/

namespace Jones.DiagonalCapacity

open Finset

variable {α : Type*} [Fintype α] {D : α → ℤ} {τ : α → α}

structure Matching (D : α → ℤ) (τ : α → α) : Prop where
  invol : Function.Involutive τ
  survivor : ∃! i, τ i = i
  step : ∀ i, τ i ≠ i → D (τ i) = D i - 1 ∨ D (τ i) = D i + 1

/-- The overlap of S and its image can contain only the unique survivor
when S contains no complete pair. -/
theorem capacity (pairs : Matching D τ) (S : Finset α)
    (indep : ∀ i ∈ S, τ i ∈ S → τ i = i) :
    2 * S.card ≤ Fintype.card α + 1 := by
  classical
  have fixed : ∀ i ∈ S ∩ S.image τ, τ i = i := by
    intro i hi
    obtain ⟨hiS, hiT⟩ := mem_inter.mp hi
    obtain ⟨k, hk, rfl⟩ := mem_image.mp hiT
    exact indep _ hiS (by rw [pairs.invol k]; exact hk)
  have overlap : (S ∩ S.image τ).card ≤ 1 := by
    obtain ⟨u, _, unique⟩ := pairs.survivor
    exact card_le_one.mpr fun i hi k hk =>
      (unique i (fixed i hi)).trans (unique k (fixed k hk)).symm
  have sizes := card_union_add_card_inter S (S.image τ)
  rw [card_image_of_injective S pairs.invol.injective] at sizes
  have upper := card_le_univ (S ∪ S.image τ)
  omega

/-- The indices in a particular diagonal degree. -/
def row (D : α → ℤ) (p : ℤ) : Finset α :=
  univ.filter fun i => D i = p

/-- For either residue, count the slots outside the occupied row and
its two neighboring rows. -/
def outside (D : α → ℤ) (p residue : ℤ) : Finset α :=
  univ.filter fun i =>
    D i ≠ p ∧ D i ≠ p-1 ∧ D i ≠ p+1 ∧ D i % 2 = residue % 2

/-- A row can be combined with either parity of its distant slots
without creating any pair within the resulting set. -/
theorem joint_capacity (pairs : Matching D τ) (p residue : ℤ) :
    2 * ((row D p).card + (outside D p residue).card) ≤ Fintype.card α + 1 := by
  classical
  have dis : Disjoint (row D p) (outside D p residue) := by
    apply disjoint_left.mpr
    intro i hi ho
    exact (mem_filter.mp ho).2.1 (mem_filter.mp hi).2
  rw [← card_union_of_disjoint dis]
  apply capacity pairs
  intro i hi ht
  by_contra h
  have step := pairs.step i h
  simp only [row, outside, mem_union, mem_filter, mem_univ, true_and] at hi ht
  omega

/-- At most one slot of each parity remains outside the three rows. -/
theorem outside_bound (pairs : Matching D τ) (small : Fintype.card α ≤ 9)
    {p : ℤ} (quartet : 4 ≤ (row D p).card) (residue : ℤ) :
    (outside D p residue).card ≤ 1 := by
  have := joint_capacity pairs p residue
  omega

/-- At most one further slot has the parity of the quartet. -/
theorem same_parity (pairs : Matching D τ) (small : Fintype.card α ≤ 9)
    {p : ℤ} (quartet : 4 ≤ (row D p).card) :
    (univ.filter fun i => D i ≠ p ∧ D i % 2 = p % 2).card ≤ 1 := by
  refine (card_le_card ?_).trans (outside_bound pairs small quartet p)
  intro i hi
  simp only [outside, mem_filter, mem_univ, true_and] at hi ⊢
  omega

/-- At most one slot of opposite parity lies off the adjacent rows. -/
theorem opposite_parity (pairs : Matching D τ) (small : Fintype.card α ≤ 9)
    {p : ℤ} (quartet : 4 ≤ (row D p).card) :
    (univ.filter fun i => D i % 2 ≠ p % 2 ∧ D i ≠ p-1 ∧ D i ≠ p+1).card ≤ 1 := by
  refine (card_le_card ?_).trans (outside_bound pairs small quartet (p+1))
  intro i hi
  simp only [outside, mem_filter, mem_univ, true_and] at hi ⊢
  omega

/-- In a space of rank at most nine, every other repeated diagonal
must be adjacent to a diagonal containing a quartet. -/
theorem repeated_row (pairs : Matching D τ) (small : Fintype.card α ≤ 9)
    {p q : ℤ} (quartet : 4 ≤ (row D p).card)
    (diff : q ≠ p) (twice : 2 ≤ (row D q).card) :
    q = p-1 ∨ q = p+1 := by
  by_contra h
  have inc : row D q ⊆ outside D p q := by
    intro i hi
    simp only [row, outside, mem_filter, mem_univ, true_and] at hi ⊢
    omega
  have bound := (card_le_card inc).trans (outside_bound pairs small quartet q)
  omega

end Jones.DiagonalCapacity

#print axioms Jones.DiagonalCapacity.capacity
#print axioms Jones.DiagonalCapacity.joint_capacity
#print axioms Jones.DiagonalCapacity.outside_bound
#print axioms Jones.DiagonalCapacity.same_parity
#print axioms Jones.DiagonalCapacity.opposite_parity
#print axioms Jones.DiagonalCapacity.repeated_row
