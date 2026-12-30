import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Persistent rank loss in a tower of covers

The index recurrence and binary Schreier bound are hypotheses. The graph
input to the final theorem is conditional on full rank through a finite
prefix. No choice of degree as a function of rank is required.
-/

namespace Jones.CoverDeficit

open Finset

/-- A nonempty reduced closed walk contains a cycle on its support.
Given the resulting support bound, positive even edge counts force the
length to be at least twice the girth. -/
theorem even_walk {E : Type*} (s : Finset E) (count : E → ℕ) (g : ℕ)
    (support : g ≤ s.card) (pos : ∀ e ∈ s, 0 < count e)
    (parity : ∀ e ∈ s, count e % 2 = 0) :
    2 * g ≤ ∑ e ∈ s, count e := by
  calc
    _ ≤ 2 * s.card := by omega
    _ = ∑ _e ∈ s, (2 : ℕ) := by simp [Nat.mul_comm]
    _ ≤ _ := by
      refine sum_le_sum fun e he => ?_
      have := pos e he
      have := parity e he
      omega

structure Tower where
  r : ℤ
  I : ℕ → ℤ
  b : ℕ → ℤ
  d : ℕ → ℤ
  start : I 0 = 1
  generators : b 0 ≤ r
  betti : ∀ i, 1 ≤ b i
  degree : ∀ i, 1 ≤ d i
  index : ∀ i, I (i+1) = d i * I i
  schreier : ∀ i, b (i+1) ≤ 1 + d i * (b i - 1)

namespace Tower

variable (T : Tower)

def D (i : ℕ) := 1 + (T.r - 1) * T.I i - T.b i

theorem index_pos (i : ℕ) : 0 < T.I i := by
  induction i with
  | zero => rw [T.start]; decide
  | succ i ih =>
    rw [T.index]
    exact mul_pos (T.degree i) ih

theorem step (i : ℕ) : T.d i * T.D i ≤ T.D (i+1) := by
  unfold D
  rw [T.index]
  linarith only [T.schreier i]

/-- The normalized deficit is nondecreasing, with denominators cleared. -/
theorem proportional {i j : ℕ} (h : i ≤ j) :
    T.I j * T.D i ≤ T.I i * T.D j := by
  induction j, h using Nat.le_induction with
  | base => exact le_rfl
  | succ j _ ih =>
    calc
      _ = T.d j * (T.I j * T.D i) := by rw [T.index, mul_assoc]
      _ ≤ T.d j * (T.I i * T.D j) :=
        mul_le_mul_of_nonneg_left ih (by have := T.degree j; omega)
      _ = T.I i * (T.d j * T.D j) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left (T.step j) (T.index_pos i).le

theorem nonneg (i : ℕ) : 0 ≤ T.D i := by
  have h0 : 0 ≤ T.D 0 := by
    rw [D, T.start, mul_one]
    have := T.generators
    omega
  have h := T.proportional (Nat.zero_le i)
  rw [T.start, one_mul] at h
  exact (mul_nonneg (T.index_pos i).le h0).trans h

/-- A short relation cannot lift through a full-rank prefix in which
girth doubles. Every subsequent loss is at least one divided by the
index at the witness level, as a fraction of the current index. -/
theorem permanent {k l : ℕ} (short : l < 2^k) (g : ℕ → ℕ) (initial : 1 ≤ g 0)
    (doubling : ∀ i < k, (∀ j ≤ i, T.D j = 0) → 2 * g i ≤ g (i+1))
    (lift : (∀ i ≤ k, T.D i = 0) → g k ≤ l) :
    ∃ i ≤ k, 0 < T.D i ∧ ∀ j ≥ i, T.I j ≤ T.I i * T.D j := by
  have loss : ∃ i ≤ k, 0 < T.D i := by
    by_contra bad
    have full : ∀ i ≤ k, T.D i = 0 := by
      intro i hi
      exact le_antisymm (le_of_not_gt fun h => bad ⟨i, hi, h⟩) (T.nonneg i)
    have grow : ∀ i ≤ k, 2^i ≤ g i := by
      intro i hi
      induction i with
      | zero => simpa using initial
      | succ i ih =>
        have h := ih (by omega)
        have u := doubling i hi (fun j hj => full j (by omega))
        rw [pow_succ]
        omega
    exact (Nat.not_le.mpr short) ((grow k le_rfl).trans (lift full))
  obtain ⟨i, hi, hd⟩ := loss
  refine ⟨i, hi, hd, fun j hj => ?_⟩
  calc
    _ = T.I j * 1 := by rw [mul_one]
    _ ≤ T.I j * T.D i := mul_le_mul_of_nonneg_left hd (T.index_pos j).le
    _ ≤ _ := T.proportional hj

end Tower
end Jones.CoverDeficit

#print axioms Jones.CoverDeficit.even_walk
#print axioms Jones.CoverDeficit.Tower.index_pos
#print axioms Jones.CoverDeficit.Tower.step
#print axioms Jones.CoverDeficit.Tower.proportional
#print axioms Jones.CoverDeficit.Tower.nonneg
#print axioms Jones.CoverDeficit.Tower.permanent
