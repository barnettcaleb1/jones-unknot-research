import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Int.Order.Basic
import Mathlib.Tactic.Ring

/-!
# Quantum dispersion from a matching with torsion costs

We enumerate the directed edges once. Their disjointness in the original
table and the equality of the total weight to torsion length are inputs.
The distances below omit the unmatched point, which costs a nonnegative
amount. Integer centers suffice for a minimum over real centers.
-/
namespace Jones.MinusCost
open Finset

variable {ι : Type*} [Fintype ι]

def spread (x y : ι → ℤ) (c : ℤ) := ∑ i, (|x i - c| + |y i - c|)

theorem distance (x y c : ℤ) : y-x ≤ |x-c| + |y-c| := by
  have a := neg_le_abs (x-c)
  have b := le_abs_self (y-c)
  omega

theorem cost (x y l : ι → ℤ) (c b : ℤ) (step : ∀ i, b+l i ≤ y i-x i) :
    (Fintype.card ι : ℤ)*b + ∑ i, l i ≤ spread x y c := by
  calc
    _ = ∑ i, (b + l i) := by simp [sum_add_distrib]
    _ ≤ _ := sum_le_sum fun i _ => (step i).trans (distance (x i) (y i) c)

/-- s is the dimension of the joint kernel, t the dimension of the
coinvariants, and r the rank of the induced second-order map. -/
theorem four {s t r : ℕ} (hs : 0 < s) (ht : 0 < t)
    (rs : r ≤ s) (rt : r ≤ t) (small : s = 1 → t = 1 → r = 0) :
    4 ≤ 2*(s+t-r) := by omega

theorem matched_bounds (x y h k l : ι → ℤ) (c d B : ℤ)
    (height : ∀ i, 3 ≤ k i - h i)
    (quantum : ∀ i, y i - x i = k i - h i - 1 + l i)
    (torsion : 2*B ≤ ∑ i, l i) :
    2*(Fintype.card ι : ℤ) + 2*B ≤ spread x y c ∧
    3*(Fintype.card ι : ℤ) ≤ spread h k d := by
  constructor
  · have r := cost x y l c 2 (fun i => by have := height i; have := quantum i; omega)
    omega
  · have r := cost h k (fun _ => 0) d 3 (fun i => by simpa using height i)
    simpa [mul_comm] using r

#print axioms distance
#print axioms cost
#print axioms four
#print axioms matched_bounds
end Jones.MinusCost
