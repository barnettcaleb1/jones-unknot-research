import MinusCost

/-!
# The diagonal specialization and its mirror

The input rows run in order of increasing negative D, starting with an empty
row. The kernel at row i contributes to the cone at i and i+1. The Hilbert
tail and mirror duality are hypotheses coming from the polynomial complex.
-/
namespace Jones.DiagonalLength
open Finset

theorem telescope (L W F : ℕ → ℤ) (n : ℕ) (first : L 0 = 0) (empty : W 0 = 0)
    (rows : ∀ i < n, F i = L (i+1) - L i + W i + W (i+1)) :
    ∑ i ∈ range n, F i = L n + 2 * ∑ i ∈ range n, W i + W n := by
  induction n with
  | zero => simp [first, empty]
  | succ n ih =>
    rw [sum_range_succ, sum_range_succ, ih (fun i hi => rows i (by omega)), rows n (by omega)]
    omega

theorem balance (L W F : ℕ → ℤ) (n : ℕ) (v T : ℤ)
    (first : L 0 = 0) (empty : W 0 = 0) (last : W n = 0)
    (rows : ∀ i < n, F i = L (i+1) - L i + W i + W (i+1))
    (tail : ∑ i ∈ range n, F i = L n + v + T) :
    T + v = 2 * ∑ i ∈ range n, W i := by
  have := telescope L W F n first empty rows
  omega

theorem mirror {T v w w' : ℤ} (k : T + v = 2*w) (m : T - v = 2*w') :
    T = w+w' ∧ v = w-w' := by omega

/-- The polynomial torsion has p even and q odd Maslov slots.
A zero kernel kills all of them by nilpotence. The remaining alternative
for a nontrivial knot would be a nonzero ideal defect b. -/
theorem forced_kernel {w a b p q : ℤ} (nonneg : 0 ≤ w) (conway : a = b - (p-q))
    (small : a ≤ 0) (nonzero : 0 < b ∨ 0 < p+q)
    (slots : 0 ≤ p ∧ 0 ≤ q) (nilpotent : w = 0 → p+q = 0) : 0 < w := by
  by_contra h
  have := nilpotent (by omega)
  omega

/-- Use the mirror sum instead of the total length in the quantum bound. -/
theorem quantum {ι : Type*} [Fintype ι] (x y h k l : ι → ℤ) (c v w w' : ℤ)
    (height : ∀ i, 3 ≤ k i - h i)
    (step : ∀ i, y i - x i = k i - h i - 1 + l i)
    (first : (∑ i, l i) + v = 2*w) (other : (∑ i, l i) - v = 2*w') :
    2*(Fintype.card ι : ℤ) + (w+w') ≤ MinusCost.spread x y c := by
  have t := (mirror first other).1
  have s := MinusCost.cost x y l c 2 (fun i => by have := height i; have := step i; omega)
  omega

#print axioms telescope
#print axioms balance
#print axioms mirror
#print axioms forced_kernel
#print axioms quantum
end Jones.DiagonalLength
