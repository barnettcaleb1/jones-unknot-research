import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Data.Nat.Find
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-!
# Bounded digits of orders along a multiplicative line

The rank test in the paper supplies independent columns in degrees
0 through B. A coefficient of order e in the complementary variables
appears in degree p*e, and the columns detect it before p*e+p.
-/

namespace Jones.TorsionDigits

variable {p B n b r j e : ℕ}

/-- Least index of a nonzero coefficient, without any convergence hypothesis. -/
def First {K : Type*} [Zero K] (f : ℕ → K) (d : ℕ) : Prop :=
  f d ≠ 0 ∧ ∀ i < d, f i = 0

theorem rank_step {K ι : Type*} [CommRing K] [Fintype ι]
    (C : ι → ℕ → K) (a : ι → K) (f : ℕ → K)
    (rk : ∀ v : ι → K, (∀ i ≤ B, ∑ t, v t * C t i = 0) → ∀ t, v t = 0)
    (ha : ∃ t, a t ≠ 0) (hp : B < p)
    (low : ∀ i < p*e, f i = 0)
    (block : ∀ i < p, f (p*e+i) = ∑ t, a t * C t i) :
    ∃ j ≤ B, First f (p*e+j) := by
  classical
  have hex : ∃ i, i ≤ B ∧ f (p*e+i) ≠ 0 := by
    by_contra! h
    obtain ⟨t, ht⟩ := ha
    apply ht
    apply rk a _ t
    intro i hi
    rw [← block i (by omega)]
    exact h i hi
  let m := Nat.find hex
  obtain ⟨hm, hn⟩ := Nat.find_spec hex
  refine ⟨m, hm, hn, ?_⟩
  intro i hi
  by_cases hv : i < p*e
  · exact low i hv
  have he : i = p*e + (i - p*e) := by omega
  by_contra hf
  have hlt : i - p*e < Nat.find hex := by change i - p*e < m; omega
  exact Nat.find_min hex hlt ⟨le_trans (Nat.le_of_lt hlt) hm, by rwa [← he]⟩

/-- At most n occupied positions in a field of b digits. -/
inductive Digits (p B : ℕ) : ℕ → ℕ → ℕ → Prop where
  | zero (n b : ℕ) : Digits p B n b 0
  | shift {n b r : ℕ} : Digits p B n b r → Digits p B n (b+1) (p*r)
  | step {n b r j : ℕ} : Digits p B n b r → j ≤ B → Digits p B (n+1) (b+1) (p*r+j)

theorem Digits.larger (h : Digits p B n b r) (k : ℕ) :
    Digits p B (n+k) b r := by
  induction h with
  | zero => exact .zero _ _
  | shift _ ih => exact .shift ih
  | step _ hj ih =>
    rw [Nat.add_right_comm]
    exact .step ih hj

theorem Digits.bound (hp : 1 ≤ p) (h : Digits p B n b r) :
    (p-1)*r + B ≤ B*p^b := by
  have he : p - 1 + 1 = p := by omega
  induction h with
  | zero _ b =>
    have h' : 1 ≤ p^b := Nat.one_le_pow b p (by omega)
    simpa using Nat.mul_le_mul_left B h'
  | shift _ ih =>
    rw [pow_succ]
    nlinarith [Nat.mul_le_mul_left p ih, Nat.mul_le_mul_right B hp]
  | step _ hj ih =>
    rw [pow_succ]
    nlinarith [congrArg (fun x : ℕ => x*B) he, Nat.mul_le_mul_left p ih, Nat.mul_le_mul_left (p-1) hj]

#print axioms rank_step
#print axioms Digits.larger
#print axioms Digits.bound
end Jones.TorsionDigits
