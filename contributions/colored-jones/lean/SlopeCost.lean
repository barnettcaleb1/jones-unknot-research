import Mathlib.Data.Finset.NAry
import Mathlib.Data.Nat.Prime.Infinite
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Data.Finset.Max
import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Tactic.Ring

/-!
# A cost in shifts from a denominator in the quadratic degree

Slopes are scaled to integers, and the offset may depend on the
index. A common term in all degrees can be removed beforehand.
Application to a relation requires nonzero summands and the rule that
a vanishing sum has no unique term of greatest degree.
-/
namespace Jones.SlopeCost

variable {A i j b c L : ℤ} {p : ℕ}

/-- Neither meridian exponent needs a size bound. -/
theorem tie (hp : p.Prime) (ha : ¬ (p : ℤ) ∣ 2 * A)
    (eq : 2 * A * (j - i) = (p : ℤ) * (b - c)) : (p : ℤ) ∣ j - i :=
  ((Nat.prime_iff_prime_int.mp hp).dvd_or_dvd ⟨b - c, eq⟩).resolve_left ha

theorem span (hp : p.Prime) (ha : ¬ (p : ℤ) ∣ 2 * A)
    (lt : i < j) (eq : 2 * A * (j - i) = (p : ℤ) * (b - c)) : (p : ℤ) ≤ j - i :=
  Int.le_of_dvd (by omega) (tie hp ha eq)

/-- A fixed stride L prime to p also cancels from the difference. -/
theorem stride (hp : p.Prime) (ha : ¬ (p : ℤ) ∣ 2 * A) (hl : ¬ (p : ℤ) ∣ L)
    (eq : 2 * A * (L * j - L * i) = (p : ℤ) * (b - c)) : (p : ℤ) ∣ j - i := by
  have h := tie hp ha eq
  rw [← mul_sub] at h
  exact ((Nat.prime_iff_prime_int.mp hp).dvd_or_dvd h).resolve_left hl

/-- The choice can precede that of A and all the meridian exponents. -/
theorem avoid (D : Finset ℤ) (B : ℕ) :
    ∃ p : ℕ, B < p ∧ p.Prime ∧ ∀ d ∈ D, d ≠ 0 → ¬ (p : ℤ) ∣ d := by
  obtain ⟨q, high, prime⟩ := Nat.exists_infinite_primes (B + D.sup Int.natAbs + 1)
  refine ⟨q, by omega, prime, ?_⟩
  intro d hd hn hq
  have h := Nat.le_of_dvd (Int.natAbs_pos.mpr hn) (Int.ofNat_dvd_left.mp hq)
  have h' := Finset.le_sup (f := Int.natAbs) hd
  omega

variable {ι : Type*}

/-- The same row is uniquely highest for every index greater than
twice the offset bound. -/
theorem stable (T : Finset ι) (nonempty : T.Nonempty) (a : ι → ℤ)
    (distinct : ∀ x ∈ T, ∀ y ∈ T, a x = a y → x = y)
    (e : ι → ℕ → ℤ) (B : ℕ) (bounded : ∀ x ∈ T, ∀ n, (e x n).natAbs ≤ B) :
    ∃ x ∈ T, ∀ n : ℕ, 2 * B < n → ∀ y ∈ T, y ≠ x →
      a y * n + e y n < a x * n + e x n := by
  obtain ⟨x, hx, high⟩ := T.exists_max_image a nonempty
  refine ⟨x, hx, ?_⟩
  intro n hn y hy hne
  have lt : a y + 1 ≤ a x :=
    Int.add_one_le_of_lt (lt_of_le_of_ne (high y hy) (fun h => hne (distinct y hy x hx h)))
  have mul := Int.mul_le_mul_of_nonneg_right lt (Int.natCast_nonneg n)
  rw [add_mul, one_mul] at mul
  have ex := bounded x hx n
  have ey := bounded y hy n
  omega

/-- A collision between distinct shift and meridian pairs forces a
nonzero shift difference divisible by p. Otherwise all sufficiently
late rows have a unique greatest term, precluding cancellation. -/
theorem alternative (hp : p.Prime) (ha : ¬ (p : ℤ) ∣ 2 * A)
    (T : Finset ι) (nonempty : T.Nonempty) (shift power : ι → ℤ)
    (labels : ∀ x ∈ T, ∀ y ∈ T, shift x = shift y → power x = power y → x = y)
    (e : ι → ℕ → ℤ) (B : ℕ) (bounded : ∀ x ∈ T, ∀ n, (e x n).natAbs ≤ B) :
    (∃ x ∈ T, ∃ y ∈ T, (p : ℤ) ∣ shift y - shift x ∧
      p ≤ (shift y - shift x).natAbs) ∨
    (∃ x ∈ T, ∀ n : ℕ, 2 * B < n → ∀ y ∈ T, y ≠ x →
      (2 * A * shift y + p * power y) * n + e y n <
      (2 * A * shift x + p * power x) * n + e x n) := by
  by_cases wide : ∃ x ∈ T, ∃ y ∈ T, (p : ℤ) ∣ shift y - shift x ∧
      p ≤ (shift y - shift x).natAbs
  · exact Or.inl wide
  right
  apply stable T nonempty (fun z => 2 * A * shift z + p * power z) _ e B bounded
  intro x hx y hy eq
  have dv : (p : ℤ) ∣ shift y - shift x := by
    refine tie (b := power x) (c := power y) hp ha ?_
    rw [mul_sub, mul_sub]
    omega
  have same : shift x = shift y := by
    by_contra h
    have pos := Int.natAbs_pos.mpr (sub_ne_zero.mpr (Ne.symm h))
    exact wide ⟨x, hx, y, hy, dv, Nat.le_of_dvd pos (Int.ofNat_dvd_left.mp dv)⟩
  rw [same] at eq
  exact labels x hx y hy same (mul_left_cancel₀ (Nat.prime_iff_prime_int.mp hp).ne_zero
    (add_left_cancel eq))

