import Mathlib.Tactic.Ring

/-!
# An integral correction at dimension two

Here k is the order minus three. A difference of squares gives
explicit integer coefficients for the correction at every k.
The supply of both signs of each generator by knot constructions
and the interpretation of these leading polynomials are external.
-/
namespace Jones.Twelve

def first (k : ℕ) : ℤ := 4 * (2 ^ (k + 1) + (-1) ^ (k + 2))

def second (k : ℕ) : ℤ := 12 * 4 ^ k

theorem twelve_dvd_first (k : ℕ) : 12 ∣ first k := by
  induction k with
  | zero => decide
  | succ k ih =>
    have step : first (k + 1) = 12 * 2 ^ (k + 1) - first k := by
      unfold first
      rw [pow_succ (2 : ℤ) (k + 1), Nat.succ_add k 2, pow_succ (-1 : ℤ) (k + 2)]
      ring
    rw [step]
    obtain ⟨r, hr⟩ := ih
    exact ⟨2 ^ (k + 1) - r, by rw [hr, mul_sub]⟩

/-- Multiply the sum in the first generator by the matching difference.
Its power-of-two square cancels against four copies of the second generator. -/
theorem bezout (k : ℕ) :
    3 * ((-1 : ℤ) ^ (k + 2) - 2 ^ (k + 1)) * first k + 4 * second k = 12 := by
  have hsign : ((-1 : ℤ) ^ (k + 2)) ^ 2 = 1 := by
    rw [← pow_mul, Nat.mul_comm, pow_mul, neg_sq, one_pow, one_pow]
  have hsize : ((2 : ℤ) ^ (k + 1)) ^ 2 = 4 * 4 ^ k := by
    rw [← pow_mul, Nat.mul_comm, pow_mul, show (2 : ℤ) ^ 2 = 4 by decide, pow_succ, mul_comm]
  unfold first second
  calc
    _ = 12 * (((-1 : ℤ) ^ (k + 2)) ^ 2 - (2 ^ (k + 1)) ^ 2) + 48 * 4 ^ k := by ring
    _ = _ := by rw [hsign, hsize]; ring

theorem span_iff (k : ℕ) (z : ℤ) :
    (∃ a b : ℤ, a * first k + b * second k = z) ↔ 12 ∣ z := by
  constructor
  · rintro ⟨a, b, rfl⟩
    obtain ⟨r, hr⟩ := twelve_dvd_first k
    refine ⟨a * r + b * 4 ^ k, ?_⟩
    rw [hr, second]
    ring
  · rintro ⟨r, rfl⟩
    refine ⟨r * (3 * ((-1) ^ (k + 2) - 2 ^ (k + 1))), r * 4, ?_⟩
    rw [mul_assoc, mul_assoc r 4, ← mul_add, bezout, mul_comm]

variable {R : Type*} [CommRing R]

def p4 (x : R) := 4 * (x - 1)

def p5 (x : R) := (x - 1) * (4 * x - 4)

def seed (x : R) := 4 * p5 x - 3 * 4 * p4 x

theorem factor (x : R) : seed x = 16 * (x - 1) * (x - 4) := by
  unfold seed p5 p4
  ring

theorem values : seed (1 : ℤ) = 0 ∧ seed (4 : ℤ) = 0 ∧ seed (9 : ℤ) = 640 := by
  decide

#print axioms twelve_dvd_first
#print axioms bezout
#print axioms span_iff
#print axioms factor
#print axioms values
end Jones.Twelve
