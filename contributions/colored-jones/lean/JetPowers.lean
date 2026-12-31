import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Data.Rat.Cast.CharZero
import Mathlib.Tactic.Ring

/-!
# Rational polynomial exponents on an integral progression

A finite collection of polynomials with zero constant term represents
integer powers simultaneously after replacing the parameter by a
multiple. No integral surjectivity of a leading coefficient is assumed.
-/

namespace Jones.JetPowers

open Polynomial

theorem step (p : ℚ[X]) :
    ∃ D : ℕ, 0 < D ∧ ∀ j : ℕ, ∃ z : ℤ,
      p.eval (↑(D*j)) - p.eval 0 = (z : ℚ) := by
  induction p using Polynomial.induction_on' with
  | add p q hp hq =>
    obtain ⟨d,hd,g⟩ := hp
    obtain ⟨e,he,f⟩ := hq
    refine ⟨d*e, Nat.mul_pos hd he, fun j => ?_⟩
    obtain ⟨x,hx⟩ := g (e*j)
    obtain ⟨y,hy⟩ := f (d*j)
    rw [← Nat.mul_assoc] at hx
    rw [← Nat.mul_assoc, Nat.mul_comm e d] at hy
    refine ⟨x+y, ?_⟩
    rw [eval_add, eval_add,Int.cast_add,← hx,← hy]
    ring
  | monomial n a =>
    refine ⟨a.den, a.den_pos, fun j => ?_⟩
    rw [eval_monomial,eval_monomial]
    cases n with
    | zero => exact ⟨0, by simp⟩
    | succ n =>
      refine ⟨a.num * j * ((a.den*j : ℕ) : ℤ)^n, ?_⟩
      rw [zero_pow (Nat.succ_ne_zero _), mul_zero, sub_zero, pow_succ]
      rw [Int.cast_mul,Int.cast_mul,Int.cast_natCast, Int.cast_pow,
          Int.cast_natCast,← Rat.mul_den_eq_num, Nat.cast_mul]
      ring

theorem simultaneous (ps : List ℚ[X]) :
    ∃ D : ℕ, 0 < D ∧ ∀ j : ℕ, ∀ p ∈ ps, p.eval 0 = 0 →
      ∃ z : ℤ, p.eval (↑(D*j)) = (z : ℚ) := by
  induction ps with
  | nil => exact ⟨1, Nat.zero_lt_one, by simp⟩
  | cons p ps ih =>
    obtain ⟨d,hd,g⟩ := step p
    obtain ⟨e,he,f⟩ := ih
    refine ⟨d*e, Nat.mul_pos hd he, fun j q h h0 => ?_⟩
    rcases List.mem_cons.mp h with rfl | hq
    · simpa only [Nat.mul_assoc,h0,sub_zero] using g (e*j)
    · rw [Nat.mul_comm d e, Nat.mul_assoc]
      exact f (d*j) q hq h0

/-- Two slopes that differ by a nonzero constant multiple separate
a scalar without inverting a polynomial in the parameter. -/
theorem mix {R : Type*} [CommRing R] (z a b r : R)
    (unit : r * (b-a) = 1) : r*b*(1+a*z) - r*a*(1+b*z) = 1 := by
  calc
    _ = r * (b-a) := by ring
    _ = 1 := unit

#print axioms step
#print axioms simultaneous
#print axioms mix
end Jones.JetPowers
