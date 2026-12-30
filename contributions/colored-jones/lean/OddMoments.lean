import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorial.BigOperators
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination

/-!
# Odd squares and the central binomial coefficient

The first identity includes the zero range n < i.
-/

namespace Jones.OddMoments
open Finset

theorem odd_square_product (n i : ℕ) :
    (∏ j ∈ range i, ((2 * (n : ℚ) + 1)^2 - (2 * (j : ℚ) + 1)^2)) =
      4^i * (Nat.factorial (2*i) : ℚ) * Nat.choose (n+i) (2*i) := by
  rw [mul_assoc, ← Nat.cast_mul, ← Nat.descFactorial_eq_factorial_mul_choose]
  induction i with
  | zero => simp
  | succ i ih =>
    rw [prod_range_succ, ih, show n + (i+1) = n+i+1 by omega,
        show 2*(i+1) = 2*i+1+1 by omega, Nat.succ_descFactorial_succ,
        Nat.descFactorial_succ, Nat.cast_mul, Nat.cast_mul]
    by_cases h : 2*i ≤ n+i
    · rw [Nat.cast_sub h]
      push_cast
      ring
    · rw [Nat.descFactorial_eq_zero_iff_lt.mpr (by omega)]
      simp

theorem central_factor (i : ℕ) :
    4^i * (Nat.factorial (2*i) : ℚ) * 4^i * (2 * (i : ℚ)+1) / (i+1) =
      16^i * (Nat.factorial i : ℚ)^2 * Nat.choose (2*i+2) (i+1) / 2 := by
  have he := Nat.add_choose_mul_factorial_mul_factorial (i+1) (i+1)
  rw [show i+1+(i+1) = 2*i+2 by omega, Nat.factorial_succ (2*i+1),
      Nat.factorial_succ (2*i), Nat.factorial_succ i] at he
  have h := congrArg (Nat.cast : ℕ → ℚ) he
  push_cast at h
  rw [div_eq_div_iff (by positivity) (by positivity), show (16 : ℚ) = 4*4 by norm_num,
    mul_pow]
  apply mul_left_cancel₀ (show (i : ℚ) + 1 ≠ 0 by positivity)
  linear_combination -(4 : ℚ)^i * 4^i * h

#print axioms odd_square_product
#print axioms central_factor

end Jones.OddMoments
