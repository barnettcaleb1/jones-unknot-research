import ProbeGrid
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Ring.Int

/-!
The fourth-order defect is measured over the integers, independently of
the coefficient field. Deriving the diagonal defect equation for actual
satellites and justifying their grouping are separate inputs.
-/
namespace Jones.Channel
open Finset

def defect (n : ℕ) : ℤ :=
  (n : ℤ) * ((n : ℤ) + 2) * ((n : ℤ) - 1) * ((n : ℤ) + 3)

/-- With dimension n+1, this is the product of the differences from
the two lowest squared dimensions. -/
theorem factor (n : ℕ) :
    defect n = (((n : ℤ) + 1)^2 - 1) * (((n : ℤ) + 1)^2 - 4) := by
  unfold defect
  ring

private theorem sign (n : ℕ) : 0 ≤ defect n := by
  by_cases h : n = 0
  · simp [h, defect]
  · unfold defect
    exact mul_nonneg (mul_nonneg (mul_nonneg (by omega) (by omega)) (by omega)) (by omega)

private theorem low (n : ℕ) : defect n = 0 ↔ n ≤ 1 := by
  constructor
  · intro hz
    by_contra h
    have hp : 0 < defect n :=
      mul_pos (mul_pos (mul_pos (by omega) (by omega)) (by omega)) (by omega)
    exact (ne_of_gt hp) hz
  · intro h
    rcases (show n = 0 ∨ n = 1 by omega) with e | e <;> simp [e, defect]

variable {I : Type*} [Fintype I]

/-- No cancellation between the integer defects of different slots. -/
theorem lowest (n : I → ℕ) :
    (∑ i, defect (n i)) = 0 ↔ ∀ i, n i ≤ 1 := by
  constructor
  · intro hz i
    have h : defect (n i) ≤ ∑ j, defect (n j) :=
      single_le_sum (f := fun j => defect (n j)) (fun _ _ => sign _) (mem_univ i)
    rw [hz] at h
    exact (low _).mp (le_antisymm h (sign _))
  · intro h
    exact sum_eq_zero (fun i _ => (low _).mpr (h i))

variable {α K : Type*}

/-- All diagonal nodes have the same vector of heights, fixed by parity. -/
theorem diagonal (a b : α → K) (n : α → I → ℕ) (p : I → ℕ)
    (parity : ∀ j i, n j i % 2 = p i)
    (jet : ∀ j, a j = b j → (∑ i, defect (n j i)) = 0) :
    ∀ j, a j = b j → n j = p := by
  intro j h
  funext i
  have hlow := (lowest (n j)).mp (jet j h) i
  exact (Nat.mod_eq_of_lt (show n j i < 2 by omega)).symm.trans (parity j i)

variable [Fintype α] [Field K]

/-- A common value for the lowest assignment suffices, even when the
weights are functions of the entire node. -/
theorem weighted (a b c w : α → K) (d : K) (n : α → I → ℕ) (p : I → ℕ)
    (parity : ∀ j i, n j i % 2 = p i)
    (jet : ∀ j, a j = b j → (∑ i, defect (n j i)) = 0)
    (sep : Function.Injective (fun j => (a j, b j)))
    (grid : ∀ u v : ℕ, u + v < Fintype.card α →
      (∑ j, c j * (a j - b j) * a j ^ u * b j ^ v) = 0)
    (hw : ∀ j, n j = p → w j = d) :
    (∑ j, c j * w j) = (∑ j, c j) * d :=
  ProbeGrid.weighted a b c w d sep grid
    (fun j h => hw j (diagonal a b n p parity jet j h))

/-- Independent slot weights can be chosen after the moment tests. -/
theorem products (a b c : α → K) (n : α → I → ℕ) (p : I → ℕ)
    (parity : ∀ j i, n j i % 2 = p i)
    (jet : ∀ j, a j = b j → (∑ i, defect (n j i)) = 0)
    (sep : Function.Injective (fun j => (a j, b j)))
    (grid : ∀ u v : ℕ, u + v < Fintype.card α →
      (∑ j, c j * (a j - b j) * a j ^ u * b j ^ v) = 0)
    (W : I → ℕ → K) :
    (∑ j, c j * ∏ i, W i (n j i)) = (∑ j, c j) * ∏ i, W i (p i) := by
  apply weighted a b c (fun j => ∏ i, W i (n j i)) (∏ i, W i (p i)) n p parity jet sep grid
  intro j hj
  rw [hj]

#print axioms factor
#print axioms lowest
#print axioms diagonal
#print axioms weighted
#print axioms products
end Jones.Channel
