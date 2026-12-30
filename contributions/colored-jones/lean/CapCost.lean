import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# The length cost of specialization at a cap

Take integer degrees, and a finite list of single-copy bar lengths.
Tail index j=0 counts all positive lengths. The tensor calculation uses
four times the total of the single lengths and of the pairwise minima,
including diagonal pairs. The geometric interpretation of the lengths
and the two input index identities are separate hypotheses.
-/
namespace Jones.CapCost
open Finset

variable {A B k e x y D : ℤ}

theorem shifts (hx : 0 ≤ x) (hy : 0 ≤ y)
    (pos : A - B + k - e = 2*x) (neg : A - B - k + e = 2*y) :
    A - B = x + y ∧ |k - e| ≤ A - B ∧ B + |e| ≤ A + |k| := by
  have h : |k - e| ≤ A - B := abs_le.mpr ⟨by omega, by omega⟩
  have he : |e| ≤ |k - e| + |k| := by
    rw [abs_sub_comm]
    simpa using abs_add_le (e - k) k
  exact ⟨by omega, h, by omega⟩

variable {ι : Type*} [Fintype ι] (l : ι → ℕ)

def ind (a j : ℕ) : ℤ := if j < a then 1 else 0

def count (j : ℕ) : ℤ := ∑ i, ind (l i) j

def tensor : ℤ := 4 * ((∑ i, (l i : ℤ)) +
  ∑ i, ∑ k, (min (l i) (l k) : ℕ))

def extra (c : ℤ) := (1 + 2*c)^2 - 1

def tail (m : ℕ) := ∑ j ∈ range m, extra (count l (j+1))

variable {m : ℕ}

theorem ind_sum {a : ℕ} (ha : a ≤ m) :
    (∑ j ∈ range m, ind a j) = (a : ℤ) := by
  have eq : (range m).filter (fun j => j < a) = range a := by
    ext j
    simp only [mem_filter, mem_range]
    omega
  simp only [ind, ← sum_filter, eq]
  simp

theorem count_sum (hl : ∀ i, l i ≤ m) :
    (∑ j ∈ range m, count l j) = ∑ i, (l i : ℤ) := by
  unfold count
  rw [sum_comm]
  exact sum_congr rfl fun i _ => ind_sum (hl i)

theorem squares (hl : ∀ i, l i ≤ m) :
    (∑ j ∈ range m, (count l j)^2) =
      ∑ i, ∑ k, ((min (l i) (l k) : ℕ) : ℤ) := by
  have meet (i k : ι) (j : ℕ) :
      ind (l i) j * ind (l k) j = ind (min (l i) (l k)) j := by
    simp only [ind, lt_min_iff]
    split_ifs <;> simp_all
  simp only [count, sq, sum_mul, mul_sum, meet]
  rw [sum_comm]
  apply sum_congr rfl
  intro i _
  rw [sum_comm]
  apply sum_congr rfl
  intro k _
  rw [min_comm (l k)]
  exact ind_sum ((min_le_left _ _).trans (hl i))

theorem tensor_formula (hl : ∀ i, l i ≤ m) :
    tensor l = 4 * (∑ j ∈ range m, (count l j + (count l j)^2)) ∧
    tensor l = ∑ j ∈ range m, extra (count l j) := by
  have h : tensor l = 4 * (∑ j ∈ range m, (count l j + (count l j)^2)) := by
    rw [sum_add_distrib, count_sum l hl, squares l hl]
    simp [tensor]
  refine ⟨h, ?_⟩
  rw [h, mul_sum]
  exact sum_congr rfl fun i _ => by unfold extra; ring

theorem extra_lower (c : ℤ) (hc : 0 ≤ c) : 8*c ≤ extra c := by
  have aux : 0 ≤ c * (c - 1) := by
    by_cases h : c = 0
    · simp [h]
    exact mul_nonneg hc (by omega)
  unfold extra
  linarith

theorem count_nonneg (j : ℕ) : 0 ≤ count l j := by
  apply sum_nonneg
  intro i _
  unfold ind
  split <;> simp

theorem tail_nonneg (m : ℕ) : 0 ≤ tail l m := by
  refine sum_nonneg fun j _ => ?_
  have hn := count_nonneg l (j+1)
  exact (show 0 ≤ 8*count l (j+1) by omega).trans (extra_lower _ hn)

theorem tail_zero (hl : ∀ i, l i ≤ m+1) : tail l m = 0 ↔ ∀ i, l i ≤ 1 := by
  constructor
  · intro h i
    by_contra! hbig
    have hm : 0 < m := by have := hl i; omega
    have hc : 1 ≤ count l 1 := by
      have one : ind (l i) 1 = 1 := by simp [ind, hbig]
      rw [← one]
      refine single_le_sum (s := univ) (f := fun k => ind (l k) 1) ?_ (mem_univ i)
      intro k _
      unfold ind
      split <;> simp
    have high : extra (count l 1) ≤ tail l m := by
      refine single_le_sum (s := range m) (f := fun j => extra (count l (j+1)))
        ?_ (mem_range.mpr hm)
      intro j _
      have hn := count_nonneg l (j+1)
      exact (show 0 ≤ 8*count l (j+1) by omega).trans (extra_lower _ hn)
    have := extra_lower _ (count_nonneg l 1)
    omega
  · intro h
    apply sum_eq_zero
    intro j _
    have he : count l (j+1) = 0 := by
      apply sum_eq_zero
      intro i _
      simp [ind, show ¬ (j + 1 < l i) by have := h i; omega]
    simp [he, extra]

/-- Splitting the sum after its first term gives the rank-square term.
Lengths may be padded by zeros. -/
theorem rank_square (hl : ∀ i, l i ≤ m+1) :
    1 + tensor l = (1 + 2 * count l 0)^2 + tail l m := by
  rw [(tensor_formula l hl).2, sum_range_succ']
  unfold tail extra
  ring

/-- Exact excess, including the two-sided residual 2 min(x,y). The
identity A=D−1 is automatic when (D−1)/2 bars all have length two. -/
theorem cap_cost (hl : ∀ i, l i ≤ m+1) (hs : A = D-1) (hg : B = tensor l)
    (hx : 0 ≤ x) (hy : 0 ≤ y)
    (pos : A - B + k - e = 2*x) (neg : A - B - k + e = 2*y) :
    D = (1 + 2*count l 0)^2 + |k-e| + tail l m + 2*min x y ∧
    1 + |k-e| + (∑ j ∈ range (m+1), extra (count l j)) ≤ D ∧
    (1 + 2*count l 0)^2 + |k-e| + tail l m ≤ D ∧
    (D = (1 + 2*count l 0)^2 ↔ k = e ∧ (∀ i, l i ≤ 1) ∧ x = 0 ∧ y = 0) := by
  have ht := (tensor_formula l hl).2
  have hr := rank_square l hl
  have hn := tail_nonneg l m
  have ha : A - B = |k-e| + 2*min x y := by
    rw [abs_eq_max_neg]
    omega
  rw [← tail_zero l hl]
  rw [abs_eq_max_neg] at ha ⊢
  omega

#print axioms shifts
#print axioms count_sum
#print axioms squares
#print axioms tensor_formula
#print axioms tail_zero
#print axioms rank_square
#print axioms cap_cost

end Jones.CapCost
