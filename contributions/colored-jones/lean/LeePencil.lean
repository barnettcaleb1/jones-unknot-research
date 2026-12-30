import Mathlib.Algebra.Algebra.Rat
import Mathlib.Algebra.Algebra.Basic
import Mathlib.RingTheory.Nilpotent.Basic
import Mathlib.Tactic.Abel

/-!
# A pencil of conjugate differentials

This argument takes place in any rational associative algebra. On the
ordinary through homology B strictly lowers height, hence is nilpotent.
No squaring relation for L is needed to construct the conjugacy.
-/

namespace Jones.LeePencil

variable {R : Type*} [Ring R] [Algebra ℚ R]

omit [Algebra ℚ R] in
theorem power (L S B : R) (h : L * B = B * L + S)
    (c : S * B = B * S) (n : ℕ) :
    L * B^(n+1) = B^(n+1) * L + (n+1) • (B^n * S) := by
  induction n with
  | zero => simpa using h
  | succ n ih =>
    rw [pow_succ B (n+1), ← mul_assoc, ih, add_mul, smul_mul_assoc, mul_assoc (B^(n+1)), h,
      mul_add, ← mul_assoc, mul_assoc (B^n), c, ← mul_assoc, ← pow_succ B n, succ_nsmul _ (n+1)]
    abel

noncomputable def coeff (t : ℚ) : ℕ → ℚ
  | 0 => 1
  | n+1 => t * coeff t n / (n+1 : ℚ)

theorem coeff_succ (t : ℚ) (n : ℕ) :
    coeff t (n+1) * ((n+1 : ℕ) : ℚ) = t * coeff t n := by
  rw [Nat.cast_add, Nat.cast_one, coeff, div_mul_cancel₀]
  exact_mod_cast Nat.succ_ne_zero n

noncomputable def partialExp (B : R) (t : ℚ) : ℕ → R
  | 0 => 0
  | n+1 => partialExp B t n + coeff t n • B^n

theorem partial_intertwines (L S B : R) (h : L * B = B * L + S)
    (c : S * B = B * S) (t : ℚ) (n : ℕ) :
    L * partialExp B t (n+1) =
      partialExp B t (n+1) * L + t • (partialExp B t n * S) := by
  induction n with
  | zero => simp [partialExp, coeff]
  | succ n ih =>
    rw [partialExp, mul_add, ih, mul_smul_comm, power L S B h c,
      smul_add, ← Nat.cast_smul_eq_nsmul ℚ, smul_smul, coeff_succ, mul_smul,
      add_mul, smul_mul_assoc, partialExp, add_mul _ _ S, smul_mul_assoc, smul_add]
    abel


theorem partial_tail (B : R) (t : ℚ) (n : ℕ) :
    ∃ p : R, Commute B p ∧ partialExp B t (n+1) = B * p + 1 := by
  induction n with
  | zero => exact ⟨0, Commute.zero_right _, by simp [partialExp, coeff]⟩
  | succ n ih =>
    obtain ⟨p,hp,he⟩ := ih
    refine ⟨p + coeff t (n+1) • B^n,
      hp.add_right (((Commute.refl B).pow_right n).smul_right _), ?_⟩
    rw [partialExp, he, mul_add, mul_smul_comm, pow_succ']
    abel

/-- The finite exponential is a unit as soon as B is nilpotent. -/
theorem partial_unit (B : R) (hB : IsNilpotent B) (t : ℚ) (n : ℕ) :
    IsUnit (partialExp B t (n+1)) := by
  obtain ⟨p,hp,he⟩ := partial_tail B t n
  obtain ⟨m,hm⟩ := hB
  have hn : IsNilpotent (B * p) := ⟨m, by rw [hp.mul_pow, hm, zero_mul]⟩
  rw [he]
  exact hn.isUnit_add_one

/-- Every member of L + t S is conjugate to L. -/
theorem conjugate (L S B : R) (h : L * B - B * L = S)
    (c : S * B = B * S) (hB : IsNilpotent B) (t : ℚ) :
    ∃ U : Rˣ, (↑(U⁻¹) : R) * L * (U : R) = L + t • S := by
  obtain ⟨n,hn⟩ := hB
  obtain ⟨u,hu⟩ := partial_unit B ⟨n,hn⟩ t n
  have e : partialExp B t (n+1) = partialExp B t n := by
    rw [partialExp, hn, smul_zero, add_zero]
  have hi := partial_intertwines L S B (by rw [← h]; abel) c t n
  rw [← e, ← hu, ← mul_smul_comm, ← mul_add] at hi
  refine ⟨u, ?_⟩
  rw [mul_assoc, hi, ← mul_assoc, Units.inv_mul, one_mul]

#print axioms power
#print axioms partial_intertwines
#print axioms partial_unit
#print axioms conjugate
end Jones.LeePencil
