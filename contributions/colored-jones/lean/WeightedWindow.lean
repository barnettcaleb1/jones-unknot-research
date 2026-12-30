import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Int.Basic

/-!
# Finite sums of shifted rows

The indexing starts at the lower cutoff after translation. Splitting
the same range in two ways makes the calculation independent of whether
the initial and terminal intervals overlap. The eventual row sum and
the two correction totals are hypotheses on the graded spaces.
-/
namespace Jones.WeightedWindow

open Finset

theorem telescope (L : ℕ → ℤ) (N q : ℕ) :
    ∑ i ∈ range N, (L (i + q) - L i) =
      (∑ i ∈ range q, L (N + i)) - ∑ i ∈ range q, L i := by
  have h := sum_range_add L q N
  rw [Nat.add_comm q N, sum_range_add L N q] at h
  rw [sum_sub_distrib]
  have hshift : (∑ i ∈ range N, L (i + q)) = ∑ i ∈ range N, L (q + i) :=
    sum_congr rfl fun i _ => by rw [Nat.add_comm i q]
  rw [hshift]
  omega

/-- Subtract the same baseline from the Floer count and the terminal
window. The remaining two contributions each have total w. -/
theorem constant_term (L F a b : ℕ → ℤ) (N q : ℕ) (_positive : 0 < q)
    (shift v T w : ℤ)
    (rows : ∀ i < N, F i = L (i + q) - L i + a i + b i)
    (initial : ∀ i < q, L i = 0)
    (terminal : (∑ i ∈ range q, L (N + i)) = (N : ℤ) - shift)
    (ha : (∑ i ∈ range N, a i) = w)
    (hb : (∑ i ∈ range N, b i) = w)
    (total : (∑ i ∈ range N, F i) = (N : ℤ) - shift + v + T) :
    T + v = 2 * w := by
  have first : (∑ i ∈ range q, L i) = 0 :=
    sum_eq_zero fun i hi => initial i (mem_range.mp hi)
  have h : (∑ i ∈ range N, F i) =
      ∑ i ∈ range N, (L (i + q) - L i + a i + b i) :=
    sum_congr rfl fun i hi => rows i (mem_range.mp hi)
  rw [total, sum_add_distrib, sum_add_distrib, telescope, terminal, first, ha, hb] at h
  omega

#print axioms telescope
#print axioms constant_term
end Jones.WeightedWindow
