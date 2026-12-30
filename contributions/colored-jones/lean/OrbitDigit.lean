import Mathlib.Data.Nat.Choose.Lucas
import Mathlib.Algebra.Polynomial.HasseDeriv

/-!
# The top base-p digit in the translation operator

Write B = p^e, Q = p B. In characteristic p the coefficient of x^B
in (X+x)^d reads the top base-p digit when d < Q. A nonzero polynomial
of degree in [B,Q) therefore loses exactly B degrees under the B-th
Hasse derivative. The same conclusion applies successively until
the degree falls below B.
-/

namespace Jones.OrbitDigit

open Polynomial

variable {p : ℕ} [Fact p.Prime]

/-- One-column specialization of Lucas's theorem, with no size bound. -/
theorem choose_digit_mod (a e : ℕ) :
    a.choose (p^e) ≡ a / p^e [MOD p] := by
  have hp := (Fact.out : p.Prime).pos
  induction e generalizing a with
  | zero => simp [Nat.ModEq.refl]
  | succ e ih =>
    rw [pow_succ']
    apply Choose.choose_modEq_choose_mod_mul_choose_div_nat.trans
    rw [Nat.mul_mod_right, Nat.choose_zero_right, one_mul,
      Nat.mul_div_cancel_left _ hp, ← Nat.div_div_eq_div_mul]
    exact ih (a / p)

variable (k : Type*) [Field k] [CharP k p]

theorem choose_digit (a e : ℕ) :
    (a.choose (p^e) : k) = ((a / p^e : ℕ) : k) :=
  CharP.natCast_eq_natCast' k p (choose_digit_mod a e)

theorem choose_digit_ne {a e : ℕ} (lo : p^e ≤ a) (hi : a < p * p^e) :
    (a.choose (p^e) : k) ≠ 0 := by
  have hb := pow_pos (Fact.out : p.Prime).pos e
  rw [choose_digit, ne_eq, CharP.cast_eq_zero_iff k p]
  exact Nat.not_dvd_of_pos_of_lt (Nat.div_pos lo hb) ((Nat.div_lt_iff_lt_mul hb).2 hi)

variable {k}

theorem top_coeff {e : ℕ} {f : k[X]} (lo : p^e ≤ f.natDegree)
    (hi : f.natDegree < p * p^e) :
    (hasseDeriv (p^e) f).coeff (f.natDegree - p^e) ≠ 0 := by
  have hp : 0 < f.natDegree := lt_of_lt_of_le (pow_pos (Fact.out : p.Prime).pos e) lo
  have hf : f ≠ 0 := by
    rintro rfl
    simp at hp
  rw [hasseDeriv_coeff, Nat.sub_add_cancel lo]
  exact mul_ne_zero (choose_digit_ne k lo hi) (leadingCoeff_ne_zero.mpr hf)

theorem degree_drop {e : ℕ} {f : k[X]} (lo : p^e ≤ f.natDegree)
    (hi : f.natDegree < p * p^e) :
    (hasseDeriv (p^e) f).natDegree = f.natDegree - p^e :=
  le_antisymm (natDegree_hasseDeriv_le f _)
    (le_natDegree_of_ne_zero (top_coeff lo hi))

/-- Iteration has no leading-term cancellations in the whole range. -/
theorem iterated {e : ℕ} {f : k[X]} (hf : f ≠ 0)
    (hi : f.natDegree < p * p^e) (n : ℕ) (hn : n * p^e ≤ f.natDegree) :
    (hasseDeriv (p^e))^[n] f ≠ 0 ∧
    ((hasseDeriv (p^e))^[n] f).natDegree = f.natDegree - n * p^e := by
  induction n with
  | zero => simpa using hf
  | succ n ih =>
    rw [Nat.succ_mul] at hn
    obtain ⟨_,hd⟩ := ih (by omega)
    let g := (hasseDeriv (p^e))^[n] f
    have hg : g.natDegree = f.natDegree - n * p^e := hd
    have low : p^e ≤ g.natDegree := by omega
    have high : g.natDegree < p * p^e := by omega
    rw [Function.iterate_succ_apply']
    refine ⟨?_, ?_⟩
    · intro he
      exact top_coeff low high (by change hasseDeriv (p^e) g = 0 at he; rw [he, coeff_zero])
    · rw [degree_drop low high, hg, Nat.succ_mul, Nat.sub_sub]

theorem vanishes_iff {e : ℕ} {f : k[X]} (hf : f ≠ 0)
    (hi : f.natDegree < p * p^e) (n : ℕ) :
    (hasseDeriv (p^e))^[n] f = 0 ↔ f.natDegree < n * p^e := by
  constructor
  · intro h
    exact lt_of_not_ge fun hn => (iterated hf hi n hn).1 h
  · induction n with
    | zero => simp
    | succ n ih =>
      intro hn
      rw [Nat.succ_mul] at hn
      rw [Function.iterate_succ_apply']
      by_cases h : f.natDegree < n * p^e
      · rw [ih h, map_zero]
      · exact hasseDeriv_eq_zero_of_lt_natDegree _ _ (by
          rw [(iterated hf hi n (le_of_not_gt h)).2]
          omega)

#print axioms iterated
#print axioms vanishes_iff
#print axioms choose_digit_mod
#print axioms choose_digit
#print axioms choose_digit_ne
#print axioms top_coeff
#print axioms degree_drop

end Jones.OrbitDigit
