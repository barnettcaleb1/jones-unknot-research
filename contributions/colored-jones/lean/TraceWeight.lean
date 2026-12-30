import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
# Tracing a block of distinct colors modulo sign

The trace of a power of a primitive p-th root is p times the indicator
of a zero exponent, less one. We use this trace formula as a hypothesis.
-/
namespace Jones.TraceWeight

variable {R : Type*} [CommRing R]
variable {ι : Type*} [AddCommGroup ι] [DecidableEq ι]

def tr (p : R) (k : ι) : R := (if k = 0 then p else 0) - 1

def coeff (p : R) (i k : ι) : R :=
  2 * tr p (-k) - tr p (i-k) - tr p (-i-k)

theorem pair (p : R) (i k : ι) (hk : k ≠ 0) (hn : -k ≠ k) :
    coeff p i k = if i = k ∨ i = -k then -p else 0 := by
  unfold coeff tr
  by_cases a : i = k
  · subst i
    simp [hk, hn, sub_eq_zero]
    ring
  by_cases b : i = -k
  · subst i
    simp [hk, hn, sub_eq_zero]
    ring
  have h : -i ≠ k := fun he => b (neg_eq_iff_eq_neg.mp he)
  simp [hk, a, b, h, sub_eq_zero]
  ring

theorem hit (p : R) (S : Finset ι) (k : ι) (hk : k ≠ 0) (hn : -k ≠ k)
    (uniq : ∀ i ∈ S, ∀ j ∈ S, i = -j → False) :
    ∑ i ∈ S, coeff p i k = if k ∈ S ∨ -k ∈ S then -p else 0 := by
  by_cases h : k ∈ S ∨ -k ∈ S
  · rw [ite_eq_left h]
    rcases h with hkS | hnS
    · rw [Finset.sum_eq_single_of_mem k hkS]
      · simp [pair p k k hk hn]
      · intro i hi hne
        have hh : i ≠ -k := uniq i hi k hkS
        simp [pair p i k hk hn, hne, hh]
    · rw [Finset.sum_eq_single_of_mem (-k) hnS]
      · simp [pair p (-k) k hk hn]
      · intro i hi hne
        have hh : i ≠ k := by simpa using uniq i hi (-k) hnS
        simp [pair p i k hk hn, hne, hh]
  rw [ite_eq_right h]
  apply Finset.sum_eq_zero
  intro i hi
  rw [pair p i k hk hn, ite_eq_right]
  rintro (rfl|rfl)
  · exact h (.inl hi)
  · exact h (.inr hi)

#print axioms pair
#print axioms hit
end Jones.TraceWeight
