import Mathlib.Algebra.Group.Hom.Basic
import Mathlib.Data.Nat.Choose.Basic

/-!
# Exact repair of a congruence

The source and target may be integer lattices of different ranks. A
preimage of the scaled error is an input. No surjectivity is required.
-/

namespace Jones.ProbeLift

variable {X Y : Type*} [AddCommGroup X] [AddCommGroup Y]

/-- Correct the given error without changing the source modulo P. -/
theorem repair (A : X →+ Y) (m v : X) (b u : Y) (P D N : ℕ)
    (div : P * D ∣ N) (err : A m = b + N • u) (pivot : A v = D • u) :
    ∃ z : X, A (m + P • z) = b := by
  obtain ⟨L, rfl⟩ := div
  refine ⟨-(L • v), ?_⟩
  rw [map_add, map_nsmul, map_neg, map_nsmul, pivot, err,
    Nat.mul_comm P D, Nat.mul_assoc D P L, Nat.mul_comm P L,
    ← Nat.mul_assoc D L P, mul_nsmul, mul_nsmul]
  simp

/-- The two factors can share primes. The sum of their sizes suffices. -/
theorem product_dvd_factorial {P D j : ℕ} (hp : 0 < P) (hd : 0 < D)
    (size : P + D ≤ j) : P * D ∣ j.factorial :=
  Nat.dvd_trans (Nat.mul_dvd_mul (Nat.dvd_factorial hp le_rfl) (Nat.dvd_factorial hd le_rfl))
    (Nat.dvd_trans (Nat.factorial_mul_factorial_dvd_factorial_add P D)
      (Nat.factorial_dvd_factorial size))

theorem repair_factorial (A : X →+ Y) (m v : X) (b u : Y) {P D j : ℕ}
    (hp : 0 < P) (hd : 0 < D) (size : P + D ≤ j)
    (err : A m = b + j.factorial • u) (pivot : A v = D • u) :
    ∃ z : X, A (m + P • z) = b :=
  repair A m v b u P D j.factorial (product_dvd_factorial hp hd size) err pivot

end Jones.ProbeLift

#print axioms Jones.ProbeLift.repair
#print axioms Jones.ProbeLift.product_dvd_factorial
#print axioms Jones.ProbeLift.repair_factorial
