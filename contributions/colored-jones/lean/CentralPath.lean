import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators

/-!
# Cancelling the path through a top slot

Rows are measured from the plus quartet. A path from Alexander degree
g-1 to the indicated central slot has total exponents (1,g). The
upper neighbors, if present, have a vanishing outgoing coefficient.
A separate input supplies the nonzero top path and its uniqueness.
-/
namespace Jones.CentralPath

def center (g a r : ℤ) := a = 0 ∧ r = g - 2

def outer (g a : ℤ) := a = g ∨ a = -g ∨ a = g-1 ∨ a = 1-g

theorem classify {g a r u v : ℤ} (genus : 2 ≤ g)
    (u0 : 0 ≤ u) (u1 : u ≤ 1) (v0 : 0 ≤ v) (vg : v ≤ g)
    (first : 1 ≤ u+v) (second : 1 ≤ (1-u)+(g-v))
    (deg : r = u+v-1) (alex : a = g-1+u-v)
    (support : a = 0 ∨ ((r = 0 ∨ r = 1) ∧ outer g a))
    (dead : r = 1 → a = g-1 ∨ a = 1-g → False) :
    (a = g ∧ r = 0) ∨ (center g a r ∧ u = 0 ∧ v = g-1) := by
  have blocked : ¬ (r = 1 ∧ (a = g-1 ∨ a = 1-g)) := fun z => dead z.1 z.2
  unfold center
  unfold outer at support
  omega

/-- The sum may have arbitrarily many summands at the central degree. -/
theorem secondPath {ι R : Type*} [Fintype ι] [AddCommMonoid R]
    (term : ι → R) (a r : ι → ℤ) (g : ℤ) (top : ι)
    (one : term top ≠ 0)
    (sq : ∑ j, term j = 0)
    (uniq : ∀ j, a j = g → r j = 0 → j = top)
    (genus : 2 ≤ g)
    (paths : ∀ j, term j ≠ 0 →
      ∃ u v : ℤ, 0 ≤ u ∧ u ≤ 1 ∧ 0 ≤ v ∧ v ≤ g ∧
      1 ≤ u+v ∧ 1 ≤ (1-u)+(g-v) ∧ r j = u+v-1 ∧ a j = g-1+u-v)
    (support : ∀ j, term j ≠ 0 → a j = 0 ∨
      ((r j = 0 ∨ r j = 1) ∧ outer g (a j)))
    (dead : ∀ j, term j ≠ 0 → r j = 1 → a j = g-1 ∨ a j = 1-g → False) :
    ∃ j, term j ≠ 0 ∧ center g (a j) (r j) := by
  classical
  by_contra! no
  apply one
  rw [← sq]
  symm
  apply Finset.sum_eq_single_of_mem top (Finset.mem_univ top)
  intro j _ hj
  by_contra h
  obtain ⟨u,v,h₁,h₂,h₃,h₄,h₅,h₆,h₇,h₈⟩ := paths j h
  rcases classify genus h₁ h₂ h₃ h₄ h₅ h₆ h₇ h₈ (support j h) (dead j h) with t|t
  · exact hj (uniq j t.1 t.2)
  · exact no j h t.1

#print axioms classify
#print axioms secondPath
end Jones.CentralPath
