import Paths
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Tactic.Ring

/-!
# Row and column factors for the path minors

Multiplication by the dimension closes the gap between the positive and
negative factors of the Newton basis. The resulting consecutive product
has a binomial expression, even on the zero part of the path matrix.
-/

namespace Jones.Scale

private theorem entry_desc (n a : ℕ) :
    (n : ℤ) * Jones.Paths.entry n a =
      4^a * (↑(Nat.descFactorial (n+a) (2*a+1)) : ℤ) := by
  induction a with
  | zero =>
    rw [Jones.Paths.entry]
    simp
  | succ a ih =>
    rw [Jones.Paths.entry, ← mul_assoc, ← mul_assoc, ih,
        show 2 * (a+1) + 1 = 2*a+1+1+1 by omega,
        show n + (a+1) = n+a+1 by omega,
        Nat.succ_descFactorial_succ, Nat.descFactorial_succ (n+a) (2*a+1)]
    by_cases h : 2*a+1 ≤ n+a
    · rw [Nat.cast_mul, Nat.cast_mul, Nat.cast_sub h]
      push_cast
      ring
    · rw [Nat.descFactorial_eq_zero_iff_lt.mpr (by omega : n+a < 2*a+1)]
      simp

/-- The identity also holds at n = 0 and for every n ≤ a. -/
theorem entry_bin (n a : ℕ) :
    (n : ℤ) * Jones.Paths.entry n a =
      4^a * (↑(Nat.factorial (2*a+1)) : ℤ) * ↑(Nat.choose (n+a) (2*a+1)) := by
  rw [entry_desc, Nat.descFactorial_eq_factorial_mul_choose, Nat.cast_mul, mul_assoc]

#print axioms entry_bin

end Jones.Scale
