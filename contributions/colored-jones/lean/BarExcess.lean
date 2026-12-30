import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Costs of specialization for two lists of bar lengths

Use zero-based indices, with b i and c i counting bars of length > i.
The input is prefix dominance, obtainable on paper by reducing modulo
each power of the bar variable. No topological assertion enters the code.
-/
namespace Jones.BarExcess
open Finset

def Prefix (b c : ℕ → ℤ) (n : ℕ) : Prop :=
  ∀ m ≤ n, 0 ≤ ∑ i ∈ range m, (b i - c i)

def cost (b c : ℕ → ℤ) (n : ℕ) :=
  ∑ i ∈ range n, (b i + b i ^ 2 - c i - c i ^ 2)

variable {b c : ℕ → ℤ} {n : ℕ}

/-- An Abel summation inequality using the first weight after the sum. -/
theorem weighted (h : Prefix b c n) (hc : Antitone c) :
    c n * (∑ i ∈ range n, (b i - c i)) ≤
      ∑ i ∈ range n, c i * (b i - c i) := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hw := ih (fun m hm => h m (hm.trans (Nat.le_succ n)))
    refine (mul_le_mul_of_nonneg_right (hc (Nat.le_succ n))
      (h _ (Nat.le_refl _))).trans ?_
    rw [sum_range_succ, sum_range_succ, mul_add]
    exact add_le_add_left hw _

theorem expand_cost (b c : ℕ → ℤ) (n : ℕ) :
    cost b c n =
      (∑ i ∈ range n, (b i - c i) ^ 2) +
      (∑ i ∈ range n, (b i - c i)) +
      2 * ∑ i ∈ range n, c i * (b i - c i) := by
  unfold cost
  rw [mul_sum, ← sum_add_distrib, ← sum_add_distrib]
  exact sum_congr rfl fun i _ => by ring

theorem square_bound (h : Prefix b c n) (hc : Antitone c) (hn : 0 ≤ c n) :
    (∑ i ∈ range n, (b i - c i) ^ 2) ≤ cost b c n := by
  have hp := h _ (Nat.le_refl _)
  have hw := (mul_nonneg hn hp).trans (weighted h hc)
  rw [expand_cost]
  linarith

theorem quadratic_bound (h : Prefix b c (n+1)) (hc : Antitone c) (hn : 0 ≤ c (n+1)) :
    (b 0 - c 0) * (b 0 - c 0 + 1) ≤ cost b c (n+1) := by
  have hw := (mul_nonneg hn (h _ (Nat.le_refl _))).trans (weighted h hc)
  rw [expand_cost, ← sum_add_distrib]
  have he (i : ℕ) : 0 ≤ (b i - c i) ^ 2 + (b i - c i) := by
    let d := b i - c i
    change 0 ≤ d ^ 2 + d
    rw [show d ^ 2 + d = d * (d+1) by ring]
    rcases le_or_gt 0 d with hd | hd
    · exact mul_nonneg hd (by omega)
    · exact mul_nonneg_of_nonpos_of_nonpos (by omega) (by omega)
  have hh := single_le_sum (s := range (n+1)) (fun i _ => he i) (mem_range.mpr (Nat.zero_lt_succ n))
  linarith

theorem zero_iff (h : Prefix b c n) (hc : Antitone c) (hn : 0 ≤ c n) :
    cost b c n = 0 ↔ ∀ i < n, b i = c i := by
  constructor
  · intro hz i hi
    have hh := single_le_sum (s := range n) (fun j _ => sq_nonneg (b j - c j)) (mem_range.mpr hi)
    have hsq := (hh.trans (square_bound h hc hn)).trans hz.le
    exact sub_eq_zero.mp (sq_eq_zero_iff.mp (le_antisymm hsq (sq_nonneg _)))
  · intro he
    exact sum_eq_zero fun i hi => by rw [he i (mem_range.mp hi)]; ring

#print axioms weighted
#print axioms zero_iff
#print axioms square_bound
#print axioms quadratic_bound
end Jones.BarExcess