/-- One choice of prime works for all distinct monomials with shifts
from a given finite set, even if the stride, powers and offsets are
chosen later, provided the stride and 2A remain prime to p. -/
theorem choose (U : Finset ℤ) (lo : ℕ) :
    ∃ p : ℕ, lo < p ∧ p.Prime ∧
    ∀ (A L : ℤ), ¬ (p : ℤ) ∣ 2*A → ¬ (p : ℤ) ∣ L →
    ∀ (T : Finset ι), T.Nonempty → ∀ (shift power : ι → ℤ),
      (∀ i ∈ T, shift i ∈ U) →
      (∀ x ∈ T, ∀ y ∈ T, shift x = shift y → power x = power y → x = y) →
    ∀ (e : ι → ℕ → ℤ) (B : ℕ), (∀ x ∈ T, ∀ n, (e x n).natAbs ≤ B) →
      ∃ x ∈ T, ∀ n : ℕ, 2 * B < n → ∀ y ∈ T, y ≠ x →
        (2 * A * (L * shift y) + p * power y) * n + e y n <
        (2 * A * (L * shift x) + p * power x) * n + e x n := by
  obtain ⟨q, large, hq, skip⟩ := avoid (U.image₂ (· - ·) U) lo
  refine ⟨q, large, hq, ?_⟩
  intro A L ha hl T ne shift power mem labels e B bounded
  apply stable T ne (fun z => 2*A * (L * shift z) + q * power z) _ e B bounded
  intro x hx y hy eq
  have dv : (q : ℤ) ∣ shift y - shift x := by
    refine stride (b := power x) (c := power y) hq ha hl ?_
    rw [mul_sub, mul_sub]
    omega
  have he : shift x = shift y := by
    by_contra h
    exact skip _ (Finset.mem_image₂_of_mem (mem y hy) (mem x hx)) (sub_ne_zero.mpr (Ne.symm h)) dv
  rw [he] at eq
  exact labels x hx y hy he (mul_left_cancel₀ (Nat.prime_iff_prime_int.mp hq).ne_zero
    (add_left_cancel eq))

/-- Twice the sum of the degrees of C_j, K_{jk}, and [2k+1]
at zero twist. The last factor contributes 2k in doubled units. -/
theorem weight (N j k : ℤ) :
    (2*j*N + j*(j+1)) +
      (2*j + 2 + j*(j+1) + k*(k+1) - (j-k)*(j-k+1) - (j+k+1)*(j+k+2)) +
      2*k = 2*j*N - k*(k-1) := by ring

def corrected (d : ℕ → ℤ) (k : ℕ) := 2 * d (2*k+1) - (k : ℤ) * (k-1 : ℤ)

theorem increasing (d : ℕ → ℤ)
    (grow : ∀ k : ℕ, d (2*k+1) + k < d (2*(k+1)+1)) :
    StrictMono (corrected d) := by
  apply strictMono_nat_of_lt_succ
  intro k
  have step : ((k : ℤ) + 1) * ((k : ℤ) + 1 - 1) = (k : ℤ) * (k-1 : ℤ) + 2 * k := by ring
  unfold corrected
  rw [Int.natCast_add, Int.natCast_one, step]
  have := grow k
  omega

/-- N = m+1. It suffices that the last corrected value strictly
dominates its predecessors, even if the early values fluctuate. -/
theorem corner (d : ℕ → ℤ) (m : ℕ)
    (top : ∀ k < m, corrected d k < corrected d m)
    (j k : ℕ) (hk : k ≤ j) (hj : j ≤ m) (off : (j,k) ≠ (m,m)) :
    2 * (j : ℤ) * (m+1 : ℤ) + corrected d k <
      (m+1 : ℤ)^2 + (m+1 : ℤ) - 2 + 2 * d (2*m+1) := by
  have lt : k < m := by
    by_contra h
    exact off (Prod.ext (by omega) (by omega))
  have bound := Int.mul_le_mul_of_nonneg_right
    (show 2 * (j : ℤ) ≤ 2 * (m : ℤ) by omega) (show (0:ℤ) ≤ (m+1 : ℤ) by omega)
  calc
    _ < 2 * (m : ℤ) * (m+1 : ℤ) + corrected d m := add_lt_add_of_le_of_lt bound (top k lt)
    _ = _ := by unfold corrected; ring

#print axioms tie
#print axioms span
#print axioms stride
#print axioms avoid
#print axioms stable
#print axioms alternative
#print axioms choose
#print axioms weight
#print axioms increasing
#print axioms corner
end Jones.SlopeCost
